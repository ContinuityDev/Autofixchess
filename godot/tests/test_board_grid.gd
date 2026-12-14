extends SceneTree
# Board grid polish: the cell grid is hidden when idle (pick phase and fights) and
# shows only while a unit is dragged, like PAC's drop spots (shown on dragstart,
# hidden on drop / dragend). Drags are simulated with the board's own input handler.

var passed: int = 0
var failed: int = 0

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("FAIL ", message)
		push_error(message)

func _initialize() -> void:
	call_deferred("_run")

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

func _press(board: BoardView, cell: Vector2i) -> void:
	board._gui_input(_button(board.cell_center(cell.x, cell.y), true))

func _move(board: BoardView, point: Vector2) -> void:
	board._gui_input(_motion(point))

func _release(board: BoardView, point: Vector2) -> void:
	board._gui_input(_button(point, false))

func _free_bench(bm: BoardModel) -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if bm.get_unit_at(x, 0) == null:
			return x
	return -1

func _new_main():
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.carousel_mode = CarouselModel.MODE_OFF
	main.pve_mode = PveModel.MODE_OFF
	main.additional_picks_mode = AdditionalPicksModel.MODE_OFF
	main.area_selection_enabled = false
	root.add_child(main)
	main.set_process(false)
	await process_frame
	return main

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	var main = await _new_main()
	var board: BoardView = main.board
	var bm: BoardModel = board.model
	check(board.has_method("grid_visible"), "BoardView.grid_visible exists")
	check(bm.phase == BoardModel.PHASE_PICK, "starts in pick phase")

	# 0. The drawing itself: _draw paints the cell fills/outlines (_draw_cell) only
	# inside `if grid_visible():`. Headless runs cannot read pixels, so the source is
	# checked here; the windowed screenshots confirm the pixels.
	var source: String = FileAccess.get_file_as_string("res://scripts/board_view.gd")
	var draw_start: int = source.find("func _draw() -> void:")
	var draw_end: int = source.find("func _draw_cell(")
	check(draw_start >= 0 and draw_end > draw_start, "_draw and _draw_cell found")
	var body: String = source.substr(draw_start, draw_end - draw_start)
	var gate: int = body.find("if grid_visible():")
	check(gate >= 0, "_draw gates the grid on grid_visible()")
	var calls: int = 0
	var at: int = body.find("_draw_cell(")
	while at >= 0:
		calls += 1
		check(gate >= 0 and at > gate, "_draw_cell call %d is inside the grid_visible gate" % calls)
		var line_start: int = body.rfind("\n", at) + 1
		var indent: int = at - line_start
		var gate_line: int = body.rfind("\n", gate) + 1
		check(indent > gate - gate_line, "_draw_cell call %d is indented under the gate" % calls)
		at = body.find("_draw_cell(", at + 1)
	check(calls == 2, "two _draw_cell loops (battle rows and bench)")
	check(body.find("drop markers") > gate, "drop markers still drawn while dragging")

	# 1. Idle pick phase: hidden.
	check(not board.grid_visible(), "pick idle: grid hidden")

	# 2. Drag a bench unit onto the board: visible during the drag, hidden after the drop.
	var pikachu: UnitData = bm.get_unit("pikachu")
	check(pikachu != null and pikachu.position_y == 0, "pikachu on the bench")
	_press(board, Vector2i(pikachu.position_x, pikachu.position_y))
	check(board.dragging_id == "pikachu", "press starts the drag")
	check(board.grid_visible(), "pick drag from bench: grid visible")
	_move(board, board.cell_center(3, 2))
	check(board.grid_visible(), "pick drag over the board: grid visible")
	_release(board, board.cell_center(3, 2))
	check(board.dragging_id.is_empty(), "drop ends the drag")
	check(pikachu.position_x == 3 and pikachu.position_y == 2, "pikachu placed at 3,2")
	check(not board.grid_visible(), "pick after drop on board: grid hidden")

	# 3. Drag between board cells.
	_press(board, Vector2i(3, 2))
	check(board.dragging_id == "pikachu" and board.grid_visible(), "pick drag between cells: grid visible")
	_move(board, board.cell_center(4, 1))
	_release(board, board.cell_center(4, 1))
	check(pikachu.position_x == 4 and pikachu.position_y == 1, "pikachu moved to 4,1")
	check(not board.grid_visible(), "pick after move: grid hidden")

	# 4. Drag off the board back to the bench.
	_press(board, Vector2i(4, 1))
	check(board.grid_visible(), "pick drag off the board: grid visible")
	var bench_x := _free_bench(bm)
	check(bench_x >= 0, "a free bench cell")
	_move(board, board.cell_center(bench_x, 0))
	_release(board, board.cell_center(bench_x, 0))
	check(pikachu.position_x == bench_x and pikachu.position_y == 0, "pikachu back on the bench")
	check(not board.grid_visible(), "pick after drop on bench: grid hidden")

	# 5. Cancel: cancel_drag (used by fight start/end, area selection and egg drops).
	_press(board, Vector2i(pikachu.position_x, 0))
	_move(board, board.cell_center(2, 2))
	check(board.grid_visible(), "drag before cancel: grid visible")
	board.cancel_drag()
	check(board.dragging_id.is_empty() and pikachu.position_y == 0, "cancel keeps the unit on the bench")
	check(not board.grid_visible(), "after cancel: grid hidden")

	# 6. Release outside every cell: the unit returns, the grid hides.
	_press(board, Vector2i(pikachu.position_x, 0))
	_move(board, Vector2(300, 300))
	check(board.grid_visible(), "drag outside the board: grid visible")
	_release(board, Vector2(300, 300))
	check(board.dragging_id.is_empty() and pikachu.position_y == 0, "release outside keeps the unit")
	check(not board.grid_visible(), "after release outside: grid hidden")

	# 7. Sell: drop on the sell zone.
	if board.sell_zone != null:
		_press(board, Vector2i(pikachu.position_x, 0))
		check(board.grid_visible(), "drag before selling: grid visible")
		var sell_point: Vector2 = board.get_global_transform().affine_inverse() * board.sell_zone.get_global_rect().get_center()
		_move(board, sell_point)
		_release(board, sell_point)
		check(bm.get_unit("pikachu") == null, "pikachu sold")
		check(not board.grid_visible(), "after selling: grid hidden")

	# 8. Fight: hidden when idle; a bench drag shows it; the drop hides it.
	main.economy.round_number = 6
	main.start_fight()
	check(bm.phase == BoardModel.PHASE_FIGHT, "fight started")
	check(not board.grid_visible(), "fight idle: grid hidden")
	var bench_id := ""
	for x in range(BoardModel.BOARD_WIDTH):
		var u: UnitData = bm.get_unit_at(x, 0)
		if u != null and u.can_be_placed:
			bench_id = u.id
			break
	if bench_id.is_empty():
		for x in range(BoardModel.BOARD_WIDTH):
			if bm.get_unit_at(x, 0) != null:
				bench_id = bm.get_unit_at(x, 0).id
				break
	check(not bench_id.is_empty(), "a bench unit during the fight")
	var bu: UnitData = bm.get_unit(bench_id)
	_press(board, Vector2i(bu.position_x, 0))
	check(board.dragging_id == bench_id, "fight bench drag starts")
	check(board.grid_visible(), "fight drag: grid visible")
	_move(board, board.cell_center(7, 0))
	_release(board, board.cell_center(7, 0))
	check(board.dragging_id.is_empty(), "fight drop ends the drag")
	check(not board.grid_visible(), "fight after drop: grid hidden")
	while main.is_fight_running():
		main.advance_fight(20)
	main.end_fight()
	await process_frame
	check(bm.phase == BoardModel.PHASE_PICK, "back to pick")
	check(not board.grid_visible(), "pick after fight: grid hidden")
	main.queue_free()
	await process_frame

	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
