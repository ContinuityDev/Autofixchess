extends RefCounted
class_name SynergyS5Model

signal changed

class SideFallback extends SideMechanicsModel:
	func _init(p_config: Dictionary={},p_host: Object=null) -> void:
		super(p_config,p_host)

	func persist() -> void:
		pass

var config: Dictionary
var state: Dictionary
var menu_open: bool = false
var status_message: String = ""
var _host: WeakRef
var _board_ref: WeakRef
var _shop_ref: WeakRef
var _fallback: SideMechanicsModel
var _side_config_id: int = 0
var _refreshing: bool = false
var _combat_ref: WeakRef
var _fight_tiers: Dictionary = {}
var _focus_id: String = ""
var _revived: bool = false
var _next_light: int = 0
var _next_grass: int = 0
var _event_cursor: int = 0
var _berry_cursor: int = 0
var _charmed: Array = []
var _virtual_fairy: Dictionary = {}
var _deferred_wands: Array = []

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = SynergyS5Data.load_config() if p_config.is_empty() else p_config
	state = SynergyS5Data.initial_state()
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

func uses_c6() -> bool:
	var g = host()
	return g != null and g.side_mechanics_on and g.side_mechanics != null

func side() -> SideMechanicsModel:
	if uses_c6():
		return host().side_mechanics
	if _fallback == null:
		_fallback = SideFallback.new(SideMechanicsData.load_config(),host())
	return _fallback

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
		g.board.model.unit_sold.connect(_on_sold)
	if sh != g.shop and g.shop != null:
		if sh != null and sh.unit_merged.is_connected(_on_merge):
			sh.unit_merged.disconnect(_on_merge)
		_shop_ref = weakref(g.shop)
		g.shop.unit_merged.connect(_on_merge)

func _on_sold(u: UnitData) -> void:
	state.memories.erase(u.id)
	state.chefs.erase(u.id)
	for scarf in state.scarves:
		if scarf.holder==u.id:
			scarf.holder=""
	refresh_systems()
	_publish(true)

func _on_merge(ev: Dictionary) -> void:
	var survivor: String=str(ev.unit_id)
	for id in ev.consumed:
		if id==survivor:
			continue
		if state.memories.has(id):
			if not state.memories.has(survivor):
				state.memories[survivor]=state.memories[id]
			state.memories.erase(id)
		if id in state.chefs:
			state.chefs.erase(id)
			if survivor not in state.chefs:
				state.chefs.append(survivor)
		for scarf in state.scarves:
			if scarf.holder==id:
				scarf.holder=survivor
	refresh_systems()
	_publish(true)

func _clear_combat() -> void:
	_combat_ref=null
	_fight_tiers={}
	_focus_id=""
	_revived=false
	_next_light=0
	_next_grass=0
	_event_cursor=0
	_berry_cursor=0
	_charmed.clear()
	_virtual_fairy.clear()
	_deferred_wands.clear()

func start_match(seed_value: int = -1) -> void:
	var g = host()
	if seed_value<0:
		seed_value=int(g.lobby.rng.seed) if g!=null and g.lobby!=null else 1
	state=SynergyS5Data.initial_state(seed_value,true)
	state.stage=maxi(1,int(g.economy.round_number)) if g!=null and g.economy!=null else 1
	state.last_completed=int(state.stage)-1
	state.spotlight=SynergyS5Data.spotlight_for(int(state.seed),int(state.stage))
	_clear_combat()
	ensure_attached()
	if not uses_c6():
		side().start_match(int(state.seed))
	status_message=""
	refresh_systems()
	_publish()

func can_act() -> bool:
	var g = host()
	return bool(state.started) and g!=null and not in_menu() and g.board.model.phase==BoardModel.PHASE_PICK and not g._lobby_ended()

func unit(id: String) -> UnitData:
	return side().unit(id)

func owned_units(deployed_only: bool = false) -> Array:
	return side().owned_units(deployed_only)

func unit_types(u: UnitData) -> Array:
	if u==null:
		return []
	var out: Array=side().unit_types(u)
	var memory: String=str(state.memories.get(u.id,""))
	if not memory.is_empty() and memory not in out:
		out.append(memory)
	for scarf in state.scarves:
		if scarf.holder==u.id and scarf.item=="FRIEND_BOW" and "NORMAL" not in out:
			out.append("NORMAL")
	if "STELLAR" in out:
		for t in config.all_thresholds:
			if t not in out:
				out.append(t)
	if bool(config.flora.grass_counts) and "GRASS" in out and "FLORA" not in out:
		out.append("FLORA")
	return out

func has_type(u: UnitData, type: String) -> bool:
	return type in unit_types(u)

func base_counts() -> Dictionary:
	var seen: Dictionary={}
	var out: Dictionary={}
	for u in owned_units(true):
		var species: String=u.id.split("#")[0]
		for t in unit_types(u):
			if not seen.has(t):
				seen[t]=[]
			if species not in seen[t]:
				seen[t].append(species)
	for t in seen:
		out[t]=seen[t].size()+int(side().state.gems.get(t,0))
	return out

