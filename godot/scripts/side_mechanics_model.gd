extends RefCounted
class_name SideMechanicsModel
signal changed

var config: Dictionary
var state: Dictionary
var menu_open: bool = false
var status_message: String = ""
var _host: WeakRef
var _board_ref: WeakRef
var _shop_ref: WeakRef
var _retrying: bool = false
var _combat_active: bool = false
var _event_cursor: int = 0
var _next_interval: int = 1000
var _combat_rng: Dictionary = {}
var _meals: Dictionary = {}
var _hits: Dictionary = {}
var _casts: Dictionary = {}
var _charmed: Array = []
var _wands: Array = []
var _pots: Array = []
var _spawned: Array = []

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = SideMechanicsData.load_config() if p_config.is_empty() else p_config
	state = SideMechanicsData.initial_state()
	if p_host != null:
		_host = weakref(p_host)
		ensure_attached()
		if not in_menu() and not config.is_empty():
			start_match()

func host() -> Object:
	return _host.get_ref() if _host != null else null

func in_menu() -> bool:
	var g = host()
	return g != null and g.offline_menu != null and g.offline_menu.menu_open

func ensure_attached() -> void:
	var g = host()
	if g == null or g.board == null:
		return
	var b = _board_ref.get_ref() if _board_ref != null else null
	var sh = _shop_ref.get_ref() if _shop_ref != null else null
	if b != g.board.model:
		if b != null and b.unit_sold.is_connected(_on_sold):
			b.unit_sold.disconnect(_on_sold)
		_board_ref = weakref(g.board.model)
		if not g.board.model.unit_sold.is_connected(_on_sold):
			g.board.model.unit_sold.connect(_on_sold)
	if sh != g.shop and g.shop != null:
		if sh != null and sh.unit_merged.is_connected(_on_merge):
			sh.unit_merged.disconnect(_on_merge)
		_shop_ref = weakref(g.shop)
		if not g.shop.unit_merged.is_connected(_on_merge):
			g.shop.unit_merged.connect(_on_merge)

func start_match(seed_value: int = -1) -> void:
	var g = host()
	if seed_value < 0:
		seed_value = int(g.lobby.rng.seed) if g != null and g.lobby != null else 1
	state = SideMechanicsData.initial_state(config,seed_value,true)
	state.stage = maxi(1,int(g.economy.round_number)) if g != null and g.economy != null else 1
	state.last_completed = int(state.stage)-1
	_clear_combat()
	ensure_attached()
	status_message = ""
	_publish()

func can_act() -> bool:
	var g = host()
	return bool(state.started) and g != null and not in_menu() and g.board.model.phase==BoardModel.PHASE_PICK and not g._lobby_ended()

func _fail(message: String) -> bool:
	status_message = message
	changed.emit()
	return false

func _done(message: String, refresh_game: bool = false) -> bool:
	status_message = message
	_publish(refresh_game)
	return true

func _gold() -> int:
	var g = host()
	return int(g.board.model.gold) if g != null else 0

func _pay(cost: int) -> bool:
	if cost<0 or _gold()<cost:
		return false
	_earn(-cost)
	return true

func _earn(amount: int) -> void:
	var g = host()
	if g != null:
		g.board.model.gold = maxi(0,int(g.board.model.gold)+amount)

func unit(id: String) -> UnitData:
	var g = host()
	if g == null:
		return null
	var u: UnitData = g.board.model.get_unit(id)
	return u if u != null and u.can_be_placed and u.counts_for_team_size else null

func owned_units(deployed_only: bool = false) -> Array:
	var g = host()
	var out: Array = []
	if g != null:
		for u in g.board.model.units.values():
			if u.can_be_placed and u.counts_for_team_size and (not deployed_only or u.position_y>0):
				out.append(u)
		out.sort_custom(func(a,b): return a.position_y*8+a.position_x < b.position_y*8+b.position_x)
	return out

func species(u: UnitData) -> String:
	return u.id.split("#")[0] if u != null else ""

func unit_types(u: UnitData) -> Array:
	var g = host()
	var out: Array = []
	if u == null:
		return out
	var id: String = species(u)
	var sources: Array = [config.units.get(id,{}).get("types",[])]
	if g != null:
		sources.append(g.synergy_config.get("species_types",{}).get(id,[]))
	for values in sources:
		for t in values:
			if t not in out:
				out.append(t)
	for tool in state.tool_holders:
		if state.tool_holders[tool]==u.id:
			var t: String = str(config.catalog[tool].extra.get("type",""))
			if t!="" and t not in out:
				out.append(t)
	return out

func type_count(type: String) -> int:
	var seen: Array = []
	for u in owned_units(true):
		var types: Array = unit_types(u)
		if (type in types or (type=="FLORA" and "GRASS" in types)) and species(u) not in seen:
			seen.append(species(u))
	var n: int = seen.size()
	if n>0:
		n += int(state.gems.get(type,0))
		if type=="FLORA":
			n += int(state.gems.get("GRASS",0))
	return n

