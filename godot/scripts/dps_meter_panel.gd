extends Control
class_name DpsMeterPanel

signal toggled(is_open: bool)
signal tab_changed(tab_index: int)

const PANEL_COLOR: Color = Color(0.11, 0.14, 0.22, 0.94)
const TEXT_COLOR: Color = Color("#f8fafc")
const SECONDARY: Color = Color("#cbd5e1")
const ALLY_COLOR: Color = Color("#93c5fd")
const ENEMY_COLOR: Color = Color("#fca5a5")
const TRACK_COLOR: Color = Color("#394356")
const BUTTON_COLOR: Color = Color("#34435a")
const ACTIVE_COLOR: Color = Color("#285b8d")

var config: Dictionary = {}
var model: DpsMeterModel
var active_tab: int = DpsMeterData.TAB_DAMAGE
var panel_open: bool = false
var user_closed: bool = false
var toggle_button: Button
var panel_root: Panel
var ally_rows: Array[Dictionary] = []
var enemy_rows: Array[Dictionary] = []
var log_scroll: ScrollContainer
var log_vbox: VBoxContainer

var _header: Label
var _timer: Label
var _subtitle: Label
var _ally_header: Label
var _enemy_header: Label
var _tabs: Array[Button] = []
var _styled_tab: int = -1
var _log_nodes: Dictionary = {}
var _empty_log: Label
var _texture_cache: Dictionary = {}

func _init(p_config: Dictionary = {}) -> void:
	config = DpsMeterData.load_config() if p_config.is_empty() else p_config

func _ready() -> void:
	name = "DpsMeterPanel"
	z_index = 4
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Main uses a 1920 × 1080 design canvas; project.godot scales that canvas
	# as a whole (including HUD and this panel) for smaller windows.
	position = Vector2.ZERO
	size = HudLayout.VIEWPORT.size
	toggle_button = _button(self, DpsMeterLayout.TOGGLE, "Battle stats", 19)
	toggle_button.name = "DpsToggle"
	toggle_button.icon = _texture("res://assets/ui/detail/ATK.png")
	toggle_button.pressed.connect(func(): set_panel_open(not panel_open, true))
	panel_root = Panel.new()
	panel_root.name = "DpsPanelRoot"
	panel_root.mouse_filter = Control.MOUSE_FILTER_STOP
	panel_root.add_theme_stylebox_override("panel", HudStyle.style(PANEL_COLOR, Color("#0a101c"), 3, 12))
	HudStyle.place(self, panel_root, DpsMeterLayout.PANEL)

	_header = _label(panel_root, DpsMeterLayout.HEADER, "Battle stats", 20)
	_header.name = "Header"
	_timer = _label(panel_root, DpsMeterLayout.TIMER_LABEL, "0.0s", 16, SECONDARY, HORIZONTAL_ALIGNMENT_RIGHT)
	_timer.name = "TimerLabel"
	var close_button: Button = _button(panel_root, DpsMeterLayout.CLOSE, "×", 17)
	close_button.name = "Close"
	close_button.pressed.connect(func(): set_panel_open(false, true))
	var tabs: Array = config.get("tabs", [])
	for i in range(3):
		var tab: Dictionary = tabs[i] if i < tabs.size() else {}
		var button: Button = _button(panel_root, DpsMeterLayout.tab_rect(i), str(tab.get("label", ["Damage", "Heal", "Log"][i])), 16)
		button.name = ["DamageTab", "HealTab", "LogTab"][i]
		button.icon = _texture(str(tab.get("icon", "")))
		button.pressed.connect(set_tab.bind(i))
		_tabs.append(button)
	_subtitle = _label(panel_root, DpsMeterLayout.SUBTITLE, "", 14, SECONDARY)
	_subtitle.name = "Subtitle"
	_ally_header = _label(panel_root, DpsMeterLayout.ALLY_HEADER, "Your Team", 16, ALLY_COLOR)
	_ally_header.name = "AllyHeader"
	_enemy_header = _label(panel_root, DpsMeterLayout.ENEMY_HEADER, "Opponent", 16, ENEMY_COLOR)
	_enemy_header.name = "EnemyHeader"
	# The pinned panel dimensions have six ally rows and five opponent rows.
	for i in range(clampi(int(config.get("max_rows_ally", 6)), 1, 6)):
		ally_rows.append(_make_row(DpsMeterLayout.ally_row_rect(i), "AllyRow%d" % i))
	for i in range(clampi(int(config.get("max_rows_enemy", 5)), 1, 5)):
		enemy_rows.append(_make_row(DpsMeterLayout.enemy_row_rect(i), "EnemyRow%d" % i))

	log_scroll = ScrollContainer.new()
	log_scroll.name = "LogScroll"
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	log_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	log_scroll.clip_contents = true
	HudStyle.place(panel_root, log_scroll, DpsMeterLayout.LOG_BOX)
	log_vbox = VBoxContainer.new()
	log_vbox.name = "LogVBox"
	log_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_vbox.add_theme_constant_override("separation", 4)
	log_scroll.add_child(log_vbox)
	_empty_log = _new_log_label("No combat events yet.", SECONDARY)
	_empty_log.name = "EmptyLog"
	log_vbox.add_child(_empty_log)
	refresh()

