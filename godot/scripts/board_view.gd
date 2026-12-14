extends Control
class_name BoardView

signal board_changed
signal unit_clicked(unit_id: String)
signal item_targeting_cancelled

var item_targeting := false

const CELL_PITCH := 96.0
const CELL_SIZE := 75.0
const BOARD_ORIGIN := Vector2(672.0, 760.0)
const UNIT_SCENE := preload("res://scenes/unit.tscn")

const NO_DRAG_POSITION := Vector2(-99999.0, -99999.0)

var model: BoardModel
var unit_nodes: Dictionary = {}

var dragging_id := ""
var drag_offset := Vector2.ZERO
var drag_position := NO_DRAG_POSITION

var sell_zone: SellZone


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	model = BoardModel.new()
	_create_demo_units()
	_rebuild_unit_nodes()
	queue_redraw()


func set_sell_zone(zone: SellZone) -> void:
	sell_zone = zone


func _create_demo_units() -> void:
	model.add_unit(UnitData.new("pikachu", "Pikachu", "Common", 1, 0, 0))
	model.add_unit(UnitData.new("bulbasaur", "Bulbasaur", "Uncommon", 1, 1, 0))
	model.add_unit(UnitData.new("charmander", "Charmander", "Rare", 1, 2, 0))
	model.add_unit(UnitData.new("squirtle", "Squirtle", "Common", 1, 3, 0))
	model.add_unit(UnitData.new("egg", "Egg", "Epic", 1, 4, 0, false, true, true, true))
	model.add_unit(UnitData.new("nest", "Bug Nest", "Ultra", 1, 5, 0, true, false, false, true))


func cell_center(x: int, y: int) -> Vector2:
	var center_x := BOARD_ORIGIN.x + CELL_PITCH * float(x)
	var center_y: float

	if y == 0:
		center_y = 808.0
	else:
		center_y = 808.0 - 96.0 * float(y + 1) + 48.0

	return Vector2(center_x, center_y)


func cell_from_point(point: Vector2) -> Vector2i:
	var best := Vector2i(-999, -999)
	var best_distance := INF

	for y in range(BoardModel.BOARD_HEIGHT):
		for x in range(BoardModel.BOARD_WIDTH):
			var distance := point.distance_to(cell_center(x, y))

			if distance < best_distance:
				best_distance = distance
				best = Vector2i(x, y)

	if best_distance <= 48.0:
		return best

	return Vector2i(-999, -999)


func _rebuild_unit_nodes() -> void:
	for node in unit_nodes.values():
		if is_instance_valid(node):
			node.hide()
			node.queue_free()

	unit_nodes.clear()

	for value in model.units.values():
		var data := value as UnitData
		var view := UNIT_SCENE.instantiate() as UnitView

		view.set_unit(data)
		add_child(view)

		unit_nodes[data.id] = view
		_position_unit(data.id)


func _position_unit(unit_id: String) -> void:
	if not unit_nodes.has(unit_id):
		return

	var data := model.get_unit(unit_id)
	var view := unit_nodes[unit_id] as UnitView

	if data == null:
		return

	# Merges may reuse the ID of a consumed unit but produce new UnitData.
	if view.unit_data != data:
		view.set_unit(data)
	view.position = cell_center(
		data.position_x,
		data.position_y
	) - Vector2(37.5, 37.5)

	view.z_index = 10 if unit_id == dragging_id else 1
	view.visible = model.phase != BoardModel.PHASE_FIGHT or data.position_y == 0


func grid_visible() -> bool:
	return not dragging_id.is_empty()


