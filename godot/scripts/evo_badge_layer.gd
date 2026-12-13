extends Node2D
class_name EvoBadgeLayer

var board: BoardView
var model: EvoModel

func render(p_model: EvoModel) -> void:
	model = p_model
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
		if EvoData.species_of(unit.id) != str(model.config.stack.species):
			continue
		if board.model.phase == BoardModel.PHASE_FIGHT and unit.position_y > 0:
			continue
		var center: Vector2 = board.cell_center(unit.position_x, unit.position_y)
		var value: String = "%d/%d" % [int(model.stacks.get(id, 0)), int(model.config.stack.stacks_required)]
		entries.append({"unit": id, "text": value, "rect": EvoLayout.badge_rect(center)})
	return entries

func _draw() -> void:
	var face: Font = HudStyle.font()
	for entry in badge_entries():
		var rect: Rect2 = entry.rect
		# Stored badge geometry is cell-local; only the drawn badge follows a drag.
		if str(entry.unit) == board.dragging_id and board.drag_position != BoardView.NO_DRAG_POSITION:
			var unit: UnitData = board.model.get_unit(str(entry.unit))
			if unit != null:
				rect.position += board.drag_position - board.drag_offset - board.cell_center(unit.position_x, unit.position_y)
		var p: Vector2 = to_local(board.get_global_transform() * rect.position)
		var drawn: Rect2 = Rect2(p, rect.size)
		draw_rect(drawn, EvoLayout.BADGE_FILL)
		draw_rect(drawn, Color.BLACK, false, 2.0)
		var value: String = str(entry.text)
		var baseline: float = (face.get_ascent(13) - face.get_descent(13)) * 0.5
		draw_string(face, p + Vector2(0, rect.size.y * 0.5 + baseline), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13, Color.WHITE)
