extends SceneTree

var passed: int = 0
var failed: int = 0
var config: Dictionary
var bots: Dictionary
var evolution: Dictionary

class ReloadProbe extends "res://scripts/main.gd":
	var reload_called: bool = false
	func _reload_scene() -> void:
		reload_called = true

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	config = LobbyData.load_config()
	bots = BotData.load_bots()
	evolution = EvolutionData.load_config()
	check(not config.is_empty() and not bots.is_empty(), "Both data files load")
	if config.is_empty() or bots.is_empty():
		quit(1)
		return
	_data()
	_setup_and_progress()
	_matchmaking()
	_resolution()
	_ranking()
	_scene()
	_pins()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _lobby(seed: int = 1, cfg: Dictionary = {}, bot_cfg: Dictionary = {}) -> LobbyModel:
	return LobbyModel.new(seed, config if cfg.is_empty() else cfg, bots if bot_cfg.is_empty() else bot_cfg, evolution)

func _ids(lobby: LobbyModel) -> Array[String]:
	var ids: Array[String] = []
	for p in lobby.players:
		ids.append(str(p.id))
	return ids

func _data() -> void:
	var stats: Dictionary = CombatData.load_stats()
	var species_ids: Array[String] = ["abra", "bulbasaur", "charmander", "eevee", "gastly", "geodude", "machop", "magikarp", "pikachu", "squirtle"]
	check(bots.bots.size() == 14 and BotData.validate(bots), "14 valid bots")
	var ids: Dictionary = {}
	var names: Dictionary = {}
	for b in bots.bots:
		check(not ids.has(b.id) and not names.has(b.name), "Unique bot " + str(b.name))
		ids[b.id] = true
		names[b.name] = true
		check(b.steps.size() == 31 and b.steps[0].board.is_empty(), "31 steps, empty first step")
		check(FileAccess.file_exists("res://assets/pokemon/%s.png" % b.avatar) and FileAccess.file_exists("res://assets/portraits/%s.png" % b.avatar), "Avatar and portrait")
		for step in b.steps:
			check(int(step.roundsRequired) == 1, "Stage duration")
			var cells: Dictionary = {}
			for u in step.board:
				var species: String = str(u.name)
				var cell: Vector2i = Vector2i(int(u.x), int(u.y))
				check(species in species_ids and stats.has(species) and bool(stats[species].get("enabled", true)), "Enabled bot unit " + species)
				check(int(u.stars) in [1, 2, 3] and (int(u.stars) == 1 or species not in evolution.no_merge), "Valid stars")
				check(cell.x >= 0 and cell.x < 8 and cell.y >= 1 and cell.y <= 3 and not cells.has(cell), "Distinct battle cell")
				cells[cell] = true
	for field in ["name", "y", "x", "stars"]:
		var bad: Dictionary = bots.duplicate(true)
		var step: Dictionary = bad.bots[0].steps[1]
		step.board = [{"name": "pikachu", "x": 3, "y": 3, "stars": 1}]
		var values: Dictionary = {"name": "unknown", "y": 0, "x": 8, "stars": 4}
		step.board[0][field] = values[field]
		check(not BotData.validate(bad), "Reject invalid " + field)
	var bad: Dictionary = bots.duplicate(true)
	bad.bots[0].steps[1].board = [{"name": "egg", "x": 3, "y": 3, "stars": 1}]
	check(not BotData.validate(bad), "Reject disabled species")
	bad = bots.duplicate(true)
	bad.bots[0].steps[1].board = [{"name": "pikachu", "x": 3, "y": 3, "stars": 1}, {"name": "eevee", "x": 3, "y": 3, "stars": 1}]
	check(not BotData.validate(bad), "Reject duplicate cell")
	bad = bots.duplicate(true)
	bad.bots[1].id = bad.bots[0].id
	check(not BotData.validate(bad), "Reject duplicate id")
	bad = bots.duplicate(true)
	bad.bots[0].erase("steps")
	check(not BotData.validate(bad), "Reject missing steps")
	check(BotData.load_bots("res://data/not_here.json").is_empty(), "Missing bot file")
	check(int(config.seed) == 1 and int(config.bots.count) == 7 and int(config.player.start_life) == 100, "Lobby defaults")
	check(int(config.damage.stage_divisor) == 2 and int(config.damage.per_survivor) == 1 and config.pve_rounds.size() == 3, "Damage and wild defaults")
	bad = config.duplicate(true)
	bad.bots.count = 8
	check(not LobbyData.validate(bad, bots), "Reject count 8")
	bad = config.duplicate(true)
	bad.player.start_life = 0
	check(not LobbyData.validate(bad, bots), "Reject zero life")
	bad = config.duplicate(true)
	bad.pve_rounds["1"].enemies[0].id = "unknown"
	check(not LobbyData.validate(bad, bots), "Reject unknown wild species")
	bad.pve_rounds["1"].enemies = []
	check(not LobbyData.validate(bad, bots), "Reject empty wild board")

