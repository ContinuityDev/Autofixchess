extends Control
class_name AreaPickerView

signal area_chosen(index: int)
signal starter_chosen(index: int)

var area_cards: Array[Button] = []
var starter_cards: Array[Button] = []
var countdown_label: Label
var title_label: Label
var _content: Control

const AREA_CARD := Vector2(420, 600)
const AREA_GAP := 60.0
const STARTER_CARD := Vector2(300, 360)
const STARTER_GAP := 60.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 200 # Above the HUD and BoardView's dragged unit (z = 100).
	position = Vector2.ZERO
	size = HudLayout.VIEWPORT.size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, dim, HudLayout.VIEWPORT)
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, _content, HudLayout.VIEWPORT)
	hide()

func _gui_input(_event: InputEvent) -> void:
	# Empty space in the overlay consumes mouse clicks, too.
	accept_event()

func _clear_content() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	area_cards.clear()
	starter_cards.clear()
	countdown_label = null
	title_label = null

func render(model: AreaModel) -> void:
	_clear_content()
	if not model.is_open():
		hide()
		return
	show()
	if model.pending:
		_show_areas(model)
	else:
		_show_starters(model)
	update_timer(model)

func _card(rect: Rect2) -> Button:
	var button := HudStyle.button(_content, rect, "", HudStyle.PANEL)
	button.add_theme_stylebox_override("normal", HudStyle.style(HudStyle.PANEL, Color.BLACK, 6, 17))
	button.add_theme_stylebox_override("hover", HudStyle.style(HudStyle.PANEL, HudStyle.GOLD, 4, 17))
	button.add_theme_stylebox_override("pressed", HudStyle.style(HudStyle.DARK, HudStyle.GOLD, 4, 17))
	return button

func _title(text: String) -> void:
	title_label = HudStyle.label(_content, Rect2(0, 74, HudLayout.VIEWPORT.size.x, 105), text, 56)

func _icon_row(parent: Control, types: Array, y: float, icon_size: float) -> void:
	var gap := 14.0
	var width := types.size() * icon_size + maxi(0, types.size() - 1) * gap
	var left := (parent.size.x - width) * 0.5
	for i in range(types.size()):
		var rect := Rect2(left + i * (icon_size + gap), y, icon_size, icon_size)
		var icon := HudStyle.icon(parent, rect, "res://assets/types/%s.png" % types[i])
		icon.tooltip_text = str(types[i]).capitalize()

func _show_areas(model: AreaModel) -> void:
	_title("Choose an area")
	var count := model.offers.size()
	var left := (HudLayout.VIEWPORT.size.x - count * AREA_CARD.x - maxi(0, count - 1) * AREA_GAP) * 0.5
	for i in range(count):
		var data := model.area_by_id(str(model.offers[i].area_id))
		var card := _card(Rect2(Vector2(left + i * (AREA_CARD.x + AREA_GAP), 230), AREA_CARD))
		area_cards.append(card)
		card.pressed.connect(_emit_area.bind(i))
		HudStyle.icon(card, Rect2(24, 24, 372, 279), str(data.preview))
		HudStyle.label(card, Rect2(12, 326, 396, 76), str(data.name), 40)
		_icon_row(card, data.synergies, 430, 56)
	countdown_label = HudStyle.label(_content, Rect2(0, 182, 1920, 44), "", 26)

func _show_starters(model: AreaModel) -> void:
	_title("Choose a starter")
	var count := model.starter_options.size()
	var left := (HudLayout.VIEWPORT.size.x - count * STARTER_CARD.x - maxi(0, count - 1) * STARTER_GAP) * 0.5
	for i in range(count):
		var species := model.starter_options[i]
		var card := _card(Rect2(Vector2(left + i * (STARTER_CARD.x + STARTER_GAP), 330), STARTER_CARD))
		starter_cards.append(card)
		card.pressed.connect(_emit_starter.bind(i))
		var texture := UnitView._get_cached_texture("res://assets/pokemon/%s.png" % species)
		var native := texture.get_size() if texture != null else Vector2(32, 32)
		var whole_scale := maxi(2, floori(144.0 / maxf(native.x, native.y)))
		var sprite_size := native * float(whole_scale)
		var sprite := HudStyle.icon(card, Rect2(Vector2(150, 90) - sprite_size * 0.5, sprite_size), "res://assets/pokemon/%s.png" % species)
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_SCALE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.size = sprite_size
		HudStyle.label(card, Rect2(10, 172, 280, 65), species.capitalize(), 34)
		_icon_row(card, model.synergy_config.get("species_types", {}).get(species, []), 252, 48)
	countdown_label = HudStyle.label(_content, Rect2(0, 182, 1920, 44), "", 26)

func update_timer(model: AreaModel) -> void:
	if countdown_label == null:
		return
	countdown_label.visible = float(model.config.get("auto_pick_seconds", 0.0)) > 0.0
	countdown_label.text = "Auto-pick in %d" % ceili(model.timer_left)

func _emit_area(index: int) -> void:
	area_chosen.emit(index)

func _emit_starter(index: int) -> void:
	starter_chosen.emit(index)
