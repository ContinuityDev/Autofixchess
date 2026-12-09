extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func fixture(seed: int = 1) -> CombatModel:
	var m := CombatModel.new(seed,false)
	var players: Array[UnitData] = [UnitData.new("pikachu","Pikachu","Common",1,2,3),UnitData.new("bulbasaur","Bulbasaur","Common",1,1,1)]
	m.setup(players,[{"id":"geodude","x":2,"y":3},{"id":"machop","x":4,"y":1}])
	return m

func _run() -> void:
	var m := fixture()
	check(m.entity_at(2,2).id == "pikachu","Player front mirroring")
	check(m.entity_at(2,3).team == 1,"Enemy front mirroring")
	check(m.entity_at(1,0).team == 0,"Player rear mirroring")
	check(m.entity_at(4,5).team == 1,"Enemy rear mirroring")
	var a := m.entities[0]
	var b := m.entities[2]
	b.def = 5
	check(m.damage(a,b,20) == 16,"Physical armor")
	b.spe_def = 5
	check(m.damage(a,b,20,true) == 16,"Special armor")
	check(b.pp == 6,"Damage PP")
	a.add_pp(10000)
	check(a.pp == a.max_pp,"PP cap")
	for kind in ["single","area","line","heal","buff"]:
		m = fixture()
		a = m.entities[0]
		b = m.entities[2]
		a.ability = {"type":kind,"power":10,"radius":8}
		a.pp = a.max_pp
		a.hp -= 20
		var old_hp := a.hp
		var old_atk := a.atk
		var old_enemy_hp := b.hp
		m.cast(a,b)
		check(a.pp == 0,"Cast consumes PP: "+kind)
		match kind:
			"heal":
				check(a.hp == old_hp+10,"Heal amount")
			"buff":
				check(a.atk == old_atk+10,"Buff amount")
			_:
				check(b.hp < old_enemy_hp,"Damage ability: "+kind)
	m = fixture(42)
	var n := fixture(42)
	m.crit_enabled = true
	n.crit_enabled = true
	var seen_move := false
	while not m.finished:
		m.step()
		var occupied := {}
		for e in m.entities:
			if e.hp > 0:
				check(not occupied.has(e.cell()),"Unique occupied cells")
				occupied[e.cell()] = true
	for ev in m.events:
		if ev.type == "move":
			seen_move = true
	check(seen_move,"Movement occurs")
	n.run_until_finished()
	check(m.events == n.events,"Deterministic events")
	check(m.finished and m.time_ms <= 45000,"Combat terminates")
	for expected in ["WIN","LOSS","DRAW"]:
		m = fixture()
		if expected == "DRAW":
			m.time_ms = 45000
		else:
			for e in m.entities:
				if e.team == (1 if expected == "WIN" else 0):
					e.hp = 0
		m.step()
		check(m.result == expected,"Result: "+expected)
	m = fixture()
	for e in m.alive(0):
		e.counts = false
	m.step()
	check(m.result == "LOSS","Non-counting side loses")
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	check(main.board.place_unit("pikachu",2,3),"Place unit")
	var board = main.board.model
	var before := Vector2i(board.get_unit("pikachu").position_x,board.get_unit("pikachu").position_y)
	var gold: int = board.gold
	var level: int = board.level
	var count: int = board.units.size()
	main.start_fight()
	check(main.is_fight_running(),"Fight starts")
	main.advance_fight(2000)
	main.end_fight()
	check(board.phase == "PICK" and board.gold == gold and board.level == level and board.units.size() == count,"Board preserved")
	check(Vector2i(board.get_unit("pikachu").position_x,board.get_unit("pikachu").position_y) == before,"Position preserved")
	main.free()
	_test_abilities()
	print("%d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

func _solo(species: String, x: int, y: int, enemies: Array) -> CombatModel:
	var m := CombatModel.new(1, false)
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), "Common", 1, x, y)]
	m.setup(players, enemies)
	return m

