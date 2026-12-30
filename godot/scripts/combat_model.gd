extends RefCounted
class_name CombatModel

var abilities_wave4: RefCounted = null
var abilities_wave5: RefCounted = null
var abilities_wave6: RefCounted = null
var abilities_wave7: RefCounted = null
var abilities_wave8: RefCounted = null
var abilities_wave9: RefCounted = null
var abilities_wave10: RefCounted = null
var abilities_wave11: RefCounted = null
var abilities_wave12: RefCounted = null
var abilities_wave13: RefCounted = null
var abilities_wave14: RefCounted = null
var emera_params: Dictionary = {}
var emera_gold := 0
var time_ms := 0
var finished := false
var result := ""
var entities: Array[CombatEntity] = []
var events: Array[Dictionary] = []
var stats: Dictionary
var _item_config: Dictionary = {}
var _item_config_loaded := false
var rng := RandomNumberGenerator.new()
var initial_seed: int
var crit_enabled: bool
var remainder := 0
var use_synergies := false
var synergy_config: Dictionary = {}
var synergy_context: Dictionary = {}
# No evolution logic is applied until a caller supplies nonempty star stats.
var star_no_merge: Array = []
var star_max_stars := 3
var star_stats: Dictionary = {}:
	set(value):
		star_stats = value
		if not value.is_empty():
			var evolution := EvolutionData.load_config()
			star_no_merge = evolution.get("no_merge", [])
			star_max_stars = int(evolution.get("max_stars", 3))

func _init(seed: int = 1, crit_enabled := true) -> void:
	initial_seed = seed
	rng.seed = seed
	self.crit_enabled = crit_enabled
	stats = CombatData.load_stats()

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	if abilities_wave4 != null:
		abilities_wave4.reset()
	if abilities_wave5 != null:
		abilities_wave5.reset()
	if abilities_wave6 != null:
		abilities_wave6.reset()
	if abilities_wave7 != null:
		abilities_wave7.reset()
	if abilities_wave8 != null:
		abilities_wave8.reset()
	if abilities_wave9 != null:
		abilities_wave9.reset()
	if abilities_wave10 != null:
		abilities_wave10.reset()
	if abilities_wave11 != null:
		abilities_wave11.reset()
	if abilities_wave12 != null:
		abilities_wave12.reset()
	if abilities_wave13 != null:
		abilities_wave13.reset()
	if abilities_wave14 != null:
		abilities_wave14.reset()
	emera_gold = 0
	entities.clear()
	events.clear()
	time_ms = 0
	remainder = 0
	finished = false
	result = ""
	rng.seed = initial_seed
	for u in player_units:
		if u.position_y > 0 and u.can_be_placed:
			var previous_count := entities.size()
			_add(u.id, u.id.split("#")[0], 0, Vector2i(u.position_x, u.position_y - 1), u.stars)
			if not u.items.is_empty() and entities.size() > previous_count:
				_apply_items(entities.back(), u.items)
			if not emera_params.is_empty() and entities.size() > previous_count:
				_apply_emera_team(entities.back(), u.stars)
	for i in range(enemy_defs.size()):
		var d: Dictionary = enemy_defs[i]
		var species := str(d.get("species", d.get("id", "")))
		var previous_count := entities.size()
		_add("enemy_%d" % i, species, 1, Vector2i(int(d.x), 6 - int(d.y)), int(d.get("stars", 1)))
		var ids: Variant = d.get("items", [])
		if ids is Array and not ids.is_empty() and entities.size() > previous_count:
			_apply_items(entities.back(), ids)
	if use_synergies:
		if synergy_config.is_empty():
			synergy_config = SynergyModel.load_config()
		if not synergy_config.is_empty():
			_apply_synergies(player_units)


func _add(id: String, species: String, team: int, cell: Vector2i, stars: int = 1) -> void:
	if not stats.has(species) or not stats[species].get("enabled", true):
		return
	if not _bounds(cell) or entity_at(cell.x, cell.y) != null:
		return
	if star_stats.is_empty():
		entities.append(CombatEntity.new(id, species, team, cell, stats[species]))
		return
	var rank := clampi(stars, 1, star_max_stars)
	var scaled: Dictionary = stats[species].duplicate(true)
	if rank >= 2 and species not in star_no_merge:
		var block: Dictionary = star_stats.get(species, star_stats.get("default", {}))
		var factors: Dictionary = block.get(str(rank), {})
		for key in EvolutionData.STAT_KEYS:
			var base: float = float(scaled.get(key, 100 if key == "hp" else (10 if key == "atk" else 0)))
			var amount := roundi(base * float(factors.get(key, 1.0)))
			scaled[key] = maxi(1, amount) if key == "hp" or key == "atk" else amount
	# TODO: ability power scaling is intentionally deferred.
	var entity := CombatEntity.new(id, species, team, cell, scaled)
	entity.stars = rank
	entities.append(entity)

