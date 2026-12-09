extends Control
class_name BoardHUD

signal level_changed(value: int)
signal phase_changed(value: String)

var level_label: Label
var phase_label: Label
var gold_label: Label
var team_label: Label
var xp_label: Label
var xp_bar: ProgressBar
var round_label: Label
var streak_label: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var panel := PanelContainer.new()
	panel.position = Vector2(24, 20)
	panel.custom_minimum_size = Vector2(650, 128)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)

	# Information occupies its own fixed-width column.
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(190, 0)
	info.add_theme_constant_override("separation", 0)
	row.add_child(info)

	level_label = _make_label("Level: 2")
	phase_label = _make_label("Phase: PICK")
	gold_label = _make_label("Gold: 0")
	team_label = _make_label("Team: 0 / 2")

	info.add_child(level_label)
	xp_label = _make_label("XP: 0 / 2")
	xp_label.add_theme_font_size_override("font_size", 13)
	info.add_child(xp_label)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(0, 5)
	xp_bar.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#414A57")
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#72B9EE")
	xp_bar.add_theme_stylebox_override("background", track)
	xp_bar.add_theme_stylebox_override("fill", fill)
	info.add_child(xp_bar)
	info.add_child(phase_label)
	info.add_child(gold_label)
	info.add_child(team_label)

	# Controls occupy a separate column.
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	row.add_child(controls)

	var level_row := HBoxContainer.new()
	level_row.add_theme_constant_override("separation", 8)
	controls.add_child(level_row)

	var minus := Button.new()
	minus.text = "Level −"
	minus.custom_minimum_size = Vector2(100, 38)
	minus.pressed.connect(func():
		level_changed.emit(-1)
	)
	level_row.add_child(minus)

	var plus := Button.new()
	plus.text = "Level +"
	plus.custom_minimum_size = Vector2(100, 38)
	plus.pressed.connect(func():
		level_changed.emit(1)
	)
	level_row.add_child(plus)

	var phase_button := Button.new()
	phase_button.text = "Toggle PICK / FIGHT"
	phase_button.custom_minimum_size = Vector2(210, 38)
	phase_button.pressed.connect(func():
		phase_changed.emit("TOGGLE")
	)
	controls.add_child(phase_button)

	# Use spare horizontal space in the existing top-left panel.
	var round_info := VBoxContainer.new()
	row.add_child(round_info)
	round_label = _make_label("Round: 1")
	streak_label = _make_label("No streak")
	round_info.add_child(round_label)
	round_info.add_child(streak_label)


func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	return label


func update_values(
	level: int,
	phase: String,
	gold: int,
	team: int,
	maximum: int
) -> void:
	if not is_node_ready():
		return

	level_label.text = "Level: %d" % level
	phase_label.text = "Phase: %s" % phase
	gold_label.text = "Gold: %d" % gold
	team_label.text = "Team: %d / %d" % [team, maximum]

func update_economy(current_xp: int, needed: int, round_number: int, streak_type: String, streak_value: int) -> void:
	if not is_node_ready():
		return
	xp_label.text = "XP: MAX" if needed == 0 else "XP: %d / %d" % [current_xp, needed]
	xp_bar.max_value = maxi(1, needed)
	xp_bar.value = 1 if needed == 0 else current_xp
	round_label.text = "Round: %d" % round_number
	if streak_type == "":
		streak_label.text = "No streak"
	else:
		streak_label.text = "%s streak: %d" % [streak_type.capitalize(), streak_value + 1]