func synergy_tier(type: String) -> int:
	return SideMechanicsData.tier(config,type,type_count(type))

func record(id: String) -> Dictionary:
	if not state.units.has(id):
		state.units[id] = SideMechanicsData.unit_record()
	return state.units[id]

func _add_bonus(target: Dictionary, bonus: Dictionary) -> void:
	for k in SideMechanicsData.STATS:
		if bonus.has(k):
			target[k] = int(target.get(k,0))+int(bonus[k])

func _on_sold(u: UnitData) -> void:
	state.units.erase(u.id)
	if state.training.get("unit","")==u.id:
		state.training = {}
	for t in state.tool_holders.keys():
		if state.tool_holders[t]==u.id:
			state.tool_holders.erase(t)
	state.charms.erase(u.id)
	_publish()

func _on_merge(event: Dictionary) -> void:
	var survivor: String = str(event.unit_id)
	var total: Dictionary = SideMechanicsData.unit_record()
	var charm: bool = false
	for id in event.consumed:
		var r: Dictionary = state.units.get(id,{})
		_add_bonus(total.bonus,r.get("bonus",{}))
		total.xp += int(r.get("xp",0))
		for meal in r.get("meals",[]):
			if meal not in total.meals:
				total.meals.append(meal)
		state.units.erase(id)
		if state.training.get("unit","")==id:
			state.training.unit = survivor
		for t in state.tool_holders:
			if state.tool_holders[t]==id:
				state.tool_holders[t]=survivor
		if id in state.charms:
			charm=true
			state.charms.erase(id)
	state.units[survivor]=total
	if charm and survivor not in state.charms:
		state.charms.append(survivor)
	_publish()

func training_duration() -> int:
	return int(config.dojo.fighting_duration if synergy_tier("FIGHTING")>0 else config.dojo.duration)

func train(id: String, tier_index: int) -> bool:
	if not can_act() or unit(id)==null or tier_index<0 or tier_index>=3 or not state.training.is_empty():
		return _fail("Training is unavailable.")
	var t: Dictionary = config.dojo.tiers[tier_index]
	if int(state.stage)<int(t.stage):
		return _fail("Unlocks at stage %d." % int(t.stage))
	if int(state.tickets[tier_index])>0:
		state.tickets[tier_index]-=1
	elif not _pay(int(t.cost)):
		return _fail("Not enough gold.")
	state.training = {"unit":id,"tier":tier_index,"remaining":training_duration()}
	return _done("Training started.",true)

func unlocked_pots() -> Array:
	var out: Array = []
	for i in range(mini(4,synergy_tier("FLORA"))):
		out.append(i)
	if out.size()==4:
		var full: bool = true
		for i in range(4):
			if int(state.pots[i].stage)<config.flowers.pots[i].forms.size()-1:
				full=false
		if full:
			out.append(4)
	return out

func collect_mulch(amount: int) -> void:
	state.mulch += maxi(0,amount)
	while int(state.mulch)>=int(config.flowers.mulch_caps[int(state.mulch_level)]):
		state.mulch -= int(config.flowers.mulch_caps[int(state.mulch_level)])
		state.mulch_level = mini(int(state.mulch_level)+1,config.flowers.mulch_caps.size()-1)
		var total: int = 0
		for p in state.pots:
			total += int(p.stage)
		if total>=8:
			state.amaze_mulch+=1
		else:
			state.rich_mulch+=1

func _grow(index: int) -> void:
	var p: Dictionary = state.pots[index]
	p.stage = mini(int(p.stage)+1,config.flowers.pots[index].forms.size()-1)
	p.growth = 0

func _flora_species(preferred: String) -> String:
	var g = host()
	if g==null:
		return ""
	for id in [preferred,"bulbasaur","sprigatito","budew","treecko","snivy"]:
		if config.units.has(id) and g.shop.config.unit_tiers.has(id):
			return id
	return ""

func flower_action(index: int) -> bool:
	if not can_act() or index not in unlocked_pots():
		return _fail("Flower pot locked.")
	var p: Dictionary = state.pots[index]
	var pot: Dictionary = config.flowers.pots[index]
	if int(p.stage)<pot.forms.size()-1:
		if int(state.rich_mulch)<=0:
			return _fail("Rich Mulch required.")
		state.rich_mulch-=1
		_grow(index)
	elif not p.harvested:
		var id: String = _flora_species(pot.unit)
		if id=="":
			return _fail("No compatible species.")
		var bonus: Dictionary = {}
		for k in config.flowers.amaze:
			bonus[k]=int(config.flowers.amaze[k])*int(p.amaze)
		state.pending.append({"kind":"unit","id":id,"stars":mini(3,int(p.stage)+1),"bonus":bonus})
		p.harvested=true
		retry_pending()
	else:
		if int(state.amaze_mulch)<=0:
			return _fail("Amaze Mulch required.")
		state.amaze_mulch-=1
		p.amaze+=1
	return _done("Flower pot updated.",true)

