extends SceneTree

# Roster Wave 3 (C1) reference runner. Must produce byte-identical output on Godot 4.3 and 4.7.2.

var w3: Dictionary = {}
var roster12: Dictionary = {}
var syn: Dictionary = {}
var evo_cfg: Dictionary = {}
var c2: Dictionary = {}
var c3: Dictionary = {}
var c4: Dictionary = {}
var fails: int = 0

func mk(id: String, x: int, y: int, stars: int = 1) -> UnitData:
	return UnitData.new(id, id, "Common", stars, x, y)

func _initialize() -> void:
	w3 = RosterWave3Data.load_config()
	if w3.is_empty() or not RosterWave3Data.validate(w3):
		print("REFERENCE fails=1 (data/roster_wave3/wave3.json missing or invalid)")
		quit(1)
		return
	roster12 = RosterData.load_config(2)
	evo_cfg = EvolutionData.load_config()
	RosterData.inject_evolution(roster12, evo_cfg)
	RosterData.inject_evolution(w3, evo_cfg)
	RosterData.inject_caches(roster12)
	RosterData.inject_caches(w3)

	c2 = SynergyEffectsData.load_config()
	c3 = SynergyS3Data.load_config()
	c4 = SynergyS4Data.load_config()
	syn = SynergyModel.load_config()
	RosterData.inject_types(roster12, syn)
	UniqueData.inject_types(UniqueData.load_config(), syn)
	EvoData.inject_types(EvoData.load_config(), syn)
	SynergyEffectsData.inject_synergy_config(c2, syn)
	SynergyS3Data.inject_synergy_config(c3, syn)
	SynergyS4Data.inject_synergy_config(c4, syn)
	RosterData.inject_types(w3, syn)

	_ref_summary_and_species()
	_ref_anim8_coverage()
	_ref_synergies()
	_ref_pichu_portrait()

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _ref_summary_and_species() -> void:
	var forms: Array[String] = RosterWave3Data.unique_forms(w3)
	var tiers: Dictionary = {"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Ultra": 0}
	for raw_id in w3.order:
		var sid: String = str(raw_id)
		var t: String = str((w3.species[sid] as Dictionary).tier)
		tiers[t] = int(tiers.get(t, 0)) + 1
	print("W3_SUMMARY families=%d forms=%d C=%d U=%d R=%d E=%d Ul=%d" % [
		(w3.order as Array).size(), forms.size(),
		int(tiers["Common"]), int(tiers["Uncommon"]), int(tiers["Rare"]), int(tiers["Epic"]), int(tiers["Ultra"])
	])
	for raw_id in w3.order:
		var sid: String = str(raw_id)
		var sp: Dictionary = w3.species[sid]
		var cb: Dictionary = sp.combat
		var ab: Dictionary = cb.ability
		var m := CombatModel.new(1, false)
		m.star_stats = evo_cfg.star_stats
		RosterData.inject_species(w3, m)
		m.setup([mk(sid + "#1", 1, 2, 1), mk(sid + "#2", 2, 2, 2), mk(sid + "#3", 3, 2, 3)], [{"species": "geodude", "x": 4, "y": 1}])
		var e1: CombatEntity = m.entities[0]
		var e2: CombatEntity = m.entities[1]
		var e3: CombatEntity = m.entities[2]
		var t_arr: Array[String] = []
		for tp in sp.types:
			t_arr.append(str(tp))
		var f_arr: Array[String] = []
		for fm in sp.forms:
			f_arr.append(str(fm))
		print("W3_SPECIES %s tier=%s types=%s forms=%s hp=%d/%d/%d atk=%d/%d/%d rng=%d spd=%d ab=%s" % [
			sid, str(sp.tier), ",".join(t_arr), ",".join(f_arr),
			e1.max_hp, e2.max_hp, e3.max_hp, e1.atk, e2.atk, e3.atk,
			e1.range, e1.speed, str(ab.name)
		])