# Item stats are opt-in and applied after star scaling. AP, shields, lifesteal,
# critical reduction and bonus PP/sec use the existing synergy damage path;
# without use_synergies, only the flat combat fields and crit bonuses act.
func _apply_items(entity: CombatEntity, ids: Array) -> void:
	if ids.is_empty():
		return
	if not _item_config_loaded:
		_item_config = ItemData.load_config()
		_item_config_loaded = true
	if _item_config.is_empty():
		return
	var base_hp := entity.max_hp
	var base_atk := entity.atk
	var effects: Array[Dictionary] = []
	for id in ids:
		var item := ItemData.get_item(str(id), _item_config)
		if item.is_empty():
			continue
		entity.items.append(str(id))
		var bonuses: Dictionary = item.stats
		for key in bonuses:
			var v := int(bonuses[key])
			match str(key):
				"hp":
					entity.max_hp += v
					entity.hp += v
				"atk": entity.atk += v
				"defense": entity.def += v
				"special_defense": entity.spe_def += v
				"ap": entity.ap += v
				"shield": entity.shield += v
				"speed": entity.speed = maxi(0, entity.speed + v)
				"range": entity.range = clampi(entity.range + v, 1, 8)
				"pp": entity.pp = clampi(entity.pp + v, 0, entity.max_pp)
				"crit_chance": entity.crit_chance_bonus += v / 100.0
				"crit_power": entity.crit_power_bonus += v / 100.0
		if item.get("effect_status") == "implemented" and item.get("effect") is Dictionary:
			effects.append(item.effect)
	for effect in effects:
		match str(effect.get("kind", "")):
			"lifesteal": entity.lifesteal += float(effect.get("ratio", 0.0))
			"crit_reduction": entity.crit_reduction += float(effect.get("ratio", 0.0))
			"pp_per_sec": entity.bonus_pp_per_sec += int(effect.get("amount", 0))
			"start_shield_ratio": entity.shield += roundi(entity.max_hp * float(effect.get("ratio", 0.0)))
			"looplet": _apply_looplet(entity, base_hp, base_atk)

func _bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.x < 8 and c.y >= 0 and c.y < 6

func entity_at(x: int, row: int) -> CombatEntity:
	for e in entities:
		if e.hp > 0 and e.x == x and e.y == row:
			return e
	return null

func alive(team: int) -> Array[CombatEntity]:
	var out: Array[CombatEntity] = []
	for y in range(6):
		for x in range(8):
			var e := entity_at(x, y)
			if e != null and e.team == team:
				out.append(e)
	return out

func _distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x-b.x), absi(a.y-b.y))

func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

func _emit(kind: String, src: CombatEntity, dst: CombatEntity, amount: int = 0) -> void:
	events.append({"t":time_ms,"type":kind,"src":src.id,"dst":dst.id,"amount":amount,"x":dst.x,"y":dst.y})

func _finish_check() -> bool:
	if abilities_wave4 != null:
		abilities_wave4.tick()
	if abilities_wave5 != null:
		abilities_wave5.tick()
	if abilities_wave6 != null:
		abilities_wave6.tick()
	if abilities_wave7 != null:
		abilities_wave7.tick()
	if abilities_wave8 != null:
		abilities_wave8.tick()
	if abilities_wave9 != null:
		abilities_wave9.tick()
	if abilities_wave10 != null:
		abilities_wave10.tick()
	if abilities_wave11 != null:
		abilities_wave11.tick()
	if abilities_wave12 != null:
		abilities_wave12.tick()
	if abilities_wave13 != null:
		abilities_wave13.tick()
	if abilities_wave14 != null:
		abilities_wave14.tick()
	var p := false
	var e := false
	for u in entities:
		if u.hp > 0 and u.counts:
			if u.team == 0:
				p = true
			else:
				e = true
	if not p or not e or time_ms >= CombatData.LIMIT:
		finished = true
		result = "DRAW" if p == e or time_ms >= CombatData.LIMIT else ("WIN" if p else "LOSS")
	return finished

func step(dt_ms: int = 20) -> void:
	remainder += maxi(0, dt_ms)
	while remainder >= CombatData.TICK and not finished:
		remainder -= CombatData.TICK
		if _finish_check():
			break
		time_ms += CombatData.TICK
		for u in entities:
			if u.hp > 0:
				_update(u)
		_finish_check()

