extends Control
class_name OfflineMenuPanel

signal new_game_requested(options: Dictionary)
signal resume_requested
signal quit_requested
signal menu_opened
signal menu_closed

const CARD_COLOR: Color = Color(0.10, 0.14, 0.22, 0.96)
const INK: Color = Color("#f8fafc")
const MUTED: Color = Color("#cbd5e1")
const ACCENT: Color = Color("#93c5fd")
const BUTTON_FILL: Color = Color("#34445b")
const SELECTED_FILL: Color = Color("#285b8d")
const EDGE: Color = Color("#0c1523")

var config: Dictionary = {}
var model: OfflineMenuModel
var menu_button: Button
var overlay_root: Control
var card: Panel
var continue_button: Button
var start_button: Button
var seed_input: LineEdit
var status_label: Label
var preview_cards: Array[Panel] = []

var _body: Control
var _views: Array[Control] = []
var _nav: Array[Button] = []
var _diff_buttons: Array[Button] = []
var _settings_diff_buttons: Array[Button] = []
var _descriptions: Array[Label] = []
var _resolved_label: Label
var _preview_title: Label
var _enemy_toggle: CheckButton
var _timer_toggle: CheckButton
var _default_enemy: CheckButton
var _default_dps: CheckButton
var _default_timers: CheckButton
var _textures: Dictionary = {}
var _refreshing: bool = false
var _host_paused: bool = false
var _host_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT

func _init(p_config: Dictionary = {}, p_model: OfflineMenuModel = null) -> void:
	config = OfflineMenuData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else OfflineMenuModel.new(config)

func _ready() -> void:
	name = "OfflineMenuPanel"
	# Main (and its gameplay descendants) are suspended while the modal is
	# open. This child remains interactive, including on the initial launch.
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 1200
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = OfflineMenuLayout.OVERLAY.size
	menu_button = _button(self, OfflineMenuLayout.MENU_BUTTON, "Menu", 23)
	menu_button.name = "MenuButton"
	menu_button.pressed.connect(func(): set_menu_open(true))

	overlay_root = Control.new()
	overlay_root.name = "OfflineMenuOverlay"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.clip_contents = true
	HudStyle.place(self, overlay_root, OfflineMenuLayout.OVERLAY)

	var background: TextureRect = TextureRect.new()
	background.name = "DungeonBackground"
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_path: String = str(config.get("background", "res://assets/backgrounds/crystal_cave1.png"))
	if bg_path.to_lower().contains("town"):
		bg_path = "res://assets/backgrounds/crystal_cave1.png"
	background.texture = _texture(bg_path)
	HudStyle.place(overlay_root, background, OfflineMenuLayout.OVERLAY)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.06, 0.11, 0.58)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root, dim, OfflineMenuLayout.OVERLAY)

	card = Panel.new()
	card.name = "OfflineMenuCard"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", HudStyle.style(CARD_COLOR, Color("#0b1220"), 4, 18))
	HudStyle.place(overlay_root, card, OfflineMenuLayout.CARD)
	_label(card, OfflineMenuLayout.TITLE, str(config.get("title", "Pokemon Auto Chess")), 44)
	_label(card, OfflineMenuLayout.SUBTITLE, str(config.get("subtitle", "Offline Edition - Solo vs Bots")), 22, MUTED)
	for i in range(3):
		var tab: Button = _button(card, OfflineMenuLayout.nav_rect(i), ["Main", "New Game vs Bots", "Settings"][i], 19)
		tab.name = ["MainTab", "NewGameTab", "SettingsTab"][i]
		tab.pressed.connect(set_view.bind(i))
		_nav.append(tab)
	_body = Control.new()
	_body.name = "Body"
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(card, _body, OfflineMenuLayout.BODY)
	_build_main_view()
	_build_new_game_view()
	_build_settings_view()
	status_label = _label(card, OfflineMenuLayout.STATUS, "", 17, ACCENT)
	status_label.name = "Status"
	refresh()
	_set_host_paused(model.menu_open)

func _texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not _textures.has(path):
		_textures[path] = UnitView._get_cached_texture(path)
	return _textures[path] as Texture2D