func counts() -> Dictionary:
	var out: Dictionary=base_counts()
	var stellar: int=SynergyS5Data.tier_for(SynergyS5Data.thresholds(config,"STELLAR"),int(out.get("STELLAR",0)))
	for t in config.all_thresholds:
		var n: int=SynergyS5Data.boosted_count(config,t,int(out.get(t,0)),stellar)
		if n>0:
			out[t]=n
	return out

func type_count(type: String) -> int:
	return int(counts().get(type,0))

func tier(type: String) -> int:
	return SynergyS5Data.tier_for(SynergyS5Data.thresholds(config,type),type_count(type))

func tiers() -> Dictionary:
	var result: Dictionary={}
	var c: Dictionary=counts()
	for t in config.all_thresholds:
		result[t]=SynergyS5Data.tier_for(SynergyS5Data.thresholds(config,t),int(c.get(t,0)))
	return result

static func mapped_thresholds(actual: int, desired: int, size: int, preferred: Array = []) -> Array:
	if preferred.size()==size and SynergyS5Data.tier_for(preferred,actual)==desired:
		return preferred.duplicate()
	var result: Array=[]
	for i in range(size):
		var n: int=int(preferred[i]) if preferred.size()==size else 1
		if i<desired:
			n=mini(n,maxi(0,actual))
		else:
			n=maxi(n,actual+1)
			if i>0:
				n=maxi(n,int(result[i-1])+1)
		result.append(n)
	return result

func _has_stale_ownership() -> bool:
	var g=host()
	if g==null or g.board==null:
		return false
	for id in state.memories:
		if g.board.model.get_unit(id)==null:
			return true
	for id in state.chefs:
		if g.board.model.get_unit(id)==null:
			return true
	for scarf in state.scarves:
		if not str(scarf.holder).is_empty() and g.board.model.get_unit(str(scarf.holder))==null:
			return true
	return false

func refresh_systems() -> void:
	if _has_stale_ownership():
		# Main refreshes the HUD before its shop merge/sell signal reaches us.
		# Preserve records until the signal transfers or removes them.
		return
	if config.is_empty() or _refreshing or not state.started:
		return
	_refreshing=true
	ensure_attached()
	var s: SideMechanicsModel=side()
	var g=host()
	var tt: Dictionary=tiers()
	if _side_config_id!=s.get_instance_id():
		s.config=s.config.duplicate(true)
		_side_config_id=s.get_instance_id()
		if uses_c6() and g.side_mechanics_overlay!=null:
			g.side_mechanics_overlay.config=s.config
	for t in ["FLORA","GROUND","GOURMET","FAIRY","ARTIFICIAL"]:
		s.config.thresholds[t]=mapped_thresholds(s.type_count(t),int(tt[t]),SynergyS5Data.thresholds(config,t).size(),SynergyS5Data.thresholds(config,t))
	for i in range(s.state.artificial.size()):
		var tool: String=str(s.state.artificial[i])
		if i<int(tt.ARTIFICIAL):
			if tool not in s.state.tools:
				s.state.tools.append(tool)
				if tool not in state.tools_granted:
					state.tools_granted.append(tool)
		elif tool in state.tools_granted:
			s.state.tools.erase(tool)
			s.state.tool_holders.erase(tool)
			state.tools_granted.erase(tool)
	if int(tt.FAIRY)>int(state.fairy_claimed):
		s.state.charm_stock+=(int(tt.FAIRY)-int(state.fairy_claimed))*int(config.fairy.charm_per_tier)
		state.fairy_claimed=int(tt.FAIRY)
	while state.scarves.size()>int(tt.NORMAL):
		state.scarves.pop_back()
	while state.scarves.size()<int(tt.NORMAL):
		var holder: String=""
		for u in owned_units(true):
			if has_type(u,"NORMAL") and not _has_scarf(u.id):
				holder=u.id
				break
		state.scarves.append({"item":"SILK_SCARF","holder":holder})
	var hats: int=int(config.gourmet.hats[int(tt.GOURMET)])
	var chefs: Array=[]
	for id in state.chefs:
		var u: UnitData=unit(id)
		if u!=null and u.position_y>0 and has_type(u,"GOURMET") and chefs.size()<hats:
			chefs.append(id)
	for u in owned_units(true):
		if chefs.size()>=hats:
			break
		if has_type(u,"GOURMET") and u.id not in chefs:
			chefs.append(u.id)
	state.chefs=chefs
	if g!=null:
		_align_berries(g,int(tt.GRASS))
		_align_eggs(g,int(tt.BABY))
		_align_tooltip(g,tt)
	_refreshing=false

func _has_scarf(id: String) -> bool:
	for scarf in state.scarves:
		if scarf.holder==id:
			return true
	return false

func _align_berries(g, t: int) -> void:
	if not g.berries_on or g.berries==null:
		return
	if not bool(g.berries_config.get("_s5",false)):
		g.berries_config=g.berries_config.duplicate(true)
		g.berries_config["_s5"]=true
	var c: Dictionary=g.berries_config
	var th: Array=mapped_thresholds(g.berry_grass_count(),t,4,SynergyS5Data.thresholds(config,"GRASS"))
	# 0 trees at tier 0; at tier 4 all three are golden.
	c.trees.unlock_grass_counts=th.slice(0,3)
	c.trees.golden_min_grass_count=int(th[3])
	g.berries.config=c
	if g.berry_panel!=null:
		g.berry_panel.config=c
	if g.berry_badges!=null:
		g.berry_badges.config=c