func _setup_and_progress() -> void:
	var m: LobbyModel = _lobby()
	check(m.players.size() == 8 and str(m.players[0].id) == "self", "Eight players, self first")
	check(_ids(m) == _ids(_lobby()), "Same seed selects same bots")
	var sorted: Array = bots.bots.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.elo) < int(b.elo))
	var different: bool = false
	for seed in range(1, 101):
		var other: LobbyModel = _lobby(seed)
		different = different or _ids(other) != _ids(m)
		for i in range(7):
			check(str(other.players[i+1].id) in [str(sorted[2*i].id), str(sorted[2*i+1].id)], "Elo bracket %d seed %d" % [i, seed])
	check(different, "Seeds vary selection")
	for p in m.players:
		check(int(p.life) == 100 and bool(p.alive), "Initial life")
		if not bool(p.is_self):
			check(int(p.bot.step) == 0 and m.current_board(str(p.id)).is_empty(), "Empty initial board")
	for stage in range(2, 5):
		m.advance_stage(stage)
	for p in m.players.slice(1):
		var source: Dictionary = {}
		for b in bots.bots:
			if b.id == p.id:
				source = b
		check(int(p.bot.step) == 3, "Third step")
		var board: Array[Dictionary] = m.current_board(str(p.id))
		check(board.size() == source.steps[3].board.size(), "Board size")
		for i in range(board.size()):
			var u: Dictionary = source.steps[3].board[i]
			check(board[i] == {"id": str(u.name), "x": int(u.x), "y": int(u.y), "stars": int(u.stars)}, "Converted bot unit")
	m.players[1].alive = false
	for stage in range(5, 55):
		m.advance_stage(stage)
	check(int(m.players[1].bot.step) == 3, "Dead bot frozen")
	for p in m.players.slice(2):
		check(int(p.bot.step) == 30 and int(p.level) == 9, "Last step and capped level")
	var last: Array[Dictionary] = m.current_board(str(m.players[2].id))
	m.advance_stage(100)
	check(m.current_board(str(m.players[2].id)) == last, "Last board stays unchanged")
	var synthetic: Dictionary = bots.duplicate(true)
	for b in synthetic.bots:
		for step in b.steps:
			step.roundsRequired = 2
	var slow: LobbyModel = _lobby(1, config, synthetic)
	slow.advance_stage(2)
	check(int(slow.players[1].bot.step) == 0, "Two-stage step waits")
	slow.advance_stage(3)
	check(int(slow.players[1].bot.step) == 1, "Two-stage step advances")
	m.reset(1)
	check(m.stage == 1 and m.alive_count() == 8 and int(m.players[1].bot.step) == 0 and m.self_life() == 100, "Reset restores lobby")

func _matchmaking() -> void:
	var m: LobbyModel = _lobby()
	var snapshot: Array = m.players.duplicate(true)
	var pairs: Array[Dictionary] = m.select_matchups(4)
	check(pairs == _lobby().select_matchups(4), "Deterministic matchmaking")
	check(m.players == snapshot, "Selection does not record matches")
	for alive in [8, 7, 2, 1]:
		m = _lobby()
		for i in range(alive, 8):
			m.players[i].alive = false
		pairs = m.select_matchups(4)
		var seen: Array[String] = []
		var ghosts: int = 0
		for pair in pairs:
			check(bool(m.player(str(pair.blue)).alive) and bool(m.player(str(pair.red)).alive), "No dead participant")
			seen.append(str(pair.blue))
			if bool(pair.ghost):
				ghosts += 1
			else:
				seen.append(str(pair.red))
		check(pairs.size() == (0 if alive == 1 else ceili(alive / 2.0)), "Expected matchup count")
		check(ghosts == (1 if alive == 7 else 0), "Expected ghosts")
		if alive > 1:
			for p in m.players.slice(0, alive):
				check(seen.count(str(p.id)) == 1, "Each alive player participates once")
	var rich: Dictionary = config.duplicate(true)
	rich.player.start_life = 10000
	m = _lobby(1, rich)
	var met: Array[String] = []
	for stage in range(4, 11):
		var info: Dictionary = m.begin_round(stage)
		if stage < 8:
			check(str(info.opponent_id) not in met, "Early opponent rotation")
		met.append(str(info.opponent_id))
		m.resolve_round("WIN", 1, 3)
		m.advance_stage(stage + 1)
	for p in m.players.slice(1):
		check(met.count(str(p.id)) <= 2, "Opponent count at most twice")
	var counts: Array[int] = []
	for p in m.players.slice(1):
		counts.append(met.count(str(p.id)))
	check(int(counts.max()) - int(counts.min()) <= 1, "Balanced opponent counts")

