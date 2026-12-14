extends Control
class_name SynergyTooltip

# S1: PAC-style synergy tooltip. Hovering a row of the left synergy panel opens a popup to its right
# (PAC synergy-detail-component.tsx): type icon, PAC's synergy name, PAC's description, then one block
# per tier headed "(threshold) Tier name" with PAC's tier text. The active tier is highlighted, the
# others are dimmed, and tiers our combat does not fully simulate carry a small note. While a row is
# hovered, the player's units that carry that type get a white outline (PAC scene.setHovered).
# Text comes from data/synergy_text.json (tools/build_synergy_text.py). No new art.

const TEXT_PATH := "res://data/synergy_text.json"
const SHOW_DELAY := 0.1
const POPUP_WIDTH := 520.0
const PAD := 14.0
const ICON := 48.0
const TITLE_SIZE := 30
const DESC_SIZE := 18
const TIER_TITLE_SIZE := 21
const TIER_TEXT_SIZE := 17
const NOTE_SIZE := 14
const GAP := 8.0
const BLOCK_PAD := 8.0
const BLOCK_GAP := 6.0
const VIEW := Rect2(0, 0, 1920, 1080)
const OUTLINE := Color(1, 1, 1, 0.95)
const OUTLINE_WIDTH := 4.0

var main: Node = null
var text_config: Dictionary = {}
var popup: Panel
var highlight: Control
var hovered_type := ""
var _shown_row_id: int = 0
var pending_type := ""
var pending_time := 0.0
var shown_type := ""
var active_tier := 0
var highlighted_ids: Array[String] = []
var tier_blocks: Array[Panel] = []
var enabled := true

func setup(p_main: Node) -> void:
	main = p_main
	text_config = load_text()

func load_text() -> Dictionary:
	if not FileAccess.file_exists(TEXT_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEXT_PATH))
	if not parsed is Dictionary:
		return {}
	var cfg: Dictionary = parsed
	if not cfg.get("types") is Dictionary or not cfg.get("status_notes") is Dictionary:
		return {}
	var version: Variant = cfg.get("version", 0)
	if not (version is int or version is float) or int(version) != 1:
		return {}
	var types: Dictionary = cfg["types"]
	if types.is_empty():
		return {}
	for type in types:
		var info: Variant = types[type]
		if not info is Dictionary:
			return {}
		if not info.get("name") is String or not info.get("description") is String or not info.get("icon") is String or not info.get("tiers") is Array:
			return {}
		if (info["tiers"] as Array).is_empty():
			return {}
		for tier in info["tiers"]:
			if not tier is Dictionary or not tier.get("name") is String or not tier.get("text") is String:
				return {}
			var threshold: Variant = tier.get("threshold")
			if not (threshold is int or threshold is float) or int(threshold) < 1:
				return {}
			if not cfg["status_notes"].has(str(tier.get("status", ""))):
				return {}
	return cfg

func _ready() -> void:
	name = "SynergyTooltip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = VIEW.size
	z_index = 180
	highlight = Control.new()
	highlight.name = "SynergyHighlight"
	highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	highlight.position = Vector2.ZERO
	highlight.size = VIEW.size
	highlight.draw.connect(_draw_highlight)
	add_child(highlight)
	popup = Panel.new()
	popup.name = "SynergyTooltipPopup"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.SHADOW, Color.BLACK, 4, 14))
	popup.visible = false
	add_child(popup)
	set_process(true)

func _process(delta: float) -> void:
	poll(get_viewport().get_mouse_position(), delta)

# Finds the synergy row under the mouse; opens after SHOW_DELAY, closes when the mouse leaves.
func poll(mouse: Vector2, delta: float) -> void:
	if not enabled or not is_instance_valid(main):
		hide_tooltip()
		return
	var row: Control = row_at(mouse)
	var type: String = str(row.get_meta("type", "")) if row != null else ""
	if type.is_empty():
		hide_tooltip()
		return
	# A HUD refresh can replace the row node while the mouse is stationary.
	# Time the type, not the transient node identity, to avoid restarting the delay.
	if type != hovered_type:
		hide_tooltip()
		hovered_type = type
		pending_type = type
		pending_time = 0.0
	if shown_type == type and is_open():
		_refresh_if_changed()
		return
	if pending_type != type:
		pending_type = type
		pending_time = 0.0
	pending_time += maxf(0.0, delta)
	if pending_time >= SHOW_DELAY:
		show_type(type, row)

func panel() -> SynergyPanel:
	if not is_instance_valid(main):
		return null
	var hud: Node = main.get("hud")
	return hud.get("synergy_panel") as SynergyPanel if is_instance_valid(hud) else null

