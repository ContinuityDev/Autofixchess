extends SceneTree
# Polish 3 regression suite (headless).
#  1. Held items are loose icons: the dock has no panel or title.
#  2. Items are dragged: onto a unit to equip, onto another component to craft; bad drops slide back.
#  4. HP and PP bars on the field are 10% taller (7 -> 7.7, 4 -> 4.4).
#  5. Six more PAC dungeon maps are selectable starting zones.
#  6. No cell grid or tile overlay during a fight, whether it starts normally, from the phase timer
#     while a board unit is being dragged, or while a bench unit is being dragged. The only grid in a
#     fight is a genuine bench drag, and ending a drag at the phase change cancels it cleanly.
# Headless runs cannot read pixels, so drawing is checked on the draw source and on grid_visible();
# the 1920x1080 windowed screenshots confirm the pixels.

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
	_test_bars()
	_test_areas()
	_test_craft_model()
	await _test_dock()
	await _test_fight_grid_normal()
	await _test_fight_grid_middrag()
	_test_grid_sources()
	_test_pins()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _button(point: Vector2, pressed: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = point
	return e

func _motion(point: Vector2) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = point
	return e

func _source(path: String) -> String:
	return FileAccess.get_file_as_string("res://" + path)

func _new_main(timers: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	if timers:
		main.phase_timers_mode = StageTimerModel.MODE_ON
	root.add_child(main)
	main.set_process(false)
	await process_frame
	return main

func _test_bars() -> void:
	check(is_equal_approx(CombatView.HP_BAR_HEIGHT, 7.7), "HP bar is 7.7 px (7 + 10%)")
	check(is_equal_approx(CombatView.PP_BAR_HEIGHT, 4.4), "PP bar is 4.4 px (4 + 10%)")
	var src := _source("scripts/combat_view.gd")
	check(src.contains("PP_COLOR, PP_BAR_HEIGHT") and src.contains("HP_BAR_HEIGHT, Color(\"#303030\")"), "Both bars use the new heights")
	check(src.contains("HP_BAR_HEIGHT - 2"), "HP tick marks follow the bar height")
	check(src.contains("p + Vector2(-35, 36)"), "PP bar keeps its y offset under the HP bar")

func _test_areas() -> void:
	var config := AreaData.load_config()
	check(not config.is_empty() and AreaData.validate(config), "areas.json validates")
	var ids: Array = []
	for entry in config.get("areas", []):
		ids.append(str(entry.id))
		check(ResourceLoader.exists(str(entry.background), "Texture2D") and ResourceLoader.exists(str(entry.preview), "Texture2D"), "Area art loads: " + str(entry.id))
	for id in ["beach_cave", "mt_blaze", "forest_path", "murky_cave", "craggy_coast", "waterfall_cave"]:
		check(ids.has(id), "New zone present: " + id)
	check(ids.size() == 14, "14 zones in total")
	var seen := {}
	for id in ids:
		check(not seen.has(id), "Unique zone id " + str(id))
		seen[id] = true

func _test_craft_model() -> void:
	var inv := InventoryModel.new()
	var pair: Array = []
	var comps: Array = ItemData.load_config().get("components", [])
	for a in comps:
		for b in comps:
			if pair.is_empty() and a != b and not ItemData.combine(a, b).is_empty():
				pair = [a, b]
	check(pair.size() == 2, "A craftable pair exists")
	inv.add(pair[0])
	inv.add("heart_scale")
	inv.add(pair[1])
	var made := inv.craft(0, 2)
	check(made.ok and made.item == ItemData.combine(pair[0], pair[1]), "Two components craft")
	check(inv.items.size() == 2 and inv.items[0] == made.item and inv.items[1] == "heart_scale", "Result takes the lower slot, both parts are consumed")
	var again := inv.craft(0, 1)
	check(not again.ok and inv.items.size() == 2, "A crafted item cannot be crafted again")
	check(not inv.craft(0, 0).ok and not inv.craft(-1, 1).ok and not inv.craft(0, 9).ok, "Same slot and bad indices change nothing")

func _test_dock() -> void:
	var main = await _new_main()
	var dock: ItemDock = main.item_dock
	var inv: InventoryModel = main.inventory
	# 1. Loose icons: no panel or title.
	var src := _source("scripts/item_dock.gd")
	check(not src.contains("HudStyle.panel(") and not src.contains("Items\""), "Dock source draws no panel or title")
	for child in dock.get_children():
		check(child == dock.tooltip or not (child is Panel or child is PanelContainer), "Dock has no panel child (the hover tooltip aside)")
	for i in range(10):
		var box := dock.slot_buttons[i].get_theme_stylebox("normal") as StyleBoxFlat
		check(box.bg_color.a == 0.0 and box.border_width_left == 0, "Unselected slot is transparent and borderless")
	dock.slot_buttons[0].pressed.emit()
	var sel := dock.slot_buttons[0].get_theme_stylebox("normal") as StyleBoxFlat
	check(sel.border_color == HudStyle.GOLD and sel.border_width_left > 0, "Selected slot has the gold border")
	inv.clear_selection()
	# 2. Dragging: equip on a unit.
	var board: BoardView = main.board
	check(inv.items.size() >= 2, "Starting items present")
	var first: String = inv.items[0]
	var unit: UnitData = board.model.get_unit("pikachu")
	var unit_point: Vector2 = board.get_global_transform() * board.cell_center(unit.position_x, unit.position_y)
	var slot_point: Vector2 = dock.slot_buttons[0].get_global_rect().get_center()
	check(dock.begin_drag(0, slot_point), "Drag starts on an item")
	check(not dock.is_dragging(), "Not dragging until the pointer moves")
	dock.move_drag(slot_point + Vector2(2, 1))
	check(not dock.is_dragging(), "Below the threshold it is still a click")
	dock.move_drag(unit_point)
	check(dock.is_dragging() and dock.dragged_item() == first and dock.drag_ghost != null, "Drag shows a ghost icon")
	check(dock.end_drag(unit_point), "Dropping on a unit equips")
	check(unit.items.has(first) and not inv.items.has(first) or inv.items.count(first) < 1 + unit.items.count(first), "Item moved to the unit")
	check(dock.drag_index == -1 and dock.drag_ghost == null, "Drag state cleared after drop")
	# Invalid drop: empty ground. The item stays in the inventory.
	var before: Array = inv.items.duplicate()
	var empty_point: Vector2 = board.get_global_transform() * board.cell_center(7, 5)
	dock.begin_drag(0, dock.slot_buttons[0].get_global_rect().get_center())
	dock.move_drag(empty_point)
	check(not dock.end_drag(empty_point) and inv.items == before, "Invalid drop leaves the inventory unchanged")
	check(dock.last_drop.get("target", "") == "unit" and not bool(dock.last_drop.get("ok", true)), "Invalid drop is reported")
	# Cancel with a right click or cancel_drag.
	dock.begin_drag(0, dock.slot_buttons[0].get_global_rect().get_center())
	dock.move_drag(empty_point)
	dock.cancel_drag()
	check(not dock.is_dragging() and dock.drag_ghost == null and inv.items == before, "Cancelled drag changes nothing")
	# Craft by dropping a component on another component.
	var inv2 := inv
	inv2.items.clear()
	var comps: Array = ItemData.load_config().get("components", [])
	var pair: Array = []
	for a in comps:
		for b in comps:
			if pair.is_empty() and a != b and not ItemData.combine(a, b).is_empty():
				pair = [a, b]
	inv2.add(pair[0])
	inv2.add(pair[1])
	dock.refresh()
	var p0: Vector2 = dock.slot_buttons[0].get_global_rect().get_center()
	var p1: Vector2 = dock.slot_buttons[1].get_global_rect().get_center()
	dock.begin_drag(0, p0)
	dock.move_drag(p1)
	check(dock.tooltip.visible, "Craft preview shows over a second component")
	check(dock.end_drag(p1), "Dropping a component on a component crafts")
	check(inv2.items == [ItemData.combine(pair[0], pair[1])], "Crafted item replaces both parts")
	main.queue_free()
	await process_frame

func _test_fight_grid_normal() -> void:
	var main = await _new_main()
	var board: BoardView = main.board
	var bm: BoardModel = board.model
	bm.level = 6
	board.place_unit("bulbasaur", 2, 2)
	await process_frame
	check(not board.grid_visible(), "Planning, idle: no grid")
	main.economy.round_number = 6
	main.start_fight()
	await process_frame
	check(main.is_fight_running(), "Fight started")
	check(not board.grid_visible() and board.dragging_id.is_empty(), "Fight start, normal: no grid")
	for i in range(15):
		main.advance_fight(20)
		await process_frame
	check(not board.grid_visible(), "Mid fight, normal: no grid")
	check(not _source("scripts/combat_view.gd").contains("range(6)"), "Fight layer loops over no cells")
	main.queue_free()
	await process_frame

func _test_fight_grid_middrag() -> void:
	# A. The phase timer runs out while a BOARD unit is held: the drag is cancelled, no grid shows.
	var main = await _new_main(true)
	var board: BoardView = main.board
	var bm: BoardModel = board.model
	bm.level = 6
	board.place_unit("bulbasaur", 2, 2)
	await process_frame
	main.economy.round_number = 6
	var u: UnitData = bm.get_unit("bulbasaur")
	board._gui_input(_button(board.cell_center(u.position_x, u.position_y), true))
	board._gui_input(_motion(board.cell_center(3, 2) + Vector2(10, 6)))
	check(board.dragging_id == "bulbasaur" and board.grid_visible(), "Planning drag shows the grid")
	check(main.stage_timer != null, "Phase timer is on for this scenario")
	main.stage_timer.advance(main.stage_timer.remaining + 1.0)
	await process_frame
	check(bm.phase != BoardModel.PHASE_PICK, "Timer expiry starts the fight")
	check(board.dragging_id.is_empty() and not board.grid_visible(), "Board drag cancelled at fight start: no grid")
	check(board.sell_zone == null or not board.sell_zone.visible, "Sell zone hidden at fight start")
	check(board.drag_position == BoardView.NO_DRAG_POSITION, "Drag position reset at fight start")
	var view := board.unit_nodes.get("bulbasaur") as UnitView
	check(view == null or not view.is_dragged, "Held unit view is no longer in drag state")
	# Releasing the stale button afterwards must not drop or restart anything.
	board._gui_input(_motion(board.cell_center(5, 2)))
	board._gui_input(_button(board.cell_center(5, 2), false))
	await process_frame
	check(not board.grid_visible() and board.dragging_id.is_empty(), "Late release after fight start: still no grid")
	main.queue_free()
	await process_frame
	# B. The timer runs out while a BENCH unit is held: same.
	main = await _new_main(true)
	board = main.board
	bm = board.model
	bm.level = 6
	board.place_unit("bulbasaur", 2, 2)
	await process_frame
	main.economy.round_number = 6
	var bench_x := -1
	for x in range(BoardModel.BOARD_WIDTH):
		var bu: UnitData = bm.get_unit_at(x, 0)
		if bu != null and bu.can_be_placed:
			bench_x = x
			break
	check(bench_x >= 0, "A bench unit exists")
	if bench_x >= 0:
		board._gui_input(_button(board.cell_center(bench_x, 0), true))
		board._gui_input(_motion(board.cell_center(3, 1)))
		check(board.grid_visible(), "Planning bench drag shows the grid")
		main.stage_timer.advance(main.stage_timer.remaining + 1.0)
		await process_frame
		check(bm.phase != BoardModel.PHASE_PICK, "Timer expiry starts the fight (bench drag)")
		check(board.dragging_id.is_empty() and not board.grid_visible(), "Bench drag cancelled at fight start: no grid")
		# A genuine bench drag during the fight does show the drop grid, and only while held.
		var fight_bench_x := -1
		for x in range(BoardModel.BOARD_WIDTH):
			var fu: UnitData = bm.get_unit_at(x, 0)
			if fu != null and fu.can_be_placed:
				fight_bench_x = x
				break
		if fight_bench_x >= 0:
			board._gui_input(_button(board.cell_center(fight_bench_x, 0), true))
			check(board.grid_visible(), "Genuine bench drag during a fight shows the grid")
			board._gui_input(_button(board.cell_center(fight_bench_x, 0), false))
			check(not board.grid_visible(), "...and it hides again on release")
	main.queue_free()
	await process_frame

func _test_grid_sources() -> void:
	# Nothing else may paint cells: the fight layer, the weather, the item effects and the area code
	# never draw an 8x6 cell loop, and the Ground synergy ("dig depth") is a stat scale, not a visual.
	for path in ["scripts/combat_view.gd", "scripts/weather_layer.gd", "scripts/item_effect_layer.gd", "scripts/area_picker_view.gd", "scripts/area_model.gd", "scripts/main.gd"]:
		var src := _source(path)
		if src.is_empty():
			continue
		check(not (src.contains("range(BoardModel.BOARD_WIDTH)") and src.contains("draw_rect") and src.contains("range(6)")), "No cell loop drawn in " + path)
	var board_src := _source("scripts/board_view.gd")
	check(board_src.contains("if grid_visible()"), "BoardView paints the grid only when grid_visible()")
	var combat_src := _source("scripts/combat_model.gd")
	check(combat_src.contains("ground_depth") and not combat_src.contains("draw_"), "Ground depth is a stat scale with no drawing")

func _test_pins() -> void:
	var hashes := {
		"scripts/combat_view.gd":"87ec92758204c144f7f504b4ced36aeaa35dff154eb910e1f066afb2072b3200",
		"scripts/item_dock.gd":"2134d8887b5e32feb0b9526f0cadecd323a4d43d52396be8bac5255002d563ad",
		"scripts/inventory_model.gd":"54e5bf0244daf18bdfbc54c318c927b6fba0455fb491478c77684e58b4bddeba",
		"scripts/main.gd":"2ae5a324cde64c7413d3b5a444bf76a13b854504f243de4ed745d8c9f4c9db0d",
		"data/areas.json":"f1b3de6478213f8e56d05110a2563f0277367e0b04fc939ef299c0b334ee3cbf",
	}
	for path in hashes:
		check(FileAccess.get_sha256("res://" + path) == hashes[path], "Pinned SHA " + path)
