extends CanvasLayer
class_name LocalSavePanel
signal opened
signal closed
signal loaded(slot: int)
const TEXT_PRIMARY: Color = Color(0.96, 0.97, 1.0, 1.0)
const TEXT_MUTED: Color = Color(0.76, 0.81, 0.91, 1.0)
const BTN_IDLE: Color = Color(0.20, 0.26, 0.37, 1.0)
const BTN_PRIMARY: Color = Color(0.17, 0.42, 0.68, 1.0)
var config: Dictionary = {}
var model: LocalSaveModel
var save_button: Button
var menu_save_button: Button
var overlay_root: Control
var card: Panel
var title_label: Label
var subtitle_label: Label
var status_label: Label
var close_button: Button
var slot_cards: Array[Panel] = []
var save_buttons: Array[Button] = []
var load_buttons: Array[Button] = []
var delete_buttons: Array[Button] = []

const CARD_BG: Color = Color(0.09, 0.12, 0.19, 0.97)
const ROW_BG: Color = Color(0.13, 0.17, 0.26, 0.96)
const BORDER: Color = Color(0.24, 0.30, 0.42, 1.0)
const SCRIM: Color = Color(0.03, 0.05, 0.10, 0.67)
var _root: Control
var _info: Array[Label] = []
var _detail: Array[Label] = []
var _portraits: Array[Array] = []
var _stars: Array[Array] = []
var _textures: Dictionary = {}
var _has_auto: bool = false
var _host_paused: bool = false
var _host_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _opened_from_menu: bool = false
var _syncing: bool = false
var _continue_button: Button
var _continue_original: Callable

func _init(p_config: Dictionary = {}, p_model: LocalSaveModel = null) -> void:
	config = LocalSaveData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else LocalSaveModel.new(config)

func _ready() -> void:
	name = "LocalSavePanel"
	layer = 21
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "LocalSaveRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.size = LocalSaveLayout.OVERLAY.size
	save_button = _button(_root, "SaveButton", LocalSaveLayout.SAVE_BUTTON, "Save", 20)
	menu_save_button = _button(_root, "MenuSaveButton", LocalSaveLayout.MENU_SAVE_BUTTON, "Load Saved Game", 23, BTN_PRIMARY)
	save_button.pressed.connect(set_menu_open.bind(true))
	menu_save_button.pressed.connect(set_menu_open.bind(true))
	overlay_root = Control.new()
	overlay_root.name = "SaveOverlay"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.clip_contents = true
	HudStyle.place(_root, overlay_root, LocalSaveLayout.OVERLAY)
	var bg: TextureRect = TextureRect.new()
	bg.name = "DungeonBackground"
	bg.texture = _texture(LocalSaveData.BACKGROUND)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root, bg, LocalSaveLayout.OVERLAY)
	var dim: ColorRect = ColorRect.new()
	dim.name = "Scrim"
	dim.color = SCRIM
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root, dim, LocalSaveLayout.OVERLAY)
	card = _panel(overlay_root, "SaveCard", LocalSaveLayout.CARD, CARD_BG)
	title_label = _label(card, "Title", LocalSaveLayout.TITLE, str(config.get("title", "Save & Resume")), 34)
	subtitle_label = _label(card, "Subtitle", LocalSaveLayout.SUBTITLE, str(config.get("subtitle", "Offline Run - Autosave & Local Save Slots")), 18, TEXT_MUTED)
	for slot in range(4):
		_build_slot(slot)
	status_label = _label(card, "Status", LocalSaveLayout.STATUS, "", 18, TEXT_MUTED)
	close_button = _button(card, "CloseButton", LocalSaveLayout.CLOSE, "Close", 23, BTN_PRIMARY)
	close_button.pressed.connect(set_menu_open.bind(false))
	_connect_continue()
	notify_storage_changed()
	if model.menu_open:
		_set_host_paused(true)

func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path, "Texture2D"):
		return null
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D
	return _textures[path] as Texture2D

func _panel(parent: Control, node_name: String, rect: Rect2, fill: Color) -> Panel:
	var panel: Panel = Panel.new()
	panel.name = node_name
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", HudStyle.style(fill, BORDER, 2, 13))
	HudStyle.place(parent, panel, rect)
	return panel