func _resolution() -> void:
	var m: LobbyModel = _lobby()
	check(m.round_damage(1, 2) == 3 and m.round_damage(10, 5) == 10 and m.round_damage(7, 0) == 4, "Damage formula")
	var cfg: Dictionary = config.duplicate(true)
	cfg.damage = {"stage_divisor": 1, "per_survivor": 0}
	check(_lobby(1, cfg).round_damage(10, 5) == 10, "Config-driven damage")
	for stage in range(1, 4):
		var info: Dictionary = m.begin_round(stage)
		check(str(info.kind) == "pve" and info.enemies == config.pve_rounds[str(stage)].enemies, "Wild round " + str(stage))
	m.begin_round(1)
	m.resolve_round("LOSS", 2, 0)
	check(m.self_life() == 97 and m.players[0].history[0].id == "pve" and m.players[0].opponents.is_empty(), "Wild loss and history")
	for p in m.players.slice(1):
		check(int(p.life) == 100 and p.history.is_empty(), "Bots do not fight during wild rounds")
	m.begin_round(2)
	m.resolve_round("WIN", 0, 1)
	check(m.self_life() == 97, "Wild win no damage")
	for outcome in ["WIN", "LOSS", "DRAW"]:
		m = _lobby()
		for stage in range(2, 5):
			m.advance_stage(stage)
		var info: Dictionary = m.begin_round(4)
		var opponent: String = str(info.opponent_id)
		check(str(info.kind) == "pvp" and not bool(info.ghost), "Bot opponent")
		var r: Dictionary = m.resolve_round(outcome, 3, 4)
		check(m.self_life() == (100 if outcome == "WIN" else 95), "Player damage " + outcome)
		check(int(m.player(opponent).life) == (100 if outcome == "LOSS" else 94), "Opponent damage " + outcome)
		for p in m.players.slice(1):
			var record: Dictionary = p.history[0]
			check(int(p.life) == 100 - int(record.damage) and p.history.size() == 1, "One bot result " + str(p.name))
		check(m.resolve_round(outcome, 3, 4) == r and m.players[0].history.size() == 1, "Resolve guard")
		var other: LobbyModel = _lobby()
		for stage in range(2, 5):
			other.advance_stage(stage)
		other.begin_round(4)
		other.resolve_round(outcome, 3, 4)
		check(other.players == m.players, "Identical seeded resolution")
	var a: String = str(m.players[1].id)
	var b: String = str(m.players[2].id)
	EmeraData.active_params = {}
	var sim: Dictionary = m.simulate_matchup(a, b, 123)
	EmeraData.active_params = {"shield": 1000}
	check(m.simulate_matchup(a, b, 123) == sim, "Simulation independent of Emera")
	EmeraData.active_params = {}
	m = _lobby()
	m.players[7].alive = false
	# Manually install a legal ghost matchup for self; other outcomes are
	# tested independently by the exhaustive matchmaking checks.
	m.begin_round(4)
	m.pending_matchups.clear()
	m.pending_matchups.append({"blue": "self", "red": str(m.players[1].id), "ghost": true})
	m.current_opponent = {"kind": "pvp", "opponent_id": str(m.players[1].id), "opponent_name": str(m.players[1].name), "ghost": true}
	m.resolve_round("LOSS", 1, 0)
	check(m.self_life() == 97 and int(m.players[1].life) == 100 and m.players[1].history.is_empty(), "Ghost owner untouched")

