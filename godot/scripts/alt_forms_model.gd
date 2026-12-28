extends RefCounted
class_name AltFormsModel

signal changed
var config: Dictionary
var state: Dictionary
var collection: Dictionary
var menu_open: bool = false
var status_message: String = ""
var customs_path: String = AltFormsData.CUSTOMS_PATH
var _host: WeakRef
var _attached_shop: WeakRef
var _attached_board: WeakRef
var _last_stage: int = -1
var _last_locked: bool = false
var _pending_offers: Array = []
var _entity_rolls: Dictionary = {}
var _recent: Dictionary = {}
var _event_cursor: int = 0
var _restoring_legacy: bool = false
var _syncing: bool = false

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = p_config
	state = AltFormsData.initial_state()
	collection = AltFormsData.empty_customs()
	if p_host != null:
		_host = weakref(p_host)
		load_customs()
		ensure_attached()
		if not in_menu():
			start_match()

func host() -> Object:
	return _host.get_ref() if _host != null else null

func in_menu() -> bool:
	var g = host()
	return g != null and g.offline_menu != null and g.offline_menu.menu_open

func _restoring() -> bool:
	var g = host()
	return not _restoring_legacy and g != null and g.local_save != null and g.local_save.restoring

# Signals emit synchronously. Inserting our listener ahead of the existing HUD
# listener prevents a recycled merge ID from being mistaken for a new specimen.
func _prepend(obj: Object, sig: String, cb: Callable) -> void:
	if obj.is_connected(sig,cb):
		return
	var links: Array = obj.get_signal_connection_list(sig)
	for link in links:
		obj.disconnect(sig,link.callable)
	obj.connect(sig,cb)
	for link in links:
		obj.connect(sig,link.callable,int(link.flags))

func ensure_attached() -> void:
	var g = host()
	if g == null:
		return
	if g.shop != null and (_attached_shop == null or _attached_shop.get_ref() != g.shop):
		_attached_shop = weakref(g.shop)
		_prepend(g.shop,"refreshed",_on_refreshed)
		_prepend(g.shop,"unit_bought",_on_bought)
		_prepend(g.shop,"unit_merged",_on_merged)
	if g.board != null and g.board.model != null and (_attached_board == null or _attached_board.get_ref() != g.board.model):
		_attached_board = weakref(g.board.model)
		_prepend(g.board.model,"unit_sold",_on_sold)
		_prepend(g.board,"board_changed",_on_board_changed)

func start_match(seed_value: int = -1) -> void:
	var g = host()
	if seed_value == -1:
		seed_value = int(g.lobby.rng.seed) if g != null and g.lobby != null else 1
	state = AltFormsData.initial_state(seed_value,true)
	_last_stage = -1
	_last_locked = false
	_pending_offers.clear()
	_entity_rolls.clear()
	_recent.clear()
	_event_cursor = 0
	ensure_attached()
	sync()
	changed.emit()

func custom(species: String) -> Dictionary:
	var result: Dictionary = collection.customs.get(species,AltFormsData.default_custom())
	return result.duplicate(true)

func load_customs(path: String = "") -> bool:
	if not path.is_empty():
		customs_path = path
	var raw: Variant = AltFormsData.parse_file(customs_path)
	if not AltFormsData.validate_customs(config,raw):
		return false
	collection = AltFormsData.normalize(raw)
	changed.emit()
	return true

func save_customs() -> bool:
	if host()==null and customs_path==AltFormsData.CUSTOMS_PATH:
		return true
	if customs_path.is_empty():
		return false
	var file_path: String = ProjectSettings.globalize_path(customs_path)
	var temp: String = file_path+".tmp"
	var f: FileAccess = FileAccess.open(temp,FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(collection))
	f.flush()
	var error: int = f.get_error()
	f.close()
	if error != OK or DirAccess.rename_absolute(temp,file_path) != OK:
		DirAccess.remove_absolute(temp)
		return false
	return true