func _align_eggs(g, t: int) -> void:
	if not g.eggs_on or g.eggs==null:
		return
	if not bool(g.eggs_config.get("_s5",false)):
		g.eggs_config=g.eggs_config.duplicate(true)
		g.eggs_config["_s5"]=true
	var c: Dictionary=g.eggs_config
	c.baby.unit_thresholds=mapped_thresholds(g.egg_baby_count(),t,3,SynergyS5Data.thresholds(config,"BABY"))
	c.eggs.egg_chance=float(config.baby.egg_pct)/100.0
	c.eggs.golden_egg_chance=float(config.baby.egg_pct)/100.0
	c.eggs.hatch_stages=int(config.baby.hatch_stages)
	c.eggs.breeder_stages_earlier=int(config.baby.earlier)
	c.eggs.golden_hatch_emera=int(config.baby.golden_emera)
	c.prices.sell.golden_egg=int(config.baby.golden_sell)
	g.eggs.config=c
	if g.egg_panel!=null:
		g.egg_panel.config=c

func _align_tooltip(g, tt: Dictionary) -> void:
	var tip=g.synergy_tooltip
	if tip==null:
		return
	if not bool(tip.text_config.get("_s5",false)):
		tip.text_config=tip.text_config.duplicate(true)
		tip.text_config["_s5"]=true
		for t in SynergyS5Data.ORDER:
			for block in tip.text_config.types.get(t,{}).get("tiers",[]):
				block.status="C"
				block.simulated=true
	if tip.shown_type not in SynergyS5Data.ORDER or not tip.is_open():
		return
	var current: int=int(tt.get(tip.shown_type,0))
	tip.active_tier=current
	for i in range(tip.tier_blocks.size()):
		var p: Panel=tip.tier_blocks[i]
		var active: bool=i+1==current
		p.set_meta("active",active)
		var note: Node=p.get_node_or_null("Note")
		if note!=null:
			p.remove_child(note)
			note.queue_free()
		var heading: Label=p.get_node_or_null("Heading")
		var body: Label=p.get_node_or_null("Text")
		if heading!=null:
			heading.add_theme_color_override("font_color",Color("#f7ca55") if active else Color("#aeb9ca"))
		if body!=null:
			body.add_theme_color_override("font_color",Color.WHITE if active else Color("#aeb9ca"))
		var old_style: StyleBox=p.get_theme_stylebox("panel")
		if old_style is StyleBoxFlat:
			var style: StyleBoxFlat=old_style.duplicate()
			style.border_color=Color("#f7ca55") if active else Color("#516175")
			style.bg_color=Color("#414353") if active else Color("#273441")
			p.add_theme_stylebox_override("panel",style)

func _fail(message: String) -> bool:
	status_message=message
	changed.emit()
	return false

func _publish(refresh_game: bool=false) -> void:
	persist()
	if refresh_game and host()!=null:
		host().board.refresh()
		host()._refresh_hud()
	changed.emit()

func _done(message: String) -> bool:
	status_message=message
	refresh_systems()
	_publish(true)
	return true

func _side_result(ok: bool) -> bool:
	status_message=side().status_message
	refresh_systems()
	_publish()
	return ok

func give_memory(id: String, type: String) -> bool:
	var u: UnitData=unit(id)
	if not can_act() or u==null or type not in SynergyS5Data.ORDER or has_type(u,type) or not side()._pay(int(config.memory.cost)):
		return _fail("Cannot buy this memory.")
	state.memories[id]=type
	return _done("Memory granted.")

func move_spotlight(index: int) -> bool:
	if not can_act() or bool(state.spotlight_moved) or index<0 or index>=24 or index==int(state.spotlight) or not side()._pay(int(config.light.move_cost)):
		return _fail("Cannot move spotlight.")
	state.spotlight=index
	state.spotlight_moved=true
	return _done("Spotlight moved.")

func spotlight_unit(id: String) -> bool:
	var u: UnitData=unit(id)
	if u==null or u.position_y<1:
		return _fail("Choose a deployed Pokémon.")
	return move_spotlight((u.position_y-1)*8+u.position_x)

func dig(index: int) -> bool:
	refresh_systems()
	if not can_act() or tier("GROUND")==0:
		return _fail("Ground synergy required.")
	var claimed: bool=index>=0 and index<24 and bool(side().state.revealed[index])
	var ok: bool=side().dig(index)
	if ok and claimed:
		state.buried_claimed+=1
	return _side_result(ok)

func claim_buried() -> bool:
	if not can_act() or tier("GROUND")==0:
		return _fail("Ground synergy required.")
	var n: int=0
	for i in range(24):
		if side().state.revealed[i] and side().claim_cell(i):
			n+=1
	state.buried_claimed+=n
	return _done("Claimed %d buried items."%n) if n>0 else _fail("Nothing to claim.")

func flower(index: int) -> bool:
	refresh_systems()
	return _side_result(side().flower_action(index))