func row_at(mouse: Vector2) -> Control:
	var p := panel()
	if p == null or not p.is_visible_in_tree():
		return null
	if not is_instance_valid(p.scroll) or not p.scroll.is_visible_in_tree() or not p.scroll.get_global_rect().has_point(mouse):
		return null
	for row in p.rows:
		if is_instance_valid(row) and row.is_visible_in_tree() and row.get_global_rect().has_point(mouse):
			return row
	return null

func row_for_type(type: String) -> Control:
	var p := panel()
	if p == null:
		return null
	for row in p.rows:
		if is_instance_valid(row) and str(row.get_meta("type", "")) == type:
			return row
	return null

func tier_of_type(type: String) -> int:
	var row := row_for_type(type)
	return int(row.get_meta("tier", 0)) if row != null else 0

func _refresh_if_changed() -> void:
	var row: Control = row_for_type(shown_type)
	if row == null:
		hide_tooltip()
		return
	if int(row.get_meta("tier", 0)) != active_tier or row.get_instance_id() != _shown_row_id:
		show_type(shown_type, row)
	else:
		# Scrolling can move a row without rebuilding it.
		popup.position = place_popup(row, popup.size)
		_update_highlight()

func is_open() -> bool:
	return is_instance_valid(popup) and popup.visible

# ---- content model (pure; also used by the reference and tests)

static func type_text(cfg: Dictionary, type: String) -> Dictionary:
	var types: Dictionary = cfg.get("types", {})
	return types.get(type, {})

static func tier_heading(tier: Dictionary) -> String:
	return "(%d) %s" % [int(tier.get("threshold", 0)), str(tier.get("name", ""))]

static func note_for(cfg: Dictionary, tier: Dictionary) -> String:
	var notes: Dictionary = cfg.get("status_notes", {})
	return str(notes.get(str(tier.get("status", "")), ""))

# Holders: the player's units (board and bench) whose species has the type, or that hold an item
# granting it (item effects on), as PAC's hasSynergy.
func holders(type: String) -> Array[String]:
	var out: Array[String] = []
	if not is_instance_valid(main) or main.board == null:
		return out
	var board: BoardModel = main.board.model
	var syn: Dictionary = main.synergy_config
	var species_types: Dictionary = syn.get("species_types", {})
	var effects_on: bool = bool(main.get("item_effects_on"))
	var effects_cfg: Dictionary = main.get("item_effects_config") if effects_on else {}
	var ids: Array = board.units.keys()
	ids.sort()
	for id in ids:
		var u: UnitData = board.units[id]
		var species: String = str(u.id).split("#")[0]
		var has: bool = type in species_types.get(species, [])
		if not has and effects_on:
			for item in u.items:
				if ItemCombatModel.grant_of(effects_cfg, str(item)) == type:
					has = true
					break
		if has:
			out.append(str(id))
	return out

# ---- popup

func _font() -> Font:
	return HudStyle.font()

func _wrap_height(text: String, size: int, width: float) -> float:
	if text.is_empty():
		return 0.0
	return _font().get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y