func set_custom(species: String, value: Dictionary) -> bool:
	if not AltFormsData.valid_custom(config,species,value):
		return false
	var prev: Dictionary = collection.duplicate(true)
	if AltFormsData.same(value,AltFormsData.default_custom()):
		collection.customs.erase(species)
	else:
		collection.customs[species] = value.duplicate(true)
	if not save_customs():
		collection = prev
		status_message = "Could not save customization."
		return false
	for id in state.units:
		var record: Dictionary = state.units[id]
		if record.species == species:
			record.shiny_mode = value.shiny
			record.emotion_mode = value.emotion
			record.overrides = value.forms.duplicate(true)
	status_message = "Customization saved."
	sync()
	changed.emit()
	return true

func set_shiny(species: String, mode: String) -> bool:
	var v: Dictionary = custom(species)
	v.shiny = mode
	return set_custom(species,v)

func toggle_shiny(species: String) -> bool:
	return set_shiny(species,"off" if custom(species).shiny=="on" else "on")

func set_emotion(species: String, emotion: String) -> bool:
	var v: Dictionary = custom(species)
	v.emotion = emotion
	return set_custom(species,v)

func set_form(species: String, base: String, form: String) -> bool:
	var v: Dictionary = custom(species)
	if base.is_empty() and form.is_empty():
		v.forms.clear()
	elif form.is_empty():
		if base not in AltFormsData.evolutions(config,species):
			return false
		v.forms.erase(base)
	else:
		v.forms[base] = form
	return set_custom(species,v)

func reset_species(species: String) -> bool:
	return set_custom(species,AltFormsData.default_custom())

func context() -> Dictionary:
	var g = host()
	var out: Dictionary = {"area":"","stage":1,"weather":"NEUTRAL","items":[],"synergies":{},"hp":100,"max_hp":100}
	if g == null:
		return out
	if g.area != null:
		out.area = g.area.current_area_id
	if g.economy != null:
		out.stage = g.economy.round_number
	if g.weather != null:
		out.weather = g.weather.weather
	if g.board != null and g.board.model != null:
		out.synergies = SynergyModel.compute_counts(g.board.model.units.values(),g.synergy_config)
	return out

func effective_shiny(mode: String, natural: bool, items: Array = []) -> bool:
	if mode == "on":
		return true
	if mode == "off":
		return false
	return natural or "shiny_charm" in items or "SHINY_CHARM" in items

func _side():
	var g = host()
	if g==null:
		return null
	if g.side_mechanics!=null:
		return g.side_mechanics
	if g.synergy_s5!=null:
		return g.synergy_s5.side()
	return null

func _items(u: UnitData) -> Array:
	var items: Array = u.items.duplicate()
	var side = _side()
	# C6/S5 hold charms separately from the normal three item slots.
	if side!=null and u.id in side.state.get("charms",[]):
		items.append("shiny_charm")
	return items

func _denominator() -> int:
	var g = host()
	if g != null and g.inventory != null and "shiny_charm" in g.inventory.items:
		return int(config.shiny.charm_denominator)
	var side = _side()
	if side!=null and int(side.state.get("charm_stock",0))>0:
		return int(config.shiny.charm_denominator)
	return int(config.shiny.odds_denominator)

func _remember(species: String, natural: bool) -> void:
	if _restoring_legacy or not natural or species in collection.discovered:
		return
	collection.discovered.append(species)
	if not save_customs():
		collection.discovered.erase(species)

func _new_record(species: String, stars: int, natural: bool) -> Dictionary:
	var v: Dictionary = custom(species)
	var base: String = AltFormsData.base_form(config,species,stars)
	return {"species":species,"natural_shiny":natural,"shiny_mode":v.shiny,"emotion_mode":v.emotion,"overrides":v.forms,"shiny":effective_shiny(str(v.shiny),natural),"emotion":AltFormsData.emotion_for(config,"detail",{"stars":stars},str(v.emotion)),"form":base}