func choose_wand(index: int, wand: String) -> bool:
	refresh_systems()
	if index<0 or index>=tier("FAIRY"):
		return _fail("Wand tier locked.")
	return _side_result(side().choose_wand(index,wand))

func give_charm(id: String) -> bool:
	return _side_result(side().give_charm(id))

func equip_tool(id: String, tool: String) -> bool:
	refresh_systems()
	return _side_result(side().use_tool(id,tool))

func assign_chef(id: String) -> bool:
	var u: UnitData=unit(id)
	var hats: int=int(config.gourmet.hats[tier("GOURMET")])
	if not can_act() or u==null or u.position_y<1 or not has_type(u,"GOURMET") or hats==0:
		return _fail("Choose a deployed Gourmet Pokémon.")
	state.chefs.erase(id)
	state.chefs.push_front(id)
	while state.chefs.size()>hats:
		state.chefs.pop_back()
	return _done("Chef assigned.")

func equip_scarf(index: int, id: String) -> bool:
	if not can_act() or unit(id)==null or index<0 or index>=state.scarves.size():
		return _fail("Cannot equip scarf.")
	state.scarves[index].holder=id
	return _done("Scarf equipped.")

func craft_scarf(index: int, item: String) -> bool:
	if not can_act() or index<0 or index>=state.scarves.size() or state.scarves[index].item!="SILK_SCARF" or item=="SILK_SCARF" or not config.normal.scarves.has(item) or not side()._pay(int(config.normal.craft_cost)):
		return _fail("Cannot craft scarf.")
	state.scarves[index].item=item
	return _done("Scarf crafted.")

func feed_berry(id: String) -> bool:
	var g=host()
	if not can_act() or g==null or not g.berries_on or unit(id)==null or g.berries.pouch.is_empty():
		return _fail("No berry available.")
	if g.berry_selected<0:
		g.berry_select(0)
	return _done("Berry equipped.") if g.berry_feed(id) else _fail("Cannot equip berry.")

func pick_berry(index: int) -> bool:
	var g=host()
	refresh_systems()
	if not can_act() or g==null or not g.berries_on or not g.berry_pick(index):
		return _fail("Cannot pick berry.")
	return _done("Berry picked.")

func before_fight() -> void:
	refresh_systems()
	if not uses_c6():
		side().before_fight()
	persist()

func prepare_round() -> void:
	refresh_systems()

func _distance(a: Vector2i,b: Vector2i) -> int:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))

func _board_cell(u: UnitData) -> Vector2i:
	return Vector2i(u.position_x,u.position_y)

func _rarity(u: UnitData) -> int:
	var g=host()
	var name_key: String=u.rarity
	return int(g.shop.config.buy_cost_by_tier.get(name_key,u.sell_price()))

func cook_round() -> int:
	var s: SideMechanicsModel=side()
	var amount: int=int(config.gourmet.dishes[tier("GOURMET")])
	var r: Dictionary=SynergyS5Data.seeded(int(state.seed),int(state.stage),"gourmet")
	var cooked: int=0
	for chef_id in state.chefs.duplicate():
		var chef: UnitData=unit(chef_id)
		if chef==null or chef.position_y<1:
			continue
		var targets: Array=[]
		for u in owned_units(true):
			if u!=chef and _distance(_board_cell(chef),_board_cell(u))<=1:
				targets.append(u)
		targets.sort_custom(func(a,b):
			if a.stars!=b.stars:
				return a.stars>b.stars
			if _rarity(a)!=_rarity(b):
				return _rarity(a)>_rarity(b)
			return a.position_y*8+a.position_x<b.position_y*8+b.position_x)
		for i in range(amount):
			var dish: String=s._resolve_dish(s.chef_dish(chef_id),r)
			if not s.config.catalog.has(dish):
				continue
			s._store_dish(dish)
			cooked+=1
			for target in targets.duplicate():
				if s.feed(target.id,dish):
					targets.erase(target)
					break
	return cooked

func _virtual_baby_eggs() -> void:
	var g=host()
	if g==null or not g.eggs_on or g.combat==null or g.combat.result!="LOSS":
		return
	var t: int=tier("BABY")
	if t==0:
		return
	var real: Array=EggData.baby_ids(g.eggs_config,g.board.model,g.synergy_config)
	var report: Dictionary=g.last_egg_report
	for u in owned_units(true):
		if u.id in real or not has_type(u,"BABY"):
			continue
		var chance: float=float(config.baby.egg_pct)/100.0
		var golden: bool=t>=3 and g.eggs.chance(chance)
		if not golden and not g.eggs.chance(chance):
			continue
		report.found=int(report.get("found",0))+1
		if golden:
			report.golden=true
		var new_id: String=g.eggs.create_egg(g.board.model,golden)
		if not new_id.is_empty():
			g.eggs.eggs[new_id].stacks=1
			report.eggs.append(new_id)
			if t==1:
				g.eggs.egg_chance=0.0
			if golden:
				g.eggs.golden_chance=0.0
	g.last_egg_report=report