func _dig_cell(index: int, explorer: bool = false) -> void:
	if index<0 or index>=24 or int(state.depth[index])>=int(config.buried.max_depth):
		return
	state.depth[index]+=1
	if int(state.depth[index])==int(config.buried.max_depth):
		if state.buried[index]=="" and explorer:
			var r: Dictionary = SideMechanicsData.seeded(int(state.seed),index,"explorer")
			var n: int = SideMechanicsData.next_int(r,1000)
			state.buried[index]="BIG_NUGGET" if n<100 else ("NUGGET" if n<550 else "COIN")
		state.revealed[index]=state.buried[index]!=""

func dig_cost() -> int:
	return 0 if int(state.manual_digs)==0 and type_count("GROUND")>0 else int(config.buried.dig_cost)

func dig(index: int) -> bool:
	if not can_act() or index<0 or index>=24:
		return _fail("Cannot dig here.")
	if state.revealed[index]:
		return claim_cell(index)
	if int(state.manual_digs)>=2 or int(state.depth[index])>=int(config.buried.max_depth):
		return _fail("No digs available.")
	if not _pay(dig_cost()):
		return _fail("Not enough gold.")
	var g = host()
	var u: UnitData = g.board.model.get_unit_at(index%8,1+int(index/8))
	_dig_cell(index,u!=null and state.tool_holders.get("EXPLORER_KIT","")==u.id)
	state.manual_digs+=1
	return _done("Cell excavated.",true)

func claim_cell(index: int) -> bool:
	if not can_act() or index<0 or index>=24 or not state.revealed[index]:
		return _fail("Nothing to claim.")
	var id: String = state.buried[index]
	state.buried[index]=""
	state.revealed[index]=false
	_grant(id)
	retry_pending()
	return _done("Reward claimed.",true)

func _store_dish(id: String, count: int = 1) -> void:
	state.pantry[id]=int(state.pantry.get(id,0))+count

func _remove_dish(id: String) -> void:
	var n: int = int(state.pantry.get(id,0))-1
	if n<=0:
		state.pantry.erase(id)
	else:
		state.pantry[id]=n

func _grant(id: String) -> void:
	if not config.catalog.has(id):
		return
	var d: Dictionary = config.catalog[id]
	match d.kind:
		"gold": _earn(int(d.extra.gold))
		"treasure": state.boxes+=1
		"dish": _store_dish(id)
		"tool":
			if id in state.tools:
				_earn(2)
			else:
				state.tools.append(id)
		"gem":
			var type: String = str(d.extra.type)
			state.gems[type]=int(state.gems.get(type,0))+1
		"fossil": _queue_item(str(d.extra.inventory))
		"mulch":
			if id=="RICH_MULCH":
				state.rich_mulch+=1
			else:
				state.amaze_mulch+=1
		"charm": state.charm_stock+=1
		"ticket":
			for i in range(3):
				if config.dojo.tiers[i].ticket==id:
					state.tickets[i]+=1

func _queue_item(id: String) -> void:
	if config.inventory_items.has(id):
		state.pending.append({"kind":"item","id":id,"stars":1,"bonus":{}})

func buy_treasure() -> bool:
	if not can_act() or not _pay(int(config.treasure.cost)):
		return _fail("Cannot buy treasure.")
	state.boxes+=1
	return _done("Treasure box purchased.",true)

func _open_treasure() -> Dictionary:
	if int(state.boxes)<=0:
		return {}
	var r: Dictionary = SideMechanicsData.treasure_roll(config,int(state.seed),int(state.opened))
	state.boxes-=1
	state.opened+=1
	state.last_treasure=r
	_earn(int(r.gold))
	for id in r.items:
		_grant(id)
	for id in r.inventory:
		_queue_item(id)
	return r

func treasure_text(reward: Dictionary) -> String:
	if reward.is_empty():
		return "No treasure opened."
	var parts: PackedStringArray = []
	if int(reward.gold)>0:
		parts.append("%d gold" % int(reward.gold))
	for id in reward.items:
		parts.append(str(config.catalog[id].name))
	for id in reward.inventory:
		parts.append(str(config.inventory_items[id].name))
	return ", ".join(parts)

func open_treasure() -> bool:
	if not can_act() or int(state.boxes)<=0:
		return _fail("No treasure box available.")
	var r: Dictionary = _open_treasure()
	retry_pending()
	return _done(treasure_text(r),true)

