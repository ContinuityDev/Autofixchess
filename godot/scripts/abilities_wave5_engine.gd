extends RefCounted
class_name AbilitiesWave5Engine

const W5Data = preload("res://scripts/abilities_wave5_data.gd")
var config: Dictionary = {}
var roster: Dictionary = {}
var combat_ref: WeakRef
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var pending: Array[Dictionary] = []
var fallback: Dictionary = {}
var history: Array[Dictionary] = []
var busy: bool = false

static func attach(c: CombatModel, cfg: Dictionary = {}, roster_cfg: Dictionary = {}) -> AbilitiesWave5Engine:
	if c == null:
		return null
	var definitions: Dictionary = W5Data.load_config() if cfg.is_empty() else cfg
	var families: Dictionary = W5Data.load_roster() if roster_cfg.is_empty() else roster_cfg
	if families.is_empty() or not W5Data.validate_config(definitions,families):
		return null
	var engine: AbilitiesWave5Engine = AbilitiesWave5Engine.new()
	engine.config = definitions.duplicate(true)
	engine.roster = families.duplicate(true)
	engine.combat_ref = weakref(c)
	engine.reset()
	c.abilities_wave5 = engine
	return engine

func combat() -> CombatModel:
	return combat_ref.get_ref() if combat_ref != null else null

func reset() -> void:
	pending.clear()
	fallback.clear()
	history.clear()
	busy = false
	var c: CombatModel = combat()
	if c != null:
		rng.seed = c.initial_seed + 5050

func definition(u: CombatEntity) -> Dictionary:
	if u == null:
		return {}
	var a: Dictionary = W5Data.ability_for(config,u.species)
	if a.is_empty() or not bool(u.ability.get("c2",false)) or str(u.ability.get("name","")) != str(a.id):
		return {}
	return a

func handles(u: CombatEntity) -> bool:
	return not definition(u).is_empty()

func record(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0, detail: String = "") -> void:
	var c: CombatModel = combat()
	if c == null or src == null:
		return
	var at: CombatEntity = dst if dst != null else src
	history.append({"t":c.time_ms,"type":kind,"src":src.id,"dst":at.id,"amount":amount,"x":at.x,"y":at.y,"detail":detail})

func valid_enemy(u: CombatEntity, t: CombatEntity) -> bool:
	var c: CombatModel = combat()
	return c != null and u != null and t != null and t.hp > 0 and t.team != u.team and t in c.entities and not (c is SynergyS4CombatModel and c.is_skydiving(t))

func choose_target(u: CombatEntity, t: CombatEntity) -> CombatEntity:
	if valid_enemy(u,t):
		return t
	if u == null or combat() == null:
		return null
	var c: CombatModel = combat()
	var nearest: CombatEntity = null
	var best: int = 999
	for enemy in c.alive(1-u.team):
		var distance: int = c._distance(u.cell(),enemy.cell())
		if valid_enemy(u,enemy) and distance < best:
			best = distance
			nearest = enemy
	return nearest

func types_of(e: CombatEntity) -> Array:
	if e == null:
		return []
	var c: CombatModel = combat()
	if not e.types.is_empty():
		return e.types
	if c != null:
		var types: Dictionary = c.synergy_config.get("species_types",{})
		if types.has(e.species):
			return types[e.species]
	if roster.get("species",{}).has(e.species):
		return roster.species[e.species].types
	var syn: Dictionary = SynergyModel.load_config()
	return syn.get("species_types",{}).get(e.species,[])

func _rules() -> Variant:
	return CombatRulesModel.owner_of(combat())

func has_status(e: CombatEntity, id: String) -> bool:
	var c: CombatModel = combat()
	if c == null or e == null or e.hp <= 0:
		return false
	var rules = _rules()
	if rules != null and rules.has_status(e,id):
		return true
	if c.abilities_wave4 != null and c.abilities_wave4.has_status(e,id):
		return true
	if c is SynergyEffectsCombatModel and id == "silence" and c.is_silenced(e):
		return true
	if c is SynergyS3CombatModel and id == "freeze" and c.is_frozen(e):
		return true
	match id:
		"burn": 
			if e.burn_until > c.time_ms:
				return true
		"poison":
			if e.poison_until > c.time_ms:
				return true
		"paralysis":
			if e.paralysis > 0:
				return true
		"fatigue":
			if e.fatigue > 0:
				return true
	var statuses: Dictionary = fallback.get(e.id,{})
	return int(statuses.get(id,{}).get("until",0)) > c.time_ms