func after_round(completed_stage: int) -> void:
	if not state.started or completed_stage<=int(state.last_completed):
		return
	var s: SideMechanicsModel=side()
	refresh_systems()
	if not uses_c6():
		s.after_round(completed_stage)
	if tier("GROUND")>0:
		for u in owned_units(true):
			if not has_type(u,"GROUND"):
				continue
			var index: int=(u.position_y-1)*8+u.position_x
			if "GROUND" not in s.unit_types(u):
				s._dig_cell(index,s.state.tool_holders.get("EXPLORER_KIT","")==u.id)
			if s.state.revealed[index] and s.claim_cell(index):
				state.buried_claimed+=1
	var ft: int=tier("FLORA")
	if ft>0:
		if ft==4 and s.unlocked_pots().size()==5:
			s.state.amaze_mulch+=1
		else:
			s.collect_mulch(int(config.flora.extra_mulch[ft]))
	cook_round()
	_virtual_baby_eggs()
	state.last_completed=completed_stage
	state.stage=completed_stage+1
	state.spotlight=SynergyS5Data.spotlight_for(int(state.seed),int(state.stage),int(state.spotlight))
	state.spotlight_moved=false
	_clear_combat()
	refresh_systems()
	_publish(true)

func apply_stats(e: CombatEntity, values: Dictionary) -> void:
	for k in values:
		var raw: Variant=values[k]
		if not (raw is int or raw is float) or not is_finite(float(raw)) or float(raw)!=floor(float(raw)):
			continue
		var n: int=int(raw)
		match k:
			"hp":
				var before: int=e.max_hp
				e.max_hp=maxi(1,e.max_hp+n)
				if e.hp>0:
					e.hp=clampi(e.hp+e.max_hp-before,1,e.max_hp)
			"atk": e.atk+=n
			"ap": e.ap+=n
			"def": e.def+=n
			"spe_def": e.spe_def+=n
			"shield": e.shield=maxi(0,e.shield+n)
			"speed": e.speed=maxi(0,e.speed+n)
			"pp": e.add_pp(n)
			"luck": e.luck_bonus+=n
			"dodge": e.dodge+=float(n)/100.0
			"crit": e.crit_chance_bonus+=float(n)/100.0
			"damage_block": e.damage_block+=n
			"pp_per_sec": e.bonus_pp_per_sec+=n

func _spot() -> Vector2i:
	return Vector2i(int(state.spotlight)%8,int(int(state.spotlight)/8))

func _legacy_effects(c: Dictionary, g) -> Array[Dictionary]:
	if g.combat.use_synergies and not g.combat.synergy_config.is_empty():
		return SynergyModel.active_effects(c,g.combat.synergy_config)
	var empty: Array[Dictionary]=[]
	return empty

func _effect_amount(effect: Dictionary, g, c: Dictionary) -> int:
	var n: int=int(effect.get("amount",0))
	var depth: int=clampi(int(g.combat.synergy_context.get("ground_depth",0)),0,int(g.combat.synergy_config.get("ground_max_depth",5)))
	if depth<int(effect.get("min_depth",0)):
		return 0
	match str(effect.get("scale","")):
		"ground_depth": n*=depth
		"dragon_stars":
			var stars: int=0
			for e in g.combat.entities:
				if e.team==0 and "DRAGON" in e.types:
					stars+=int(e.stars)
			n*=stars
		"active_types":
			var active: int=0
			for t in c:
				if SynergyModel.tier_of(t,int(c[t]),g.combat.synergy_config)>0:
					active+=1
			n*=active
	return n

func _flat(e: CombatEntity, effect: Dictionary, amount: int) -> void:
	var keys: Dictionary={"ap":"ap","atk_flat":"atk","def_flat":"def","spedef_flat":"spe_def","max_hp_flat":"hp","speed_flat":"speed","pp_per_sec":"pp_per_sec","damage_block":"damage_block"}
	if keys.has(effect.op):
		apply_stats(e,{str(keys[effect.op]):amount})

func _grass3(combat,e: CombatEntity) -> bool:
	return combat is SynergyS3CombatModel and bool(combat.s3_state.get(e.id,{}).get("grass4",false))

func _base_stat(combat,e: CombatEntity,key: String) -> int:
	if combat is ItemCombatModel:
		return combat._base_stat(e,key)
	var d: Dictionary=combat.stats.get(e.species,{})
	var n: float=float(d.get(key,0))
	if e.stars>=2 and e.species not in combat.star_no_merge and not combat.star_stats.is_empty():
		var block: Dictionary=combat.star_stats.get(e.species,combat.star_stats.get("default",{}))
		n*=float(block.get(str(e.stars),{}).get(key,1.0))
	return roundi(n)