func chef_dish(id: String) -> String:
	var u: UnitData = unit(id)
	if u==null:
		return ""
	if state.tool_holders.get("COOKING_POT","")==id:
		return "HEARTY_STEW"
	if "STELLAR" in unit_types(u):
		return "RAINBOW_BEAN"
	return str(config.cooking.chefs.get(SideMechanicsData.form_key(config,species(u),u.stars),"SANDWICH"))

func cooking_cost(id: String) -> int:
	var u: UnitData = unit(id)
	if u==null:
		return int(config.cooking.cook_cost)
	var key: String = SideMechanicsData.form_key(config,species(u),u.stars)
	return 0 if config.cooking.chefs.has(key) or "GOURMET" in unit_types(u) or synergy_tier("GOURMET")>0 else int(config.cooking.cook_cost)

func dish_count() -> int:
	return int(config.cooking.per_tier[mini(synergy_tier("GOURMET"),config.cooking.per_tier.size()-1)])

func _resolve_dish(id: String, r: Dictionary) -> String:
	match id:
		"SWEETS": return str(SideMechanicsData.pick(r,config.cooking.sweets))
		"MUSHROOMS":
			var n: int = SideMechanicsData.next_int(r,100)
			return "TINY_MUSHROOM" if n<77 else ("BIG_MUSHROOM" if n<97 else "BALM_MUSHROOM")
		"BERRIES": return "BERRY_JUICE"
	return id

func cook(id: String) -> bool:
	var dish: String = chef_dish(id)
	if not can_act() or state.cooked or dish=="" or not _pay(cooking_cost(id)):
		return _fail("Cannot cook this round.")
	var r: Dictionary = SideMechanicsData.seeded(int(state.seed),int(state.stage),"cook:"+id)
	for i in range(dish_count()):
		_store_dish(_resolve_dish(dish,r))
	state.cooked=true
	return _done("Cooking complete.",true)

func buy_dish(id: String) -> bool:
	if not can_act() or id not in config.cooking.menu or not _pay(int(config.cooking.buy_cost)):
		return _fail("Cannot buy dish.")
	_store_dish(id)
	return _done("Dish purchased.",true)

func feed(id: String, dish: String) -> bool:
	var u: UnitData = unit(id)
	if not can_act() or u==null or int(state.pantry.get(dish,0))<=0:
		return _fail("Cannot feed this dish.")
	var r: Dictionary = SideMechanicsData.seeded(int(state.seed),int(state.stage),"feed:"+id+":"+dish)
	var actual: String = _resolve_dish(dish,r)
	if actual=="HERBA_MYSTICA":
		var types: Array = unit_types(u)
		actual += "_SWEET" if "FAIRY" in types else ("_SPICY" if "PSYCHIC" in types else ("_SOUR" if "ELECTRIC" in types else ("_BITTER" if "GRASS" in types else "_SALTY")))
	var d: Dictionary = config.catalog[actual]
	var rec: Dictionary = record(id)
	if d.permanent.is_empty() and actual in rec.meals:
		return _fail("Already fed this meal.")
	_remove_dish(dish)
	if not d.permanent.is_empty():
		_add_bonus(rec.bonus,d.permanent)
	else:
		rec.meals.append(actual)
	return _done("Fed "+str(d.name)+".",true)

func wand_cost(tier_index: int) -> int:
	return 0 if synergy_tier("FAIRY")>tier_index else int(config.fairy.wand_cost)

func choose_wand(tier_index: int, wand: String) -> bool:
	if not can_act() or tier_index<0 or tier_index>=4 or state.wands[tier_index]!="" or wand not in state.wand_options[tier_index] or not _pay(wand_cost(tier_index)):
		return _fail("Cannot select wand.")
	state.wands[tier_index]=wand
	return _done("Wand acquired.",true)

func give_charm(id: String) -> bool:
	if not can_act() or unit(id)==null or id in state.charms:
		return _fail("Cannot equip charm.")
	if int(state.charm_stock)>0:
		state.charm_stock-=1
	elif not _pay(int(config.fairy.charm_cost)):
		return _fail("Not enough gold.")
	state.charms.append(id)
	return _done("Charm equipped.",true)

func _refresh_artificial() -> void:
	for i in range(mini(synergy_tier("ARTIFICIAL"),state.artificial.size())):
		var id: String = state.artificial[i]
		if id not in state.tools:
			state.tools.append(id)

func use_tool(id: String, tool: String) -> bool:
	if not can_act() or unit(id)==null:
		return _fail("Choose a Pokémon.")
	_refresh_artificial()
	if tool not in state.tools:
		if tool not in state.artificial or not _pay(int(config.fairy.tool_cost)):
			return _fail("Tool unavailable.")
		state.tools.append(tool)
	state.tool_holders[tool]=id
	return _done("Tool equipped.",true)

