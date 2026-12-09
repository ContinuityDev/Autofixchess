extends Control
class_name BoardHUD

signal level_changed(value: int)
signal phase_changed(value: String)
signal ready_pressed

# Preserve the original public labels and methods.
var level_label: Label
var phase_label: Label
var gold_label: Label
var team_label: Label
var xp_label: Label
var xp_bar: ProgressBar
var round_label: Label
var streak_label: Label
var streak_pill: Panel
var phase_button: Button
var left_rail: Panel
var rail_buttons: Array[Button] = []
var logo_cell: Panel
var exit_button: Button
var stage_header: Panel
var timer_bar: Panel
var timer_fill: Panel
var player_cells: Array[Control] = []
var hp_pills: Array[Panel] = []
var life_box: Panel
var gold_box: Panel
var team_box: Panel
var dev_controls: Control
var synergy_panel: SynergyPanel
var life_label: Label
var player_life_label: Label
var opponent: Control
var opponent_icon: TextureRect
var opponent_label: Label
var player_portraits: Array[Portrait] = []
var hp_labels: Array[Label] = []
var timeline: Control
var phase_chip: Panel
var phase_chip_label: Label
var countdown_label: Label
var timeline_badges: Array[Panel] = []
var badge_tag_labels: Array[Label] = []
var badge_number_labels: Array[Label] = []
var ready_button: Button

class Portrait extends Control:
	var sprite: Texture2D
	var is_self := false
	func _draw() -> void:
		var p := size * 0.5
		draw_circle(p, 41, Color.BLACK)
		draw_circle(p, 37, Color("#5bd37a") if is_self else Color("#f3cc58"))
		draw_circle(p, 32, Color("#42566d"))
		if sprite != null:
			var s := sprite.get_size() * minf(2.0, 60.0 / maxf(sprite.get_width(), sprite.get_height()))
			draw_texture_rect(sprite, Rect2(p - s * 0.5, s), false)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	size = HudLayout.VIEWPORT.size
	_build_rail()
	_build_header()
	_build_players()
	life_box = _stat_box(HudLayout.LIFE, "heart")
	gold_box = _stat_box(HudLayout.GOLD, "money")
	team_box = _stat_box(HudLayout.TEAM, "pokeball")
	life_label = HudStyle.label(life_box, Rect2(42, 3, 76, 48), "100", 30)
	gold_label = HudStyle.label(gold_box, Rect2(42, 3, 65, 48), "5", 30)
	team_label = HudStyle.label(team_box, Rect2(43, 3, 88, 48), "0/2", 30)
	_build_dev()
	# Created after the stat boxes so its lower-left corner overlays Life.
	synergy_panel = SynergyPanel.new()
	add_child(synergy_panel)
	# Legacy label references remain valid; the visible XP and level now live in ShopView.
	level_label = _hidden_label()
	phase_label = _hidden_label()
	xp_label = _hidden_label()
	xp_bar = ProgressBar.new()
	xp_bar.hide()
	add_child(xp_bar)
	_build_timeline()

func _hidden_label() -> Label:
	var label := Label.new()
	label.hide()
	add_child(label)
	return label

func _build_rail() -> void:
	left_rail = HudStyle.panel(self, HudLayout.LEFT_RAIL, HudStyle.PANEL, 4, 0)
	logo_cell = HudStyle.panel(left_rail, HudLayout.LOGO, HudStyle.DARK, 2, 0)
	HudStyle.icon(logo_cell, Rect2(13, 13, 54, 54), "res://assets/hud/pokeball.png")
	var glyphs := ["▦", "▤", "▣", "▥", "⚙"]
	for i in range(5):
		var b := HudStyle.button(left_rail, HudLayout.rail_button(i), glyphs[i], HudStyle.DARK, 36)
		HudStyle.button_fill(b, HudStyle.DARK, 0, 4)
		rail_buttons.append(b)
	exit_button = HudStyle.button(left_rail, HudLayout.EXIT, "↪", HudStyle.DARK, 36)
	HudStyle.button_fill(exit_button, HudStyle.DARK, 0, 4)

