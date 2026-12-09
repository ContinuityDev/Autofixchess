class_name ItemDock
extends Control

var slot_buttons: Array[Button] = []
var slot_icons: Array[TextureRect] = []
var overflow_badge: Label
var tooltip: ItemTooltip
var external_hover := false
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
	HudStyle.panel(self, Rect2(Vector2.ZERO, size)).add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	HudStyle.compact_label(self, Rect2(5, 3, 260, 32), "Items", 22)
	overflow_badge = HudStyle.compact_label(self, Rect2(200, 3, 60, 32), "", 20, HudStyle.GOLD)
	for i in range(10):
		var rect := Rect2(5 + 52 * (i % 5), 38 + 52 * floori(i / 5.0), 46, 46)
		var button := HudStyle.button(self, rect, "")
		button.pressed.connect(_on_slot_pressed.bind(i))
		slot_buttons.append(button)
		var icon := HudStyle.icon(button, Rect2(4, 4, 38, 38), "")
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

func refresh() -> void:
	for i in range(slot_buttons.size()):
		var occupied := model != null and i < model.items.size() and i < model.capacity
		var selected := occupied and model.selected_index == i
		var border := HudStyle.GOLD if selected else Color.BLACK
		var b := slot_buttons[i]
		b.disabled = not occupied
		for state in ["normal", "hover", "pressed", "disabled"]:
			var fill := HudStyle.DARK.lightened(0.12) if state == "hover" and occupied else HudStyle.DARK
			b.add_theme_stylebox_override(state, HudStyle.style(fill, border, 3, 8))
		slot_icons[i].texture = ItemData.icon_texture(model.items[i]) if occupied else null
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

func _process(_delta: float) -> void:
	if external_hover or tooltip == null:
		return
	var point := get_global_mouse_position()
	var id := hovered_item(point)
	if id.is_empty():
		tooltip.hide()
	else:
		tooltip.show_item(id, point)
