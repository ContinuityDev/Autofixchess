extends Control
class_name AreaPickerView

signal area_chosen(index: int)
signal starter_chosen(index: int)

var area_cards: Array[Button] = []
var starter_cards: Array[Button] = []
var countdown_label: Label
var title_label: Label
var modal_panel: Panel
var countdown_bar: Panel
var countdown_fill: Panel
var _content: Control

const AREA_CARD := Vector2(420, 600)
const AREA_GAP := 60.0
const STARTER_CARD := Vector2(320, 440)
const STARTER_GAP := 48.0
const STARTER_Y := 250.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 200
	position = Vector2.ZERO
	size = HudLayout.VIEWPORT.size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, dim, HudLayout.VIEWPORT)
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, _content, HudLayout.VIEWPORT)
	hide()

func _gui_input(_event: InputEvent) -> void:
	accept_event()

func _input(event: InputEvent) -> void:
	if not visible or event.is_echo():
		return
	var cards: Array[Button] = area_cards if not area_cards.is_empty() else starter_cards
	if cards.is_empty():
		return
	var focused := cards.find(get_viewport().gui_get_focus_owner() as Button)
	var index := -1
	if event.is_action_pressed("ui_left"):
		get_viewport().set_input_as_handled()
		cards[posmod(focused - 1 if focused >= 0 else 0, cards.size())].grab_focus()
	elif event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		cards[posmod(focused + 1, cards.size())].grab_focus()
	elif event.is_action_pressed("ui_accept"):
		index = maxi(0, focused)
	elif event is InputEventKey and event.pressed:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			index = int(event.keycode) - int(KEY_1)
	if index >= 0 and index < cards.size():
		get_viewport().set_input_as_handled()
		cards[index].pressed.emit()

func _clear_content() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	area_cards.clear()
	starter_cards.clear()
	countdown_label = null
	title_label = null
	modal_panel = null
	countdown_bar = null
	countdown_fill = null

func render(model: AreaModel) -> void:
	_clear_content()
	if not model.is_open():
		hide()
		return
	show()
	var rect := Rect2(235, 52, 1450, 806) if model.pending else Rect2(392, 52, 1136, 678)
	modal_panel = HudStyle.panel(_content, rect)
	modal_panel.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	_title("Choose an area" if model.pending else "Choose a starter")
	_build_timer()
	if model.pending:
		_show_areas(model)
		if not area_cards.is_empty():
			area_cards[0].grab_focus()
	else:
		_show_starters(model)
		if not starter_cards.is_empty():
			starter_cards[0].grab_focus()
	update_timer(model)

func _title(value: String) -> void:
	title_label = HudStyle.label(_content, Rect2(0, 74, 1920, 105), value, 52)

func _build_timer() -> void:
	countdown_label = HudStyle.compact_label(_content, Rect2(0, 182, 1920, 44), "", 24, HudStyle.MUTED, 30.0)
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	countdown_bar = HudStyle.panel(_content, Rect2(710, 214, 500, 12), Color.BLACK, 3, 6)
	countdown_fill = HudStyle.panel(countdown_bar, Rect2(3, 3, 494, 6), HudStyle.BAR_YELLOW, 0, 3)

