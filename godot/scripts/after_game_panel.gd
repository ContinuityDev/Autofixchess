extends CanvasLayer
class_name AfterGamePanel

signal play_again_requested
signal main_menu_requested
signal closed
signal reopened

const INK: Color = Color("#f8fafc")
const MUTED: Color = Color("#cbd5e1")
const BLUE: Color = Color("#93c5fd")
const GOLD: Color = Color("#fcd34d")
const GREEN: Color = Color("#86efac")
const RED: Color = Color("#fda4af")
const CARD_COLOR: Color = Color(0.10, 0.14, 0.22, 0.96)
const ROW_COLOR: Color = Color("#243249")
const ROW_ALT: Color = Color("#2b3b51")
const SELF_COLOR: Color = Color("#25496a")
const BUTTON_COLOR: Color = Color("#34445b")
const SELECTED: Color = Color("#285b8d")

var config: Dictionary = {}
var model: AfterGameModel
var reopen_button: Button
var overlay_root: Control
var card: Panel
var title_label: Label
var subtitle_label: Label
var status_label: Label
var play_again_button: Button
var main_menu_button: Button
var close_button: Button
var standings_view: Control
var recap_view: Control
var history_view: Control
var standings_rows: Array[Panel] = []
var recap_rows: Array[Panel] = []
var history_rows: Array[Panel] = []
var kpi_values: Array[Label] = []
var recap_scroll: ScrollContainer
var history_scroll: ScrollContainer

var _root: Control
var _body: Control
var _views: Array[Control] = []
var _tabs: Array[Button] = []
var _recap_list: VBoxContainer
var _history_list: VBoxContainer
var _empty_standings: Label
var _textures: Dictionary = {}

func _init(p_config: Dictionary = {}, p_model: AfterGameModel = null) -> void:
	config = AfterGameData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else AfterGameModel.new(config)

func _ready() -> void:
	name = "AfterGamePanel"
	layer = 19
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "AfterGameRoot"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.position = AfterGameLayout.OVERLAY.position
	_root.size = AfterGameLayout.OVERLAY.size
	var actions: Dictionary = config.get("actions", {})
	reopen_button = _button(_root, AfterGameLayout.REOPEN_BUTTON, str(actions.get("reopen", "Summary")), 23)
	reopen_button.name = "SummaryButton"
	reopen_button.pressed.connect(set_summary_open.bind(true))
	overlay_root = Control.new()
	overlay_root.name = "AfterGameOverlay"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_root.clip_contents = true
	HudStyle.place(_root, overlay_root, AfterGameLayout.OVERLAY)
	var background: TextureRect = TextureRect.new()
	background.name = "DungeonBackground"
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path: String = str(config.get("background_path", "res://assets/backgrounds/crystal_cave1.png"))
	if path.to_lower().contains("town") or not ResourceLoader.exists(path):
		path = "res://assets/backgrounds/crystal_cave1.png"
	background.texture = _texture(path)
	HudStyle.place(overlay_root, background, AfterGameLayout.OVERLAY)
	var scrim: ColorRect = ColorRect.new()
	scrim.name = "Scrim"
	scrim.color = Color(0.03, 0.06, 0.11, 0.60)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root, scrim, AfterGameLayout.OVERLAY)
	card = _panel(overlay_root, AfterGameLayout.CARD, CARD_COLOR)
	card.name = "AfterGameCard"
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	title_label = _label(card, AfterGameLayout.TITLE, "", 34, GOLD)
	title_label.name = "Title"
	subtitle_label = _label(card, AfterGameLayout.SUBTITLE, "", 21, MUTED)
	subtitle_label.name = "Subtitle"
	var tabs: Array = config.get("tabs", [])
	for i in range(3):
		var info: Dictionary = tabs[i] if i < tabs.size() else {}
		var button: Button = _button(card, AfterGameLayout.nav_rect(i), str(info.get("label", ["Standings", "Round Recap", "Career & History"][i])), 21)
		button.name = ["StandingsTab", "RecapTab", "HistoryTab"][i]
		button.pressed.connect(set_tab.bind(i))
		_tabs.append(button)
	_body = Control.new()
	_body.name = "Body"
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(card, _body, AfterGameLayout.BODY)
	_build_standings()
	_build_recap()
	_build_history()
	status_label = _label(card, AfterGameLayout.STATUS, "", 17, MUTED)
	status_label.name = "Status"
	play_again_button = _button(card, AfterGameLayout.action_btn_rect(0), str(actions.get("play_again", "Play Again")), 24, SELECTED)
	play_again_button.name = "PlayAgain"
	play_again_button.pressed.connect(_play_again)
	main_menu_button = _button(card, AfterGameLayout.action_btn_rect(1), str(actions.get("main_menu", "Main Menu")), 24)
	main_menu_button.name = "MainMenu"
	main_menu_button.pressed.connect(_main_menu)
	close_button = _button(card, AfterGameLayout.action_btn_rect(2), str(actions.get("close", "Close")), 24)
	close_button.name = "Close"
	close_button.pressed.connect(set_summary_open.bind(false))
	refresh()