func _record(u: UnitData, key: String = "") -> Dictionary:
	var species: String = u.id.split("#")[0]
	if not config.species.has(species):
		return {}
	if not state.units.has(u.id) or str(state.units[u.id].species)!=species:
		var natural: bool = AltFormsData.roll(int(state.seed),key if not key.is_empty() else "unit:"+u.id,_denominator())
		state.units[u.id] = _new_record(species,u.stars,natural)
		_remember(species,natural)
	return state.units[u.id]

func unit_appearance(u: UnitData, ctx: Dictionary = {}) -> Dictionary:
	if u == null:
		return {}
	var species: String = u.id.split("#")[0]
	var base: String = AltFormsData.base_form(config,species,u.stars)
	if base.is_empty():
		return {}
	var record: Dictionary = _record(u)
	var env: Dictionary = context() if ctx.is_empty() else ctx.duplicate(true)
	env.items = _items(u)
	record.form = AltFormsData.resolve_form(config,base,env,str(record.overrides.get(base,"")))
	record.shiny = effective_shiny(str(record.shiny_mode),bool(record.natural_shiny),env.items)
	record.emotion = AltFormsData.emotion_for(config,"detail",{"stars":u.stars},str(record.emotion_mode))
	return {"species":species,"base":base,"form":record.form,"shiny":record.shiny,"emotion":record.emotion}

func _is_pve(g: Object, stage: int) -> bool:
	if g == null:
		return false
	if g.pve != null:
		return g.pve.is_pve_stage(stage)
	if g.lobby != null:
		var rounds: Variant = g.lobby.config.get("pve_rounds",[])
		if rounds is Dictionary:
			return rounds.has(str(stage)) or rounds.has(stage)
		if rounds is Array:
			return AltFormsData.has_int(rounds,stage)
	return stage <= 3

func entity_appearance(e: CombatEntity, ctx: Dictionary = {}) -> Dictionary:
	if e == null:
		return {}
	var base: String = AltFormsData.base_form(config,e.species,e.stars)
	if base.is_empty():
		return {}
	var g = host()
	var env: Dictionary = context() if ctx.is_empty() else ctx.duplicate(true)
	env.hp = e.hp
	env.max_hp = e.max_hp
	env.items = e.items.duplicate()
	var record: Dictionary = {}
	if e.team == 0:
		if g != null and g.board != null:
			var u: UnitData = g.board.model.get_unit(e.id)
			if u != null:
				record = _record(u)
				env.items = _items(u)
		if record.is_empty():
			record = state.units.get(e.id,{})
	if record.is_empty():
		var key: String = "enemy:%d:%s:%s"%[int(env.get("stage",1)),e.id,e.species] if e.team!=0 else "unit:"+e.id
		if not _entity_rolls.has(key):
			var denom: int = int(config.shiny.pve_denominator) if e.team!=0 and _is_pve(g,int(env.get("stage",1))) else int(config.shiny.odds_denominator)
			_entity_rolls[key] = AltFormsData.roll(int(state.seed),key,denom)
		record = _new_record(e.species,e.stars,bool(_entity_rolls[key]))
		if e.team!=0:
			record.shiny_mode = "auto"
			record.emotion_mode = "Auto"
			record.overrides = {}
	var info: Dictionary = {"hp":e.hp,"max_hp":e.max_hp,"pp":e.pp,"max_pp":e.max_pp,"stunned":e.paralysis>0}
	if g != null and g.combat != null:
		info.finished = g.combat.finished
		info.result = g.combat.result
		var seen: Dictionary = _recent.get(e.id,{})
		var now: int = int(g.combat.time_ms)
		info.damaged = now-int(seen.get("damage",-10000))<=500
		if now-int(seen.get("cast",-10000))<=500:
			info.action = "ability"
		elif now-int(seen.get("attack",-10000))<=500:
			info.action = "attack"
	return {"species":e.species,"base":base,"form":AltFormsData.resolve_form(config,base,env,str(record.overrides.get(base,""))),"shiny":effective_shiny(str(record.shiny_mode),bool(record.natural_shiny),env.items),"emotion":AltFormsData.emotion_for(config,"combat",info,str(record.emotion_mode))}