func run_until_finished(max_ms := 45000) -> String:
	var deadline := mini(CombatData.LIMIT, time_ms + maxi(0, max_ms))
	while not finished and time_ms < deadline:
		step()
	return result

func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
	var best: CombatEntity
	var distance := 999
	for e in enemies:
		var d := _distance(u.cell(), e.cell())
		if d < distance:
			distance = d
			best = e
	return best

func _can_cast(u: CombatEntity) -> bool:
	if abilities_wave4 != null and (abilities_wave4.has_status(u, "silence") or abilities_wave4.blocked_action(u)):
		return false
	if abilities_wave5 != null and (abilities_wave5.has_status(u, "silence") or abilities_wave5.blocked_action(u)):
		return false
	if abilities_wave6 != null and (abilities_wave6.has_status(u, "silence") or abilities_wave6.blocked_action(u)):
		return false
	if abilities_wave7 != null and (abilities_wave7.has_status(u, "silence") or abilities_wave7.blocked_action(u)):
		return false
	if abilities_wave8 != null and (abilities_wave8.has_status(u, "silence") or abilities_wave8.blocked_action(u)):
		return false
	if abilities_wave9 != null and (abilities_wave9.has_status(u, "silence") or abilities_wave9.blocked_action(u)):
		return false
	if abilities_wave10 != null and (abilities_wave10.has_status(u, "silence") or abilities_wave10.blocked_action(u)):
		return false
	if abilities_wave11 != null and (abilities_wave11.has_status(u, "silence") or abilities_wave11.blocked_action(u)):
		return false
	if abilities_wave12 != null and (abilities_wave12.has_status(u, "silence") or abilities_wave12.blocked_action(u)):
		return false
	if abilities_wave13 != null and (abilities_wave13.has_status(u, "silence") or abilities_wave13.blocked_action(u)):
		return false
	if abilities_wave14 != null and (abilities_wave14.has_status(u, "silence") or abilities_wave14.blocked_action(u)):
		return false
	var ability_type := str(u.ability.get("type", "none"))
	return (
		u.max_pp > 0
		and u.pp >= u.max_pp
		and ability_type != "none"
		and not u.ability_locked
	)

func _update(u: CombatEntity) -> void:
	if abilities_wave4 != null and abilities_wave4.blocked_action(u):
		return
	if abilities_wave5 != null and abilities_wave5.blocked_action(u):
		return
	if abilities_wave6 != null and abilities_wave6.blocked_action(u):
		return
	if abilities_wave7 != null and abilities_wave7.blocked_action(u):
		return
	if abilities_wave8 != null and abilities_wave8.blocked_action(u):
		return
	if abilities_wave9 != null and abilities_wave9.blocked_action(u):
		return
	if abilities_wave10 != null and abilities_wave10.blocked_action(u):
		return
	if abilities_wave11 != null and abilities_wave11.blocked_action(u):
		return
	if abilities_wave12 != null and abilities_wave12.blocked_action(u):
		return
	if abilities_wave13 != null and abilities_wave13.blocked_action(u):
		return
	if abilities_wave14 != null and abilities_wave14.blocked_action(u):
		return
	if use_synergies:
		_tick_synergy(u)
		if u.hp <= 0:
			return
	if u.passive:
		return
	u.paralysis = maxi(0, u.paralysis - 20)
	u.fatigue = maxi(0, u.fatigue - 20)
	u.one_sec -= 20
	if u.one_sec <= 0:
		u.add_pp(8 + u.bonus_pp_per_sec if use_synergies else 8)
		u.one_sec += 1000
		if u.speed_per_sec > 0:
			u.speed += u.speed_per_sec
	u.cooldown = maxi(0, u.cooldown - 20)
	if u.cooldown > 0:
		return
	var enemies := alive(1-u.team)
	if enemies.is_empty():
		return

	# No-target ultimates (TELEPORT, NIGHTMARE, HAPPY_HOUR, SPLASH) cast from MOVING.
	if _can_cast(u) and not u.ability_requires_target():
		u.state = "MOVING"
		u.cooldown = roundi(400.0 / (0.5 + u.eff_speed()/100.0))
		cast(u, null)
		return

	var target := _target(u, enemies)
	if target == null:
		return
	u.target_id = target.id
	if _distance(u.cell(), target.cell()) <= u.range:
		u.state = "ATTACKING"
		u.cooldown = roundi(1200.0 / (0.6 + u.eff_speed()/100.0))
		if _can_cast(u):
			cast(u, target)
		else:
			_basic_attack(u, target)
	else:
		u.state = "MOVING"
		u.cooldown = roundi(400.0 / (0.5 + u.eff_speed()/100.0))
		_move(u, enemies)

