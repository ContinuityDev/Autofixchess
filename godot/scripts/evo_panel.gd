extends Control
class_name EvoPanel

signal mega_pressed
signal next_pressed
var config: Dictionary = {}
var title_label: Label
var mega_label: Label
var target_label: Label
var eevee_label: Label
var magikarp_label: Label
var hint_label: Label
var mega_button: Button
var next_button: Button
var art: Control
var view: Dictionary = {}
var _textures: Dictionary = {}

func _ready() -> void:
	position = EvoLayout.PANEL.position
	size = EvoLayout.PANEL.size
	mouse_filter = MOUSE_FILTER_STOP
	HudStyle.panel(self, Rect2(Vector2.ZERO, size)).add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	title_label = HudStyle.compact_label(self, EvoLayout.TITLE, str(config.text.title), 20)
	mega_label = HudStyle.compact_label(self, EvoLayout.MEGA_TEXT, "", 16, HudStyle.GOLD)
	target_label = HudStyle.compact_label(self, EvoLayout.MEGA_TARGET, "", 13)
	mega_button = _compact_button(EvoLayout.MEGA_BUTTON, str(config.text.mega_button))
	next_button = _compact_button(EvoLayout.NEXT_BUTTON, str(config.text.next_button))
	mega_button.pressed.connect(func(): mega_pressed.emit())
	next_button.pressed.connect(func(): next_pressed.emit())
	next_button.hide()
	eevee_label = HudStyle.compact_label(self, EvoLayout.EEVEE_TEXT, "", 14)
	magikarp_label = HudStyle.compact_label(self, EvoLayout.MAGIKARP_TEXT, "", 14)
	hint_label = HudStyle.compact_label(self, EvoLayout.HINT, str(config.text.hint), 12, HudStyle.MUTED)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [mega_label, target_label, eevee_label, magikarp_label, hint_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	art = Control.new()
	art.name = "EvoArt"
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	HudStyle.place(self, art, Rect2(Vector2.ZERO, size))
	art.draw.connect(_draw_art)

func _compact_button(rect: Rect2, text: String) -> Button:
	var button: Button = HudStyle.button(self, rect, text, HudStyle.DARK, 16)
	# Trim Jost's generous line metrics so the actual button fits its 28 px rect.
	var face: FontVariation = FontVariation.new()
	var base: Font = HudStyle.font()
	if base is FontVariation:
		face.base_font = (base as FontVariation).base_font
		face.variation_opentype = (base as FontVariation).variation_opentype
	else:
		face.base_font = base
	var excess: int = maxi(0, ceili(base.get_height(16) + 6.0 - rect.size.y))
	face.spacing_top = -ceili(excess * 0.5)
	face.spacing_bottom = -(excess - ceili(excess * 0.5))
	button.add_theme_font_override("font", face)
	button.size = rect.size
	return button

func render(model: EvoModel, board: BoardModel, synergy: Dictionary) -> void:
	var cur: Dictionary = model.current_mega(board, synergy)
	mega_label.text = EvoData.mega_line(config, model.mega_stones, model.mega_granted)
	target_label.text = EvoData.target_line(config, board.get_unit(str(cur.get("unit", ""))), str(cur.get("form", "")))
	mega_button.disabled = model.mega_stones <= 0 or cur.is_empty() or board.phase != BoardModel.PHASE_PICK
	next_button.visible = model.mega_candidates(board, synergy).size() >= 2
	eevee_label.text = EvoData.eevee_line(config, board)
	magikarp_label.text = EvoData.magikarp_line(config, board, model.stacks)
	view = {"stones": model.mega_stones}
	art.queue_redraw()

func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path, "Texture2D") else null
	return _textures[path] as Texture2D

func _draw_art() -> void:
	if view.is_empty():
		return
	var mega_icon: Texture2D = _texture(str(config.art.icons.mega_stone))
	if mega_icon != null:
		var tint: Color = Color(1, 1, 1, 0.35) if int(view.stones) == 0 else Color.WHITE
		art.draw_texture_rect(mega_icon, EvoLayout.MEGA_ICON, false, tint)
	var eevee_icon: Texture2D = _texture(str(config.art.icons.eevee))
	if eevee_icon != null:
		art.draw_texture_rect(eevee_icon, EvoLayout.EEVEE_ICON, false)
	var magikarp_icon: Texture2D = _texture(str(config.art.icons.magikarp))
	if magikarp_icon != null:
		art.draw_texture_rect(magikarp_icon, EvoLayout.MAGIKARP_ICON, false)
