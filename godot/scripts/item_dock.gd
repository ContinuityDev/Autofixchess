class_name ItemDock
extends Control

# Held items are loose icons (no box, title or slot frames), like PAC's item bench. They are moved by
# drag and drop: onto a unit to equip it, onto another component to craft before placing; an invalid
# drop slides the icon back to its slot. The slot buttons stay as the click API (pressed selects).

const ICON_RECT := Rect2(1, 1, 44, 44)
const DRAG_THRESHOLD := 6.0
const GHOST_SIZE := 56.0
const RETURN_SECONDS := 0.12

var slot_buttons: Array[Button] = []
var slot_icons: Array[TextureRect] = []
var overflow_badge: Label
var tooltip: ItemTooltip
var external_hover := false
# Called as drop_handler.call(slot_index, global_point) -> bool for drops that are not on another slot.
var drop_handler: Callable = Callable()
var drag_index := -1
var drag_moved := false
var drag_start := Vector2.ZERO
var drag_ghost: TextureRect
var last_drop: Dictionary = {}
var model: InventoryModel:
	set(value):
		if model != null and model.changed.is_connected(refresh):
			model.changed.disconnect(refresh)
		model = value
		if is_node_ready():
			_connect_model()

func _ready() -> void:
	position = HudLayout.ITEM_DOCK.position
	size = HudLayout.ITEM_DOCK.size
	mouse_filter = Control.MOUSE_FILTER_STOP
	overflow_badge = HudStyle.compact_label(self, Rect2(200, 3, 60, 32), "", 20, HudStyle.GOLD)
	for i in range(10):
		var rect := Rect2(5 + 52 * (i % 5), 38 + 52 * floori(i / 5.0), 46, 46)
		var button := HudStyle.button(self, rect, "")
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.pressed.connect(_on_slot_pressed.bind(i))
		slot_buttons.append(button)
		var icon := HudStyle.icon(button, ICON_RECT, "")
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slot_icons.append(icon)
	tooltip = ItemTooltip.new()
	add_child(tooltip)
	_connect_model()

func _connect_model() -> void:
	if model != null and not model.changed.is_connected(refresh):
		model.changed.connect(refresh)
	refresh()

func _on_slot_pressed(index: int) -> void:
	if model != null:
		model.select(index)

static func slot_style(selected: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0)
	box.border_color = HudStyle.GOLD if selected else Color(0, 0, 0, 0)
	var width := 3 if selected else 0
	box.border_width_left = width
	box.border_width_right = width
	box.border_width_top = width
	box.border_width_bottom = width
	box.set_corner_radius_all(8)
	return box

func refresh() -> void:
	for i in range(slot_buttons.size()):
		var occupied := model != null and i < model.items.size() and i < model.capacity
		var selected := occupied and model.selected_index == i
		var b := slot_buttons[i]
		b.disabled = not occupied
		for state in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(state, slot_style(selected))
		slot_icons[i].texture = ItemData.icon_texture(model.items[i]) if occupied else null
		slot_icons[i].modulate.a = 0.35 if drag_moved and i == drag_index else 1.0
	if overflow_badge != null:
		var extra := model.overflow() if model != null else 0
		overflow_badge.text = "+%d" % extra
		overflow_badge.visible = extra > 0

func hovered_item(point: Vector2) -> String:
	if model == null:
		return ""
	for i in range(mini(mini(model.items.size(), model.capacity), slot_buttons.size())):
		if slot_buttons[i].get_global_rect().has_point(point):
			return model.items[i]
	return ""

# Occupied slot under a global point, or -1.
func slot_at_global(point: Vector2) -> int:
	if model == null:
		return -1
	for i in range(mini(mini(model.items.size(), model.capacity), slot_buttons.size())):
		if slot_buttons[i].get_global_rect().has_point(point):
			return i
	return -1

func is_dragging() -> bool:
	return drag_index >= 0 and drag_moved

func dragged_item() -> String:
	if drag_index < 0 or model == null or drag_index >= model.items.size():
		return ""
	return model.items[drag_index]

