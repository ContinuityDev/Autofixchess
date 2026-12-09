extends RefCounted
class_name BoardModel

signal unit_sold(unit: UnitData)

const BOARD_WIDTH := 8
const BOARD_HEIGHT := 4
const PHASE_PICK := "PICK"
const PHASE_FIGHT := "FIGHT"
const MAX_LEVEL := 9

var level: int = 2
var phase: String = PHASE_PICK
var gold: int = 0
var units: Dictionary = {} # id -> UnitData

func add_unit(unit: UnitData) -> bool:
	if unit == null or unit.id.is_empty() or units.has(unit.id):
		return false
	if not is_in_bounds(unit.position_x, unit.position_y):
		return false
	if get_unit_at(unit.position_x, unit.position_y) != null:
		return false
	units[unit.id] = unit
	return true

func remove_unit(unit_id: String) -> bool:
	if not units.has(unit_id):
		return false
	units.erase(unit_id)
	return true

func get_unit(unit_id: String) -> UnitData:
	return units.get(unit_id) as UnitData

func get_unit_at(x: int, y: int) -> UnitData:
	for value in units.values():
		var unit := value as UnitData
		if unit.position_x == x and unit.position_y == y:
			return unit
	return null

func is_in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < BOARD_WIDTH and y >= 0 and y < BOARD_HEIGHT

func team_size() -> int:
	var total := 0
	for value in units.values():
		var unit := value as UnitData
		if unit.position_y != 0 and unit.counts_for_team_size:
			total += 1
	return total

func max_team_size() -> int:
	return clampi(level, 2, MAX_LEVEL)

func try_drop(unit_id: String, x: int, y: int) -> bool:
	if not units.has(unit_id) or not is_in_bounds(x, y):
		return false
	var unit := get_unit(unit_id)
	var ox := unit.position_x
	var oy := unit.position_y
	if x == ox and y == oy:
		return false
	var target := get_unit_at(x, y)
	var drop_on_bench := y == 0
	var drop_from_bench := oy == 0
	var board_full := team_size() >= max_team_size()
	var empty := target == null

	# Bench rearrangement is legal in either phase.
	if drop_on_bench and drop_from_bench:
		_swap_positions(unit, target, x, y, ox, oy)
		return true
	if phase != PHASE_PICK:
		return false

	# Board -> bench.
	if drop_on_bench:
		if not unit.can_be_benched:
			return false
		if target != null and not target.can_be_placed:
			return false
		if board_full and target != null and not unit.counts_for_team_size:
			return false
		_swap_positions(unit, target, x, y, ox, oy)
		return true

	# Anything -> battle row.
	if not unit.can_be_placed:
		return false
	if target != null and not target.can_be_benched:
		return false
	if drop_from_bench and empty and board_full and unit.counts_for_team_size:
		return false
	if drop_from_bench and board_full and target != null and not target.counts_for_team_size:
		return false
	_swap_positions(unit, target, x, y, ox, oy)
	return true

func _swap_positions(unit: UnitData, target: UnitData, x: int, y: int, ox: int, oy: int) -> void:
	unit.position_x = x
	unit.position_y = y
	if target != null:
		target.position_x = ox
		target.position_y = oy

func sell(unit_id: String) -> bool:
	if not units.has(unit_id):
		return false
	var unit := get_unit(unit_id)
	if not unit.can_be_sold:
		return false
	if phase == PHASE_FIGHT and unit.position_y != 0:
		return false
	gold += unit.sell_price()
	units.erase(unit_id)
	unit_sold.emit(unit)
	return true

func set_level(new_level: int) -> void:
	level = clampi(new_level, 2, MAX_LEVEL)

func set_phase(new_phase: String) -> void:
	if new_phase == PHASE_PICK or new_phase == PHASE_FIGHT:
		phase = new_phase
