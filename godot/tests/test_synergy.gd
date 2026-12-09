extends SceneTree

var passed := 0
var failed := 0
var config: Dictionary

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func unit(id: String, x: int, y: int, stars: int = 1) -> UnitData:
	return UnitData.new(id, id.capitalize(), "Common", stars, x, y)

func fixture(specs: Array, enemies: Array = [{"id":"geodude","x":7,"y":3}], seed: int = 1, enabled: bool = true, context: Dictionary = {}) -> CombatModel:
	# Synthetic players have deterministic stats and unique species names.
	var m := CombatModel.new(seed, false)
	m.use_synergies = enabled
	m.synergy_config = config.duplicate(true)
	m.synergy_context = context
	var players: Array[UnitData] = []
	for i in range(specs.size()):
		var spec: Dictionary = specs[i]
		var id := str(spec.get("id", "synthetic_%d" % i))
		var species: String = id.split("#")[0]
		var cell: Vector2i = spec.get("cell", Vector2i(i % 8, 1 + floori(i / 8.0)))
		players.append(unit(id, cell.x, cell.y, int(spec.get("stars", 1))))
		m.synergy_config.species_types[species] = spec.get("types", [])
		m.stats[species] = {
			"hp": int(spec.get("hp", 100)), "atk": int(spec.get("atk", 10)),
			"defense": int(spec.get("def", 0)), "special_defense": int(spec.get("spedef", 0)),
			"speed": 50, "range": 1, "max_pp": 100,
			"ability": {"type":"single","power":30}
		}
	m.setup(players, enemies)
	return m

func _typed(type: String, count: int) -> Array:
	var specs: Array = []
	for i in range(count):
		specs.append({"types":[type]})
	return specs

func _run() -> void:
	config = SynergyModel.load_config()
	check(not config.is_empty(), "Load synergy config")
	if config.is_empty():
		quit(1)
		return
	_test_counts()
	_test_bonuses()
	_test_status()
	_test_determinism()
	_test_panel()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_counts() -> void:
	var expected := {
		"pikachu":["ELECTRIC","FAIRY"], "bulbasaur":["GRASS","POISON","FLORA"],
		"charmander":["DRAGON","FIRE"], "squirtle":["WATER","FIELD"],
		"geodude":["GROUND","ROCK"], "abra":["PSYCHIC","HUMAN"],
		"machop":["FIGHTING","HUMAN"], "gastly":["GHOST","POISON","AMORPHOUS"],
		"eevee":["NORMAL","FIELD"], "magikarp":["WATER"], "egg":[], "nest":[],
		"caterpie":["BUG","AMORPHOUS"], "azurill":["WATER","FAIRY","BABY"],
		"zubat":["POISON","FLYING","SOUND"], "litwick":["GHOST","FIRE","LIGHT"],
		"horsea":["DRAGON","WATER"], "treecko":["GRASS","MONSTER"],
		"omanyte":["FOSSIL","WATER","AMORPHOUS"], "larvitar":["DARK","MONSTER","ROCK"],
		"gible":["DRAGON","GROUND","MONSTER"], "timburr":["FIGHTING","HUMAN"]
	}
	check(config.species_types == expected, "All twenty-two species use specified types")
	for type in config.types:
		check(config.types[type].thresholds.size() == config.types[type].tiers.size(), "%s threshold/effect length" % type)
		check(ResourceLoader.exists("res://assets/types/%s.png" % type), "%s icon exists" % type)
	var counts := SynergyModel.compute_counts([unit("pikachu",0,1),unit("bulbasaur",1,1),unit("abra",2,1)], config)
	check(counts == {"ELECTRIC":1,"FAIRY":1,"GRASS":1,"POISON":1,"FLORA":1,"PSYCHIC":1,"HUMAN":1}, "Distinct units count each of their types")
	counts = SynergyModel.compute_counts([unit("abra",0,0),unit("machop",1,1)], config)
	check(counts.get("HUMAN",0) == 1 and not counts.has("PSYCHIC"), "Bench excluded")
	counts = SynergyModel.compute_counts([unit("abra",0,1),unit("machop",1,1)], config)
	check(counts.HUMAN == 2 and SynergyModel.tier_of("HUMAN",2,config) == 1, "Two Humans activate tier one")
	counts = SynergyModel.compute_counts([unit("squirtle",0,1),unit("squirtle#2",1,1,3),unit("egg",2,1),unit("nest",3,1)], config)
	check(counts == {"WATER":1,"FIELD":1}, "Duplicate species and untyped units do not inflate counts")
	for pair in [[2,0],[3,1],[5,2],[7,3],[9,4]]:
		check(SynergyModel.tier_of("GRASS",pair[0],config) == pair[1], "Grass threshold at %d" % pair[0])
	check(SynergyModel.tier_of("WATER",9,config) == 3 and SynergyModel.tier_of("FLORA",6,config) == 4 and SynergyModel.tier_of("HUMAN",1,config) == 0, "Water, Flora and Human thresholds")
	var effects := SynergyModel.active_effects({"GRASS":5},config)
	check(effects.size() == 1 and effects[0].op == "heal_interval" and effects[0].amount == 15, "Highest tier replaces all lower effects")
	var entries := SynergyModel.sorted_entries({"NORMAL":5,"GRASS":5,"FLORA":5,"HUMAN":2,"FIRE":2,"WATER":0},config)
	var order: Array[String] = []
	for entry in entries:
		order.append(entry.type)
	check(order == ["FLORA","GRASS","NORMAL","HUMAN","FIRE"], "Sort count, tier, then later enum order; hide zero")