func _ref_anim8_coverage() -> void:
	var forms: Array[String] = RosterWave3Data.unique_forms(w3)
	var checked := 0
	var ok_tex := 0
	for fm in forms:
		var a8_path: String = "res://assets/pokemon/anim8/%s/anim8.json" % fm
		var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a8_path))
		for clip in RosterWave3Data.CLIPS:
			for dn in RosterWave3Data.DIRS:
				checked += 1
				var n: int = int((meta[clip][dn] as Dictionary).get("frames", 0))
				var tex_path: String = "res://assets/pokemon/anim8/%s/%s_%s_0.png" % [fm, clip, dn]
				if n > 0 and FileAccess.file_exists(tex_path):
					ok_tex += 1
	print("W3_ANIM8 forms=%d checked=%d ok=%d" % [forms.size(), checked, ok_tex])

func _make_s4(seed_val: int, custom_syn: Dictionary = {}) -> SynergyS4CombatModel:
	var m := SynergyS4CombatModel.new(seed_val, false)
	m.use_synergies = true
	m.synergy_config = syn if custom_syn.is_empty() else custom_syn
	m.effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	m.berries_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json"))
	m.star_stats = evo_cfg.star_stats
	m.s2_config = c2
	m.s2_enemy_synergies = true
	m.s3_config = c3
	m.s4_config = c4
	RosterData.inject_species(roster12, m)
	RosterData.inject_species(w3, m)
	return m

func _ref_synergies() -> void:
	# 1. BUG S4 with wave 3 weedle + spinarak
	var mb := _make_s4(701)
	mb.setup([mk("weedle#0", 2, 2, 1), mk("spinarak#1", 3, 2, 1)], [{"species": "geodude", "x": 4, "y": 1}])
	var clones := 0
	for e in mb.entities:
		if e.team == 0 and mb.s4_state.has(e.id) and bool(mb.s4_state[e.id].get("is_clone", false)):
			clones += 1
	print("W3_SYN_BUG t0=%d clones=%d" % [mb.entities.filter(func(x): return x.team == 0).size(), clones])

	# 2. STEEL (beldum + magnemite) & WILD (spinarak + darumaka + phanpy + rockruff)
	var counts_st: Dictionary = SynergyModel.compute_counts([mk("beldum#0", 0, 1), mk("magnemite#1", 1, 1)], syn)
	var counts_wi: Dictionary = SynergyModel.compute_counts([mk("spinarak#0", 0, 1), mk("darumaka#1", 1, 1), mk("phanpy#2", 2, 1), mk("rockruff#3", 3, 1)], syn)
	var counts_aq: Dictionary = SynergyModel.compute_counts([mk("quaxly#0", 0, 1)], syn)
	print("W3_SYN_COUNTS steel=%d wild=%d aquatic_quaxly=%d" % [
		int(counts_st.get("STEEL", 0)), int(counts_wi.get("WILD", 0)), int(counts_aq.get("AQUATIC", 0))
	])

	# 3. AQUATIC S4 tidal wave with quaxly + scratch squirtle AQUATIC
	var aq_syn: Dictionary = syn.duplicate(true)
	var stypes: Dictionary = aq_syn.species_types
	if not (stypes["squirtle"] as Array).has("AQUATIC"):
		(stypes["squirtle"] as Array).append("AQUATIC")
	var ma := _make_s4(702, aq_syn)
	ma.setup([mk("quaxly#0", 2, 2, 1), mk("squirtle#1", 3, 2, 1)], [{"species": "geodude", "x": 2, "y": 3}])
	var q: CombatEntity = ma.entities[0]
	var g: CombatEntity = ma.entities[2]
	q.max_hp = 200
	q.hp = 100
	g.max_hp = 400
	g.hp = 400
	var gy_pre: int = g.y
	ma.time_ms = 7000
	ma.s4_wave_counter = 1
	ma._s4_handle_tidal_wave(0)
	print("W3_SYN_AQUATIC q_hp=%d g_hp=%d g_y=%d->%d" % [q.hp, g.hp, gy_pre, g.y])

func _ref_pichu_portrait() -> void:
	var p1: String = RosterWave3Data.portrait_path_for("pikachu", 1, evo_cfg)
	var p2: String = RosterWave3Data.portrait_path_for("pikachu", 2, evo_cfg)
	var p3: String = RosterWave3Data.portrait_path_for("pikachu", 3, evo_cfg)
	var q1: String = RosterWave3Data.portrait_path_for("quaxly", 1, evo_cfg)
	print("W3_PORTRAITS p1=%s p2=%s p3=%s q1=%s" % [p1, p2, p3, q1])