func _test_abilities() -> void:
	# NUZZLE: jump beside farthest enemy, then special + paralysis.
	var m := _solo("pikachu", 0, 1, [{"id":"geodude","x":1,"y":3},{"id":"machop","x":7,"y":3}])
	var pika := m.entities[0]
	var near := m.entities[1]
	var far := m.entities[2]
	check(pika != null and near != null and far != null, "Nuzzle fixture entities")
	pika.pp = pika.max_pp
	var old_far_hp := far.hp
	m.cast(pika, near)
	check(_manhattan(pika.cell(), far.cell()) <= 1, "Nuzzle jumps next to farthest enemy")
	check(far.hp < old_far_hp, "Nuzzle damages farthest enemy")
	check(far.paralysis >= 3000, "Nuzzle applies paralysis")

	# TELEPORT: no-target cast, repositions, next attack deals bonus special.
	m = _solo("abra", 3, 2, [{"id":"geodude","x":3,"y":3}])
	var abra := m.entities[0]
	var geo := m.entities[1]
	abra.pp = abra.max_pp
	var before := abra.cell()
	m.cast(abra, null)
	check(abra.pp == 0, "Teleport consumes PP")
	check(abra.next_attack_special == 15, "Teleport arms next-attack special")
	check(abra.ability_locked, "Teleport locks until next attack")
	check(abra.cooldown == 100, "Teleport sets cast cooldown 100")
	var after := abra.cell()
	var min_before := _min_enemy_dist(abra, before, [geo])
	# Reposition may stay put if already optimal; still must keep an enemy in range.
	check(_chebyshev(after, geo.cell()) <= abra.range, "Teleport stays in attack range of an enemy")
	var old_hp := geo.hp
	abra.cooldown = 0
	m._basic_attack(abra, geo)
	check(abra.next_attack_special == 0 and not abra.ability_locked, "Teleport bonus clears after attack")
	# Physical atk 4 vs def 4 + special 15 vs spe_def 4 should deal more than physical alone.
	check(geo.hp < old_hp - 1, "Teleport next attack includes bonus special")

	# No-target casts from MOVING: NIGHTMARE, SPLASH, HAPPY_HOUR.
	m = _solo("gastly", 1, 1, [{"id":"eevee","x":6,"y":3}])
	var gastly := m.entities[0]
	var eevee_e := m.entities[1]
	eevee_e.paralysis = 1000
	gastly.pp = gastly.max_pp
	gastly.state = "MOVING"
	gastly.cooldown = 0
	# Place far enough that gastly is not in attack range (range 2).
	check(_chebyshev(gastly.cell(), eevee_e.cell()) > gastly.range, "Nightmare fixture out of range")
	m._update(gastly)
	check(gastly.pp == 0, "Nightmare casts with no target while MOVING")
	check(eevee_e.fatigue >= 2000, "Nightmare applies fatigue")
	check(eevee_e.hp < eevee_e.max_hp, "Nightmare damages statused enemy")

	m = _solo("magikarp", 0, 1, [{"id":"geodude","x":7,"y":3}])
	var carp := m.entities[0]
	var foe := m.entities[1]
	carp.pp = carp.max_pp
	carp.cooldown = 0
	check(_chebyshev(carp.cell(), foe.cell()) > carp.range, "Splash fixture out of range")
	var foe_hp := foe.hp
	m._update(carp)
	check(carp.pp == 0, "Splash casts with no target while MOVING")
	check(foe.hp == foe_hp, "Splash deals no damage")

	m = _solo("eevee", 2, 1, [{"id":"geodude","x":7,"y":3}])
	var eevee := m.entities[0]
	eevee.pp = eevee.max_pp
	eevee.cooldown = 0
	var atk0 := eevee.atk
	m._update(eevee)
	check(eevee.pp == 0, "Happy Hour casts with no target while MOVING")
	check(eevee.atk == atk0 + 2, "Happy Hour buffs ally attack")

func _manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

func _min_enemy_dist(_u: CombatEntity, cell: Vector2i, enemies: Array) -> int:
	var best := 999
	for e in enemies:
		best = mini(best, _chebyshev(cell, e.cell()))
	return best

