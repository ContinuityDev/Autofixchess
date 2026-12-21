extends SceneTree

# Synergy effects S4 reference. Run from the project root after --import:
#   godot --headless --path . --script res://tools/synergy_s4_reference.gd
# Goldens never print Vector2 / Rect2 / floats with str().

var syn: Dictionary = {}
var c2: Dictionary = {}
var c3: Dictionary = {}
var c4: Dictionary = {}
var roster_cfg: Dictionary = {}
var unique_cfg: Dictionary = {}
var evo_cfg: Dictionary = {}
var fails: int = 0

func mk(id: String, x: int, y: int, stars: int = 1, items: Array = []) -> UnitData:
	var u := UnitData.new(id, id, "Common", stars, x, y)
	for it in items:
		u.items.append(str(it))
	return u

func full_syn() -> Dictionary:
	var s: Dictionary = SynergyModel.load_config()
	RosterData.inject_types(roster_cfg, s)
	UniqueData.inject_types(unique_cfg, s)
	EvoData.inject_types(evo_cfg, s)
	SynergyEffectsData.inject_synergy_config(c2, s)
	SynergyS3Data.inject_synergy_config(c3, s)
	SynergyS4Data.inject_synergy_config(c4, s)
	return s

func scratch(extra: Dictionary) -> Dictionary:
	var s: Dictionary = syn.duplicate(true)
	var types: Dictionary = s.species_types
	for sid in extra:
		if not types.has(sid):
			types[sid] = []
		var list: Array = types[sid]
		if extra[sid] is Array:
			for t in extra[sid]:
				if str(t) not in list:
					list.append(str(t))
		else:
			if str(extra[sid]) not in list:
				list.append(str(extra[sid]))
	return s

func model(seed_val: int = 1, enemy: bool = true, custom_syn: Dictionary = {}) -> SynergyS4CombatModel:
	var m := SynergyS4CombatModel.new(seed_val, false)
	m.use_synergies = true
	m.synergy_config = syn if custom_syn.is_empty() else custom_syn
	m.effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	m.berries_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json"))
	m.s2_config = c2
	m.s2_enemy_synergies = enemy
	m.s3_config = c3
	m.s4_config = c4
	RosterData.inject_species(roster_cfg, m)
	UniqueData.inject_species(unique_cfg, m)
	EvoData.inject_species(evo_cfg, m)
	return m

func _initialize() -> void:
	roster_cfg = RosterData.load_config(2)
	unique_cfg = UniqueData.load_config()
	evo_cfg = EvoData.load_config()
	c2 = SynergyEffectsData.load_config()
	c3 = SynergyS3Data.load_config()
	c4 = SynergyS4Data.load_config()
	if c4.is_empty() or c3.is_empty() or c2.is_empty():
		print("REFERENCE fails=1 (data/synergy_s4/s4.json missing or invalid)")
		quit(1)
		return
	syn = full_syn()

	_ref_bug_clones()
	_ref_bug_nest()
	_ref_flying_tiers()
	_ref_flying_cc_and_true()
	_ref_aquatic_status_reduction()
	_ref_aquatic_tidal_waves()
	_ref_enemy_s4_and_bots_v2()

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _ref_bug_clones() -> void:
	var bug_pool: Array[String] = ["caterpie", "sewaddle", "trapinch", "scyther", "heracross", "bulbasaur", "charmander", "squirtle"]
	var extra_syn: Dictionary = scratch({"bulbasaur": "BUG", "charmander": "BUG", "squirtle": "BUG"})
	for tier in [1, 2, 3, 4]:
		var need: int = int(tier) * 2
		var p_units: Array[UnitData] = []
		for i in range(need):
			var sp: String = bug_pool[i]
			p_units.append(mk(sp, i % 4, 1 + int(i / 4), 1 + (i % 2), ["pokeball"] if i == 0 else []))
		var e_defs: Array = [{"species": "geodude", "x": 4, "y": 1}]
		var m := model(100 + int(tier), false, extra_syn)
		m.setup(p_units, e_defs)
		var clones: Array[String] = []
		var total_t0 := 0
		var counts_true := 0
		for e in m.entities:
			if e.team == 0:
				total_t0 += 1
				if e.counts:
					counts_true += 1
				if m.s4_state.has(e.id) and bool(m.s4_state[e.id].get("is_clone", false)):
					var has_item := 1 if (m.held.has(e.id) and not m.held[e.id].is_empty()) else 0
					clones.append("%s@%d,%d:c=%d:it=%d" % [e.species, e.x, e.y, 1 if e.counts else 0, has_item])
		print("BUG_CLONES t=%d total_t0=%d counts_true=%d clones=%d [%s]" % [
			int(tier), total_t0, counts_true, clones.size(), ",".join(clones)
		])