func _show_areas(model: AreaModel) -> void:
	var count := model.offers.size()
	var left := (HudLayout.VIEWPORT.size.x - count * AREA_CARD.x - maxi(0, count - 1) * AREA_GAP) * 0.5
	for i in range(count):
		var data := model.area_by_id(str(model.offers[i].area_id))
		var card := HudStyle.card_button(_content, Rect2(Vector2(left + i * (AREA_CARD.x + AREA_GAP), 230), AREA_CARD))
		area_cards.append(card)
		card.pressed.connect(_emit_area.bind(i))
		var frame := HudStyle.panel(card, Rect2(18, 18, 384, 288), Color.BLACK, 4, 12)
		frame.name = "PreviewFrame"
		frame.clip_contents = true
		var preview := HudStyle.icon(frame, Rect2(6, 4.5, 372, 279), str(data.preview))
		preview.name = "Preview"
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var title := str(data.name)
		var name_label := HudStyle.compact_label(card, Rect2(12, 320, 396, 56), title, HudStyle.fit_font_size(HudStyle.font(), title, 396, 40, 28))
		name_label.name = "Name"
		var multiplier := int(model.config.get("regional_bonus", {}).get("copy_multiplier", 1))
		var hint := HudStyle.compact_label(card, Rect2(12, 374, 396, 28), "Regional Pokémon appear ×%d as often" % multiplier, 20, HudStyle.MUTED)
		hint.name = "Hint"
		for j in range(data.synergies.size()):
			var type_name := str(data.synergies[j])
			var chip := HudStyle.chip(card, Rect2(24, 414 + 56*j, 372, 48))
			chip.name = "SynergyChip%d" % j
			var icon := HudStyle.icon(chip, Rect2(6, 4, 40, 40), "res://assets/types/%s.png" % type_name)
			icon.name = "Icon"
			icon.tooltip_text = type_name.capitalize()
			icon.mouse_filter = Control.MOUSE_FILTER_PASS
			chip.tooltip_text = icon.tooltip_text
			var label := HudStyle.label(chip, Rect2(56, 0, 304, 48), type_name.capitalize(), 26, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
			label.name = "Label"

func _show_starters(model: AreaModel) -> void:
	var count := model.starter_options.size()
	var left := (HudLayout.VIEWPORT.size.x - count * STARTER_CARD.x - maxi(0, count - 1) * STARTER_GAP) * 0.5
	var stats := CombatData.load_stats()
	for i in range(count):
		var species := model.starter_options[i]
		var card := HudStyle.card_button(_content, Rect2(Vector2(left + i * (STARTER_CARD.x + STARTER_GAP), STARTER_Y), STARTER_CARD))
		starter_cards.append(card)
		card.pressed.connect(_emit_starter.bind(i))
		var rarity := HudStyle.rarity_color(species)
		var portrait := HudStyle.panel(card, Rect2(16, 16, 288, 248), rarity, 4, 12)
		portrait.name = "Portrait"
		var path := "res://assets/pokemon/%s.png" % species
		var texture := UnitView._get_cached_texture(path)
		var native := texture.get_size() if texture != null else Vector2(32, 32)
		var whole_scale := maxi(2, floori(176.0 / maxf(native.x, native.y)))
		var sprite_size := native * float(whole_scale)
		var sprite := HudStyle.icon(card, Rect2(Vector2(160, 140) - sprite_size * 0.5, sprite_size), path)
		sprite.name = "Sprite"
		sprite.stretch_mode = TextureRect.STRETCH_SCALE
		var types: Array = model.synergy_config.get("species_types", {}).get(species, [])
		var strip := HudStyle.panel(card, Rect2(252, 24, 44, 8 + 46 * types.size()), Color(0, 0, 0, 0.28), 0, 10)
		strip.name = "Types"
		var names := PackedStringArray()
		for j in range(types.size()):
			var type_name := str(types[j])
			var icon := HudStyle.icon(strip, Rect2(2, 4 + 46*j, 40, 40), "res://assets/types/%s.png" % type_name)
			icon.tooltip_text = type_name.capitalize()
			icon.mouse_filter = Control.MOUSE_FILTER_PASS
			names.append(icon.tooltip_text)
		var title := species.capitalize()
		var name_label := HudStyle.compact_label(card, Rect2(12, 272, 296, 44), title, HudStyle.fit_font_size(HudStyle.font(), title, 296, 36, 24))
		name_label.name = "Name"
		var tier := HudStyle.compact_label(card, Rect2(12, 316, 296, 26), HudStyle.rarity_tier(species).to_upper(), 20, rarity)
		tier.name = "Tier"
		tier.add_theme_color_override("font_outline_color", Color.BLACK)
		tier.add_theme_constant_override("outline_size", 3)
		var type_text := " · ".join(names)
		var type_label := HudStyle.compact_label(card, Rect2(12, 346, 296, 28), type_text, HudStyle.fit_font_size(HudStyle.font(), type_text, 296, 22, 16), HudStyle.MUTED)
		type_label.name = "TypeNames"
		var stat_chip := HudStyle.chip(card, Rect2(16, 384, 288, 40))
		stat_chip.name = "Stats"
		var unit_stats: Dictionary = stats.get(species, {})
		var stat_text := "HP %d   ATK %d   RNG %d" % [int(unit_stats.get("hp", 0)), int(unit_stats.get("atk", 0)), int(unit_stats.get("range", 0))]
		var label := HudStyle.label(stat_chip, Rect2(0, 0, 288, 40), stat_text, 22)
		label.name = "Label"

func update_timer(model: AreaModel) -> void:
	if countdown_label == null:
		return
	var seconds := float(model.config.get("auto_pick_seconds", 0.0))
	countdown_label.visible = seconds > 0.0
	countdown_bar.visible = seconds > 0.0
	countdown_label.text = "Auto-pick in %d" % ceili(model.timer_left)
	var fraction := clampf(model.timer_left / seconds, 0.0, 1.0) if seconds > 0.0 else 0.0
	countdown_fill.size.x = 494.0 * fraction
	countdown_fill.visible = fraction > 0.0

func _emit_area(index: int) -> void:
	area_chosen.emit(index)

func _emit_starter(index: int) -> void:
	starter_chosen.emit(index)
