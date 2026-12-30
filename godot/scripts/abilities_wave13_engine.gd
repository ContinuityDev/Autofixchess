extends RefCounted
class_name AbilitiesWave13Engine

const W13Data = preload("res://scripts/abilities_wave13_data.gd")
var config: Dictionary = {}
var roster: Dictionary = {}
var combat_ref: WeakRef
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var pending: Array[Dictionary] = []
var fallback: Dictionary = {}
var history: Array[Dictionary] = []
var busy: bool = false

static func attach(c: CombatModel, cfg: Dictionary = {}, roster_cfg: Dictionary = {}) -> AbilitiesWave13Engine:
	if c == null:
		return null
	var definitions: Dictionary = W13Data.load_config() if cfg.is_empty() else cfg
	var families: Dictionary = W13Data.load_roster() if roster_cfg.is_empty() else roster_cfg
	if families.is_empty() or not W13Data.validate_config(definitions,families):
		return null
	var engine: AbilitiesWave13Engine = AbilitiesWave13Engine.new()
	engine.config = definitions.duplicate(true)
	engine.roster = families.duplicate(true)
	engine.combat_ref = weakref(c)
	engine.reset()
	c.abilities_wave13 = engine
	return engine

func combat() -> CombatModel:
	return combat_ref.get_ref() if combat_ref != null else null

func reset() -> void:
	var c: CombatModel = combat()
	if c != null:
		for key in fallback:
			var e: CombatEntity = c._entity_by_id(str(key))
			var lock: Dictionary = fallback[key].get("locked",{})
			if e != null:
				if lock.has("range"):
					e.range = int(lock.range)
				var poison: Dictionary = fallback[key].get("poison",{})
				if not poison.is_empty() and e.poison_source == str(poison.src) and e.poison_until <= int(poison.until):
					e.poison_until = 0
					e.poison_next = 0
					e.poison_stacks = 0
					e.poison_source = ""
		for job in pending:
			if str(job.get("kind","")) == "stone_edge_revert":
				var caster: CombatEntity = c._entity_by_id(str(job.src))
				if caster != null:
					_revert_stone_edge(caster,job,false)
	pending.clear()
	fallback.clear()
	history.clear()
	busy = false
	if c != null:
		rng.seed = c.initial_seed + 13013

func definition(u: CombatEntity) -> Dictionary:
	if u == null:
		return {}
	var a: Dictionary = W13Data.ability_for(config,u.species)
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
	if c.abilities_wave12 != null and c.abilities_wave12.has_status(e,id):
		return true
	if c.abilities_wave11 != null and c.abilities_wave11.has_status(e,id):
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
	if c is SynergyEffectsCombatModel and id == "wound" and c._s2_wounded(e):
		return true
	if c is ItemCombatModel and id == "wound":
		var fx_state: Dictionary = c.fx.get(e.id,{})
		if int(fx_state.get("wound_until",0)) > c.time_ms:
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
			"wound":
				# The earlier item/synergy models enforce the healing block.
				if c is SynergyEffectsCombatModel:
					c.s2_wound(dst,src,ms)
				elif c is ItemCombatModel:
					c._wound(dst,src,ms)
			"poison":
				if dst.poison_until <= c.time_ms:
					dst.poison_stacks = 0
					dst.poison_next = c.time_ms+int(config.combat.fallback_tick_ms)
				dst.poison_stacks = mini(3,dst.poison_stacks+1)
				dst.poison_until = maxi(dst.poison_until,until)
				dst.poison_source = src.id
				statuses[id]["next"] = dst.poison_next
				statuses[id]["stacks"] = dst.poison_stacks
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
	if c.abilities_wave11 != null:
		stores.append(c.abilities_wave11.fallback)
	if c.abilities_wave12 != null:
		stores.append(c.abilities_wave12.fallback)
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
		if c is ItemCombatModel and c.fx.has(dst.id):
			var fx_state: Dictionary = c.fx[dst.id]
			if int(fx_state.get("wound_until",0)) > c.time_ms:
				removed["wound"] = true
			fx_state["wound_until"] = 0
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
		var scaled: int = W13Data.scaled(p,src.ap)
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
	var amount: int = W13Data.scaled(_critical_power(src,dst,power,crit,false),src.ap)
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
	return W13Data.scaled(_critical_power(src,dst,base,crit,false),src.ap)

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
	var percent: int = W13Data.star_value(a.power,u.stars)
	return maxi(0,ceili(float(t.max_hp)*percent/100.0*maxf(0.0,2.0+float(u.ap)/100.0)))

