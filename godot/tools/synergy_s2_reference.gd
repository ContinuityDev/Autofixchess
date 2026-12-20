extends SceneTree

# Synergy effects S2 reference. Run from the project root after --import:
#   godot --headless --path . --script /absolute/path/to/tools/synergy_s2_reference.gd
# Goldens never print Vector2 / Rect2 / floats with str(): floats use pct() or f2().

var syn: Dictionary = {}
var c: Dictionary = {}
var fails: int = 0
var lines: int = 0

func pct(v: float) -> String:
	return str(roundi(v * 100.0))

func f2(v: float) -> String:
	return "%d.%02d" % [int(floor(absf(v))), roundi((absf(v) - floor(absf(v))) * 100.0)] if v >= 0 else "-" + f2(-v)

func out(s: String) -> void:
	lines += 1
	print(s)

func mk(id: String, x: int, y: int, stars: int = 1) -> UnitData:
	return UnitData.new(id, id, "Common", stars, x, y)

func full_syn() -> Dictionary:
	var s: Dictionary = SynergyModel.load_config()
	RosterData.inject_types(RosterData.load_config(2), s)
	UniqueData.inject_types(UniqueData.load_config(), s)
	EvoData.inject_types(EvoData.load_config(), s)
	SynergyEffectsData.inject_synergy_config(c, s)
	return s

func model(seed: int = 1, enemy: bool = true, s2: bool = true) -> SynergyEffectsCombatModel:
	var m := SynergyEffectsCombatModel.new(seed, false)
	m.use_synergies = true
	m.synergy_config = syn
	m.effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	m.s2_config = c if s2 else {}
	m.s2_enemy_synergies = enemy
	RosterData.inject_species(RosterData.load_config(2), m)
	UniqueData.inject_species(UniqueData.load_config(), m)
	EvoData.inject_species(EvoData.load_config(), m)
	return m

func ent(m, id: String) -> CombatEntity:
	for e in m.entities:
		if e.id == id:
			return e
	return null

func counts_str(d: Dictionary) -> String:
	var keys: Array = d.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		parts.append("%s:%d" % [str(k), int(d[k])])
	return ",".join(parts)

func team_str(m, team: int) -> String:
	var t: Dictionary = m.s2_team.get(team, {})
	return "counts=%s dark=%d fire=%d ghost=%d wild=%d steel=%d" % [counts_str(t.get("counts", {})), int(t.get("dark", 0)), int(t.get("fire", 0)), int(t.get("ghost", 0)), int(t.get("wild", 0)), int(t.get("steel", 0))]

func unit_str(m, id: String) -> String:
	var e: CombatEntity = ent(m, id)
	if e == null:
		return id + " missing"
	var st: Dictionary = m.s2_state.get(id, {})
	return "%s hp=%d/%d atk=%d def=%d spd=%d shield=%d crit=%s/%s ghost=%s wild=%s steel=%s fire4=%s burn=%s" % [id, e.hp, e.max_hp, e.atk, e.def, e.speed, e.shield,
		pct(e.crit_chance_bonus), pct(e.crit_power_bonus), str(st.get("ghost", false)), str(st.get("wild", false)), pct(float(st.get("steel_ratio", 0.0))),
		str(st.get("fire4", false)), str(not e.on_hit_burn.is_empty())]