func _build_header() -> void:
	stage_header = HudStyle.panel(self, HudLayout.STAGE)
	round_label = HudStyle.label(stage_header, Rect2(12, 0, 122, 60), "Stage 1", 28)
	HudStyle.icon(stage_header, Rect2(144, 10, 40, 40), "res://assets/pokemon/pikachu.png")
	HudStyle.label(stage_header, Rect2(187, 0, 98, 60), "Rookie", 28, HudStyle.GOLD)
	HudStyle.label(stage_header, Rect2(290, 0, 124, 60), "Trainer", 28)
	opponent = Control.new()
	opponent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(stage_header, opponent, Rect2(414, 0, 300, 60))
	HudStyle.label(opponent, Rect2(0, 0, 40, 60), "vs", 24)
	opponent_icon = HudStyle.icon(opponent, Rect2(42, 10, 40, 40), "res://assets/pokemon/geodude.png")
	opponent_label = HudStyle.label(opponent, Rect2(86, 0, 210, 60), "Wild Team", 28, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	opponent.hide()
	timer_bar = HudStyle.panel(self, HudLayout.TIMER, Color.BLACK, 4, 7)
	timer_fill = HudStyle.panel(timer_bar, Rect2(4, 4, HudLayout.TIMER.size.x - 8, HudLayout.TIMER.size.y - 8), Color("#f7d51d"), 0, 4)

func _build_players() -> void:
	var species := ["pikachu", "squirtle", "bulbasaur", "machop", "abra", "eevee", "geodude", "gastly"]
	var health := [100, 76, 63, 55, 43, 35, 24, 14]
	for i in range(8):
		var cell := Control.new()
		cell.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.tooltip_text = "Trainer" if i == 0 else "Player %d" % (i+1)
		cell.set_meta("player_name", cell.tooltip_text)
		HudStyle.place(self, cell, HudLayout.player_cell(i))
		player_cells.append(cell)
		var portrait := Portrait.new()
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.is_self = i == 0
		portrait.sprite = UnitView._get_cached_texture("res://assets/pokemon/%s.png" % species[i])
		HudStyle.place(cell, portrait, Rect2(3.5, 0, 82, 82))
		player_portraits.append(portrait)
		var pill := HudStyle.panel(cell, HudLayout.relative(HudLayout.hp_pill(i), HudLayout.player_cell(i)), HudStyle.DARK, 3, 15)
		hp_pills.append(pill)
		var label := HudStyle.label(pill, Rect2(0, 0, 62, 30), str(health[i]), 20)
		hp_labels.append(label)
		if i == 0:
			player_life_label = label

func _stat_box(rect: Rect2, icon_name: String) -> Panel:
	var box := HudStyle.panel(self, rect)
	var style := HudStyle.style(HudStyle.PANEL, Color.BLACK, 6, 17)
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0
	box.add_theme_stylebox_override("panel", style)
	box.clip_contents = true
	HudStyle.icon(box, Rect2(6, 5, 45, 48), "res://assets/hud/%s-bg.png" % icon_name)
	HudStyle.icon(box, Rect2(rect.size.x - 39, 11, 32, 32), "res://assets/hud/%s.png" % icon_name)
	return box

func _build_dev() -> void:
	dev_controls = Control.new()
	dev_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, dev_controls, HudLayout.DEV)
	var minus := HudStyle.bubbly_button(dev_controls, Rect2(0, 0, 76, 44), "Level −", HudStyle.DARK, 17, Color(1, 1, 1, 0.85))
	minus.pressed.connect(func(): level_changed.emit(-1))
	var plus := HudStyle.bubbly_button(dev_controls, Rect2(80, 0, 76, 44), "Level +", HudStyle.DARK, 17, Color(1, 1, 1, 0.85))
	plus.pressed.connect(func(): level_changed.emit(1))
	phase_button = HudStyle.bubbly_button(dev_controls, Rect2(160, 0, 124, 44), "Fight", HudStyle.DARK, 17, Color(1, 1, 1, 0.85))
	phase_button.pressed.connect(func(): phase_changed.emit("TOGGLE"))
	streak_pill = HudStyle.panel(self, Rect2(336, 56, 200, 30), HudStyle.DEEP, 3, 15)
	streak_label = HudStyle.label(streak_pill, Rect2(0, 0, 200, 30), "", 18)
	streak_pill.hide()