func begin_combat() -> void:
	var g=host()
	if g==null or g.combat==null or not state.started:
		return
	if _combat_ref!=null and _combat_ref.get_ref()==g.combat:
		return
	_clear_combat()
	refresh_systems()
	var combat=g.combat
	_combat_ref=weakref(combat)
	if not uses_c6():
		side().begin_combat()
	var s: SideMechanicsModel=side()
	_fight_tiers=tiers()
	_event_cursor=combat.events.size()
	_next_light=int(config.light.interval_ms)
	_next_grass=int(config.grass.interval_ms)
	var actual: Dictionary=g._hud_synergy_counts()
	var legacy: Array[Dictionary]=_legacy_effects(actual,g)
	var desired_counts: Dictionary=counts()
	var now_effects: Array[Dictionary]=_legacy_effects(desired_counts,g)
	var old_types: Dictionary={}
	var c6_types: Dictionary={}
	var allies: Array=[]
	for e in combat.entities:
		if e.team==0 and e.hp>0:
			allies.append(e)
			c6_types[e.id]=e.types.duplicate()
			var types: Array=combat.synergy_config.get("species_types",{}).get(e.species,[]).duplicate()
			if combat is ItemCombatModel:
				for kind in combat.grants.get(e.id,[]):
					if kind not in types:
						types.append(kind)
			old_types[e.id]=types if unit(e.id)!=null else []
	var ft: int=int(_fight_tiers.FLORA)
	var growth: int=0
	var blooms: int=0
	for idx in s.unlocked_pots():
		var n: int=int(s.state.pots[idx].stage)
		growth+=n
		if n==s.config.flowers.pots[idx].forms.size()-1:
			blooms+=1
	var rows: int=SynergyS5Data.full_rows(config,s.state.depth)
	var excavated: bool=false
	for d in s.state.depth:
		if int(d)>=int(config.ground.max_depth):
			excavated=true
	var gt: int=int(_fight_tiers.GROUND)
	var nt: int=int(_fight_tiers.NORMAL)
	var light: int=int(_fight_tiers.LIGHT)
	var fairy: int=int(_fight_tiers.FAIRY)
	var art: int=int(_fight_tiers.ARTIFICIAL)
	var grass: int=int(_fight_tiers.GRASS)
	# Undo the old global ground and adjacent normal bonuses before adding S5.
	for effect in legacy:
		var t: String=str(effect.type)
		var amount: int=_effect_amount(effect,g,actual)
		for e in allies:
			if unit(e.id)==null or (effect.scope!="team" and t not in old_types[e.id]):
				continue
			if t=="GROUND":
				_flat(e,effect,-amount)
			elif t=="NORMAL" and effect.op=="shield_adjacent":
				for ally in allies:
					if unit(ally.id)!=null and _distance(e.cell(),ally.cell())<=int(effect.get("radius",1)):
						apply_stats(ally,{"shield":-amount})
			elif t=="GRASS":
				if effect.op=="heal_interval":
					e.interval_heal=0
					e.heal_interval_ms=0
					e.overheal_ratio=0.0
				elif effect.op=="ap" and not _grass3(combat,e):
					_flat(e,effect,-amount)
			elif int(_fight_tiers.STELLAR)>0 and t not in SynergyS5Data.ORDER and SynergyModel.tier_of(t,int(actual.get(t,0)),combat.synergy_config)!=SynergyModel.tier_of(t,int(desired_counts.get(t,0)),combat.synergy_config):
				_flat(e,effect,-amount)
	for e in allies:
		var u: UnitData=unit(e.id)
		if u!=null and gt>0 and excavated and "GROUND" in c6_types[e.id]:
			apply_stats(e,{"def":-int(s.config.buried.defense[gt]),"atk":-int(s.config.buried.attack[gt])})
		var types: Array=unit_types(u) if u!=null else e.types.duplicate()
		for t in types:
			if t not in e.types:
				e.types.append(t)
		if int(_fight_tiers.STELLAR)>0:
			for effect in now_effects:
				var t: String=str(effect.type)
				if t in SynergyS5Data.ORDER or SynergyModel.tier_of(t,int(actual.get(t,0)),combat.synergy_config)==SynergyModel.tier_of(t,int(desired_counts.get(t,0)),combat.synergy_config):
					continue
				if effect.scope=="team" or t in e.types:
					_flat(e,effect,_effect_amount(effect,g,desired_counts))
		var base_atk: int=_base_stat(combat,e,"atk")
		if "GROUND" in types and gt>0:
			var index: int=e.y*8+e.x
			var depth: int=int(s.state.depth[index]) if index>=0 and index<24 else 0
			var b: Dictionary=SynergyS5Data.ground_bonus(config,gt,depth,rows)
			apply_stats(e,{"def":b.def,"spe_def":b.spe_def,"atk":b.atk,"damage_block":b.armor})
		if light>0:
			var d: int=_distance(e.cell(),_spot())
			if d==0:
				_focus_id=e.id
				apply_stats(e,{"ap":config.light.ap,"atk":ceili(base_atk*float(config.light.atk_pct)/100.0)})
				if light>=2:
					apply_stats(e,{"pp_per_sec":config.light.pp_per_sec})
				if light>=3:
					apply_stats(e,{"def":roundi(_base_stat(combat,e,"defense")*float(config.light.def_pct)/100.0),"spe_def":roundi(_base_stat(combat,e,"special_defense")*float(config.light.def_pct)/100.0)})
					e.safeguard_until=maxi(e.safeguard_until,int(config.light.safeguard_ms))
				if light>=4:
					apply_stats(e,{"shield":config.light.shield})
			elif d==1:
				apply_stats(e,{"ap":config.light.near_ap,"shield":config.light.near_shield[light]})
		if "FLORA" in types and ft>0:
			apply_stats(e,{"hp":growth*int(config.flora.hp_per_growth),"ap":growth*int(config.flora.ap_per_growth[ft]),"shield":blooms*int(config.flora.bloom_shield) if ft==4 else 0})
		if "FAIRY" in types and fairy>0:
			apply_stats(e,{"shield":config.fairy.shield[fairy],"crit":config.fairy.crit[fairy],"luck":config.fairy.luck if fairy==4 else 0})
			if u!=null and "FAIRY" not in s.unit_types(u):
				_virtual_fairy[e.id]=true
		if "STELLAR" in types:
			apply_stats(e,{"hp":e.stars*int(config.stellar.hp_per_star),"ap":e.stars*int(config.stellar.ap_per_star)})
		var held: int=u.items.size() if u!=null else e.items.size()
		for id in s.state.tool_holders:
			if u!=null and s.state.tool_holders[id]==u.id:
				held+=1
		for scarf in state.scarves:
			if u!=null and scarf.holder==u.id:
				held+=1
				apply_stats(e,config.normal.scarves[scarf.item].stats)
				if nt==4 and "NORMAL" in types:
					apply_stats(e,{"atk":ceili(base_atk*float(config.normal.atk_pct)/100.0),"ap":config.normal.ap})
		if "ARTIFICIAL" in types and art>=2:
			var pct: int=held*int(config.artificial.item_pct[art])
			apply_stats(e,{"atk":roundi(base_atk*pct/100.0),"ap":pct,"shield":roundi(e.max_hp*pct/100.0)})
		if "NORMAL" in types and nt>0:
			for ally in allies:
				if _distance(e.cell(),ally.cell())<=1:
					apply_stats(ally,{"shield":config.normal.shield[nt]})
		if combat is SynergyS3CombatModel and grass<4 and combat.s3_state.has(e.id):
			combat.s3_state[e.id].grass4=false
		if "GRASS" in types and grass>0:
			e.interval_heal=int(config.grass.heal[grass])
			e.heal_interval_ms=int(config.grass.interval_ms)
			e.next_heal_ms=2147483647 # S5 owns the heal tick, converting overheal to shield.
			e.overheal_ratio=float(config.grass.overheal_pct)/100.0
	if not _virtual_fairy.is_empty() and not s._wands.is_empty():
		_deferred_wands=s._wands.duplicate()
		s._wands=[]
	persist()

