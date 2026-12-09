class_name ItemTooltip
extends Panel

var body: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 1000
	add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP, Color.BLACK, 3, 10, false))
	body = HudStyle.label(self, Rect2(10, 8, 300, 24), "", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	hide()

func show_item(id: String, point: Vector2) -> void:
	if not ItemData.has_item(id):
		hide()
		return
	show_details(ItemData.name_of(id), ItemData.describe_stats(id) + "\n" + ItemData.description_of(id) + EmeraData.tooltip_suffix(id), point)

func show_details(title: String, details: String, point: Vector2) -> void:
	if body == null:
		return
	var value := title + "\n" + details if not details.is_empty() else title
	var lines: Array[String] = []
	for paragraph in value.split("\n"):
		var line := ""
		for word in paragraph.split(" "):
			var next: String = word if line.is_empty() else line + " " + word
			if not line.is_empty() and HudStyle.font().get_string_size(next, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > 300:
				lines.append(line)
				line = word
			else:
				line = next
		lines.append(line)
	body.text = "\n".join(lines)
	var height := minf(1064.0, ceilf(HudStyle.font().get_height(18) * lines.size() + 4 * lines.size() + 20))
	body.size = Vector2(300, height - 16)
	size = Vector2(320, height)
	global_position = Vector2(clampf(point.x + 14, 0, 1920 - size.x), clampf(point.y + 14, 0, 1080 - size.y))
	show()
