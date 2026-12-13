extends Control
class_name EggPanel

signal offer_pressed
var config: Dictionary = {}
var title_label: Label
var name_label: Label
var price_label: Label
var hint_label: Label
var baby_label: Label
var egg_label: Label
var buy_button: Button
var art: Control
var view: Dictionary = {}
var _textures: Dictionary = {}

func _ready() -> void:
	position = EggLayout.PANEL.position
	size = EggLayout.PANEL.size
	mouse_filter = MOUSE_FILTER_STOP
	HudStyle.panel(self, Rect2(Vector2.ZERO, size)).add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	title_label = HudStyle.compact_label(self, EggLayout.TITLE, str(config.text.title), 20)
	HudStyle.panel(self, EggLayout.OFFER_ART, HudStyle.DARK, 3, 8)
	name_label = HudStyle.compact_label(self, EggLayout.OFFER_NAME, "", 16)
	price_label = HudStyle.compact_label(self, EggLayout.OFFER_PRICE, "", 14, HudStyle.GOLD)
	buy_button = HudStyle.button(self, EggLayout.BUY, str(config.text.buy), HudStyle.DARK, 16)
	buy_button.pressed.connect(func(): offer_pressed.emit())
	# Jost's line height (font().get_height(16)) makes the button's minimum height exceed BUY (28 px): trim it like HudStyle.compact_label.
	var face := FontVariation.new()
	var base: Font = HudStyle.font()
	if base is FontVariation:
		face.base_font = (base as FontVariation).base_font
		face.variation_opentype = (base as FontVariation).variation_opentype
	else:
		face.base_font = base
	var excess: int = maxi(0, ceili(base.get_height(16) + 6.0 - EggLayout.BUY.size.y))
	face.spacing_top = -ceili(excess * 0.5)
	face.spacing_bottom = -(excess - ceili(excess * 0.5))
	buy_button.add_theme_font_override("font", face)
	buy_button.size = EggLayout.BUY.size
	buy_button.hide()
	hint_label = HudStyle.compact_label(self, EggLayout.HINT, "", 12, HudStyle.MUTED)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	baby_label = HudStyle.compact_label(self, EggLayout.BABY_TEXT, "", 14)
	egg_label = HudStyle.compact_label(self, EggLayout.EGG_TEXT, "", 14)
	for label in [name_label, price_label, hint_label, baby_label, egg_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	art = Control.new()
	art.name = "EggArt"
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	HudStyle.place(self, art, Rect2(Vector2.ZERO, size))
	art.draw.connect(_draw_art)

func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path, "Texture2D") else null
	return _textures[path] as Texture2D

func render(model: EggModel, babies: int, tier: int, gold: int) -> void:
	var v: Dictionary = EggData.offer_view(config, model.offer, gold)
	name_label.text = str(v.name)
	price_label.text = str(v.price)
	hint_label.text = str(v.hint)
	buy_button.disabled = not bool(v.can_buy)
	buy_button.visible = not model.offer.is_empty()
	baby_label.text = EggData.baby_line(config, babies, tier)
	egg_label.text = EggData.egg_line(model.all_rounds_left(tier))
	view = {"offer": model.offer, "art": str(v.art)}
	art.queue_redraw()

func _draw_art() -> void:
	if view.is_empty():
		return
	var portrait: Texture2D = _texture(str(view.art))
	if portrait != null:
		var tint: Color = Color(1, 1, 1, 0.35) if str(view.offer).is_empty() else Color.WHITE
		art.draw_texture_rect(portrait, EggLayout.OFFER_ART.grow(-4), false, tint)
	var baby_icon: Texture2D = _texture(str(config.art.icons.baby))
	if baby_icon != null:
		art.draw_texture_rect(baby_icon, EggLayout.BABY_ICON, false)
	var egg_icon: Texture2D = _texture(str(config.art.icons.egg))
	if egg_icon != null:
		art.draw_texture_rect(egg_icon, EggLayout.EGG_ICON, false)
