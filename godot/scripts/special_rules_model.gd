extends RefCounted
class_name SpecialRulesModel

static func owner_of(o: Object) -> Variant:
	if o == null or not o.has_meta("c7_rules"):
		return null
	var ref: WeakRef = o.get_meta("c7_rules")
	return ref.get_ref()

# Adapters retain the original object's identity, fields, and signal connections.
# Only the selected rule changes virtual-method behavior.
class BoardAdapter extends BoardModel:
	func max_team_size() -> int:
		var r = SpecialRulesModel.owner_of(self)
		return mini(24,super.max_team_size()+int(r.param("team_size_bonus",3))) if r != null and r.is_rule("CROWDED") else super.max_team_size()

	func try_drop(unit_id: String, x: int, y: int) -> bool:
		var a: UnitData = get_unit(unit_id)
		var b: UnitData = get_unit_at(x,y)
		var ay: int = a.position_y if a != null else -1
		var by: int = b.position_y if b != null else -1
		var ok: bool = super.try_drop(unit_id,x,y)
		var r = SpecialRulesModel.owner_of(self)
		if ok and r != null and r.is_rule("SLAMINGO"):
			if a != null and ay > 0 and a.position_y == 0:
				r.drop_items(a)
			if b != null and by > 0 and b.position_y == 0:
				r.drop_items(b)
		return ok

	func sell(unit_id: String) -> bool:
		var u: UnitData = get_unit(unit_id)
		var r = SpecialRulesModel.owner_of(self)
		if u != null and r != null and r.is_rule("DITTO_PARTY") and SpecialRulesData.species_of(unit_id) == "ditto":
			return false
		var before: int = gold
		var ok: bool = super.sell(unit_id)
		if ok and r != null and r.is_rule("FREE_MARKET") and SpecialRulesData.species_of(unit_id) not in ["egg","golden_egg"]:
			gold = before
		return ok

	func remove_unit(unit_id: String) -> bool:
		var r = SpecialRulesModel.owner_of(self)
		var u: UnitData = get_unit(unit_id)
		if r != null and u != null and (r.is_rule("GO_BIG_OR_GO_HOME") or r.is_rule("CHOSEN_ONES")):
			r.remember_removed(u)
		return super.remove_unit(unit_id)

class ShopAdapter extends ShopModel:
	func _init(p_board: BoardModel = null, seed: int = 1, p_config: Dictionary = {}) -> void:
		super(p_board if p_board != null else BoardModel.new(),seed,p_config)

	func cost_of(species_id: String) -> int:
		var r = SpecialRulesModel.owner_of(self)
		return int(r.param("buy_price",0)) if r != null and r.is_rule("FREE_MARKET") else super.cost_of(species_id)

	func _roll_one() -> String:
		var id: String = super._roll_one()
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("HIGH_ROLLER"):
			r.roll_high()
		return id

	func roll_all() -> void:
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("HIGH_ROLLER"):
			r.state.high_offer = {}
		super.roll_all()

	func next_round() -> void:
		var r = SpecialRulesModel.owner_of(self)
		var saved: Dictionary = {}
		if r != null and r.is_rule("HIGH_ROLLER") and locked:
			saved = r.state.high_offer.duplicate(true)
		super.next_round()
		if not saved.is_empty():
			r.state.high_offer = saved

	func grant_unit(species: String, take_from_pool: bool = true) -> String:
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("CHOSEN_ONES"):
			var g = r.host()
			if g != null and g._additional_granting and not take_from_pool:
				return r.grant_chosen(species)
		return super.grant_unit(species,take_from_pool)

class EconomyAdapter extends EconomyModel:
	func _init(p_board: BoardModel = null, p_config: Dictionary = {}) -> void:
		super(p_board if p_board != null else BoardModel.new(),p_config)

	func interest() -> int:
		var r = SpecialRulesModel.owner_of(self)
		return int(r.param("max_interest",0)) if r != null and r.is_rule("BLOOD_MONEY") else super.interest()