func retry_pending() -> void:
	var g = host()
	if not can_act() or _retrying or g==null:
		return
	_retrying=true
	var waiting: Array = []
	for p in state.pending:
		if p.kind=="item":
			if not g.inventory.add(p.id):
				waiting.append(p)
		else:
			var x: int = g.shop.bench_slot()
			if x<0 or not g.shop.config.unit_tiers.has(p.id):
				waiting.append(p)
				continue
			var id: String = EggModel.next_id(g.board.model,p.id)
			var names: Array = config.units[p.id].names
			var u: UnitData = UnitData.new(id,str(names[mini(int(p.stars)-1,names.size()-1)]),g.shop.tier_of(p.id),int(p.stars),x,0)
			if not g.board.model.add_unit(u):
				waiting.append(p)
				continue
			state.units.erase(id)
			_add_bonus(record(id).bonus,p.bonus)
			g.shop.merge.try_merge(p.id)
	var moved: bool = waiting.size()!=state.pending.size()
	state.pending=waiting
	_retrying=false
	if moved:
		_publish(true)

func claim_all() -> bool:
	if not can_act():
		return _fail("Rewards can be claimed in PICK.")
	for i in range(24):
		if state.revealed[i]:
			claim_cell(i)
	retry_pending()
	return _done("Rewards checked.",true)

func before_fight() -> void:
	ensure_attached()
	retry_pending()
	_refresh_artificial()
	persist()

func _clear_combat() -> void:
	_combat_active=false
	_event_cursor=0
	_next_interval=1000
	_combat_rng={}
	_meals.clear()
	_hits.clear()
	_casts.clear()
	_charmed.clear()
	_wands.clear()
	_pots.clear()
	_spawned.clear()

func _apply_stats(e: CombatEntity, stats: Dictionary) -> void:
	for k in stats:
		var v: int = int(stats[k]) if stats[k] is int or stats[k] is float else 0
		match k:
			"hp":
				var old: int = e.max_hp
				e.max_hp=maxi(1,e.max_hp+v)
				e.hp=clampi(e.hp+e.max_hp-old,1,e.max_hp)
			"atk": e.atk+=v
			"ap": e.ap+=v
			"def": e.def+=v
			"spe_def": e.spe_def+=v
			"speed": e.speed=maxi(0,e.speed+v)
			"shield": e.shield+=v
			"pp": e.add_pp(v)
			"dodge": e.dodge+=float(v)/100.0
			"crit": e.crit_chance_bonus+=float(v)/100.0
			"crit_power": e.crit_power_bonus+=float(v)/100.0
			"luck": e.luck_bonus+=v

func _apply_dish(e: CombatEntity, dish: String) -> void:
	var d: Dictionary = config.catalog[dish]
	_apply_stats(e,d.stats)
	_apply_stats(e,d.extra)
	var extra: Dictionary = d.extra
	var g = host()
	var percent: Dictionary = extra.get("percent",{})
	var values: Dictionary = {}
	for k in percent:
		var base: int = e.max_hp if k=="hp" else int(e.get(k))
		values[k]=roundi(base*float(percent[k])/100.0)
	_apply_stats(e,values)
	e.shield+=roundi(e.max_hp*float(extra.get("shield_pct",0))/100.0)
	e.safeguard_until=maxi(e.safeguard_until,int(g.combat.time_ms)+int(extra.get("safeguard",0)))
	if extra.has("sandwich"):
		for type in e.types:
			_apply_stats(e,config.cooking.sandwich.get(type,{}))
	if extra.has("rainbow"):
		var n: int = 0
		for type in config.thresholds:
			if synergy_tier(type)>0:
				n+=1
		n=clampi(n,1,6)
		_apply_stats(e,{"hp":10*n,"atk":2*n})
	if extra.has("cocktail"):
		for stats in [{"atk":10},{"speed":50},{"ap":50},{"shield":100}]:
			if _chance(80):
				_apply_stats(e,stats)

func begin_combat() -> void:
	_clear_combat()
	var g = host()
	if g==null or g.combat==null or not state.started:
		return
	_combat_active=true
	_event_cursor=g.combat.events.size()
	_combat_rng=SideMechanicsData.seeded(int(state.seed),int(state.stage),"combat")
	_wands=state.wands.filter(func(x): return x!="")
	_pots=unlocked_pots()
	var ground: int = mini(4,synergy_tier("GROUND"))
	var excavated: bool = false
	for depth in state.depth:
		if int(depth)>=int(config.buried.max_depth):
			excavated=true
	for e in g.combat.entities:
		if e.team!=0:
			continue
		var u: UnitData = unit(e.id)
		if u==null:
			continue
		for type in unit_types(u):
			if type not in e.types:
				e.types.append(type)
		var rec: Dictionary = state.units.get(e.id,SideMechanicsData.unit_record())
		_apply_stats(e,rec.bonus)
		_meals[e.id]=rec.meals.duplicate()
		for dish in rec.meals:
			_apply_dish(e,dish)
		for tool in state.tool_holders:
			if state.tool_holders[tool]==e.id:
				_apply_stats(e,config.catalog[tool].stats)
				_apply_stats(e,config.catalog[tool].extra)
		for type in e.types:
			var count: int = int(state.gems.get(type,0))
			_apply_stats(e,{"hp":20*count,"atk":2*count})
		if ground>0 and excavated and "GROUND" in e.types:
			_apply_stats(e,{"def":config.buried.defense[ground],"atk":config.buried.attack[ground]})
		if e.id in state.charms:
			e.def+=3
		if "LONG_WAND" in _wands and "FAIRY" in e.types and e.range>1:
			e.range=mini(8,e.range+1)
			e.crit_chance_bonus+=0.05
	for rec in state.units.values():
		rec.meals.clear()
	persist()