func shop_appearance(index: int, hovered: bool = false) -> Dictionary:
	if index<0 or index>=state.shop.size():
		return {}
	var offer: Dictionary = state.shop[index]
	var species: String = str(offer.species)
	var base: String = AltFormsData.base_form(config,species,1)
	if base.is_empty():
		return {}
	var v: Dictionary = custom(species)
	return {"species":species,"base":base,"form":str(v.forms.get(base,base)),"shiny":effective_shiny(str(v.shiny),bool(offer.shiny)),"emotion":AltFormsData.emotion_for(config,"shop",{"hovered":hovered},str(v.emotion))}

func _sync_shop(force: bool = false) -> void:
	var g = host()
	if g == null or g.shop == null:
		return
	var slots: Array = g.shop.slots
	var stage: int = int(g.economy.round_number) if g.economy!=null else 1
	if _last_stage >= 0 and stage != _last_stage and not _last_locked:
		force = true
	if force:
		_pending_offers.clear()
	var old: Array = state.shop
	var offers: Array = []
	for i in range(slots.size()):
		var species: String = str(slots[i])
		var previous: Dictionary = old[i] if i<old.size() else {"species":"","shiny":false}
		if not force and species==str(previous.species):
			offers.append(previous.duplicate(true))
			continue
		if not force and species.is_empty() and not str(previous.species).is_empty():
			_pending_offers.append(previous.duplicate(true))
		var natural: bool = false
		if not species.is_empty():
			state.shop_serial = int(state.shop_serial)+1
			natural = AltFormsData.roll(int(state.seed),"shop:%d:%d:%s"%[int(state.shop_serial),i,species],_denominator())
		offers.append({"species":species if config.species.has(species) else "","shiny":natural and config.species.has(species)})
	state.shop = offers
	_last_stage = stage
	_last_locked = bool(g.shop.locked)

func _on_refreshed() -> void:
	if _restoring() or not bool(state.started):
		return
	_sync_shop(true)

func _on_sold(u: UnitData) -> void:
	if not _restoring():
		state.units.erase(u.id)

func _on_board_changed() -> void:
	sync()

func _on_merged(event: Dictionary) -> void:
	if _restoring() or not bool(state.started):
		return
	var species: String = str(event.get("species",""))
	if not config.species.has(species):
		return
	var natural: bool = false
	var inherited: Dictionary = {}
	for id in event.get("consumed",[]):
		if state.units.has(id):
			var old: Dictionary = state.units[id]
			natural = natural or bool(old.natural_shiny)
			if inherited.is_empty():
				inherited = old.duplicate(true)
			state.units.erase(id)
	var result: Dictionary = _new_record(species,int(event.get("stars",1)),natural)
	if not inherited.is_empty():
		for key in ["shiny_mode","emotion_mode","overrides"]:
			result[key] = inherited[key]
	state.units[str(event.unit_id)] = result
	_remember(species,natural)
	# The offer was removed before merge signals fire; retain it for unit_bought.
	_sync_shop()

func _on_bought(id: String) -> void:
	if _restoring() or not bool(state.started):
		return
	var g = host()
	if g == null:
		return
	var u: UnitData = g.board.model.get_unit(id)
	_sync_shop()
	if u == null:
		return
	var species: String = u.id.split("#")[0]
	if not config.species.has(species):
		return
	var natural: bool = false
	var found: bool = false
	for i in range(_pending_offers.size()):
		if str(_pending_offers[i].species)==species:
			natural = bool(_pending_offers[i].shiny)
			_pending_offers.remove_at(i)
			found = true
			break
	if not found:
		natural = AltFormsData.roll(int(state.seed),"grant:%d:%s"%[int(state.shop_serial),id],_denominator())
	_pending_offers.clear()
	var record: Dictionary = state.units.get(id,_new_record(species,u.stars,false))
	record.natural_shiny = bool(record.natural_shiny) or natural
	state.units[id] = record
	_remember(species,bool(record.natural_shiny))
	unit_appearance(u)