func _ranking() -> void:
	var m: LobbyModel = _lobby()
	m.players[6].life = -1
	m.players[7].life = -5
	m.rank_players()
	check(m.alive_count() == 6 and int(m.players[6].rank) == 7 and int(m.players[7].rank) == 8, "Simultaneous deaths ranked by life")
	m.players[1].level = 8
	m.rank_players()
	check(int(m.players[1].rank) == 1 and int(m.players[0].rank) == 2, "Level breaks life tie")
	m.players[0].level = 8
	m.rank_players()
	check(m.self_rank() == 1 and int(m.players[7].rank) == 8, "Self tie and frozen death rank")
	m.set_self_life(115)
	check(m.self_life() == 115 and m.self_rank() == 1, "Healing no cap, no rerank")
	m.set_self_life(-1)
	m.rank_players()
	check(m.is_game_over() and not bool(m.players[0].alive), "Player elimination ends game")
	m.add_self_life(200)
	check(not bool(m.players[0].alive) and m.is_game_over(), "Healing cannot revive")
	m = _lobby()
	for p in m.players.slice(1):
		p.life = 0
	m.rank_players()
	check(m.is_game_over() and m.self_rank() == 1, "Last player wins")
	m = _lobby()
	for p in m.players:
		p.life = 0
	m.rank_players()
	check(m.is_game_over() and m.alive_count() == 0 and m.self_rank() == 1, "All eliminated, ranks stay sorted")

func _main(enabled: bool = true):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = false
	main.lobby_enabled = enabled
	root.add_child(main)
	return main

func _force_win(main) -> void:
	for e in main.combat.entities:
		if e.team == 1:
			e.hp = 0
	main.advance_fight(20)

func _key(main, key: int, shift: bool = false) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = key
	ev.pressed = true
	ev.shift_pressed = shift
	main._unhandled_input(ev)