func _resurrect(combat) -> void:
	if _revived or _focus_id.is_empty() or int(_fight_tiers.get("LIGHT",0))<4:
		return
	var e: CombatEntity=combat._entity_by_id(_focus_id)
	if e==null or e.hp>0:
		return
	_revived=true
	if combat.entity_at(e.x,e.y)!=null:
		var found: bool=false
		for y in range(6):
			for x in range(8):
				if combat.entity_at(x,y)==null:
					e.x=x
					e.y=y
					found=true
					break
			if found:
				break
		if not found:
			return
		combat._emit("move",e,e)
	e.hp=e.max_hp
	e.burn_until=0
	e.burn_next=0
	e.burn_source=""
	e.poison_until=0
	e.poison_next=0
	e.poison_source=""
	e.poison_stacks=0
	e.paralysis=0
	e.fatigue=0
	e.curse_death_at=0
	e.curse_source=""
	e.state="MOVING"
	if combat.finished and int(combat.time_ms)<CombatData.LIMIT and not combat.alive(1).is_empty():
		combat.finished=false
		combat.result=""

func sync_combat() -> void:
	var g=host()
	if g==null or g.combat==null or _combat_ref==null or _combat_ref.get_ref()!=g.combat:
		return
	var combat=g.combat
	if not uses_c6():
		side().sync_combat()
	_resurrect(combat)
	if combat is BerryCombatModel:
		while _berry_cursor<combat.eaten.size():
			var event: Dictionary=combat.eaten[_berry_cursor]
			_berry_cursor+=1
			var e: CombatEntity=combat._entity_by_id(str(event.id))
			if e!=null and e.team==0 and e.hp>0 and "GRASS" in e.types and int(_fight_tiers.GRASS)==4 and not _grass3(combat,e):
				e.ap+=int(config.grass.berry_ap)
	var s: SideMechanicsModel=side()
	while _event_cursor<combat.events.size():
		var event: Dictionary=combat.events[_event_cursor]
		_event_cursor+=1
		if _deferred_wands.is_empty():
			continue
		var src: CombatEntity=combat._entity_by_id(str(event.get("src","")))
		var dst: CombatEntity=combat._entity_by_id(str(event.get("dst","")))
		if src==null or dst==null:
			continue
		if event.type=="attack" and src.team==0 and dst.team==1 and src.hp>0 and dst.hp>0 and "FAIRY" in src.types:
			if _virtual_fairy.has(src.id):
				combat.damage(src,dst,maxi(1,roundi(src.atk*0.2*_deferred_wands.size())),true)
			else:
				# C6 already applied meals, hit counters and the Electric tool.
				# Temporarily mask those so only the natural wand effects replay.
				var old_hits: int=int(s._hits.get(src.id,0))
				var meals: Array=s._meals.get(src.id,[]).duplicate()
				var had_meals: bool=s._meals.has(src.id)
				var tool_holder: String=str(s.state.tool_holders.get("ELECTIRIZER",""))
				s._meals.erase(src.id)
				if tool_holder==src.id:
					s.state.tool_holders.erase("ELECTIRIZER")
				s._wands=_deferred_wands.duplicate()
				s._attack(src,dst)
				s._wands=[]
				s._hits[src.id]=old_hits
				if had_meals:
					s._meals[src.id]=meals
				if tool_holder==src.id:
					s.state.tool_holders["ELECTIRIZER"]=src.id
		elif event.type=="damage" and src.team==1 and dst.team==0 and dst.hp>0 and "FAIRY" in dst.types and not _virtual_fairy.has(dst.id) and "POUNCE_WAND" in _deferred_wands and s._near(src,dst) and s._chance(10):
			for enemy in combat.entities:
				if enemy.team==1 and enemy.hp>0 and s._near(dst,enemy):
					combat.damage(dst,enemy,maxi(1,roundi(float(event.get("amount",0))*0.3)),true)
	var light: int=int(_fight_tiers.LIGHT)
	while light>0 and _next_light<=int(combat.time_ms):
		for e in combat.entities:
			if e.team==0 and e.hp>0:
				var d: int=_distance(e.cell(),_spot())
				if d<=1:
					combat._heal_synergy(e,int(config.light.heal[light]) if d==0 else int(config.light.near_heal))
		_next_light+=int(config.light.interval_ms)
	var fairy: int=int(_fight_tiers.FAIRY)
	var grass: int=int(_fight_tiers.GRASS)
	while grass>0 and _next_grass<=int(combat.time_ms):
		for e in combat.entities:
			if e.team==0 and e.hp>0 and "GRASS" in e.types:
				var old_max: int=e.max_hp
				combat._heal_synergy(e,int(config.grass.heal[grass]),float(config.grass.overheal_pct)/100.0)
				# The pinned engine expresses overheal as added HP. Convert its
				# actual (status/berry-adjusted) excess to shield instead.
				var excess: int=maxi(0,e.max_hp-old_max)
				if excess>0:
					e.max_hp=old_max
					e.hp=clampi(e.hp-excess,1,e.max_hp)
					e.shield+=excess
		_next_grass+=int(config.grass.interval_ms)
	if fairy>0:
		for e in combat.entities:
			if e.team==0 and e.hp>0 and e.hp*2<e.max_hp and e.id in side().state.charms and e.id not in _charmed:
				_charmed.append(e.id)
				apply_stats(e,{"shield":10*fairy,"crit":5})

