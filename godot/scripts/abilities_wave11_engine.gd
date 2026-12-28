extends RefCounted
class_name AbilitiesWave11Engine

const W11Data = preload("res://scripts/abilities_wave11_data.gd")
var config: Dictionary = {}
var roster: Dictionary = {}
var combat_ref: WeakRef
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var pending: Array[Dictionary] = []
var fallback: Dictionary = {}
var history: Array[Dictionary] = []
var busy: bool = false

static func attach(c: CombatModel, cfg: Dictionary = {}, roster_cfg: Dictionary = {}) -> AbilitiesWave11Engine:
	if c == null:
		return null
	var definitions: Dictionary = W11Data.load_config() if cfg.is_empty() else cfg
	var families: Dictionary = W11Data.load_roster() if roster_cfg.is_empty() else roster_cfg
	if families.is_empty() or not W11Data.validate_config(definitions,families):
		return null
	var engine: AbilitiesWave11Engine = AbilitiesWave11Engine.new()
	engine.config = definitions.duplicate(true)
	engine.roster = families.duplicate(true)
	engine.combat_ref = weakref(c)
	engine.reset()
	c.abilities_wave11 = engine
	return engine

func combat() -> CombatModel:
	return combat_ref.get_ref() if combat_ref != null else null

func reset() -> void:
	var c: CombatModel = combat()
	if c != null:
		for key in fallback:
			var e: CombatEntity = c._entity_by_id(str(key))
			var lock: Dictionary = fallback[key].get("locked",{})
			if e != null and lock.has("range"):
				e.range = int(lock.range)
		for job in pending:
			if str(job.get("kind","")) == "vise_revert":
				var u: CombatEntity = c._entity_by_id(str(job.src))
				if u != null:
					_revert_vise(u,job,false)
	pending.clear()
	fallback.clear()
	history.clear()
	busy = false
	if c != null:
		rng.seed = c.initial_seed + 11011

func definition(u: CombatEntity) -> Dictionary:
	if u == null:
		return {}
	var a: Dictionary = W11Data.ability_for(config,u.species)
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
	if c.abilities_wave10 != null and c.abilities_wave10.has_status(e,id):
		return true
	if c.abilities_wave9 != null and c.abilities_wave9.has_status(e,id):
		return true
	if c.abilities_wave8 != null and c.abilities_wave8.has_status(e,id):
		return true
	if c.abilities_wave7 != null and c.abilities_wave7.has_status(e,id):
		return true
	if c.abilities_wave6 != null and c.abilities_wave6.has_status(e,id):
		return true
	if c.abilities_wave5 != null and c.abilities_wave5.has_status(e,id):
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
	if rules != null and id not in ["spike_armor","psychic_field"]:
		if not rules.apply_status(dst,id,src,ms):
			return false
	elif id == "burn" and c.abilities_wave5 != null:
		if not c.abilities_wave5.apply_status(src,dst,id,ms):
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
			"locked":
				# Refreshing a lock must not save the already-reduced range.
				statuses[id]["range"] = int(previous.get("range",dst.range))
				dst.range = 1
			"flinch":
				statuses[id]["halt_until"] = maxi(int(previous.get("halt_until",0)),c.time_ms+mini(ms,1000))
			"paralysis": dst.paralysis = maxi(dst.paralysis,ms)
			"burn":
				if c.use_synergies:
					if dst.burn_until <= c.time_ms:
						dst.burn_next = c.time_ms+int(config.combat.fallback_tick_ms)
					dst.burn_until = maxi(dst.burn_until,until)
					dst.burn_source = src.id
	record("status",src,dst,ms,id)
	return true

# A cleanse removes negative statuses from all active fallback stores,
# without deleting any positive status (notably King's Shield Protect).
const POSITIVE_STATUSES: Array[String] = ["protect","rune_protect","rage","spike_armor","psychic_field"]