func _ref_bug_nest() -> void:
	var bm := BoardModel.new()
	bm.add_unit(mk("scyther", 0, 1, 1))
	bm.add_unit(mk("caterpie", 1, 1, 1))
	bm.add_unit(mk("heracross", 2, 1, 1))
	var no_merge: Array[String] = BotsV2Data.no_merge_species(evo_cfg, unique_cfg)
	var below: Dictionary = SynergyS4Data.bug_nest_spawn(c4, bm, syn, no_merge, 6)
	var at_t4: Dictionary = SynergyS4Data.bug_nest_spawn(c4, bm, syn, no_merge, 8)
	var bench_list: Array[String] = []
	for x in range(8):
		var cell_u: UnitData = bm.get_unit_at(x, 0)
		if cell_u != null:
			bench_list.append("%s@%d,0" % [cell_u.id.split("#")[0], x])
	print("BUG_NEST below=%d spawned=%s@%d,%d bench=[%s]" % [
		0 if below.is_empty() else 1,
		str(at_t4.get("species", "none")),
		int(at_t4.get("x", -1)),
		int(at_t4.get("y", -1)),
		",".join(bench_list),
	])

func _ref_flying_tiers() -> void:
	var fly_pool: Array[String] = ["zubat", "spearow", "taillow", "scyther", "aerodactyl", "farfetch_d", "caterpie", "geodude"]
	var extra_fly: Dictionary = scratch({"caterpie": "FLYING", "geodude": "FLYING"})

	# Tier 1: <20% threshold, 1 protection, dodges non-true damage
	var m1 := model(201, false, extra_fly)
	var p1: Array[UnitData] = [mk("zubat", 3, 3, 1), mk("spearow", 0, 1, 1)]
	m1.setup(p1, [{"species": "geodude", "x": 3, "y": 3}])
	var z1: CombatEntity = m1.entities[0]
	var r1: CombatEntity = m1.entities[2]
	z1.max_hp = 100
	z1.hp = 100
	z1.def = 0
	m1.events.clear()
	m1._synergy_damage(r1, z1, 70, false, false) # leaves 30/100 = 30% >= 20%
	var hp_after_70: int = z1.hp
	var moved_70 := 0
	for ev in m1.events:
		if str(ev.get("type", "")) == "move":
			moved_70 += 1
	m1.events.clear()
	m1._synergy_damage(r1, z1, 20, false, false) # would leave 10/100 = 10% < 20% -> fly away & dodge
	var hp_after_fly: int = z1.hp
	var cell_after_fly := "%d,%d" % [z1.x, z1.y]
	var moved_fly := 0
	for ev in m1.events:
		if str(ev.get("type", "")) == "move":
			moved_fly += 1
	var prot_left := int(m1.s4_state[z1.id].get("flying_prot", -1))
	m1._synergy_damage(r1, z1, 15, false, false) # 0 prot left -> takes damage
	print("FLY_T1 hp70=%d mv70=%d hp_fly=%d cell=%s mv_fly=%d prot=%d hp_after=%d" % [
		hp_after_70, moved_70, hp_after_fly, cell_after_fly, moved_fly, prot_left, z1.hp
	])

	# Tier 2: 2000ms dodge window after fly-away
	var m2 := model(202, false, extra_fly)
	var p2: Array[UnitData] = [mk("zubat", 3, 3, 1), mk("spearow", 0, 1, 1), mk("taillow", 1, 1, 1), mk("scyther", 2, 1, 1)]
	m2.setup(p2, [{"species": "geodude", "x": 3, "y": 3}])
	var z2: CombatEntity = m2.entities[0]
	var r2: CombatEntity = m2.entities[4]
	z2.max_hp = 100
	z2.hp = 100
	z2.def = 0
	r2.atk = 20
	m2._synergy_damage(r2, z2, 85, false, false) # triggers fly away at t=0, dodge until 2000ms
	var dodge_until := int(m2.s4_state[z2.id].get("dodge_until", -1))
	var hp_pre: int = z2.hp
	m2._single_basic_attack(r2, z2) # should miss due to flyaway dodge
	var hp_dodge: int = z2.hp
	m2.time_ms = 2100
	m2._single_basic_attack(r2, z2) # after dodge window -> hits
	print("FLY_T2 dodge_until=%d hp_pre=%d hp_dodge=%d hp_post=%d" % [dodge_until, hp_pre, hp_dodge, z2.hp])

	# Tier 3: 2 protections (<50% then <20%)
	var m3 := model(203, false, extra_fly)
	var p3: Array[UnitData] = []
	for i in range(6):
		p3.append(mk(fly_pool[i], 3 if i == 0 else i - 1, 3 if i == 0 else 1, 1))
	m3.setup(p3, [{"species": "geodude", "x": 3, "y": 3}])
	var z3: CombatEntity = m3.entities[0]
	var r3: CombatEntity = m3.entities[6]
	z3.max_hp = 100
	z3.hp = 100
	z3.def = 0
	var p_init := int(m3.s4_state[z3.id].get("flying_prot", -1))
	m3._synergy_damage(r3, z3, 55, false, false) # 45% < 50% -> prot 2->1
	var p_mid := int(m3.s4_state[z3.id].get("flying_prot", -1))
	m3.time_ms = 3000
	m3._synergy_damage(r3, z3, 85, false, false) # 15% < 20% -> prot 1->0
	var p_end := int(m3.s4_state[z3.id].get("flying_prot", -1))
	print("FLY_T3 prot_init=%d prot_mid=%d prot_end=%d hp=%d" % [p_init, p_mid, p_end, z3.hp])

	# Tier 4: Skydive airborne 1000ms + 200% ATK physical landing
	var m4 := model(204, false, extra_fly)
	var p4: Array[UnitData] = []
	for i in range(8):
		p4.append(mk(fly_pool[i], 3 if i == 0 else i - 1, 3 if i == 0 else 1, 1))
	m4.setup(p4, [{"species": "geodude", "x": 3, "y": 3}])
	var z4: CombatEntity = m4.entities[0]
	var e4: CombatEntity = m4.entities[8]
	z4.max_hp = 100
	z4.hp = 100
	z4.atk = 30
	z4.def = 0
	e4.max_hp = 500
	e4.hp = 500
	e4.def = 0
	m4._synergy_damage(e4, z4, 55, false, false) # triggers Skydive at t=0
	var air := 1 if m4.is_skydiving(z4) else 0
	var land_at := int(m4.s4_state[z4.id].get("skydive_until", -1))
	var hp_e_before: int = e4.hp
	m4.events.clear()
	m4.time_ms = land_at
	m4._update(z4)
	var air_post := 1 if m4.is_skydiving(z4) else 0
	var land_dmg: int = hp_e_before - e4.hp
	var atk_ev := 0
	for ev in m4.events:
		if str(ev.get("type", "")) == "attack":
			atk_ev += 1
	print("FLY_T4 air=%d land_at=%d air_post=%d land_dmg=%d atk_ev=%d" % [air, land_at, air_post, land_dmg, atk_ev])