func protect_duration(u: CombatEntity, a: Dictionary, crit: bool) -> int:
	if u == null:
		return 0
	var factor: float = maxf(0.0,2.0+float(u.ap)/100.0)
	if crit:
		var critical_power: float = float(config.combat.crit_power_percent)/100.0+u.crit_power_bonus
		factor *= 1.0+(critical_power-1.0)*0.5
	return maxi(0,roundi(W13Data.star_value(a.power,u.stars)*factor))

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

# A board scan provides stable ties for all distance-based choices.
func _empty_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var c: CombatModel = combat()
	if c == null:
		return cells
	for row in range(6):
		for column in range(8):
			if c.entity_at(column,row) == null:
				cells.append(Vector2i(column,row))
	return cells

func _farthest_available(u: CombatEntity) -> Vector2i:
	var c: CombatModel = combat()
	var far_enemy: CombatEntity = null
	var far_dist: int = -1
	for enemy in c.alive(1-u.team):
		if not valid_enemy(u,enemy):
			continue
		var dist: int = _manhattan(u.cell(),enemy.cell())
		if dist > far_dist:
			far_dist = dist
			far_enemy = enemy
	if far_enemy == null:
		return Vector2i(-1,-1)
	var best: Vector2i = Vector2i(-1,-1)
	var best_dist: int = -1
	var cells: Array[Vector2i] = _empty_cells()
	for cell in cells:
		if adjacent_to(far_enemy.cell(),cell):
			var dist: int = _manhattan(u.cell(),cell)
			if dist > best_dist:
				best_dist = dist
				best = cell
	if best_dist >= 0:
		return best
	best_dist = 999
	for cell in cells:
		var dist: int = _manhattan(far_enemy.cell(),cell)
		if dist < best_dist:
			best_dist = dist
			best = cell
	return best

func _path_enemies(u: CombatEntity, destination: Vector2i, target: CombatEntity) -> Array[CombatEntity]:
	var c: CombatModel = combat()
	var foes: Array[CombatEntity] = []
	if c._bounds(destination):
		var cells: Array[Vector2i] = line_cells(u.cell(),destination)
		# The specification's board scan order also orders path hits.
		for enemy in c.alive(1-u.team):
			if valid_enemy(u,enemy) and enemy.cell() in cells:
				foes.append(enemy)
		_relocate(u,destination)
	if foes.is_empty() and valid_enemy(u,target):
		foes.append(target)
	return foes

func _nearest_unhit(u: CombatEntity, center: Vector2i, visited: Dictionary, unpoisoned: bool = false) -> CombatEntity:
	var nearest: CombatEntity = null
	var best: int = 999
	for enemy in combat().alive(1-u.team):
		if not valid_enemy(u,enemy) or visited.has(enemy.id) or (unpoisoned and has_status(enemy,"poison")):
			continue
		var dist: int = _manhattan(center,enemy.cell())
		if dist < best:
			best = dist
			nearest = enemy
	return nearest

func _around_target(u: CombatEntity, target: CombatEntity) -> Array[CombatEntity]:
	var foes: Array[CombatEntity] = []
	if valid_enemy(u,target):
		foes.append(target)
		for enemy in combat().alive(1-u.team):
			if valid_enemy(u,enemy) and adjacent_to(target.cell(),enemy.cell()):
				foes.append(enemy)
	return foes

func _area_poison(u: CombatEntity, t: CombatEntity, power: int, crit: bool, id: String, duration: int) -> void:
	for enemy in _around_target(u,t):
		if u.hp <= 0:
			break
		hit(u,enemy,power,crit,id)
		if valid_enemy(u,enemy):
			apply_status(u,enemy,"poison",duration)

