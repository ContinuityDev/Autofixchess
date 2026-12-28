extends RefCounted
class_name CombatRulesModel

var config: Dictionary = {}
var states: Dictionary = {}
var pending: Array[Dictionary] = []
var indicators: Array[Dictionary] = []
var history: Array[Dictionary] = []
var counters: Dictionary = {}
var cc_until: Dictionary = {}
var dormant_curses: Dictionary = {}
var weather: String = "NEUTRAL"
var auto_triggers: bool = true
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _combat_ref: WeakRef
var _host_ref: WeakRef
var _serial: int = 0
var _impact: bool = false
var _suppress_attack: bool = false
var _attack_ctx: Dictionary = {}
var _heal_depth: int = 0
var _armor_depth: Dictionary = {}
var _direct_heal: Dictionary = {}
var _legacy_flinch: Dictionary = {}
var _update_id: String = ""

static func owner_of(o: Object) -> Variant:
	if o == null or not o.has_meta("c4_rules"):
		return null
	var ref: Variant = o.get_meta("c4_rules")
	return ref.get_ref() if ref is WeakRef else null

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = p_config
	if p_host != null:
		_host_ref = weakref(p_host)

func combat() -> CombatModel:
	return _combat_ref.get_ref() if _combat_ref != null else null

func host() -> Object:
	return _host_ref.get_ref() if _host_ref != null else null

