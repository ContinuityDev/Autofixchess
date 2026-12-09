extends SceneTree

var passed := 0
var failed := 0

class IconProbe extends Control:
	func _draw() -> void:
		ItemIcons.draw(self, [], Vector2.ZERO)
		ItemIcons.draw(self, ["unknown", "magnet", "charcoal", "heart_scale"], Vector2.ZERO)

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
	_test_field()
	_test_view()
	_test_abilities()
	_test_positions()
	await _test_geometry()
	await _test_interaction()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _unit(species: String, stars := 1, items: Array = []) -> UnitData:
	var u := UnitData.new(species, species.capitalize(), "Common", stars, 0, 0)
	u.items.assign(items)
	return u

func _stat(v: Dictionary, key: String) -> Dictionary:
	for entry in v.stats:
		if entry.stat == key:
			return entry
	return {}

func _test_field() -> void:
	check(not UnitView.SHOWS_FIELD_STARS and not CombatView.SHOWS_FIELD_STARS, "Field stars disabled")
	for path in ["unit_view", "combat_view"]:
		check(not FileAccess.get_file_as_string("res://scripts/" + path + ".gd").contains("StarBadge.draw("), "No star call " + path)
	check(StarBadge.rect(1, Vector2(37.5, 3)).size.x < StarBadge.rect(3, Vector2(37.5, 3)).size.x and StarBadge.STAR_SIZE >= 15, "Star helper intact")
	check(StarBadge.contrast(StarBadge.FILL_1, StarBadge.EDGE) >= 7, "Star contrast intact")
	check(FileAccess.get_file_as_string("res://scripts/shop_view.gd").contains("▲"), "Shop merge marker remains")
	var column := Vector2(ItemIcons.BADGE, ItemIcons.PITCH * 2 + ItemIcons.BADGE)
	check(Rect2(0,0,75,75).encloses(Rect2(ItemIcons.unit_origin(), column)) and ItemIcons.unit_origin().x > 50, "Board badges inside right edge")
	var p := Vector2(672,664)
	var rect := Rect2(ItemIcons.combat_origin(p), column)
	check(rect.position.x >= p.x + 17 and rect.end.y < p.y + 28, "Combat badges right and above bars")
	check(not rect.intersects(Rect2(p + Vector2(-35,28), Vector2(70,7))) and not rect.intersects(Rect2(p + Vector2(-35,36), Vector2(70,4))), "No combat bar overlap")
	var ids := ["magnet","charcoal","heart_scale","silk_scarf"]
	for i in range(3):
		check(ItemIcons.item_at(ids, Vector2.ZERO, Vector2(9,9 + 17*i)) == ids[i], "Circular badge center")
	check(ItemIcons.item_at(ids, Vector2.ZERO, Vector2.ZERO) == "" and ItemIcons.item_at(ids, Vector2.ZERO, Vector2(9,60)) == "", "Corner and fourth item excluded")
	check(ItemIcons.item_at(["unknown"], Vector2.ZERO, Vector2(9,9)) == "", "Unknown ignored")