func _button(parent: Control, rect: Rect2, value: String, font_size: int) -> Button:
	var b: Button = Button.new()
	b.text = value
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# The default face has compact metrics; close and tab buttons must retain
	# their exact 26/34 px heights on Godot 4.3 as well as newer versions.
	b.add_theme_font_override("font", ThemeDB.fallback_font)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_constant_override("icon_max_width", 20)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(key, TEXT_COLOR)
	_style_button(b, BUTTON_COLOR)
	HudStyle.place(parent, b, rect)
	return b

func _style_button(b: Button, fill: Color) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var bg: Color = fill.lightened(0.12) if state == "hover" else fill.darkened(0.1) if state == "pressed" else fill
		var box: StyleBoxFlat = HudStyle.style(bg, Color("#101827"), 1, 6)
		box.content_margin_left = 4
		box.content_margin_right = 4
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		b.add_theme_stylebox_override(state, box)

func _label(parent: Control, rect: Rect2, value: String, font_size: int, color: Color = TEXT_COLOR, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label: Label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = value
	label.clip_text = true
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	HudStyle.place(parent, label, rect)
	return label

func _texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not _texture_cache.has(path):
		_texture_cache[path] = UnitView._get_cached_texture(path)
	return _texture_cache[path] as Texture2D

func _make_row(rect: Rect2, node_name: String) -> Dictionary:
	var row: Panel = Panel.new()
	row.name = node_name
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_theme_stylebox_override("panel", HudStyle.style(Color("#202b3c"), Color("#364457"), 1, 5))
	HudStyle.place(panel_root, row, rect)
	var portrait: TextureRect = TextureRect.new()
	portrait.name = "Portrait"
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(row, portrait, DpsMeterLayout.ROW_PORTRAIT)
	var unit_name: Label = _label(row, DpsMeterLayout.ROW_NAME, "", 15)
	unit_name.name = "Name"
	var value: Label = _label(row, DpsMeterLayout.ROW_VALUE, "", 15, TEXT_COLOR, HORIZONTAL_ALIGNMENT_RIGHT)
	value.name = "Value"
	var bar: ColorRect = ColorRect.new()
	bar.name = "Bar"
	bar.color = TRACK_COLOR
	bar.clip_contents = true
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(row, bar, DpsMeterLayout.ROW_BAR)
	var segments: Array[ColorRect] = []
	for i in range(3):
		var segment: ColorRect = ColorRect.new()
		segment.name = "Segment%d" % i
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(segment)
		segments.append(segment)
	row.hide()
	return {"root": row, "portrait": portrait, "name": unit_name, "value": value, "bar": bar, "segments": segments, "id": ""}

func set_panel_open(open: bool, from_user: bool = false) -> void:
	if from_user:
		user_closed = not open
	var changed: bool = panel_open != open
	panel_open = open
	if is_node_ready():
		refresh()
	if changed:
		toggled.emit(panel_open)

func set_tab(idx: int) -> void:
	if idx < DpsMeterData.TAB_DAMAGE or idx > DpsMeterData.TAB_LOG:
		return
	var changed: bool = active_tab != idx
	active_tab = idx
	if is_node_ready():
		refresh()
	if changed:
		tab_changed.emit(active_tab)

func set_model(p_model: DpsMeterModel) -> void:
	model = p_model
	# Main calls set_model on every fight start, including reuse of the same
	# DpsMeterModel. The log sequence restarts then.
	_reset_log()
	if is_node_ready():
		refresh()

func _render_rows(rows: Array[Dictionary], team: int) -> void:
	var values: Array[Dictionary] = []
	var maximum: int = 0
	if model != null:
		values = model.sorted_rows(team, active_tab, rows.size())
		maximum = model.team_max(team, active_tab)
	var keys: Array[String] = ["physical", "special", "true_damage"]
	if active_tab == DpsMeterData.TAB_HEAL:
		keys = ["heal", "shield"]
	var total_key: String = "heal_shield_total" if active_tab == DpsMeterData.TAB_HEAL else "damage_total"
	for i in range(rows.size()):
		var row: Dictionary = rows[i]
		var root_control: Control = row.root
		root_control.visible = active_tab != DpsMeterData.TAB_LOG and i < values.size()
		if not root_control.visible:
			row.id = ""
			continue
		var entry: Dictionary = values[i]
		row.id = str(entry.id)
		var picture: TextureRect = row.portrait
		picture.texture = _texture(str(entry.portrait_path))
		var unit_name: Label = row.name
		unit_name.text = str(entry.display_name)
		var value: Label = row.value
		value.text = "%d" % int(entry.get(total_key, 0))
		var details: Array[String] = []
		var offset: float = 0.0
		var segments: Array = row.segments
		for j in range(segments.size()):
			var segment: ColorRect = segments[j]
			var amount: int = int(entry.get(keys[j], 0)) if j < keys.size() else 0
			var width: float = DpsMeterLayout.ROW_BAR.size.x * float(amount) / float(maxi(1, maximum))
			segment.visible = j < keys.size() and width > 0.0
			segment.position = Vector2(offset, 0)
			segment.size = Vector2(width, DpsMeterLayout.ROW_BAR.size.y)
			if j < keys.size():
				segment.color = DpsMeterData.color_for(config, keys[j])
				details.append("%s: %d" % [keys[j].replace("_", " ").capitalize(), amount])
				offset += width
		root_control.tooltip_text = "%s\n%s\nDamage taken: %d · KOs: %d" % [
			unit_name.text, "\n".join(details), int(entry.damage_taken), int(entry.kills)]

func _new_log_label(value: String, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = value
	label.tooltip_text = value
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", color)
	label.custom_minimum_size = Vector2(0, 20)
	return label

func _reset_log() -> void:
	if log_vbox != null:
		for node in _log_nodes.values():
			if is_instance_valid(node):
				log_vbox.remove_child(node)
				node.queue_free()
	_log_nodes.clear()

func _scroll_to_latest() -> void:
	if is_instance_valid(log_scroll):
		var scrollbar: VScrollBar = log_scroll.get_v_scroll_bar()
		log_scroll.scroll_vertical = int(maxf(0.0, scrollbar.max_value - scrollbar.page))

func _refresh_log() -> void:
	var records: Array[Dictionary] = []
	if model != null:
		records = model.log_entries
	_empty_log.visible = records.is_empty()
	var present: Dictionary = {}
	var scrollbar: VScrollBar = log_scroll.get_v_scroll_bar()
	var following: bool = scrollbar.value >= scrollbar.max_value - scrollbar.page - 8.0
	for record in records:
		present[int(record.seq)] = true
	for seq in _log_nodes.keys():
		if not present.has(seq):
			var node: Label = _log_nodes[seq]
			log_vbox.remove_child(node)
			node.queue_free()
			_log_nodes.erase(seq)
	var added: bool = false
	for record in records:
		var seq: int = int(record.seq)
		if _log_nodes.has(seq):
			continue
		var color: Color = DpsMeterData.color_for(config, "log_" + str(record.kind))
		var node: Label = _new_log_label(str(record.text), color)
		node.name = "Event%d" % seq
		log_vbox.add_child(node)
		_log_nodes[seq] = node
		added = true
	if added and following:
		_scroll_to_latest.call_deferred()

func refresh() -> void:
	if panel_root == null:
		return
	panel_root.visible = panel_open
	toggle_button.tooltip_text = "Hide battle stats" if panel_open else "Show battle stats"
	if not panel_open:
		return
	_timer.text = DpsMeterData.format_time_ms(model.elapsed_ms if model != null else 0)
	_header.text = "Battle stats" if model == null or model.result.is_empty() else "Battle stats · " + model.result
	var is_log: bool = active_tab == DpsMeterData.TAB_LOG
	var tabs: Array = config.get("tabs", [])
	var tab: Dictionary = tabs[active_tab] if active_tab < tabs.size() else {}
	_subtitle.text = str(tab.get("subtitle", "Combat Log" if is_log else "Battle stats"))
	if _styled_tab != active_tab:
		for i in range(_tabs.size()):
			_style_button(_tabs[i], ACTIVE_COLOR if active_tab == i else BUTTON_COLOR)
		_styled_tab = active_tab
	_ally_header.visible = not is_log
	_enemy_header.visible = not is_log
	log_scroll.visible = is_log
	if is_log:
		for row in ally_rows + enemy_rows:
			var row_root: Control = row.root
			row_root.hide()
		_refresh_log()
		return
	var opponent: String = model.opponent_name if model != null else "Opponent"
	var ally_total: int = model.team_total(0, active_tab) if model != null else 0
	var enemy_total: int = model.team_total(1, active_tab) if model != null else 0
	_ally_header.text = "Your Team · %d" % ally_total
	_enemy_header.text = "Opponent — %s · %d" % [opponent, enemy_total] if opponent != "Opponent" else "Opponent · %d" % enemy_total
	_render_rows(ally_rows, 0)
	_render_rows(enemy_rows, 1)