func sync(_delta: float = 0.0) -> void:
	ensure_attached()
	if not state.started:
		return
	var before: Dictionary=state.duplicate(true)
	if host()!=null:
		for id in state.memories.keys():
			if unit(id)==null:
				state.memories.erase(id)
		for id in state.chefs.duplicate():
			if unit(id)==null:
				state.chefs.erase(id)
		for scarf in state.scarves:
			if unit(str(scarf.holder))==null:
				scarf.holder=""
	refresh_systems()
	if not uses_c6():
		side().sync(_delta)
	if not uses_c6():
		state.fallback=side().snapshot()
	if not SynergyS5Data.same(before,state):
		_publish()

func snapshot() -> Dictionary:
	var out: Dictionary=state.duplicate(true)
	out.fallback={} if uses_c6() else side().snapshot()
	return out

func persist() -> void:
	state.fallback={} if uses_c6() else side().snapshot()
	var g=host()
	if g!=null:
		g.last_offline_launch[SynergyS5Data.SAVE_KEY]=state.duplicate(true)
		if uses_c6():
			side().persist()

func preflight(saved_snapshot: Dictionary) -> bool:
	var p: Variant=saved_snapshot.get("progress",{})
	if not p is Dictionary or not p.get("launch",{}) is Dictionary:
		return false
	var launch: Dictionary=p.get("launch",{})
	return not launch.has(SynergyS5Data.SAVE_KEY) or SynergyS5Data.validate_state(config,launch[SynergyS5Data.SAVE_KEY])

func _restore(saved: Dictionary) -> void:
	state=SynergyS5Data.normalize(saved)
	_clear_combat()
	if not uses_c6():
		if not state.fallback.is_empty():
			side().state=SideMechanicsData.normalize(state.fallback)
		else:
			side().start_match(int(state.seed))
	state.fallback={}
	ensure_attached()
	refresh_systems()
	_publish()

func after_restore(saved_snapshot: Dictionary) -> void:
	if not preflight(saved_snapshot):
		return
	var launch: Dictionary=saved_snapshot.get("progress",{}).get("launch",{})
	if launch.has(SynergyS5Data.SAVE_KEY):
		_restore(launch[SynergyS5Data.SAVE_KEY])
	else:
		start_match()

func restore_json(text: String) -> bool:
	var saved: Variant=SynergyS5Data.parse_json(text)
	if not SynergyS5Data.validate_state(config,saved):
		return false
	_restore(saved)
	return true
