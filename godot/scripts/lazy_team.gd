extends RefCounted
class_name LazyTeam

const DEFAULT_ROWS = {"1": [3, 2, 1], "2": [2, 1, 3], "3": [1, 2, 3]}

static func place(board: BoardModel, species_types: Dictionary, stats: Dictionary, config: Dictionary = {}) -> Array[Dictionary]:
	var moves: Array[Dictionary] = []
	if board == null or board.phase != BoardModel.PHASE_PICK or not bool(config.get("enabled", true)):
		return moves
	var allowance: int = board.max_team_size() - board.team_size()
	var row_order: Dictionary = config.get("row_order", DEFAULT_ROWS)
	for i in range(maxi(0, allowance)):
		var candidate: UnitData = null
		for value in board.units.values():
			var unit: UnitData = value as UnitData
			if unit.position_y == 0 and unit.can_be_placed and (candidate == null or unit.position_x < candidate.position_x):
				candidate = unit
		if candidate == null:
			break
		var species: String = candidate.id.split("#")[0]
		var attack_range: int = int(stats.get(species, {}).get("range", 1))
		if attack_range == 1 and "DARK" in species_types.get(species, []):
			attack_range = int(config.get("dark_melee_range", 3))
		var key: String = str(clampi(attack_range, 1, 3))
		var cell: Vector2i = _first_empty(board, row_order.get(key, DEFAULT_ROWS[key]))
		var previous: Vector2i = Vector2i(candidate.position_x, candidate.position_y)
		if cell.x < 0 or not board.try_drop(candidate.id, cell.x, cell.y):
			break
		moves.append({"id": candidate.id, "species": species, "from": previous, "to": cell})
	return moves

static func _first_empty(board: BoardModel, rows: Array) -> Vector2i:
	for row in rows:
		var y: int = int(row)
		for x in range(BoardModel.BOARD_WIDTH):
			if board.get_unit_at(x, y) == null:
				return Vector2i(x, y)
	return Vector2i(-1, -1)