func _initialize() -> void:
	c = SynergyEffectsData.load_config()
	if c.is_empty():
		print("REFERENCE fails=1 (data/synergy_s2/s2.json missing or invalid)")
		quit(1)
		return
	syn = full_syn()
	_data()
	_counts()
	_dark()
	_ghost()
	_wild()
	_steel()
	_fire4()
	_enemy()
	_fight()
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _data() -> void:
	var restore: Dictionary = c.restore_types
	var keys: Array = restore.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		var ts: Array[String] = []
		for t in restore[k]:
			ts.append(str(t))
		parts.append("%s:%s" % [str(k), "+".join(ts)])
	out("DATA version=%d enemy_synergies=%s restore=%s new_types=%s" % [int(c.version), str(bool(c.enemy_synergies)), ";".join(parts), ",".join(c.new_types.keys())])
	var sp: Dictionary = syn.species_types
	var got: Array[String] = []
	for k in ["spearow", "fearow", "taillow", "swellow", "aron", "absol", "zangoose", "farfetch_d"]:
		var ts: Array[String] = []
		for t in sp.get(k, []):
			ts.append(str(t))
		got.append("%s=%s" % [k, "+".join(ts) if sp.has(k) else "-"])
	out("TYPES " + " ".join(got))
	var steel: Dictionary = syn.types.get("STEEL", {})
	var wild: Dictionary = syn.types.get("WILD", {})
	var st: Array[String] = []
	for v in steel.get("thresholds", []):
		st.append(str(int(v)))
	var wt: Array[String] = []
	for v in wild.get("thresholds", []):
		wt.append(str(int(v)))
	out("NEWTYPES STEEL=%s WILD=%s species_types=%d" % ["/".join(st), "/".join(wt), sp.size()])
	var bad: Dictionary = c.duplicate(true)
	bad.erase("ghost")
	out("VALIDATE ok=%s missing_ghost=%s not_dict=%s" % [str(SynergyEffectsData.validate(c)), str(SynergyEffectsData.validate(bad)), str(SynergyEffectsData.validate([]))])

func _counts() -> void:
	var cases := [
		["charmander", "horsea", "gible"],
		["charmander", "horsea"],
		["charmander", "horsea", "gible", "gyarados"],
		["gible", "gyarados", "horsea", "litwick"],
	]
	for cs in cases:
		var units: Array = []
		var x := 0
		for s in cs:
			units.append(mk(str(s), x, 1))
			x += 1
		var plain: Dictionary = SynergyCounts.compute_counts(units, syn, {}, 0)
		var dragon: Dictionary = SynergyCounts.compute_counts(units, syn, {}, 3)
		var old: Dictionary = ItemCombatModel.compute_counts(units, syn, {})
		out("COUNTS %s plain=%s dragon=%s same_as_item_counts=%s" % ["+".join(cs), counts_str(plain), counts_str(dragon), str(counts_str(plain) == counts_str(old))])
	# bench units do not count; duplicates of one family count once
	var units2: Array = [mk("charmander", 0, 1), mk("charmander#1", 1, 1), mk("horsea", 2, 1), mk("gible", 3, 0)]
	out("COUNTS dup+bench dragon=%s" % counts_str(SynergyCounts.compute_counts(units2, syn, {}, 3)))
	# item grant: a fire stone on horsea adds FIRE after its own types
	var h := mk("horsea", 0, 1)
	h.items.append("fire_stone")
	var units3: Array = [h, mk("charmander", 1, 1), mk("gible", 2, 1)]
	out("COUNTS grant dragon=%s" % counts_str(SynergyCounts.compute_counts(units3, syn, model().effects_config, 3)))

func _dark() -> void:
	for cs in [["larvitar", "duskull"], ["larvitar", "duskull", "absol"], ["larvitar", "duskull", "absol", "litten", "sprigatito"], ["larvitar", "duskull", "absol", "litten", "sprigatito", "umbreon", "mega_tyranitar"]]:
		var units: Array[UnitData] = []
		var x := 0
		for s in cs:
			units.append(mk(str(s), x, 1))
			x += 1
		var m := model()
		m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
		var parts: Array[String] = []
		for e in m.entities:
			if e.team == 0:
				parts.append("%s=%s/%s" % [e.species, pct(e.crit_chance_bonus), pct(e.crit_power_bonus)])
		out("DARK n=%d %s | %s" % [cs.size(), team_str(m, 0), " ".join(parts)])