func _chance(percent: int) -> bool:
	return SideMechanicsData.next_int(_combat_rng,100)<clampi(percent,0,100)

func _entity(id: String) -> CombatEntity:
	var g = host()
	if g!=null and g.combat!=null:
		for e in g.combat.entities:
			if e.id==id:
				return e
	return null

func _near(a: CombatEntity, b: CombatEntity) -> bool:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))<=1

func _heal(e: CombatEntity, amount: int) -> void:
	var g = host()
	if e.hp>0 and amount>0 and g!=null:
		g.combat._heal_synergy(e,amount)

func _protected(e: CombatEntity) -> bool:
	var g = host()
	return g!=null and e.safeguard_until>int(g.combat.time_ms)

func _charm_check(e: CombatEntity) -> void:
	if e.team==0 and e.hp>0 and e.hp*100<e.max_hp*30 and e.id in state.charms and e.id not in _charmed:
		_charmed.append(e.id)
		e.shield+=50
		e.add_pp(50)
		e.safeguard_until=maxi(e.safeguard_until,int(host().combat.time_ms)+1500)

func sync_combat() -> void:
	var g = host()
	if not _combat_active or g==null or g.combat==null:
		return
	var combat = g.combat
	while _event_cursor<combat.events.size():
		var ev: Dictionary = combat.events[_event_cursor]
		_event_cursor+=1
		var src: CombatEntity = _entity(str(ev.get("src","")))
		var dst: CombatEntity = _entity(str(ev.get("dst","")))
		match str(ev.get("type","")):
			"attack":
				if src!=null and dst!=null and src.team==0 and dst.team==1 and src.hp>0 and dst.hp>0:
					_attack(src,dst)
			"cast":
				if src!=null and src.team==0:
					_casts[src.id]=int(_casts.get(src.id,0))+1
			"damage":
				if dst!=null:
					_charm_check(dst)
					if src!=null and src.team==1 and dst.team==0 and dst.hp>0 and "FAIRY" in dst.types and "POUNCE_WAND" in _wands and _near(src,dst) and _chance(10):
						for enemy in combat.entities:
							if enemy.team==1 and enemy.hp>0 and _near(dst,enemy):
								combat.damage(dst,enemy,maxi(1,roundi(float(ev.get("amount",0))*0.3)),true)
			"death":
				if dst!=null and dst.team==0 and ("FLORA" in dst.types or "GRASS" in dst.types):
					_spawn_flower()
	while _next_interval<=int(combat.time_ms):
		for id in _meals:
			var e: CombatEntity = _entity(id)
			if e==null or e.hp<=0:
				continue
			for dish in _meals[id]:
				var extra: Dictionary = config.catalog[dish].extra
				var interval: int = int(extra.get("interval",0))
				if interval>0 and _next_interval%interval==0:
					var power: int = int(extra.get("heal",0))+roundi(e.max_hp*float(extra.get("heal_pct",0))/100.0)
					if "POISON" in e.types:
						power+=roundi(e.max_hp*float(extra.get("poison_heal",0))/100.0)
					_heal(e,power)
		_next_interval+=1000
	for e in combat.entities:
		_charm_check(e)

func _move_entity(e: CombatEntity, cell: Vector2i) -> void:
	var combat = host().combat
	e.x=cell.x
	e.y=cell.y
	combat._emit("move",e,e)

func _distance(a: Vector2i,b: Vector2i) -> int:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))

