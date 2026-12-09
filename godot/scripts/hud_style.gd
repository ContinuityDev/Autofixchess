extends RefCounted
class_name HudStyle

const PANEL := Color("#61738a")
const DARK := Color("#54596b")
const GOLD := Color("#ffc107")
const MUTED := Color("#c3cddf")
static var _font: Font

static func font() -> Font:
	if _font == null:
		var base := load("res://assets/fonts/Jost-VF.ttf") as Font
		if base == null:
			_font = ThemeDB.fallback_font
		else:
			var variation := FontVariation.new()
			variation.base_font = base
			variation.variation_opentype = {0x77676874: 600} # OpenType wght
			_font = variation
	return _font

static func style(fill: Color, border := Color.BLACK, width := 3, radius := 12) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(radius)
	return box

static func place(parent: Control, node: Control, rect: Rect2) -> void:
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size

static func panel(parent: Control, rect: Rect2, fill := PANEL, width := 6, radius := 17) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", style(fill, Color.BLACK, width, radius))
	place(parent, p, rect)
	return p

static func label(parent: Control, rect: Rect2, value: String, font_size: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = value
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.28))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	place(parent, l, rect)
	return l

static func icon(parent: Control, rect: Rect2, path: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UnitView._get_cached_texture(path) if not path.is_empty() else null
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, t, rect)
	return t

static func button(parent: Control, rect: Rect2, value: String, fill := DARK, font_size := 22, text_color := Color.WHITE) -> Button:
	var b := Button.new()
	b.text = value
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", font_size)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(key, text_color)
	b.add_theme_color_override("font_disabled_color", text_color.darkened(0.35))
	button_fill(b, fill)
	place(parent, b, rect)
	return b

static func button_fill(b: Button, fill: Color, radius := 12, border_width := 3) -> void:
	b.add_theme_stylebox_override("normal", style(fill, Color.BLACK, border_width, radius))
	b.add_theme_stylebox_override("hover", style(fill.lightened(0.1), Color.BLACK, border_width, radius))
	b.add_theme_stylebox_override("pressed", style(fill.darkened(0.12), Color.BLACK, border_width, radius))
	b.add_theme_stylebox_override("disabled", style(fill, Color.BLACK, border_width, radius))