func _ghost() -> void:
	var units: Array[UnitData] = [mk("gastly", 0, 1), mk("duskull", 1, 1), mk("mimikyu", 2, 1)]
	var m := model()
	m.setup(units, [{"species": "geodude", "x": 0, "y": 1}, {"species": "aron", "x": 2, "y": 1}, {"species": "machop", "x": 4, "y": 1}])
	out("GHOST setup %s | %s %s" % [team_str(m, 0), unit_str(m, "gastly"), unit_str(m, "enemy_0")])
	var first := -1
	var silenced_ticks := 0
	var blocked_casts := 0
	var target_pp_gain_while_silenced := 0
	for k in range(3000):
		m.step(20)
		for e in m.entities:
			if e.team == 1 and m.is_silenced(e):
				silenced_ticks += 1
			if first < 0:
				first = m.time_ms
		if m.finished:
			break
	var silences := 0
	for ev in m.s2_events:
		if str(ev.type) == "silence":
			silences += 1
	out("GHOST fight silences=%d first_at=%d silenced_ticks=%d t=%d result=%s" % [silences, first, silenced_ticks, m.time_ms, m.result])
	# manual: silence blocks casting and PP gain
	m = model()
	units = [mk("gastly", 0, 1), mk("duskull", 1, 1)]
	m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
	var p2: CombatEntity = ent(m, "enemy_0")
	p2.pp = p2.max_pp
	var can_before: bool = m._can_cast(p2)
	m.trigger_silence(p2, ent(m, "gastly"), 2000)
	var can_during: bool = m._can_cast(p2)
	m.time_ms += 2000
	var can_after: bool = m._can_cast(p2)
	out("GHOST manual can_cast before=%s silenced=%s after=%s" % [str(can_before), str(can_during), str(can_after)])

func _wild() -> void:
	for cs in [["spearow"], ["spearow", "taillow"], ["spearow", "taillow", "absol", "zangoose"]]:
		var units: Array[UnitData] = []
		var x := 0
		for s in cs:
			units.append(mk(str(s), x, 1))
			x += 1
		units.append(mk("pikachu", x, 1))
		var m := model()
		m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
		var parts: Array[String] = []
		for e in m.entities:
			if e.team == 0:
				parts.append("%s:atk%d/spd%d" % [e.species, e.atk, e.speed])
		out("WILD n=%d %s | %s" % [cs.size(), team_str(m, 0), " ".join(parts)])
	# Berserk needs tier 4 (9): give extra families WILD in a scratch config copy.
	var saved: Dictionary = syn.duplicate(true)
	for s in ["pikachu", "bulbasaur", "squirtle", "geodude", "abra"]:
		var l: Array = syn.species_types[s]
		l.append("WILD")
	var units4: Array[UnitData] = [mk("spearow", 0, 1), mk("taillow", 1, 1), mk("absol", 2, 1), mk("zangoose", 3, 1), mk("pikachu", 4, 1), mk("bulbasaur", 5, 1), mk("squirtle", 6, 1), mk("geodude", 7, 1), mk("abra", 0, 2)]
	var m4 := model()
	m4.setup(units4, [{"species": "pikachu", "x": 0, "y": 1}])
	var sp: CombatEntity = ent(m4, "spearow")
	var before := "atk%d/spd%d/shield%d" % [sp.atk, sp.speed, sp.shield]
	sp.hp = maxi(1, int(floor(0.25 * sp.max_hp)))
	m4._s2_check_berserk(sp)
	var during := "atk%d/spd%d/shield%d" % [sp.atk, sp.speed, sp.shield]
	var trig := m4.time_ms
	var guard := 0
	while m4.time_ms < trig + 3000 and guard < 400:
		m4.time_ms += 20
		m4._s2_expire_berserk(sp)
		guard += 1
	var after := "atk%d/spd%d/shield%d" % [sp.atk, sp.speed, sp.shield]
	var t_after := m4.time_ms
	var until := int((m4.s2_state.spearow as Dictionary).berserk_until)
	out("BERSERK %s before=%s during=%s after=%s t=%d until=%d finished=%s" % [team_str(m4, 0), before, during, after, t_after, until, str(m4.finished)])
	syn = saved
	# wound on hit: count wounds over a fight
	var units5: Array[UnitData] = [mk("spearow", 0, 1), mk("taillow", 1, 1), mk("absol", 2, 1), mk("zangoose", 3, 1)]
	var wounds := 0
	var fights := 0
	for seed in range(1, 21):
		var m5 := model(seed)
		m5.setup(units5, [{"species": "snorlax", "x": 3, "y": 1}])
		if ent(m5, "enemy_0") == null:
			m5.setup(units5, [{"species": "geodude", "x": 3, "y": 1}, {"species": "pikachu", "x": 5, "y": 1}])
		m5.run_until_finished()
		fights += 1
		for e in m5.entities:
			if e.team == 1 and m5._s2_wounded(e):
				wounds += 1
	out("WOUND fights=%d wounded_enemies_at_end=%d" % [fights, wounds])

