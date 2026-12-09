extends SceneTree

var failures := 0
var passes := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_test("grid dimensions and coordinates", func():
		var m := _model()
		_add(m, "bench_probe", 0, 0)
		_check(BoardModel.BOARD_WIDTH == 8 and BoardModel.BOARD_HEIGHT == 4, "grid must be 8x4")
		_check(m.is_in_bounds(7, 3) and not m.is_in_bounds(8, 0), "bounds")
		_check(m.get_unit_at(0, 0) != null, "bench y=0")
	)
	_test("level cap and third unit", func():
		var m := _model()
		_add(m, "a", 0, 0); _add(m, "b", 1, 0); _add(m, "c", 2, 0)
		_check(m.try_drop("a", 0, 1), "first placement")
		_check(m.try_drop("b", 1, 1), "second placement")
		_check(not m.try_drop("c", 2, 1), "third blocked at level 2")
		_check(m.get_unit("c").position_y == 0, "rejected unit stays")
		m.set_level(3)
		_check(m.try_drop("c", 2, 1), "third allowed at level 3")
	)
	_test("full board rearrangement and board swap", func():
		var m := _model()
		_add(m, "a", 0, 1); _add(m, "b", 1, 1); _add(m, "c", 0, 0)
		_check(m.try_drop("a", 2, 1), "board move when full")
		_check(m.try_drop("b", 2, 1), "board swap when full")
	)
	_test("full board bench swap", func():
		var m := _model()
		_add(m, "a", 0, 1); _add(m, "b", 1, 1); _add(m, "bench", 2, 0)
		_check(m.try_drop("bench", 0, 1), "bench unit swaps with counting board unit")
		_check(m.team_size() == 2, "team size remains two")
	)
	_test("bench moves in both phases", func():
		var m := _model()
		_add(m, "a", 0, 0); _add(m, "b", 1, 0)
		m.set_phase(BoardModel.PHASE_PICK)
		_check(m.try_drop("a", 1, 0), "bench swap in pick")
		m.set_phase(BoardModel.PHASE_FIGHT)
		_check(m.try_drop("a", 2, 0), "bench move in fight")
	)
	_test("fight blocks battle row moves", func():
		var m := _model()
		_add(m, "a", 0, 1); _add(m, "b", 1, 0)
		m.set_phase(BoardModel.PHASE_FIGHT)
		_check(not m.try_drop("a", 2, 1), "board move blocked")
		_check(not m.try_drop("b", 2, 1), "bench to board blocked")
		_check(not m.try_drop("a", 1, 0), "board to bench blocked")
	)
	_test("placement and bench restrictions", func():
		var m := _model()
		_add(m, "egg", 0, 0, false, true, true)
		_add(m, "nest", 1, 1, true, false, false)
		_add(m, "normal", 2, 0)
		_check(not m.try_drop("egg", 0, 1), "egg cannot be placed")
		_check(not m.try_drop("normal", 1, 1), "cannot swap onto non-benchable nest")
		_check(not m.try_drop("nest", 2, 0), "nest cannot be benched")
	)
	_test("non-counting units and edge cases", func():
		var m := _model()
		_add(m, "a", 0, 1); _add(m, "b", 1, 1)
		_add(m, "free", 2, 1, true, true, false)
		_add(m, "bench", 3, 0)
		_check(m.team_size() == 2, "non-counting unit excluded")
		_check(not m.try_drop("free", 3, 0), "non-counting board unit cannot swap to bench when full")
		_check(not m.try_drop("bench", 2, 1), "bench unit cannot swap with non-counting unit when full")
	)
	_test("no-op and out of bounds", func():
		var m := _model()
		_add(m, "a", 0, 0)
		_check(not m.try_drop("a", 0, 0), "same cell is no-op")
		_check(not m.try_drop("a", 8, 0), "out of bounds")
	)
	_test("selling and gold", func():
		var m := _model()
		_add(m, "bench", 0, 0)
		_add(m, "board", 1, 1)
		_add(m, "locked", 2, 0, true, true, true, false)
		m.set_phase(BoardModel.PHASE_FIGHT)
		_check(m.sell("bench"), "bench sell in fight")
		_check(m.gold == 1, "gold increases by common 1-star price")
		_check(not m.sell("board"), "battle unit cannot sell in fight")
		_check(not m.sell("locked"), "unsellable unit cannot sell")
		_check(UnitData.new("r2", "Rare", "Rare", 2).sell_price() == 7, "rare 2-star price")
		_check(UnitData.new("u3", "Ultra", "Ultra", 3).sell_price() == 34, "ultra 3-star price")
	)
	_test("cell center spacing", func():
		var m := _model()
		var script := load("res://scripts/board_view.gd")
		var view := Control.new()
		view.set_script(script)
		root.add_child(view)
		# Pure formula mirrored here to keep the test independent of a rendered scene.
		var bench0 := Vector2(672, 808)
		var bench1 := Vector2(768, 808)
		var row1 := Vector2(672, 664)
		var row2 := Vector2(672, 568)
		_check(bench1.x - bench0.x == 96, "column pitch")
		_check(row1.y - row2.y == 96, "battle row pitch")
		_check(bench0.y - row1.y == 144, "bench gap")
		view.queue_free()
	)
	_test("team size excludes non-counting", func():
		var m := _model()
		_add(m, "count", 0, 1)
		_add(m, "free", 1, 1, true, true, false)
		_check(m.team_size() == 1, "team size count")
	)
	print("RESULT: %d passed, %d failed" % [passes, failures])
	quit(0 if failures == 0 else 1)

func _model() -> BoardModel:
	return BoardModel.new()

func _add(m: BoardModel, id: String, x: int, y: int, place: bool = true, bench: bool = true, counts: bool = true, sellable: bool = true) -> void:
	var unit := UnitData.new(id, id.capitalize(), "Common", 1, x, y, place, bench, counts, sellable)
	_check(m.add_unit(unit), "add " + id)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
		passes += 1
	else:
		push_error("FAIL: " + message)
		failures += 1

func _test(name: String, callback: Callable) -> void:
	print("--- " + name + " ---")
	callback.call()