func apply_status(src: CombatEntity, dst: CombatEntity, id: String, ms: int) -> bool:
	var c: CombatModel = combat()
	if c == null or c.finished or src == null or dst == null or dst.hp <= 0 or ms <= 0 or c._status_blocked(dst):
		return false
	var rules = _rules()
	if rules != null:
		if not rules.apply_status(dst,id,src,ms):
			return false
	elif id == "burn" and c.abilities_wave4 != null:
		if not c.abilities_wave4.apply_status(src,dst,id,ms):
			return false
	else:
		var statuses: Dictionary = fallback.get(dst.id,{})
		var previous: Dictionary = statuses.get(id,{})
		var until: int = maxi(c.time_ms+ms,int(previous.get("until",0)))
		var next_tick: int = c.time_ms+int(config.combat.fallback_tick_ms)
		if int(previous.get("until",0)) > c.time_ms:
			next_tick = int(previous.get("next",next_tick))
		statuses[id] = {"until":until,"src":src.id,"next":next_tick}
		fallback[dst.id] = statuses
		match id:
			"paralysis": dst.paralysis = maxi(dst.paralysis,ms)
			"burn":
				if c.use_synergies:
					if dst.burn_until <= c.time_ms:
						dst.burn_next = c.time_ms+int(config.combat.fallback_tick_ms)
					dst.burn_until = maxi(dst.burn_until,until)
					dst.burn_source = src.id
	record("status",src,dst,ms,id)
	return true

func cleanse(src: CombatEntity, dst: CombatEntity) -> int:
	if dst == null or dst.hp <= 0:
		return 0
	var count: int = 0
	var rules = _rules()
	if rules != null:
		count = int(rules.cleanse(dst))
	else:
		var statuses: Dictionary = fallback.get(dst.id,{})
		for id in statuses.keys():
			if has_status(dst,str(id)):
				count += 1
		for id in ["burn","poison","paralysis","fatigue"]:
			if not statuses.has(id) and has_status(dst,id):
				count += 1
		var c: CombatModel = combat()
		if c != null and c.abilities_wave4 != null:
			var other: Dictionary = c.abilities_wave4.fallback.get(dst.id,{})
			for status_id in other:
				if not statuses.has(status_id) and c.abilities_wave4.has_status(dst,str(status_id)) and status_id not in ["burn","poison","paralysis","fatigue"]:
					count += 1
			c.abilities_wave4.fallback.erase(dst.id)
		fallback.erase(dst.id)
		dst.burn_until = 0
		dst.burn_next = 0
		dst.burn_source = ""
		dst.poison_until = 0
		dst.poison_next = 0
		dst.poison_stacks = 0
		dst.poison_source = ""
		dst.paralysis = 0
		dst.fatigue = 0
		if dst.curse_death_at > 0:
			count += 1
			dst.curse_death_at = 0
			dst.curse_source = ""
		if c is SynergyEffectsCombatModel and c.s2_state.has(dst.id):
			var state: Dictionary = c.s2_state[dst.id]
			for field in ["silence_until","wound_until"]:
				if int(state.get(field,0)) > c.time_ms:
					count += 1
					state[field] = 0
		if c is SynergyS3CombatModel and c.s3_state.has(dst.id):
			var state: Dictionary = c.s3_state[dst.id]
			for field in ["freeze_until","flinch_until"]:
				if int(state.get(field,0)) > c.time_ms:
					count += 1
					state[field] = 0
			state["freeze_left"] = 0
	if count > 0:
		record("cleanse",src,dst,count)
	return count

func roll_crit(u: CombatEntity) -> bool:
	var c: CombatModel = combat()
	return c != null and c.crit_enabled and rng.randf() < clampf(float(config.combat.crit_chance_percent)/100.0+u.crit_chance_bonus,0.0,1.0)