func _ref_flying_cc_and_true() -> void:
	# True damage triggers fly-away without dodging damage
	var m := model(205, false)
	m.setup([mk("zubat", 3, 3, 1), mk("spearow", 0, 1, 1)], [{"species": "geodude", "x": 3, "y": 3}])
	var z: CombatEntity = m.entities[0]
	var r: CombatEntity = m.entities[2]
	z.max_hp = 100
	z.hp = 100
	m._synergy_damage(r, z, 85, false, true)
	var true_hp: int = z.hp
	var true_prot := int(m.s4_state[z.id].get("flying_prot", -1))

	# Paralyzed FLYING unit cannot fly away
	var m2 := model(206, false)
	m2.setup([mk("zubat", 3, 3, 1), mk("spearow", 0, 1, 1)], [{"species": "geodude", "x": 3, "y": 3}])
	var z2: CombatEntity = m2.entities[0]
	var r2: CombatEntity = m2.entities[2]
	z2.max_hp = 100
	z2.hp = 100
	z2.def = 0
	z2.paralysis = 2000
	m2._synergy_damage(r2, z2, 85, false, false)
	print("FLY_EDGE true_hp=%d true_prot=%d para_hp=%d para_prot=%d" % [
		true_hp, true_prot, z2.hp, int(m2.s4_state[z2.id].get("flying_prot", -1))
	])

