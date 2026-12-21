extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D5 (After-Game Screen & Local Match History).
var fails: int = 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _rect_str(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [int(round(r.position.x)), int(round(r.position.y)), int(round(r.size.x)), int(round(r.size.y))]

func _initialize() -> void:
	var cfg: Dictionary = AfterGameData.load_config()
	var evo: Dictionary = EvolutionData.load_config()
	_check(not cfg.is_empty() and AfterGameData.validate(cfg), "config valid")
	_check(not evo.is_empty(), "evo loaded")

	var tabs: Array = cfg.get("tabs", []) as Array
	var tab_ids: PackedStringArray = []
	for t in tabs:
		tab_ids.append(str((t as Dictionary).get("id", "")))
	var bg: String = str(cfg.get("background_path", ""))
	print("D5_CONFIG ver=%d max_hist=%d max_team=%d top=%d tabs=%s bg=%s exists=%d no_town=%d" % [
		int(cfg.get("version", 0)),
		int(cfg.get("max_history", 0)),
		int(cfg.get("max_team_portraits", 0)),
		int(cfg.get("top_cut", 0)),
		",".join(tab_ids),
		bg,
		1 if ResourceLoader.exists(bg) else 0,
		0 if bg.to_lower().contains("town") else 1
	])

	# Deterministic 8-player standings test (1 alive winner + 7 eliminated across stages).
	var players: Array = [
		{"id": "self", "name": "Trainer", "species": "pikachu", "is_self": true, "alive": true, "life": 42, "level": 8, "rank": 1, "wins": 9, "losses": 2, "draws": 0, "eliminated_stage": 0},
		{"id": "bot_a", "name": "Gengar", "species": "gastly", "is_self": false, "alive": false, "life": 0, "level": 8, "rank": 2, "wins": 8, "losses": 3, "draws": 0, "eliminated_stage": 11},
		{"id": "bot_b", "name": "Alakazam", "species": "abra", "is_self": false, "alive": false, "life": 0, "level": 7, "rank": 3, "wins": 7, "losses": 4, "draws": 0, "eliminated_stage": 10},
		{"id": "bot_c", "name": "Blastoise", "species": "squirtle", "is_self": false, "alive": false, "life": 0, "level": 7, "rank": 4, "wins": 6, "losses": 4, "draws": 0, "eliminated_stage": 10},
		{"id": "bot_d", "name": "Venusaur", "species": "bulbasaur", "is_self": false, "alive": false, "life": 0, "level": 6, "rank": 5, "wins": 5, "losses": 4, "draws": 0, "eliminated_stage": 9},
		{"id": "bot_e", "name": "Charizard", "species": "charmander", "is_self": false, "alive": false, "life": 0, "level": 6, "rank": 6, "wins": 4, "losses": 5, "draws": 0, "eliminated_stage": 8},
		{"id": "bot_f", "name": "Magikarp", "species": "magikarp", "is_self": false, "alive": false, "life": 0, "level": 5, "rank": 7, "wins": 3, "losses": 5, "draws": 0, "eliminated_stage": 7},
		{"id": "bot_g", "name": "Golem", "species": "geodude", "is_self": false, "alive": false, "life": 0, "level": 5, "rank": 8, "wins": 2, "losses": 5, "draws": 0, "eliminated_stage": 6}
	]
	var teams: Dictionary = {
		"self": [
			{"id": "pikachu", "stars": 1},
			{"id": "pikachu", "stars": 2},
			{"id": "charmander", "stars": 2},
			{"id": "bulbasaur", "stars": 1}
		],
		"bot_a": [{"id": "gastly", "stars": 3}],
		"bot_b": [{"id": "abra", "stars": 2}],
		"bot_c": [{"id": "squirtle", "stars": 2}],
		"bot_d": [{"id": "bulbasaur", "stars": 2}],
		"bot_e": [{"id": "charmander", "stars": 2}],
		"bot_f": [{"id": "magikarp", "stars": 2}],
		"bot_g": [{"id": "geodude", "stars": 1}]
	}

	var model: AfterGameModel = AfterGameModel.new(cfg, evo)
	model.begin_match({"seed": 42, "difficulty": "hard"})
	model.record_round(1, "Magikarp", "WIN", 0, 100, {"species": "pikachu", "stars": 1, "display_name": "Pichu", "damage_total": 145}, 2)
	model.record_round(2, "Gengar", "LOSS", -14, 86, {"species": "charmander", "stars": 2, "display_name": "Charmeleon", "damage_total": 210}, 3)
	model.record_round(3, "Alakazam", "DRAW", -4, 82, {"species": "bulbasaur", "stars": 1, "display_name": "Bulbasaur", "damage_total": 120}, 3)
	var rec: Dictionary = model.finish_match(players, teams, 11, "2026-12-20 23:00:00")

	var order_ids: PackedStringArray = []
	for row in model.standings:
		order_ids.append("%d:%s" % [int(row.rank), str(row.id)])
	print("D5_STANDINGS count=%d human=%d title=%s order=%s" % [
		model.standings.size(),
		model.human_placement,
		model.title_text(),
		",".join(order_ids)
	])

	var r0: Dictionary = model.rounds[0]
	var r1: Dictionary = model.rounds[1]
	var r2: Dictionary = model.rounds[2]
	print("D5_ROUNDS count=%d r1=%d:%s:%d:%s:%d r2=%d:%s:%d:%s:%d r3=%d:%s:%d:%s:%d" % [
		model.rounds.size(),
		int(r0.stage), str(r0.result), int(r0.hp_delta), str(r0.top_name), int(r0.top_damage),
		int(r1.stage), str(r1.result), int(r1.hp_delta), str(r1.top_name), int(r1.top_damage),
		int(r2.stage), str(r2.result), int(r2.hp_delta), str(r2.top_name), int(r2.top_damage)
	])

	# Star-resolved portraits (C1 Pichu 1* vs Pikachu 2* vs Raichu 3*).
	for pair in [["pikachu", 1], ["pikachu", 2], ["pikachu", 3], ["charmander", 2]]:
		var sp: String = str(pair[0])
		var st: int = int(pair[1])
		var pp: String = AfterGameData.portrait_path(sp, st, evo)
		_check(not pp.is_empty() and ResourceLoader.exists(pp), "portrait exists: %s %d" % [sp, st])
		print("D5_PORTRAIT sp=%s stars=%d path=%s exists=%d" % [sp, st, pp, 1 if ResourceLoader.exists(pp) else 0])

	# Career stats & JSON roundtrip over 5 deterministic matches (newest-first: 1st, 3rd, 6th, 2nd, 1st).
	var sample_history: Array = [
		rec,
		{"timestamp": "2026-12-20 22:00:00", "seed": 41, "difficulty": "normal", "placement": 3, "final_stage": 10, "final_hp": 0, "wins": 6, "losses": 4, "draws": 0, "team": [{"species": "squirtle", "stars": 2}]},
		{"timestamp": "2026-12-20 21:00:00", "seed": 40, "difficulty": "hard", "placement": 6, "final_stage": 8, "final_hp": 0, "wins": 3, "losses": 5, "draws": 0, "team": [{"species": "gastly", "stars": 1}]},
		{"timestamp": "2026-12-20 20:00:00", "seed": 39, "difficulty": "normal", "placement": 2, "final_stage": 11, "final_hp": 0, "wins": 7, "losses": 4, "draws": 0, "team": [{"species": "abra", "stars": 2}]},
		{"timestamp": "2026-12-20 19:00:00", "seed": 38, "difficulty": "easy", "placement": 1, "final_stage": 12, "final_hp": 58, "wins": 10, "losses": 2, "draws": 0, "team": [{"species": "pikachu", "stars": 1}]}
	]
	var raw_json: String = AfterGameData.serialize_history(sample_history)
	var parsed_hist: Array[Dictionary] = AfterGameData.parse_history(raw_json, evo, 20, 8)
	var stats: Dictionary = AfterGameData.compute_career_stats(parsed_hist, 4)
	_check(parsed_hist.size() == 5, "history roundtrip size")
	print("D5_CAREER games=%d wins1=%d top4=%d rate=%d avg=%s cur_streak=%d best_streak=%d best_win=%d" % [
		int(stats.games_played),
		int(stats.first_place_wins),
		int(stats.top4_count),
		int(stats.top4_rate_pct),
		AfterGameData.format_avg_placement(int(stats.avg_placement_x10)),
		int(stats.current_top4_streak),
		int(stats.best_top4_streak),
		int(stats.best_win_streak)
	])

	var first_team_portrait: String = str((parsed_hist[0].team[0] as Dictionary).get("portrait_path", ""))
	print("D5_HISTORY parsed=%d newest_place=%d newest_seed=%d newest_p0=%s" % [
		parsed_hist.size(),
		int(parsed_hist[0].placement),
		int(parsed_hist[0].seed),
		first_team_portrait
	])

	# Layout non-overlap sanity on 1920x1080 logical coordinates.
	var rects: Array[Rect2] = [
		AfterGameLayout.TITLE,
		AfterGameLayout.SUBTITLE,
		AfterGameLayout.nav_rect(0),
		AfterGameLayout.nav_rect(1),
		AfterGameLayout.nav_rect(2),
		AfterGameLayout.BODY,
		AfterGameLayout.STATUS,
		AfterGameLayout.action_btn_rect(0),
		AfterGameLayout.action_btn_rect(1),
		AfterGameLayout.action_btn_rect(2)
	]
	var overlaps: int = 0
	for i in range(rects.size()):
		for j in range(i + 1, rects.size()):
			if rects[i].intersects(rects[j]):
				overlaps += 1
	# Also verify REOPEN_BUTTON doesn't overlap MENU_BUTTON or DPS TOGGLE.
	if AfterGameLayout.REOPEN_BUTTON.intersects(OfflineMenuLayout.MENU_BUTTON):
		overlaps += 1
	if AfterGameLayout.REOPEN_BUTTON.intersects(DpsMeterLayout.TOGGLE):
		overlaps += 1
	_check(overlaps == 0, "layout zero overlaps")
	print("D5_LAYOUT reopen=%s card=%s overlaps=%d" % [
		_rect_str(AfterGameLayout.REOPEN_BUTTON),
		_rect_str(AfterGameLayout.CARD),
		overlaps
	])

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