func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	if not _textures.has(path):
		_textures[path] = UnitView._get_cached_texture(path)
	return _textures[path] as Texture2D

func _panel(parent: Control, rect: Rect2, fill: Color) -> Panel:
	var panel: Panel = Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", HudStyle.style(fill, Color("#111b2c"), 2, 10))
	HudStyle.place(parent, panel, rect)
	return panel

func _label(parent: Control, rect: Rect2, value: String, font_size: int, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label: Label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_color_override("font_color", color)
	_set_text(label, value, font_size, rect.size.x)
	HudStyle.place(parent, label, rect)
	return label

func _set_text(label: Label, value: String, max_size: int, width: float) -> void:
	label.text = value
	var fitted: int = max_size
	for line in value.split("\n"):
		fitted = mini(fitted, HudStyle.fit_font_size(label.get_theme_font("font"), line, width - 2, max_size, 10))
	label.add_theme_font_size_override("font_size", fitted)

func _style_button(button: Button, fill: Color) -> void:
	for key in ["normal", "hover", "pressed", "disabled", "focus"]:
		var color: Color = fill
		if key == "hover":
			color = fill.lightened(0.12)
		elif key == "pressed":
			color = fill.darkened(0.15)
		elif key == "disabled":
			color = Color("#273344")
		var box: StyleBoxFlat = HudStyle.style(color, Color("#111b2c"), 2, 9)
		box.content_margin_left = 8
		box.content_margin_right = 8
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		button.add_theme_stylebox_override(key, box)

func _button(parent: Control, rect: Rect2, text: String, font_size: int, fill: Color = BUTTON_COLOR) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", ThemeDB.fallback_font)
	button.add_theme_font_size_override("font_size", font_size)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(key, INK)
	button.add_theme_color_override("font_disabled_color", MUTED)
	_style_button(button, fill)
	HudStyle.place(parent, button, rect)
	return button

func _portrait(parent: Control, rect: Rect2, path: String, tooltip: String = "") -> TextureRect:
	var portrait: TextureRect = TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = _texture(path)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE if tooltip.is_empty() else Control.MOUSE_FILTER_PASS
	portrait.tooltip_text = tooltip
	HudStyle.place(parent, portrait, rect)
	return portrait

func _new_view(node_name: String) -> Control:
	var view: Control = Control.new()
	view.name = node_name
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(_body, view, Rect2(Vector2.ZERO, AfterGameLayout.BODY.size))
	_views.append(view)
	return view

func _heading(view: Control, rect: Rect2, text: String) -> void:
	_label(view, Rect2(rect.position.x, 0, rect.size.x, 36), text, 16, MUTED)

func _build_standings() -> void:
	standings_view = _new_view("Standings")
	_heading(standings_view, AfterGameLayout.RANK, "Place")
	_heading(standings_view, Rect2(74, 0, 278, 36), "Trainer")
	_heading(standings_view, AfterGameLayout.LIFE, "HP / Out")
	_heading(standings_view, AfterGameLayout.RECORD, "W–L")
	_heading(standings_view, AfterGameLayout.LEVEL, "Level")
	_heading(standings_view, Rect2(672, 0, 408, 36), "Final Team")
	_empty_standings = _label(standings_view, Rect2(0, 44, 1088, 60), "No final standings yet.", 22, MUTED)

func _scroll(view: Control, rect: Rect2, node_name: String) -> ScrollContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = node_name
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll.clip_contents = true
	HudStyle.place(view, scroll, rect)
	return scroll

func _list(scroll: ScrollContainer) -> VBoxContainer:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "Rows"
	vbox.custom_minimum_size = Vector2(AfterGameLayout.SCROLL_ROW_WIDTH, 0)
	vbox.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	vbox.add_theme_constant_override("separation", AfterGameLayout.ROW_GAP)
	scroll.add_child(vbox)
	return vbox

func _build_recap() -> void:
	recap_view = _new_view("RoundRecap")
	_heading(recap_view, AfterGameLayout.RECAP_STAGE, "Stage")
	_heading(recap_view, AfterGameLayout.RECAP_OPPONENT, "Opponent")
	_heading(recap_view, AfterGameLayout.RECAP_RESULT, "Result")
	_heading(recap_view, AfterGameLayout.RECAP_HP, "HP / Delta")
	_heading(recap_view, Rect2(552, 0, 230, 36), "Top Damage Dealer")
	_heading(recap_view, AfterGameLayout.RECAP_DAMAGE, "Damage")
	_heading(recap_view, AfterGameLayout.RECAP_SYNERGIES, "Synergies")
	recap_scroll = _scroll(recap_view, AfterGameLayout.RECAP_SCROLL, "RecapScroll")
	_recap_list = _list(recap_scroll)

func _build_history() -> void:
	history_view = _new_view("CareerHistory")
	var labels: Array[String] = ["Games Played", "1st Place Wins", "Top 4 Rate", "Avg Placement", "Best Top-4 Streak"]
	for i in range(labels.size()):
		var kpi: Panel = _panel(history_view, AfterGameLayout.kpi_card_rect(i), ROW_COLOR)
		kpi.name = "KPI%d" % i
		_label(kpi, AfterGameLayout.KPI_TITLE, labels[i], 17, MUTED)
		var value: Label = _label(kpi, AfterGameLayout.KPI_VALUE, "-", 32, GOLD if i == 1 else INK)
		value.name = "Value"
		kpi_values.append(value)
	_label(history_view, AfterGameLayout.HISTORY_HEADING, "Recent Local Matches", 20, BLUE, HORIZONTAL_ALIGNMENT_LEFT)
	history_scroll = _scroll(history_view, AfterGameLayout.HISTORY_SCROLL, "HistoryScroll")
	_history_list = _list(history_scroll)

func _clear_rows(rows: Array[Panel]) -> void:
	for row in rows:
		if is_instance_valid(row):
			row.free()
	rows.clear()

func _clear_list(list: VBoxContainer) -> void:
	for child in list.get_children():
		child.free()

func _team(parent: Control, entries: Array, in_history: bool) -> void:
	for i in range(mini(8, entries.size())):
		var entry: Dictionary = entries[i]
		var rect: Rect2 = AfterGameLayout.history_portrait_rect(i) if in_history else AfterGameLayout.team_portrait_rect(i)
		var tooltip: String = "%s · %d★" % [str(entry.get("form", entry.get("species", ""))).capitalize(), int(entry.get("stars", 1))]
		var portrait: TextureRect = _portrait(parent, rect, str(entry.get("portrait_path", "")), tooltip)
		portrait.name = "Team%d" % i

func _placement_color(rank: int) -> Color:
	return GOLD if rank == 1 else (GREEN if rank <= int(config.get("top_cut", 4)) else MUTED)

func _render_standings() -> void:
	_clear_rows(standings_rows)
	_empty_standings.visible = model.standings.is_empty()
	for i in range(mini(8, model.standings.size())):
		var data: Dictionary = model.standings[i]
		var own: bool = bool(data.is_self)
		var row: Panel = _panel(standings_view, AfterGameLayout.standings_row_rect(i), SELF_COLOR if own else (ROW_COLOR if i % 2 == 0 else ROW_ALT))
		row.name = "Standing%d" % i
		row.set_meta("player_id", str(data.id))
		standings_rows.append(row)
		var rank: int = int(data.rank)
		_label(row, AfterGameLayout.RANK, AfterGameData.ordinal(rank), 24, _placement_color(rank))
		_portrait(row, AfterGameLayout.AVATAR, str(data.portrait_path))
		var player_name: String = str(data.name) + (" (You)" if own else "")
		_label(row, AfterGameLayout.PLAYER_NAME, player_name, 21, BLUE if own else INK, HORIZONTAL_ALIGNMENT_LEFT)
		var hp: String = "%d HP" % int(data.life) if bool(data.alive) else ("Out · S%d" % int(data.eliminated_stage) if int(data.eliminated_stage) > 0 else "Out")
		_label(row, AfterGameLayout.LIFE, hp, 19, GREEN if bool(data.alive) else MUTED)
		var record: Label = _label(row, AfterGameLayout.RECORD, "%d–%d" % [int(data.wins), int(data.losses)], 19)
		record.tooltip_text = "%d draws" % int(data.draws)
		record.mouse_filter = Control.MOUSE_FILTER_PASS
		_label(row, AfterGameLayout.LEVEL, "%d" % int(data.level), 20)
		_team(row, data.team, false)

func _scroll_row(list: VBoxContainer, height: int, fill: Color, node_name: String) -> Panel:
	var row: Panel = Panel.new()
	row.name = node_name
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size = Vector2(AfterGameLayout.SCROLL_ROW_WIDTH, height)
	row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_theme_stylebox_override("panel", HudStyle.style(fill, Color("#111b2c"), 2, 8))
	list.add_child(row)
	row.size = row.custom_minimum_size
	return row

func _empty_list(list: VBoxContainer, text: String) -> void:
	var row: Panel = _scroll_row(list, 66, ROW_COLOR, "Empty")
	_label(row, Rect2(10, 8, AfterGameLayout.SCROLL_ROW_WIDTH - 20, 50), text, 20, MUTED)

func _render_recap() -> void:
	recap_rows.clear()
	_clear_list(_recap_list)
	if model.rounds.is_empty():
		_empty_list(_recap_list, "No completed rounds in this match.")
	for i in range(model.rounds.size()):
		var data: Dictionary = model.rounds[i]
		var row: Panel = _scroll_row(_recap_list, AfterGameLayout.RECAP_ROW_HEIGHT, ROW_COLOR if i % 2 == 0 else ROW_ALT, "Round%d" % i)
		recap_rows.append(row)
		var result: String = str(data.result)
		var labels: Dictionary = config.get("result_labels", {})
		var result_color: Color = GREEN if result == "WIN" else (RED if result == "LOSS" else GOLD)
		var delta: int = int(data.hp_delta)
		_label(row, AfterGameLayout.RECAP_STAGE, "%d" % int(data.stage), 21)
		_label(row, AfterGameLayout.RECAP_OPPONENT, str(data.opponent), 19, INK, HORIZONTAL_ALIGNMENT_LEFT)
		_label(row, AfterGameLayout.RECAP_RESULT, str(labels.get(result, result)), 19, result_color)
		_label(row, AfterGameLayout.RECAP_HP, "%d (%s%d)" % [int(data.hp_after), "+" if delta >= 0 else "", delta], 19, RED if delta < 0 else GREEN)
		_portrait(row, AfterGameLayout.RECAP_PORTRAIT, str(data.top_portrait_path))
		_label(row, AfterGameLayout.RECAP_NAME, str(data.top_name), 19, INK, HORIZONTAL_ALIGNMENT_LEFT)
		_label(row, AfterGameLayout.RECAP_DAMAGE, "%d" % int(data.top_damage), 19)
		_label(row, AfterGameLayout.RECAP_SYNERGIES, "%d" % int(data.synergy_count), 19, BLUE)

func _render_history() -> void:
	var stats: Dictionary = model.career_stats
	var values: Array[String] = [
		"%d" % int(stats.get("games_played", 0)), "%d" % int(stats.get("first_place_wins", 0)),
		"%d%%" % int(stats.get("top4_rate_pct", 0)), AfterGameData.format_avg_placement(int(stats.get("avg_placement_x10", 0))),
		"%d" % int(stats.get("best_top4_streak", 0))
	]
	for i in range(kpi_values.size()):
		_set_text(kpi_values[i], values[i], 32, AfterGameLayout.KPI_VALUE.size.x)
	history_rows.clear()
	_clear_list(_history_list)
	if model.history.is_empty():
		_empty_list(_history_list, "No saved matches yet.")
	for i in range(model.history.size()):
		var data: Dictionary = model.history[i]
		var row: Panel = _scroll_row(_history_list, AfterGameLayout.HISTORY_ROW_HEIGHT, ROW_COLOR if i % 2 == 0 else ROW_ALT, "Match%d" % i)
		history_rows.append(row)
		var rank: int = int(data.placement)
		_label(row, AfterGameLayout.HISTORY_RANK, AfterGameData.ordinal(rank), 23, _placement_color(rank))
		_label(row, AfterGameLayout.HISTORY_INFO, "%s · Seed %d · Stage %d" % [str(data.difficulty).capitalize(), int(data.seed), int(data.final_stage)], 18, INK, HORIZONTAL_ALIGNMENT_LEFT)
		_label(row, AfterGameLayout.HISTORY_TIME, str(data.timestamp), 16, MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		_label(row, AfterGameLayout.HISTORY_RECORD, "%d W / %d L" % [int(data.wins), int(data.losses)], 18)
		_team(row, data.team, true)

func _offline_menu_open() -> bool:
	var host: Node = get_parent()
	if host == null or not host.has_method("_on_after_game_main_menu"):
		return false
	var menu = host.get("offline_menu")
	return menu != null and bool(menu.menu_open)

func _sync_visibility() -> void:
	if overlay_root == null or model == null:
		return
	overlay_root.visible = model.summary_open and model.match_finished
	reopen_button.visible = model.match_finished and not model.summary_open and not _offline_menu_open()

func _process(_delta: float) -> void:
	# D3 can open and close without notifying this later CanvasLayer.
	_sync_visibility()

func set_summary_open(is_open: bool) -> void:
	if model == null or (is_open and not model.match_finished):
		return
	var changed: bool = model.summary_open != is_open
	model.summary_open = is_open
	if is_node_ready():
		refresh()
	if changed:
		if is_open:
			reopened.emit()
		else:
			closed.emit()

func set_tab(tab_idx: int) -> void:
	if model == null:
		return
	model.set_tab(tab_idx)
	_update_tabs()

func _update_tabs() -> void:
	for i in range(_views.size()):
		_views[i].visible = i == model.active_tab
		_style_button(_tabs[i], SELECTED if i == model.active_tab else BUTTON_COLOR)

func _play_again() -> void:
	set_summary_open(false)
	play_again_requested.emit()
	refresh()

func _main_menu() -> void:
	set_summary_open(false)
	main_menu_requested.emit()
	_sync_visibility()

func refresh() -> void:
	if model == null or overlay_root == null:
		return
	_sync_visibility()
	_set_text(title_label, model.title_text(), 34, AfterGameLayout.TITLE.size.x)
	title_label.add_theme_color_override("font_color", GOLD if model.human_placement == 1 else INK)
	_set_text(subtitle_label, model.subtitle_text(), 21, AfterGameLayout.SUBTITLE.size.x)
	_set_text(status_label, model.status_message, 17, AfterGameLayout.STATUS.size.x)
	_render_standings()
	_render_recap()
	_render_history()
	_update_tabs()
