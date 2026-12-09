extends SceneTree

var passed := 0
var failed := 0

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
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	win.content_scale_factor = 1.0
	await process_frame
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	_test_picker(main)
	_test_names()
	_test_hud(main)
	_test_fight(main)
	main.free()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _fits(label: Label) -> bool:
	var face := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	return face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= label.size.x

func _text_rect(label: Label) -> Rect2:
	var face := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var measured := Vector2(face.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x, face.get_height(font_size))
	var pos := label.position + Vector2((label.size.x - measured.x) * 0.5, 0)
	if label.vertical_alignment == VERTICAL_ALIGNMENT_CENTER:
		pos.y += (label.size.y - measured.y) * 0.5
	return Rect2(pos, measured)

func _children_fit(parent: Control) -> bool:
	for child in parent.get_children():
		if child is Control:
			if not Rect2(Vector2.ZERO, parent.size).encloses(child.get_rect()) or not _children_fit(child):
				return false
	return true

func _modal(picker: AreaPickerView, cards: Array[Button], expected: Rect2) -> void:
	check(picker.modal_panel != null and picker.modal_panel.get_rect() == expected and expected.end.y < 881, "Modal rect above shop")
	var panel_style := picker.modal_panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(panel_style.bg_color == HudStyle.PANEL and panel_style.border_width_left == 6 and panel_style.shadow_size == 4, "Slate modal border and shadow")
	var dim := picker.get_child(0) as ColorRect
	check(is_equal_approx(dim.color.a, 0.6), "Backdrop opacity")
	check(picker.z_index > 100 and picker.mouse_filter == Control.MOUSE_FILTER_STOP and picker.size == HudLayout.VIEWPORT.size, "Modal input and viewport")
	check(picker.title_label.get_rect() == Rect2(0, 74, 1920, 105), "Pinned title geometry")
	# The pinned 1920-wide controls cannot be enclosed by a narrower panel.
	# Their centered visible text must be enclosed instead.
	check(expected.encloses(_text_rect(picker.title_label)) and expected.encloses(_text_rect(picker.countdown_label)), "Visible title and countdown fit modal")
	for i in range(cards.size()):
		check(expected.encloses(cards[i].get_rect()), "Card inside modal %d" % i)
		for j in range(i):
			check(not cards[i].get_rect().intersects(cards[j].get_rect()), "Cards do not overlap")
		var normal := cards[i].get_theme_stylebox("normal") as StyleBoxFlat
		var hover := cards[i].get_theme_stylebox("hover") as StyleBoxFlat
		var focus := cards[i].get_theme_stylebox("focus") as StyleBoxFlat
		check(normal.bg_color == HudStyle.DARK and hover.bg_color == HudStyle.ACCENT and focus.border_color == HudStyle.GOLD, "Card state fills and focus")
		check(normal.shadow_size == 4 and normal.shadow_offset == Vector2(4, 4) and normal.border_width_left == 6 and normal.corner_radius_top_left == 17, "Card border and hard shadow")
		check(cards[i].focus_mode == Control.FOCUS_ALL, "Keyboard focus enabled")
	check(cards[0].has_focus(), "First card focused")

func _timer(picker: AreaPickerView, area: AreaModel, cards: Array[Button]) -> void:
	var label := picker.countdown_label
	var rail := picker.countdown_bar
	check(label.get_rect() == Rect2(0, 182, 1920, 44), "Pinned countdown rectangle")
	check(rail.get_rect() == Rect2(710, 214, 500, 12) and label.get_rect().encloses(rail.get_rect()), "Rail inside countdown")
	check(_text_rect(label).size.y < 32 and not rail.get_rect().intersects(_text_rect(label)) and not rail.get_rect().intersects(picker.title_label.get_rect()), "Countdown text and rail clear")
	for card in cards:
		check(not rail.get_rect().intersects(card.get_rect()), "Rail clear of card")
	var fill_style := picker.countdown_fill.get_theme_stylebox("panel") as StyleBoxFlat
	check(fill_style.bg_color == HudStyle.BAR_YELLOW and label.get_theme_color("font_color") == HudStyle.MUTED and label.vertical_alignment == VERTICAL_ALIGNMENT_TOP, "Countdown colors and alignment")
	var seconds := float(area.config.auto_pick_seconds)
	area.timer_left = seconds
	picker.update_timer(area)
	check(is_equal_approx(picker.countdown_fill.size.x, 494.0) and label.text == "Auto-pick in %d" % ceili(seconds), "Full countdown with text")
	area.timer_left = 0.0
	picker.update_timer(area)
	check(is_zero_approx(picker.countdown_fill.size.x), "Empty countdown")
	area.config.auto_pick_seconds = 0
	picker.update_timer(area)
	check(not label.visible and not rail.visible, "Disabled countdown hidden")
	area.config.auto_pick_seconds = seconds
	area.timer_left = seconds
	picker.update_timer(area)