func _scene() -> void:
	var main = _main()
	var m: LobbyModel = main.lobby
	var before: Array = m.players.duplicate(true)
	var gold: int = main.board.model.gold
	var items: Array = main.inventory.items.duplicate()
	var emera: int = main.emera.emera
	main.start_fight()
	main.end_fight()
	check(m.players == before and int(main.economy.round_number) == 1 and int(main.board.model.gold) == gold and main.inventory.items == items and int(main.emera.emera) == emera, "Early exit no progress")
	main.board.place_unit("pikachu", 3, 3)
	for stage in range(1, 20):
		main.start_fight()
		if main.combat == null:
			check(false, "Early game-over in regression")
			break
		if stage == 1:
			check(str(main.current_opponent.opponent_name) == "Wild Magikarp", "Wild header")
			check(main.combat.entities.size() == 3 and main.combat.entities[1].species == "magikarp" and main.combat.entities[2].species == "magikarp", "Two wild enemies")
		if stage == 4:
			var info: Dictionary = main.current_opponent
			check(str(info.kind) == "pvp" and main.hud.opponent_label.text == str(info.opponent_name), "Bot header")
			var enemies: Array = info.enemies
			var index: int = 0
			for e in main.combat.entities:
				if e.team != 1:
					continue
				var d: Dictionary = enemies[index]
				check(e.species == str(d.id) and e.stars == int(d.stars) and e.x == int(d.x) and e.y == 6 - int(d.y) and e.items.is_empty(), "Bot entity matches definition")
				var detail: Dictionary = UnitDetailPanel.view_of_entity(e)
				check(str(detail.species) == e.species and int(detail.stars) == e.stars and not bool(detail.is_ally) and detail.items.is_empty(), "Bot detail")
				index += 1
			check(index == enemies.size() and main.combat_view.animator.records.size() == main.combat.entities.size(), "Bot animations")
		_force_win(main)
		check(main.combat.result == "WIN" and m.self_life() == 100, "Forced win stage " + str(stage))
		main.end_fight()
		check(m.players[0].history.size() == stage, "Exactly one history per stage")
	check(int(main.economy.round_number) == 20 and not m.game_over and m.alive_count() >= 3, "19-round regression")
	# HUD rank order, positions, text, tint, long names and tooltip.
	var entries: Array[Dictionary] = m.hud_entries()
	# Temporarily move the player to a middle cell to verify that the ring
	# and legacy HP label follow the entry instead of a hard-coded row.
	var synthetic: Array[Dictionary] = entries.duplicate(true)
	var own_index: int = 0
	for i in range(synthetic.size()):
		if bool(synthetic[i].is_self):
			own_index = i
			break
	var own_entry: Dictionary = synthetic.pop_at(own_index)
	synthetic.insert(3, own_entry)
	synthetic[7].alive = false
	synthetic[7].life = 0
	main.hud.update_players(synthetic)
	check(main.hud.player_portraits[3].is_self and main.hud.player_life_label == main.hud.hp_labels[3], "Self ring and life label follow sorted entry")
	check(main.hud.player_portraits[7].modulate == Color(0.45, 0.45, 0.45) and main.hud.hp_labels[7].text == "0", "Synthetic eliminated cell")
	main._refresh_hud()
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		check(main.hud.player_cells[i].get_rect() == HudLayout.player_cell(i), "Pinned cell")
		check(main.hud.hp_pills[i].get_global_rect() == HudLayout.hp_pill(i), "Pinned pill")
		check(main.hud.player_cells[i].get_meta("player_name") == entry.name and main.hud.player_cells[i].tooltip_text == entry.tooltip, "Name and results tooltip")
		check(main.hud.player_portraits[i].sprite.resource_path.ends_with("/%s.png" % entry.species) and main.hud.player_portraits[i].is_self == bool(entry.is_self), "Portrait and self ring")
		check(main.hud.hp_labels[i].text == str(entry.life), "HP text")
		check(main.hud.player_portraits[i].modulate == (Color.WHITE if bool(entry.alive) else Color(0.45, 0.45, 0.45)), "Elimination tint")
	for ghost in [false, true]:
		main.hud.update_opponent({"name": "A very long opponent name of forty chars!", "species": "eevee", "ghost": ghost})
		var label: Label = main.hud.opponent_label
		check(HudStyle.font().get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x <= label.size.x, "Long opponent name fits")
		check(main.hud.opponent_icon.texture.resource_path.ends_with("/eevee.png") and main.hud.opponent_icon.size == Vector2(40, 40), "Opponent icon")
		check(label.text.begins_with("Ghost of ") == ghost, "Ghost prefix")
	main.dev_grant_emera(5)
	main.emera.debug_set_unlocked(["root", EmeraData.neighbors("regirock")[0]])
	main._on_atlas_node_clicked("regirock")
	check(main.player_life == 115 and m.self_life() == 115 and main.hud.player_life_label.text == "115" and main.hud.life_label.text == "115", "Regirock heals real life over 100")
	check(int(main._emera_context().life) == 115, "Emera context reads lobby life")
	main.player_life = 20
	main.emera.debug_set_unlocked(["root", EmeraData.neighbors("grovyle")[0]])
	main._on_atlas_node_clicked("grovyle")
	var effect: Dictionary = EmeraData.node("grovyle").effect
	check(int(main.emera.grovyle_stage) == int(main.economy.round_number) + int(effect.delay_low_life), "Low-life Grovyle delay")
	m.set_self_life(0)
	check(main.emera.can_unlock("lapras", main._emera_context()).reason == "dead", "Dead context")
	main.player_life = 1
	main.board.place_unit("pikachu", 0, 0)
	main._toggle_atlas()
	main.start_fight()
	main.advance_fight(20)
	check(main.combat.result == "LOSS" and main.player_life == 0 and m.self_life() <= 0, "Fatal loss")
	main.end_fight()
	var view: GameOverView = main.game_over_view
	check(view.visible and view.rank_label.text == GameOverView.ordinal(m.self_rank()) + " place" and view.standings_rows.size() == 8, "Game-over view")
	var own_rows: int = 0
	for row in view.standings_rows:
		if bool(row.get_meta("is_self")):
			own_rows += 1
			check(row.get_theme_stylebox("panel").bg_color == HudStyle.ACCENT.darkened(0.35), "Self standing highlighted")
	check(own_rows == 1, "Exactly one self standing")
	check(not main.area.is_open() and not main.atlas_panel.is_open() and main.emera_orb.orb_button.disabled and not main.unit_detail.is_open(), "Modal closes other UI")
	main.start_fight()
	check(main.combat == null, "No fight after loss")
	var frozen: Array = [main.emera.emera, main.board.model.gold, main.player_life, main.inventory.items.duplicate(), main.economy.round_number]
	for key in [KEY_A, KEY_E, KEY_I, KEY_ESCAPE]:
		_key(main, key)
	_key(main, KEY_E, true)
	main._toggle_atlas()
	main._on_atlas_node_clicked("regirock")
	main._on_phase_changed("TOGGLE")
	check(frozen == [main.emera.emera, main.board.model.gold, main.player_life, main.inventory.items, main.economy.round_number] and not main.atlas_panel.is_open() and main.combat == null, "Game-over blocks controls")
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_RIGHT
	check(not main.handle_inspect_input(click), "Game-over blocks right-click")
	_geometry(view)
	var signal_calls: Array[int] = []
	view.new_game_requested.disconnect(main.new_game)
	view.new_game_requested.connect(func(): signal_calls.append(1))
	view.new_game_button.pressed.emit()
	check(signal_calls.size() == 1, "New game signal")
	main.free()
	main = _main()
	main.dev_jump_to_stage(25)
	check(int(main.lobby.players[1].bot.step) == 24 and main.player_life == 100, "Dev stage jump advances bot steps only")
	main.free()
	main = _main()
	main.economy.round_number = 19
	main.start_fight()
	main.advance_fight(20)
	check(main.combat.result == "LOSS" and main.player_life == 89, "Stage 19 empty board fallback damage")
	main.end_fight()
	main.free()
	main = _main(false)
	check(main.lobby == null and main.player_life == 100, "Opt-out retains legacy life")
	main.free()
	main = _main()
	m = main.lobby
	for p in m.players.slice(1):
		p.life = 0
	m.rank_players()
	main.game_over_view.show_result(m, 4)
	check(main.game_over_view.title_label.text == "Victory!" and main.game_over_view.rank_label.text == "1st place", "Victory text")
	# Exercise new_game with an overridable scene reload, using the same live
	# scene nodes and script initialization as the normal Main.
	main.free()
	var probe = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var probe_script: Script = ReloadProbe
	probe.set_script(probe_script)
	probe.area_selection_enabled = false
	root.add_child(probe)
	probe.new_game()
	check(bool(probe.reload_called), "New game invokes reload hook")
	probe.free()