func _basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	_single_basic_attack(u, target)
	if use_synergies and u.triple_every > 0:
		u.attack_counter += 1
		if u.attack_counter % u.triple_every == 0 and u.hp > 0 and target.hp > 0:
			for i in range(u.triple_extra):
				if u.hp <= 0 or target.hp <= 0:
					break
				_single_basic_attack(u, target)
			if u.triple_drain > 0 and target.hp > 0:
				target.pp = maxi(0, target.pp - u.triple_drain)

func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	_emit("attack", u, target)
	var power := u.atk
	if crit_enabled and rng.randf() < 0.12 + u.crit_chance_bonus:
		power = roundi(power * (1.5 + u.crit_power_bonus))
		if use_synergies and target.crit_reduction > 0:
			power = u.atk + roundi((power - u.atk) * (1.0 - target.crit_reduction))
	var dealt := damage(u, target, power)
	if use_synergies:
		if dealt > 0 and target.hp > 0:
			_apply_on_hit(u, target)
		u.atk += u.atk_per_attack
	if u.next_attack_special > 0 and target.hp > 0:
		damage(u, target, u.next_attack_special, true)
		u.next_attack_special = 0
		u.ability_locked = false
	elif u.next_attack_special > 0:
		# Target died on the physical hit; still clear the lock.
		u.next_attack_special = 0
		u.ability_locked = false
	u.add_pp(7)
	if u.pp_per_attack > 0:
		u.add_pp(u.pp_per_attack)

# Breadth-first search finds the shortest legal route to any attack cell.
func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
	if abilities_wave7 != null and abilities_wave7.fallback_locked(u):
		return
	if abilities_wave8 != null and abilities_wave8.fallback_locked(u):
		return
	if abilities_wave9 != null and abilities_wave9.fallback_locked(u):
		return
	if abilities_wave10 != null and abilities_wave10.fallback_locked(u):
		return
	if abilities_wave11 != null and abilities_wave11.fallback_locked(u):
		return
	if abilities_wave12 != null and abilities_wave12.fallback_locked(u):
		return
	if abilities_wave13 != null and abilities_wave13.fallback_locked(u):
		return
	if abilities_wave14 != null and abilities_wave14.fallback_locked(u):
		return
	var start := u.cell()
	var queue: Array[Vector2i] = [start]
	var first := {start: start}
	var cursor := 0
	while cursor < queue.size():
		var c := queue[cursor]
		cursor += 1
		for e in enemies:
			if c != start and _distance(c, e.cell()) <= u.range:
				var next: Vector2i = first[c]
				u.x = next.x
				u.y = next.y
				_emit("move", u, u)
				return
		for dy in range(-1,2):
			for dx in range(-1,2):
				var n := c + Vector2i(dx,dy)
				if not _bounds(n) or first.has(n) or entity_at(n.x,n.y) != null:
					continue
				first[n] = n if c == start else first[c]
				queue.append(n)

func damage(src: CombatEntity, dst: CombatEntity, power: int, special := false) -> int:
	if abilities_wave6 != null and abilities_wave6.fallback_protected(dst):
		return 0
	if use_synergies:
		return _synergy_damage(src, dst, power, special, false)
	if dst.hp <= 0 or power <= 0:
		return 0
	var armor := dst.spe_def if special else dst.def
	var amount := mini(dst.hp, maxi(1, roundi(power * 20.0 / (20.0 + armor))))
	dst.hp -= amount
	dst.add_pp(3)
	_emit("damage", src, dst, amount)
	if dst.hp == 0:
		_emit("death", src, dst)
	return amount