func _area_card(card: Button) -> void:
	var frame := card.get_node("PreviewFrame") as Panel
	var preview := frame.get_node("Preview") as TextureRect
	var title := card.get_node("Name") as Label
	var hint := card.get_node("Hint") as Label
	check(_children_fit(card), "Area descendants within parents")
	check(frame.get_rect() == Rect2(18, 18, 384, 288) and frame.clip_contents, "Preview frame")
	check(preview.get_rect().is_equal_approx(Rect2(6, 4.5, 372, 279)) and absf(preview.size.aspect() - 4.0 / 3.0) < 0.0134, "Preview aspect and rect")
	check(preview.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED and preview.texture != null, "Preview art")
	check(_fits(title) and _fits(hint) and "×2" in hint.text, "Area name and regional hint")
	var previous := Rect2()
	for i in range(3):
		var chip := card.get_node("SynergyChip%d" % i) as Panel
		var name_label := chip.get_node("Label") as Label
		var icon := chip.get_node("Icon") as TextureRect
		check(chip.get_rect() == Rect2(24, 414 + 56*i, 372, 48) and chip.get_rect().end.y <= 600 and not chip.get_rect().intersects(previous), "Synergy chip geometry")
		check(_fits(name_label) and icon.texture != null, "Synergy name and icon")
		previous = chip.get_rect()

func _starter_card(card: Button, species: String, area: AreaModel, stats: Dictionary) -> void:
	var portrait := card.get_node("Portrait") as Panel
	var sprite := card.get_node("Sprite") as TextureRect
	var strip := card.get_node("Types") as Panel
	var style := portrait.get_theme_stylebox("panel") as StyleBoxFlat
	check(card.size == Vector2(320, 440) and _children_fit(card), species + " card geometry")
	check(style.bg_color == HudStyle.rarity_color(species) and portrait.get_rect() == Rect2(16, 16, 288, 248), species + " portrait")
	check(sprite.get_parent() == card and sprite.texture != null and sprite.texture.resource_path.begins_with("res://assets/pokemon/") and maxf(sprite.size.x, sprite.size.y) >= 96 and sprite.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and sprite.stretch_mode == TextureRect.STRETCH_SCALE, species + " pinned sprite rule")
	check(portrait.get_rect().grow(-8).encloses(sprite.get_rect()) and not sprite.get_rect().intersects(strip.get_rect()), species + " sprite fits portrait without type overlap")
	var n := int(area.synergy_config.species_types[species].size())
	check(strip.get_child_count() == n and portrait.get_rect().encloses(strip.get_rect()) and strip.get_rect() == Rect2(252, 24, 44, 8 + 46*n), species + " type strip")
	var previous := Rect2()
	for node_name in ["Name", "Tier", "TypeNames", "Stats"]:
		var control := card.get_node(node_name) as Control
		var label := control as Label if control is Label else control.get_node("Label") as Label
		check(_fits(label) and not control.get_rect().intersects(previous), species + " " + node_name + " fits")
		previous = control.get_rect()
	var line := card.get_node("Stats/Label") as Label
	var data: Dictionary = stats[species]
	check(line.text == "HP %d   ATK %d   RNG %d" % [int(data.hp), int(data.atk), int(data.range)], species + " base stats")

func _test_picker(main) -> void:
	var picker: AreaPickerView = main.area_picker
	var area: AreaModel = main.area
	_modal(picker, picker.area_cards, Rect2(235, 52, 1450, 806))
	_timer(picker, area, picker.area_cards)
	for i in range(picker.area_cards.size()):
		check(picker.area_cards[i].get_global_rect() == Rect2(270 + 480*i, 230, 420, 600), "Pinned area card %d" % i)
		_area_card(picker.area_cards[i])
	var original := area.offers.duplicate(true)
	for entry in area.config.areas:
		area.offers[0] = {"area_id": str(entry.id), "symbols": []}
		picker.render(area)
		_area_card(picker.area_cards[0])
	area.offers.assign(original)
	picker.render(area)
	var chosen := str(area.offers[0].area_id)
	var accept := InputEventAction.new()
	accept.action = "ui_accept"
	accept.pressed = true
	picker._input(accept)
	check(area.current_area_id == chosen and area.starter_pending, "Keyboard accept picks focused area")
	_modal(picker, picker.starter_cards, Rect2(392, 52, 1136, 678))
	_timer(picker, area, picker.starter_cards)
	var stats := CombatData.load_stats()
	var starters := area.starter_options.duplicate()
	for i in range(starters.size()):
		check(picker.starter_cards[i].get_rect() == Rect2(432 + 368*i, 250, 320, 440), "Starter card position")
		_starter_card(picker.starter_cards[i], starters[i], area, stats)
	for species in area.config.starters.candidates:
		area.starter_options[0] = str(species)
		picker.render(area)
		_starter_card(picker.starter_cards[0], str(species), area, stats)
	check(HudStyle.rarity_color("eevee") == Color("#e58ee5") and HudStyle.rarity_color("magikarp") == Color("#e58ee5"), "Special rarity")
	check(HudStyle.rarity_color("gastly") == Color("#e53b3b"), "Ultra rarity")
	area.starter_options.assign(starters)
	picker.render(area)
	picker.starter_cards[0].pressed.emit()
	check(not area.is_open(), "Mouse signal still selects starter")