func _critical_power(src: CombatEntity, dst: CombatEntity, power: int, crit: bool, reduce: bool = true) -> int:
	if not crit:
		return power
	var boosted: int = roundi(power*(float(config.combat.crit_power_percent)/100.0+src.crit_power_bonus))
	if reduce:
		return maxi(0,power+roundi((boosted-power)*(1.0-clampf(dst.crit_reduction,0.0,1.0))))
	return maxi(0,boosted)

func hit(src: CombatEntity, dst: CombatEntity, power: int, crit: bool, id: String) -> Dictionary:
	var c: CombatModel = combat()
	var report: Dictionary = {"landed":false,"damage":0,"dealt":0,"amount":0,"hp_loss":0,"absorbed":0,"crit":crit}
	if c == null or c.finished or src == null or src.hp <= 0 or not valid_enemy(src,dst) or power <= 0:
		return report
	var p: int = _critical_power(src,dst,power,crit)
	var before_hp: int = dst.hp
	var before_shield: int = dst.shield
	var old_armor: int = dst.spe_def
	var fallback_armor: bool = _rules() == null and has_status(dst,"armor_reduction")
	if fallback_armor:
		dst.spe_def = roundi(dst.spe_def*0.5)
	var dealt: int = 0
	if c.use_synergies:
		var rules = _rules()
		var dodged: bool = false
		if rules != null and dst.dodge > 0.0 and not (has_status(dst,"paralysis") or has_status(dst,"freeze") or has_status(dst,"sleep") or has_status(dst,"locked")):
			dodged = rng.randf() < clampf(dst.dodge,0.0,1.0)
		if not dodged:
			dealt = c.damage(src,dst,p,true)
	else:
		var scaled: int = W5Data.scaled(p,src.ap)
		var dodged: bool = scaled > 0 and dst.dodge > 0.0 and not has_status(dst,"paralysis") and rng.randf() < clampf(dst.dodge,0.0,1.0)
		if not dodged and scaled > 0:
			var rules = _rules()
			var context: Dictionary = {}
			if rules != null:
				context = rules.before_damage(src,dst,scaled,true,false)
				scaled = int(context.power)
			if not bool(context.get("blocked",false)):
				var amount: int = maxi(1,roundi(scaled*20.0/maxf(1.0,20.0+dst.spe_def)))
				var absorbed: int = mini(dst.shield,amount)
				dst.shield -= absorbed
				var loss: int = mini(dst.hp,amount-absorbed)
				dst.hp -= loss
				dealt = absorbed+loss
				if not has_status(dst,"silence"):
					dst.add_pp(3)
				c._emit("damage",src,dst,dealt)
				if dst.hp <= 0:
					c._emit("death",src,dst)
			if rules != null:
				dealt = int(rules.after_damage(context,dealt))
	if fallback_armor:
		dst.spe_def = old_armor
	report.landed = dealt > 0
	report.damage = dealt
	report.dealt = dealt
	report.amount = dealt
	report.hp_loss = maxi(0,before_hp-dst.hp)
	report.absorbed = maxi(0,before_shield-dst.shield)
	if dealt > 0:
		if crit:
			record("crit",src,dst,dealt,id)
		record("hit",src,dst,dealt,id)
	else:
		record("miss",src,dst,0,id)
	return report

func shield(src: CombatEntity, dst: CombatEntity, power: int, crit: bool) -> int:
	if src == null or dst == null or dst.hp <= 0:
		return 0
	var amount: int = W5Data.scaled(_critical_power(src,dst,power,crit,false),src.ap)
	dst.shield += amount
	record("shield",src,dst,amount)
	return amount

func heal(src: CombatEntity, amount: int) -> int:
	return _heal_ally(src,src,amount)

func nearby(u: CombatEntity, team: int, radius: int) -> Array[CombatEntity]:
	var out: Array[CombatEntity] = []
	for e in combat().alive(team):
		if combat()._distance(u.cell(),e.cell()) <= radius:
			out.append(e)
	return out