func cleanse(src: CombatEntity, dst: CombatEntity) -> int:
	var c: CombatModel = combat()
	if c == null or dst == null or dst.hp <= 0:
		return 0
	var removed: Dictionary = {}
	var rules = _rules()
	var count: int = 0
	if rules != null:
		count = int(rules.cleanse(dst))
	# There may be more than one engine attached. Work on their status
	# stores directly so cleansing never invokes a second C4 cleanse.
	var stores: Array = []
	if c.abilities_wave4 != null:
		stores.append(c.abilities_wave4.fallback)
	if c.abilities_wave5 != null:
		stores.append(c.abilities_wave5.fallback)
	if c.abilities_wave6 != null:
		stores.append(c.abilities_wave6.fallback)
	if c.abilities_wave7 != null:
		stores.append(c.abilities_wave7.fallback)
	if c.abilities_wave8 != null:
		stores.append(c.abilities_wave8.fallback)
	if c.abilities_wave9 != null:
		stores.append(c.abilities_wave9.fallback)
	if c.abilities_wave10 != null:
		stores.append(c.abilities_wave10.fallback)
	stores.append(fallback)
	stores.reverse()
	var restored_range: int = dst.range
	for store in stores:
		var statuses: Dictionary = store.get(dst.id,{})
		for status_id in statuses.keys():
			if str(status_id) in POSITIVE_STATUSES:
				continue
			if int(statuses[status_id].get("until",0)) > c.time_ms:
				removed[status_id] = true
			if status_id == "locked" and statuses[status_id].has("range"):
				restored_range = maxi(restored_range,int(statuses[status_id].range))
			statuses.erase(status_id)
		if statuses.is_empty():
			store.erase(dst.id)
	dst.range = restored_range
	if rules == null:
		for status_id in ["burn","poison","paralysis","fatigue"]:
			if has_status(dst,status_id):
				removed[status_id] = true
		if dst.curse_death_at > 0:
			removed["curse"] = true
		dst.burn_until = 0
		dst.burn_next = 0
		dst.burn_source = ""
		dst.poison_until = 0
		dst.poison_next = 0
		dst.poison_stacks = 0
		dst.poison_source = ""
		dst.paralysis = 0
		dst.fatigue = 0
		dst.curse_death_at = 0
		dst.curse_source = ""
		if c is SynergyEffectsCombatModel and c.s2_state.has(dst.id):
			var state: Dictionary = c.s2_state[dst.id]
			if int(state.get("silence_until",0)) > c.time_ms:
				removed["silence"] = true
			if int(state.get("wound_until",0)) > c.time_ms:
				removed["wound"] = true
			state["silence_until"] = 0
			state["wound_until"] = 0
		if c is SynergyS3CombatModel and c.s3_state.has(dst.id):
			var state: Dictionary = c.s3_state[dst.id]
			if int(state.get("freeze_until",0)) > c.time_ms or int(state.get("freeze_left",0)) > 0:
				removed["freeze"] = true
			if int(state.get("flinch_until",0)) > c.time_ms:
				removed["flinch"] = true
			state["freeze_until"] = 0
			state["freeze_left"] = 0
			state["flinch_until"] = 0
	count += removed.size()
	if count > 0:
		record("cleanse",src,dst,count)
	return count

func roll_crit(u: CombatEntity) -> bool:
	var c: CombatModel = combat()
	return c != null and u != null and c.crit_enabled and rng.randf() < clampf(float(config.combat.crit_chance_percent)/100.0+u.crit_chance_bonus,0.0,1.0)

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
	if fallback_protected(dst):
		record("miss",src,dst,0,id)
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
		var scaled: int = W11Data.scaled(p,src.ap)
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
	var amount: int = W11Data.scaled(_critical_power(src,dst,power,crit,false),src.ap)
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
		if e.cell() in cells and valid_enemy(u,e):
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
	if fallback_protected(dst):
		record("miss",src,dst,0,id)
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
	return W11Data.scaled(_critical_power(src,dst,base,crit,false),src.ap)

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

func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

func fallback_protected(e: CombatEntity) -> bool:
	if _rules() != null or e == null or e.hp <= 0 or combat() == null:
		return false
	return has_status(e,"protect")