func update_values(level: int, phase: String, gold: int, team: int, maximum: int) -> void:
	if not is_node_ready():
		return
	level_label.text = "Level: %d" % level
	phase_label.text = "Phase: %s" % phase
	gold_label.text = str(gold)
	team_label.text = "%d/%d" % [team, maximum]
	phase_button.text = "Fight" if phase == "PICK" else "Return"
	opponent.visible = phase == "FIGHT"

func update_economy(current_xp: int, needed: int, round_number: int, streak_type: String, streak_value: int) -> void:
	if not is_node_ready():
		return
	xp_label.text = "XP: MAX" if needed == 0 else "XP: %d / %d" % [current_xp, needed]
	xp_bar.max_value = maxi(1, needed)
	xp_bar.value = 1 if needed == 0 else current_xp
	round_label.text = "Stage %d" % round_number
	streak_pill.visible = not streak_type.is_empty() and streak_value >= 1
	streak_label.text = "%s streak %d" % [streak_type.capitalize(), streak_value + 1] if streak_pill.visible else ""
	streak_label.add_theme_color_override("font_color", HudStyle.POSITIVE if streak_type.to_upper() == "WIN" else HudStyle.NEGATIVE)

func update_combat_ui(life: int, timer_fraction: float) -> void:
	life_label.text = str(life)
	player_life_label.text = str(life)
	timer_fill.size.x = (HudLayout.TIMER.size.x - 8) * clampf(timer_fraction, 0.0, 1.0)
	timer_fill.visible = timer_fraction > 0.0

func update_synergies(counts: Dictionary, config: Dictionary) -> void:
	synergy_panel.update_counts(counts, config)

func update_players(entries: Array) -> void:
	for i in range(player_cells.size()):
		var cell: Control = player_cells[i]
		cell.visible = i < entries.size()
		if not cell.visible:
			continue
		var entry: Dictionary = entries[i]
		var portrait: Portrait = player_portraits[i]
		var sprite: Texture2D = UnitView._get_cached_texture("res://assets/pokemon/%s.png" % str(entry.species))
		var own: bool = bool(entry.is_self)
		var living: bool = bool(entry.alive)
		var tint: Color = Color.WHITE if living else Color(0.45, 0.45, 0.45)
		if portrait.sprite != sprite or portrait.is_self != own or portrait.modulate != tint:
			portrait.sprite = sprite
			portrait.is_self = own
			portrait.modulate = tint
			portrait.queue_redraw()
		cell.tooltip_text = str(entry.tooltip)
		cell.set_meta("player_name", str(entry.name))
		hp_labels[i].text = str(entry.life) if living else "0"
		if own:
			player_life_label = hp_labels[i]

func update_opponent(info: Dictionary) -> void:
	if info.is_empty():
		return
	var opponent_name: String = str(info.get("opponent_name", info.get("name", "Wild Team")))
	var species: String = str(info.get("opponent_species", info.get("species", "geodude")))
	if bool(info.get("ghost", false)):
		opponent_name = "Ghost of " + opponent_name
	if opponent_label.text != opponent_name:
		opponent_label.text = opponent_name
		opponent_label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), opponent_name, opponent_label.size.x, 28, 1))
	opponent_icon.texture = UnitView._get_cached_texture("res://assets/pokemon/%s.png" % species)