func _draw() -> void:
	# The cell grid (faint fills and outlines) only shows while a unit is dragged,
	# like PAC's drop spots: hidden when idle, in the pick phase and in fights.
	if grid_visible():
		# Faint cells so MagmaCavern3 floor shows through (like the live game).
		for y in range(1, 4):
			for x in range(8):
				_draw_cell(x, y, Color("#46596D", 0.18))

		for x in range(8):
			_draw_cell(x, 0, Color("#566477", 0.22))

	# Keep both section labels in their original gaps.
	var face := HudStyle.font()
	draw_string_outline(face, Vector2(620, 875), "BENCH", HORIZONTAL_ALIGNMENT_LEFT, 120, 18, 4, StarBadge.EDGE)
	draw_string(face, Vector2(620, 875), "BENCH", HORIZONTAL_ALIGNMENT_LEFT, 120, 18, Color.WHITE)
	draw_string_outline(face, Vector2(634, 735), "BATTLE BOARD", HORIZONTAL_ALIGNMENT_LEFT, 220, 18, 4, StarBadge.EDGE)
	draw_string(face, Vector2(634, 735), "BATTLE BOARD", HORIZONTAL_ALIGNMENT_LEFT, 220, 18, Color.WHITE)

	if dragging_id.is_empty():
		return

	# Draw translucent drop markers.
	for y in range(4):
		if model.phase == BoardModel.PHASE_FIGHT and y > 0:
			continue

		for x in range(8):
			draw_rect(
				Rect2(
					cell_center(x, y) - Vector2(37.5, 37.5),
					Vector2(75, 75)
				),
				Color("#5B697F", 0.5),
				true
			)

	# Highlight the cell beneath the dragged unit using
	# the most recent drag/input event position.
	if drag_position != NO_DRAG_POSITION:
		var hover_cell := cell_from_point(drag_position)

		if model.is_in_bounds(hover_cell.x, hover_cell.y):
			draw_rect(
				Rect2(
					cell_center(hover_cell.x, hover_cell.y)
					- Vector2(37.5, 37.5),
					Vector2(75, 75)
				),
				Color(1, 1, 1, 0.32),
				true
			)


func _draw_cell(x: int, y: int, fill: Color) -> void:
	var rect := Rect2(
		cell_center(x, y) - Vector2(37.5, 37.5),
		Vector2(75, 75)
	)

	draw_rect(rect, fill, true)
	draw_rect(rect, Color("#AAB8C8", 0.35), false, 1.0)


func _gui_input(event: InputEvent) -> void:
	if item_targeting and event is InputEventMouseButton:
		if event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				var cell := cell_from_point(event.position)
				var target := model.get_unit_at(cell.x, cell.y) if model.is_in_bounds(cell.x, cell.y) else null
				if target != null:
					unit_clicked.emit(target.id)
				else:
					item_targeting_cancelled.emit()
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				item_targeting_cancelled.emit()
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_begin_drag(event.position)
			else:
				_end_drag(event.position)

	elif event is InputEventMouseMotion and not dragging_id.is_empty():
		drag_position = event.position

		var view := unit_nodes.get(dragging_id) as UnitView

		if view != null:
			view.position = (
				drag_position
				- drag_offset
				- Vector2(37.5, 37.5)
			)

		queue_redraw()
		_update_sell_zone(event.position)


func _begin_drag(point: Vector2) -> void:
	if item_targeting:
		return
	var cell := cell_from_point(point)

	if not model.is_in_bounds(cell.x, cell.y):
		return

	var unit := model.get_unit_at(cell.x, cell.y)

	if unit == null or (model.phase == BoardModel.PHASE_FIGHT and unit.position_y > 0):
		return

	dragging_id = unit.id

	var center := cell_center(cell.x, cell.y)

	drag_offset = point - center
	drag_position = point

	var view := unit_nodes[dragging_id] as UnitView

	view.is_dragged = true
	view.queue_redraw()
	view.z_index = 100

	if sell_zone != null:
		var can_sell := (
			unit.can_be_sold
			and (
				model.phase != BoardModel.PHASE_FIGHT
				or unit.position_y == 0
			)
		)

		sell_zone.configure(
			can_sell,
			"Drop here to sell for %d gold" % unit.sell_price()
		)

	queue_redraw()


