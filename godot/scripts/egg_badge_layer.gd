extends Node2D
class_name EggBadgeLayer

var board: BoardView
var model: EggModel
var tier: int = 0

func render(p_model: EggModel, p_tier: int) -> void:
	model = p_model
	tier = p_tier
	queue_redraw()

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func badge_entries() -> Array:
	var entries: Array = []
	if board == null or board.model == null or model == null:
		return entries
	var ids: Array = board.model.units.keys()
	ids.sort()
	for id in ids:
		var unit: UnitData = board.model.units[id]
		if board.model.phase == BoardModel.PHASE_FIGHT and unit.position_y > 0:
			continue
		var center: Vector2 = board.cell_center(unit.position_x, unit.position_y)
		if model.eggs.has(id):
			entries.append({"unit": id, "kind": "egg", "text": "%d" % model.rounds_left(id, tier),
				"golden": bool(model.eggs[id].golden), "center": center + EggLayout.BADGE_OFFSET})
		elif int(model.melmetal_hp.get(id, 0)) > 0:
			entries.append({"unit": id, "kind": "melmetal", "text": "+%d HP" % int(model.melmetal_hp[id]),
				"golden": false, "center": center + EggLayout.HP_OFFSET})
	return entries

func _draw() -> void:
	var face: Font = HudStyle.font()
	for entry in badge_entries():
		var center: Vector2 = entry.center
		# Keep the data entries cell-anchored, but follow the current drag visually.
		if str(entry.unit) == board.dragging_id and board.drag_position != BoardView.NO_DRAG_POSITION:
			var unit: UnitData = board.model.get_unit(str(entry.unit))
			if unit != null:
				center += board.drag_position - board.drag_offset - board.cell_center(unit.position_x, unit.position_y)
		var p: Vector2 = to_local(board.get_global_transform() * center)
		var value: String = str(entry.text)
		if str(entry.kind) == "egg":
			var golden: bool = bool(entry.golden)
			draw_circle(p, EggLayout.BADGE_RADIUS, EggLayout.GOLD_FILL if golden else EggLayout.DARK_FILL)
			draw_arc(p, EggLayout.BADGE_RADIUS, 0.0, TAU, 32, Color.BLACK, 2.0, true)
			var width: float = face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var baseline: float = (face.get_ascent(14) - face.get_descent(14)) * 0.5
			draw_string(face, p + Vector2(-width * 0.5, baseline), value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.BLACK if golden else Color.WHITE)
		else:
			draw_string_outline(face, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
			draw_string(face, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, HudStyle.POSITIVE)