func attach(c: CombatModel) -> bool:
	if c == null or not CombatRulesData.validate_config(config):
		return false
	if owner_of(c) == self:
		return true
	var script: Script = c.get_script()
	var adapter: Script
	match script.resource_path:
		"res://scripts/combat_model.gd": adapter = BaseAdapter
		"res://scripts/item_combat_model.gd": adapter = ItemAdapter
		"res://scripts/berry_combat_model.gd": adapter = BerryAdapter
		"res://scripts/synergy_effects_combat_model.gd": adapter = S2Adapter
		"res://scripts/synergy_s3_combat_model.gd": adapter = S3Adapter
		"res://scripts/synergy_s4_combat_model.gd": adapter = S4Adapter
		_: return false
	var saved: Dictionary = {}
	for prop in c.get_property_list():
		if (int(prop.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			saved[str(prop.name)] = c.get(str(prop.name))
	c.set_script(adapter)
	for key in saved:
		if key not in ["star_no_merge","star_max_stars"]:
			c.set(key,saved[key])
	for key in ["star_no_merge","star_max_stars"]:
		if saved.has(key):
			c.set(key,saved[key])
	_combat_ref = weakref(c)
	c.set_meta("c4_rules",weakref(self))
	rng.seed = c.initial_seed+404
	states.clear()
	pending.clear()
	history.clear()
	indicators.clear()
	counters.clear()
	cc_until.clear()
	dormant_curses.clear()
	sync_weather()
	return true

func sync_weather() -> void:
	var h: Object = host()
	if h != null:
		var w: Variant = h.get("weather")
		if w != null:
			weather = str(w.get("weather")) if w.get("weather") != null else weather

func _now() -> int:
	var c = combat()
	return c.time_ms if c != null else 0

func entity(id: String) -> CombatEntity:
	var c = combat()
	return c._entity_by_id(id) if c != null else null

func _entries(e: CombatEntity) -> Dictionary:
	if not states.has(e.id):
		states[e.id] = {}
	return states[e.id]

func _entry(e: CombatEntity,id: String) -> Dictionary:
	return states.get(e.id, {}).get(id,{})

func _legacy(e: CombatEntity,id: String) -> Dictionary:
	var c = combat()
	if c == null:
		return {}
	match id:
		"armor_reduction","protect":
			if c is ItemCombatModel:
				return c.fx.get(e.id,{})
		"wound":
			if c is ItemCombatModel and c.fx.has(e.id):
				return c.fx[e.id]
			if c is SynergyEffectsCombatModel:
				return c.s2_state.get(e.id,{})
		"silence":
			if c is SynergyEffectsCombatModel:
				return c.s2_state.get(e.id,{})
		"freeze","flinch":
			if c is SynergyS3CombatModel:
				return c.s3_state.get(e.id,{})
	return {}

func _legacy_left(e: CombatEntity,id: String) -> int:
	var t: int = _now()
	match id:
		"burn": return maxi(0,e.burn_until-t)
		"poison": return maxi(0,e.poison_until-t)
		"paralysis": return e.paralysis
		"fatigue": return e.fatigue
		"curse": return maxi(0,e.curse_death_at-t)
		"rune_protect": return maxi(0,e.safeguard_until-t)
		"armor_reduction": return maxi(0,int(_legacy(e,id).get("armor_until",0))-t)
		"freeze": return maxi(0,int(_legacy(e,id).get("freeze_left",0)))
		"silence","flinch","wound","protect": return maxi(0,int(_legacy(e,id).get(id+"_until",0))-t)
	return 0

func remaining(e: CombatEntity, status_id: String) -> int:
	if e == null or e.hp <= 0:
		return 0
	var id: String = CombatRulesData.normalize(config,status_id)
	if id.is_empty():
		return 0
	var left: int = maxi(0,int(_entry(e,id).get("until",0))-_now())
	# These fields are authoritative; berries and tidal waves can cleanse them.
	if id in ["burn","poison","paralysis","fatigue"]:
		return _legacy_left(e,id)
	return maxi(left,_legacy_left(e,id))

func has_status(e: CombatEntity, status_id: String) -> bool:
	return remaining(e,status_id)>0

func active_statuses(e: CombatEntity) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if e == null:
		return result
	for id in config.get("order",[]):
		var left: int = remaining(e,str(id))
		if left <= 0:
			continue
		var d: Dictionary = _entry(e,str(id))
		var src: String = str(d.get("source",""))
		if src.is_empty():
			match str(id):
				"burn": src=e.burn_source
				"poison": src=e.poison_source
				"curse": src=e.curse_source
		result.append({"id":str(id),"remaining_ms":left,"stacks":e.poison_stacks if id=="poison" else 1,"source":src})
	return result

func blocked(e: CombatEntity) -> bool:
	return e == null or has_status(e,"rune_protect")

func grant_immunity(e: CombatEntity, status_id: String) -> void:
	var id: String = CombatRulesData.normalize(config,status_id)
	if e == null or id.is_empty():
		return
	var immune: Array = e.get_meta("c4_immunities",[])
	if id not in immune:
		immune.append(id)
	e.set_meta("c4_immunities",immune)

func _skydiving(e: CombatEntity) -> bool:
	var c = combat()
	return c is SynergyS4CombatModel and c.is_skydiving(e)

func _indicator(e: CombatEntity,label: String, color: String = "text") -> void:
	indicators.push_front({"id":e.id,"text":label,"color":color,"t":_now(),"start":_now()})

func _count(e: CombatEntity,key: String) -> void:
	if not counters.has(e.id):
		counters[e.id] = {"crits":0,"dodges":0,"attacks":0,"blocked":0,"launched":0}
	counters[e.id][key] = int(counters[e.id].get(key,0))+1

func apply_status(target: CombatEntity, status_id: String, source: CombatEntity = null, duration_ms: int = -1, stacks: int = 1) -> bool:
	var c = combat()
	var id: String = CombatRulesData.normalize(config,status_id)
	var spec: Dictionary = CombatRulesData.status(config,id)
	if c == null or c.finished or target == null or target.hp <= 0 or spec.is_empty():
		return false
	if duration_ms < 0:
		duration_ms = int(spec.duration_ms)
	if duration_ms <= 0:
		return false
	var t: int = _now()
	var negative: bool = str(spec.kind)=="negative"
	var interactions: Dictionary = config.interactions
	if negative and (blocked(target) or id in target.get_meta("c4_immunities",[])):
		return false
	if negative and c is BerryCombatModel:
		var berry: Dictionary = c.berry_state.get(target.id,{})
		if id in berry.get("immune",[]):
			return false
	if id in interactions.hard_cc and (t < int(cc_until.get(target.id,0)) or t < int(_legacy(target,"freeze").get("cc_until",0))):
		return false
	if id in interactions.skydiving_blocks and _skydiving(target):
		return false
	if id == "charm" and (source == null or source.hp <= 0):
		return false
	if id == "protect" and has_status(target,"rage"):
		return false
	var left: int = remaining(target,id)
	if left > 0 and str(spec.refresh)=="none":
		return false
	if id=="curse" and left>0:
		_lethal(target,source)
		return true
	var mult: float = float(config.weather.get(weather,{}).get(id,1.0))
	if id in interactions.rage_shortens and has_status(target,"rage"):
		mult *= 0.5
	if negative:
		mult *= 1.0-clampf(float(target.get_meta("c4_duration_reduction",0.0)),0.0,1.0)
		if c is SynergyS4CombatModel and id in ["silence","flinch","freeze"]:
			var aquatic: Dictionary = c.s4_state.get(target.id,{})
			mult*=1.0-clampf(float(aquatic.get("aquatic_reduction",0.0)),0.0,1.0)
	duration_ms = roundi(duration_ms*mult)
	if duration_ms <= 0:
		return false
	if id=="curse" and dormant_curses.has(target.id):
		duration_ms = mini(duration_ms,int(dormant_curses[target.id]))
		dormant_curses.erase(target.id)
	var ms: int = maxi(left,duration_ms)
	var entry: Dictionary = _entry(target,id)
	var src: CombatEntity = source if source != null else target
	entry["until"] = t+ms
	entry["source"] = src.id
	_entries(target)[id] = entry
	match id:
		"burn":
			if left<=0:
				target.burn_next=t+1000
			target.burn_until=t+ms
			target.burn_source=src.id
		"poison":
			if left<=0:
				target.poison_next=t+1000
				target.poison_stacks=0
			target.poison_stacks=mini(3,target.poison_stacks+maxi(1,stacks))
			target.poison_until=t+ms
			target.poison_source=src.id
		"paralysis": target.paralysis=ms
		"fatigue": target.fatigue=ms
		"flinch":
			entry["halt_until"]=maxi(int(entry.get("halt_until",0)),t+int(interactions.flinch_halt_ms))
			_cancel_windup(target)
		"locked":
			if not entry.has("range"):
				entry["range"]=target.range
			target.range=1
		"rage":
			if not entry.has("speed_bonus"):
				var bonus: int = int(CombatRulesData.pac(config,"RAGE","speedBonus"))
				entry["speed_bonus"]=bonus
				target.speed+=bonus
				remove_status(target,"protect")
				for cc in ["sleep","freeze"]:
					var old: Dictionary = _entry(target,cc)
					if not old.is_empty():
						old.until=t+roundi(remaining(target,cc)*0.5)
				var s3: Dictionary = _legacy(target,"freeze")
				if not s3.is_empty():
					s3.freeze_left=roundi(int(s3.get("freeze_left",0))*0.5)
		"rune_protect": cleanse(target)
	if id in interactions.curse_links:
		var link: String = str(interactions.curse_links[id])
		if not has_status(target,link):
			apply_status(target,link,src,int(interactions.curse_fate_ms) if link=="curse" else int(interactions.curse_substatus_ms))
	history.append({"t":t,"id":target.id,"status":id,"source":src.id,"action":"apply","duration_ms":ms})
	return true

func remove_status(e: CombatEntity, status_id: String) -> void:
	if e == null:
		return
	var id: String = CombatRulesData.normalize(config,status_id)
	var en: Dictionary = _entry(e,id)
	var old: bool = has_status(e,id) or not en.is_empty()
	if states.has(e.id):
		states[e.id].erase(id)
	match id:
		"burn":
			e.burn_until=0
			e.burn_next=0
			e.burn_source=""
		"poison":
			e.poison_until=0
			e.poison_next=0
			e.poison_stacks=0
			e.poison_source=""
		"paralysis": e.paralysis=0
		"fatigue": e.fatigue=0
		"curse":
			e.curse_death_at=0
			e.curse_source=""
		"rune_protect": e.safeguard_until=0
		"locked":
			if en.has("range"):
				e.range=int(en.range)
		"rage":
			e.speed=maxi(0,e.speed-int(en.get("speed_bonus",0)))
		"freeze":
			var legacy: Dictionary = _legacy(e,id)
			if not legacy.is_empty():
				legacy.freeze_until=0
				legacy.freeze_left=0
				legacy.cc_until=_now()+int(config.cc_cooldown_ms)
		"armor_reduction","silence","wound","protect","flinch":
			var legacy: Dictionary = _legacy(e,id)
			if not legacy.is_empty():
				legacy["armor_until" if id=="armor_reduction" else id+"_until"]=0
			if id=="wound" and combat() is SynergyEffectsCombatModel:
				var c: Variant = combat()
				if c.s2_state.has(e.id):
					c.s2_state[e.id].wound_until=0
	if id=="flinch":
		_legacy_flinch.erase(e.id)
	if old and id in config.interactions.hard_cc:
		cc_until[e.id]=_now()+int(config.cc_cooldown_ms)
		if id in ["freeze","sleep","locked"] and e.hp>0:
			_indicator(e,"AWAKE" if id=="sleep" else "FREED")
	if old:
		history.append({"t":_now(),"id":e.id,"status":id,"action":"remove"})

func cleanse(e: CombatEntity) -> int:
	if e == null:
		return 0
	var removed: int = 0
	for id in config.order:
		if str(config.statuses[id].kind)!="negative":
			continue
		if has_status(e,str(id)):
			if id=="curse":
				dormant_curses[e.id]=remaining(e,"curse")+int(CombatRulesData.pac(config,"CURSE","cleanseDelayMs"))
			remove_status(e,str(id))
			removed+=1
	if removed>0:
		_indicator(e,"CLEANSED")
	return removed

func _cancel_windup(e: CombatEntity) -> void:
	for i in range(pending.size()-1,-1,-1):
		var attack: Dictionary = pending[i]
		if str(attack.src)==e.id and _now()-int(attack.start)<float(attack.windup_ms):
			pending.remove_at(i)

func _flinch_halt(e: CombatEntity) -> bool:
	if not has_status(e,"flinch"):
		return false
	var en: Dictionary = _entry(e,"flinch")
	if not en.is_empty():
		return _now()<int(en.get("halt_until",0))
	var until: int = int(_legacy(e,"flinch").get("flinch_until",0))
	var previous: Dictionary = _legacy_flinch.get(e.id,{})
	if int(previous.get("until",0))!=until:
		previous={"until":until,"halt":_now()+mini(remaining(e,"flinch"),int(config.interactions.flinch_halt_ms))}
		_legacy_flinch[e.id]=previous
		_cancel_windup(e)
	return _now()<int(previous.get("halt",0))

func can_act(e: CombatEntity) -> bool:
	return e != null and e.hp>0 and not _skydiving(e) and not has_status(e,"freeze") and not has_status(e,"sleep") and not _flinch_halt(e)

func can_move(e: CombatEntity) -> bool:
	return can_act(e) and not has_status(e,"locked")

func can_cast(e: CombatEntity) -> bool:
	return can_act(e) and not has_status(e,"silence") and not has_status(e,"charm")

func _lethal(e: CombatEntity,src: CombatEntity) -> void:
	var c = combat()
	if c != null and e.hp>0:
		c._synergy_damage(src if src!=null else e,e,int(config.interactions.curse_damage),false,true)

func _shorten(e: CombatEntity,id: String,delta: int) -> void:
	var en: Dictionary = _entry(e,id)
	if en.is_empty():
		return
	en.until=int(en.until)-delta
	if int(en.until)<=_now():
		remove_status(e,id)

func tick_unit(u: CombatEntity) -> void:
	var c = combat()
	var t: int = _now()
	if c == null or u.hp<=0:
		return
	sync_weather()
	# Hard CC expires before this tick's action.
	if has_status(u,"burn") and not _entry(u,"freeze").is_empty():
		_shorten(u,"freeze",int(config.tick_ms)*(int(config.interactions.burn_freeze_factor)-1))
	var entries: Dictionary = _entries(u)
	for id in entries.keys():
		var en: Dictionary = entries[id]
		if id in ["burn","poison","paralysis","fatigue"] and _legacy_left(u,id)==0:
			entries.erase(id)
			continue
		if int(en.until)<=t and id not in ["burn","poison","paralysis","fatigue"]:
			if id=="curse":
				var src: CombatEntity = entity(str(en.source))
				remove_status(u,id)
				_lethal(u,src)
			else:
				remove_status(u,id)
		if u.hp<=0:
			return
	if has_status(u,"charm"):
		var src: CombatEntity = entity(str(_entry(u,"charm").get("source","")))
		if src==null or src.hp<=0:
			remove_status(u,"charm")
	for variant in config.interactions.curse_links:
		if not has_status(u,str(variant)):
			continue
		var link: String = str(config.interactions.curse_links[variant])
		if not has_status(u,link):
			apply_status(u,link,entity(str(_entry(u,str(variant)).get("source",""))),int(config.interactions.curse_fate_ms) if link=="curse" else int(config.interactions.curse_substatus_ms))
	if not c.use_synergies:
		if u.burn_next>0 and u.burn_next<=u.burn_until and t>=u.burn_next:
			var src: CombatEntity = entity(u.burn_source)
			var mult: float = float(config.interactions.fire_burn_multiplier) if "FIRE" in types(u) else 1.0
			c._synergy_damage(src if src!=null else u,u,maxi(1,roundi(u.max_hp*0.05*mult)),false,true)
			u.burn_next+=1000
		if u.hp>0 and u.poison_next>0 and u.poison_next<=u.poison_until and t>=u.poison_next:
			var src: CombatEntity = entity(u.poison_source)
			c._synergy_damage(src if src!=null else u,u,maxi(1,roundi(u.max_hp*0.05*u.poison_stacks)),false,true)
			u.poison_next+=1000
		if u.burn_until<=t:
			remove_status(u,"burn")
		if u.poison_until<=t:
			remove_status(u,"poison")
	if _legacy_left(u,"flinch")>0:
		_flinch_halt(u)
	if not u.passive and t>=35000 and remaining(u,"rage")<CombatData.LIMIT-t+int(config.tick_ms):
		apply_status(u,"rage",u,CombatData.LIMIT-t+int(config.tick_ms))
	for i in range(indicators.size()-1,-1,-1):
		if t-int(indicators[i].t)>=int(config.layout.float_ms):
			indicators.remove_at(i)

func types(e: CombatEntity) -> Array:
	return CombatRulesData.types_of(combat(),e)

func silenced_snapshot() -> Dictionary:
	var result: Dictionary = {}
	var c = combat()
	if c!=null:
		for e in c.entities:
			if has_status(e,"silence"):
				result[e.id]=e.pp
	return result

func restore_silenced(snapshot: Dictionary) -> void:
	for id in snapshot:
		var e: CombatEntity = entity(str(id))
		if e!=null and e.pp>int(snapshot[id]):
			e.pp=int(snapshot[id])

func forced_target(u: CombatEntity) -> Dictionary:
	var c = combat()
	if c==null:
		return {}
	if has_status(u,"charm"):
		return {"forced":true,"target":entity(str(_entry(u,"charm").get("source","")))}
	if not has_status(u,"confusion") or rng.randf()<0.5:
		return {}
	var candidates: Array[CombatEntity] = []
	var nearest: int = 999
	for e in c.entities:
		if e.hp<=0 or e==u or _skydiving(e):
			continue
		var d: int = absi(u.x-e.x)+absi(u.y-e.y)
		if d>u.range:
			continue
		if d<nearest:
			candidates.clear()
			nearest=d
		if d==nearest:
			candidates.append(e)
	candidates.append(u)
	return {"forced":true,"target":candidates[rng.randi_range(0,candidates.size()-1)]}

func step_toward(u: CombatEntity, target: CombatEntity, reach: int) -> void:
	var c = combat()
	if c==null or target==null or not can_move(u):
		return
	var start: Vector2i = u.cell()
	var queue: Array[Vector2i] = [start]
	var first: Dictionary = {start:start}
	var cursor: int = 0
	while cursor<queue.size():
		var cell: Vector2i = queue[cursor]
		cursor+=1
		if maxi(absi(cell.x-target.x),absi(cell.y-target.y))<=reach:
			if cell!=start:
				var next: Vector2i = first[cell]
				u.x=next.x
				u.y=next.y
				c._emit("move",u,u)
			return
		for dy in range(-1,2):
			for dx in range(-1,2):
				var n: Vector2i = cell+Vector2i(dx,dy)
				if not c._bounds(n) or first.has(n) or c.entity_at(n.x,n.y)!=null:
					continue
				first[n]=n if cell==start else first[cell]
				queue.append(n)

func charm_action(u: CombatEntity) -> void:
	var target: CombatEntity = entity(str(_entry(u,"charm").get("source","")))
	if target!=null and target.hp>0 and can_move(u):
		u.target_id=target.id
		u.state="MOVING"
		step_toward(u,target,1)
		u.cooldown=roundi(400.0/(0.5+u.eff_speed()/100.0))

func timing(u: CombatEntity,target: CombatEntity) -> Dictionary:
	return CombatRulesData.attack_timing(config,u.speed,maxi(absi(u.x-target.x),absi(u.y-target.y)),u.paralysis>0)

func should_delay(u: CombatEntity) -> bool:
	return not _impact and u.range>=int(config.attack.ranged_min_range)

func queue_attack(u: CombatEntity,target: CombatEntity) -> void:
	var c = combat()
	if c==null or target==null or target.hp<=0:
		return
	var t: Dictionary = timing(u,target)
	_serial+=1
	var p: Dictionary = {"id":_serial,"src":u.id,"dst":target.id,"start":c.time_ms,"elapsed":0,"windup_ms":t.windup_ms,"travel_ms":t.travel_ms,"total_ms":t.total_ms,"impact_ms":CombatRulesData.impact_delay(config,float(t.total_ms)),"x":target.x,"y":target.y,"ranged":true}
	pending.append(p)
	_count(u,"launched")
	c._emit("attack",u,target)

func due_attacks(u: CombatEntity) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var t: int = _now()
	var keep: Array[Dictionary] = []
	for p in pending:
		var src: CombatEntity = entity(str(p.src))
		var dst: CombatEntity = entity(str(p.dst))
		if src==null or dst==null or src.hp<=0 or dst.hp<=0:
			continue
		p.elapsed=t-int(p.start)
		if src==u and int(p.elapsed)>=int(p.impact_ms):
			if can_act(src) and not has_status(src,"charm"):
				result.append(p)
		else:
			keep.append(p)
	pending=keep
	return result

func projectile_progress(p: Dictionary) -> float:
	return clampf((float(p.get("elapsed",0))-float(p.get("windup_ms",0)))/maxf(0.001,float(p.get("travel_ms",0))),0,1)

func can_dodge(target: CombatEntity,attacker: CombatEntity) -> bool:
	if target==null or attacker==null:
		return false
	for id in config.dodge.disabled_by:
		if has_status(target,str(id)):
			return false
	for id in config.dodge.ignore_items:
		if id in attacker.items:
			return false
	var c = combat()
	if c is ItemCombatModel and attacker.team!=target.team and c._has(attacker,"dodge_ignore"):
		return false
	return CombatRulesData.dodge_chance(config,target.dodge,has_status(attacker,"blinded"),attacker.luck_bonus)>0.0

func begin_attack(u: CombatEntity,target: CombatEntity) -> Dictionary:
	var c = combat()
	var ctx: Dictionary = {"src":u.id,"dst":target.id,"pp":silenced_snapshot(),"crit":false,"dealt":0,"dodge":false,"previous":_attack_ctx,"old_crit":c.crit_enabled}
	_count(u,"attacks")
	if can_dodge(target,u):
		ctx.dodge=rng.randf()<CombatRulesData.dodge_chance(config,target.dodge,has_status(u,"blinded"),u.luck_bonus)
	if bool(ctx.dodge):
		_count(target,"dodges")
		_indicator(target,"DODGE","dodge")
		if not _impact:
			c._emit("attack",u,target)
		u.add_pp(7)
		if u.pp_per_attack>0:
			u.add_pp(u.pp_per_attack)
	else:
		var negated: bool = false
		for item in config.crit.negate_items:
			if item in target.items:
				negated=true
		ctx.crit=c.crit_enabled and not negated and rng.randf()<CombatRulesData.crit_chance(config,u.crit_chance_bonus)
		c.crit_enabled=false
		var multiplier: float = CombatRulesData.crit_multiplier(config,u.crit_power_bonus,target.crit_reduction) if bool(ctx.crit) else 1.0
		ctx["atk_delta"]=roundi(u.atk*multiplier)-u.atk
		u.atk+=int(ctx.atk_delta)
		_attack_ctx=ctx
	return ctx

func end_attack(ctx: Dictionary) -> void:
	var c = combat()
	if c==null:
		return
	var src: CombatEntity = entity(str(ctx.src))
	var dst: CombatEntity = entity(str(ctx.dst))
	c.crit_enabled=bool(ctx.old_crit)
	if src!=null:
		src.atk-=int(ctx.get("atk_delta",0))
	restore_silenced(ctx.pp)
	_attack_ctx=ctx.previous
	if src==null or dst==null or int(ctx.dealt)<=0:
		return
	if bool(ctx.crit):
		_count(src,"crits")
		_indicator(dst,"CRIT %d" % int(ctx.dealt),"crit")
	if src.team!=dst.team:
		trigger_type_status(src,dst,false)

func trigger_type_status(u: CombatEntity,target: CombatEntity,from_cast: bool) -> bool:
	if not auto_triggers or u==null or u.hp<=0 or not bool(config.triggers.enabled):
		return false
	var tr: Dictionary = config.triggers
	if from_cast:
		if not bool(tr.on_cast):
			return false
	else:
		if target==null or u.team==target.team:
			return false
		var n: int = int(u.get_meta("c4_landed",0))+1
		u.set_meta("c4_landed",n)
		if n%int(tr.basic_every)!=0 or rng.randf()>=float(tr.basic_chance_percent)/100.0:
			return false
	var id: String = str(tr.species_overrides.get(u.species,u.ability.get("c4_status","")))
	if id.is_empty():
		var t: Array = types(u)
		for typ in tr.type_order:
			if typ in t:
				id=str(tr.cast_overrides.get(typ,tr.by_type.get(typ,"")) if from_cast else tr.by_type.get(typ,""))
				break
	var spec: Dictionary = CombatRulesData.status(config,id)
	if spec.is_empty():
		return false
	if str(spec.kind)=="positive":
		return apply_status(u,id,u)
	if target==null or target.team==u.team:
		var c = combat()
		if c!=null:
			target=c._target(u,c.alive(1-u.team))
	return target!=null and target.team!=u.team and apply_status(target,id,u)

func effective_armor(e: CombatEntity,special: bool = false) -> int:
	var armor: int = e.spe_def if special else e.def
	if has_status(e,"armor_reduction"):
		var legacy: Dictionary = _legacy(e,"armor_reduction")
		var ratio: float = float(legacy.get("armor_ratio",0.5)) if _legacy_left(e,"armor_reduction")>0 else 0.5
		armor=roundi(armor*(1.0-ratio))
	return armor

func before_damage(src: CombatEntity,dst: CombatEntity,power: int,special: bool,true_damage: bool) -> Dictionary:
	var ctx: Dictionary = {"src":src,"dst":dst,"power":power,"blocked":false,"def":dst.def,"spe_def":dst.spe_def,"dodge":dst.dodge,"reserve":0,"pp":silenced_snapshot(),"attack":false}
	if power<=0 or dst.hp<=0:
		ctx.blocked=true
		return ctx
	if has_status(dst,"protect"):
		ctx.blocked=true
		_count(dst,"blocked")
		_indicator(dst,"BLOCKED")
		return ctx
	if not special and not _attack_ctx.is_empty() and str(_attack_ctx.src)==src.id and str(_attack_ctx.dst)==dst.id:
		# The parent's physical/true shares have already been computed. Restore
		# the actual ATK before damage hooks, retaliation and item passives.
		src.atk-=int(_attack_ctx.get("atk_delta",0))
		_attack_ctx.atk_delta=0
		ctx.attack=true
	if has_status(src,"rage"):
		ctx.power=roundi(float(ctx.power)*CombatRulesData.pac(config,"RAGE","damageMultiplier"))
	var engine = combat()
	if engine is SynergyS3CombatModel and has_status(dst,"freeze") and not engine.is_frozen(dst):
		var ice_state: Dictionary = engine.s3_state.get(src.id,{})
		if bool(ice_state.get("sheer_cold",false)):
			ctx.power=roundi(float(ctx.power)*(1.0+float(engine.s3_config.get("ice",{}).get("frozen_damage_bonus",0.3))))
	dst.dodge=0.0
	var depth: int = int(_armor_depth.get(dst.id,0))
	if depth==0 and _legacy_left(dst,"armor_reduction")==0:
		dst.def=effective_armor(dst)
		dst.spe_def=effective_armor(dst,true)
	_armor_depth[dst.id]=depth+1
	ctx["applied_def"]=dst.def
	ctx["applied_spe_def"]=dst.spe_def
	var c = combat()
	if has_status(dst,"flinch") and dst.shield>0 and _legacy_left(dst,"flinch")==0 and (c==null or c.use_synergies):
		var scaled: float = float(ctx.power)*(maxf(0.0,1.0+src.ap/100.0) if special else 1.0)
		var amount: int = int(ctx.power) if true_damage else maxi(1,roundi(scaled*20.0/maxf(1.0,20.0+(dst.spe_def if special else dst.def)))-dst.damage_block)
		var shield: int = mini(dst.shield,ceili(amount*0.5))
		ctx.reserve=dst.shield-shield
		dst.shield=shield
	return ctx

func after_damage(ctx: Dictionary,dealt: int) -> int:
	var dst: CombatEntity = ctx.dst
	var src: CombatEntity = ctx.src
	if not bool(ctx.blocked):
		_armor_depth[dst.id]=maxi(0,int(_armor_depth.get(dst.id,1))-1)
		dst.def=int(ctx.def)+dst.def-int(ctx.get("applied_def",ctx.def))
		dst.spe_def=int(ctx.spe_def)+dst.spe_def-int(ctx.get("applied_spe_def",ctx.spe_def))
		dst.dodge=float(ctx.dodge)
		if dst.hp>0:
			dst.shield+=int(ctx.reserve)
	restore_silenced(ctx.pp)
	if bool(ctx.attack) and not _attack_ctx.is_empty():
		_attack_ctx.dealt=int(_attack_ctx.dealt)+dealt
	if dealt>0 and dst.hp>0:
		_shorten(dst,"sleep",int(CombatRulesData.pac(config,"SLEEP","damageDurationReductionMs")))
		if str(_entry(dst,"charm").get("source",""))==src.id:
			_shorten(dst,"charm",int(CombatRulesData.pac(config,"CHARM","damageDurationReductionMs")))
	if dst.hp<=0:
		_clear_dead(dst)
	return dealt

func _clear_dead(e: CombatEntity) -> void:
	for id in _entries(e).keys():
		remove_status(e,str(id))
	states.erase(e.id)
	for i in range(pending.size()-1,-1,-1):
		if str(pending[i].src)==e.id or str(pending[i].dst)==e.id:
			pending.remove_at(i)

func heal_amount(e: CombatEntity,power: int) -> int:
	if has_status(e,"wound") or has_status(e,"protect"):
		return 0
	var mult: float = 1.0
	if has_status(e,"burn"):
		mult*=0.5
	if has_status(e,"rage"):
		mult*=0.5
	return maxi(0,roundi(power*mult))

func breakdown(e: CombatEntity) -> Dictionary:
	var cnt: Dictionary = counters.get(e.id,{"crits":0,"dodges":0,"attacks":0,"blocked":0,"launched":0})
	return {"id":e.id,"species":e.species,"hp":e.hp,"max_hp":e.max_hp,"pp":e.pp,"max_pp":e.max_pp,"ap":e.ap,"def":effective_armor(e),"spe_def":effective_armor(e,true),"crit_percent":CombatRulesData.crit_chance(config,e.crit_chance_bonus)*100.0,"crit_power_percent":CombatRulesData.crit_multiplier(config,e.crit_power_bonus)*100.0,"dodge_percent":(0.0 if has_status(e,"paralysis") or has_status(e,"sleep") or has_status(e,"freeze") or has_status(e,"locked") else CombatRulesData.dodge_chance(config,e.dodge,false,0.0)*100.0),"speed":e.eff_speed(),"range":e.range,"can_move":can_move(e),"can_act":can_act(e),"can_cast":can_cast(e),"heal_percent":heal_amount(e,100),"statuses":active_statuses(e),"counters":cnt.duplicate()}

func finish() -> void:
	pending.clear()
	indicators.clear()


class BaseAdapter extends CombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done


class ItemAdapter extends ItemCombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done

	func _after_attack(u: CombatEntity,target: CombatEntity,dealt: int,crit: bool,killed: bool,phys: int,true_part: int) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and not r._attack_ctx.is_empty() and str(r._attack_ctx.src)==u.id and str(r._attack_ctx.dst)==target.id:
			crit=bool(r._attack_ctx.crit)
		super._after_attack(u,target,dealt,crit,killed,phys,true_part)


class BerryAdapter extends BerryCombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done

	func _after_attack(u: CombatEntity,target: CombatEntity,dealt: int,crit: bool,killed: bool,phys: int,true_part: int) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and not r._attack_ctx.is_empty() and str(r._attack_ctx.src)==u.id and str(r._attack_ctx.dst)==target.id:
			crit=bool(r._attack_ctx.crit)
		super._after_attack(u,target,dealt,crit,killed,phys,true_part)


class S2Adapter extends SynergyEffectsCombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done

	func _after_attack(u: CombatEntity,target: CombatEntity,dealt: int,crit: bool,killed: bool,phys: int,true_part: int) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and not r._attack_ctx.is_empty() and str(r._attack_ctx.src)==u.id and str(r._attack_ctx.dst)==target.id:
			crit=bool(r._attack_ctx.crit)
		super._after_attack(u,target,dealt,crit,killed,phys,true_part)


class S3Adapter extends SynergyS3CombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done

	func _after_attack(u: CombatEntity,target: CombatEntity,dealt: int,crit: bool,killed: bool,phys: int,true_part: int) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and not r._attack_ctx.is_empty() and str(r._attack_ctx.src)==u.id and str(r._attack_ctx.dst)==target.id:
			crit=bool(r._attack_ctx.crit)
		super._after_attack(u,target,dealt,crit,killed,phys,true_part)


class S4Adapter extends SynergyS4CombatModel:

	func _init(seed: int = 1, crit_enabled: bool = true) -> void:
		super._init(seed,crit_enabled)

	func _update(u: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r == null:
			super._update(u)
			return
		r.tick_unit(u)
		if u.hp<=0:
			return
		var snap: Dictionary = r.silenced_snapshot()
		for p in r.due_attacks(u):
			var dst: CombatEntity = r.entity(str(p.dst))
			if dst!=null and dst.hp>0 and u.hp>0:
				r._impact=true
				r._suppress_attack=true
				_single_basic_attack(u,dst)
				r._impact=false
				r._suppress_attack=false
		if u.hp<=0:
			r.restore_silenced(snap)
			return
		var saved: int = u.cooldown
		var charm: bool = r.has_status(u,"charm")
		var held: bool = not r.can_act(u) or charm
		if held:
			u.cooldown=maxi(saved,1000)
		r._update_id=u.id
		super._update(u)
		r._update_id=""
		if held:
			u.cooldown=maxi(0,saved-CombatData.TICK)
			if charm and u.cooldown==0 and u.hp>0 and not u.passive:
				r.charm_action(u)
		r.restore_silenced(snap)

	func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._single_basic_attack(u,target)
			return
		if target==null or target.hp<=0 or r._skydiving(target) or not r.can_act(u) or r.has_status(u,"charm"):
			return
		if r._update_id==u.id and not r._impact:
			u.cooldown=roundi(float(r.timing(u,target).attack_ms))
		if r.should_delay(u):
			r.queue_attack(u,target)
			return
		var ctx: Dictionary = r.begin_attack(u,target)
		if not bool(ctx.dodge):
			super._single_basic_attack(u,target)
		r.end_attack(ctx)

	func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			var choice: Dictionary = r.forced_target(u)
			if bool(choice.get("forced",false)):
				return choice.get("target")
		return super._target(u,enemies)

	func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null or r.can_move(u):
			super._move(u,enemies)

	func _can_cast(u: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return (r==null or r.can_cast(u)) and super._can_cast(u)

	func cast(u: CombatEntity, target: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super.cast(u,target)
			return
		if not r.can_cast(u):
			return
		var snap: Dictionary = r.silenced_snapshot()
		var saved_ability: Dictionary = u.ability
		var heal_cast: bool = str(saved_ability.get("type",""))=="heal"
		var heal_ratio: float = float(saved_ability.get("heal_ratio",0.0))
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability.duplicate(true)
			if heal_cast:
				u.ability.power=r.heal_amount(u,int(saved_ability.get("power",20)))
			if heal_ratio>0.0:
				u.ability.heal_ratio=heal_ratio*r.heal_amount(u,100)/100.0
			r._direct_heal[u.id]=true
		super.cast(u,target)
		if heal_cast or heal_ratio>0.0:
			u.ability=saved_ability
			r._direct_heal.erase(u.id)
		r.restore_silenced(snap)
		r.trigger_type_status(u,target,true)

	func damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool = false) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null or use_synergies:
			return super.damage(src,dst,power,special)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,false)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super.damage(src,dst,int(ctx.power),special)
		return r.after_damage(ctx,dealt)

	func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			return super._synergy_damage(src,dst,power,special,true_damage)
		var ctx: Dictionary = r.before_damage(src,dst,power,special,true_damage)
		var dealt: int = 0
		if not bool(ctx.blocked):
			dealt=super._synergy_damage(src,dst,int(ctx.power),special,true_damage)
		return r.after_damage(ctx,dealt)

	func _heal_synergy(unit: CombatEntity, power: int, overheal: float = 0.0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r==null:
			super._heal_synergy(unit,power,overheal)
			return
		var adjusted: int = r.heal_amount(unit,power)
		if adjusted<=0:
			return
		r._heal_depth+=1
		super._heal_synergy(unit,adjusted,overheal)
		r._heal_depth-=1

	func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			if kind=="attack" and r._suppress_attack:
				r._suppress_attack=false
				return
			if kind=="heal" and amount<=0:
				return
			if kind=="heal" and r._heal_depth==0 and amount>0 and not r._direct_heal.has(dst.id):
				var adjusted: int = r.heal_amount(dst,amount)
				dst.hp=maxi(0,dst.hp-(amount-adjusted))
				amount=adjusted
				if amount<=0:
					return
		super._emit(kind,src,dst,amount)

	func _status_blocked(e: CombatEntity) -> bool:
		var r = CombatRulesModel.owner_of(self)
		return super._status_blocked(e) or (r!=null and r.blocked(e))

	func _finish_check() -> bool:
		var done: bool = super._finish_check()
		var r = CombatRulesModel.owner_of(self)
		if done and r!=null:
			r.finish()
		return done

	func _after_attack(u: CombatEntity,target: CombatEntity,dealt: int,crit: bool,killed: bool,phys: int,true_part: int) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and not r._attack_ctx.is_empty() and str(r._attack_ctx.src)==u.id and str(r._attack_ctx.dst)==target.id:
			crit=bool(r._attack_ctx.crit)
		super._after_attack(u,target,dealt,crit,killed,phys,true_part)

	func _s4_clear_status(e: CombatEntity) -> void:
		var r = CombatRulesModel.owner_of(self)
		if r!=null:
			r.cleanse(e)
		super._s4_clear_status(e)

	func _s4_try_flyaway(src: CombatEntity,dst: CombatEntity,power: int,special: bool,true_damage: bool) -> bool:
		var r = CombatRulesModel.owner_of(self)
		if r!=null and r.has_status(dst,"freeze"):
			return false
		return super._s4_try_flyaway(src,dst,power,special,true_damage)
