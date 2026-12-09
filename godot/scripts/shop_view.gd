extends Control
class_name ShopView

var model: ShopModel
var economy: EconomyModel
var refresh_button: Button
var lock_button: Button
var xp_button: Button
var cards: Array[Button] = []
var sprites: Array[TextureRect] = []
var captions: Array[Label] = []
var _shown: Array[String] = []
var _styles: Dictionary = {}

const CARD_SIZE := Vector2(122, 106)
const CARD_PITCH := 128

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# A compact strip below the existing hint, aligned to the board's left edge.
	position = Vector2(438, 960)
	size = Vector2(182 + model.slots.size() * CARD_PITCH, 110)

	refresh_button = _control("Refresh (%d)" % int(model.config.refresh_cost), 0)
	refresh_button.pressed.connect(func():
		model.refresh()
		refresh()
	)
	lock_button = _control("Lock", 36)
	lock_button.pressed.connect(func():
		model.toggle_lock()
		refresh()
	)
	xp_button = _control("Buy XP (%d)" % int(model.config.xp.buy_cost), 72)
	xp_button.pressed.connect(func():
		economy.buy_xp()
		refresh()
	)

	for i in range(model.slots.size()):
		var card := Button.new()
		card.position = Vector2(182 + i * CARD_PITCH, 0)
		card.size = CARD_SIZE
		card.focus_mode = Control.FOCUS_NONE
		card.pressed.connect(_buy.bind(i))
		add_child(card)
		cards.append(card)

		var sprite := TextureRect.new()
		sprite.position = Vector2(21, 3)
		sprite.size = Vector2(80, 60)
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(sprite)
		sprites.append(sprite)

		var caption := Label.new()
		caption.position = Vector2(3, 63)
		caption.size = Vector2(CARD_SIZE.x - 6, 40)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.add_theme_font_size_override("font_size", 14)
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(caption)
		captions.append(caption)
		_shown.append("!")
	refresh()

func _control(text: String, y: int) -> Button:
	var button := Button.new()
	button.text = text
	button.position = Vector2(0, y)
	button.size = Vector2(172, 32)
	button.focus_mode = Control.FOCUS_NONE
	add_child(button)
	return button

func _buy(index: int) -> void:
	model.buy(index)
	refresh()

func _style(border: Color, fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style

func _apply_tier(card: Button, tier: String) -> void:
	if not _styles.has(tier):
		var color := Color(str(model.config.tier_colors.get(tier, "#737B86")))
		_styles[tier] = {
			"normal": _style(color, Color("#222B36")),
			"hover": _style(color.lightened(0.22), Color("#364252")),
			"pressed": _style(color, Color("#18202A")),
			"disabled": _style(color.darkened(0.45), Color("#202630"))
		}
	for state in _styles[tier]:
		card.add_theme_stylebox_override(state, _styles[tier][state])

func refresh() -> void:
	if not is_node_ready():
		return
	refresh_button.disabled = not model.can_refresh()
	lock_button.text = "Unlock" if model.locked else "Lock"
	lock_button.modulate = Color("#94E5C1") if model.locked else Color.WHITE
	xp_button.disabled = not economy.can_buy_xp()
	for i in range(cards.size()):
		var species := model.slots[i]
		if _shown[i] != species:
			_shown[i] = species
			_apply_tier(cards[i], model.tier_of(species))
			sprites[i].texture = null if species.is_empty() else UnitView._get_cached_texture("res://assets/pokemon/%s.png" % species)
			captions[i].text = "Empty" if species.is_empty() else "%s\n%d gold" % [species.capitalize(), model.cost_of(species)]
		var available := model.can_buy(i)
		cards[i].disabled = not available
		var tint := Color.WHITE if available else Color(1, 1, 1, 0.5)
		captions[i].modulate = tint
		sprites[i].modulate = tint