func _label(parent: Control, rect: Rect2, value: String, font_size: int, color: Color = INK,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label: Label = Label.new()
	label.text = value
	label.clip_text = true
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	HudStyle.place(parent, label, rect)
	return label

func _style_button(button: Button, fill: Color) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var background: Color = fill
		if state == "hover":
			background = fill.lightened(0.1)
		elif state == "pressed":
			background = fill.darkened(0.12)
		elif state == "disabled":
			background = Color("#273344")
		var box: StyleBoxFlat = HudStyle.style(background, EDGE, 2, 9)
		box.content_margin_left = 12
		box.content_margin_right = 12
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(state, box)

func _button(parent: Control, rect: Rect2, value: String, font_size: int, fill: Color = BUTTON_FILL) -> Button:
	var button: Button = Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", font_size)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, INK)
	button.add_theme_color_override("font_disabled_color", Color("#94a3b8"))
	_style_button(button, fill)
	HudStyle.place(parent, button, rect)
	return button

func _new_view(node_name: String) -> Control:
	var view: Control = Control.new()
	view.name = node_name
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(_body, view, Rect2(Vector2.ZERO, OfflineMenuLayout.BODY.size))
	_views.append(view)
	return view

func _build_main_view() -> void:
	var view: Control = _new_view("MainView")
	continue_button = _button(view, OfflineMenuLayout.main_btn_rect(0), "Continue / Resume Run", 25, SELECTED_FILL)
	continue_button.name = "ContinueButton"
	continue_button.pressed.connect(_resume_run)
	var new_button: Button = _button(view, OfflineMenuLayout.main_btn_rect(1), "New Game vs Bots", 25)
	new_button.name = "NewGameButton"
	new_button.pressed.connect(set_view.bind(OfflineMenuData.VIEW_NEW_GAME))
	var settings_button: Button = _button(view, OfflineMenuLayout.main_btn_rect(2), "Settings", 25)
	settings_button.name = "SettingsButton"
	settings_button.pressed.connect(set_view.bind(OfflineMenuData.VIEW_SETTINGS))
	var quit_button: Button = _button(view, OfflineMenuLayout.main_btn_rect(3), "Quit", 25)
	quit_button.name = "QuitButton"
	quit_button.pressed.connect(_quit)

func _make_difficulty_buttons(view: Control, settings: bool) -> Array[Button]:
	var buttons: Array[Button] = []
	_label(view, OfflineMenuLayout.DIFF_HEADING, "Default Bot Difficulty" if settings else "Bot Difficulty", 22, INK, HORIZONTAL_ALIGNMENT_LEFT)
	var diffs: Array = config.get("difficulties", [])
	for i in range(mini(4, diffs.size())):
		var info: Dictionary = diffs[i]
		var id: String = str(info.id)
		var button: Button = _button(view, OfflineMenuLayout.diff_btn_rect(i), str(info.label), 20)
		button.name = "Difficulty%d" % i
		button.tooltip_text = str(info.description)
		button.pressed.connect(_select_difficulty.bind(id))
		buttons.append(button)
	var description: Label = _label(view, OfflineMenuLayout.DIFF_DESCRIPTION, "", 18, MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_descriptions.append(description)
	return buttons

func _check_button(parent: Control, rect: Rect2, value: String) -> CheckButton:
	var button: CheckButton = CheckButton.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", 20)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, INK)
	_style_button(button, BUTTON_FILL)
	HudStyle.place(parent, button, rect)
	return button

func _build_new_game_view() -> void:
	var view: Control = _new_view("NewGameView")
	_diff_buttons = _make_difficulty_buttons(view, false)
	_label(view, OfflineMenuLayout.SEED_LABEL, "Run Seed", 20, INK, HORIZONTAL_ALIGNMENT_LEFT)
	seed_input = LineEdit.new()
	seed_input.name = "SeedInput"
	seed_input.placeholder_text = "Blank, number, or text"
	seed_input.add_theme_font_override("font", ThemeDB.fallback_font)
	seed_input.add_theme_font_size_override("font_size", 21)
	seed_input.add_theme_color_override("font_color", INK)
	seed_input.add_theme_color_override("font_placeholder_color", MUTED)
	seed_input.add_theme_color_override("caret_color", INK)
	seed_input.add_theme_color_override("selection_color", SELECTED_FILL)
	var input_box: StyleBoxFlat = HudStyle.style(Color("#172337"), Color("#52647c"), 2, 8)
	input_box.content_margin_left = 12
	input_box.content_margin_right = 12
	input_box.content_margin_top = 2
	input_box.content_margin_bottom = 2
	seed_input.add_theme_stylebox_override("normal", input_box)
	HudStyle.place(view, seed_input, OfflineMenuLayout.SEED_INPUT)
	seed_input.text_changed.connect(_seed_changed)
	var random_button: Button = _button(view, OfflineMenuLayout.RANDOMIZE, "Randomize", 20)
	random_button.name = "Randomize"
	random_button.pressed.connect(_randomize)
	_resolved_label = _label(view, OfflineMenuLayout.RESOLVED_SEED, "", 16, ACCENT, HORIZONTAL_ALIGNMENT_LEFT)
	_enemy_toggle = _check_button(view, OfflineMenuLayout.ENEMY_SYNERGIES, "Enemy Synergies")
	_enemy_toggle.name = "EnemySynergies"
	_enemy_toggle.toggled.connect(_set_enemy_synergies)
	_timer_toggle = _check_button(view, OfflineMenuLayout.PHASE_TIMERS, "Phase Timers")
	_timer_toggle.name = "PhaseTimers"
	_timer_toggle.toggled.connect(_set_phase_timers)
	_preview_title = _label(view, OfflineMenuLayout.PREVIEW_HEADING, "Opponents", 22, INK, HORIZONTAL_ALIGNMENT_LEFT)
	for i in range(7):
		preview_cards.append(_make_preview_card(view, i))
	start_button = _button(view, OfflineMenuLayout.START, "Start New Game", 24, SELECTED_FILL)
	start_button.name = "StartButton"
	start_button.pressed.connect(_start_run)

func _make_preview_card(parent: Control, idx: int) -> Panel:
	var preview: Panel = Panel.new()
	preview.name = "Preview%d" % idx
	preview.mouse_filter = Control.MOUSE_FILTER_PASS
	preview.add_theme_stylebox_override("panel", HudStyle.style(Color("#243249"), Color("#51627b"), 2, 10))
	HudStyle.place(parent, preview, OfflineMenuLayout.preview_card_rect(idx))
	var portrait: TextureRect = TextureRect.new()
	portrait.name = "Portrait"
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	HudStyle.place(preview, portrait, OfflineMenuLayout.PREVIEW_PORTRAIT)
	var bot_name: Label = _label(preview, OfflineMenuLayout.PREVIEW_NAME, "", 15)
	bot_name.name = "BotName"
	var elo: Label = _label(preview, OfflineMenuLayout.PREVIEW_ELO, "", 15, ACCENT)
	elo.name = "Elo"
	return preview

func _build_settings_view() -> void:
	var view: Control = _new_view("SettingsView")
	_settings_diff_buttons = _make_difficulty_buttons(view, true)
	_default_enemy = _check_button(view, OfflineMenuLayout.SETTINGS_ENEMY, "Enemy Synergies default")
	_default_enemy.name = "DefaultEnemySynergies"
	_default_enemy.toggled.connect(_set_enemy_synergies)
	_default_dps = _check_button(view, OfflineMenuLayout.SETTINGS_DPS, "Auto-Open DPS Meter during combat")
	_default_dps.name = "DefaultDpsAutoOpen"
	_default_dps.toggled.connect(_set_dps_auto_open)
	_default_timers = _check_button(view, OfflineMenuLayout.SETTINGS_TIMERS, "Phase Timers default")
	_default_timers.name = "DefaultPhaseTimers"
	_default_timers.toggled.connect(_set_phase_timers)
	var save: Button = _button(view, OfflineMenuLayout.SAVE, "Save Settings", 23, SELECTED_FILL)
	save.name = "SaveSettings"
	save.pressed.connect(_save)
	var reset: Button = _button(view, OfflineMenuLayout.RESET, "Reset Defaults", 23)
	reset.name = "ResetDefaults"
	reset.pressed.connect(_reset)

func _set_host_paused(paused: bool) -> void:
	# Only suspend the actual gameplay host. A standalone panel in another
	# scene/test has no such host and needs no special processing behaviour.
	var host: Node = get_parent()
	if host == null or not host.has_method("_sync_timer_pauses"):
		return
	if paused and not _host_paused:
		_host_mode = host.process_mode
		_host_paused = true
		host.process_mode = Node.PROCESS_MODE_DISABLED
	elif not paused and _host_paused:
		host.process_mode = _host_mode
		_host_paused = false

func _exit_tree() -> void:
	if _host_paused and is_instance_valid(get_parent()) and not get_parent().is_queued_for_deletion():
		_set_host_paused(false)

func set_menu_open(open: bool) -> void:
	if model == null:
		return
	var changed: bool = model.menu_open != open
	model.menu_open = open
	if open and changed:
		model.active_view = OfflineMenuData.VIEW_MAIN
		model.status_message = ""
	if is_node_ready():
		_set_host_paused(open)
		refresh()
	if changed:
		if open:
			menu_opened.emit()
		else:
			menu_closed.emit()

func set_view(view_idx: int) -> void:
	if model == null or view_idx < OfflineMenuData.VIEW_MAIN or view_idx > OfflineMenuData.VIEW_SETTINGS:
		return
	model.active_view = view_idx
	model.status_message = ""
	refresh()

func _select_difficulty(id: String) -> void:
	model.set_difficulty(id)
	refresh()

func _seed_changed(raw: String) -> void:
	if not _refreshing:
		model.set_seed_text(raw)
		refresh()

func _randomize() -> void:
	model.randomize_seed()
	refresh()

func _set_enemy_synergies(value: bool) -> void:
	if not _refreshing:
		model.enemy_synergies = value
		refresh()

func _set_phase_timers(value: bool) -> void:
	if not _refreshing:
		model.phase_timers = value
		refresh()

func _set_dps_auto_open(value: bool) -> void:
	if not _refreshing:
		model.dps_auto_open = value
		refresh()

func _save() -> void:
	model.status_message = "Settings saved." if model.save_settings() else "Settings could not be saved. They will remain active for this session."
	refresh()

func _reset() -> void:
	model.apply_defaults()
	model.status_message = "Defaults restored. Save Settings to keep them."
	refresh()

func _resume_run() -> void:
	if not model.has_active_run:
		return
	set_menu_open(false)
	resume_requested.emit()

func _start_run() -> void:
	var options: Dictionary = model.build_launch_options()
	var required: int = maxi(1, int(config.get("bot_count", 7)))
	if model.preview_bots.size() < required:
		model.status_message = "Not enough offline bots to start a run."
		refresh()
		return
	# Prevent a suspended old combat from resolving against the newly reset
	# lobby. The pinned Main remains responsible for applying launch options.
	var host: Node = get_parent()
	if model.has_active_run and host != null and host.has_method("is_fight_running") and host.get("combat") != null:
		host.call("end_fight")
	model.has_active_run = true
	model.status_message = ""
	set_menu_open(false)
	new_game_requested.emit(options)

func _quit() -> void:
	if OS.has_feature("web"):
		model.status_message = "Close this browser tab to exit, or click Continue / New Game."
		refresh()
	else:
		quit_requested.emit()

func _refresh_difficulties(buttons: Array[Button]) -> void:
	var diffs: Array = config.get("difficulties", [])
	for i in range(mini(buttons.size(), diffs.size())):
		var info: Dictionary = diffs[i]
		_style_button(buttons[i], SELECTED_FILL if str(info.id) == model.difficulty else BUTTON_FILL)

func _render_previews() -> void:
	_preview_title.text = "Opponents · %d / %d" % [model.preview_bots.size(), int(config.get("bot_count", 7))]
	for i in range(preview_cards.size()):
		var preview: Panel = preview_cards[i]
		preview.visible = i < model.preview_bots.size()
		if not preview.visible:
			preview.set_meta("bot_id", "")
			continue
		var bot: Dictionary = model.preview_bots[i]
		var avatar: String = str(bot.get("avatar", "pikachu"))
		var value: String = str(bot.get("name", "Bot"))
		var portrait: TextureRect = preview.get_node("Portrait") as TextureRect
		portrait.texture = _texture(OfflineMenuData.bot_portrait_path(avatar, model.evo_config))
		var bot_name: Label = preview.get_node("BotName") as Label
		bot_name.text = value.replace(" (", "\n(")
		var face: Font = bot_name.get_theme_font("font")
		var fitted: int = 15
		for line in bot_name.text.split("\n"):
			fitted = mini(fitted, HudStyle.fit_font_size(face, line, OfflineMenuLayout.PREVIEW_NAME.size.x, 15, 10))
		bot_name.add_theme_font_size_override("font_size", fitted)
		var elo: Label = preview.get_node("Elo") as Label
		elo.text = "Elo %d" % int(bot.get("elo", 0))
		preview.tooltip_text = "%s · Elo %d" % [value, int(bot.get("elo", 0))]
		preview.set_meta("bot_id", str(bot.get("id", "")))

func refresh() -> void:
	if model == null or overlay_root == null or _views.size() != 3 or _refreshing:
		return
	_refreshing = true
	overlay_root.visible = model.menu_open
	menu_button.visible = not model.menu_open
	for i in range(_views.size()):
		_views[i].visible = i == model.active_view
		_style_button(_nav[i], SELECTED_FILL if i == model.active_view else BUTTON_FILL)
	continue_button.disabled = not model.has_active_run
	continue_button.tooltip_text = "Resume your current run" if model.has_active_run else "Start a new game first."
	start_button.disabled = model.preview_bots.size() < int(config.get("bot_count", 7))
	_refresh_difficulties(_diff_buttons)
	_refresh_difficulties(_settings_diff_buttons)
	var info: Dictionary = OfflineMenuData.difficulty_info(config, model.difficulty)
	for label in _descriptions:
		label.text = str(info.get("description", ""))
	if seed_input.text != model.seed_text:
		seed_input.text = model.seed_text
	_resolved_label.text = "Resolved seed: %d" % model.resolved_seed
	_enemy_toggle.set_pressed_no_signal(model.enemy_synergies)
	_timer_toggle.set_pressed_no_signal(model.phase_timers)
	_default_enemy.set_pressed_no_signal(model.enemy_synergies)
	_default_dps.set_pressed_no_signal(model.dps_auto_open)
	_default_timers.set_pressed_no_signal(model.phase_timers)
	_render_previews()
	status_label.text = model.status_message
	_refreshing = false