func cast(u: CombatEntity, target: CombatEntity) -> void:
	if abilities_wave4 != null and abilities_wave4.cast(u, target):
		return
	if abilities_wave5 != null and abilities_wave5.cast(u, target):
		return
	if abilities_wave6 != null and abilities_wave6.cast(u, target):
		return
	if abilities_wave7 != null and abilities_wave7.cast(u, target):
		return
	if abilities_wave8 != null and abilities_wave8.cast(u, target):
		return
	if abilities_wave9 != null and abilities_wave9.cast(u, target):
		return
	if abilities_wave10 != null and abilities_wave10.cast(u, target):
		return
	if abilities_wave11 != null and abilities_wave11.cast(u, target):
		return
	if abilities_wave12 != null and abilities_wave12.cast(u, target):
		return
	if abilities_wave13 != null and abilities_wave13.cast(u, target):
		return
	if abilities_wave14 != null and abilities_wave14.cast(u, target):
		return
	u.pp = maxi(0, u.pp-u.max_pp)
	var emit_dst := target if target != null else u
	_emit("cast", u, emit_dst)
	var power := maxi(0,int(u.ability.get("power",20)))
	var radius := maxi(0,int(u.ability.get("radius",1)))
	var heal_ratio := float(u.ability.get("heal_ratio", 0.0))
	var on_kill_pp_ratio := float(u.ability.get("on_kill_pp_ratio", 0.0))
	var require_status := bool(u.ability.get("require_status", false))
	var dealt := 0

	# Optional jump (NUZZLE): move next to the farthest enemy, then hit them.
	if str(u.ability.get("jump_to", "")) == "farthest_enemy":
		var jumped := _jump_to_farthest_enemy(u)
		if jumped != null:
			target = jumped

	match str(u.ability.get("type","none")):
		"single":
			if target == null:
				target = _target(u, alive(1 - u.team))
			if target != null:
				dealt += _ability_hit(u, target, power, require_status)
				if on_kill_pp_ratio > 0.0 and target.hp <= 0:
					u.add_pp(roundi(u.max_pp * on_kill_pp_ratio))
		"area":
			var origin := u.cell()
			if str(u.ability.get("origin", "target")) != "self":
				if target == null:
					target = _target(u, alive(1 - u.team))
				if target != null:
					origin = target.cell()
			for e in alive(1-u.team):
				if _distance(origin, e.cell()) <= radius:
					dealt += _ability_hit(u, e, power, require_status)
		"heal":
			var amount := mini(power,u.max_hp-u.hp)
			u.hp += amount
			_emit("heal",u,u,amount)
		"buff":
			for e in alive(u.team):
				if _distance(u.cell(),e.cell()) <= radius:
					e.atk += power
		"line":
			if target == null:
				target = _target(u, alive(1 - u.team))
			if target != null:
				var direction := Vector2(target.cell()-u.cell()).normalized()
				for e in alive(1-u.team):
					var offset := Vector2(e.cell()-u.cell())
					if offset.dot(direction) > 0 and absf(offset.cross(direction)) <= 0.65:
						dealt += _ability_hit(u, e, power, require_status)
		"teleport":
			_cast_teleport(u)
		"noop":
			pass
	if heal_ratio > 0.0 and dealt > 0:
		var healed := mini(u.max_hp - u.hp, ceili(dealt * heal_ratio))
		if healed > 0:
			u.hp += healed
			_emit("heal", u, u, healed)
	_apply_ability_status(u, target)

func _ability_hit(src: CombatEntity, dst: CombatEntity, power: int, require_status: bool) -> int:
	if require_status and dst.paralysis <= 0 and dst.fatigue <= 0:
		return 0
	return damage(src, dst, power, true)

func _apply_ability_status(u: CombatEntity, target: CombatEntity) -> void:
	var status := str(u.ability.get("status", ""))
	var status_ms := maxi(0, int(u.ability.get("status_ms", 0)))
	if status_ms <= 0 or status == "":
		return
	match status:
		"paralysis":
			if target != null and target.hp > 0 and (target.team == u.team or not _status_blocked(target)):
				target.paralysis = maxi(target.paralysis, status_ms)
		"fatigue":
			for e in alive(1 - u.team):
				if _status_blocked(e):
					continue
				e.fatigue = maxi(e.fatigue, status_ms)

## Move beside the farthest enemy (Manhattan), preferring the free adjacent
## cell farthest from the caster — mirrors board.getFarthestTargetCoordinateAvailablePlace.
func _jump_to_farthest_enemy(u: CombatEntity) -> CombatEntity:
	var enemies := alive(1 - u.team)
	if enemies.is_empty():
		return null
	var farthest: CombatEntity
	var farthest_dist := -1
	for e in enemies:
		var d := _manhattan(u.cell(), e.cell())
		if d > farthest_dist:
			farthest_dist = d
			farthest = e
	if farthest == null:
		return null
	var best_cell := Vector2i(-1, -1)
	var best_cell_dist := -1
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var cell := Vector2i(farthest.x + dx, farthest.y + dy)
			if not _bounds(cell) or entity_at(cell.x, cell.y) != null:
				continue
			var cell_dist := _manhattan(u.cell(), cell)
			if cell_dist > best_cell_dist:
				best_cell_dist = cell_dist
				best_cell = cell
	if best_cell.x < 0:
		return farthest
	u.x = best_cell.x
	u.y = best_cell.y
	u.target_id = farthest.id
	_emit("move", u, u)
	return farthest