# Only occupied slots take the mouse; the empty area passes clicks through to the board.
func _has_point(point: Vector2) -> bool:
	return drag_index >= 0 or slot_at_global(get_global_transform() * point) >= 0

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				var i := slot_at_global(get_global_transform() * button.position)
				if i >= 0:
					begin_drag(i, get_global_transform() * button.position)
					accept_event()
			elif drag_index >= 0:
				end_drag(get_global_transform() * button.position)
				accept_event()
		elif button.button_index == MOUSE_BUTTON_RIGHT and button.pressed and drag_index >= 0:
			cancel_drag()
			accept_event()
	elif event is InputEventMouseMotion and drag_index >= 0:
		move_drag(get_global_transform() * (event as InputEventMouseMotion).position)

func begin_drag(index: int, point: Vector2) -> bool:
	if model == null or index < 0 or index >= model.items.size() or index >= model.capacity:
		return false
	drag_index = index
	drag_moved = false
	drag_start = point
	return true

func move_drag(point: Vector2) -> void:
	if drag_index < 0:
		return
	if not drag_moved:
		if point.distance_to(drag_start) < DRAG_THRESHOLD:
			return
		drag_moved = true
		drag_ghost = TextureRect.new()
		drag_ghost.texture = ItemData.icon_texture(dragged_item())
		drag_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		drag_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		drag_ghost.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		drag_ghost.top_level = true
		drag_ghost.z_index = 300
		drag_ghost.size = Vector2(GHOST_SIZE, GHOST_SIZE)
		add_child(drag_ghost)
		refresh()
	drag_ghost.global_position = point - Vector2(GHOST_SIZE, GHOST_SIZE) * 0.5
	_craft_preview(point)

func _craft_preview(point: Vector2) -> void:
	if tooltip == null:
		return
	var j := slot_at_global(point)
	if j < 0 or j == drag_index:
		tooltip.hide()
		return
	var a: String = model.items[drag_index]
	var b: String = model.items[j]
	var crafted := ItemData.combine(a, b)
	if crafted.is_empty():
		tooltip.show_details("No recipe", "", point)
	else:
		tooltip.show_details(ItemData.name_of(a) + " + " + ItemData.name_of(b) + " = " + ItemData.name_of(crafted), ItemData.describe_stats(crafted), point)

# Drops the icon at a global point. Another slot crafts; anything else goes to drop_handler. Returns true
# when something happened, otherwise the icon slides back to its slot.
func drop_item(index: int, point: Vector2) -> bool:
	if model == null or index < 0 or index >= model.items.size():
		return false
	var j := slot_at_global(point)
	if j >= 0:
		if j == index:
			return false
		var made := model.craft(index, j)
		last_drop = {"target": "slot", "ok": bool(made.ok), "item": str(made.get("item", "")), "reason": str(made.get("reason", ""))}
		return bool(made.ok)
	var accepted := false
	if drop_handler.is_valid():
		accepted = bool(drop_handler.call(index, point))
	last_drop = {"target": "unit", "ok": accepted, "item": "", "reason": "" if accepted else "invalid"}
	return accepted

func end_drag(point: Vector2) -> bool:
	var index := drag_index
	var moved := drag_moved
	var ghost := drag_ghost
	drag_index = -1
	drag_moved = false
	drag_ghost = null
	if tooltip != null:
		tooltip.hide()
	var accepted := false
	if moved and index >= 0:
		accepted = drop_item(index, point)
	if ghost != null:
		if accepted or index < 0 or index >= slot_buttons.size():
			ghost.queue_free()
		else:
			var tween := create_tween()
			tween.tween_property(ghost, "global_position", slot_buttons[index].get_global_rect().get_center() - Vector2(GHOST_SIZE, GHOST_SIZE) * 0.5, RETURN_SECONDS)
			tween.tween_callback(ghost.queue_free)
	refresh()
	return accepted

func cancel_drag() -> void:
	var index := drag_index
	var ghost := drag_ghost
	drag_index = -1
	drag_moved = false
	drag_ghost = null
	if tooltip != null:
		tooltip.hide()
	if ghost != null:
		ghost.queue_free()
	last_drop = {"target": "none", "ok": false, "item": "", "reason": "cancelled"} if index >= 0 else last_drop
	refresh()

func _process(_delta: float) -> void:
	if external_hover or tooltip == null or drag_index >= 0:
		return
	var point := get_global_mouse_position()
	var id := hovered_item(point)
	if id.is_empty():
		tooltip.hide()
	else:
		tooltip.show_item(id, point)