func _steel() -> void:
	var saved: Dictionary = syn.duplicate(true)
	(syn.species_types.aron as Array).append("STEEL") if "STEEL" not in syn.species_types.aron else null
	syn.species_types["lairon"] = ["STEEL", "MONSTER", "ROCK"]
	syn.species_types["aggron"] = ["STEEL", "MONSTER", "ROCK"]
	var rc: Dictionary = RosterData.load_config(2)
	for n in [1, 2, 3]:
		var ids := ["aron", "lairon", "aggron"]
		var units: Array[UnitData] = []
		for i in range(n):
			units.append(mk(ids[i], i, 1))
		units.append(mk("pikachu", 4, 1))
		var m := model()
		# make sure the extra steel species have stats: reuse aron
		m.stats["lairon"] = (m.stats.aron as Dictionary).duplicate(true)
		m.stats["aggron"] = (m.stats.aron as Dictionary).duplicate(true)
		m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
		var parts: Array[String] = []
		for e in m.entities:
			parts.append("%s:def%d/steel%s" % [e.id, e.def, pct(float((m.s2_state.get(e.id, {}) as Dictionary).get("steel_ratio", 0.0)))])
		out("STEEL n=%d %s | %s" % [n, team_str(m, 0), " ".join(parts)])
		if n == 2:
			# one basic attack: damage split
			var a: CombatEntity = ent(m, "aron")
			var t: CombatEntity = ent(m, "enemy_0")
			t.dodge = 0.0
			var hp0 := t.hp + t.shield
			m.crit_enabled = false
			a.atk = 40
			m._single_basic_attack(a, t)
			var lost_steel := hp0 - t.hp - t.shield
			var m0 := model()
			m0.stats["lairon"] = (m0.stats.aron as Dictionary).duplicate(true)
			var u0: Array[UnitData] = [mk("aron", 0, 1), mk("lairon", 1, 1), mk("pikachu", 4, 1)]
			m0.s2_config = {}
			m0.setup(u0, [{"species": "pikachu", "x": 0, "y": 1}])
			var a0: CombatEntity = ent(m0, "aron")
			var t0: CombatEntity = ent(m0, "enemy_0")
			var hp1 := t0.hp + t0.shield
			m0.crit_enabled = false
			a0.atk = 40
			m0._single_basic_attack(a0, t0)
			out("STEEL hit atk=%d target_def=%d lost_with_steel=%d lost_without_s2=%d" % [a.atk, t.def, lost_steel, hp1 - t0.hp - t0.shield])
	syn = saved

func _fire4() -> void:
	var units: Array[UnitData] = [mk("charmander", 0, 1), mk("litwick", 1, 1), mk("magby", 2, 1), mk("litten", 3, 1), mk("fuecoco", 4, 1), mk("flareon", 5, 1), mk("horsea", 6, 1), mk("gible", 7, 1)]
	units[6].items.append("fire_stone")
	var m := model()
	m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}, {"species": "geodude", "x": 2, "y": 1}])
	for e in m.entities:
		e.max_hp *= 20
		e.hp = e.max_hp
	out("FIRE4 setup %s" % team_str(m, 0))
	var marks := [9000, 10000, 10200]
	var idx := 0
	while not m.finished and m.time_ms < 11000:
		m.step(20)
		if idx < marks.size() and m.time_ms >= marks[idx]:
			var parts: Array[String] = []
			for e in m.entities:
				parts.append("%s:spd%d/burn%d" % [e.id, e.speed, maxi(0, e.burn_until - m.time_ms)])
			out("FIRE4 t=%d done=%s | %s" % [m.time_ms, str(m.s2_board_burn_done), " ".join(parts)])
			idx += 1
	if idx == 0:
		out("FIRE4 fight ended early t=%d" % m.time_ms)