func _test_bonuses() -> void:
	var m := fixture([{"types":["NORMAL"],"cell":Vector2i(0,1)},{"types":["NORMAL"],"cell":Vector2i(3,1)},{"types":["NORMAL"],"cell":Vector2i(6,1)},{"types":[],"cell":Vector2i(1,2)},{"types":[],"cell":Vector2i(7,3)}])
	check(m.entities[0].shield == 15 and m.entities[1].shield == 15 and m.entities[2].shield == 15 and m.entities[3].shield == 15 and m.entities[4].shield == 0, "Normal shield reaches holders and eight adjacent allies only")
	m.damage(m.entities[-1], m.entities[0], 10)
	check(m.entities[0].shield == 5 and m.entities[0].hp == 100, "Shield absorbs damage before HP")
	m = fixture(_typed("FIGHTING",2))
	check(m.damage(m.entities[-1],m.entities[0],5) == 2 and m.damage(m.entities[-1],m.entities[0],2) == 1, "Fighting post-armour damage block has minimum one")
	m = fixture(_typed("PSYCHIC",3))
	var target := m.entities[-1]
	target.spe_def = 0
	check(m.entities[0].ap == 50 and m.damage(m.entities[0],target,30,true) == 45, "Psychic ability power is multiplied before armour")
	m = fixture([{"id":"machop","types":["HUMAN"]},{"id":"abra","types":["HUMAN"]}])
	var source := m.entities[0]
	source.hp = 50
	var d := m.damage(source,m.entities[-1],13)
	check(source.hp == 50 + ceili(d*0.25), "Human lifesteal heals rounded-up proportion of damage")
	m = fixture([
		{"types":["AMORPHOUS","HUMAN","FIGHTING","FIRE","ROCK"]},
		{"types":["AMORPHOUS","HUMAN","FIGHTING","FIRE","ROCK"]},
		{"types":["AMORPHOUS"]},{"types":[]}
	])
	var every_ally := true
	for e in m.alive(0):
		every_ally = every_ally and e.speed == 55 and e.max_hp == 115 and e.hp == 115
	check(every_ally, "Amorphous plus four active types buffs every ally including non-holders")
	m = fixture(_typed("GHOST",2),[{"id":"geodude","x":0,"y":3},{"id":"machop","x":1,"y":3}])
	var enemies := m.alive(1)
	var a := enemies[0]
	var b := enemies[1]
	var orig_a: Dictionary = m.stats[a.species]
	var orig_b: Dictionary = m.stats[b.species]
	var greatest := a if int(orig_a.defense)+int(orig_a.special_defense) >= int(orig_b.defense)+int(orig_b.special_defense) else b
	check(greatest.def == int(m.stats[greatest.species].defense)-5 and greatest.spe_def == int(m.stats[greatest.species].special_defense)-5, "Ghost targets highest total defence")
	check(is_equal_approx(m.entities[0].dodge,.15), "Ghost holders gain dodge")
	m = fixture(_typed("FIELD",3))
	m.entities[1].hp = 50
	m.entities[2].hp = 40
	m.damage(m.entities[-1],m.entities[0],1000)
	check(m.entities[0].hp == 0 and m.entities[1].hp == 80 and m.entities[2].hp == 70 and m.entities[1].speed == 65 and m.entities[2].speed == 65, "Field death heals and speeds remaining holders")
	m = fixture(_typed("GRASS",5))
	check(m.entities[0].interval_heal == 15 and m.entities[0].heal_interval_ms == 2000, "Grass Growth interval in combat")
	m.entities[0].hp = 95
	m.time_ms = 2000
	m._tick_synergy(m.entities[0])
	check(m.entities[0].max_hp == 104 and m.entities[0].hp == 104, "Grass converts 40% of overheal into max HP")
	m = fixture(_typed("WATER",3))
	m.entities[0].one_sec = 20
	m.entities[0].cooldown = 10000
	m._update(m.entities[0])
	check(m.entities[0].pp == 12, "Water adds four PP to passive gain")
	m = fixture(_typed("GROUND",4), [{"id":"geodude","x":7,"y":3}], 1, true, {"ground_depth":5})
	check(m.entities[0].def == 10 and m.entities[0].spe_def == 10 and m.entities[0].atk == 15, "Ground depth-five tier two adds dual defence and attack")
	m = fixture(_typed("DRAGON",5))
	check(m.entities[0].shield == 25, "Dragon shield scales with sum of battle stars")
	m = fixture(_typed("ROCK",4))
	check(m.entities[0].def == 25 and is_equal_approx(m.entities[0].crit_reduction,0.5), "Rock tier two defence and critical reduction")
	m = fixture(_typed("ELECTRIC",3))
	target = m.entities[-1]
	target.hp = 1000
	target.max_hp = 1000
	for i in range(4):
		m._basic_attack(m.entities[0],target)
	var attacks := 0
	for ev in m.events:
		if ev.type == "attack":
			attacks += 1
	check(attacks == 6, "Electric fourth basic attack yields two extra attacks")