func adjacent_to(center: Vector2i, cell: Vector2i) -> bool:
	return center != cell and maxi(absi(center.x-cell.x),absi(center.y-cell.y)) <= 1

func in_radius(center: Vector2i, cell: Vector2i, radius: int) -> bool:
	var limit: float = float(radius)+0.5
	return center != cell and Vector2(cell-center).length_squared() < limit*limit

func fang_amount(u: CombatEntity, t: CombatEntity, a: Dictionary) -> int:
	if u == null or t == null:
		return 0
	var percent: int = W11Data.star_value(a.power,u.stars)
	return maxi(0,ceili(float(t.max_hp)*percent/100.0*maxf(0.0,2.0+float(u.ap)/100.0)))

func protect_duration(u: CombatEntity, a: Dictionary, crit: bool) -> int:
	if u == null:
		return 0
	var factor: float = maxf(0.0,2.0+float(u.ap)/100.0)
	if crit:
		var critical_power: float = float(config.combat.crit_power_percent)/100.0+u.crit_power_bonus
		factor *= 1.0+(critical_power-1.0)*0.5
	return maxi(0,roundi(W11Data.star_value(a.power,u.stars)*factor))

# A displacement is distinct from walking: a locked or frozen victim may
# still be pulled by another caster. Use existing move events for animation.
func _relocate(e: CombatEntity, cell: Vector2i) -> bool:
	var c: CombatModel = combat()
	if c == null or e == null or e.hp <= 0 or not c._bounds(cell) or c.entity_at(cell.x,cell.y) != null:
		return false
	e.x = cell.x
	e.y = cell.y
	c._emit("move",e,e)
	record("move",e,e)
	return true

func _recoil(u: CombatEntity, base: int) -> void:
	var c: CombatModel = combat()
	if u.hp <= 0 or c == null:
		return
	var scaled: int = W11Data.scaled(base,u.ap)
	var amount: int = maxi(1,roundi(scaled*20.0/maxf(1.0,20.0+u.def)))
	var absorbed: int = mini(u.shield,amount)
	u.shield -= absorbed
	var lost: int = mini(u.hp,amount-absorbed)
	u.hp -= lost
	c._emit("damage",u,u,absorbed+lost)
	record("hit",u,u,absorbed+lost,"recoil")
	if u.hp <= 0:
		c._emit("death",u,u)