func _label(parent: Control, node_name: String, rect: Rect2, value: String, font_size: int, color: Color = TEXT_PRIMARY, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label: Label = Label.new()
	label.name = node_name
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

func _button(parent: Control, node_name: String, rect: Rect2, text: String, font_size: int, fill: Color = BTN_IDLE) -> Button:
	var b: Button = Button.new()
	b.name = node_name
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", ThemeDB.fallback_font)
	b.add_theme_font_size_override("font_size", font_size)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(key, TEXT_PRIMARY)
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.67, 0.75))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var color: Color = fill
		if state == "hover":
			color = fill.lightened(0.12)
		elif state == "pressed":
			color = fill.darkened(0.15)
		elif state == "disabled":
			color = Color(0.13, 0.16, 0.21)
		var style: StyleBoxFlat = HudStyle.style(color, BORDER, 2, 9)
		style.content_margin_left = 5
		style.content_margin_right = 5
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		b.add_theme_stylebox_override(state, style)
	HudStyle.place(parent, b, rect)
	return b

func _build_slot(slot: int) -> void:
	var row: Panel = _panel(card, "Slot%d" % slot, LocalSaveLayout.slot_rect(slot), ROW_BG)
	slot_cards.append(row)
	_label(row, "SlotTitle", LocalSaveLayout.SLOT_TITLE, LocalSaveData.slot_name(slot), 25, TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT)
	_info.append(_label(row, "SlotInfo", LocalSaveLayout.SLOT_INFO, "", 20, TEXT_PRIMARY, HORIZONTAL_ALIGNMENT_LEFT))
	_detail.append(_label(row, "SlotDetail", LocalSaveLayout.SLOT_DETAIL, "", 18, TEXT_MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	var portraits: Array[TextureRect] = []
	var stars: Array[Label] = []
	for i in range(LocalSaveLayout.PORTRAIT_COUNT):
		var texture: TextureRect = TextureRect.new()
		texture.name = "Portrait%d" % i
		texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		texture.mouse_filter = Control.MOUSE_FILTER_PASS
		HudStyle.place(row, texture, LocalSaveLayout.portrait_rect(i))
		portraits.append(texture)
		stars.append(_label(row, "Stars%d" % i, LocalSaveLayout.portrait_label_rect(i), "", 17, Color("#f7d675")))
	_portraits.append(portraits)
	_stars.append(stars)
	var save: Button = _button(row, "Save", LocalSaveLayout.SAVE, "Save", 20)
	var load_button: Button = _button(row, "Load", LocalSaveLayout.LOAD, "Load", 20, BTN_PRIMARY)
	var delete: Button = _button(row, "Delete", LocalSaveLayout.DELETE, "Delete", 20)
	save.pressed.connect(_save.bind(slot))
	load_button.pressed.connect(_load.bind(slot))
	delete.pressed.connect(_delete.bind(slot))
	save_buttons.append(save)
	load_buttons.append(load_button)
	delete_buttons.append(delete)

func _offline_open(game: Object) -> bool:
	return game != null and game.offline_menu != null and bool(game.offline_menu.menu_open)

func can_open() -> bool:
	var game: Object = model.host()
	if game == null:
		return true
	if not model.can_load(game):
		return false
	if game._game_over_visible() or (game.pause_menu != null and game.pause_menu.menu_open) or (game.after_game != null and game.after_game.summary_open):
		return false
	# Initial area selection is behind the launch menu. It must not
	# prevent resuming an existing save from the D3 launch screen.
	if _offline_open(game):
		return not model.menu_open or _opened_from_menu
	if game._lobby_ended() or (game.atlas_panel != null and game.atlas_panel.is_open()) or (game.unit_detail != null and game.unit_detail.is_open()):
		return false
	return not (game.area != null and game.area.is_open()) and not game.is_carousel_open() and not game.is_additional_picks_open() and not game.is_unique_pick_open()

func _set_host_paused(value: bool) -> void:
	var game: Object = model.host()
	if not is_instance_valid(game):
		return
	if value and not _host_paused:
		_host_mode = game.process_mode
		_host_paused = true
		game.process_mode = Node.PROCESS_MODE_DISABLED
	elif not value and _host_paused:
		_host_paused = false
		# If D3 or D4 acquired the modal lock after D6, transfer the
		# original mode rather than enabling gameplay beneath that modal.
		if not _opened_from_menu and _offline_open(game):
			game.offline_menu_panel._host_mode = _host_mode
		elif game.pause_menu != null and game.pause_menu.menu_open:
			game.pause_menu_panel._host_mode = _host_mode
		else:
			game.process_mode = _host_mode

func set_menu_open(value: bool) -> void:
	if value == model.menu_open:
		return
	if value and not can_open():
		return
	var game: Object = model.host()
	if value:
		_opened_from_menu = _offline_open(game)
	model.set_open(value)
	_set_host_paused(value)
	if not value:
		_opened_from_menu = false
	refresh()
	if is_instance_valid(game):
		game._sync_timer_pauses()
	if value:
		opened.emit()
	else:
		closed.emit()

func _connect_continue() -> void:
	var game: Object = model.host()
	if game == null or game.offline_menu_panel == null:
		return
	_continue_button = game.offline_menu_panel.continue_button
	_continue_original = Callable(game.offline_menu_panel, "_resume_run")
	if _continue_button.pressed.is_connected(_continue_original):
		_continue_button.pressed.disconnect(_continue_original)
	if not _continue_button.pressed.is_connected(_continue_pressed):
		_continue_button.pressed.connect(_continue_pressed)

func _continue_pressed() -> void:
	var game: Object = model.host()
	if game == null or game.offline_menu == null or model.menu_open:
		return
	if game.offline_menu.has_active_run:
		if _continue_original.is_valid():
			_continue_original.call()
		return
	if model.resume_autosave():
		loaded.emit(0)
	else:
		game.offline_menu.status_message = model.status_message
		game.offline_menu_panel.refresh()
	notify_storage_changed()

func notify_storage_changed() -> void:
	_has_auto = model.has_autosave()
	refresh()

func sync_triggers() -> void:
	if overlay_root == null or _syncing:
		return
	_syncing = true
	var game: Object = model.host()
	var in_menu: bool = _offline_open(game)
	if model.menu_open and not model.restoring and not can_open():
		set_menu_open(false)
	var allowed: bool = can_open()
	save_button.visible = allowed and not in_menu and not model.menu_open
	menu_save_button.visible = allowed and in_menu and not model.menu_open
	if is_instance_valid(_continue_button) and in_menu and not game.offline_menu.has_active_run:
		_continue_button.disabled = not _has_auto
		_continue_button.tooltip_text = "Resume your autosaved run" if _has_auto else "Start a new game first."
	_syncing = false

func refresh() -> void:
	if overlay_root == null:
		return
	overlay_root.visible = model.menu_open
	var game: Object = model.host()
	# Disk reads are event-driven (open, save, load, delete, autosave), not
	# performed by the per-frame trigger visibility update.
	if model.menu_open:
		for slot in range(slot_cards.size()):
			var preview: Dictionary = model.preview(slot)
			var valid: bool = bool(preview.valid)
			if valid:
				_info[slot].text = "Stage %d  ·  HP %d  ·  Gold %d" % [int(preview.stage), int(preview.hp), int(preview.gold)]
				_detail[slot].text = "%s  ·  Level %d  ·  Round %d" % [str(preview.difficulty).capitalize(), int(preview.level), int(preview.round)]
			else:
				_info[slot].text = "Unreadable save" if bool(preview.exists) else "Empty"
				_detail[slot].text = "This file is invalid or incompatible." if bool(preview.exists) else "No saved run."
			var team: Array = preview.team
			for i in range(LocalSaveLayout.PORTRAIT_COUNT):
				var portrait: TextureRect = _portraits[slot][i]
				var star_label: Label = _stars[slot][i]
				portrait.visible = i < team.size()
				star_label.visible = portrait.visible
				if portrait.visible:
					var unit: Dictionary = team[i]
					portrait.texture = _texture(str(unit.portrait))
					portrait.tooltip_text = "%s · %d★%s" % [str(unit.name), int(unit.stars), " · Shiny" if bool(unit.shiny) else ""]
					star_label.text = "%d★" % int(unit.stars)
				else:
					portrait.texture = null
					star_label.text = ""
			save_buttons[slot].disabled = slot == 0 or model.read_only or not model.can_save(game)
			load_buttons[slot].disabled = not valid or not model.can_load(game)
			delete_buttons[slot].disabled = model.read_only or not bool(preview.exists)
	status_label.text = model.status_message
	sync_triggers()

func _save(slot: int) -> void:
	if slot != 0:
		model.save_slot(slot)
	notify_storage_changed()

func _load(slot: int) -> void:
	if model.load_slot(slot):
		var game: Object = model.host()
		set_menu_open(false)
		if _offline_open(game):
			game.offline_menu_panel.set_menu_open(false)
			game._sync_timer_pauses()
		loaded.emit(slot)
	notify_storage_changed()

func _delete(slot: int) -> void:
	model.delete_slot(slot)
	notify_storage_changed()

func _process(_delta: float) -> void:
	sync_triggers()

func _unhandled_input(event: InputEvent) -> void:
	if model.menu_open and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		set_menu_open(false)
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if is_instance_valid(_continue_button) and _continue_original.is_valid():
		if _continue_button.pressed.is_connected(_continue_pressed):
			_continue_button.pressed.disconnect(_continue_pressed)
		if not _continue_button.pressed.is_connected(_continue_original):
			_continue_button.pressed.connect(_continue_original)
	if model != null:
		model.set_open(false)
		_set_host_paused(false)
		var game: Object = model.host()
		if is_instance_valid(game) and game.is_inside_tree() and not game.is_queued_for_deletion():
			game._sync_timer_pauses()
