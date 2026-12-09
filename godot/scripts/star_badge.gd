extends RefCounted
class_name StarBadge

const STAR_SIZE := 15.0
const STAR_GAP := 2.0
const OUTLINE := 2.0
const PILL_COLOR := Color(0.09, 0.125, 0.169, 0.72)
const FILL_1 := Color("#FFE680")
const FILL_2 := Color("#FFD54A")
const FILL_3 := Color("#FFB300")
const EDGE := Color("#17202B")

static func rect(count: int, center_top: Vector2) -> Rect2:
	if count <= 0:
		return Rect2(center_top, Vector2.ZERO)
	var width := count * STAR_SIZE + (count - 1) * STAR_GAP + 6.0
	return Rect2(center_top - Vector2(width * 0.5, 0), Vector2(width, STAR_SIZE + 6.0))

static func draw(canvas: CanvasItem, count: int, center_top: Vector2) -> void:
	if count <= 0:
		return
	var pill := rect(count, center_top)
	canvas.draw_style_box(HudStyle.style(PILL_COLOR, Color.TRANSPARENT, 0, 8), pill)
	var fill := FILL_1 if count == 1 else (FILL_2 if count == 2 else FILL_3)
	for i in range(count):
		var center := pill.position + Vector2(3 + STAR_SIZE * 0.5 + i * (STAR_SIZE + STAR_GAP), pill.size.y * 0.5)
		var points := PackedVector2Array()
		for j in range(10):
			var angle := -PI * 0.5 + j * PI / 5.0
			var radius := STAR_SIZE * 0.5 if j % 2 == 0 else STAR_SIZE * 0.22
			points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		canvas.draw_colored_polygon(points, fill)
		points.append(points[0])
		canvas.draw_polyline(points, EDGE, OUTLINE, true)

static func _linear(channel: float) -> float:
	return channel / 12.92 if channel <= 0.04045 else pow((channel + 0.055) / 1.055, 2.4)

static func _luminance(color: Color) -> float:
	return 0.2126 * _linear(color.r) + 0.7152 * _linear(color.g) + 0.0722 * _linear(color.b)

static func contrast(a: Color, b: Color) -> float:
	var x := _luminance(a)
	var y := _luminance(b)
	return (maxf(x, y) + 0.05) / (minf(x, y) + 0.05)