## COMBAT_SPEC teleport: free cell with largest min Chebyshev distance to enemies,
## among cells that still have an enemy within `range` (ties: scan order y,x).
func _cast_teleport(u: CombatEntity) -> void:
	var cell := _teleport_cell(u)
	if cell.x < 0:
		return
	u.x = cell.x
	u.y = cell.y
	_emit("move", u, u)
	u.next_attack_special = maxi(0, int(u.ability.get("next_attack_special", 0)))
	u.ability_locked = u.next_attack_special > 0
	u.cooldown = maxi(0, int(u.ability.get("cast_cooldown", 100)))

func _teleport_cell(u: CombatEntity) -> Vector2i:
	var enemies := alive(1 - u.team)
	if enemies.is_empty():
		return Vector2i(-1, -1)
	var best := Vector2i(-1, -1)
	var best_min := -1
	for y in range(6):
		for x in range(8):
			var occupant := entity_at(x, y)
			if occupant != null and occupant != u:
				continue
			var cell := Vector2i(x, y)
			var has_in_range := false
			var min_dist := 999
			for e in enemies:
				var d := _distance(cell, e.cell())
				if d <= u.range:
					has_in_range = true
				if d < min_dist:
					min_dist = d
			if not has_in_range:
				continue
			if min_dist > best_min:
				best_min = min_dist
				best = cell
	return best

# Optional, data-driven team bonuses. The base combat path is unchanged when disabled.
func _apply_synergies(player_units: Array[UnitData]) -> void:
	var by_id := {}
	for unit in player_units:
		by_id[unit.id] = unit
	var allies := alive(0)
	var actual_units: Array[UnitData] = []
	var dragon_stars := 0
	for entity in entities:
		entity.types = synergy_config.species_types.get(entity.species, []).duplicate()
		if entity.team == 0 and by_id.has(entity.id):
			var unit: UnitData = by_id[entity.id]
			actual_units.append(unit)
			entity.stars = unit.stars if star_stats.is_empty() else clampi(unit.stars, 1, star_max_stars)
			if "DRAGON" in entity.types:
				dragon_stars += entity.stars
	var counts := SynergyModel.compute_counts(actual_units, synergy_config)
	var active_types := 0
	for entry in SynergyModel.sorted_entries(counts, synergy_config):
		if int(entry.tier) > 0:
			active_types += 1
	var depth := clampi(int(synergy_context.get("ground_depth", 0)), 0, int(synergy_config.get("ground_max_depth", 5)))
	for effect in SynergyModel.active_effects(counts, synergy_config):
		if effect.op == "enemy_curse":
			_apply_enemy_curse(effect, allies)
			continue
		if depth < int(effect.get("min_depth", 0)):
			continue
		var amount := int(effect.get("amount", 0))
		match str(effect.get("scale", "")):
			"ground_depth": amount *= depth
			"dragon_stars": amount *= dragon_stars
			"active_types": amount *= active_types
		for e in allies:
			if effect.scope != "team" and str(effect.type) not in e.types:
				continue
			match str(effect.op):
				"shield_adjacent":
					for ally in allies:
						if _distance(e.cell(), ally.cell()) <= int(effect.get("radius", 1)):
							ally.shield += amount
				"heal_interval":
					e.interval_heal = amount
					e.heal_interval_ms = int(effect.interval_ms)
					e.next_heal_ms = e.heal_interval_ms
					e.overheal_ratio = float(effect.overheal_ratio)
				"ap": e.ap += amount
				"atk_flat": e.atk += amount
				"def_flat": e.def += amount
				"spedef_flat": e.spe_def += amount
				"max_hp_flat":
					e.max_hp += amount
					e.hp += amount
				"speed_flat": e.speed += amount
				"pp_per_sec": e.bonus_pp_per_sec += amount
				"dodge": e.dodge += float(effect.chance)
				"lifesteal": e.lifesteal += float(effect.ratio)
				"damage_block": e.damage_block += amount
				"crit_reduction": e.crit_reduction += float(effect.ratio)
				"on_hit_burn": e.on_hit_burn = effect.duplicate(true)
				"on_hit_poison": e.on_hit_poison = effect.duplicate(true)
				"atk_per_attack": e.atk_per_attack += amount
				"triple_attack":
					e.triple_every = int(effect.every)
					e.triple_extra = int(effect.extra_attacks)
					e.triple_drain = int(effect.drain_pp)
				"ally_death_field":
					e.field_heal = int(effect.heal)
					e.field_speed = int(effect.speed)
				"display_only": pass

