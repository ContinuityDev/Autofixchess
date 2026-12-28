extends RefCounted
class_name TownEncountersModel
signal changed

class ShopAdapter extends ShopModel:
	func _init(p_board: BoardModel = null, seed: int = 1, p_config: Dictionary = {}) -> void:
		super(p_board if p_board != null else BoardModel.new(),seed,p_config)
	func can_refresh() -> bool:
		var t = TownEncountersModel.owner_of(self)
		return (t != null and t.has_free_reroll() and board.phase == BoardModel.PHASE_PICK) or super.can_refresh()
	func refresh() -> bool:
		var t = TownEncountersModel.owner_of(self)
		if t != null and t.has_free_reroll() and board.phase == BoardModel.PHASE_PICK:
			t.state.free_rerolls -= 1
			roll_all()
			refreshed.emit()
			return true
		return super.refresh()

class SpecialShopAdapter extends SpecialRulesModel.ShopAdapter:
	func _init(p_board: BoardModel = null, seed: int = 1, p_config: Dictionary = {}) -> void:
		super(p_board,seed,p_config)
	func can_refresh() -> bool:
		var t = TownEncountersModel.owner_of(self)
		return (t != null and t.has_free_reroll() and board.phase == BoardModel.PHASE_PICK) or super.can_refresh()
	func refresh() -> bool:
		var t = TownEncountersModel.owner_of(self)
		if t != null and t.has_free_reroll() and board.phase == BoardModel.PHASE_PICK:
			t.state.free_rerolls -= 1
			roll_all()
			refreshed.emit()
			return true
		return super.refresh()

class SaveAdapter extends LocalSaveModel:
	func _init() -> void:
		super({},null)
	func capture(game: Object = null) -> Dictionary:
		var t = TownEncountersModel.owner_of(self)
		if t != null:
			t.persist()
		return super.capture(game)
	func restore(snapshot: Dictionary, game: Object = null) -> bool:
		var t = TownEncountersModel.owner_of(self)
		if t != null and not t.preflight(snapshot):
			return false
		if not super.restore(snapshot,game):
			return false
		if t != null:
			t.after_restore(snapshot)
		return true

class SpecialSaveAdapter extends SpecialRulesModel.SaveAdapter:
	func _init() -> void:
		super()
	func capture(game: Object = null) -> Dictionary:
		var t = TownEncountersModel.owner_of(self)
		if t != null:
			t.persist()
		return super.capture(game)
	func restore(snapshot: Dictionary, game: Object = null) -> bool:
		var t = TownEncountersModel.owner_of(self)
		if t != null and not t.preflight(snapshot):
			return false
		if not super.restore(snapshot,game):
			return false
		if t != null:
			t.after_restore(snapshot)
		return true

static func owner_of(o: Object) -> Variant:
	if o == null or not o.has_meta("c5_town"):
		return null
	var ref = o.get_meta("c5_town")
	return ref.get_ref() if ref is WeakRef else null

var config: Dictionary = {}
var state: Dictionary = {}
var menu_open: bool = false
var status_message: String = ""
var _host: WeakRef
var _bonus_cache: Dictionary = {}
var _retrying: bool = false

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = TownEncountersData.load_config() if p_config.is_empty() else p_config
	state = TownEncountersData.initial_state()
	if p_host != null:
		_host = weakref(p_host)
		ensure_attached()
		if not in_menu():
			start_match()

func host() -> Object:
	return _host.get_ref() if _host != null else null

func in_menu() -> bool:
	var g = host()
	return g != null and g.offline_menu != null and g.offline_menu.menu_open

func has_free_reroll() -> bool:
	return bool(state.started) and int(state.free_rerolls) > 0