func _revert_vise(u: CombatEntity, job: Dictionary, log_event: bool = true) -> void:
	var old_def: int = u.def
	var old_spe: int = u.spe_def
	u.def = maxi(0,u.def-int(job.power))
	u.spe_def = maxi(0,u.spe_def-int(job.get("spe",0)))
	if log_event:
		record("debuff",u,u,old_def-u.def,"def")
		record("debuff",u,u,old_spe-u.spe_def,"spe_def")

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
	u.pp = maxi(0,u.pp-u.max_pp)
	var emit_dst: CombatEntity = t if bool(a.requires_target) and t != null else u
	c._emit("cast",u,emit_dst)
	var id: String = str(a.id)
	var secondary: int = W11Data.star_value(a.secondary,u.stars)
	var crit: bool = roll_crit(u)
	record("cast",u,emit_dst,0,id)
	var p: int = W11Data.base_power(a,u.stars,W11Data.entity_stats(u))
	var duration: int = int(a.duration_ms)
	match str(a.pattern):
		"brave_bird":
			var destination: Vector2i = Vector2i(-1,-1)
			var farthest: int = -1
			for row in range(6):
				for column in range(8):
					if c.entity_at(column,row) != null:
						continue
					var cell: Vector2i = Vector2i(column,row)
					var distance: int = c._distance(cell,t.cell())
					if distance > farthest:
						farthest = distance
						destination = cell
			if c._bounds(destination):
				_relocate(u,destination)
			# Examine neighbors in the same board order, including the
			# caster's original cell if it is now adjacent and empty.
			var pull: Vector2i = Vector2i(-1,-1)
			for row in range(6):
				for column in range(8):
					var cell: Vector2i = Vector2i(column,row)
					if adjacent_to(u.cell(),cell) and c.entity_at(column,row) == null:
						pull = cell
						break
				if c._bounds(pull):
					break
			if c._bounds(pull) and valid_enemy(u,t):
				_relocate(t,pull)
			hit(u,t,p,crit,id)
		"sheer_cold":
			var chance: float = clampf(float(secondary)/100.0*(1.0+minf(0.0,float(u.hp-t.hp)/maxi(1,t.max_hp))),0.0,1.0)
			if "ICE" in types_of(t):
				chance = 0.0
			elif has_status(t,"freeze"):
				chance = 1.0
			var roll: float = rng.randf()
			if chance >= 1.0 or roll < chance:
				true_hit(u,t,9999,crit,id)
			else:
				hit(u,t,p,crit,id)
		"body_slam":
			hit(u,t,p,crit,id)
		"head_smash":
			if has_status(t,"sleep") or has_status(t,"freeze"):
				true_hit(u,t,9999,crit,id)
			else:
				hit(u,t,p,crit,id)
			if u.hp > 0:
				_recoil(u,secondary)
		"payday":
			var intended: int = floori(p*W11Data.ap_factor("payday",u.ap))
			var compensated: int = roundi(intended/maxf(0.001,1.0+float(u.ap)/100.0))
			var was_alive: bool = t.hp > 0
			hit(u,t,compensated,crit,id)
			if was_alive and t.hp <= 0:
				c.emera_gold += u.stars
				record("buff",u,u,u.stars,"gold")
		"detect_allies":
			var enemies: int = 0
			for enemy in c.alive(1-u.team):
				if enemy.cell() != u.cell() and c._distance(u.cell(),enemy.cell()) <= int(a.radius):
					enemies += 1
			var ms: int = W11Data.scaled(p*enemies,u.ap)
			if crit:
				ms = maxi(0,roundi(ms*(float(config.combat.crit_power_percent)/100.0+u.crit_power_bonus)))
			for ally in c.alive(u.team):
				if adjacent_to(u.cell(),ally.cell()):
					apply_status(u,ally,"protect",ms)
		"vise_grip":
			apply_status(u,t,"locked",duration)
			apply_status(u,u,"locked",duration)
			hit(u,t,p,crit,id)
			if u.hp > 0:
				var factor: float = W11Data.ap_factor("vise_grip",u.ap)
				if crit:
					factor *= float(config.combat.crit_power_percent)/100.0+u.crit_power_bonus
				var gain: int = maxi(0,roundi(t.def*factor))
				var spe: int = maxi(0,roundi(t.spe_def*factor))
				u.def += gain
				u.spe_def += spe
				record("buff",u,u,gain,"def")
				record("buff",u,u,spe,"spe_def")
				schedule(u,u,a,gain,crit,duration)
				var job: Dictionary = pending.back()
				job["kind"] = "vise_revert"
				job["spe"] = spe
		"fury_swipes":
			var strikes: int = maxi(1,W11Data.scaled(W11Data.star_value(a.count,u.stars),u.ap))
			var interval: int = roundi(float(duration)/strikes)
			for strike in range(strikes):
				schedule(u,t,a,p,crit,strike*interval)
				var strike_job: Dictionary = pending.back()
				strike_job["kind"] = "fury"
			u.cooldown += duration
		"spiky_shield":
			if has_status(u,"spike_armor"):
				var center: Vector2i = u.cell()
				for delta in CLOCKWISE:
					var cell: Vector2i = center+delta
					while c._bounds(cell) and u.hp > 0:
						var enemy: CombatEntity = c.entity_at(cell.x,cell.y)
						if valid_enemy(u,enemy):
							hit(u,enemy,secondary,crit,id)
						cell += delta
					if u.hp <= 0:
						break
			if u.hp > 0:
				apply_status(u,u,"spike_armor",p)
		"expanding_force":
			if not has_status(u,"psychic_field"):
				apply_status(u,u,"psychic_field",600000)
			else:
				var closest: CombatEntity = null
				var best: int = 999
				for ally in c.alive(u.team):
					if has_status(ally,"psychic_field"):
						continue
					var distance: int = _manhattan(u.cell(),ally.cell())
					if distance < best:
						best = distance
						closest = ally
				if closest != null:
					apply_status(u,closest,"psychic_field",600000)
			for ally in c.alive(u.team):
				if not has_status(ally,"psychic_field"):
					continue
				for enemy in c.alive(1-ally.team):
					if ally.hp <= 0:
						break
					if valid_enemy(ally,enemy) and adjacent_to(ally.cell(),enemy.cell()):
						hit(ally,enemy,p,crit,id)
	return true