func _test_names() -> void:
	var config := EvolutionData.load_config()
	var names: Array = ["Eevee", "Magikarp", "Egg", "Bug Nest"]
	for species in config.names:
		names.append_array(config.names[species])
	for value in names:
		var font_size := UnitView.name_font_size(str(value))
		check(font_size >= 9 and font_size <= 13 and HudStyle.font().get_string_size(str(value), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= 72, "Full name fits: " + str(value))
	check(UnitView.display_name("charmander", 2) == "Charmeleon" and UnitView.display_name("charmander", 3) == "Charizard" and UnitView.display_name("eevee", 1) == "Eevee", "Evolved and default display names")
	var view := UnitView.new()
	view.set_unit(UnitData.new("charmander", "Charmeleon", "Common", 2))
	check(view.label_text() == "Charmeleon", "Board label is not truncated")
	view.free()
	var previous_width := 0.0
	var colors := [StarBadge.FILL_1, StarBadge.FILL_2, StarBadge.FILL_3]
	for count in range(1, 4):
		var badge := StarBadge.rect(count, Vector2(37.5, 3))
		check(Rect2(0, 0, 75, 75).encloses(badge) and badge.size.x > previous_width, "Star badge fits and grows")
		previous_width = badge.size.x
		check(StarBadge.contrast(colors[count - 1], StarBadge.EDGE) >= 7.0, "Star contrast")
		var p := Vector2(672, 664)
		check(not StarBadge.rect(count, p + Vector2(0, -54)).intersects(CombatView.name_rect(p, UnitView.display_name("charmander", count))), "Combat stars and name do not overlap")
	check(StarBadge.STAR_SIZE >= 15 and StarBadge.OUTLINE >= 2, "Star size and outline")

func _test_hud(main) -> void:
	var hud: BoardHUD = main.hud
	check(not hud.streak_pill.visible, "No starting streak")
	main.economy.record_result("WIN")
	main._refresh_hud()
	check(not hud.streak_pill.visible, "One win hidden")
	main.economy.record_result("WIN")
	main._refresh_hud()
	check(hud.streak_pill.visible and hud.streak_label.text == "Win streak 2" and hud.streak_label.get_theme_color("font_color") == HudStyle.POSITIVE, "Two wins visible")
	main.economy.record_result("LOSS")
	main.economy.record_result("LOSS")
	main._refresh_hud()
	check(hud.streak_pill.visible and hud.streak_label.text == "Loss streak 2" and hud.streak_label.get_theme_color("font_color") == HudStyle.NEGATIVE, "Two losses visible")
	check(hud.streak_pill.get_rect() == Rect2(336, 56, 200, 30), "Streak pill rect")
	for rect in [HudLayout.STAGE, HudLayout.TIMER, HudLayout.DEV]:
		check(not hud.streak_pill.get_rect().intersects(rect), "Streak clear of other HUD")
	check(hud.dev_controls.get_rect() == Rect2(336, 8, 284, 44), "Pinned dev controls")

func _test_fight(main) -> void:
	var view: CombatView = main.combat_view
	check(not view.return_button.visible, "Return hidden before fight")
	main.start_fight()
	main.advance_fight(20)
	check(CombatView.BAR_WIDTH == 70 and CombatView.ALLY_HP_COLOR == Color("#76c442") and CombatView.ENEMY_HP_COLOR == Color("#e76e55"), "HP bar tokens")
	check(CombatView.hp_tick_count(300) == 12 and CombatView.hp_tick_count(60) == 2 and CombatView.hp_tick_count(1000) <= 12, "HP tick limits")
	var banner := view._result_banner_rect()
	var button := view.return_button.get_global_rect()
	check(main.combat.finished and view.return_button.visible, "Finished fight shows result")
	for rect in [banner, button]:
		check(HudLayout.VIEWPORT.encloses(rect) and rect.position.x > 1390 and rect.end.x < 1829 and rect.end.y < 720, "Result in free right column")
		for y in range(6):
			for x in range(8):
				check(not rect.intersects(Rect2(view.center(x, y) - Vector2(37.5, 37.5), Vector2(75, 75))), "Result clear of cell")
	check(banner.size == Vector2(280, 88) and button.size == Vector2(160, 52) and button.get_center().x == banner.get_center().x, "Result and Return geometry")
	check(view.return_button.has_theme_stylebox_override("normal") and view.return_button.get_theme_font_size("font_size") >= 22, "Styled Return button")
