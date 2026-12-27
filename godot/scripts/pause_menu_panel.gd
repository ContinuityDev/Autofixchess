extends CanvasLayer
class_name PauseMenuPanel
signal resumed
signal restart_requested
signal main_menu_requested
signal settings_changed(snap: Dictionary)
signal hotkey_triggered(action_id: String)
const BG_SCRIM: Color = Color(0.03, 0.05, 0.10, 0.65)
const CARD_BG: Color = Color(0.09, 0.12, 0.19, 0.96)
const CARD_BORDER: Color = Color(0.03, 0.05, 0.09, 1.0)
const SUB_BG: Color = Color(0.13, 0.17, 0.26, 0.95)
const ROW_BG: Color = Color(0.12, 0.16, 0.24, 0.94)
const ROW_BORDER: Color = Color(0.24, 0.30, 0.42, 0.9)
const BTN_IDLE: Color = Color(0.20, 0.26, 0.37, 1.0)
const BTN_ACTIVE: Color = Color(0.16, 0.38, 0.62, 1.0)
const BTN_PRIMARY: Color = Color(0.17, 0.42, 0.68, 1.0)
const BTN_CAPTURE: Color = Color(0.60, 0.42, 0.12, 1.0)
const TEXT_PRIMARY: Color = Color(0.96, 0.97, 1.0, 1.0)
const TEXT_MUTED: Color = Color(0.75, 0.80, 0.90, 1.0)
const TEXT_ACCENT: Color = Color(0.62, 0.82, 1.0, 1.0)
var config: Dictionary = {}
var model: PauseMenuModel
var pause_button: Button
var overlay_root: Control
var card: Panel
var title_label: Label
var subtitle_label: Label
var status_label: Label
var resume_button: Button
var restart_button: Button
var main_menu_button: Button

var _root: Control
var _body: Control
var _views: Array[Control] = []
var _tabs: Array[Button] = []
var _enemy_toggle: CheckButton
var _timers_toggle: CheckButton
var _mute_toggle: CheckButton
var _sliders: Dictionary = {}
var _values: Dictionary = {}
var _rebind_buttons: Dictionary = {}
var _trigger_visible: bool = true
var _refreshing: bool = false
var _host_paused: bool = false
var _host_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT

func _init(p_config: Dictionary = {}, p_model: PauseMenuModel = null) -> void:
	config = PauseMenuData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else PauseMenuModel.new(config)

func _ready() -> void:
	name = "PauseMenuPanel"
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "PauseMenuRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.size = PauseMenuLayout.OVERLAY.size
	pause_button = _button(_root, "PauseButton", PauseMenuLayout.PAUSE_BUTTON, _action_text("pause_btn", "Pause"), 20)
	pause_button.pressed.connect(set_menu_open.bind(true))

	overlay_root = Control.new()
	overlay_root.name = "PauseOverlay"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.clip_contents = true
	HudStyle.place(_root, overlay_root, PauseMenuLayout.OVERLAY)
	var background: TextureRect = TextureRect.new()
	background.name = "DungeonBackground"
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path: String = str(config.get("background_path", ""))
	if not path.begins_with("res://assets/backgrounds/") or path.contains("..") or path.to_lower().contains("town") or not ResourceLoader.exists(path, "Texture2D"):
		path = "res://assets/backgrounds/crystal_cave1.png"
	background.texture = load(path) as Texture2D
	HudStyle.place(overlay_root, background, PauseMenuLayout.OVERLAY)
	var scrim: ColorRect = ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = BG_SCRIM
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root, scrim, PauseMenuLayout.OVERLAY)

	card = _panel(overlay_root, "PauseCard", PauseMenuLayout.CARD, CARD_BG, CARD_BORDER, 18)
	title_label = _label(card, "Title", PauseMenuLayout.TITLE, str(config.get("title", "Paused")), 34)
	subtitle_label = _label(card, "Subtitle", PauseMenuLayout.SUBTITLE, str(config.get("subtitle", "Offline Run - Pause, Audio & Hotkeys")), 18, TEXT_MUTED)
	var tabs: Array = config.get("tabs", [])
	for i in range(3):
		var entry: Dictionary = tabs[i]
		var tab: Button = _button(card, ["PauseTab", "AudioTab", "HotkeysTab"][i], PauseMenuLayout.nav_rect(i), str(entry.label), 20)
		tab.pressed.connect(set_tab.bind(i))
		_tabs.append(tab)
	_body = _panel(card, "Body", PauseMenuLayout.BODY, SUB_BG, ROW_BORDER, 12)
	_build_pause_view()
	_build_audio_view()
	_build_hotkeys_view()
	status_label = _label(card, "Status", PauseMenuLayout.STATUS, "", 17, TEXT_ACCENT)
	resume_button = _button(card, "ResumeButton", PauseMenuLayout.action_btn_rect(0), _action_text("resume", "Resume"), 23, BTN_PRIMARY)
	restart_button = _button(card, "RestartButton", PauseMenuLayout.action_btn_rect(1), _action_text("restart", "Restart Match"), 23)
	main_menu_button = _button(card, "MainMenuButton", PauseMenuLayout.action_btn_rect(2), _action_text("main_menu", "Main Menu"), 23)
	resume_button.pressed.connect(_resume)
	restart_button.pressed.connect(_restart)
	main_menu_button.pressed.connect(_main_menu)
	_connect_audio_routing()
	refresh()
	_set_host_paused(model.menu_open)