static func line_cells(a: Vector2i, b: Vector2i, extend: bool = false) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var delta: Vector2i = b-a
	var length: int = maxi(absi(delta.x),absi(delta.y))
	if length == 0:
		return out
	var limit: int = 16 if extend else length
	for i in range(1,limit+1):
		var cell: Vector2i = a+Vector2i(roundi(float(delta.x)*i/length),roundi(float(delta.y)*i/length))
		if cell.x < 0 or cell.x >= 8 or cell.y < 0 or cell.y >= 6:
			break
		if cell not in out:
			out.append(cell)
	return out

func line_targets(u: CombatEntity, end: Vector2i, extend: bool) -> Array[CombatEntity]:
	var out: Array[CombatEntity] = []
	var cells: Array[Vector2i] = line_cells(u.cell(),end,extend)
	# Board scan order, even if the ray travels in the opposite direction.
	for e in combat().alive(1-u.team):
		if e.cell() in cells:
			out.append(e)
	return out

func move(u: CombatEntity, cell: Vector2i) -> bool:
	var c: CombatModel = combat()
	if c == null or u == null or u.hp <= 0 or not c._bounds(cell) or c.entity_at(cell.x,cell.y) != null or blocked_action(u) or has_status(u,"locked"):
		return false
	var rules = _rules()
	if rules != null and not rules.can_move(u):
		return false
	u.x = cell.x
	u.y = cell.y
	c._emit("move",u,u)
	record("move",u,u)
	return true

func direction(u: CombatEntity, t: CombatEntity) -> Vector2i:
	if u == null or t == null:
		return Vector2i.ZERO
	var offset: Vector2i = t.cell()-u.cell()
	return Vector2i(signi(offset.x),signi(offset.y))

const CLOCKWISE: Array[Vector2i] = [Vector2i(0,-1),Vector2i(1,-1),Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1)]

func front_cells(u: CombatEntity, t: CombatEntity) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var c: CombatModel = combat()
	if c == null or u == null or t == null:
		return out
	var index: int = CLOCKWISE.find(direction(u,t))
	if index < 0:
		return out
	for turn in [0,1,-1]:
		var cell: Vector2i = u.cell()+CLOCKWISE[posmod(index+int(turn),8)]
		if c._bounds(cell):
			out.append(cell)
	return out

func schedule(u: CombatEntity, t: CombatEntity, a: Dictionary, power: int, crit: bool, delay: int, cell: Vector2i = Vector2i(-1,-1)) -> void:
	pending.append({"due":combat().time_ms+maxi(0,delay),"src":u.id,"dst":t.id if t != null else "","ability":a.duplicate(true),"power":power,"crit":crit,"cell":cell,"stars":u.stars})

# True damage bypasses armor, dodge and AP (already included in the
# supplied amount). The C4-installed combat adapter wraps _synergy_damage
# with before_damage/after_damage; don't wrap it a second time.
func true_hit(src: CombatEntity, dst: CombatEntity, amount: int, crit: bool, id: String) -> int:
	var c: CombatModel = combat()
	if c == null or c.finished or src == null or src.hp <= 0 or not valid_enemy(src,dst) or amount <= 0:
		return 0
	var power: int = _critical_power(src,dst,amount,crit)
	var dealt: int = c._synergy_damage(src,dst,power,true,true)
	if dealt > 0:
		if crit:
			record("crit",src,dst,dealt,id)
		record("hit",src,dst,dealt,id)
	else:
		record("miss",src,dst,0,id)
	return dealt

func debuffable(e: CombatEntity) -> bool:
	var c: CombatModel = combat()
	return c != null and e != null and e.hp > 0 and not c._status_blocked(e) and not has_status(e,"protect")

func _scaled_change(src: CombatEntity, dst: CombatEntity, base: int, crit: bool) -> int:
	return W5Data.scaled(_critical_power(src,dst,base,crit,false),src.ap)

func _heal_ally(src: CombatEntity, dst: CombatEntity, amount: int) -> int:
	var c: CombatModel = combat()
	if c == null or src == null or dst == null or dst.hp <= 0 or amount <= 0:
		return 0
	if _rules() == null and (has_status(dst,"wound") or has_status(dst,"protect")):
		return 0
	var before: int = dst.hp
	# The C4 adapter performs its heal_amount adjustment itself.
	c._heal_synergy(dst,amount)
	var healed: int = maxi(0,dst.hp-before)
	if healed > 0:
		record("heal",src,dst,healed)
	return healed

