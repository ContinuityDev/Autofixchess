extends CanvasLayer
class_name StageAudioPanel
const TEXT_PRIMARY: Color = Color(0.96, 0.97, 1.0, 1.0)
const TEXT_MUTED: Color = Color(0.76, 0.81, 0.91, 1.0)
var config: Dictionary = {}
var model: StageAudioModel
var badge: Button
var badge_title: Label
var badge_subtitle: Label
var card: Panel
var title_label: Label
var subtitle_label: Label
var info_label: Label
var mute_button: Button
var skip_button: Button
var close_button: Button
var expanded: bool = false

const CARD_COLOR: Color = Color(0.09, 0.12, 0.19, 0.97)
const BUTTON_COLOR: Color = Color(0.20, 0.26, 0.37, 1.0)
const BORDER: Color = Color(0.31, 0.38, 0.51, 1.0)
var _root: Control

func _init(p_config: Dictionary = {}, p_model: StageAudioModel = null) -> void:
	config = StageAudioData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	model = p_model if p_model != null else StageAudioModel.new(config)

func _ready() -> void:
	name = "StageAudioPanel"
	layer = 22
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "StageAudioRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.size = StageAudioData.OVERLAY.size
	badge = _button(_root, "NowPlayingBadge", StageAudioData.BADGE, "", 17)
	badge.tooltip_text = "Show music controls"
	badge_title = _label(badge, "BadgeTitle", StageAudioData.BADGE_TITLE, "Now Playing", 16, TEXT_MUTED)
	badge_subtitle = _label(badge, "BadgeSubtitle", StageAudioData.BADGE_SUBTITLE, "", 17, TEXT_PRIMARY)
	badge.pressed.connect(toggle_expanded)
	card = Panel.new()
	card.name = "MusicCard"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", HudStyle.style(CARD_COLOR, BORDER, 2, 13))
	HudStyle.place(_root, card, StageAudioData.CARD)
	title_label = _label(card, "Title", StageAudioData.TITLE, str(config.get("title", "Now Playing")), 34, TEXT_PRIMARY)
	subtitle_label = _label(card, "Subtitle", StageAudioData.SUBTITLE, "", 18, TEXT_PRIMARY)
	info_label = _label(card, "Info", StageAudioData.INFO, "", 17, TEXT_MUTED)
	mute_button = _button(card, "Mute", StageAudioData.MUTE, "Mute", 20)
	skip_button = _button(card, "Skip", StageAudioData.SKIP, "Skip", 20)
	close_button = _button(card, "Close", StageAudioData.CLOSE, "Close", 20)
	mute_button.tooltip_text = "Toggle master mute"
	skip_button.tooltip_text = "Next synthesized track"
	mute_button.pressed.connect(_mute)
	skip_button.pressed.connect(_skip)
	close_button.pressed.connect(_close)
	refresh()

func _label(parent: Control, node_name: String, rect: Rect2, value: String, font_size: int, tint: Color) -> Label:
	var label: Label = Label.new()
	label.name = node_name
	label.text = value
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var face: Font = ThemeDB.fallback_font
	# The shortest badge line is only 22px; trim excess line spacing
	# if a particular Godot fallback font is taller than the allotted box.
	var excess: int = maxi(0, ceili(face.get_height(font_size) - rect.size.y))
	if excess > 0:
		excess += 2 # Allow for font metric rounding at smaller viewport scales.
		var compact: FontVariation = FontVariation.new()
		compact.base_font = face
		compact.spacing_top = -ceili(float(excess) / 2.0)
		compact.spacing_bottom = -(excess - ceili(float(excess) / 2.0))
		face = compact
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	HudStyle.place(parent, label, rect)
	return label

func _button(parent: Control, node_name: String, rect: Rect2, value: String, font_size: int) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", font_size)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, TEXT_PRIMARY)
	button.add_theme_color_override("font_disabled_color", TEXT_MUTED.darkened(0.15))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var fill: Color = BUTTON_COLOR
		if state == "hover":
			fill = BUTTON_COLOR.lightened(0.14)
		elif state == "pressed" or state == "disabled":
			fill = BUTTON_COLOR.darkened(0.28)
		var box: StyleBoxFlat = HudStyle.style(fill, BORDER, 2, 9)
		box.content_margin_left = 4
		box.content_margin_right = 4
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(state, box)
	HudStyle.place(parent, button, rect)
	return button

func _game():
	var parent: Node = get_parent()
	return parent if parent != null and parent.has_method("_stage_audio_active") and parent.get("stage_audio") == model else null

func _audio_player():
	var game = _game()
	return game.stage_audio_player if game != null else null

# 0: gameplay; 1: main menu; 2: pause menu; -1: hidden.
func _view() -> int:
	var game = _game()
	if game == null:
		return 0
	if game.local_save != null and game.local_save.menu_open:
		return -1
	if game.offline_menu != null and game.offline_menu.menu_open:
		return 1 if int(game.offline_menu.active_view) == OfflineMenuData.VIEW_MAIN else -1
	if game.pause_menu != null and game.pause_menu.menu_open:
		return 2
	if (game.after_game != null and (game.after_game.match_finished or game.after_game.summary_open)) or game._game_over_visible() or game._lobby_ended():
		return -1
	if (game.area != null and game.area.is_open()) or game.is_carousel_open() or game.is_additional_picks_open() or game.is_unique_pick_open():
		return -1
	if (game.atlas_panel != null and game.atlas_panel.is_open()) or (game.unit_detail != null and game.unit_detail.is_open()):
		return -1
	return 0

func toggle_expanded() -> void:
	if _view() == 0:
		expanded = not expanded
	refresh()

func _mute() -> void:
	var player = _audio_player()
	if player != null:
		player.toggle_mute()
	else:
		model.muted = not model.muted
		if model.sfx_silent():
			model.clear_sfx()
	refresh()

func _skip() -> void:
	model.skip()
	var player = _audio_player()
	if player != null:
		player.apply_output()
	refresh()

func _close() -> void:
	if _view() in [1, 2]:
		model.resume_automatic()
		var player = _audio_player()
		if player != null:
			player.apply_output()
	else:
		expanded = false
	refresh()

func refresh() -> void:
	if badge == null or card == null:
		return
	var view: int = _view()
	badge.visible = view == 0
	card.visible = view in [1, 2] or (view == 0 and expanded)
	var rect: Rect2 = StageAudioData.CARD
	if view == 1:
		rect = StageAudioData.MENU_CARD
	elif view == 2:
		rect = StageAudioData.PAUSE_CARD
	card.position = rect.position
	card.size = rect.size
	var title: String = StageAudioData.track_title(config, model.current_track)
	if title.is_empty():
		title = "No track"
	badge_title.text = "Muted" if model.music_silent() else "Now Playing"
	# The 150px badge clips longer names; the expanded card and tooltip
	# always show the complete track name.
	badge_subtitle.text = title
	badge.tooltip_text = title + " · Music controls"
	subtitle_label.text = title
	var mode: String = "Automatic" if model.override_track.is_empty() else "Manual"
	info_label.text = "%s  ·  Music %d%%%s" % [mode, model.music_volume, "  ·  Ducked" if model.duck_db() < 0 else ""]
	mute_button.text = "Unmute" if model.muted else "Mute"
	var persistent: bool = view in [1, 2]
	close_button.text = "Auto" if persistent else "Close"
	close_button.disabled = persistent and model.override_track.is_empty()

func _process(_delta: float) -> void:
	refresh()