func _revert_stone_edge(u: CombatEntity, job: Dictionary, log_event: bool = true) -> void:
	var gain: float = float(job.get("crit_gain",0.0))
	var range_gain: int = int(job.get("range_gain",0))
	u.crit_chance_bonus -= gain
	var before: int = u.range
	u.range = maxi(1,u.range-range_gain)
	# A lock can hide the temporary range in its saved value.
	var state: Dictionary = fallback.get(u.id,{}).get("locked",{})
	if state.has("range"):
		state.range = maxi(1,int(state.range)-range_gain)
	if log_event:
		record("debuff",u,u,roundi(gain*100.0),"crit_chance")
		record("debuff",u,u,before-u.range,"range")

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
	var secondary: int = W13Data.star_value(a.secondary,u.stars)
	var crit: bool = roll_crit(u)
	record("cast",u,emit_dst,0,id)
	var p: int = W13Data.base_power(a,u.stars,W13Data.entity_stats(u))
	var duration: int = int(a.duration_ms)
	match str(a.pattern):
		"rock_smash":
			hit(u,t,p,crit,id)
			if valid_enemy(u,t):
				apply_status(u,t,"armor_reduction",secondary)
		"flame_charge","aqua_jet","dig":
			for enemy in _path_enemies(u,_farthest_available(u),t):
				if u.hp <= 0:
					break
				hit(u,enemy,p,crit,id)
		"fire_lash":
			apply_status(u,t,"armor_reduction",duration)
			hit(u,t,p,crit,id)
		"slashing_claw":
			var power: int = ceili(p*1.3) if has_status(t,"wound") else p
			hit(u,t,power,crit,id)
			if valid_enemy(u,t):
				apply_status(u,t,"wound",duration)
		"cross_poison":
			_area_poison(u,t,p,crit,id,duration)
		"electro_ball":
			var remaining: int = u.speed
			var visited: Dictionary = {}
			var current: CombatEntity = t
			while valid_enemy(u,current) and u.hp > 0:
				var center: Vector2i = current.cell()
				visited[current.id] = true
				hit(u,current,p,crit,id)
				remaining -= secondary
				if remaining <= 0 or u.hp <= 0:
					break
				current = _nearest_unhit(u,center,visited)
		"powder_snow","aurora_beam","psybeam","frost_breath","solar_beam":
			var foes: Array[CombatEntity] = line_targets(u,t.cell(),true)
			if foes.is_empty():
				foes.append(t)
			for enemy in foes:
				if u.hp <= 0:
					break
				hit(u,enemy,p,crit,id)
				if valid_enemy(u,enemy):
					if str(a.pattern) == "solar_beam":
						apply_status(u,enemy,"burn",duration)
					elif rng.randf() < float(secondary)/100.0:
						apply_status(u,enemy,str(a.status),duration)
		"sludge":
			var cells: Array[Vector2i] = front_cells(u,t)
			for enemy in c.alive(1-u.team):
				if valid_enemy(u,enemy) and enemy.cell() in cells:
					for i in range(W13Data.star_value(a.count,u.stars)):
						apply_status(u,enemy,"poison",duration)
		"wood_hammer":
			hit(u,t,roundi(float(u.atk)*p/100.0),crit,id)
		"toxic_spore":
			var preferred: CombatEntity = _nearest_unhit(u,u.cell(),{},true)
			_area_poison(u,preferred if preferred != null else t,p,crit,id,duration)
		"poison_jab":
			var cell: Vector2i = t.cell()
			hit(u,t,p,crit,id)
			if valid_enemy(u,t):
				apply_status(u,t,"poison",duration)
			if u.hp > 0:
				apply_status(u,u,"poison",duration)
				_relocate(u,cell)
		"water_pulse":
			for enemy in _around_target(u,t):
				if u.hp <= 0:
					break
				if valid_enemy(u,enemy):
					if rng.randf() < float(secondary)/100.0:
						apply_status(u,enemy,"confusion",duration)
					hit(u,enemy,p,crit,id)
		"poison_gas":
			for enemy in c.alive(1-u.team):
				if u.hp <= 0:
					break
				if valid_enemy(u,enemy) and adjacent_to(u.cell(),enemy.cell()):
					hit(u,enemy,p,crit,id)
					if valid_enemy(u,enemy):
						apply_status(u,enemy,"poison",duration)
		"shadow_punch":
			var chosen: CombatEntity = null
			for enemy in c.alive(1-u.team):
				if valid_enemy(u,enemy) and (chosen == null or enemy.hp*maxi(1,chosen.max_hp) < chosen.hp*maxi(1,enemy.max_hp)):
					chosen = enemy
			if chosen != null:
				hit(u,chosen,p,crit,id)
		"gunk_shot":
			hit(u,t,p,crit,id)
			if valid_enemy(u,t):
				apply_status(u,t,"poison",W13Data.scaled(secondary,u.ap))
		"stone_edge":
			apply_status(u,u,"silence",duration)
			var gain: float = float(p)/100.0*W13Data.ap_factor(str(a.pattern),u.ap)
			u.crit_chance_bonus += gain
			u.range += secondary
			record("buff",u,u,roundi(gain*100.0),"crit_chance")
			schedule(u,u,a,p,crit,duration)
			var job: Dictionary = pending.back()
			job.kind = "stone_edge_revert"
			job.crit_gain = gain
			job.range_gain = secondary
		"poison_sting":
			for i in range(W13Data.star_value(a.count,u.stars)):
				apply_status(u,t,"poison",duration)
		"arm_thrust":
			for i in range(W13Data.star_value(a.count,u.stars)):
				if u.hp <= 0 or not valid_enemy(u,t):
					break
				hit(u,t,roundi(float(u.atk)*p/100.0),crit,id)
		"axe_kick":
			var chosen: CombatEntity = null
			for enemy in c.alive(1-u.team):
				if valid_enemy(u,enemy) and (chosen == null or enemy.pp > chosen.pp):
					chosen = enemy
			if chosen != null:
				hit(u,chosen,p,crit,id)
				var before: int = chosen.pp
				chosen.pp = maxi(0,before-secondary)
				record("debuff",u,chosen,before-chosen.pp,"pp")
				if valid_enemy(u,chosen) and rng.randf() < 0.30:
					apply_status(u,chosen,"confusion",duration)
	return true