func _apply_enemy_curse(effect: Dictionary, allies: Array[CombatEntity]) -> void:
	var best: CombatEntity
	var best_value := -INF
	var economy := EconomyData.load_config() if effect.criterion == "buy_cost" else {}
	for enemy in alive(1):
		var score := 0.0
		match str(effect.criterion):
			"defense": score = enemy.def + enemy.spe_def
			"atk": score = enemy.atk
			"ap": score = enemy.ap
			"buy_cost":
				var tier: String = economy.get("unit_tiers", {}).get(enemy.species, "Special")
				score = float(stats[enemy.species].get("buy_cost", economy.get("buy_cost_by_tier", {}).get(tier, 0)))
		if score > best_value:
			best_value = score
			best = enemy
	if best == null:
		return
	best.def += int(effect.get("def_delta", 0))
	best.spe_def += int(effect.get("spedef_delta", 0))
	best.atk = roundi(best.atk * float(effect.get("atk_ratio", 1.0)))
	best.ap += int(effect.get("ap_delta", 0))
	if not _status_blocked(best):
		best.paralysis = maxi(best.paralysis, int(effect.get("paralysis_ms", 0)))
		best.fatigue = maxi(best.fatigue, int(effect.get("fatigue_ms", 0)))
	if effect.has("death_at_ms") and not _status_blocked(best):
		best.curse_death_at = int(effect.death_at_ms)
		for ally in allies:
			if "GHOST" in ally.types:
				best.curse_source = ally.id
				break

func _entity_by_id(id: String) -> CombatEntity:
	for e in entities:
		if e.id == id:
			return e
	return null

func _heal_synergy(unit: CombatEntity, power: int, overheal := 0.0) -> void:
	if unit.hp <= 0 or power <= 0:
		return
	var healed := mini(power, maxi(0, unit.max_hp - unit.hp))
	unit.hp += healed
	var extra := roundi((power - healed) * overheal)
	if extra > 0:
		unit.max_hp += extra
		unit.hp += extra
	if healed + extra > 0:
		_emit("heal", unit, unit, healed + extra)

func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if abilities_wave6 != null and abilities_wave6.fallback_protected(dst):
		return 0
	if dst.hp <= 0 or power <= 0:
		return 0
	var amount := power
	if not true_damage:
		if dst.dodge > 0.0 and dst.paralysis <= 0 and _synergy_roll(dst.dodge):
			return 0
		var scaled_power := float(power)
		if special:
			scaled_power *= maxf(0.0, 1.0 + src.ap / 100.0)
			if scaled_power <= 0.0:
				return 0
		var armor := dst.spe_def if special else dst.def
		amount = maxi(1, roundi(scaled_power * 20.0 / maxf(1.0, 20.0 + armor)) - dst.damage_block)
	var absorbed := mini(dst.shield, amount)
	dst.shield -= absorbed
	var hp_loss := mini(dst.hp, amount - absorbed)
	dst.hp -= hp_loss
	amount = absorbed + hp_loss
	if amount > 0:
		dst.add_pp(3)
		_emit("damage", src, dst, amount)
	if src != dst and src.team != dst.team and src.lifesteal > 0:
		_heal_synergy(src, ceili(amount * src.lifesteal))
	if dst.hp <= 0:
		_emit("death", src, dst)
		if src != dst and src.team != dst.team and src.gold_on_kill > 0:
			emera_gold += src.gold_on_kill
		_field_death(dst)
	return amount

func _field_death(dead: CombatEntity) -> void:
	if dead.field_heal <= 0 and dead.field_speed <= 0:
		return
	for ally in alive(dead.team):
		if "FIELD" in ally.types:
			_heal_synergy(ally, dead.field_heal)
			ally.speed += dead.field_speed

func _synergy_roll(chance: float) -> bool:
	if chance <= 0.0:
		return false
	var roll := rng.randf()
	return chance >= 1.0 or roll < chance

