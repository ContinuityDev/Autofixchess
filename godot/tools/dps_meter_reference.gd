extends SceneTree

# DPS Meter & Combat Log (D2) reference runner. Must produce byte-identical output on Godot 4.3 and 4.7.2.

var cfg: Dictionary = {}
var evo_cfg: Dictionary = {}
var roster12: Dictionary = {}
var w3: Dictionary = {}
var syn: Dictionary = {}
var c2: Dictionary = {}
var c3: Dictionary = {}
var c4: Dictionary = {}
var fails: int = 0

func mk(id: String, x: int, y: int, stars: int = 1) -> UnitData:
	return UnitData.new(id, id, "Common", stars, x, y)

func _initialize() -> void:
	cfg = DpsMeterData.load_config()
	if cfg.is_empty() or not DpsMeterData.validate(cfg):
		print("REFERENCE fails=1 (data/dps_meter/config.json missing or invalid)")
		quit(1)
		return
	evo_cfg = EvolutionData.load_config()
	roster12 = RosterData.load_config(2)
	w3 = RosterWave3Data.load_config()
	RosterData.inject_evolution(roster12, evo_cfg)
	RosterData.inject_evolution(w3, evo_cfg)
	RosterData.inject_caches(roster12)
	RosterData.inject_caches(w3)

	c2 = SynergyEffectsData.load_config()
	c3 = SynergyS3Data.load_config()
	c4 = SynergyS4Data.load_config()
	syn = SynergyModel.load_config()
	RosterData.inject_types(roster12, syn)
	RosterData.inject_types(w3, syn)
	UniqueData.inject_types(UniqueData.load_config(), syn)
	EvoData.inject_types(EvoData.load_config(), syn)
	SynergyEffectsData.inject_synergy_config(c2, syn)
	SynergyS3Data.inject_synergy_config(c3, syn)
	SynergyS4Data.inject_synergy_config(c4, syn)

	_ref_config_and_portraits()
	_ref_basic_fight()
	_ref_s4_fight()
	_ref_layout()

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _ref_config_and_portraits() -> void:
	var tabs: Array = cfg.get("tabs", []) as Array
	var tab_ids: Array[String] = []
	for t in tabs:
		tab_ids.append(str((t as Dictionary).get("id", "")))
	print("D2_CONFIG ver=%d tabs=%s rows=%d/%d max_log=%d" % [
		int(cfg.get("version", 0)), ",".join(tab_ids),
		int(cfg.get("max_rows_ally", 0)), int(cfg.get("max_rows_enemy", 0)),
		int(cfg.get("max_log_entries", 0)),
	])
	var checks: Array = [
		["pikachu", 1], ["pikachu", 2], ["pikachu", 3],
		["beldum", 1], ["beldum", 2], ["beldum", 3],
		["quaxly", 1], ["quaxly", 3],
	]
	for item in checks:
		var sp: String = str(item[0])
		var st: int = int(item[1])
		var dn: String = DpsMeterData.display_name_for(sp, st, evo_cfg)
		var pp: String = DpsMeterData.portrait_path_for(sp, st, evo_cfg)
		var exists: int = 1 if FileAccess.file_exists(pp) else 0
		if exists == 0:
			fails += 1
		print("D2_PORTRAIT sp=%s stars=%d name=%s path=%s exists=%d" % [sp, st, dn, pp, exists])

func _ref_basic_fight() -> void:
	var m := CombatModel.new(42, false)
	m.star_stats = evo_cfg.star_stats
	m.use_synergies = true
	m.synergy_config = syn
	var players: Array[UnitData] = [
		mk("pikachu#1", 1, 2, 1),
		mk("bulbasaur#1", 3, 2, 1),
		mk("charmander#1", 5, 2, 1),
	]
	var enemies: Array = [
		{"species": "geodude", "x": 1, "y": 1, "stars": 1},
		{"species": "squirtle", "x": 3, "y": 1, "stars": 1},
		{"species": "zubat", "x": 5, "y": 1, "stars": 1},
	]
	m.setup(players, enemies)
	var meter := DpsMeterModel.new(cfg)
	meter.begin(m, evo_cfg, "Wild Squad")
	var steps: int = 0
	while not m.finished and steps < 600:
		m.step(50)
		meter.sync(m)
		steps += 1
	var snap: Dictionary = meter.snapshot()
	print("D2_BASIC result=%s t=%d ally_dmg=%d enemy_dmg=%d ally_hs=%d enemy_hs=%d units=%d logs=%d" % [
		str(snap["result"]), int(snap["elapsed_ms"]),
		int(snap["ally_damage"]), int(snap["enemy_damage"]),
		int(snap["ally_heal_shield"]), int(snap["enemy_heal_shield"]),
		int(snap["unit_count"]), int(snap["total_log_count"]),
	])
	var ally_rows: Array[Dictionary] = meter.sorted_rows(0, DpsMeterData.TAB_DAMAGE, 6)
	for r in ally_rows:
		print("D2_BASIC_ALLY id=%s name=%s phys=%d spec=%d true=%d tot=%d heal=%d sh=%d taken=%d kills=%d" % [
			str(r["id"]), str(r["display_name"]),
			int(r["physical"]), int(r["special"]), int(r["true_damage"]), int(r["damage_total"]),
			int(r["heal"]), int(r["shield"]), int(r["damage_taken"]), int(r["kills"]),
		])