func _attack(src: CombatEntity, dst: CombatEntity) -> void:
	var combat = host().combat
	_hits[src.id]=int(_hits.get(src.id,0))+1
	var hit: int = int(_hits[src.id])
	for dish in _meals.get(src.id,[]):
		var extra: Dictionary = config.catalog[dish].extra
		dst.def=maxi(0,dst.def+int(extra.get("hit_def",0)))
		dst.spe_def=maxi(0,dst.spe_def+int(extra.get("hit_spe_def",0)))
		if extra.has("delay") or extra.has("paralysis") or extra.has("poison"):
			var trigger: bool = hit==1 if bool(extra.get("first",false)) else _chance(int(extra.get("chance",0)))
			if trigger and not _protected(dst):
				dst.cooldown+=int(extra.get("delay",0))
				dst.paralysis=maxi(dst.paralysis,int(extra.get("paralysis",0)))
				if extra.has("poison"):
					dst.poison_until=int(combat.time_ms)+int(extra.poison)
					dst.poison_next=int(combat.time_ms)+1000
					dst.poison_source=src.id
					dst.poison_stacks=maxi(1,dst.poison_stacks)
	if state.tool_holders.get("ELECTIRIZER","")==src.id and hit%3==0 and not _protected(dst):
		dst.paralysis=maxi(dst.paralysis,2000)
	if "FAIRY" not in src.types or _wands.is_empty():
		return
	var percentage: int = 0
	var target: CombatEntity = dst
	for wand in _wands:
		percentage+=20
		match wand:
			"BLAST_WAND":
				if _chance(12+roundi(src.crit_chance_bonus*100)):
					percentage+=30
			"SPIRIT_WAND":
				percentage+=5*int(_casts.get(src.id,0))
				if _chance(20):
					src.add_pp(5)
			"SURROUND_WAND":
				for e in combat.entities:
					if e.team!=src.team and e.hp>0 and _near(src,e):
						percentage+=5
			"TWO_EDGED_WAND": percentage+=30
			"CONFUSE_WAND","PETRIFY_WAND","SLOW_WAND","SLUMBER_WAND":
				if _chance(5) and not _protected(target):
					match wand:
						"CONFUSE_WAND":
							target.cooldown+=2000
							target.spe_def=maxi(0,target.spe_def-3)
						"PETRIFY_WAND":
							target.cooldown+=2000
							target.def=maxi(0,target.def-3)
						"SLOW_WAND":
							target.paralysis=maxi(target.paralysis,2000)
							target.speed=maxi(0,target.speed-10)
						"SLUMBER_WAND":
							target.cooldown+=2000
							target.atk=maxi(0,target.atk-3)
			"GUIDING_WAND":
				if _chance(50):
					var best: CombatEntity = null
					for e in combat.entities:
						if e.team!=src.team and e.hp>0 and _near(src,e) and (best==null or e.hp*best.max_hp<best.hp*e.max_hp):
							best=e
					if best!=null:
						target=best
	var power: int = maxi(1,roundi(src.atk*percentage/100.0))
	var dealt: int = combat.damage(src,target,power,true)
	for wand in _wands:
		match wand:
			"HP_SWAP_WAND":
				if _chance(20) and dealt>0:
					var n: int = mini(dealt,target.max_hp-1)
					target.max_hp-=n
					target.hp=mini(target.hp,target.max_hp)
					src.max_hp+=n
					src.hp=mini(src.max_hp,src.hp+n)
			"SURROUND_WAND":
				if _chance(10):
					for e in combat.entities:
						if e!=target and e.team!=src.team and e.hp>0 and _near(src,e):
							combat.damage(src,e,power,true)
			"TWO_EDGED_WAND":
				if _chance(20) and "protective_pads" not in src.items:
					src.hp=maxi(1,src.hp-maxi(1,dealt))
			"WARP_WAND":
				if _chance(5) and target.hp>0:
					var best: Vector2i = target.cell()
					for y in range(6):
						for x in range(8):
							var cell: Vector2i = Vector2i(x,y)
							if combat.entity_at(x,y)==null and _distance(src.cell(),cell)>_distance(src.cell(),best):
								best=cell
					if best!=target.cell():
						_move_entity(target,best)
			"SWITCHER_WAND":
				if _chance(5) and target.hp>0:
					var far: CombatEntity = target
					for e in combat.entities:
						if e.team==target.team and e.hp>0 and _distance(src.cell(),e.cell())>_distance(src.cell(),far.cell()):
							far=e
					if far!=target:
						var old: Vector2i = target.cell()
						_move_entity(target,far.cell())
						_move_entity(far,old)
			"WHIRLWIND_WAND":
				if _chance(5) and target.hp>0:
					var step: Vector2i = Vector2i(signi(target.x-src.x),signi(target.y-src.y))
					var cell: Vector2i = target.cell()+step
					if cell.x>=0 and cell.x<8 and cell.y>=0 and cell.y<6 and combat.entity_at(cell.x,cell.y)==null:
						_move_entity(target,cell)
			"TUNNEL_WAND":
				if _chance(5):
					var dx: int = target.x-src.x
					var dy: int = target.y-src.y
					for e in combat.entities:
						var ex: int = e.x-target.x
						var ey: int = e.y-target.y
						if e!=target and e.team!=src.team and e.hp>0 and dx*ey==dy*ex and dx*ex+dy*ey>0:
							combat.damage(src,e,power,true)