func _ref_aquatic_status_reduction() -> void:
	var sp_pool: Array[String] = ["squirtle", "magikarp", "bulbasaur", "charmander", "caterpie", "geodude", "machop", "aron"]
	var extra_map: Dictionary = {}
	for sp in sp_pool:
		extra_map[sp] = "AQUATIC"
	var aq_syn: Dictionary = scratch(extra_map)
	var out: Array[String] = []
	for tier in [1, 2, 3, 4]:
		var p_units: Array[UnitData] = []
		for i in range(int(tier) * 2):
			p_units.append(mk(sp_pool[i], i % 4, 1 + int(i / 4), 1))
		var m := model(300 + int(tier), false, aq_syn)
		m.setup(p_units, [{"species": "geodude", "x": 4, "y": 1}])
		var aq: CombatEntity = m.entities[0]
		var src: CombatEntity = m.entities[int(tier) * 2]
		m.trigger_silence(aq, src, 2000)
		m.trigger_flinch(aq, src, 1000)
		m.trigger_freeze(aq, src, 2000)
		var st: Dictionary = m.s3_state.get(aq.id, {})
		out.append("t%d:%d/%d/%d" % [
			int(tier),
			int(m.s2_state.get(aq.id, {}).get("silence_until", 0)),
			int(st.get("flinch_until", 0)),
			int(st.get("freeze_left", 0)),
		])
	print("AQUATIC_STATUS %s" % " ".join(out))

func _ref_aquatic_tidal_waves() -> void:
	var sp_pool: Array[String] = ["squirtle", "magikarp", "bulbasaur", "charmander", "caterpie", "geodude", "machop", "aron"]
	var extra_map: Dictionary = {}
	for sp in sp_pool:
		extra_map[sp] = "AQUATIC"
	var aq_syn: Dictionary = scratch(extra_map)
	for tier in [1, 2, 3, 4]:
		var p_units: Array[UnitData] = []
		for i in range(int(tier) * 2):
			p_units.append(mk(sp_pool[i], i % 4, 1 + int(i / 4), 1))
		var m := model(400 + int(tier), false, aq_syn)
		m.setup(p_units, [{"species": "geodude", "x": 2, "y": 3}, {"species": "geodude", "x": 5, "y": 2}])
		var aq0: CombatEntity = m.entities[0]
		var e0: CombatEntity = m.entities[int(tier) * 2]
		aq0.max_hp = 200
		aq0.hp = 100
		m.s2_state[aq0.id]["silence_until"] = 12000
		aq0.burn_until = 12000
		e0.max_hp = 400
		e0.hp = 400
		e0.pp = 10
		var snaps: Array[String] = []
		for target_ms in [7000, 14000, 21000]:
			m.events.clear()
			m.time_ms = int(target_ms)
			if m.s4_wave_next_ms > 0 and m.time_ms >= m.s4_wave_next_ms:
				m.s4_wave_counter += 1
				m._s4_handle_tidal_wave(0)
				var aq_cfg: Dictionary = c4.get("aquatic", {})
				var repeat_tier := int(aq_cfg.get("repeat_wave_tier", 4))
				var second_tier := int(aq_cfg.get("second_wave_tier", 3))
				if int(tier) >= repeat_tier or (m.s4_wave_counter < 2 and int(tier) >= second_tier):
					m.s4_wave_next_ms += int(aq_cfg.get("wave_interval_ms", 7000))
				else:
					m.s4_wave_next_ms = 0
			var mv := 0
			for ev in m.events:
				if str(ev.get("type", "")) == "move":
					mv += 1
			snaps.append("%ds:aq_hp=%d,sil=%d,brn=%d,e0_hp=%d,e0_pp=%d,e0_y=%d,mv=%d" % [
				int(int(target_ms) / 1000), aq0.hp,
				int(m.s2_state[aq0.id].get("silence_until", 0)), aq0.burn_until,
				e0.hp, e0.pp, e0.y, mv
			])
		print("AQUATIC_WAVE t=%d waves=%d %s" % [int(tier), m.s4_wave_counter, " | ".join(snaps)])

