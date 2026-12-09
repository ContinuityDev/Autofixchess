extends RefCounted
class_name CombatModel

var time_ms := 0
var finished := false
var result := ""
var entities: Array[CombatEntity] = []
var events: Array[Dictionary] = []
var stats: Dictionary
var rng := RandomNumberGenerator.new()
var initial_seed: int
var crit_enabled: bool
var remainder := 0

func _init(seed: int = 1, crit_enabled := true) -> void:
	initial_seed = seed
	rng.seed = seed
	self.crit_enabled = crit_enabled
	stats = CombatData.load_stats()

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	entities.clear()
	events.clear()
	time_ms = 0
	remainder = 0
	finished = false
	result = ""
	rng.seed = initial_seed
	for u in player_units:
		if u.position_y > 0 and u.can_be_placed:
			_add(u.id, u.id.split("#")[0], 0, Vector2i(u.position_x, u.position_y - 1))
	for i in range(enemy_defs.size()):
		var d: Dictionary = enemy_defs[i]
		var species := str(d.get("species", d.get("id", "")))
		_add("enemy_%d" % i, species, 1, Vector2i(int(d.x), 6 - int(d.y)))

func _add(id: String, species: String, team: int, cell: Vector2i) -> void:
	if not stats.has(species) or not stats[species].get("enabled", true):
		return
	if not _bounds(cell) or entity_at(cell.x, cell.y) != null:
		return
	entities.append(CombatEntity.new(id, species, team, cell, stats[species]))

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
	var ability_type := str(u.ability.get("type", "none"))
	return (
		u.max_pp > 0
		and u.pp >= u.max_pp
		and ability_type != "none"
		and not u.ability_locked
	)

func _update(u: CombatEntity) -> void:
	if u.passive:
		return
	u.paralysis = maxi(0, u.paralysis - 20)
	u.fatigue = maxi(0, u.fatigue - 20)
	u.one_sec -= 20
	if u.one_sec <= 0:
		u.add_pp(8)
		u.one_sec += 1000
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
	_emit("attack", u, target)
	var power := u.atk
	if crit_enabled and rng.randf() < 0.12:
		power = roundi(power * 1.5)
	damage(u, target, power)
	if u.next_attack_special > 0 and target.hp > 0:
		damage(u, target, u.next_attack_special, true)
		u.next_attack_special = 0
		u.ability_locked = false
	elif u.next_attack_special > 0:
		# Target died on the physical hit; still clear the lock.
		u.next_attack_special = 0
		u.ability_locked = false
	u.add_pp(7)

# Breadth-first search finds the shortest legal route to any attack cell.
func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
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
			if target != null and target.hp > 0:
				target.paralysis = maxi(target.paralysis, status_ms)
		"fatigue":
			for e in alive(1 - u.team):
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