class EggAdapter extends EggModel:
	func _init(seed: int = 1, p_config: Dictionary = {}) -> void:
		super(seed,p_config)

	func roll_offer(round_number: int, owns: bool, manual: bool, locked: bool) -> void:
		super.roll_offer(round_number,owns,manual,locked)
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("DITTO_PARTY") and offer == "ditto":
			offer = ""

	func buy_offer(board: BoardModel) -> String:
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("DITTO_PARTY") and offer == "ditto":
			return ""
		if r == null or not r.is_rule("FREE_MARKET"):
			return super.buy_offer(board)
		var prior: Dictionary = config
		config = prior.duplicate(true)
		config.prices.buy[offer] = 0
		var id: String = super.buy_offer(board)
		config = prior
		return id

class AdditionalAdapter extends AdditionalPicksModel:
	func _init() -> void:
		super(1,{})

	func is_pick_stage(p_stage: int) -> bool:
		var r = SpecialRulesModel.owner_of(self)
		if r != null and r.is_rule("EVERYONE_IS_HERE"):
			return p_stage == r.opening_pick and p_stage not in r.state.every_stage and super.is_pick_stage(p_stage)
		return super.is_pick_stage(p_stage)

class SaveAdapter extends LocalSaveModel:
	func _init() -> void:
		super({},null)

	func capture(game: Object = null) -> Dictionary:
		var r = SpecialRulesModel.owner_of(self)
		if r != null:
			r.persist()
		return super.capture(game)

	func restore(snapshot: Dictionary, game: Object = null) -> bool:
		var r = SpecialRulesModel.owner_of(self)
		if r == null:
			return super.restore(snapshot,game)
		var progress: Variant = snapshot.get("progress",{})
		if not progress is Dictionary or not progress.get("launch",{}) is Dictionary:
			return false
		var launch: Dictionary = progress.get("launch",{})
		var saved: Variant = launch.get(SpecialRulesData.SAVE_KEY,SpecialRulesData.initial_state())
		if not SpecialRulesData.validate_state(r.config,saved):
			status_message = "Invalid special rules state."
			return false
		# Restore opt-in systems which a rule enabled in the saved run.
		# Reject malformed state before enabling any of them.
		if not LocalSaveData.validate_snapshot(snapshot):
			return false
		var active: String = str(saved.active)
		if active in ["OMELETTE_COOK","DITTO_PARTY","HIGH_ROLLER"] and bool(snapshot.toggles.get("eggs_on",false)):
			r._enable_eggs()
		if active in ["UNIQUE_STARTER","HIGH_ROLLER"] and bool(snapshot.toggles.get("unique_on",false)):
			r._enable_unique()
		if active in ["EVERYONE_IS_HERE","CHOSEN_ONES"] and snapshot.systems.has("additional_picks"):
			r._enable_additional()
		if not super.restore(snapshot,game):
			return false
		return r.restore_state(saved)

var config: Dictionary = {}
var state: Dictionary = {}
var selection: String = "NONE"
var preferred_partner: String = ""
var menu_open: bool = false
var status_message: String = ""
var opening_pick: int = -1
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _host: WeakRef
var _removed: Dictionary = {}
var _enemy_ids: Dictionary = {}
var _event_cursor: int = 0
var _retrying: bool = false

static func species(id: String) -> String:
	return SpecialRulesData.species_of(id)

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = SpecialRulesData.load_config() if p_config.is_empty() else p_config
	state = SpecialRulesData.initial_state()
	rng.seed = 1
	if p_host != null:
		_host = weakref(p_host)
		_attach_all()

func host() -> Object:
	return _host.get_ref() if _host != null else null