func execute(job: Dictionary) -> void:
	var c: CombatModel = combat()
	if c == null or c.finished:
		return
	var u: CombatEntity = c._entity_by_id(str(job.src))
	if u == null or u.hp <= 0:
		return
	if str(job.get("kind","")) == "stone_edge_revert":
		_revert_stone_edge(u,job)
		return
	var target: CombatEntity = c._entity_by_id(str(job.dst))
	if not valid_enemy(u,target):
		return
	var a: Dictionary = job.ability
	hit(u,target,int(job.power),bool(job.crit),str(a.get("id",u.ability.get("name",""))))

func blocked_action(u: CombatEntity) -> bool:
	if has_status(u,"freeze") or has_status(u,"sleep"):
		return true
	var c: CombatModel = combat()
	if c == null or u == null or u.hp <= 0 or _rules() != null:
		return false
	if c.abilities_wave12 != null and c.abilities_wave12.blocked_action(u):
		return true
	if c.abilities_wave11 != null and c.abilities_wave11.blocked_action(u):
		return true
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
			if id == "poison" and not c.use_synergies:
				while target.poison_next > 0 and target.poison_next <= c.time_ms and target.poison_next <= target.poison_until and target.hp > 0:
					var poison_source: CombatEntity = c._entity_by_id(target.poison_source)
					if poison_source == null:
						poison_source = target
					var loss: int = maxi(1,roundi(target.max_hp*0.05*target.poison_stacks))
					if not fallback_protected(target):
						c._synergy_damage(poison_source,target,loss,false,true)
					target.poison_next += int(config.combat.fallback_tick_ms)
				if target.poison_until <= c.time_ms:
					target.poison_stacks = 0
					target.poison_until = 0
					target.poison_next = 0
					target.poison_source = ""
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