func execute(job: Dictionary) -> void:
	var c: CombatModel = combat()
	if c == null or c.finished:
		return
	var u: CombatEntity = c._entity_by_id(str(job.src))
	if u == null or u.hp <= 0:
		return
	if str(job.get("kind","")) == "vise_revert":
		_revert_vise(u,job)
		return
	var t: CombatEntity = c._entity_by_id(str(job.dst))
	if str(job.get("kind","")) == "fury":
		if t == null or t.hp <= 0:
			var before: int = u.pp
			u.pp = mini(u.max_pp,u.pp+20)
			record("buff",u,u,u.pp-before,"pp")
			return
		if valid_enemy(u,t):
			var a: Dictionary = job.ability
			hit(u,t,maxi(0,ceili(float(u.atk))),bool(job.crit),str(a.get("id","FURY_SWIPES")))
		return
	if not valid_enemy(u,t):
		return
	var a: Dictionary = job.ability
	hit(u,t,int(job.power),bool(job.crit),str(a.get("id",u.ability.get("name",""))))

func blocked_action(u: CombatEntity) -> bool:
	if has_status(u,"freeze") or has_status(u,"sleep"):
		return true
	var c: CombatModel = combat()
	if c == null or u == null or u.hp <= 0 or _rules() != null:
		return false
	if c.abilities_wave10 != null and c.abilities_wave10.blocked_action(u):
		return true
	if c.abilities_wave9 != null and c.abilities_wave9.blocked_action(u):
		return true
	if c.abilities_wave8 != null and c.abilities_wave8.blocked_action(u):
		return true
	if c.abilities_wave7 != null and c.abilities_wave7.blocked_action(u):
		return true
	var state: Dictionary = fallback.get(u.id,{}).get("flinch",{})
	return int(state.get("halt_until",0)) > c.time_ms and int(state.get("until",0)) > c.time_ms

func fallback_locked(u: CombatEntity) -> bool:
	if _rules() != null or u == null or u.hp <= 0 or combat() == null:
		return false
	return int(fallback.get(u.id,{}).get("locked",{}).get("until",0)) > combat().time_ms

func tick() -> void:
	var c: CombatModel = combat()
	if busy or c == null or c.finished:
		return
	busy = true
	for key in fallback.keys():
		var target: CombatEntity = c._entity_by_id(str(key))
		if target == null or target.hp <= 0:
			if target != null:
				var lock: Dictionary = fallback[key].get("locked",{})
				if lock.has("range"):
					target.range = int(lock.range)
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
					var amount: int = 0 if fallback_protected(target) else maxi(1,roundi(target.max_hp*float(config.combat.fallback_burn_percent)/100.0))
					var absorbed: int = mini(target.shield,amount)
					target.shield -= absorbed
					var lost: int = mini(target.hp,amount-absorbed)
					target.hp -= lost
					if absorbed+lost > 0:
						c._emit("damage",source,target,absorbed+lost)
					if target.hp <= 0:
						c._emit("death",source,target)
					state.next = int(state.next)+int(config.combat.fallback_tick_ms)
			if int(state.until) <= c.time_ms:
				if id == "paralysis":
					target.paralysis = 0
				elif id == "locked" and state.has("range"):
					target.range = int(state.range)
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
