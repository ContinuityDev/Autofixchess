extends SceneTree
# Polish 2 regression suite (headless). Five fixes, matching Pokemon Auto Chess:
#  1. Pikachu is a 2-star unit; Pichu is its 1-star form (Pichu -> Pikachu -> Raichu), with PAC's stats and art.
#  2. No team-coloured ring around the units on the field.
#  3. No Pokemon name labels on the units on the field.
#  4. Round damage is PAC's computeRoundDamage: ceil(stage / 2) + the winner's surviving units.
#  5. Values that scale with Ability Power are purple (#d172ff) in the right-click detail panel.
# Headless runs cannot read pixels, so drawing is checked on the draw source and the 1920x1080
# windowed screenshots confirm the pixels.

var passed: int = 0
var failed: int = 0

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("FAIL ", message)
		push_error("FAIL: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	_test_pichu_line()
	_test_no_ring_or_names()
	_test_damage()
	_test_ap_text()
	await _test_panel()
	await _test_fight_grid()
	_test_pins()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _stats(stars: int) -> Dictionary:
	var u := UnitData.new("pikachu", "x", "Common", stars, 0, 0)
	var e: CombatEntity = UnitDetailPanel.preview(u)
	if e == null:
		return {}
	return {"hp":e.max_hp, "atk":e.atk, "def":e.def, "spe_def":e.spe_def}

func _function_body(source: String, header: String) -> String:
	var start: int = source.find(header)
	if start < 0:
		return ""
	var end: int = source.find("\nfunc ", start + header.length())
	var static_end: int = source.find("\nstatic func ", start + header.length())
	if static_end >= 0 and (end < 0 or static_end < end):
		end = static_end
	return source.substr(start, (end if end >= 0 else source.length()) - start)

func _test_pichu_line() -> void:
	var evolution: Dictionary = EvolutionData.load_config()
	check(evolution.forms.pikachu == ["pichu", "pikachu", "raichu"], "Pikachu line forms are Pichu, Pikachu, Raichu")
	check(evolution.names.pikachu == ["Pichu", "Pikachu", "Raichu"], "Pikachu line names are Pichu, Pikachu, Raichu")
	check(UnitView.display_name("pikachu", 1) == "Pichu" and UnitView.display_name("pikachu", 2) == "Pikachu" and UnitView.display_name("pikachu", 3) == "Raichu", "Display name per star: Pichu 1, Pikachu 2, Raichu 3")
	# PAC data: Pichu 60/5/1/2, Pikachu 120/8/4/6, Raichu 220/17/7/10 (hp/atk/def/special def).
	var one: Dictionary = _stats(1)
	var two: Dictionary = _stats(2)
	var three: Dictionary = _stats(3)
	check(one == {"hp":60, "atk":5, "def":1, "spe_def":2}, "Pichu (1 star) has PAC's Pichu stats")
	check(two == {"hp":120, "atk":8, "def":4, "spe_def":6}, "Pikachu (2 stars) has PAC's Pikachu stats")
	check(three == {"hp":220, "atk":17, "def":7, "spe_def":10}, "Raichu (3 stars) has PAC's Raichu stats")
	for form in ["pichu", "pikachu", "raichu"]:
		check(ResourceLoader.exists("res://assets/pokemon/%s.png" % form) and ResourceLoader.exists("res://assets/pokemon/%s_shadow.png" % form), "Sprite and shadow exist for " + form)
		check(ResourceLoader.exists("res://assets/portraits/%s.png" % form), "Portrait exists for " + form)
		check(DirAccess.dir_exists_absolute("res://assets/pokemon/anim/" + form), "Animation folder exists for " + form)
	check(EvolutionData.sprite_path("pikachu", 1).ends_with("pichu.png") and EvolutionData.sprite_path("pikachu", 2).ends_with("pikachu.png") and EvolutionData.sprite_path("pikachu", 3).ends_with("raichu.png"), "Sprite path follows the star form")
	check(ResourceLoader.exists(EvolutionData.sprite_path("pikachu", 1)), "Pichu sprite path loads")
	var board_source: String = FileAccess.get_file_as_string("res://scripts/board_view.gd")
	check(board_source.contains('UnitData.new("pikachu", "Pichu", "Common", 1, 0, 0)'), "Demo unit is a 1-star Pichu")
	var credits: String = FileAccess.get_file_as_string("res://assets/pokemon/CREDITS.md")
	check(credits.contains("pichu"), "Pichu art is credited")
	var merged: UnitData = UnitData.new("pikachu", "Pichu", "Common", 2, 0, 0)
	check(UnitView.display_name("pikachu", merged.stars) == "Pikachu", "A 2-star merge of the line is Pikachu")

func _test_no_ring_or_names() -> void:
	var combat_source: String = FileAccess.get_file_as_string("res://scripts/combat_view.gd")
	var combat_draw: String = _function_body(combat_source, "func _draw() -> void:")
	check(not combat_draw.is_empty(), "CombatView._draw found")
	check(not combat_draw.contains("draw_arc("), "No ring drawn around fighting units")
	check(not combat_draw.contains("name_box") and not combat_draw.contains("name_rect(") and not combat_draw.contains("display_name(") and not combat_draw.contains("label_text("), "No name label drawn on fighting units")
	check(not combat_draw.contains("draw_rect(rect, fill)") and not combat_draw.contains("#46596D") and not combat_draw.contains("#614950") and not combat_draw.contains("#AAB8C8"), "CombatView draws no cell grid")
	check(combat_draw.contains("_draw_frame(sprite, p, flip_h)") and combat_draw.contains("_bar(hp_pos"), "Sprites and bars still drawn on the field")
	var unit_source: String = FileAccess.get_file_as_string("res://scripts/unit_view.gd")
	var unit_draw: String = _function_body(unit_source, "func _draw() -> void:")
	check(not unit_draw.is_empty(), "UnitView._draw found")
	check(not unit_draw.contains("_draw_unit_labels") and not unit_draw.contains("draw_arc(") and not unit_draw.contains("draw_string"), "Board and bench units draw no name or ring")
	check(unit_draw.contains("draw_texture_rect(") and unit_draw.contains("ItemIcons.draw("), "Board units still draw sprite and item badges")
	var board_draw: String = _function_body(FileAccess.get_file_as_string("res://scripts/board_view.gd"), "func _draw() -> void:")
	check(not board_draw.contains("draw_arc(") and not board_draw.contains("draw_circle("), "Board draws no ring")

func _lobby(seed: int = 1) -> LobbyModel:
	return LobbyModel.new(seed, LobbyData.load_config(), BotData.load_bots(), EvolutionData.load_config())

func _test_damage() -> void:
	# PAC computeRoundDamage (game-room.ts): damage = ceil(stageLevel / 2) + 1 per surviving
	# non-spawn unit of the winning team; the loser (and both sides of a draw) take it.
	var config: Dictionary = LobbyData.load_config()
	check(int(config.damage.stage_divisor) == 2 and int(config.damage.per_survivor) == 1, "Damage config is ceil(stage / 2) + 1 per survivor")
	var m: LobbyModel = _lobby()
	var table: Array = [[1, 0, 1], [1, 2, 3], [4, 3, 5], [5, 2, 5], [10, 8, 13], [14, 6, 13], [25, 0, 13], [30, 12, 27]]
	for row in table:
		check(m.round_damage(int(row[0]), int(row[1])) == int(row[2]), "round_damage(stage %d, %d survivors) is %d" % [row[0], row[1], row[2]])
	# Worked example (stage 10, 8 survivors): ceil(10 / 2) + 8 = 13.
	check(m.round_damage(10, 8) == 13, "Worked example stage 10 with 8 survivors is 13")
	# A win at stage 4 with 3 survivors damages the beaten bot by 2 + 3 = 5, and the player takes nothing.
	m = _lobby()
	for stage in range(1, 4):
		m.begin_round(stage)
		m.resolve_round("WIN", 0, 2)
		m.advance_stage(stage + 1)
	var info: Dictionary = m.begin_round(4)
	var bot_id: String = str(info.opponent_id)
	var bot_life: int = int(m.player(bot_id).life)
	var self_life: int = m.self_life()
	var result: Dictionary = m.resolve_round("WIN", 0, 3)
	check(m.self_life() == self_life and int(result.self_damage) == 0, "Winning deals no damage to the player")
	check(int(m.player(bot_id).life) == bot_life - 5 and int(result.bot_damage[bot_id]) == 5, "Victory at stage 4 with 3 survivors deals 5 to the beaten bot")
	# A loss at stage 4 with 2 enemy survivors costs the player 2 + 2 = 4.
	m = _lobby()
	for stage in range(1, 4):
		m.begin_round(stage)
		m.resolve_round("WIN", 0, 2)
		m.advance_stage(stage + 1)
	info = m.begin_round(4)
	bot_id = str(info.opponent_id)
	bot_life = int(m.player(bot_id).life)
	self_life = m.self_life()
	result = m.resolve_round("LOSS", 2, 0)
	check(m.self_life() == self_life - 4 and int(result.self_damage) == 4 and int(m.player(bot_id).life) == bot_life, "Defeat at stage 4 with 2 enemy survivors costs 4")
	# A draw damages both sides.
	m = _lobby()
	for stage in range(1, 4):
		m.begin_round(stage)
		m.resolve_round("WIN", 0, 2)
		m.advance_stage(stage + 1)
	info = m.begin_round(4)
	bot_id = str(info.opponent_id)
	bot_life = int(m.player(bot_id).life)
	self_life = m.self_life()
	result = m.resolve_round("DRAW", 1, 1)
	check(m.self_life() == self_life - 3 and int(m.player(bot_id).life) == bot_life - 3, "A draw damages both players by ceil(stage / 2) + survivors")
	var source: String = FileAccess.get_file_as_string("res://scripts/lobby_model.gd")
	check(source.contains("ceili(float(round_stage) / int(config.damage.stage_divisor)) + int(config.damage.per_survivor) * survivors"), "Round damage formula source")
	check(source.contains("var damage: int = 0 if result == \"WIN\" else round_damage(stage, enemy_survivors)") and source.contains("var amount: int = 0 if result == \"LOSS\" else round_damage(stage, player_survivors)"), "Winner takes none, loser and draws take the opponent-survivor damage")

func _test_ap_text() -> void:
	var color: String = "[color=#d172ff]"
	check(UnitDetailPanel.AP_COLOR_HEX == "#d172ff", "AP colour is PAC's #d172ff")
	check(UnitDetailPanel.ap_text(50, true) == color + "50[/color]" and UnitDetailPanel.ap_text(50, false) == "50", "ap_text wraps only with markup")
	check(UnitDetailPanel.ap_text(50, false, 50) == "75" and UnitDetailPanel.ap_text(15, true, 100) == color + "30[/color]", "ap_text scales by 1 + AP / 100")
	check(UnitDetailPanel.ap_text(50, false, -500) == "0", "ap_text never goes negative")
	var pikachu: Dictionary = CombatData.load_stats().pikachu.ability
	var plain: String = UnitDetailPanel.ability_description("pikachu", pikachu, false)
	var marked: String = UnitDetailPanel.ability_description("pikachu", pikachu, true)
	check(not plain.contains("[color"), "Plain description has no markup")
	check(UnitDetailPanel.strip_markup(marked) == plain, "Stripping the markup gives the plain description")
	check(marked.contains(color + "50[/color]") and marked.contains(color + "Scales with AP.[/color]"), "Damage and the AP note are purple")
	check(marked.count("[color=") == 2 and marked.contains("for 3 s (halves"), "Seconds are not purple (not AP-scaled)")
	var bulbasaur: String = UnitDetailPanel.ability_description("bulbasaur", CombatData.load_stats().bulbasaur.ability, true)
	check(bulbasaur.contains(color + "15[/color] special damage") and bulbasaur.contains("within 1 cell") and bulbasaur.contains("50% of the damage"), "Only the damage number is purple (radius and heal ratio are not)")
	var abra: String = UnitDetailPanel.ability_description("abra", CombatData.load_stats().abra.ability, true)
	check(abra.contains(color + "15[/color] extra special damage"), "Teleport follow-up damage is purple")
	var scaled: String = UnitDetailPanel.ability_description("pikachu", pikachu, true, 50)
	check(scaled.contains(color + "75[/color]"), "AP 50 scales 50 to a purple 75")

func _test_panel() -> void:
	var panel := UnitDetailPanel.new()
	root.add_child(panel)
	await process_frame
	var u := UnitData.new("pikachu", "Pikachu", "Common", 2, 0, 0)
	panel.show_unit(u, Rect2(Vector2(300, 300), Vector2(75, 75)))
	await process_frame
	var label: RichTextLabel = panel.ability_description_label
	check(label != null and label is RichTextLabel, "Ability description is a RichTextLabel")
	if label == null:
		panel.queue_free()
		return
	check(label.bbcode_enabled, "Description label parses BBCode")
	var view: Dictionary = UnitDetailPanel.view_of_unit(u)
	check(label.get_parsed_text() == str(view.ability.description), "Shown text equals the plain description (no raw tags)")
	check(label.text.contains("[color=#d172ff]50[/color]"), "Damage number carries the purple tag in the panel")
	check(not label.get_parsed_text().contains("[color") and not label.get_parsed_text().contains("[/color]"), "No raw colour tags are visible")
	var panel_rect := Rect2(Vector2.ZERO, panel.size)
	check(panel_rect.encloses(Rect2(label.position, label.size)), "Description label stays inside the panel")
	check(label.get_content_height() <= label.size.y + 1, "Description text fits its label")
	check(label.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Description label ignores the mouse")
	# A fighter with Ability Power shows the scaled value.
	var entity: CombatEntity = UnitDetailPanel.preview(u)
	entity.ap = 50
	panel.show_entity(entity, Rect2(Vector2(300, 300), Vector2(75, 75)))
	await process_frame
	check(panel.ability_description_label.text.contains("[color=#d172ff]75[/color]"), "Fighter with 50 AP shows a purple 75")
	check(Rect2(Vector2.ZERO, panel.size).encloses(Rect2(panel.ability_description_label.position, panel.ability_description_label.size)), "Scaled description stays inside the panel")
	panel.queue_free()
	await process_frame

func _button(point: Vector2, pressed: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = point
	return e

func _test_fight_grid() -> void:
	# CHA-31: the cell grid shows only while a unit is dragged. The fight layer used to paint its own
	# faint 8x6 grid over the whole battle area; it must stay clear in a fight.
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	root.add_child(main)
	main.set_process(false)
	await process_frame
	var board: BoardView = main.board
	var bm: BoardModel = board.model
	bm.level = 6
	board.place_unit("pikachu", 3, 3)
	await process_frame
	check(not board.grid_visible(), "Planning phase, idle: no grid")
	main.economy.round_number = 6
	main.start_fight()
	for i in range(20):
		main.advance_fight(20)
		await process_frame
	check(main.is_fight_running() and bm.phase != BoardModel.PHASE_PICK, "A fight is running")
	check(main.combat_view.visible and main.combat_view.model != null, "Fight layer is showing")
	check(not board.grid_visible(), "During a fight, nobody dragging: no grid")
	# Dragging a bench unit during the fight still shows the drop grid (and only then).
	var bench_x: int = -1
	for x in range(BoardModel.BOARD_WIDTH):
		var bu: UnitData = bm.get_unit_at(x, 0)
		if bu != null and bu.can_be_placed:
			bench_x = x
			break
	if bench_x >= 0:
		board._gui_input(_button(board.cell_center(bench_x, 0), true))
		check(board.grid_visible(), "Fight bench drag: grid shows")
		board._gui_input(_button(board.cell_center(bench_x, 0), false))
		check(not board.grid_visible(), "Fight after drop: grid hidden again")
	while main.is_fight_running():
		main.advance_fight(20)
	main.end_fight()
	await process_frame
	check(not board.grid_visible(), "Back in planning, idle: no grid")
	main.queue_free()
	await process_frame

func _test_pins() -> void:
	var hashes := {
		"scripts/combat_view.gd":"16ebd3a5c87c51e22fd8caef1e87bb9d0a49ff1b4ae29dd5766975703f90284a",
		"scripts/unit_view.gd":"deeb9353ad11f3dc9486102def77aee3bc53673f12b368e920f73eb42bd1ddb7",
		"scripts/board_view.gd":"904bf52f5b3c1ca1715bd692a39fdba924f631da769d1f081b92a57ef7dd38c4",
		"scripts/unit_detail_panel.gd":"a03bc7f714b550a5a1b3cc25a3ddfd0d8afa3cb0fa2751c200b6c71f52955340",
		"scripts/lobby_model.gd":"13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"data/lobby.json":"dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"data/evolution.json":"9c42d21f480bc32e9377f2478db59d7d4628f1850f046d31dbb94d7e3a77592f",
		"data/combat_stats.json":"1236f3578ad344e8183affd08e719e3f90a4cdf73cc3400f0ee28298dd54379e",
	}
	for path in hashes:
		check(FileAccess.get_sha256("res://" + path) == hashes[path], "Pinned SHA " + path)
