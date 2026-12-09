extends Control
class_name GameOverView

signal new_game_requested

const PANEL = Rect2(648, 100, 720, 640)
var panel: Panel
var title_label: Label
var rank_label: Label
var subtitle_label: Label
var standings_rows: Array[Panel] = []
var new_game_button: Button

static func ordinal(rank: int) -> String:
	var suffix: String = "th"
	if rank % 100 not in [11, 12, 13]:
		match rank % 10:
			1: suffix = "st"
			2: suffix = "nd"
			3: suffix = "rd"
	return str(rank) + suffix

func _ready() -> void:
	z_index = 210
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = HudLayout.VIEWPORT.size
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, dim, HudLayout.VIEWPORT)
	panel = HudStyle.panel(self, PANEL, HudStyle.PANEL)
	panel.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	title_label = HudStyle.compact_label(panel, Rect2(0, 20, 720, 56), "", 44)
	rank_label = HudStyle.compact_label(panel, Rect2(0, 78, 720, 72), "", 60, HudStyle.GOLD)
	subtitle_label = HudStyle.compact_label(panel, Rect2(0, 154, 720, 32), "", 24)
	new_game_button = HudStyle.bubbly_button(panel, Rect2(260, 566, 200, 56), "New game", HudStyle.ACCENT, 26)
	new_game_button.pressed.connect(func(): new_game_requested.emit())
	hide()

func show_result(lobby: LobbyModel, stage: int) -> void:
	var rank: int = lobby.self_rank()
	title_label.text = "Victory!" if rank == 1 else "Game over"
	rank_label.text = ordinal(rank) + " place"
	subtitle_label.text = "Last player standing" if rank == 1 else "Eliminated in stage %d" % stage
	for row in standings_rows:
		row.free()
	standings_rows.clear()
	var entries: Array[Dictionary] = lobby.final_standings()
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var own: bool = bool(entry.is_self)
		var row: Panel = HudStyle.panel(panel, Rect2(40, 204 + 42 * i, 640, 38), HudStyle.ACCENT.darkened(0.35) if own else HudStyle.DEEP, 2, 8)
		row.set_meta("is_self", own)
		row.set_meta("player_name", str(entry.name))
		standings_rows.append(row)
		HudStyle.compact_label(row, Rect2(8, 0, 62, 38), ordinal(int(entry.rank)), 22)
		HudStyle.icon(row, Rect2(82, 3, 32, 32), "res://assets/pokemon/%s.png" % str(entry.species))
		var name_label: Label = HudStyle.compact_label(row, Rect2(128, 0, 380, 38), str(entry.name), 24)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		HudStyle.compact_label(row, Rect2(520, 0, 110, 38), "%d HP" % int(entry.life), 22)
	show()
