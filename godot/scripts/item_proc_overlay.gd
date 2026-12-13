extends Control
class_name ItemProcOverlay

var effects: Dictionary = {}
var labels: Array[Dictionary] = []
var lines: Array[Dictionary] = []
var rings: Array[Dictionary] = []
var now_ms: int = 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	position = ItemEffectsLayout.OVERLAY.position
	size = ItemEffectsLayout.OVERLAY.size
	hide()

func begin(p_effects: Dictionary) -> void:
	effects = p_effects
	position = ItemEffectsLayout.OVERLAY.position
	size = ItemEffectsLayout.OVERLAY.size
	now_ms = 0
	_clear_entries()
	show()
	queue_redraw()

func _clear_entries() -> void:
	labels.clear()
	lines.clear()
	rings.clear()

func render(events: Array, p_now_ms: int, finished: bool) -> void:
	now_ms = p_now_ms
	_clear_entries()
	if not finished and not effects.is_empty():
		labels.assign(label_entries(events, now_ms, effects))
		lines.assign(line_entries(events, now_ms, effects))
		rings.assign(ring_entries(events, now_ms, effects))
	queue_redraw()

func end() -> void:
	_clear_entries()
	hide()
	queue_redraw()

static func label_entries(events: Array, now_ms: int, effects: Dictionary) -> Array:
	var out: Array = []
	var o: Dictionary = effects.overlay
	for ev in events:
		var age: int = now_ms - int(ev.t)
		if age < 0 or age > int(o.label_ms):
			continue
		var p: float = float(age) / float(o.label_ms)
		var item: String = str(ev.item)
		var pos: Vector2 = ItemEffectsLayout.cell_center(int(ev.x), int(ev.y)) + Vector2(0, float(o.label_offset_y) - float(o.rise_px) * p)
		pos.y = maxf(pos.y, float(o.min_label_y))
		out.append({"text": ItemEffectsData.label_text(effects, item, int(ev.amount)), "item": item, "pos": pos, "alpha": 1.0 - p, "color": ItemEffectsData.category_color(effects, str(ev.op))})
	if out.size() > int(o.max_labels):
		out = out.slice(out.size() - int(o.max_labels))
	return out

static func line_entries(events: Array, now_ms: int, effects: Dictionary) -> Array:
	var out: Array = []
	var o: Dictionary = effects.overlay
	for ev in events:
		var age: int = now_ms - int(ev.t)
		if ev.op not in o.line_ops or age < 0 or age > int(o.line_ms):
			continue
		out.append({"from": ItemEffectsLayout.cell_center(int(ev.sx), int(ev.sy)), "to": ItemEffectsLayout.cell_center(int(ev.x), int(ev.y)), "alpha": 1.0 - float(age) / float(o.line_ms), "color": ItemEffectsData.category_color(effects, str(ev.op)), "item": str(ev.item)})
	return out

static func ring_entries(events: Array, now_ms: int, effects: Dictionary) -> Array:
	var out: Array = []
	var o: Dictionary = effects.overlay
	for ev in events:
		var age: int = now_ms - int(ev.t)
		if ev.op not in o.ring_ops or age < 0 or age > int(o.ring_ms):
			continue
		var p: float = float(age) / float(o.ring_ms)
		out.append({"center": ItemEffectsLayout.cell_center(int(ev.x), int(ev.y)), "radius": float(o.ring_radius) * (0.25 + 0.75 * p), "alpha": 1.0 - p, "color": ItemEffectsData.category_color(effects, str(ev.op)), "item": str(ev.item)})
	return out

func _draw() -> void:
	if effects.is_empty():
		return
	var o: Dictionary = effects.overlay
	for r in rings:
		var color: Color = r.color
		color.a *= float(r.alpha)
		draw_arc(r.center, float(r.radius), 0.0, TAU, 48, color, ItemEffectsLayout.RING_WIDTH)
	for line in lines:
		var color: Color = line.color
		color.a *= float(line.alpha)
		draw_line(line["from"], line.to, color, ItemEffectsLayout.LINE_WIDTH)
	var icon_px: float = float(o.icon_px)
	var font_px: int = int(o.font_px)
	var font: Font = ThemeDB.fallback_font
	var stacked: Dictionary = {}
	for label in labels:
		var pos: Vector2 = label.pos
		# several labels over one cell (e.g. x2 + REVIVE) are drawn one above the other, not on top of each other
		var cell_key := Vector2i(roundi(pos.x), roundi((pos.y + 57.0) / 96.0))
		var stack_index: int = int(stacked.get(cell_key, 0))
		stacked[cell_key] = stack_index + 1
		pos.y = maxf(pos.y - float(stack_index) * (float(o.font_px) + 3.0), float(o.min_label_y))
		var value: String = str(label.text)
		var alpha: float = float(label.alpha)
		var color: Color = label.color
		color.a *= alpha
		var tex: Texture2D = ItemData.icon_texture(str(label.item))
		var icon_x: float = pos.x - icon_px - ItemEffectsLayout.ICON_GAP
		if value.is_empty():
			icon_x = pos.x - icon_px / 2.0
		if tex != null:
			draw_texture_rect(tex, Rect2(icon_x, pos.y - icon_px / 2.0, icon_px, icon_px), false, Color(1.0, 1.0, 1.0, alpha))
		if not value.is_empty():
			var baseline: Vector2 = pos + Vector2(0, 5)
			draw_string_outline(font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px, ItemEffectsLayout.OUTLINE_SIZE, Color(0.0, 0.0, 0.0, alpha))
			draw_string(font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px, color)
