extends Control
class_name SynergyPanel

var config: Dictionary = {}
var entries: Array[Dictionary] = []
var rows: Array[Panel] = []
var scroll: ScrollContainer
var content: Control
var _last_counts: Dictionary = {}
var _has_updated := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	position = HudLayout.SYNERGIES.position
	size = HudLayout.SYNERGIES.size
	HudStyle.panel(self, Rect2(Vector2.ZERO, size))
	HudStyle.label(self, Rect2(8, 25, 212, 65), "Synergies", 44)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.clip_contents = true
	scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var row_origin := HudLayout.SYNERGY_ROW.position - position
	HudStyle.place(self, scroll, Rect2(row_origin, Vector2(202, size.y - row_origin.y - 12)))
	content = Control.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.custom_minimum_size = Vector2(202, 0)
	scroll.add_child(content)

func update_counts(counts: Dictionary, p_config: Dictionary) -> void:
	if _has_updated and counts == _last_counts and config == p_config:
		return
	_has_updated = true
	config = p_config
	_last_counts = counts.duplicate()
	entries = SynergyModel.sorted_entries(counts, config)
	for row in rows:
		content.remove_child(row)
		row.queue_free()
	rows.clear()
	content.custom_minimum_size = Vector2(202, maxi(0, entries.size() * HudLayout.SYNERGY_ROW_PITCH - 14))
	for j in range(entries.size()):
		var entry := entries[j]
		var active := int(entry.tier) > 0
		var row := HudStyle.panel(content, Rect2(0, j * HudLayout.SYNERGY_ROW_PITCH, 202, 79),
			HudStyle.DARK if active else Color.TRANSPARENT, 3 if active else 0, 12)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.set_meta("type", entry.type)
		row.set_meta("tier", entry.tier)
		row.set_meta("count", entry.count)
		rows.append(row)
		HudStyle.icon(row, Rect2(8, 15, 48, 48), "res://assets/types/%s.png" % entry.type)
		HudStyle.label(row, Rect2(58, 6, 42, 67), str(entry.count), 45, Color.WHITE if active else Color("#b8b8b8"))
		var thresholds: Array = entry.thresholds
		var cell_width := 98.0 / maxi(1, thresholds.size())
		for i in range(thresholds.size()):
			var color := HudStyle.MUTED
			if i + 1 == int(entry.tier):
				color = HudStyle.GOLD
			elif i + 1 < int(entry.tier):
				color = Color.WHITE
			var threshold := HudStyle.label(row, Rect2(99 + i * cell_width, 6, cell_width, 33), str(int(thresholds[i])), 22, color)
			threshold.set_meta("threshold_index", i + 1)
			threshold.set_meta("highlighted", i + 1 == int(entry.tier))
		var name_text := str(entry.type).capitalize()
		var text_width := HudStyle.font().get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var name_size := mini(22, floori(22.0 * 100.0 / maxf(1.0, text_width)))
		HudStyle.label(row, Rect2(99, 40, 100, 34), name_text, name_size)