func _apply_on_hit(src: CombatEntity, dst: CombatEntity) -> void:
	if src.team != dst.team and _status_blocked(dst):
		return
	var rules: Dictionary = synergy_config.get("status_rules", {})
	var interval := int(rules.get("tick_ms", 1000))
	if not src.on_hit_burn.is_empty() and _synergy_roll(float(src.on_hit_burn.chance)):
		if dst.burn_until <= time_ms:
			dst.burn_next = time_ms + interval
		dst.burn_until = time_ms + int(src.on_hit_burn.duration_ms)
		dst.burn_source = src.id
	if not src.on_hit_poison.is_empty() and _synergy_roll(float(src.on_hit_poison.chance)):
		if dst.poison_until <= time_ms:
			dst.poison_stacks = 0
			dst.poison_next = time_ms + interval
		dst.poison_stacks = mini(int(src.on_hit_poison.max_stacks), dst.poison_stacks + 1)
		dst.poison_until = time_ms + int(src.on_hit_poison.duration_ms)
		dst.poison_source = src.id

func _tick_synergy(u: CombatEntity) -> void:
	if u.curse_death_at > 0 and time_ms >= u.curse_death_at:
		var source := _entity_by_id(u.curse_source)
		if source == null:
			source = u
		u.curse_death_at = 0
		_synergy_damage(source, u, u.hp + u.shield, false, true)
		return
	if u.heal_interval_ms > 0 and time_ms >= u.next_heal_ms:
		_heal_synergy(u, u.interval_heal, u.overheal_ratio)
		u.next_heal_ms += u.heal_interval_ms
	var rules: Dictionary = synergy_config.get("status_rules", {})
	var interval := int(rules.get("tick_ms", 1000))
	var ratio := float(rules.get("max_hp_ratio", 0.05))
	if u.burn_next > 0 and u.burn_next <= u.burn_until and time_ms >= u.burn_next:
		var fire_multiplier := float(rules.get("fire_burn_multiplier", 0.5)) if "FIRE" in u.types else 1.0
		var source := _entity_by_id(u.burn_source)
		if source != null:
			_synergy_damage(source, u, maxi(1, roundi(u.max_hp * ratio * fire_multiplier)), false, true)
		u.burn_next += interval
	if u.hp > 0 and u.poison_next > 0 and u.poison_next <= u.poison_until and time_ms >= u.poison_next:
		var source := _entity_by_id(u.poison_source)
		if source != null:
			_synergy_damage(source, u, maxi(1, roundi(u.max_hp * ratio * u.poison_stacks)), false, true)
		u.poison_next += interval
	if u.burn_until <= time_ms:
		u.burn_until = 0
		u.burn_next = 0
	if u.poison_until <= time_ms:
		u.poison_until = 0
		u.poison_next = 0
		u.poison_stacks = 0

func _apply_looplet(entity: CombatEntity, base_hp: int, base_atk: int) -> void:
	if entity.team != 0 or emera_params.is_empty():
		return
	var sealed: Array = emera_params.get("sealed", [])
	if sealed.is_empty():
		return
	var full := true
	for buff in EmeraData.buff_ids():
		if not sealed.has(buff):
			full = false
			continue
		var spec := EmeraData.buff_spec(buff)
		match buff:
			"pink":
				entity.luck_bonus += int(spec.luck)
				if bool(spec.crit_immunity):
					entity.crit_reduction = maxf(entity.crit_reduction, 1.0)
			"red":
				entity.atk += roundi(base_atk * float(spec.atk_base_ratio))
				if entity.on_hit_burn.is_empty():
					entity.on_hit_burn = {"chance":1.0,"duration_ms":int(spec.on_hit_burn_ms)}
			"yellow":
				entity.speed += int(spec.speed)
				entity.gold_on_kill += int(spec.gold_per_kill)
			"green":
				var d := roundi(base_hp * float(spec.max_hp_base_ratio))
				entity.max_hp += d
				entity.hp += d
				entity.lifesteal += float(spec.lifesteal)
			"blue":
				entity.pp = clampi(entity.pp + int(spec.pp), 0, entity.max_pp)
				entity.pp_per_attack += int(spec.pp_per_attack)
	if full:
		entity.safeguard_until = int(EmeraData.looplet().full_set_safeguard_ms)

func _apply_emera_team(entity: CombatEntity, stars: int) -> void:
	entity.shield += int(emera_params.get("start_shield", 0))
	var tiers: Dictionary = emera_params.get("tier_stats", {})
	if not tiers.is_empty():
		var tier := HudStyle.rarity_tier(entity.species)
		var bonuses: Dictionary = tiers.get(tier, {})
		var hp := int(bonuses.get("hp", 0)) * stars
		entity.max_hp += hp
		entity.hp += hp
		entity.atk += int(bonuses.get("atk", 0)) * stars
		entity.ap += int(bonuses.get("ap", 0)) * stars
	entity.speed_per_sec = int(emera_params.get("speed_per_sec", 0))

func _status_blocked(e: CombatEntity) -> bool:
	return e.safeguard_until > time_ms