func _test_view() -> void:
	var u := _unit("pikachu")
	var v := UnitDetailPanel.view_of_unit(u)
	check(v.name == "Pikachu" and int(v.stars) == 1 and int(v.stages) == 3 and v.rarity == HudStyle.rarity_tier("pikachu"), "Pikachu identity")
	check(v.types == ["ELECTRIC","FAIRY"] and int(v.hp) == 120 and int(v.max_hp) == 120 and int(v.pp) == 0 and int(v.max_pp) == 100, "Pikachu bars and types")
	var expected := {"DEF":4,"ATK":8,"CRIT_CHANCE":12,"AP":0,"RANGE":1,"SPE_DEF":6,"SPEED":54,"CRIT_POWER":1.5,"LUCK":0}
	for key in expected:
		var entry := _stat(v,key)
		check(entry.value == expected[key] and entry.value == entry.base, "Pikachu base " + key)
	check(_stat(v,"CRIT_CHANCE").text == "12%" and _stat(v,"CRIT_POWER").text == "x1.5", "Crit formatting")
	v = UnitDetailPanel.view_of_unit(_unit("charmander",2))
	check(v.name == "Charmeleon" and int(v.hp) == 120 and _stat(v,"ATK").value == 8 and _stat(v,"DEF").value == roundi(3*1.33), "Two-star scaling")
	check(_stat(v,"ATK").value > _stat(v,"ATK").base and _stat(v,"DEF").value > _stat(v,"DEF").base and _stat(v,"SPEED").value == _stat(v,"SPEED").base, "Star modifiers and speed")
	v = UnitDetailPanel.view_of_unit(_unit("charmander",3))
	check(v.name == "Charizard" and int(v.hp) == 220 and _stat(v,"ATK").value == 18, "Three-star scaling")
	for species in ["eevee","magikarp","egg","nest"]:
		v = UnitDetailPanel.view_of_unit(_unit(species))
		check(not v.is_empty() and int(v.stages) == 1 and int(v.stars) == 1, "No merge " + species)
		if species in ["egg","nest"]:
			check(v.ability.is_empty(), "No ability " + species)
	var stat_items := {"magnet":["SPEED",64],"black_glasses":["CRIT_CHANCE",22]}
	for id in stat_items:
		v = UnitDetailPanel.view_of_unit(_unit("pikachu",1,[id]))
		var entry := _stat(v,stat_items[id][0])
		check(entry.value == stat_items[id][1] and entry.value > entry.base, "Buffed " + id)
	v = UnitDetailPanel.view_of_unit(_unit("pikachu",1,["miracle_seed","silk_scarf","mystic_water"]))
	check(int(v.hp) == 135 and int(v.max_hp) == 135 and int(v.shield) == 15 and int(v.pp) == 15 and v.items.size() == 3, "Three item bonuses and full HP")
	for id in ItemData.all_ids():
		if int(ItemData.stats_of(id).get("luck",0)) > 0:
			v = UnitDetailPanel.view_of_unit(_unit("pikachu",1,[id]))
			check(_stat(v,"LUCK").value > 0 and _stat(v,"LUCK").base == 0, "Luck display only")
			break
	var stats := CombatData.load_stats()
	for species in stats:
		if not bool(stats[species].get("enabled",true)):
			continue
		for rank in range(1,4):
			for ids in [[],["magnet","charcoal","heart_scale"]]:
				u = _unit(species,rank,ids)
				v = UnitDetailPanel.view_of_unit(u)
				var independent := CombatModel.new(1,false)
				independent.star_stats = EvolutionData.load_config().star_stats
				var deployed := _unit(species,rank,ids)
				deployed.position_y = 1
				var players: Array[UnitData] = [deployed]
				independent.setup(players,[])
				var e := independent.entities[0]
				var label := "%s %d★ %s" % [species,rank,str(ids)]
				check(int(v.hp) == e.hp and int(v.max_hp) == e.max_hp and int(v.pp) == e.pp and int(v.shield) == e.shield, "Preview bars parity " + label)
				var fields := {"ATK":e.atk,"DEF":e.def,"SPE_DEF":e.spe_def,"SPEED":e.speed,"RANGE":e.range,"AP":e.ap}
				for key in fields:
					check(_stat(v,key).value == fields[key], "Preview stat parity " + key + " " + label)
				check(u.position_y == 0 and u.items == ids and independent.entities.size() == 1, "Preview did not mutate sources " + label)

func _test_abilities() -> void:
	var expected := {
		"pikachu":"Leaps next to the farthest enemy first. Deals 50 special damage to the target. Paralyses the target for 3 s (halves its speed). Scales with AP.",
		"bulbasaur":"Deals 15 special damage to all enemies within 1 cell of the caster. Heals the caster for 50% of the damage dealt. Scales with AP.",
		"abra":"Teleports to the safest cell that still has an enemy in range, then the next basic attack deals 15 extra special damage. Scales with AP.",
		"gastly":"Only hits enemies that are paralysed or fatigued. Deals 25 special damage to all enemies within 8 cells of the caster. Fatigues all enemies for 2 s (they gain half PP). Scales with AP.",
		"eevee":"Gives all allies within 8 cells +2 ATK for the rest of the fight.",
		"magikarp":"Does nothing.",
		"egg":""
	}
	var stats := CombatData.load_stats()
	for species in expected:
		check(UnitDetailPanel.ability_description(species,stats[species].ability) == expected[species], "Pinned ability " + species)
	check(UnitDetailPanel.ability_name(stats.bulbasaur.ability) == "Mega Drain", "Ability title")
	for species in stats:
		var ability: Dictionary = stats[species].ability
		var description := UnitDetailPanel.ability_description(species,ability)
		if ability.type != "none":
			check(not description.is_empty() and not description.contains("{") and not description.contains("}") and not description.contains("%s"), "Complete ability " + species)