func _build_timeline() -> void:
	timeline = Control.new()
	timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, timeline, TimerLayout.TIMELINE)
	phase_chip = HudStyle.panel(timeline, TimerLayout.PHASE_CHIP, HudStyle.ACCENT, 4, 12)
	phase_chip_label = HudStyle.compact_label(phase_chip, Rect2(Vector2.ZERO, TimerLayout.PHASE_CHIP.size), "PICK", 24)
	countdown_label = HudStyle.compact_label(timeline, TimerLayout.COUNTDOWN, "20s", 32, Color.WHITE, 36.0)
	countdown_label.add_theme_color_override("font_outline_color", Color("#17202B"))
	countdown_label.add_theme_constant_override("outline_size", 4)
	for i in range(TimerLayout.BADGE_COUNT):
		var badge: Panel = HudStyle.panel(timeline, TimerLayout.badge(i), HudStyle.DEEP, 3, 8)
		timeline_badges.append(badge)
		badge_tag_labels.append(HudStyle.compact_label(badge, TimerLayout.BADGE_TAG, "", 13))
		badge_number_labels.append(HudStyle.compact_label(badge, TimerLayout.BADGE_NUMBER, "", 20))
	ready_button = HudStyle.bubbly_button(timeline, TimerLayout.READY, "Ready (R)", HudStyle.ACCENT, 22)
	ready_button.pressed.connect(func(): ready_pressed.emit())
	timeline.hide()

func set_timer_low(low: bool) -> void:
	var style: StyleBoxFlat = timer_fill.get_theme_stylebox("panel") as StyleBoxFlat
	var fill: Color = HudStyle.NEGATIVE if low else HudStyle.BAR_YELLOW
	if style != null and style.bg_color != fill:
		style.bg_color = fill

func set_ready_enabled(enabled: bool) -> void:
	ready_button.disabled = not enabled

func update_timeline(snapshot: Dictionary) -> void:
	if timeline == null:
		return
	if snapshot.is_empty() or not bool(snapshot.get("enabled", false)):
		timeline.hide()
		return
	timeline.show()
	var phase_text: String = str(snapshot.phase_text)
	if phase_chip_label.text != phase_text:
		phase_chip_label.text = phase_text
		phase_chip_label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), phase_text, TimerLayout.PHASE_CHIP.size.x - 8, 24, 12))
	var chip_style: StyleBoxFlat = phase_chip.get_theme_stylebox("panel") as StyleBoxFlat
	chip_style.bg_color = HudStyle.ACCENT if phase_text == "PICK" else (HudStyle.NEGATIVE if phase_text == "FIGHT" else HudStyle.DEEP)
	var countdown: String = str(snapshot.countdown_text)
	if countdown_label.text != countdown:
		countdown_label.text = countdown
		countdown_label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), countdown, TimerLayout.COUNTDOWN.size.x - 4, 32, 12))
	countdown_label.add_theme_color_override("font_color", HudStyle.NEGATIVE if bool(snapshot.low) else Color.WHITE)
	countdown_label.modulate.a = 0.55 if bool(snapshot.paused) else 1.0
	set_timer_low(bool(snapshot.low))
	var badges: Array = snapshot.badges
	for i in range(timeline_badges.size()):
		var badge: Panel = timeline_badges[i]
		badge.visible = i < badges.size()
		if not badge.visible:
			continue
		var info: Dictionary = badges[i]
		var tag: String = str(info.tag)
		var style: StyleBoxFlat = badge.get_theme_stylebox("panel") as StyleBoxFlat
		style.bg_color = Color("#4f8f3a") if bool(info.pve) else HudStyle.DEEP
		style.border_color = HudStyle.GOLD if bool(info.current) else Color.BLACK
		badge_tag_labels[i].text = tag
		badge_tag_labels[i].add_theme_color_override("font_color", HudStyle.GOLD if tag in ["AREA", "EMERA"] else Color.WHITE)
		badge_number_labels[i].text = str(info.stage)
	ready_button.text = "Ready (%s)" % str(snapshot.get("ready_key", "R"))
	ready_button.visible = str(snapshot.phase) == StageTimerModel.PHASE_PICK
	set_ready_enabled(bool(snapshot.can_ready))
