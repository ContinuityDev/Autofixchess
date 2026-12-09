extends Control
class_name PveRewardPanel

signal choice_picked(index: int)
signal closed
const MODE_NONE = "none"
const MODE_TOAST = "toast"
const MODE_CHOICE = "choice"

var mode: String = MODE_NONE
var item_ids: Array[String] = []
var title_label: Label
var subtitle_label: Label
var card_buttons: Array[Button] = []
var card_icons: Array[TextureRect] = []
var card_names: Array[Label] = []
var card_stats: Array[Label] = []
var card_recipes: Array[Label] = []
var card_keys: Array[Label] = []
var toast_title: Label
var toast_slots: Array[Panel] = []
var toast_icons: Array[TextureRect] = []
var toast_names: Array[Label] = []
var _choice_background: Panel
var _toast_background: Panel
var _toast_age: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = PveLayout.PANEL.position
	size = PveLayout.PANEL.size
	_choice_background = HudStyle.panel(self, Rect2(Vector2.ZERO, PveLayout.PANEL.size))
	_choice_background.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP))
	title_label = HudStyle.compact_label(_choice_background, PveLayout.TITLE, "", 30)
	subtitle_label = HudStyle.compact_label(_choice_background, PveLayout.SUBTITLE, "", 20, HudStyle.MUTED)
	for i in range(PveLayout.CARD_COUNT):
		var card: Button = HudStyle.card_button(_choice_background, PveLayout.card(i))
		card.focus_mode = Control.FOCUS_NONE
		card_buttons.append(card)
		card.pressed.connect(_emit_choice.bind(i))
		card_icons.append(HudStyle.icon(card, PveLayout.CARD_ICON, ""))
		card_keys.append(HudStyle.compact_label(card, PveLayout.CARD_KEY, str(i + 1), 20, HudStyle.GOLD))
		card_names.append(HudStyle.compact_label(card, PveLayout.CARD_NAME, "", 22))
		var details: Label = HudStyle.compact_label(card, PveLayout.CARD_STATS, "", 16, Color.WHITE, 21.0)
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.max_lines_visible = 2
		card_stats.append(details)
		card_recipes.append(HudStyle.compact_label(card, PveLayout.CARD_RECIPE, "", 16, HudStyle.MUTED))
	_toast_background = HudStyle.panel(self, Rect2(Vector2.ZERO, PveLayout.TOAST.size))
	_toast_background.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP))
	toast_title = HudStyle.compact_label(_toast_background, PveLayout.TOAST_TITLE, "", 28)
	for i in range(PveLayout.TOAST_SLOTS):
		var slot: Panel = HudStyle.panel(_toast_background, PveLayout.toast_slot(i), HudStyle.PANEL, 2, 8)
		toast_slots.append(slot)
		toast_icons.append(HudStyle.icon(slot, PveLayout.TOAST_ICON, ""))
		toast_names.append(HudStyle.compact_label(slot, PveLayout.TOAST_NAME, "", 18))
	_choice_background.hide()
	_toast_background.hide()
	hide()

static func card_texts(id: String) -> Dictionary:
	var recipe: Array = ItemData.recipe_of(id)
	var recipe_text: String = "Special item"
	if ItemData.is_component(id):
		recipe_text = "Base component"
	elif recipe.size() == 2:
		recipe_text = "%s + %s" % [ItemData.name_of(str(recipe[0])), ItemData.name_of(str(recipe[1]))]
	return {"name": ItemData.name_of(id), "stats": ItemData.describe_stats(id), "recipe": recipe_text}

func _fit(label: Label, value: String, maximum: int, minimum: int) -> void:
	label.text = value
	label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), value, label.size.x - 2, maximum, minimum))

func show_choice(title: String, options: Array, subtitle: String = "") -> void:
	if options.is_empty():
		close()
		return
	mode = MODE_CHOICE
	position = PveLayout.PANEL.position
	size = PveLayout.PANEL.size
	_toast_age = 0.0
	item_ids.clear()
	for i in range(mini(options.size(), PveLayout.CARD_COUNT)):
		item_ids.append(str(options[i]))
	_fit(title_label, title, 30, 14)
	_fit(subtitle_label, subtitle, 20, 12)
	for i in range(card_buttons.size()):
		card_buttons[i].visible = i < item_ids.size()
		if i >= item_ids.size():
			continue
		var id: String = item_ids[i]
		var texts: Dictionary = card_texts(id)
		card_icons[i].texture = ItemData.icon_texture(id)
		_fit(card_names[i], str(texts.name), 22, 14)
		card_stats[i].text = str(texts.stats)
		_fit(card_recipes[i], str(texts.recipe), 16, 10)
	_toast_background.hide()
	_choice_background.show()
	show()

func show_toast(title: String, items: Array) -> void:
	if items.is_empty():
		close()
		return
	mode = MODE_TOAST
	position = PveLayout.TOAST.position
	size = PveLayout.TOAST.size
	_toast_age = 0.0
	item_ids.clear()
	for i in range(mini(items.size(), PveLayout.TOAST_SLOTS)):
		item_ids.append(str(items[i]))
	_fit(toast_title, title, 28, 14)
	for i in range(toast_slots.size()):
		toast_slots[i].visible = i < item_ids.size()
		if i >= item_ids.size():
			continue
		toast_icons[i].texture = ItemData.icon_texture(item_ids[i])
		_fit(toast_names[i], ItemData.name_of(item_ids[i]), 18, 12)
	_choice_background.hide()
	_toast_background.show()
	show()

func close() -> void:
	var was_open: bool = is_open()
	mode = MODE_NONE
	item_ids.clear()
	_toast_age = 0.0
	hide()
	if _choice_background != null:
		_choice_background.hide()
	if _toast_background != null:
		_toast_background.hide()
	if was_open:
		closed.emit()

func is_open() -> bool:
	return mode != MODE_NONE and visible

func advance(delta: float) -> void:
	if mode != MODE_TOAST or not is_finite(delta) or delta <= 0.0:
		return
	_toast_age += delta
	if _toast_age >= PveLayout.TOAST_SECONDS:
		close()

func _emit_choice(index: int) -> void:
	if mode == MODE_CHOICE and is_open() and index >= 0 and index < item_ids.size():
		choice_picked.emit(index)

func _input(event: InputEvent) -> void:
	if mode != MODE_CHOICE or not is_visible_in_tree() or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_3:
		var index: int = int(event.keycode) - KEY_1
		if index < item_ids.size():
			_emit_choice(index)
			get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if mode == MODE_TOAST:
			close()
		accept_event()