func sync(_delta: float = 0.0) -> void:
	if _syncing or _restoring():
		return
	ensure_attached()
	if not bool(state.started):
		return
	var g = host()
	if g == null or g.board == null:
		return
	_syncing = true
	_sync_shop()
	var units: Dictionary = g.board.model.units
	for id in state.units.keys():
		if not units.has(id):
			state.units.erase(id)
	var ctx: Dictionary = context()
	for u in units.values():
		unit_appearance(u,ctx)
	_syncing = false
	if g.alt_forms_overlay!=null and g.alt_forms_overlay.is_node_ready():
		g.alt_forms_overlay.update_game_visuals()

func before_fight() -> void:
	sync()
	_pending_offers.clear()

func begin_combat() -> void:
	_entity_rolls.clear()
	_recent.clear()
	_event_cursor = 0
	sync_combat()

func sync_combat() -> void:
	if _restoring():
		return
	var g = host()
	if g == null or g.combat == null:
		return
	var events: Array = g.combat.events
	if _event_cursor > events.size():
		_event_cursor = 0
		_recent.clear()
	for i in range(_event_cursor,events.size()):
		var ev: Dictionary = events[i]
		var kind: String = str(ev.get("type",""))
		if kind not in ["damage","attack","cast"]:
			continue
		var id: String = str(ev.get("dst" if kind=="damage" else "src",""))
		if not _recent.has(id):
			_recent[id] = {}
		_recent[id][kind] = int(ev.get("t",0))
	_event_cursor = events.size()
	if g.alt_forms_overlay!=null and g.alt_forms_overlay.is_node_ready():
		g.alt_forms_overlay.update_game_visuals()

func shiny_count() -> int:
	var count: int = 0
	for record in state.units.values():
		if bool(record.shiny):
			count += 1
	return count

func snapshot() -> Dictionary:
	return state.duplicate(true)

func persist() -> void:
	var g = host()
	if g != null:
		sync()
		g.last_offline_launch[AltFormsData.SAVE_KEY] = snapshot()

func _saved(saved_snapshot: Dictionary) -> Variant:
	var progress: Variant = saved_snapshot.get("progress",{})
	if not progress is Dictionary:
		return null
	var launch: Variant = progress.get("launch",{})
	if not launch is Dictionary:
		return null
	return launch.get(AltFormsData.SAVE_KEY)

func preflight(saved_snapshot: Dictionary) -> bool:
	var progress: Variant = saved_snapshot.get("progress",{})
	if not progress is Dictionary or not progress.get("launch",{}) is Dictionary:
		return false
	var launch: Dictionary = progress.get("launch",{})
	if not launch.has(AltFormsData.SAVE_KEY):
		return true
	return AltFormsData.validate_state(config,launch[AltFormsData.SAVE_KEY])

func after_restore(saved_snapshot: Dictionary) -> void:
	if not preflight(saved_snapshot):
		return
	var v: Variant = _saved(saved_snapshot)
	var g = host()
	_pending_offers.clear()
	_entity_rolls.clear()
	_recent.clear()
	_event_cursor = 0
	if v == null:
		_restoring_legacy = true
		start_match(int(g.lobby.rng.seed) if g!=null and g.lobby!=null else 1)
		_restoring_legacy = false
	else:
		state = AltFormsData.normalize(v)
		_last_stage = int(g.economy.round_number) if g!=null and g.economy!=null else -1
		_last_locked = g!=null and g.shop!=null and g.shop.locked
	changed.emit()

func restore_json(text: String) -> bool:
	var raw: Variant = AltFormsData.parse_json(text)
	if not AltFormsData.validate_state(config,raw):
		return false
	state = AltFormsData.normalize(raw)
	_pending_offers.clear()
	_entity_rolls.clear()
	_recent.clear()
	_event_cursor = 0
	var g = host()
	_last_stage = int(g.economy.round_number) if g!=null and g.economy!=null else -1
	_last_locked = g!=null and g.shop!=null and g.shop.locked
	changed.emit()
	return true