func _test_status() -> void:
	var m := fixture(_typed("FIRE",4))
	var source := m.entities[0]
	var target := m.entities[-1]
	source.on_hit_burn.chance = 1.0
	target.shield = 10
	m._apply_on_hit(source,target)
	var before := target.hp
	var shield_before := target.shield
	m.time_ms = 1000
	m._tick_synergy(target)
	check(target.hp == before and target.shield == shield_before - maxi(1,roundi(target.max_hp*.05)), "Burn ignores armour and hits shield")
	target.hp = 1000
	target.max_hp = 1000
	var old_atk := source.atk
	m._basic_attack(source,target)
	check(source.atk == old_atk + 1, "Fire tier two gains attack per basic attack")
	m = fixture(_typed("POISON",7))
	source = m.entities[0]
	target = m.entities[-1]
	for i in range(7):
		m._apply_on_hit(source,target)
	check(target.poison_stacks == 5, "Poison tier three reaches stack cap five")
	target.max_hp = 1000
	target.hp = 1000
	target.def = 1000
	m.time_ms = 1000
	m._tick_synergy(target)
	check(target.hp == 750, "Poison tick scales by stack count and bypasses defence")
	m = fixture(_typed("GHOST",2))
	target = m.entities[0]
	target.dodge = 1.0
	check(m.damage(m.entities[-1],target,10) == 0, "Non-true damage can be dodged")
	target.paralysis = 1000
	check(m.damage(m.entities[-1],target,10) == 10, "Paralysis disables dodge")
	m = fixture(_typed("GHOST",8), [{"id":"geodude","x":6,"y":3},{"id":"gastly","x":7,"y":3}])
	var cursed: CombatEntity
	for e in m.alive(1):
		if e.curse_death_at > 0:
			cursed = e
	check(cursed != null and cursed.species == "gastly" and cursed.curse_death_at == 8000, "Ghost tier four curses highest buy cost")
	if cursed != null:
		m.time_ms = 8000
		m._tick_synergy(cursed)
		check(cursed.hp == 0, "Timed curse kills at eight seconds")

func _test_determinism() -> void:
	var specs := _typed("FIRE",4)
	var m := fixture(specs,[{"id":"geodude","x":7,"y":3}],21)
	var n := fixture(specs,[{"id":"geodude","x":7,"y":3}],21)
	m.crit_enabled = true
	n.crit_enabled = true
	m.run_until_finished()
	n.run_until_finished()
	check(m.events == n.events and m.result == n.result and m.rng.state == n.rng.state, "Seed reproduces combat including synergy RNG")
	var enabled_no_effect := fixture([{"types":["GRASS"]}],[{"id":"geodude","x":7,"y":3}],17)
	var disabled := fixture([{"types":["GRASS"]}],[{"id":"geodude","x":7,"y":3}],17,false)
	enabled_no_effect.run_until_finished()
	disabled.run_until_finished()
	check(enabled_no_effect.events == disabled.events and enabled_no_effect.result == disabled.result, "Passive types do not change legacy logs")
	var untouched := CombatModel.new(1,false)
	check(not untouched.use_synergies, "Legacy combat defaults to synergy disabled")

func _test_panel() -> void:
	var panel := SynergyPanel.new()
	root.add_child(panel)
	panel.update_counts({"GRASS":5,"HUMAN":1,"WATER":0},config)
	check(panel.rows.size() == 2 and panel.entries.size() == 2, "Panel shows nonzero rows only")
	var gold_indices: Array[int] = []
	for child in panel.rows[0].get_children():
		var threshold := child as Label
		if threshold != null and threshold.has_meta("threshold_index") and threshold.get_theme_color("font_color") == HudStyle.GOLD:
			gold_indices.append(int(threshold.get_meta("threshold_index")))
	check(gold_indices == [SynergyModel.tier_of("GRASS",5,config)], "Exactly reached threshold is gold")
	panel.free()