func _enemy() -> void:
	for enemy_on in [true, false]:
		var units: Array[UnitData] = [mk("pikachu", 0, 1), mk("geodude", 1, 1)]
		var m := model(1, enemy_on)
		m.setup(units, [{"species": "charmander", "x": 0, "y": 1}, {"species": "litwick", "x": 1, "y": 1}, {"species": "larvitar", "x": 2, "y": 1}, {"species": "duskull", "x": 3, "y": 1}, {"species": "absol", "x": 4, "y": 1}, {"species": "gastly", "x": 5, "y": 1}])
		var parts: Array[String] = []
		for e in m.entities:
			parts.append("%s:atk%d/def%d/spd%d/shield%d/crit%s/burn%s" % [e.id, e.atk, e.def, e.speed, e.shield, pct(e.crit_chance_bonus), str(not e.on_hit_burn.is_empty())])
		out("ENEMY on=%s team1 %s | %s" % [str(enemy_on), team_str(m, 1), " ".join(parts)])
	# enemy ghost curse hits the player side
	var units2: Array[UnitData] = [mk("pikachu", 0, 1), mk("geodude", 1, 1)]
	var m2 := model(1, true)
	m2.setup(units2, [{"species": "gastly", "x": 0, "y": 1}, {"species": "duskull", "x": 1, "y": 1}])
	var p: CombatEntity = ent(m2, "pikachu")
	var g: CombatEntity = ent(m2, "geodude")
	out("ENEMY ghost curse pikachu def=%d spdef=%d geodude def=%d spdef=%d" % [p.def, p.spe_def, g.def, g.spe_def])

func _fight() -> void:
	var wins := 0
	var losses := 0
	var draws := 0
	var total_t := 0
	for seed in range(1, 31):
		var units: Array[UnitData] = [mk("spearow", 0, 1), mk("taillow", 1, 1), mk("larvitar", 2, 1), mk("duskull", 3, 1), mk("absol", 4, 1), mk("gastly", 5, 1)]
		var m := model(seed)
		m.setup(units, [{"species": "spearow", "x": 0, "y": 1}, {"species": "taillow", "x": 1, "y": 1}, {"species": "larvitar", "x": 2, "y": 1}, {"species": "duskull", "x": 3, "y": 1}, {"species": "absol", "x": 4, "y": 1}, {"species": "gastly", "x": 5, "y": 1}])
		var r: String = m.run_until_finished()
		if r == "WIN":
			wins += 1
		elif r == "LOSS":
			losses += 1
		else:
			draws += 1
		total_t += m.time_ms
	out("FIGHT mirror seeds=30 win=%d loss=%d draw=%d total_ms=%d" % [wins, losses, draws, total_t])
	wins = 0
	losses = 0
	draws = 0
	total_t = 0
	for seed in range(1, 31):
		var units: Array[UnitData] = [mk("spearow", 0, 1), mk("taillow", 1, 1), mk("larvitar", 2, 1), mk("duskull", 3, 1), mk("absol", 4, 1), mk("gastly", 5, 1)]
		var m := model(seed, false)
		m.setup(units, [{"species": "spearow", "x": 0, "y": 1}, {"species": "taillow", "x": 1, "y": 1}, {"species": "larvitar", "x": 2, "y": 1}, {"species": "duskull", "x": 3, "y": 1}, {"species": "absol", "x": 4, "y": 1}, {"species": "gastly", "x": 5, "y": 1}])
		var r: String = m.run_until_finished()
		if r == "WIN":
			wins += 1
		elif r == "LOSS":
			losses += 1
		else:
			draws += 1
		total_t += m.time_ms
	out("FIGHT mirror enemy_off seeds=30 win=%d loss=%d draw=%d total_ms=%d" % [wins, losses, draws, total_t])