func _ref_enemy_s4_and_bots_v2() -> void:
	# Enemy BUG tier 1 + AQUATIC tier 1 when s2_enemy_synergies = true
	var both_syn: Dictionary = scratch({"caterpie": ["BUG", "AQUATIC"], "sewaddle": ["BUG", "AQUATIC"]})
	var m := model(501, true, both_syn)
	m.setup(
		[mk("geodude", 3, 3, 1)],
		[{"species": "caterpie", "x": 1, "y": 1}, {"species": "sewaddle", "x": 2, "y": 1}]
	)
	var e_clones := 0
	for e in m.entities:
		if e.team == 1 and m.s4_state.has(e.id) and bool(m.s4_state[e.id].get("is_clone", false)):
			e_clones += 1
	var p0: CombatEntity = m.entities[0]
	p0.max_hp = 400
	p0.hp = 400
	var y_before: int = p0.y
	m.time_ms = 7000
	m.s4_wave_counter = 1
	m._s4_handle_tidal_wave(1)
	print("ENEMY_S4 e_clones=%d p0_hp=%d p0_y=%d->%d" % [e_clones, p0.hp, y_before, p0.y])

	# BotsV2LobbyModel upgraded to S4LobbyModel
	var bots_cfg: Dictionary = BotsV2Data.load_bots(BotsV2Data.PATH, roster_cfg, unique_cfg,
		JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json")), evo_cfg)
	var lobby_cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lobby.json"))
	var old_lobby := BotsV2LobbyModel.new(9001, lobby_cfg, bots_cfg, evo_cfg)
	old_lobby.sim_synergy_config = syn
	old_lobby.sim_s2_config = c2
	old_lobby.sim_item_effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	old_lobby.sim_berries_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json"))
	old_lobby.sim_s3_config = c3
	old_lobby.sim_roster_config = roster_cfg
	old_lobby.sim_unique_config = unique_cfg
	var s4_lobby: SynergyS4CombatModel.S4LobbyModel = SynergyS4CombatModel.upgrade_lobby(old_lobby, c4)
	var sim_m: CombatModel = s4_lobby.create_sim_model(777)
	var is_s4 := 1 if (sim_m is SynergyS4CombatModel) else 0
	var ids: Array[String] = []
	for p in s4_lobby.players:
		if not bool(p.get("is_self", false)):
			ids.append(str(p.get("id", "")))
	s4_lobby.advance_stage(5)
	var res: Dictionary = s4_lobby.simulate_matchup(ids[0], ids[1], 1)
	print("BOTS_S4 is_s4=%d result=%s blue=%d red=%d" % [
		is_s4, str(res.get("result", "")), int(res.get("blue_survivors", -1)), int(res.get("red_survivors", -1))
	])