func _ref_s4_fight() -> void:
	var m := SynergyS4CombatModel.new(77, false)
	m.star_stats = evo_cfg.star_stats
	m.use_synergies = true
	m.synergy_config = syn
	m.s2_config = c2
	m.s3_config = c3
	m.s4_config = c4
	RosterData.inject_species(roster12, m)
	RosterData.inject_species(w3, m)
	var u_beldum: UnitData = mk("beldum#1", 4, 2, 1)
	u_beldum.items = ["silk_scarf"]
	var players: Array[UnitData] = [
		mk("weedle#1", 1, 2, 1),
		mk("spinarak#1", 2, 2, 1),
		u_beldum,
		mk("magnemite#1", 5, 2, 1),
		mk("quaxly#1", 3, 1, 1),
		mk("squirtle#1", 6, 1, 1),
	]
	var enemies: Array = [
		{"species": "geodude", "x": 1, "y": 1, "stars": 1},
		{"species": "charmander", "x": 3, "y": 1, "stars": 1},
		{"species": "squirtle", "x": 5, "y": 1, "stars": 1},
		{"species": "pikachu", "x": 4, "y": 2, "stars": 1},
	]
	m.setup(players, enemies)
	var meter := DpsMeterModel.new(cfg)
	meter.begin(m, evo_cfg, "Rival Team")
	var steps: int = 0
	while not m.finished and steps < 600:
		m.step(50)
		meter.sync(m)
		steps += 1
	var snap: Dictionary = meter.snapshot()
	var syn_logs: int = 0
	var cast_logs: int = 0
	var death_logs: int = 0
	var shield_logs: int = 0
	for le in meter.log_entries:
		var k: String = str(le.get("kind", ""))
		if k == "synergy":
			syn_logs += 1
		elif k == "cast":
			cast_logs += 1
		elif k == "death":
			death_logs += 1
		elif k == "shield":
			shield_logs += 1
	print("D2_S4 result=%s t=%d ally_dmg=%d enemy_dmg=%d ally_hs=%d enemy_hs=%d units=%d logs=%d syn=%d cast=%d ko=%d sh=%d" % [
		str(snap["result"]), int(snap["elapsed_ms"]),
		int(snap["ally_damage"]), int(snap["enemy_damage"]),
		int(snap["ally_heal_shield"]), int(snap["enemy_heal_shield"]),
		int(snap["unit_count"]), int(snap["total_log_count"]),
		syn_logs, cast_logs, death_logs, shield_logs,
	])
	var top_ally: Array[Dictionary] = meter.sorted_rows(0, DpsMeterData.TAB_DAMAGE, 3)
	for r in top_ally:
		print("D2_S4_TOP id=%s name=%s phys=%d spec=%d true=%d tot=%d heal=%d sh=%d kills=%d" % [
			str(r["id"]), str(r["display_name"]),
			int(r["physical"]), int(r["special"]), int(r["true_damage"]), int(r["damage_total"]),
			int(r["heal"]), int(r["shield"]), int(r["kills"]),
		])

func _ref_layout() -> void:
	var t: Rect2 = DpsMeterLayout.TOGGLE
	var p: Rect2 = DpsMeterLayout.PANEL
	var board_rect: Rect2 = Rect2(624, 136, 768, 672)
	var player_col: Rect2 = Rect2(HudLayout.PLAYER_X, 0, HudLayout.PLAYER_SIZE.x, 1080)
	var blocked: Array[Rect2] = [
		board_rect,
		HudLayout.SHOP,
		HudLayout.SYNERGIES,
		HudLayout.LEFT_RAIL,
		HudLayout.STAGE,
		HudLayout.TIMER,
		HudLayout.ORB,
		HudLayout.TEAM,
		HudLayout.LIFE,
		HudLayout.GOLD,
		WeatherLayout.BADGE,
		player_col,
	]
	var overlaps: int = 0
	for b in blocked:
		if t.intersects(b) or p.intersects(b):
			overlaps += 1
	if t.intersects(p):
		overlaps += 1
	if overlaps > 0:
		fails += 1
	print("D2_LAYOUT toggle=%d,%d,%d,%d panel=%d,%d,%d,%d overlaps=%d" % [
		int(t.position.x), int(t.position.y), int(t.size.x), int(t.size.y),
		int(p.position.x), int(p.position.y), int(p.size.x), int(p.size.y),
		overlaps,
	])
