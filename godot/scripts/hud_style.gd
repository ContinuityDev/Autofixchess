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

const DEEP := Color("#464c5c")
const ACCENT := Color("#1195ec")
const SHADOW := Color("#2d334b")
const POSITIVE := Color("#8ede1d")
const NEGATIVE := Color("#f74f4f")
const BAR_YELLOW := Color("#f7d51d")
static var _economy_config: Dictionary = {}

static func rarity_tier(species: String) -> String:
	if _economy_config.is_empty():
		_economy_config = EconomyData.load_config()
	return str(_economy_config.get("unit_tiers", {}).get(species, "Common"))

static func rarity_color(species: String) -> Color:
	var tier := rarity_tier(species)
	if not _economy_config.get("unit_tiers", {}).has(species):
		return Color("#a0a0a0")
	var fallback := "#e58ee5" if tier == "Special" else "#a0a0a0"
	return Color(str(_economy_config.get("tier_colors", {}).get(tier, fallback)))

static func box_style(fill: Color, border := Color.BLACK, border_width := 6, radius := 17, shadow := true) -> StyleBoxFlat:
	var box := style(fill, border, border_width, radius)
	if shadow:
		box.shadow_color = SHADOW
		box.shadow_size = 4
		box.shadow_offset = Vector2(4, 4)
	return box

static func card_button(parent: Control, rect: Rect2) -> Button:
	var b := button(parent, rect, "")
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_stylebox_override("normal", box_style(DARK))
	b.add_theme_stylebox_override("hover", box_style(ACCENT))
	b.add_theme_stylebox_override("pressed", box_style(ACCENT.darkened(0.2)))
	b.add_theme_stylebox_override("disabled", box_style(DARK))
	var focus := box_style(DARK, GOLD, 6, 17, false)
	focus.draw_center = false # Keep the hover fill visible beneath the focus ring.
	b.add_theme_stylebox_override("focus", focus)
	return b

static func chip(parent: Control, rect: Rect2, fill := DEEP) -> Panel:
	return panel(parent, rect, fill, 3, 10)

static func outlined_label(parent: Control, rect: Rect2, value: String, font_size: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := label(parent, rect, value, font_size, color, align)
	l.add_theme_color_override("font_outline_color", Color("#17202B"))
	l.add_theme_constant_override("outline_size", 4)
	return l

static func fit_font_size(face: Font, value: String, max_width: float, max_size: int, min_size: int) -> int:
	for font_size in range(max_size, min_size - 1, -1):
		if face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= max_width:
			return font_size
	return min_size

static func bubbly_button(parent: Control, rect: Rect2, value: String, fill := DARK, font_size := 24, text_color := Color.WHITE) -> Button:
	var b := button(parent, rect, value, fill, font_size, text_color)
	b.add_theme_stylebox_override("normal", box_style(fill, Color.BLACK, 3, 12))
	b.add_theme_stylebox_override("hover", box_style(PANEL, Color.BLACK, 3, 12))
	b.add_theme_stylebox_override("disabled", box_style(fill, Color.BLACK, 3, 12))
	var pressed := box_style(fill.darkened(0.2), Color.BLACK, 3, 12)
	pressed.shadow_offset = Vector2(1, 1)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	b.add_theme_constant_override("shadow_offset_x", 2)
	b.add_theme_constant_override("shadow_offset_y", 2)
	return b

# Jost has generous ascent/descent metrics. Tight fixed-height labels keep
# the specified point size by removing excess vertical font spacing.
static func compact_label(parent: Control, rect: Rect2, value: String, font_size: int, color := Color.WHITE, max_height := 0.0) -> Label:
	var l := label(parent, rect, value, font_size, color)
	var limit := rect.size.y if max_height <= 0.0 else max_height
	var excess := maxi(0, ceili(font().get_height(font_size) - limit))
	if excess > 0:
		var face := FontVariation.new()
		var base := font()
		if base is FontVariation:
			face.base_font = base.base_font
			face.variation_opentype = base.variation_opentype
		else:
			face.base_font = base
		face.spacing_top = -ceili(excess * 0.5)
		face.spacing_bottom = -floori(excess * 0.5)
		l.add_theme_font_override("font", face)
	# Pin both minimum and actual size so Labels cannot grow back to the
	# unspaced Jost ascent/descent (or outline padding) on the next frame.
	l.custom_minimum_size = rect.size
	l.size = rect.size
	l.clip_text = true
	return l