func _cone_enemies(u: CombatEntity, cells: Array[Vector2i]) -> Array[CombatEntity]:
	var out: Array[CombatEntity] = []
	for cell in cells:
		var enemy: CombatEntity = combat().entity_at(cell.x,cell.y)
		if valid_enemy(u,enemy):
			out.append(enemy)
	return out

func _knockback(u: CombatEntity, t: CombatEntity) -> void:
	var c: CombatModel = combat()
	var offset: Vector2i = direction(u,t)
	if t.hp <= 0 or offset == Vector2i.ZERO:
		return
	var cell: Vector2i = t.cell()+offset
	var farthest: Vector2i = Vector2i(-1,-1)
	while c._bounds(cell):
		if c.entity_at(cell.x,cell.y) == null:
			farthest = cell
		cell += offset
	if c._bounds(farthest):
		move(t,farthest)

func cast(u: CombatEntity, target: CombatEntity) -> bool:
	var a: Dictionary = definition(u)
	if a.is_empty():
		return false
	var c: CombatModel = combat()
	if c == null or c.finished or u.hp <= 0 or blocked_action(u) or has_status(u,"silence"):
		return true
	var rules = _rules()
	if rules != null and not rules.can_cast(u):
		return true
	var t: CombatEntity = choose_target(u,target)
	if bool(a.requires_target) and t == null:
		return true
	# Choose Dragon Claw's actual victim before emitting the ordinary cast
	# event so that the existing animator faces that enemy.
	if str(a.pattern) == "lowest_claw":
		var closest: CombatEntity = null
		for enemy in nearby(u,1-u.team,int(a.radius)):
			if not valid_enemy(u,enemy):
				continue
			if closest == null or enemy.hp < closest.hp:
				closest = enemy
		if closest != null:
			t = closest
		u.target_id = t.id
	u.pp = maxi(0,u.pp-u.max_pp)
	var emit_dst: CombatEntity = t if bool(a.requires_target) and t != null else u
	c._emit("cast",u,emit_dst)
	var id: String = str(a.id)
	var crit: bool = roll_crit(u)
	record("cast",u,emit_dst,0,id)
	var p: int = W5Data.base_power(a,u.stars,W5Data.entity_stats(u))
	var secondary: int = W5Data.star_value(a.secondary,u.stars)
	var count: int = W5Data.star_value(a.count,u.stars)
	var duration: int = int(a.duration_ms)
	match str(a.pattern):
		"row_shield":
			for ally in c.alive(u.team):
				if ally.y == u.y:
					shield(u,ally,p,crit)
		"lava_cone":
			var cells: Array[Vector2i] = front_cells(u,t)
			for foe in _cone_enemies(u,cells):
				hit(u,foe,p,crit,id)
			for pulse in range(1,count+1):
				for cell in cells:
					schedule(u,null,a,secondary,false,pulse*int(a.interval_ms),cell)
		"max_hp_true":
			var amount: int = ceili(float(t.max_hp)*float(p)/200.0*maxf(0.0,2.0+float(u.ap)/100.0))
			true_hit(u,t,amount,crit,id)
		"cotton_cone":
			shield(u,u,p,crit)
			var gain: int = _scaled_change(u,u,secondary,crit)
			u.def += gain
			record("buff",u,u,gain,"defense")
			for foe in _cone_enemies(u,front_cells(u,t)):
				apply_status(u,foe,"sleep",duration)
		"lowest_heal":
			var lowest: CombatEntity = null
			for ally in c.alive(u.team):
				if lowest == null or ally.hp < lowest.hp:
					lowest = ally
			if lowest != null:
				_heal_ally(u,lowest,_scaled_change(u,lowest,p,crit))
		"ap_break":
			hit(u,t,p,crit,id)
			if debuffable(t):
				var previous: int = t.ap
				t.ap = maxi(-100,t.ap-_scaled_change(u,t,secondary,crit))
				record("debuff",u,t,previous-t.ap,"ap")
		"lowest_claw":
			hit(u,t,p,crit,id)
			if t.hp > 0:
				apply_status(u,t,"wound",duration)
		"adjacent_growl":
			for foe in nearby(u,1-u.team,int(a.radius)):
				if not valid_enemy(u,foe):
					continue
				apply_status(u,foe,"flinch",duration)
				if debuffable(foe):
					var previous: int = foe.atk
					foe.atk = maxi(1,foe.atk-_scaled_change(u,foe,p,crit))
					record("debuff",u,foe,previous-foe.atk,"attack")
		"burning_kick":
			if has_status(t,"burn"):
				p = roundi(float(p)*secondary/100.0)
			apply_status(u,t,"burn",duration)
			hit(u,t,p,crit,id)
			if t.hp > 0:
				_knockback(u,t)
		"execute_drill":
			var chance: float = float(secondary)/100.0
			if t.atk > 0:
				chance *= 1.0+minf(0.0,float(u.atk-t.atk)/float(t.atk))
			if rng.randf() < clampf(chance,0.0,1.0):
				record("execute",u,t,9999,id)
				hit(u,t,9999,crit,id)
			else:
				hit(u,t,p,crit,id)
	return true