func _test_positions() -> void:
	var anchors: Array[Rect2] = [Rect2(0,0,75,75),Rect2(1845,0,75,75),Rect2(0,1005,75,75),Rect2(1845,1005,75,75),Rect2(922,502,75,75)]
	for i in range(8):
		anchors.append(Rect2(634.5+96*i,770.5,75,75))
	for a in anchors:
		for h in [250,520]:
			var dimensions := Vector2(320,h)
			var r := Rect2(UnitDetailPanel.position_for(a,dimensions),dimensions)
			check(Rect2(8,8,1904,1064).encloses(r) and not r.intersects(a), "Position clamped without overlap")
			check(r.position.x < a.position.x if a.end.x+14+320 > 1912 else r.position.x > a.end.x, "Correct horizontal preference")

func _test_geometry() -> void:
	var panel := UnitDetailPanel.new()
	root.add_child(panel)
	var probe := IconProbe.new()
	root.add_child(probe)
	var anchor_rect := Rect2(634.5,770.5,75,75)
	for species in CombatData.load_stats():
		var stages := 1 if species in EvolutionData.load_config().no_merge else 3
		for stars in range(1,stages+1):
			var u := _unit(species,stars,["magnet","charcoal","heart_scale"] if stars == 3 else [])
			panel.show_unit(u,anchor_rect)
			var label := "%s %d" % [species,stars]
			check(panel.visible and panel.size.x == 320 and panel.size.y >= 250 and panel.size.y <= 520, "Panel bounds " + label)
			check(panel.portrait_frame.get_rect() == Rect2(8,8,88,88) and panel.portrait_icon.get_rect() == Rect2(12,12,80,80) and panel.portrait_icon.texture != null, "Portrait geometry " + label)
			check(panel.name_label.get_rect() == Rect2(104,8,176,26) and panel.rarity_label.get_rect() == Rect2(104,36,128,18) and panel.close_button.get_rect() == Rect2(286,6,26,26), "Header geometry " + label)
			var header: Array[Rect2] = [panel.name_label.get_rect(),panel.rarity_label.get_rect(),UnitDetailPanel.STARS_RECT,panel.close_button.get_rect()]
			for icon in panel.type_icons:
				header.append(icon.get_rect())
			for i in range(header.size()):
				for j in range(i+1,header.size()):
					check(not header[i].intersects(header[j]), "Non-overlapping header " + label)
			check(panel.hp_bar.get_rect() == Rect2(8,104,304,18), "HP geometry " + label)
			if species in ["egg","nest"]:
				check(panel.pp_bar == null and panel.ability_footer == null, "Passive sections omitted " + label)
			else:
				check(panel.pp_bar != null and panel.pp_bar.get_rect() == Rect2(8,126,304,18), "PP geometry " + label)
				check(panel.ability_footer.get_rect().position.x == 0 and panel.ability_footer.size.x == 320 and is_equal_approx(panel.ability_footer.get_rect().end.y,panel.size.y), "Flush ability footer " + label)
			var y := 130 if panel.pp_bar == null else 152
			check(panel.stat_cells.size() == 9, "Nine stats " + label)
			var order := ["DEF","ATK","CRIT_CHANCE","AP","RANGE","SPE_DEF","SPEED","CRIT_POWER","LUCK"]
			for i in range(order.size()):
				var key: String = order[i]
				var cell: Panel = panel.stat_cells[key]
				var expected := Rect2(8+62*(i if i<5 else i-5),y+(0 if i<5 else 36),56,68 if key=="RANGE" else 32)
				check(cell.get_rect() == expected and Rect2(Vector2.ZERO,panel.size).encloses(cell.get_rect()), "Stat cell " + key + " " + label)
				check(panel.stat_icons[key].texture != null and not panel.stat_labels[key].text.is_empty(), "Stat icon and text " + key)
			check(panel.item_rows.size() == u.items.size(), "Item row count " + label)
			for i in range(panel.item_rows.size()):
				check(panel.item_rows[i].get_rect() == Rect2(8,y+68+8+28*i,304,26), "Item row geometry " + label)
			check(panel.star_icons.size() == stages, "Family stage icons " + label)
			for i in range(panel.star_icons.size()):
				var path := "res://assets/ui/detail/" + ("star.png" if i<stars else "star_empty.png")
				check(panel.star_icons[i].texture.resource_path == path and panel.star_icons[i].get_rect() == Rect2(104+18*i,60,16,16), "Filled/empty star " + label)
	panel.show_unit(_unit("pikachu",1,["magnet"]),anchor_rect)
	check(panel.stat_labels.SPEED.get_theme_color("font_color") == HudStyle.POSITIVE and panel.stat_labels.ATK.get_theme_color("font_color") == Color.WHITE, "Buff and neutral colors")
	var e := UnitDetailPanel.preview(_unit("pikachu"))
	e.speed -= 1
	panel.show_entity(e,anchor_rect)
	check(panel.stat_labels.SPEED.get_theme_color("font_color") == HudStyle.NEGATIVE, "Nerfed color")
	var hp_node := panel.hp_bar
	e.hp -= 10
	e.pp += 7
	e.shield = 15
	panel.refresh()
	check(panel.hp_bar == hp_node and panel.hp_bar.value == e.hp and panel.hp_bar.extra == 15 and panel.pp_bar.value == 7, "Live values update in place")
	await process_frame
	panel.free()
	probe.free()