func _attach(o: Object, adapter: Script) -> void:
	if o == null:
		return
	if o.get_script() != adapter:
		var values: Dictionary = {}
		for p in o.get_property_list():
			if (int(p.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
				values[str(p.name)] = o.get(str(p.name))
		var connections: Array = []
		for sig in o.get_signal_list():
			connections.append_array(o.get_signal_connection_list(str(sig.name)))
		o.set_script(adapter)
		for key in values:
			o.set(key,values[key])
		for connection in connections:
			var signal_name: String = connection.signal.get_name()
			var callback: Callable = connection.callable
			if callback.is_valid() and o.has_signal(signal_name) and not o.is_connected(signal_name,callback):
				o.connect(signal_name,callback,int(connection.flags))
	o.set_meta("c5_town",weakref(self))

func ensure_attached() -> void:
	var g = host()
	if g == null:
		return
	if g.shop != null:
		_attach(g.shop,SpecialShopAdapter if g.special_rules_on else ShopAdapter)
		if not g.shop.refreshed.is_connected(_on_refresh):
			g.shop.refreshed.connect(_on_refresh)
		if not g.shop.unit_merged.is_connected(_on_merge):
			g.shop.unit_merged.connect(_on_merge)
		if not g.board.model.unit_sold.is_connected(g.shop.return_sold_unit):
			g.board.model.unit_sold.connect(g.shop.return_sold_unit)
		if not g.board.model.unit_sold.is_connected(_on_unit_sold):
			g.board.model.unit_sold.connect(_on_unit_sold)
		if not g.shop.merge.merged.is_connected(g.shop._on_merged):
			g.shop.merge.merged.connect(g.shop._on_merged)
	if g.local_save != null:
		_attach(g.local_save,SpecialSaveAdapter if g.special_rules_on else SaveAdapter)
	if g.emera != null and not g.emera.emera_gained.is_connected(_on_emera):
		g.emera.emera_gained.connect(_on_emera)

func _species(u: UnitData) -> String:
	return u.id.split("#")[0]

func start_match(seed_value: int = -1) -> void:
	var g = host()
	if seed_value < 0:
		seed_value = int(g.lobby.rng.seed) if g != null and g.lobby != null else 1
	state = TownEncountersData.initial_state()
	state.started = true
	state.seed = absi(seed_value) % 2147483647
	state.rng = int(TownEncountersData.seeded(int(state.seed),0,"rewards").v)
	_bonus_cache.clear()
	status_message = ""
	for u in (g.board.model.units.values() if g != null else []):
		for stat in TownEncountersData.STATS:
			if u.has_meta("c5_"+stat):
				u.remove_meta("c5_"+stat)
	ensure_attached()
	enter_stage(int(g.economy.round_number) if g != null and g.economy != null else 1)

func candidates(tier: String) -> Array:
	var g = host()
	var order: Array = [tier]
	for fallback in ["Epic","Rare","Uncommon","Common","Ultra"]:
		if fallback not in order:
			order.append(fallback)
	for t in order:
		var pool: Array = []
		var source: Array = TownEncountersData.base_candidates(config,str(t)) if g == null else config.units.keys()
		source.sort()
		for id in source:
			if str(config.units[id].tier) != str(t):
				continue
			if g == null or (t == "Unique" and g.unique_on and g.unique_config.get("species",{}).has(id)) or (t != "Unique" and g.shop != null and g.shop.config.unit_tiers.has(id)):
				pool.append(id)
		if not pool.is_empty():
			return pool
	return []

func owned_units(deployed_only: bool = false) -> Array:
	var g = host()
	var out: Array = []
	if g == null or g.board == null:
		return out
	for u in g.board.model.units.values():
		if deployed_only and u.position_y <= 0:
			continue
		if config.units.has(_species(u)) or u.can_be_placed and u.counts_for_team_size:
			out.append(u)
	return out

func _types(id: String) -> Array:
	var g = host()
	if g != null:
		return g.synergy_config.get("species_types",{}).get(id,config.units.get(id,{}).get("types",[]))
	return config.units.get(id,{}).get("types",[])

func top_types(count: int = 3) -> Array:
	var units: Array = owned_units(true)
	if units.is_empty():
		units = owned_units()
	var counts: Dictionary = {}
	for u in units:
		for t in _types(_species(u)):
			counts[t] = int(counts.get(t,0)) + 1
	var keys: Array = counts.keys()
	keys.sort_custom(func(a,b): return int(counts[a]) > int(counts[b]) if int(counts[a]) != int(counts[b]) else str(a) < str(b))
	return keys.slice(0,count)

func _event(id: String, stage: int, offers: Array) -> Dictionary:
	return {"id":id,"stage":stage,"resolved":false,"offers":offers}

func _draw(n: int) -> int:
	var r: Dictionary = {"v":int(state.rng)}
	var result: int = TownEncountersData.next_int(r,n)
	state.rng = int(r.v)
	return result

func _pick(a: Array) -> Variant:
	return "" if a.is_empty() else a[_draw(a.size())]

func _sample(a: Array, n: int) -> Array:
	var r: Dictionary = {"v":int(state.rng)}
	var result: Array = TownEncountersData.sample(r,a,n)
	state.rng = int(r.v)
	return result

func _preferred(pool: Array, types: Array) -> Array:
	var out: Array = []
	for id in pool:
		for t in types:
			if t in _types(str(id)):
				out.append(id)
				break
	return pool if out.is_empty() else out

func encounter_event(id: String, stage: int) -> Dictionary:
	if not config.encounters.has(id):
		return {}
	var d: Dictionary = config.encounters[id]
	var offers: Array = []
	var r: Dictionary = TownEncountersData.seeded(int(state.seed),stage,"encounter_"+id)
	match str(d.mode):
		"claim": offers.append(TownEncountersData.offer("claim",id,int(d.price)))
		"items":
			if d.pool == "egg":
				offers.append(TownEncountersData.offer("egg","egg",int(d.price)))
			else:
				var pool: Array = config.pools.get(d.pool,[]).duplicate()
				var picked: Array = []
				if id == "kecleon":
					var preferred: Array = []
					var types: Array = top_types(3)
					var grants: Dictionary = {"miracle_seed":"GRASS","mystic_water":"WATER","charcoal":"FIRE","magnet":"ELECTRIC","never_melt_ice":"ICE","dawn_stone":"FAIRY","water_stone":"WATER","thunder_stone":"ELECTRIC","fire_stone":"FIRE","moon_stone":"DARK","dusk_stone":"GHOST","leaf_stone":"GRASS","ice_stone":"ICE"}
					for item in pool:
						if grants.get(item,"") in types:
							preferred.append(item)
					picked = TownEncountersData.sample(r,preferred,3)
					for item in picked:
						pool.erase(item)
				picked.append_array(TownEncountersData.sample(r,pool,3-picked.size()))
				for item in picked:
					offers.append(TownEncountersData.offer("item",str(item),int(d.price)))
		"units":
			for species in TownEncountersData.sample(r,candidates(str(d.pool)),3):
				offers.append(TownEncountersData.offer("unit",str(species),int(d.price)))
	return _event(id,stage,offers)

func _current_area() -> String:
	var g = host()
	return str(g.area.current_area_id) if g != null and g.area != null else ""

func enter_stage(stage: int) -> bool:
	if stage <= int(state.stage) or config.is_empty():
		return false
	state.stage = stage
	state.elapsed_ms = 0
	for k in TownEncountersData.EVENTS:
		state[k] = {}
	var retain: Array = []
	for w in state.wanderers:
		if w.type == "OUTLAW":
			w.delay_ms = 0
			retain.append(w)
	state.wanderers = retain
	var gifts: Array = TownEncountersData.gift_offers(config,int(state.seed),stage,state.gifts_given)
	if not gifts.is_empty():
		state.gift = _event("gift",stage,gifts)
	var g = host()
	var special: bool = g != null and g.special_rules_on and g.special_rules != null and str(g.special_rules.state.get("active","NONE")) != "NONE"
	var id: String = TownEncountersData.select_encounter(config,int(state.seed),stage,state.seen,special)
	if not id.is_empty():
		force_encounter(id)
	if TownEncountersData.has_int(config.portal_stages,stage):
		state.portal = _event("portal",stage,TownEncountersData.portal_offers(config,int(state.seed),stage,_current_area()))
	if TownEncountersData.has_int(config.item_carousel_stages,stage):
		var offers: Array = []
		var r: Dictionary = TownEncountersData.seeded(int(state.seed),stage,"carousel")
		for item in TownEncountersData.sample(r,config.pools[config.carousel.pool],int(config.carousel.count)):
			offers.append(TownEncountersData.offer("item",str(item)))
		if int(state.rotation) == -1:
			offers.reverse()
		state.carousel = _event("carousel",stage,offers)
	_complete_training()
	_spawn_stage_wanderers(stage)
	_check_treasure()
	retry_pending()
	_publish()
	return true

func force_encounter(id: String) -> bool:
	if not config.encounters.has(id):
		return false
	state.encounter = encounter_event(id,int(state.stage))
	if id not in state.seen:
		state.seen.append(id)
	if id in ["marowak","dusknoir"]:
		state.encounter.resolved = true
		for effect in config.encounters[id].effects:
			_apply_effect(effect,id)
	_publish()
	return true

func _delay(r: Dictionary) -> int:
	return int(config.wanderers.delay_min_ms) + TownEncountersData.next_int(r,int(config.wanderers.delay_max_ms)-int(config.wanderers.delay_min_ms)+1)

func _spawn_stage_wanderers(stage: int) -> void:
	var r: Dictionary = TownEncountersData.seeded(int(state.seed),stage,"wanderers")
	var w: Dictionary = config.wanderers
	if TownEncountersData.next_int(r,1000) < int(w.unown_chance_per_mille):
		var id: String = "unown_"+char(97+TownEncountersData.next_int(r,26))
		var shiny: bool = TownEncountersData.next_int(r,1000) < int(w.shiny_chance_per_mille)
		spawn_wanderer("UNOWN",id,shiny,_delay(r))
	if int(state.outlaw_stage) > 0:
		if stage >= int(state.outlaw_stage):
			spawn_wanderer("OUTLAW","drowzee",false,_delay(r))
			state.outlaw_stage = 0
		elif TownEncountersData.next_int(r,100) < stage*4:
			spawn_wanderer("DIALOG","magnezone",false,_delay(r),"Keep looking for Drowzee.")
		else:
			for i in range(1+TownEncountersData.next_int(r,3)):
				spawn_wanderer("DIALOG","magnemite",false,_delay(r),"The outlaw is still nearby.")
	if stage >= int(w.catchable_stages_min) and TownEncountersData.next_int(r,1000) < int(w.catchable_chance_per_mille):
		var pool: Array = candidates("Common" if stage < 10 else ("Uncommon" if stage < 20 else "Rare"))
		if not pool.is_empty():
			var species: String = str(TownEncountersData.pick(r,pool))
			spawn_wanderer("CATCHABLE",species,false,_delay(r))
	if TownEncountersData.has_int(config.portal_stages,stage):
		spawn_wanderer("DIALOG","chatot",false,0,"Choose a region in the Town tab.")
	if stage % int(config.spells.stage_interval) == 0:
		spawn_wanderer("UNOWN_SPELL","unown_a",false,_delay(r))

func spawn_wanderer(kind: String, species: String, shiny: bool = false, delay_ms: int = 0, data: String = "") -> String:
	if kind not in TownEncountersData.WANDERER_TYPES or (not config.units.has(species) and not config.wanderers.art.has(species)):
		return ""
	var id: String = "wanderer_%d" % int(state.next_wanderer)
	state.next_wanderer += 1
	state.wanderers.append({"id":id,"type":kind,"species":species,"shiny":shiny,"behavior":kind,"data":data,"delay_ms":maxi(0,delay_ms)})
	return id

func visible_wanderers() -> Array:
	var out: Array = []
	for w in state.wanderers:
		if int(w.delay_ms) <= int(state.elapsed_ms):
			out.append(w)
	return out.slice(0,int(config.wanderers.max_active))

func _preparation_unpaused() -> bool:
	var g = host()
	if not can_act() or menu_open:
		return false
	if g == null:
		return true
	for modal in [g.pause_menu,g.local_save,g.bot_editor,g.team_planner,g.special_rules]:
		if modal != null and modal.menu_open:
			return false
	if g.stage_timer != null:
		for reason in g.stage_timer.pause_reasons():
			if reason != "offline_timers_off":
				return false
	return not ((g.area != null and g.area.is_open()) or g.is_carousel_open() or g.is_additional_picks_open() or g.is_unique_pick_open())

func advance(ms: int) -> void:
	if _preparation_unpaused() and ms > 0:
		var before: Array = visible_wanderers()
		state.elapsed_ms += ms
		if not TownEncountersData.same(before,visible_wanderers()):
			_publish()

func can_act() -> bool:
	var g = host()
	return bool(state.started) and (g == null or (not in_menu() and not g._game_over_visible() and not g._lobby_ended() and g.board.model.phase == BoardModel.PHASE_PICK))

func choose(event_key: String, index: int) -> bool:
	if not can_act() or event_key not in TownEncountersData.EVENTS:
		return false
	var e: Dictionary = state[event_key]
	if e.is_empty() or bool(e.resolved) or index < 0 or index >= e.offers.size():
		return false
	var o: Dictionary = e.offers[index]
	var g = host()
	var price: int = int(o.price)
	if g != null and int(g.board.model.gold) < price:
		status_message = "Not enough gold."
		changed.emit()
		return false
	if g == null and price > 0:
		return false
	ensure_attached()
	e.resolved = true
	if g != null:
		g.board.model.gold -= price
	match str(o.kind):
		"gift":
			state.gifts_given.append(o.id)
			for effect in config.gifts[o.id].effects:
				_apply_effect(effect,str(o.id))
		"claim":
			for effect in config.encounters[o.id].effects:
				_apply_effect(effect,str(o.id))
		"item": _queue_item(str(o.id))
		"unit": _queue("unit",str(o.id),int(o.stars))
		"egg": _queue_special("egg")
		"portal":
			var a: Dictionary = TownEncountersData.area(config,str(o.id))
			if g != null and g.area != null:
				g.area.current_area_id = str(o.id)
				g.area.history.append(str(o.id))
				g.area.area_picked.emit(str(o.id))
				g.area.state_changed.emit()
			if event_key != "travel":
				_queue_species("Common" if int(state.stage) < 10 else ("Rare" if int(state.stage) < 20 else "Epic"),1,a.synergies)
	status_message = TownEncountersData.describe(config,o).name + " received."
	retry_pending()
	_check_treasure()
	_publish(true)
	return true

func decline(event_key: String) -> bool:
	if not can_act() or event_key not in TownEncountersData.EVENTS:
		return false
	var e: Dictionary = state[event_key]
	if e.is_empty() or bool(e.resolved):
		return false
	e.resolved = true
	status_message = "Offer declined."
	_publish()
	return true

func _bonus(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for stat in TownEncountersData.STATS:
		if int(d.get(stat,0)) != 0:
			out[stat] = int(d[stat])
	return out

func _read_bonus(u: UnitData) -> Dictionary:
	var out: Dictionary = {}
	for stat in TownEncountersData.STATS:
		if u.has_meta("c5_"+stat):
			out[stat] = int(u.get_meta("c5_"+stat))
	return out

func add_bonus(u: UnitData, bonus: Dictionary) -> void:
	if u == null:
		return
	for stat in TownEncountersData.STATS:
		if bonus.has(stat):
			u.set_meta("c5_"+stat,int(u.get_meta("c5_"+stat,0))+int(bonus[stat]))
	_bonus_cache[u.id] = _read_bonus(u)

func _cache_bonuses() -> void:
	_bonus_cache.clear()
	for u in owned_units():
		_bonus_cache[u.id] = _read_bonus(u)

func _on_unit_sold(u: UnitData) -> void:
	_bonus_cache.erase(u.id)
	var keep: Array = []
	for entry in state.training:
		if entry.unit != u.id:
			keep.append(entry)
	state.training = keep

func _on_merge(event: Dictionary) -> void:
	var g = host()
	if g == null:
		return
	var survivor: String = str(event.unit_id)
	var u: UnitData = g.board.model.get_unit(survivor)
	var total: Dictionary = {}
	for id in event.consumed:
		var bonus: Dictionary = _bonus_cache.get(id,{})
		for stat in bonus:
			total[stat] = int(total.get(stat,0))+int(bonus[stat])
		_bonus_cache.erase(id)
		for t in state.training:
			if t.unit == id:
				t.unit = survivor
	add_bonus(u,total)
	persist()

func _queue(kind: String, id: String, stars: int = 1, bonus: Dictionary = {}) -> void:
	if not id.is_empty():
		state.pending.append({"kind":kind,"id":id,"stars":stars,"bonus":_bonus(bonus)})

func _queue_item(id: String) -> void:
	var g = host()
	if config.berries.has(id):
		if g != null and g.berries_on and g.berries != null and g.berries.pouch.size() < g.berries.capacity():
			g.berries.pouch.append(id)
		else:
			_gold(1)
	elif config.items.has(id):
		_queue("item",id)

func _queue_species(tier: String, stars: int, types: Array = [], bonus: Dictionary = {}, prefer: String = "") -> void:
	var pool: Array = candidates(tier)
	var id: String = prefer if prefer in pool else str(_pick(_preferred(pool,types)))
	if not id.is_empty():
		_queue("unit",id,1 if config.units[id].tier == "Unique" else stars,bonus)

func _queue_hatch(bonus: Dictionary = {}) -> void:
	var g = host()
	var pool: Array = config.hatch.duplicate()
	if g != null:
		pool = pool.filter(func(id): return g.shop.config.unit_tiers.has(id))
	_queue("unit",str(_pick(pool)),1,bonus)

func _queue_special(kind: String) -> void:
	var g = host()
	if g != null and g.eggs_on and g.eggs != null:
		_queue(kind,kind,3 if kind == "melmetal" else 1)
	else:
		match kind:
			"egg","golden_egg": _queue_hatch()
			"ditto": _queue_copy()
			"melmetal": _queue_species("Ultra",3,top_types(2))

func _queue_copy() -> void:
	var pool: Array = []
	for u in owned_units():
		if config.units.has(_species(u)):
			pool.append(u)
	if not pool.is_empty():
		var u: UnitData = _pick(pool)
		_queue("unit",_species(u))
	else:
		_queue_species("Common",1)

func _deliver(r: Dictionary) -> bool:
	var g = host()
	if g == null:
		return false
	var id: String = str(r.id)
	if r.kind == "item":
		return g.inventory.add(id)
	var x: int = g.shop.bench_slot()
	if x < 0:
		return false
	if r.kind in ["egg","golden_egg"]:
		if g.eggs == null:
			return false
		return not str(g.eggs.create_egg(g.board.model,r.kind == "golden_egg")).is_empty()
	var u: UnitData
	var uid: String = EggModel.next_id(g.board.model,id)
	if r.kind in ["ditto","melmetal"]:
		if not g.eggs_on:
			return false
		u = EggData.make_unit(g.eggs_config,id,uid,x,0)
	elif config.units.get(id,{}).get("tier") == "Unique":
		if not g.unique_on:
			return false
		uid = g._unique_grant(id)
		u = g.board.model.get_unit(uid)
		if u == null:
			return false
		add_bonus(u,r.bonus)
		return true
	else:
		if not g.shop.config.unit_tiers.has(id):
			return false
		u = UnitData.new(uid,TownEncountersData.unit_name(config,id,int(r.stars)),g.shop.tier_of(id),int(r.stars),x,0)
	if u == null or not g.board.model.add_unit(u):
		return false
	add_bonus(u,r.bonus)
	if r.kind == "unit":
		var ev: Array = g.shop.merge.try_merge(id)
		uid = g.shop._surviving_id(uid,ev)
	g.shop.unit_bought.emit(uid)
	return true

func retry_pending() -> void:
	if _retrying or not can_act() or host() == null:
		return
	_retrying = true
	ensure_attached()
	var waiting: Array = []
	for r in state.pending:
		if not _deliver(r):
			waiting.append(r)
	var changed_count: bool = waiting.size() != state.pending.size()
	state.pending = waiting
	_retrying = false
	if changed_count:
		_publish(true)

func _gold(n: int) -> void:
	var g = host()
	if g != null:
		g.board.model.gold = maxi(0,int(g.board.model.gold)+n)

func _team_bonus(bonus: Dictionary) -> void:
	for u in owned_units():
		add_bonus(u,bonus)

func _random_bonus(bonus: Dictionary, deployed: bool = false) -> void:
	var units: Array = owned_units(deployed)
	if not units.is_empty():
		add_bonus(_pick(units),bonus)

func _items(pool: String, n: int) -> void:
	var choices: Array = config.pools.get(pool,[])
	if choices.is_empty():
		return
	var picked: Array = _sample(choices,n)
	while picked.size() < n:
		picked.append(_pick(choices))
	for id in picked:
		_queue_item(str(id))

func _train(bonus: Dictionary, delay: int) -> void:
	var units: Array = owned_units(true)
	if units.is_empty():
		units = owned_units()
	if not units.is_empty():
		var u: UnitData = _pick(units)
		state.training.append({"unit":u.id,"due":int(state.stage)+delay,"bonus":_bonus(bonus)})

func _complete_training() -> void:
	var keep: Array = []
	var g = host()
	for t in state.training:
		if int(t.due) > int(state.stage):
			keep.append(t)
		elif g != null:
			add_bonus(g.board.model.get_unit(str(t.unit)),t.bonus)
	state.training = keep

func _refresh_type() -> void:
	var g = host()
	if g == null:
		return
	var types: Array = top_types(1)
	g.shop._return_offers()
	for i in range(g.shop.slots.size()):
		var pool: Array = []
		for id in g.shop.pool:
			if int(g.shop.pool[id]) > 0 and not types.is_empty() and types[0] in _types(str(id)):
				pool.append(id)
		pool.sort()
		if pool.is_empty():
			g.shop.slots[i] = g.shop._roll_one()
		else:
			var id: String = str(_pick(pool))
			g.shop.slots[i] = id
			g.shop.pool[id] -= 1
	g.shop.refreshed.emit()

func _apply_effect(e: Dictionary, source: String = "") -> void:
	var g = host()
	var n: int = int(e.get("count",e.get("amount",1)))
	var b: Dictionary = _bonus(e)
	match str(e.type):
		"gold": _gold(n)
		"income": state.income += n
		"items": _items(str(e.pool),n)
		"item": _queue_item(str(e.id))
		"sweets":
			for i in range(n):
				_random_bonus(b)
		"team": _team_bonus(b)
		"random": _random_bonus(b)
		"gems":
			for t in top_types(n):
				for u in owned_units():
					if t in _types(_species(u)):
						add_bonus(u,b)
		"xp":
			if g != null:
				for i in range(n):
					if int(g.board.model.level) >= int(g.economy.config.max_level):
						_gold(1)
					else:
						g.economy.add_xp(1)
		"emera":
			if g != null and g.emera != null:
				g.emera.grant(n)
			else:
				_gold(5*n)
		"heal","heal_uncapped":
			if g != null:
				g.player_life = maxi(int(g.player_life),mini(100,int(g.player_life)+n)) if e.type == "heal" else int(g.player_life)+n
		"ticket": state.tickets[e.ticket] += n
		"rerolls": state.free_rerolls += n
		"refresh":
			state.rotation = -int(state.rotation)
			if not state.carousel.is_empty():
				state.carousel.offers.reverse()
			if g != null:
				g.shop.roll_all()
				g.shop.refreshed.emit()
		"refresh_type": _refresh_type()
		"unit": _queue_species(str(e.tier),int(e.stars),top_types(1),{},"azurill" if source == "azurill" else "")
		"copy": _queue_copy()
		"ditto": _queue_special("ditto")
		"hatch":
			if _draw(100) < int(e.get("chance",0)):
				_queue_special("golden_egg")
			else:
				for i in range(n):
					_queue_hatch(b)
		"legendary": _queue_special("melmetal")
		"evolve":
			var pool: Array = []
			for u in owned_units(true):
				if u.stars < 3 and g != null and _species(u) not in g.evolution_config.get("no_merge",[]):
					pool.append(u)
			if pool.is_empty():
				_random_bonus(config.rules.star_fallback,true)
			else:
				var u: UnitData = _pick(pool)
				u.stars += 1
				u.unit_name = TownEncountersData.unit_name(config,_species(u),u.stars)
				g.shop.merge.try_merge(_species(u))
		"train": _train(b,int(e.delay))
		"dojo":
			var bonus: Dictionary = {}
			for row in config.rules.dojo:
				if int(row.stage) <= int(state.stage):
					bonus = _bonus(row)
			_train(bonus,int(config.rules.dojo_delay))
		"treasure": state.flags.treasure = 1
		"next_fight": state.flags.picnic = 1
		"outlaw":
			var start: int = maxi(int(config.wanderers.outlaw_min),int(state.stage)+1)
			state.outlaw_stage = start+_draw(maxi(1,int(config.wanderers.outlaw_max)-start+1))
		"skip":
			var stage: int = int(state.stage)+n
			if g != null:
				g.economy.round_number = stage
				if g.lobby != null:
					g.lobby.advance_stage(stage)
				if g.stage_timer != null:
					g._begin_pick_timer()
			enter_stage(stage)
		"flag":
			state.flags[e.flag] = 2 if e.flag == "dusknoir" else 1
			if e.flag == "mission":
				state.flags.mission_wins = 0

func _check_treasure() -> void:
	var g = host()
	if int(state.flags.treasure) == 0 or g == null or int(g.player_life) > int(config.rules.treasure_life):
		return
	state.flags.treasure = 0
	var sum: int = 0
	for row in config.rules.treasure:
		sum += int(row.weight)
	var roll: int = _draw(sum)
	var reward: String = ""
	for row in config.rules.treasure:
		roll -= int(row.weight)
		if roll < 0:
			reward = str(row.id)
			break
	match reward:
		"gold": _gold(10)
		"mushrooms": _team_bonus({"hp":30,"atk":2})
		"sweets":
			for i in range(5):
				_random_bonus({"hp":10,"atk":1})
		"itemComponents": _items("components",4)
		"componentsAndTickets":
			_items("components",2)
			state.tickets.exchange += 1
			state.tickets.recycle += 1
		"craftableItems": _items("crafted",2)
		"goldBow": _team_bonus({"atk":5})
	spawn_wanderer("DIALOG","xatu",false,0,"Your treasure box opened!")

func interact(wanderer_id: String) -> bool:
	if not can_act():
		return false
	for w in visible_wanderers():
		if w.id != wanderer_id:
			continue
		state.wanderers.erase(w)
		match str(w.type):
			"CATCHABLE": _queue("unit",str(w.species))
			"UNOWN": state.shards += int(config.wanderers.shiny_unown_shards if w.shiny else config.wanderers.unown_shards)
			"UNOWN_SPELL": state.flags.spell = 1
			"OUTLAW": _gold(int(config.wanderers.outlaw_gold))
			"DIALOG": status_message = str(w.data)
		if w.type != "DIALOG":
			status_message = "Wanderer reward received."
		retry_pending()
		_publish(true)
		return true
	return false

func reroll() -> bool:
	var g = host()
	if not can_act() or g == null:
		return false
	ensure_attached()
	return g.shop.refresh()

func _on_refresh() -> void:
	if int(state.flags.spoink) > 0 and _draw(3) == 0:
		state.flags.spoink = 0
		_gold(int(config.spoink_gold))
		status_message = "Spoink found its pearl!"
	_publish(true)

func ticket_target(ticket: String) -> int:
	var g = host()
	if g == null or ticket not in ["exchange","recycle"]:
		return -1
	var indices: Array = []
	if int(g.inventory.selected_index) >= 0 and int(g.inventory.selected_index) < g.inventory.items.size():
		indices.append(int(g.inventory.selected_index))
	for i in range(g.inventory.items.size()):
		if i not in indices:
			indices.append(i)
	for i in indices:
		var d: Dictionary = config.items.get(g.inventory.items[i],{})
		if not d.is_empty() and (ticket == "exchange" or d.get("recipe",[]).size() == 2):
			return int(i)
	return -1

func use_ticket(ticket: String) -> bool:
	if not can_act() or not state.tickets.has(ticket) or int(state.tickets[ticket]) <= 0:
		return false
	var g = host()
	if ticket == "passport":
		if not state.travel.is_empty() and not bool(state.travel.resolved):
			return false
		state.travel = _event("travel",int(state.stage),TownEncountersData.portal_offers(config,int(state.seed),int(state.stage),_current_area(),"travel"))
	else:
		var index: int = ticket_target(ticket)
		if index < 0 or g == null:
			return false
		var id: String = str(g.inventory.items[index])
		if ticket == "exchange":
			var pool: Array = []
			for k in config.items:
				if k != id and config.items[k].kind == config.items[id].kind:
					pool.append(k)
			pool.sort()
			if pool.is_empty():
				return false
			g.inventory.items[index] = str(_pick(pool))
			g.inventory.changed.emit()
		else:
			g.inventory.remove_at(index)
			for item in config.items[id].recipe:
				_queue_item(str(item))
	state.tickets[ticket] -= 1
	retry_pending()
	_publish(true)
	return true

func exchange_shards() -> bool:
	var cost: int = int(config.shard_exchange.cost)
	if not can_act() or int(state.shards) < cost:
		return false
	state.shards -= cost
	_gold(int(config.shard_exchange.gold))
	_publish(true)
	return true

func prepare_combat() -> void:
	var g = host()
	if g == null or g.combat == null:
		return
	if g.eggs_on:
		EggData.inject_species(g.eggs_config,g.combat)
	if g.unique_on:
		UniqueData.inject_species(g.unique_config,g.combat)

func begin_combat() -> void:
	var g = host()
	if g == null or g.combat == null:
		return
	var wild: bool = bool(g._pve_round_active) or (g.lobby != null and not (g.lobby.config.get("pve_rounds",{}) as Dictionary).get(str(int(state.stage)),{}).is_empty())
	for e in g.combat.entities:
		if e.team == 0:
			var u: UnitData = g.board.model.get_unit(e.id)
			if u != null:
				var b: Dictionary = _read_bonus(u)
				e.max_hp += int(b.get("hp",0))
				e.hp += int(b.get("hp",0))
				for stat in ["atk","ap","def","spe_def","speed"]:
					e.set(stat,int(e.get(stat))+int(b.get(stat,0)))
			if int(state.flags.picnic) > 0:
				e.hp += 30
				e.max_hp += 30
				e.atk += 3
			if int(state.flags.spell) > 0:
				e.shield += int(config.spells.shield)
		elif wild and int(state.flags.marowak) > 0:
			var hp: int = roundi(float(e.max_hp)*float(config.rules.marowak_hp_percent)/100.0)
			e.hp += hp
			e.max_hp += hp
			e.atk += int(config.rules.marowak_atk)
	state.flags.picnic = 0
	state.flags.spell = 0
	if wild:
		state.flags.marowak = 0
	persist()

func _on_emera(amount: int) -> void:
	var g = host()
	if g != null and int(state.flags.dusknoir) > 0:
		g.emera.emera = maxi(0,int(g.emera.emera)-amount)

func after_round(completed_stage: int) -> void:
	if completed_stage <= int(state.last_completed):
		return
	state.last_completed = completed_stage
	var g = host()
	_gold(int(state.income))
	if g != null and g.combat != null and g.combat.result == "WIN":
		if int(state.flags.leader) > 0:
			_gold(int(config.rules.leader_gold))
			state.flags.leader = 0
		if int(state.flags.mission) > 0:
			state.flags.mission_wins += 1
			if int(state.flags.mission_wins) >= int(config.rules.mission_wins):
				_gold(int(config.rules.mission_gold))
				state.flags.mission = 0
		if int(state.flags.amulet) > 0:
			_gold(int(config.meowth_gold))
	if g != null and int(state.flags.amulet) > 0:
		# The base round has already paid its income when Main invokes C5.
		var base: int = int(g.economy.config.income.base)
		var streak: int = 0 if g._pve_round_active else int(g.economy.streak_bonus())
		var threshold: int = int(g.economy.config.income.interest_per_gold)
		if int(g.board.model.gold)-int(state.income)-(int(config.meowth_gold) if g.combat != null and g.combat.result == "WIN" else 0) >= base+streak+threshold+1:
			_gold(-1)
	state.flags.dusknoir = maxi(0,int(state.flags.dusknoir)-1)
	enter_stage(int(g.economy.round_number) if g != null else completed_stage+1)

func sync(delta: float = 0.0) -> void:
	ensure_attached()
	var g = host()
	if in_menu():
		return
	if not bool(state.started):
		start_match()
	if g != null and can_act():
		if int(g.economy.round_number) > int(state.stage):
			enter_stage(int(g.economy.round_number))
		if _preparation_unpaused():
			advance(roundi(maxf(delta,0.0)*1000.0))
		retry_pending()
		_check_treasure()
		_cache_bonuses()
	persist()

func before_fight() -> void:
	ensure_attached()
	retry_pending()
	_cache_bonuses()
	persist()

func pending_count() -> int:
	return state.pending.size()

func snapshot() -> Dictionary:
	return state.duplicate(true)

func persist() -> void:
	var g = host()
	if g != null:
		g.last_offline_launch[TownEncountersData.SAVE_KEY] = snapshot()

func preflight(saved_snapshot: Dictionary) -> bool:
	var progress: Variant = saved_snapshot.get("progress",{})
	if not progress is Dictionary or not progress.get("launch",{}) is Dictionary:
		return false
	var launch: Dictionary = progress.get("launch",{})
	return not launch.has(TownEncountersData.SAVE_KEY) or TownEncountersData.validate_state(config,launch[TownEncountersData.SAVE_KEY])

func after_restore(saved_snapshot: Dictionary) -> void:
	var launch: Dictionary = saved_snapshot.get("progress",{}).get("launch",{})
	if launch.has(TownEncountersData.SAVE_KEY):
		state = TownEncountersData.normalize(launch[TownEncountersData.SAVE_KEY])
		_cache_bonuses()
	else:
		start_match()
	ensure_attached()
	_publish()

func restore_json(text: String) -> bool:
	var s: Variant = TownEncountersData.parse_json(text)
	if not TownEncountersData.validate_state(config,s):
		return false
	state = TownEncountersData.normalize(s)
	_cache_bonuses()
	_publish(true)
	return true

func _publish(refresh_game: bool = false) -> void:
	persist()
	var g = host()
	if refresh_game and g != null:
		g.board.refresh()
		g._refresh_hud()
	changed.emit()