func _label(parent: Control, rect: Rect2, text: String, size: int, color: Color, wrap: bool, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.clip_text = not wrap
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP if wrap else VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", _font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	l.position = rect.position
	l.size = rect.size
	if wrap:
		# A wrapped Label keeps the tall minimum height it got at width 0 when it entered the tree,
		# and only a deferred shrink to height 0 releases it (clamped to the wrapped minimum).
		_fit_wrapped.call_deferred(l.get_instance_id(), rect.size)
	l.set_meta("wrap", wrap)
	return l

func _fit_wrapped(label_id: int, wanted: Vector2) -> void:
	if not is_instance_id_valid(label_id):
		return
	var l: Label = instance_from_id(label_id) as Label
	if not is_instance_valid(l) or l.is_queued_for_deletion():
		return
	l.size = Vector2(wanted.x, 0.0)
	if l.size.y < wanted.y:
		l.size = wanted

func show_type(type: String, row: Control = null) -> void:
	var info := type_text(text_config, type)
	if info.is_empty():
		hide_tooltip()
		return
	if not is_instance_valid(row):
		row = row_for_type(type)
	shown_type = type
	hovered_type = type
	pending_type = ""
	pending_time = 0.0
	_shown_row_id = row.get_instance_id() if row != null else 0
	active_tier = int(row.get_meta("tier", 0)) if row != null else 0
	for c in popup.get_children():
		popup.remove_child(c)
		c.queue_free()
	tier_blocks.clear()
	var inner := POPUP_WIDTH - 2 * PAD
	var y := PAD
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = UnitView._get_cached_texture(str(info.get("icon", "")))
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.add_child(icon)
	icon.position = Vector2(PAD, y)
	icon.size = Vector2(ICON, ICON)
	var title := _label(popup, Rect2(PAD + ICON + 12, y, inner - ICON - 12, ICON), str(info.get("name", type.capitalize())), TITLE_SIZE, Color.WHITE, false)
	title.name = "Title"
	y += ICON + GAP
	var desc_text := str(info.get("description", ""))
	var dh := ceilf(_wrap_height(desc_text, DESC_SIZE, inner))
	var desc := _label(popup, Rect2(PAD, y, inner, dh), desc_text, DESC_SIZE, HudStyle.MUTED, true)
	desc.name = "Description"
	y += dh + GAP + 4
	var tiers: Array = info.get("tiers", [])
	for i in range(tiers.size()):
		var tier: Dictionary = tiers[i]
		var current := i + 1 == active_tier
		var block := Panel.new()
		block.name = "Tier%d" % (i + 1)
		block.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill := HudStyle.DARK if current else Color(0, 0, 0, 0)
		block.add_theme_stylebox_override("panel", HudStyle.style(fill, HudStyle.GOLD if current else Color(0, 0, 0, 0), 3 if current else 0, 10))
		block.set_meta("tier_index", i + 1)
		block.set_meta("active", current)
		popup.add_child(block)
		var bw := inner - 2 * BLOCK_PAD
		var by := BLOCK_PAD
		var head_color := Color.WHITE if current else HudStyle.MUTED
		var head := _label(block, Rect2(BLOCK_PAD, by, bw, 28), tier_heading(tier), TIER_TITLE_SIZE, HudStyle.GOLD if current else head_color, false)
		head.name = "Heading"
		var note := note_for(text_config, tier)
		if not note.is_empty():
			var nw := ceilf(_font().get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, NOTE_SIZE).x) + 14
			var chip := Panel.new()
			chip.name = "Note"
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chip.add_theme_stylebox_override("panel", HudStyle.style(Color("#3a3f4f"), HudStyle.MUTED, 1, 8))
			block.add_child(chip)
			chip.position = Vector2(BLOCK_PAD + bw - nw, by + 3)
			chip.size = Vector2(nw, 22)
			var nl := _label(chip, Rect2(0, 0, nw, 22), note, NOTE_SIZE, HudStyle.MUTED, false, HORIZONTAL_ALIGNMENT_CENTER)
			nl.name = "NoteText"
			chip.set_meta("note", note)
		by += 30
		var text := str(tier.get("text", ""))
		var th := ceilf(_wrap_height(text, TIER_TEXT_SIZE, bw))
		var tl := _label(block, Rect2(BLOCK_PAD, by, bw, th), text, TIER_TEXT_SIZE, Color.WHITE if current else HudStyle.MUTED, true)
		tl.name = "Text"
		by += th + BLOCK_PAD
		block.position = Vector2(PAD, y)
		block.size = Vector2(inner, by)
		tier_blocks.append(block)
		y += by + BLOCK_GAP
	y += PAD - BLOCK_GAP
	popup.size = Vector2(POPUP_WIDTH, y)
	popup.position = place_popup(row, popup.size)
	popup.visible = true
	_update_highlight()

# PAC places the tooltip to the right of the row (right-start). Clamp into the viewport.
func place_popup(row: Control, popup_size: Vector2) -> Vector2:
	var x := HudLayout.SYNERGIES.end.x + 8.0
	var top: float = row.get_global_rect().position.y if is_instance_valid(row) else HudLayout.SYNERGY_ROW.position.y
	var y := clampf(top, 8.0, VIEW.size.y - popup_size.y - 8.0)
	if x + popup_size.x > VIEW.size.x - 8.0:
		x = VIEW.size.x - 8.0 - popup_size.x
	return Vector2(x, y)

func hide_tooltip() -> void:
	shown_type = ""
	hovered_type = ""
	pending_type = ""
	pending_time = 0.0
	_shown_row_id = 0
	active_tier = 0
	if popup != null:
		popup.visible = false
	highlighted_ids.clear()
	if highlight != null:
		highlight.queue_redraw()

# ---- board highlight

func _update_highlight() -> void:
	if shown_type.is_empty():
		highlighted_ids.clear()
	else:
		highlighted_ids = holders(shown_type)
	if is_instance_valid(highlight):
		highlight.queue_redraw()

func highlight_rect(id: String) -> Rect2:
	if not is_instance_valid(main) or main.board == null:
		return Rect2()
	var node: Control = main.board.unit_nodes.get(id)
	if not is_instance_valid(node) or not node.is_visible_in_tree():
		return Rect2()
	return node.get_global_rect().grow(3.0)

func _draw_highlight() -> void:
	if shown_type.is_empty():
		return
	for id in highlighted_ids:
		var r := highlight_rect(id)
		if r.size.x > 0:
			highlight.draw_rect(r, OUTLINE, false, OUTLINE_WIDTH)