func execute(job: Dictionary) -> void:
	var c: CombatModel = combat()
	if c == null or c.finished:
		return
	var u: CombatEntity = c._entity_by_id(str(job.src))
	if u == null or u.hp <= 0:
		return
	var a: Dictionary = job.ability
	if str(a.pattern) != "lava_cone":
		return
	var cell: Vector2i = job.cell
	var target: CombatEntity = c.entity_at(cell.x,cell.y)
	var p: int = int(job.power)
	record("ember",u,target if valid_enemy(u,target) else u,p,str(a.id))
	var ember_event: Dictionary = history.back()
	ember_event.x = cell.x
	ember_event.y = cell.y
	if not valid_enemy(u,target):
		return
	var types: Array = types_of(target)
	if "FIRE" in types or "FLYING" in types:
		return
	# Ember damage is special but never AP-scaled or critical. Preserve
	# any independent AP changes made by nested combat hooks.
	var saved_ap: int = u.ap
	u.ap = 0
	hit(u,target,p,false,str(a.id))
	u.ap += saved_ap
	if target.hp > 0:
		apply_status(u,target,"burn",int(a.duration_ms))

func blocked_action(u: CombatEntity) -> bool:
	return has_status(u,"freeze") or has_status(u,"sleep")

func tick() -> void:
	var c: CombatModel = combat()
	if busy or c == null or c.finished:
		return
	busy = true
	for key in fallback.keys():
		var target: CombatEntity = c._entity_by_id(str(key))
		if target == null or target.hp <= 0:
			fallback.erase(key)
			continue
		var statuses: Dictionary = fallback[key]
		for id in statuses.keys():
			var state: Dictionary = statuses[id]
			if id == "burn" and not c.use_synergies:
				while int(state.next) <= c.time_ms and int(state.next) <= int(state.until) and target.hp > 0:
					var source: CombatEntity = c._entity_by_id(str(state.src))
					if source == null:
						source = target
					var amount: int = maxi(1,roundi(target.max_hp*float(config.combat.fallback_burn_percent)/100.0))
					var absorbed: int = mini(target.shield,amount)
					target.shield -= absorbed
					var lost: int = mini(target.hp,amount-absorbed)
					target.hp -= lost
					c._emit("damage",source,target,absorbed+lost)
					if target.hp <= 0:
						c._emit("death",source,target)
					state.next = int(state.next)+int(config.combat.fallback_tick_ms)
			if int(state.until) <= c.time_ms:
				if id == "paralysis":
					target.paralysis = 0
				statuses.erase(id)
		if statuses.is_empty():
			fallback.erase(key)
	var i: int = 0
	while i < pending.size():
		var job: Dictionary = pending[i]
		var source: CombatEntity = c._entity_by_id(str(job.src))
		if source == null or source.hp <= 0:
			pending.remove_at(i)
		elif int(job.due) <= c.time_ms:
			pending.remove_at(i)
			execute(job)
		else:
			i += 1
	busy = false