func _attach(o: Object, adapter: Script) -> void:
	if o == null:
		return
	if o.get_script() == adapter:
		o.set_meta("c7_rules",weakref(self))
		return
	var values: Dictionary = {}
	for info in o.get_property_list():
		if (int(info.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			values[str(info.name)] = o.get(str(info.name))
	var connections: Array = []
	for sig in o.get_signal_list():
		for connection in o.get_signal_connection_list(str(sig.name)):
			connections.append(connection)
	o.set_script(adapter)
	for key in values:
		o.set(key,values[key])
	o.set_meta("c7_rules",weakref(self))
	for connection in connections:
		var signal_name: String = connection.signal.get_name()
		var callback: Callable = connection.callable
		if callback.is_valid() and o.has_signal(signal_name) and not o.is_connected(signal_name,callback):
			o.connect(signal_name,callback,int(connection.flags))

func _attach_all() -> void:
	var g = host()
	if g == null:
		return
	_attach(g.board.model,BoardAdapter)
	_attach(g.shop,ShopAdapter)
	_attach(g.economy,EconomyAdapter)
	_attach(g.eggs,EggAdapter)
	_attach(g.additional_picks,AdditionalAdapter)
	_attach(g.local_save,SaveAdapter)
	if g.shop != null:
		if not g.board.model.unit_sold.is_connected(g.shop.return_sold_unit):
			g.board.model.unit_sold.connect(g.shop.return_sold_unit)
		if not g.shop.merge.merged.is_connected(g.shop._on_merged):
			g.shop.merge.merged.connect(g.shop._on_merged)
		if not g.shop.merge.merged.is_connected(_on_merge):
			g.shop.merge.merged.connect(_on_merge)

func is_rule(id: String) -> bool:
	return bool(state.get("started",false)) and state.get("active") == id

func param(key: String, fallback: Variant = null) -> Variant:
	return SpecialRulesData.params(config,str(state.get("active","NONE"))).get(key,fallback)

func in_menu() -> bool:
	var g = host()
	return g == null or (g.offline_menu != null and g.offline_menu.menu_open)

func lobby_seed() -> int:
	var g = host()
	if g != null:
		if g.offline_menu != null and g.offline_menu.menu_open:
			return int(g.offline_menu.resolved_seed)
		if g.lobby != null:
			return int(g.lobby.rng.seed)
	return int(state.get("seed",1))

func can_select() -> bool:
	return in_menu()

func select_rule(id: String) -> bool:
	if not can_select() or not SpecialRulesData.valid_selection(config,id):
		return false
	if selection != id:
		preferred_partner = ""
	selection = id
	status_message = "Rule selected for the next match."
	return true

func partner_candidates(seed: int) -> Array:
	var pool: Array = []
	var g = host()
	var ec: Dictionary = g.shop.config if g != null and g.shop != null else EconomyData.load_config()
	var area_cfg: Dictionary = AreaData.load_config()
	for id in area_cfg.get("starters",{}).get("candidates",[]):
		if ec.get("unit_tiers",{}).has(id):
			pool.append(str(id))
	pool.sort()
	var result: Array = []
	var prng: RandomNumberGenerator = RandomNumberGenerator.new()
	prng.seed = seed + 7019
	var count: int = int(SpecialRulesData.params(config,"FIRST_PARTNER").get("choice_count",3))
	for i in range(mini(count,pool.size())):
		var at: int = prng.randi_range(0,pool.size()-1)
		result.append(pool.pop_at(at))
	if not preferred_partner.is_empty() and preferred_partner not in result:
		if result.size() >= count:
			result.pop_back()
		result.push_front(preferred_partner)
	return result

func choose_partner(id: String) -> bool:
	if can_select():
		if id not in partner_candidates(lobby_seed()):
			return false
		preferred_partner = id
		return true
	if not is_rule("FIRST_PARTNER") or int(state.last_stage) != 0 or not str(state.partner).is_empty() or id not in state.partner_choices:
		return false
	state.partner = id
	_queue(id,1,"normal")
	retry_pending()
	persist()
	return true

func _enable_eggs() -> void:
	var g = host()
	if g != null and not g.eggs_on:
		g.eggs_mode = EggData.MODE_ON
		g._setup_eggs()
	_attach_all()

func _enable_additional() -> void:
	var g = host()
	if g != null and g.additional_picks == null:
		g.additional_picks_mode = AdditionalPicksModel.MODE_ON
		g._setup_additional_picks()
	_attach_all()

func _enable_unique() -> void:
	var g = host()
	if g != null and not g.unique_on:
		g.unique_mode = UniqueModel.MODE_ON
		g._setup_unique()

func _unique_pool() -> Array:
	var g = host()
	var c: Dictionary = g.unique_config if g != null and not g.unique_config.is_empty() else UniqueData.load_config()
	return UniqueData.order(c)

func _reward(key: String, amount: int = 1) -> void:
	state.rewards[key] = int(state.rewards.get(key,0))+amount

func start_match(seed: int = -1) -> void:
	if seed < 0:
		seed = lobby_seed()
	var previous: String = str(state.get("active","NONE"))
	var old_game = host()
	if old_game != null and bool(state.get("started",false)):
		for u in old_game.board.model.units.values():
			for key in ["c7_growth","c7_hp","c7_atk","c7_ap"]:
				if u.has_meta(key):
					u.remove_meta(key)
			if previous == "DITTO_PARTY" and species(u.id) == "ditto":
				u.can_be_sold = true
	state = SpecialRulesData.initial_state()
	state.seed = seed
	state.selection = selection
	state.active = SpecialRulesData.resolve(config,selection,seed)
	state.started = true
	rng.seed = seed + 7103
	_removed.clear()
	_enemy_ids.clear()
	opening_pick = -1
	var g = host()
	if g == null:
		return
	_attach_all()
	match str(state.active):
		"EVERYONE_IS_HERE":
			_enable_additional()
			if g.additional_picks != null:
				for id in AdditionalPicksData.all_candidates(g.additional_picks_config):
					var copies: int = AdditionalPicksData.pool_copies(g.additional_picks_config,g.shop.tier_of(id),AdditionalPicksData.species_stages(g.additional_picks_config,id))
					AdditionalPicksModel.unlock(g.shop,id,copies)
					state.unlocked[id] = copies
				open_next_everyone_pick()
		"UNIQUE_STARTER":
			_enable_unique()
			var pool: Array = _unique_pool()
			if not pool.is_empty():
				_queue(str(pool[rng.randi_range(0,pool.size()-1)]),1,"unique")
				retry_pending()
		"OMELETTE_COOK":
			_enable_eggs()
		"DITTO_PARTY":
			_enable_eggs()
			_start_ditto()
		"FREE_MARKET":
			# Existing offer handling remains in EggModel.
			pass
		"FIRST_PARTNER":
			state.partner_choices = partner_candidates(seed)
			if not preferred_partner.is_empty():
				state.partner = preferred_partner
				_queue(preferred_partner,1,"normal")
				retry_pending()
		"SLAMINGO":
			var components: Array = param("components",[])
			for i in range(int(param("starting_components",4))):
				g.inventory.give_back(str(components[rng.randi_range(0,components.size()-1)]))
				_reward("components")
		"HIGH_ROLLER":
			_enable_eggs()
			_enable_unique()
			for i in range(g.shop.slots.size()):
				roll_high()
		"CHOSEN_ONES":
			_enable_additional()
	g.board.refresh()
	g._refresh_hud()
	persist()

func _start_ditto() -> void:
	var g = host()
	var b: BoardModel = g.board.model
	var need: int = int(param("count",5))
	for x in range(BoardModel.BOARD_WIDTH):
		if _bench_free() >= need:
			break
		var u: UnitData = b.get_unit_at(x,0)
		if u == null or not u.can_be_placed:
			continue
		var moved: bool = false
		for y in range(1,4):
			for bx in range(8):
				if b.get_unit_at(bx,y) == null and b.try_drop(u.id,bx,y):
					moved = true
					break
			if moved:
				break
	for x in range(7,-1,-1):
		if _bench_free() >= need:
			break
		var u: UnitData = b.get_unit_at(x,0)
		if u == null:
			continue
		# Return copies/items using existing sale notifications, without income.
		var gold: int = b.gold
		var sold: bool = u.can_be_sold
		u.can_be_sold = true
		b.sell(u.id)
		u.can_be_sold = sold
		b.gold = gold
	for i in range(need):
		var x: int = g.shop.bench_slot()
		if x < 0:
			break
		var id: String = EggModel.next_id(b,"ditto")
		var u: UnitData = EggData.make_unit(g.eggs_config,"ditto",id,x,0)
		u.can_be_sold = false
		if b.add_unit(u):
			_reward("ditto")
	if g.eggs != null and g.eggs.offer == "ditto":
		g.eggs.offer = ""

func _bench_free() -> int:
	var g = host()
	if g == null:
		return 0
	var n: int = 0
	for x in range(8):
		if g.board.model.get_unit_at(x,0) == null:
			n += 1
	return n

func _queue(id: String, stars: int, kind: String, bonus: Dictionary = {}) -> void:
	state.pending.append({"species":id,"stars":stars,"kind":kind,"bonus":bonus.duplicate(true)})

func _grant(id: String, stars: int, kind: String, bonus: Dictionary = {}) -> String:
	var g = host()
	if g == null or g.board.model.phase != BoardModel.PHASE_PICK or g.shop.bench_slot() < 0:
		return ""
	if kind == "normal":
		return g.shop.grant_unit(id,false)
	if kind == "unique":
		return g._unique_grant(id)
	var b: BoardModel = g.board.model
	var uid: String = EggModel.next_id(b,id)
	var u: UnitData
	if kind == "legendary":
		u = EggData.make_unit(g.eggs_config,id,uid,g.shop.bench_slot(),0)
	else:
		var names: Array = g.evolution_config.get("names",{}).get(id,[])
		var label: String = str(names[stars-1]) if names.size() >= stars else id.capitalize()
		u = UnitData.new(uid,label,g.shop.tier_of(id),stars,g.shop.bench_slot(),0)
		for stat in ["hp","atk","ap"]:
			u.set_meta("c7_"+stat,int(bonus.get(stat,0)))
	if not b.add_unit(u):
		return ""
	var survivor: String = uid
	if kind == "chosen":
		survivor = g.shop._surviving_id(uid,g.shop.merge.try_merge(id))
	g.shop.unit_bought.emit(survivor)
	return survivor

func retry_pending() -> void:
	if _retrying:
		return
	_retrying = true
	while not state.pending.is_empty():
		var p: Dictionary = state.pending[0]
		var id: String = _grant(str(p.species),int(p.stars),str(p.kind),p.get("bonus",{}))
		if id.is_empty():
			break
		state.pending.pop_front()
		_reward("granted")
	_retrying = false

func drop_items(u: UnitData) -> void:
	var g = host()
	if g == null or u == null:
		return
	var keep: Array = param("keep_items",[])
	var remaining: Array[String] = []
	for id in u.items:
		if id in keep:
			remaining.append(id)
		else:
			g.inventory.give_back(id)
			_reward("items_returned")
	u.items = remaining

func roll_high(force: bool = false) -> bool:
	var g = host()
	if not is_rule("HIGH_ROLLER") or g == null:
		return false
	var hit: bool = force or rng.randi_range(1,100) <= int(param("chance_percent",2))
	if not hit or (not force and not state.high_offer.is_empty()):
		return false
	var stage: int = int(g.economy.round_number)
	var tier: String = "Hatch"
	var pool: Array = g.eggs_config.get("hatch",{}).get("species",[])
	if stage >= int(param("legendary_from_stage",20)):
		tier = "Legendary"
		pool = param("legendary",["melmetal"])
	elif stage >= int(param("unique_from_stage",10)):
		tier = "Unique"
		pool = _unique_pool()
	if pool.is_empty():
		return false
	state.high_offer = {"species":str(pool[rng.randi_range(0,pool.size()-1)]),"tier":tier,"price":int(param("prices",{}).get(tier,0))}
	return true

func buy_high_offer() -> bool:
	var g = host()
	if not is_rule("HIGH_ROLLER") or g == null or state.high_offer.is_empty():
		return false
	var o: Dictionary = state.high_offer
	if g.board.model.phase != BoardModel.PHASE_PICK or g.board.model.gold < int(o.price):
		return false
	var kind: String = "normal" if o.tier == "Hatch" else ("unique" if o.tier == "Unique" else "legendary")
	if _grant(str(o.species),1,kind).is_empty():
		return false
	g.board.model.gold -= int(o.price)
	state.high_offer = {}
	_reward("high_bought")
	g.board.refresh()
	g._refresh_hud()
	persist()
	return true

func before_fight() -> void:
	if is_rule("FIRST_PARTNER") and str(state.partner).is_empty() and not state.partner_choices.is_empty():
		state.partner = str(state.partner_choices[0])
		_queue(str(state.partner),1,"normal")
	retry_pending()
	if is_rule("EVERYONE_IS_HERE"):
		var g = host()
		if g != null and g.additional_picks != null:
			for stage in AdditionalPicksData.stages(g.additional_picks_config):
				if stage in state.every_stage:
					continue
				opening_pick = stage
				if not g.is_additional_picks_open():
					g.begin_additional_picks(stage)
				if g.is_additional_picks_open():
					g.additional_picks_skip()
			opening_pick = -1
			g.additional_picks_panel.close()
	persist()

func prepare_combat() -> void:
	var g = host()
	if g == null or g.combat == null:
		return
	if is_rule("UNIQUE_STARTER") or is_rule("HIGH_ROLLER"):
		UniqueData.inject_species(g.unique_config,g.combat)
	if is_rule("HIGH_ROLLER"):
		EggData.inject_species(g.eggs_config,g.combat)

func begin_combat() -> void:
	var g = host()
	_enemy_ids.clear()
	state.kos = []
	_event_cursor = 0
	if g == null or g.combat == null:
		return
	for e in g.combat.entities:
		if e.team == 1 and e.counts and str(e.id).begins_with("enemy_") and not str(e.id).contains("#"):
			_enemy_ids[e.id] = true
		elif e.team == 0 and (is_rule("GO_BIG_OR_GO_HOME") or is_rule("CHOSEN_ONES")):
			var u: UnitData = g.board.model.get_unit(e.id)
			if u != null:
				var hp: int = int(u.get_meta("c7_hp",0))
				e.max_hp += hp
				e.hp += hp
				e.atk += int(u.get_meta("c7_atk",0))
				e.ap += int(u.get_meta("c7_ap",0))

func sync_combat() -> void:
	var g = host()
	if not is_rule("BLOOD_MONEY") or g == null or g.combat == null:
		return
	while _event_cursor < g.combat.events.size():
		var event: Dictionary = g.combat.events[_event_cursor]
		_event_cursor += 1
		var dst: String = str(event.get("dst",""))
		if event.get("type") != "death" or not _enemy_ids.has(dst) or dst in state.kos:
			continue
		for e in g.combat.entities:
			if e.id == str(event.get("src","")) and e.team == 0:
				state.kos.append(dst)
				var amount: int = int(param("gold_per_ko",1))
				state.blood_gold = int(state.blood_gold)+amount
				g.board.model.gold += amount
				break

func after_round(completed_stage: int) -> void:
	var g = host()
	if not bool(state.started) or completed_stage <= int(state.last_stage):
		return
	state.last_stage = completed_stage
	if g == null:
		return
	if is_rule("OMELETTE_COOK"):
		for stage in param("after_stages",[]):
			if int(stage) == completed_stage and not g.eggs.create_egg(g.board.model,false).is_empty():
				_reward("eggs")
	elif is_rule("FIRST_PARTNER"):
		var next: int = completed_stage+1
		if next >= int(param("first_copy_stage",2)) and next <= int(param("last_copy_stage",9)) and not str(state.partner).is_empty():
			_queue(str(state.partner),1,"normal")
	elif is_rule("GO_BIG_OR_GO_HOME"):
		for u in g.board.model.units.values():
			u.set_meta("c7_growth",int(u.get_meta("c7_growth",0))+1)
			u.set_meta("c7_hp",int(u.get_meta("c7_hp",0))+int(param("hp_per_stage",5)))
		_reward("growth_rounds")
	retry_pending()
	g.board.refresh()
	_scale_units()
	persist()

func grant_chosen(id: String) -> String:
	var g = host()
	var table: Dictionary = param("bonus",{})
	var bonus: Dictionary = table.get(g.shop.tier_of(id),table.get("default",{}))
	return _grant(id,2,"chosen",bonus)

func apply_chosen(result: Dictionary) -> void:
	var g = host()
	if g == null:
		return
	if is_rule("EVERYONE_IS_HERE"):
		var stage: int = int(result.get("stage",opening_pick))
		if stage not in state.every_stage:
			state.every_stage.append(stage)
			# Main has already credited the chosen and bonus copies.
			var ids: Array = [{"species":result.species,"copies":result.copies}]
			ids.append_array(result.get("bonus",[]))
			for entry in ids:
				var id: String = str(entry.species)
				if state.unlocked.has(id):
					g.shop.pool[id] = maxi(0,int(g.shop.pool.get(id,0))-int(entry.copies))
			opening_pick = -1
	elif is_rule("CHOSEN_ONES"):
		_reward("chosen")
		if bool(g.last_additional_summary.get("pending",false)):
			var id: String = str(result.species)
			# Main appended the ordinary pending unit immediately before the hook.
			# Replace it with a C7 record so the exact bonus survives save/load.
			var at: int = g._additional_pending.rfind(id)
			if at >= 0:
				g._additional_pending.remove_at(at)
				var table: Dictionary = param("bonus",{})
				var bonus: Dictionary = table.get(str(result.tier),table.get("default",{}))
				_queue(id,2,"chosen",bonus)
	persist()

func open_next_everyone_pick() -> bool:
	var g = host()
	if not is_rule("EVERYONE_IS_HERE") or g == null or g.additional_picks == null or g.additional_picks_panel.mode != AdditionalPicksPanel.MODE_NONE:
		return false
	for stage in AdditionalPicksData.stages(g.additional_picks_config):
		if stage not in state.every_stage:
			opening_pick = stage
			return g.begin_additional_picks(stage)
	opening_pick = -1
	return false

func remember_removed(u: UnitData) -> void:
	var d: Dictionary = {}
	for k in ["growth","hp","atk","ap"]:
		d[k] = int(u.get_meta("c7_"+k,0))
	_removed[u.id] = d

func _on_merge(event: Dictionary) -> void:
	var g = host()
	if g == null:
		return
	var u: UnitData = g.board.model.get_unit(str(event.unit_id))
	if u == null:
		return
	for uid in event.get("consumed",[]):
		var prior: Dictionary = _removed.get(uid,{})
		for k in prior:
			u.set_meta("c7_"+str(k),int(u.get_meta("c7_"+str(k),0))+int(prior[k]))
		_removed.erase(uid)
	_scale_units()

func _scale_units() -> void:
	var g = host()
	if g == null:
		return
	for uid in g.board.unit_nodes:
		var u: UnitData = g.board.model.get_unit(str(uid))
		var node: Control = g.board.unit_nodes[uid]
		if u != null:
			var growth: int = int(u.get_meta("c7_growth",0)) if is_rule("GO_BIG_OR_GO_HOME") else 0
			var amount: float = minf(float(param("max_scale_percent",140)),100.0+growth*float(param("scale_percent_per_stage",2)))/100.0
			if not node.scale.is_equal_approx(Vector2.ONE*amount):
				node.pivot_offset = node.size/2.0
				node.scale = Vector2.ONE*amount

func sync() -> void:
	if not bool(state.started) or menu_open:
		return
	retry_pending()
	if is_rule("EVERYONE_IS_HERE"):
		open_next_everyone_pick()
	_scale_units()
	sync_combat()

func snapshot() -> Dictionary:
	var out: Dictionary = state.duplicate(true)
	out.rng_state = str(rng.state)
	return out

func persist() -> void:
	var g = host()
	if g != null:
		g.last_offline_launch[SpecialRulesData.SAVE_KEY] = snapshot()

func restore_state(saved: Dictionary) -> bool:
	if not SpecialRulesData.validate_state(config,saved):
		return false
	state = saved.duplicate(true)
	selection = str(state.selection)
	preferred_partner = str(state.partner)
	rng.seed = int(state.seed)+7103
	rng.state = int(state.rng_state)
	opening_pick = -1
	_removed.clear()
	_enemy_ids.clear()
	_event_cursor = 0
	_attach_all()
	var g = host()
	if g != null:
		if is_rule("EVERYONE_IS_HERE") and g.additional_picks != null and g.additional_picks.is_open():
			opening_pick = int(g.additional_picks.stage)
		_scale_units()
		g._refresh_hud()
	persist()
	return true

func breakdown(id: String = "") -> Array:
	if id.is_empty():
		id = str(state.active) if bool(state.started) else selection
	if id == SpecialRulesData.NONE:
		return ["Standard offline match. No special modifiers."]
	if id == SpecialRulesData.RANDOM:
		return ["One of the twelve rules is selected deterministically using the lobby seed.","Resolved rule: "+str(SpecialRulesData.rule(config,SpecialRulesData.random_rule(config,lobby_seed())).get("name","Normal"))]
	var out: Array = SpecialRulesData.rule(config,id).get("details",[]).duplicate()
	if is_rule(id):
		match id:
			"BLOOD_MONEY": out.append("KO gold earned: %d" % int(state.blood_gold))
			"FIRST_PARTNER": out.append("Partner: %s · Pending copies: %d" % [SpecialRulesData.display_name(str(state.partner)) if not str(state.partner).is_empty() else "Not chosen",state.pending.size()])
			"EVERYONE_IS_HERE": out.append("Opening selections completed: %d / 3" % state.every_stage.size())
			"GO_BIG_OR_GO_HOME": out.append("Growth rounds: %d" % int(state.rewards.get("growth_rounds",0)))
			_: 
				if not state.rewards.is_empty():
					var items: PackedStringArray = []
					for key in state.rewards:
						items.append("%s: %d" % [str(key).capitalize(),int(state.rewards[key])])
					out.append("Rewards · "+", ".join(items))
	return out