func _end_drag(point: Vector2) -> void:
	if dragging_id.is_empty():
		return

	var unit_id := dragging_id
	var sold := false

	# Check whether the unit was dropped in the sell zone.
	if sell_zone != null and sell_zone.visible:
		var global_rect := sell_zone.get_global_rect()
		var global_point := get_global_transform() * point

		if global_rect.has_point(global_point):
			sold = model.sell(unit_id)

	# Otherwise, attempt a normal board placement.
	if not sold:
		var cell := cell_from_point(point)

		if model.is_in_bounds(cell.x, cell.y):
			model.try_drop(unit_id, cell.x, cell.y)

	# Clear drag state and hover highlight.
	dragging_id = ""
	drag_position = NO_DRAG_POSITION

	if sell_zone != null:
		sell_zone.configure(false, "")

	# Remove sold unit visuals.
	if model.get_unit(unit_id) == null:
		if unit_nodes.has(unit_id):
			(unit_nodes[unit_id] as Node).queue_free()
			unit_nodes.erase(unit_id)
	else:
		var view := unit_nodes[unit_id] as UnitView

		view.is_dragged = false
		view.queue_redraw()

		_position_unit(unit_id)

	# Update every unit because a successful drop may swap positions.
	for id in unit_nodes.keys():
		_position_unit(str(id))

	queue_redraw()
	board_changed.emit()
	get_viewport().set_input_as_handled()


func _update_sell_zone(point: Vector2) -> void:
	if sell_zone == null:
		return

	var unit := model.get_unit(dragging_id)

	if unit == null:
		return

	var global_point := get_global_transform() * point
	var hover := sell_zone.get_global_rect().has_point(global_point)

	sell_zone.configure(
		sell_zone.visible,
		"Drop here to sell for %d gold" % unit.sell_price(),
		hover
	)


func refresh() -> void:
	# Shop buys insert into the model without going through the demo spawner.
	for id in unit_nodes.keys():
		if model.get_unit(str(id)) == null:
			var old_view := unit_nodes[id] as UnitView
			old_view.hide()
			old_view.queue_free()
			unit_nodes.erase(id)
	for value in model.units.values():
		var data := value as UnitData
		if not unit_nodes.has(data.id):
			var view := UNIT_SCENE.instantiate() as UnitView
			view.set_unit(data)
			add_child(view)
			unit_nodes[data.id] = view
		_position_unit(data.id)

	queue_redraw()
	board_changed.emit()

func flash_merge(unit_id: String) -> void:
	var view := unit_nodes.get(unit_id) as UnitView
	if view == null:
		return
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.add_theme_stylebox_override("panel", HudStyle.style(Color.TRANSPARENT, Color("#FFD54A"), 3, 36))
	view.add_child(ring)
	ring.position = Vector2(2.5, 2.5)
	ring.size = Vector2(70, 70)
	ring.pivot_offset = ring.size * 0.5
	ring.z_index = 2
	var tween := ring.create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector2(1.35, 1.35), 0.6)
	tween.tween_property(ring, "modulate:a", 0.0, 0.6)
	tween.chain().tween_callback(ring.queue_free)

func spawn_demo_unit(species_id: String) -> String:
	if not CombatData.load_stats().has(species_id):
		return ""
	var id := species_id
	var suffix := 1
	while model.units.has(id):
		id = "%s#%d" % [species_id,suffix]
		suffix += 1
	for x in range(8):
		if model.get_unit_at(x,0) == null:
			var unit := UnitData.new(id,species_id.capitalize(),"Common",1,x,0,species_id != "egg",species_id != "nest",species_id != "nest")
			if model.add_unit(unit):
				_rebuild_unit_nodes()
				refresh()
				return id
	return ""

func place_unit(unit_id: String, x: int, y: int) -> bool:
	var success := model.try_drop(unit_id,x,y)
	refresh()
	return success

func cancel_drag() -> void:
	if not dragging_id.is_empty():
		var view := unit_nodes.get(dragging_id) as UnitView
		if view != null:
			view.is_dragged = false
			view.queue_redraw()
	dragging_id = ""
	drag_position = NO_DRAG_POSITION
	if sell_zone != null:
		sell_zone.configure(false,"")
	refresh()