func _action_text(action: String, fallback: String) -> String:
	var actions: Dictionary = config.get("actions", {})
	return str(actions.get(action, fallback))

func _panel(parent: Control, node_name: String, rect: Rect2, fill: Color, border: Color, radius: int = 9) -> Panel:
	var panel: Panel = Panel.new()
	panel.name = node_name
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", HudStyle.style(fill, border, 2, radius))
	HudStyle.place(parent, panel, rect)
	return panel

func _label(parent: Control, node_name: String, rect: Rect2, value: String, font_size: int, color: Color = TEXT_PRIMARY, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.text = value
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	HudStyle.place(parent, label, rect)
	return label

func _style_button(button: BaseButton, fill: Color) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var color: Color = fill
		match state:
			"hover": color = fill.lightened(0.1)
			"pressed": color = fill.darkened(0.12)
			"disabled": color = fill.darkened(0.2)
		var box: StyleBoxFlat = HudStyle.style(color, ROW_BORDER, 2, 9)
		box.content_margin_left = 12
		box.content_margin_right = 12
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(state, box)

func _button_theme(button: Button, font_size: int, fill: Color) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", font_size)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, TEXT_PRIMARY)
	button.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	_style_button(button, fill)

func _button(parent: Control, node_name: String, rect: Rect2, value: String, font_size: int, fill: Color = BTN_IDLE) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = value
	_button_theme(button, font_size, fill)
	HudStyle.place(parent, button, rect)
	return button

func _toggle(parent: Control, node_name: String, rect: Rect2, value: String) -> CheckButton:
	var toggle: CheckButton = CheckButton.new()
	toggle.name = node_name
	toggle.text = value
	_button_theme(toggle, 22, ROW_BG)
	toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
	HudStyle.place(parent, toggle, rect)
	return toggle

func _new_view(node_name: String) -> Control:
	var view: Control = Control.new()
	view.name = node_name
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(_body, view, Rect2(Vector2.ZERO, PauseMenuLayout.BODY.size))
	_views.append(view)
	return view

func _settings_buttons(view: Control, save_rect: Rect2, reset_rect: Rect2) -> void:
	var save: Button = _button(view, "SaveButton", save_rect, _action_text("save", "Save Settings"), 21, BTN_PRIMARY)
	var reset: Button = _button(view, "ResetButton", reset_rect, _action_text("reset", "Reset Defaults"), 21)
	save.pressed.connect(_save_settings)
	reset.pressed.connect(_reset_settings)

func _build_pause_view() -> void:
	var view: Control = _new_view("PauseView")
	var info: Panel = _panel(view, "PauseInfo", PauseMenuLayout.PAUSE_INFO, ROW_BG, ROW_BORDER)
	_label(info, "InfoText", PauseMenuLayout.INFO_TEXT, "Gameplay and the stage timer are paused.\nResume whenever you are ready.", 22, TEXT_MUTED)
	_enemy_toggle = _toggle(view, "EnemySynergiesToggle", PauseMenuLayout.PAUSE_ENEMY_TOGGLE, "Enemy Team Synergies")
	_timers_toggle = _toggle(view, "PhaseTimersToggle", PauseMenuLayout.PAUSE_TIMERS_TOGGLE, "Phase Timers")
	_enemy_toggle.toggled.connect(_enemy_changed)
	_timers_toggle.toggled.connect(_timers_changed)
	_settings_buttons(view, PauseMenuLayout.PAUSE_SAVE_BTN, PauseMenuLayout.PAUSE_RESET_BTN)

func _build_audio_view() -> void:
	var view: Control = _new_view("AudioView")
	var audio: Dictionary = config.get("audio", {})
	var channels: Array[String] = ["master", "music", "sfx"]
	for i in range(channels.size()):
		var channel: String = channels[i]
		var row: Panel = _panel(view, "Audio_" + channel, PauseMenuLayout.audio_row_rect(i), ROW_BG, ROW_BORDER)
		var label: String = "SFX" if channel == "sfx" else channel.capitalize()
		_label(row, "Label_" + channel, PauseMenuLayout.AUDIO_LABEL, label, 22, TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT)
		var slider: HSlider = HSlider.new()
		slider.name = "Slider_" + channel
		slider.min_value = float(audio.get("min", 0))
		slider.max_value = float(audio.get("max", 100))
		slider.step = float(audio.get("step", 5))
		slider.focus_mode = Control.FOCUS_NONE
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var track: StyleBoxFlat = HudStyle.style(SUB_BG, ROW_BORDER, 1, 6)
		track.content_margin_top = 5
		track.content_margin_bottom = 5
		var fill: StyleBoxFlat = HudStyle.style(BTN_PRIMARY, BTN_PRIMARY, 0, 6)
		fill.content_margin_top = 5
		fill.content_margin_bottom = 5
		slider.add_theme_stylebox_override("slider", track)
		slider.add_theme_stylebox_override("grabber_area", fill)
		slider.add_theme_stylebox_override("grabber_area_highlight", fill)
		HudStyle.place(row, slider, PauseMenuLayout.AUDIO_SLIDER)
		slider.value_changed.connect(_volume_changed.bind(channel))
		_sliders[channel] = slider
		_values[channel] = _label(row, "Value_" + channel, PauseMenuLayout.AUDIO_VALUE, "", 22, TEXT_ACCENT)
	_mute_toggle = _toggle(view, "MuteToggle", PauseMenuLayout.AUDIO_MUTE_TOGGLE, "Mute All Audio: Off")
	_mute_toggle.toggled.connect(_mute_changed)
	_settings_buttons(view, PauseMenuLayout.AUDIO_SAVE_BTN, PauseMenuLayout.AUDIO_RESET_BTN)

func _build_hotkeys_view() -> void:
	var view: Control = _new_view("HotkeysView")
	var entries: Array = config.get("hotkeys", [])
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var action: String = str(entry.id)
		var row: Panel = _panel(view, "Hotkey_" + action, PauseMenuLayout.hotkey_row_rect(i), ROW_BG, ROW_BORDER)
		_label(row, "Action_" + action, PauseMenuLayout.HK_LABEL, str(entry.label), 22, TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT)
		var rebind: Button = _button(row, "Rebind_" + action, PauseMenuLayout.HK_REBIND, str(model.hotkeys.get(action, "")), 21)
		rebind.pressed.connect(_begin_capture.bind(action))
		_rebind_buttons[action] = rebind
	_settings_buttons(view, PauseMenuLayout.HK_SAVE_BTN, PauseMenuLayout.HK_RESET_BTN)

func _set_host_paused(paused: bool, sync: bool = true) -> void:
	var host: Node = get_parent()
	if not is_instance_valid(host) or not host.has_method("_sync_timer_pauses"):
		return
	if paused and not _host_paused:
		_host_mode = host.process_mode
		_host_paused = true
		host.process_mode = Node.PROCESS_MODE_DISABLED
	elif not paused and _host_paused:
		_host_paused = false
		host.process_mode = _host_mode
	if sync:
		host.call("_sync_timer_pauses")

func set_menu_open(is_open: bool) -> void:
	model.set_open(is_open)
	refresh()
	_set_host_paused(is_open)

func set_tab(tab_idx: int) -> void:
	model.set_tab(tab_idx)
	refresh()

func set_trigger_visible(can_show: bool) -> void:
	_trigger_visible = can_show
	if is_instance_valid(pause_button):
		pause_button.visible = can_show and not model.menu_open

func _resume() -> void:
	set_menu_open(false)
	resumed.emit()

func _restart() -> void:
	set_menu_open(false)
	restart_requested.emit()

func _main_menu() -> void:
	set_menu_open(false)
	main_menu_requested.emit()

func _settings_updated() -> void:
	refresh()
	settings_changed.emit(model.snapshot())

func _enemy_changed(value: bool) -> void:
	if not _refreshing:
		model.enemy_synergies = value
		_settings_updated()

func _timers_changed(value: bool) -> void:
	if not _refreshing:
		model.phase_timers = value
		_settings_updated()

func _volume_changed(value: float, channel: String) -> void:
	if not _refreshing:
		model.set_volume(channel, roundi(value))
		_settings_updated()

func _mute_changed(value: bool) -> void:
	if not _refreshing:
		model.set_muted(value)
		_settings_updated()

func _save_settings() -> void:
	model.save_settings()
	_settings_updated()

func _reset_settings() -> void:
	model.reset_defaults()
	_settings_updated()

func _begin_capture(action_id: String) -> void:
	model.begin_capture(action_id)
	refresh()

func handle_key_event(event: InputEventKey) -> bool:
	if event == null or not event.pressed or event.echo:
		return false
	var code: int = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
	if model.menu_open and not model.capturing_action.is_empty():
		if code == KEY_ESCAPE and model.capturing_action != "toggle_pause":
			model.cancel_capture()
			refresh()
		else:
			var result: Dictionary = model.rebind_key(model.capturing_action, PauseMenuData.key_code_to_label(code))
			if bool(result.ok):
				_settings_updated()
			else:
				refresh()
		return true
	var action: String = model.action_for_keycode(code)
	if action == "toggle_pause":
		if model.menu_open:
			_resume()
		elif _trigger_visible:
			set_menu_open(true)
		else:
			return false
		return true
	if model.menu_open:
		return not action.is_empty()
	if not action.is_empty() and _trigger_visible:
		hotkey_triggered.emit(action)
		return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if not model.menu_open or not event is InputEventKey:
		return
	var host: Node = get_parent()
	var handled: bool = false
	if is_instance_valid(host) and host.has_method("_pause_menu_handle_key"):
		handled = bool(host.call("_pause_menu_handle_key", event))
	else:
		handled = handle_key_event(event as InputEventKey)
	if handled:
		get_viewport().set_input_as_handled()

func refresh() -> void:
	if not is_instance_valid(overlay_root):
		return
	_refreshing = true
	overlay_root.visible = model.menu_open
	pause_button.visible = _trigger_visible and not model.menu_open
	for i in range(_views.size()):
		_views[i].visible = i == model.active_tab
		_style_button(_tabs[i], BTN_ACTIVE if i == model.active_tab else BTN_IDLE)
	_enemy_toggle.set_pressed_no_signal(model.enemy_synergies)
	_timers_toggle.set_pressed_no_signal(model.phase_timers)
	_mute_toggle.set_pressed_no_signal(model.muted)
	_mute_toggle.text = "Mute All Audio: On" if model.muted else "Mute All Audio: Off"
	var snap: Dictionary = model.snapshot()
	for channel in _sliders:
		var slider: HSlider = _sliders[channel]
		var value: Label = _values[channel]
		slider.set_value_no_signal(float(snap[channel]))
		value.text = "%d%%" % int(snap[channel])
	for action in _rebind_buttons:
		var button: Button = _rebind_buttons[action]
		var capturing: bool = model.capturing_action == str(action)
		button.text = "Press a key..." if capturing else str(model.hotkeys.get(action, ""))
		_style_button(button, BTN_CAPTURE if capturing else BTN_IDLE)
	status_label.text = model.status_message
	_refreshing = false

func _connect_audio_routing() -> void:
	var host: Node = get_parent()
	if not is_instance_valid(host) or not host.has_method("_sync_timer_pauses"):
		return
	var tree: SceneTree = get_tree()
	if not tree.node_added.is_connected(_route_audio):
		tree.node_added.connect(_route_audio)
	for child in host.get_children():
		_route_audio(child)

func _route_audio(node: Node) -> void:
	if node is AudioStreamPlayer and node.get_parent() == get_parent():
		var player: AudioStreamPlayer = node as AudioStreamPlayer
		if player.bus == &"Master":
			player.bus = &"SFX"

func _exit_tree() -> void:
	var tree: SceneTree = get_tree()
	if tree != null and tree.node_added.is_connected(_route_audio):
		tree.node_added.disconnect(_route_audio)
	if model != null:
		model.set_open(false)
	var host: Node = get_parent()
	# The host may outlive the panel. Clear its timer reason too, unless
	# the entire gameplay scene is already being torn down.
	var should_sync: bool = is_instance_valid(host) and host.is_inside_tree() and not host.is_queued_for_deletion()
	_set_host_paused(false, should_sync)