func _press(point: Vector2, button := MOUSE_BUTTON_RIGHT) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = true
	return event

func _test_interaction() -> void:
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = false
	root.add_child(main)
	var board: BoardView = main.board
	var panel: UnitDetailPanel = main.unit_detail
	var p := board.cell_center(0,0)
	var q := board.cell_center(1,0)
	check(not panel.is_open(), "Initially closed")
	check(main.handle_inspect_input(_press(p)) and panel.target_kind == "unit" and panel.target_id == "pikachu", "Right-click bench opens")
	check(not main.handle_inspect_input(_press(panel.get_global_rect().get_center(),MOUSE_BUTTON_LEFT)) and panel.is_open(), "Inside panel remains open")
	check(main.handle_inspect_input(_press(p)) and not panel.is_open(), "Right-click same closes")
	main.handle_inspect_input(_press(q))
	check(main.handle_inspect_input(_press(p)) and panel.target_id == "pikachu", "Switch target")
	check(not main.handle_inspect_input(_press(Vector2(400,500))) and not panel.is_open(), "Empty right click closes")
	main.handle_inspect_input(_press(p))
	check(not main.handle_inspect_input(_press(p,MOUSE_BUTTON_LEFT)) and not panel.is_open(), "Left press not consumed")
	board._gui_input(_press(p,MOUSE_BUTTON_LEFT))
	check(board.dragging_id == "pikachu", "Drag still works")
	check(not main.handle_inspect_input(_press(q)) and not panel.is_open(), "Inspect ignored while dragging")
	board.cancel_drag()
	main._input(_press(p))
	check(panel.is_open(), "Global input opens")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	main.inventory.select(0)
	main._unhandled_input(esc)
	check(not panel.is_open() and main.inventory.selected_index == 0, "Escape closes panel before clearing inventory")
	main._unhandled_input(esc)
	check(main.inventory.selected_index == -1, "Second Escape clears inventory")
	main.handle_inspect_input(_press(p))
	panel.close_button.pressed.emit()
	check(not panel.is_open(), "Close button")
	main.inventory.select(0)
	check(not main.handle_inspect_input(_press(p)) and not panel.is_open(), "Targeting suppresses inspection")
	board._gui_input(_press(p))
	check(main.inventory.selected_index == -1, "Right click cancels targeting")
	main.inventory.select(0)
	main.handle_inspect_input(_press(p,MOUSE_BUTTON_LEFT))
	board._gui_input(_press(p,MOUSE_BUTTON_LEFT))
	check(board.model.get_unit("pikachu").items == ["magnet"], "Equip still works")
	main.inventory.select(0)
	main._unhandled_input(esc)
	check(main.inventory.selected_index == -1, "Escape still clears inventory")
	# Check all eight bench positions, including two empty slots filled for this test.
	board.spawn_demo_unit("eevee")
	board.spawn_demo_unit("geodude")
	for x in range(8):
		panel.close()
		var point := board.cell_center(x,0)
		check(main.handle_inspect_input(_press(point)) and panel.is_open(), "Bench " + str(x))
		check(Rect2(8,8,1904,1064).encloses(panel.get_global_rect()) and not panel.get_global_rect().intersects(panel.anchor), "Real panel clamp")
	panel.close()
	main.handle_inspect_input(_press(q))
	board.model.sell("bulbasaur")
	main._process(0.0)
	check(not panel.is_open(), "Sold target closes")
	var charm_point := board.cell_center(2,0)
	main.handle_inspect_input(_press(charm_point))
	var original := board.model.get_unit("charmander")
	board.model.remove_unit("charmander")
	var replacement := _unit("charmander",2)
	replacement.position_x = 2
	board.model.add_unit(replacement)
	board.refresh()
	main._process(0.0)
	check(original != replacement and not panel.is_open(), "Replaced target closes even with same ID")
	board.place_unit("pikachu",3,3)
	var field := board.cell_center(3,3)
	check(main.handle_inspect_input(_press(field)) and panel.target_id == "pikachu", "Battle row inspect")
	board.model.get_unit("pikachu").items.assign(["silk_scarf"])
	main.start_fight()
	check(not panel.is_open(), "Fight start closes")
	main.advance_fight(100)
	var combat: CombatModel = main.combat
	var ally := combat.entities[0]
	var enemy := combat.entities[1]
	var cv: CombatView = main.combat_view
	cv.sync_animation()
	var ally_pos := CombatView.screen_pos(cv.visual_of(ally).grid)
	var enemy_pos := CombatView.screen_pos(cv.visual_of(enemy).grid)
	check(cv.entity_at(ally_pos) == ally and cv.entity_at(Vector2(100,100)) == null, "Living visual hit-test")
	check(main.handle_inspect_input(_press(ally_pos)) and panel.target_kind == "entity" and panel.view.is_ally and panel.hp_bar.color == CombatView.ALLY_HP_COLOR and panel.hp_bar.extra == 15 and panel.hp_bar.text.ends_with("(+15)"), "Ally shield inspect")
	check(panel.view.ability.name == "Nuzzle", "Entity ability")
	panel.close()
	check(main.handle_inspect_input(_press(enemy_pos)) and not panel.view.is_ally and panel.hp_bar.color == CombatView.ENEMY_HP_COLOR, "Enemy inspect")
	var previous_node := panel.hp_bar
	main.advance_fight(1000)
	panel.refresh()
	check(panel.hp_bar.value == enemy.hp and panel.pp_bar.value == enemy.pp and panel.hp_bar.extra == enemy.shield and panel.hp_bar == previous_node, "Live enemy stats")
	enemy.hp = 0
	panel.refresh()
	check(panel.is_open() and not panel.view.alive and panel.hp_bar.value == 0 and panel.name_label.text.ends_with("(KO)") and panel.name_label.get_theme_color("font_color") == HudStyle.MUTED, "KO retained")
	panel.close()
	cv.sync_animation()
	enemy_pos = CombatView.screen_pos(cv.visual_of(enemy).grid)
	check(cv.entity_at(enemy_pos) != enemy, "Dead entity not hit-testable")
	check(main.handle_inspect_input(_press(board.cell_center(2,0))) and panel.target_kind == "unit", "Bench inspect during fight")
	main.end_fight()
	check(not panel.is_open(), "Fight end closes")
	await process_frame
	main.free()