func _spawn_flower() -> void:
	var g = host()
	if g==null or g.combat.finished:
		return
	for index in _pots:
		if index in _spawned:
			continue
		var pot: Dictionary = config.flowers.pots[index]
		var p: Dictionary = state.pots[index]
		var id: String = _flora_species(pot.unit)
		if id=="":
			continue
		var form: Dictionary = pot.forms[int(p.stage)]
		for y in range(6):
			for x in range(8):
				if g.combat.entity_at(x,y)==null:
					var e: CombatEntity = CombatEntity.new("c6_flower_%d"%int(index),id,0,Vector2i(x,y),form.stats)
					e.stars=int(p.stage)+1
					e.types=form.types.duplicate()
					e.cooldown=1000
					for k in config.flowers.amaze:
						_apply_stats(e,{k:int(config.flowers.amaze[k])*int(p.amaze)})
					g.combat.entities.append(e)
					_spawned.append(index)
					return
		return

func after_round(completed_stage: int) -> void:
	if not state.started or completed_stage<=int(state.last_completed):
		return
	sync_combat()
	_clear_combat()
	state.last_completed=completed_stage
	if not state.training.is_empty():
		var t: Dictionary = state.training
		if unit(t.unit)==null:
			state.training={}
		else:
			var rec: Dictionary = record(t.unit)
			rec.xp+=int(t.tier)+1
			t.remaining-=1
			if int(t.remaining)<=0:
				_add_bonus(rec.bonus,config.dojo.tiers[int(t.tier)].bonus)
				state.training={}
	for u in owned_units(true):
		var types: Array = unit_types(u)
		if "FLORA" in types or "GRASS" in types:
			collect_mulch(u.stars)
	for i in unlocked_pots():
		var p: Dictionary = state.pots[i]
		if int(p.stage)<config.flowers.pots[i].forms.size()-1:
			p.growth+=1
			if int(p.growth)>=int(config.flowers.growth_per_stage):
				_grow(i)
	if synergy_tier("GROUND")>0:
		for u in owned_units(true):
			if "GROUND" in unit_types(u):
				_dig_cell((u.position_y-1)*8+u.position_x,state.tool_holders.get("EXPLORER_KIT","")==u.id)
	if completed_stage%int(config.treasure.interval)==0:
		state.boxes+=1
	var g = host()
	if g!=null and int(g.player_life)<=int(config.treasure.life_threshold) and int(state.boxes)>0:
		_open_treasure()
	var old: Dictionary = state.pantry.duplicate()
	for id in config.cooking.rotting:
		if old.has(id):
			state.pantry[id]=int(state.pantry.get(id,0))-int(old[id])
			if int(state.pantry[id])<=0:
				state.pantry.erase(id)
			_store_dish(config.cooking.rotting[id],int(old[id]))
	_refresh_artificial()
	state.stage=int(g.economy.round_number) if g!=null else completed_stage+1
	state.manual_digs=0
	state.cooked=false
	retry_pending()
	_publish(true)

func sync(_delta: float = 0.0) -> void:
	ensure_attached()
	if can_act() and not menu_open:
		retry_pending()
		var old: int = state.tools.size()
		_refresh_artificial()
		if state.tools.size()!=old:
			_publish()

func snapshot() -> Dictionary:
	return state.duplicate(true)

func persist() -> void:
	var g = host()
	if g!=null:
		g.last_offline_launch[SideMechanicsData.SAVE_KEY]=snapshot()

func preflight(saved_snapshot: Dictionary) -> bool:
	var p: Variant = saved_snapshot.get("progress",{})
	if not p is Dictionary or not p.get("launch",{}) is Dictionary:
		return false
	var launch: Dictionary = p.get("launch",{})
	return not launch.has(SideMechanicsData.SAVE_KEY) or SideMechanicsData.validate_state(config,launch[SideMechanicsData.SAVE_KEY])

func after_restore(saved_snapshot: Dictionary) -> void:
	var launch: Dictionary = saved_snapshot.get("progress",{}).get("launch",{})
	if launch.has(SideMechanicsData.SAVE_KEY) and SideMechanicsData.validate_state(config,launch[SideMechanicsData.SAVE_KEY]):
		state=SideMechanicsData.normalize(launch[SideMechanicsData.SAVE_KEY])
		_clear_combat()
	else:
		start_match()
	ensure_attached()
	_publish()

func restore_json(text: String) -> bool:
	var s: Variant = SideMechanicsData.parse_json(text)
	if not SideMechanicsData.validate_state(config,s):
		return false
	state=SideMechanicsData.normalize(s)
	_clear_combat()
	ensure_attached()
	_publish(true)
	return true

func _publish(refresh_game: bool = false) -> void:
	persist()
	var g = host()
	if refresh_game and g!=null:
		g.board.refresh()
		g._refresh_hud()
	changed.emit()