func _geometry(view: GameOverView) -> void:
	var rects: Array[Rect2] = [HudLayout.LEFT_RAIL, HudLayout.LOGO, HudLayout.RAIL_BUTTON, HudLayout.EXIT, HudLayout.SYNERGIES, HudLayout.SYNERGY_ROW, HudLayout.STAGE, HudLayout.TIMER, HudLayout.LIFE, HudLayout.GOLD, HudLayout.TEAM, HudLayout.SHOP, HudLayout.ODDS, HudLayout.LOCK, HudLayout.REFRESH, HudLayout.POOL_TOP, HudLayout.POOL_BOTTOM, HudLayout.LEVEL, HudLayout.BUY_XP, HudLayout.XP, HudLayout.ITEM_DOCK, HudLayout.DEV, HudLayout.ORB, HudLayout.ATLAS, Rect2(336,56,200,30)]
	for i in range(8):
		rects.append(HudLayout.player_cell(i))
		rects.append(HudLayout.hp_pill(i))
	check(HudLayout.VIEWPORT.encloses(GameOverView.PANEL), "Panel enclosed")
	for r in rects:
		check(not r.intersects(GameOverView.PANEL), "Panel avoids pinned rectangle")
	var children: Array[Control] = [view.title_label, view.rank_label, view.subtitle_label, view.new_game_button]
	for row in view.standings_rows:
		children.append(row)
	for i in range(children.size()):
		check(Rect2(Vector2.ZERO, GameOverView.PANEL.size).encloses(children[i].get_rect()), "Panel child enclosed")
		for j in range(i):
			check(not children[i].get_rect().intersects(children[j].get_rect()), "Panel children disjoint")
	for i in range(1, 9):
		check(GameOverView.ordinal(i) == ["1st","2nd","3rd","4th","5th","6th","7th","8th"][i-1], "Ordinal " + str(i))

func _pins() -> void:
	var pins: Dictionary = {
		"res://tests/test_area.gd": "c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
		"res://tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
		"res://tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
		"res://tests/test_emera.gd": "55db15008b9d0ac55ce4a666505875bc85b4703bac643750c3f1bb5aa31e8634",
		"res://tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
		"res://tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
		"res://tests/test_merge.gd": "97cc1f67ab783175362f4a553fdcacfd75abdbd64becc4561a24a68dbb1a5d9a",
		"res://tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
		"res://tests/test_roster_evolve.gd": "ebe4b05f64b89dcf481606768062e1b8f6c066bcfbdb81daabf75990263b8cd6",
		"res://tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
		"res://tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
		"res://tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"res://tests/test_unit_detail.gd": "a2440dd373437b3d8c995b32649c39030b1dd08854e0061ba1d6018f7ac104e5",
		"res://scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"res://data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"res://data/combat_stats.json": "652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
		"res://data/evolution.json": "34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
	}
	for path in pins:
		check(FileAccess.get_sha256(path) == str(pins[path]), "SHA-256 pin " + str(path))
