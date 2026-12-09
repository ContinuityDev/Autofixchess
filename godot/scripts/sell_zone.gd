extends Control
class_name SellZone

var highlighted := false
var sell_text := "Drop here to sell for 0 gold"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func configure(is_visible: bool, text_value: String, hover: bool = false) -> void:
	visible = is_visible
	sell_text = text_value
	highlighted = hover
	queue_redraw()

func _draw() -> void:
	var color := Color("#6B8BB2", 0.8) if highlighted else Color("#61738A", 0.8)
	draw_rect(Rect2(Vector2.ZERO, size), color, true)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#AAB8C8", 0.9), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.55), sell_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 25, Color.WHITE)
