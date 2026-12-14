class_name UnitDetailPanel
extends Panel

signal closed

const WIDTH := 320
const INSET := 8
const MIN_HEIGHT := 250
const PORTRAIT_FRAME := Rect2(8, 8, 88, 88)
const PORTRAIT := Rect2(12, 12, 80, 80)
const NAME_RECT := Rect2(104, 8, 176, 26)
const RARITY_RECT := Rect2(104, 36, 128, 18)
const STARS_RECT := Rect2(104, 58, 128, 20)
const CLOSE_RECT := Rect2(286, 6, 26, 26)
const TYPE_SIZE := 24
const TYPE_PITCH := 28
const TYPE_Y := 40
const STAR_SIZE := 16
const STAR_PITCH := 18
const BAR_Y := 104
const BAR_SIZE := Vector2(304, 18)
const BAR_PITCH := 22
const SECTION_GAP := 8
const STAT_SIZE := Vector2(56, 32)
const STAT_COL_PITCH := 62
const STAT_ROW_PITCH := 36
const STAT_HEIGHT := 68
const ITEM_HEIGHT := 26
const ITEM_PITCH := 28
const FOOTER_TITLE_HEIGHT := 28
const FOOTER_TEXT_OFFSET := 30
const STAT_ORDER := ["DEF", "ATK", "CRIT_CHANCE", "AP", "RANGE", "SPE_DEF", "SPEED", "CRIT_POWER", "LUCK"]
const ICON_DIR := "res://assets/ui/detail/"

var view: Dictionary = {}
var target_kind := ""
var target_id := ""
var anchor := Rect2()
var unit_source: UnitData
var entity_source: CombatEntity
var close_button: Button
var portrait_frame: Panel
var portrait_icon: TextureRect
var name_label: Label
var rarity_label: Label
var star_icons: Array[TextureRect] = []
var type_icons: Array[TextureRect] = []
var hp_bar: DetailBar
var pp_bar: DetailBar
var stat_cells: Dictionary = {}
var stat_labels: Dictionary = {}
var stat_icons: Dictionary = {}
var item_rows: Array[Panel] = []
var ability_footer: Panel
var ability_name_label: Label
var ability_description_label: RichTextLabel
var _structure: Array = []
var _unit_snapshot: Array = []

class DetailBar extends Control:
	var value := 0
	var max := 0
	var extra := 0
	var color := Color.WHITE
	var kind := "HP"
	var text := ""

	func set_values(v: int, maximum: int, shield: int, fill: Color) -> void:
		value = v
		max = maximum
		extra = shield
		color = fill
		text = "%s: %d / %d" % [kind, value, max]
		if extra > 0:
			text += " (+%d)" % extra
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
		var inner := size - Vector2(2, 2)
		draw_rect(Rect2(Vector2.ONE, inner), Color("#303030"))
		var total := maxi(1, max + extra)
		var hp_width := inner.x * clampf(float(value) / total, 0, 1)
		draw_rect(Rect2(Vector2.ONE, Vector2(hp_width, inner.y)), color)
		if extra > 0:
			var shield_width := inner.x * float(extra) / total
			draw_rect(Rect2(1 + hp_width, 1, shield_width, inner.y * 0.5), Color.WHITE)
			draw_rect(Rect2(1 + hp_width, 1 + inner.y * 0.5, shield_width, inner.y * 0.5), Color("#c0c0c0"))
		if kind == "HP":
			var interval := CombatView.hp_tick_interval(max)
			for i in range(1, CombatView.hp_tick_count(max) + 1):
				var x := 1 + clampf(inner.x * i * interval / total, 0, inner.x - 1)
				draw_rect(Rect2(x, 1, 1, inner.y), Color(0, 0, 0, 0.25))
		var face := HudStyle.font()
		var baseline := size.y * 0.5 + (face.get_ascent(14) - face.get_descent(14)) * 0.5
		draw_string_outline(face, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, 3, StarBadge.EDGE)
		draw_string(face, Vector2(0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color.WHITE)

class ItemBadge extends Control:
	var icon: Texture2D

	func _draw() -> void:
		draw_circle(Vector2(11, 11), 11, HudStyle.DARK, true, -1, true)
		draw_arc(Vector2(11, 11), 10.5, 0, TAU, 32, Color.BLACK, 1, true)
		if icon != null:
			draw_texture_rect(icon, Rect2(2, 2, 18, 18), false)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 6
	add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP, Color.BLACK, 3, 10))
	hide()

static func preview(unit: UnitData) -> CombatEntity:
	if unit == null:
		return null
	var species: String = unit.id.split("#")[0]
	var model := CombatModel.new(1, false)
	model.star_stats = EvolutionData.load_config().get("star_stats", {})
	model.emera_params = EmeraData.active_params.duplicate(true)
	model.stats = CombatData.load_stats()
	if not model.stats.has(species):
		return null
	model.stats[species]["enabled"] = true
	var copy := UnitData.new(unit.id, unit.unit_name, unit.rarity, unit.stars, 0, 1)
	copy.items.assign(unit.items)
	var players: Array[UnitData] = [copy]
	model.setup(players, [])
	return model.entities[0] if not model.entities.is_empty() else null

static func view_of_unit(unit: UnitData) -> Dictionary:
	var e := preview(unit)
	if e == null:
		return {}
	var result := view_of_entity(e)
	result.hp = result.max_hp
	result.items = unit.items.duplicate()
	return result

static func view_of_entity(e: CombatEntity) -> Dictionary:
	if e == null:
		return {}
	var species := e.species
	var raw: Dictionary = CombatData.load_stats().get(species, {})
	var evolution := EvolutionData.load_config()
	var stages := 1 if species in evolution.get("no_merge", []) else int(evolution.get("max_stars", 3))
	var types: Array[String] = []
	types.assign(SynergyModel.load_config().get("species_types", {}).get(species, []))
	var luck := 0
	for id in e.items:
		luck += int(ItemData.stats_of(id).get("luck", 0))
	var values: Array = [e.def, e.atk, roundi((0.12 + e.crit_chance_bonus) * 100), e.ap, e.range, e.spe_def, e.speed, 1.5 + e.crit_power_bonus, luck]
	var bases: Array = [int(raw.get("defense", 0)), int(raw.get("atk", 10)), 12, 0, int(raw.get("range", 1)), int(raw.get("special_defense", 0)), int(raw.get("speed", 50)), 1.5, 0]
	var stats: Array[Dictionary] = []
	for i in range(STAT_ORDER.size()):
		var key: String = STAT_ORDER[i]
		var value: Variant = values[i]
		var label := "%d" % int(value)
		if key == "CRIT_CHANCE":
			label = "%d%%" % int(value)
		elif key == "CRIT_POWER":
			label = "x%.1f" % float(value)
		stats.append({"stat":key, "value":value, "base":bases[i], "text":label})
	var ability: Dictionary = {}
	if str(e.ability.get("type", "none")) != "none":
		var ability_ap := int(e.ap)
		ability = {"name":ability_name(e.ability), "description":ability_description(species, e.ability, false, ability_ap),
			"markup":ability_description(species, e.ability, true, ability_ap)}
	return {"species":species, "name":UnitView.display_name(species, e.stars), "rarity":HudStyle.rarity_tier(species),
		"rarity_color":HudStyle.rarity_color(species), "stars":e.stars, "stages":stages, "types":types,
		"hp":e.hp, "max_hp":e.max_hp, "shield":e.shield, "pp":e.pp, "max_pp":e.max_pp,
		"is_ally":e.team == 0, "alive":e.hp > 0, "stats":stats, "items":e.items.duplicate(), "ability":ability}

static func ability_name(ability: Dictionary) -> String:
	return str(ability.get("name", "")).capitalize()

# Pokemon Auto Chess draws values that scale with Ability Power in purple (#d172ff while active,
# ability-tooltip.css ".scales-ap .ability-value .active") and multiplies them by 1 + ap/100
# (descriptions.tsx). With markup=true those values are wrapped in BBCode colour tags; the plain
# text is the same sentence without tags.
const AP_COLOR_HEX := "#d172ff"

static func ap_text(value: int, markup: bool, ap: int = 0) -> String:
	var shown := roundi(float(value) * maxf(0.0, 1.0 + float(ap) / 100.0))
	return "[color=%s]%d[/color]" % [AP_COLOR_HEX, shown] if markup else "%d" % shown

static func strip_markup(value: String) -> String:
	return value.replace("[color=%s]" % AP_COLOR_HEX, "").replace("[/color]", "")

static func ability_description(_species: String, ability: Dictionary, markup: bool = false, ap: int = 0) -> String:
	var kind := str(ability.get("type", "none"))
	if kind == "none":
		return ""
	var parts := PackedStringArray()
	var power := int(ability.get("power", 20))
	var radius := int(ability.get("radius", 1))
	if ability.get("jump_to") == "farthest_enemy":
		parts.append("Leaps next to the farthest enemy first.")
	match kind:
		"single":
			parts.append("Deals %s special damage to the target." % ap_text(power, markup, ap))
		"area":
			if bool(ability.get("require_status", false)):
				parts.append("Only hits enemies that are paralysed or fatigued.")
			var origin := "caster" if ability.get("origin") == "self" else "target"
			parts.append("Deals %s special damage to all enemies within %d %s of the %s." % [ap_text(power, markup, ap), radius, "cell" if radius == 1 else "cells", origin])
		"line":
			parts.append("Deals %s special damage to every enemy in a line toward the target." % ap_text(power, markup, ap))
		"buff":
			parts.append("Gives all allies within %d cells +%d ATK for the rest of the fight." % [radius, power])
		"teleport":
			parts.append("Teleports to the safest cell that still has an enemy in range, then the next basic attack deals %s extra special damage." % ap_text(int(ability.get("next_attack_special", 0)), markup, ap))
		"noop":
			parts.append("Does nothing.")
		_:
			return ""
	var seconds := float(ability.get("status_ms", 0)) / 1000.0
	var seconds_text := str(roundi(seconds)) if is_equal_approx(seconds, roundf(seconds)) else str(seconds)
	if ability.get("status") == "paralysis":
		parts.append("Paralyses the target for %s s (halves its speed)." % seconds_text)
	elif ability.get("status") == "fatigue":
		parts.append("Fatigues all enemies for %s s (they gain half PP)." % seconds_text)
	if float(ability.get("heal_ratio", 0)) > 0:
		parts.append("Heals the caster for %d%% of the damage dealt." % roundi(float(ability.heal_ratio) * 100))
	if float(ability.get("on_kill_pp_ratio", 0)) > 0:
		parts.append("Refunds %d%% of max PP when it kills." % roundi(float(ability.on_kill_pp_ratio) * 100))
	if kind in ["single", "area", "line", "teleport"]:
		parts.append(("[color=%s]Scales with AP.[/color]" % AP_COLOR_HEX) if markup else "Scales with AP.")
	return " ".join(parts)

static func position_for(anchor_rect: Rect2, panel_size: Vector2) -> Vector2:
	var x := anchor_rect.end.x + 14
	if x + panel_size.x > 1912:
		x = maxf(8, anchor_rect.position.x - 14 - panel_size.x)
	return Vector2(x, clampf(anchor_rect.position.y - 40, 8, maxf(8, 1072 - panel_size.y)))

func show_unit(unit: UnitData, anchor_rect: Rect2) -> void:
	unit_source = unit
	entity_source = null
	target_kind = "unit"
	target_id = unit.id if unit != null else ""
	anchor = anchor_rect
	_unit_snapshot = _snapshot_unit()
	show_view(view_of_unit(unit))

func show_entity(entity: CombatEntity, anchor_rect: Rect2) -> void:
	entity_source = entity
	unit_source = null
	target_kind = "entity"
	target_id = entity.id if entity != null else ""
	anchor = anchor_rect
	show_view(view_of_entity(entity))

func show_view(data: Dictionary) -> void:
	if data.is_empty():
		close()
		return
	view = data
	_structure = []
	_rebuild()
	_update_values()
	global_position = position_for(anchor, size)
	show()

func is_open() -> bool:
	return visible

func close() -> void:
	var was_open := visible
	hide()
	target_kind = ""
	target_id = ""
	unit_source = null
	entity_source = null
	view = {}
	_structure = []
	_unit_snapshot = []
	if was_open:
		closed.emit()

func refresh() -> void:
	if not is_open():
		return
	if target_kind == "unit":
		var snapshot := _snapshot_unit()
		if snapshot == _unit_snapshot:
			return
		_unit_snapshot = snapshot
	var next := view_of_unit(unit_source) if target_kind == "unit" else view_of_entity(entity_source)
	if next.is_empty():
		close()
		return
	view = next
	if _signature() != _structure:
		_rebuild()
		# Preserve the fixed opening anchor; only clamp a changed panel size.
		global_position = position_for(anchor, size)
	_update_values()

func _snapshot_unit() -> Array:
	if unit_source == null:
		return []
	return [unit_source.id, unit_source.stars, unit_source.items.duplicate()]

func _has_pp() -> bool:
	# The passive nest does not cast, despite its nonzero PP capacity in the model.
	return int(view.max_pp) > 0 and view.species != "nest"

func _signature() -> Array:
	return [view.species, view.stars, view.stages, view.types.duplicate(), view.items.duplicate(), _has_pp(), view.ability.duplicate()]

func _label(rect: Rect2, value: String, font_size: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := HudStyle.compact_label(self, rect, value, font_size, color)
	l.horizontal_alignment = align
	return l

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	star_icons.clear()
	type_icons.clear()
	stat_cells.clear()
	stat_labels.clear()
	stat_icons.clear()
	item_rows.clear()
	pp_bar = null
	ability_footer = null
	ability_name_label = null
	ability_description_label = null
	_structure = _signature()
	close_button = HudStyle.button(self, CLOSE_RECT, "×", HudStyle.DARK, 20)
	close_button.name = "close_button"
	var compact_face := FontVariation.new()
	var source_face := HudStyle.font()
	if source_face is FontVariation:
		compact_face.base_font = source_face.base_font
		compact_face.variation_opentype = source_face.variation_opentype
	else:
		compact_face.base_font = source_face
	var excess := maxi(0, ceili(HudStyle.font().get_height(20) - CLOSE_RECT.size.y))
	compact_face.spacing_top = -ceili(excess * 0.5)
	compact_face.spacing_bottom = -floori(excess * 0.5)
	close_button.add_theme_font_override("font", compact_face)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := HudStyle.style(HudStyle.DARK, Color.BLACK, 1, 5)
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			style.set_content_margin(side, 0)
		close_button.add_theme_stylebox_override(state, style)
	close_button.size = CLOSE_RECT.size
	close_button.pressed.connect(close)
	portrait_frame = HudStyle.panel(self, PORTRAIT_FRAME, HudStyle.DARK, 4, 8)
	portrait_frame.add_theme_stylebox_override("panel", HudStyle.style(HudStyle.DARK, view.rarity_color, 4, 8))
	var path := EvolutionData.portrait_path(view.species, int(view.stars))
	if path.is_empty():
		path = EvolutionData.sprite_path(view.species, int(view.stars))
	portrait_icon = HudStyle.icon(self, PORTRAIT, path)
	name_label = _label(NAME_RECT, str(view.name), HudStyle.fit_font_size(HudStyle.font(), str(view.name), NAME_RECT.size.x, 20, 13), Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	rarity_label = _label(RARITY_RECT, str(view.rarity).to_upper(), 14, view.rarity_color, HORIZONTAL_ALIGNMENT_LEFT)
	for i in range(int(view.stages)):
		var star := HudStyle.icon(self, Rect2(STARS_RECT.position + Vector2(i * STAR_PITCH, 2), Vector2(STAR_SIZE, STAR_SIZE)), ICON_DIR + ("star.png" if i < int(view.stars) else "star_empty.png"))
		star.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		star_icons.append(star)
	var n := mini(3, view.types.size())
	for i in range(n):
		var x := WIDTH - INSET - TYPE_SIZE * n - 4 * (n - 1) + i * TYPE_PITCH
		type_icons.append(HudStyle.icon(self, Rect2(x, TYPE_Y, TYPE_SIZE, TYPE_SIZE), "res://assets/types/%s.png" % str(view.types[i])))
	var y := BAR_Y
	hp_bar = _make_bar(y, "HP")
	y += BAR_PITCH
	if _has_pp():
		pp_bar = _make_bar(y, "PP")
		y += BAR_PITCH
	y += SECTION_GAP - (BAR_PITCH - int(BAR_SIZE.y))
	for i in range(STAT_ORDER.size()):
		var key: String = STAT_ORDER[i]
		var col := i if i < 5 else i - 5
		var row := 0 if i < 5 else 1
		var tall := key == "RANGE"
		var rect := Rect2(Vector2(INSET + col * STAT_COL_PITCH, y + row * STAT_ROW_PITCH), Vector2(STAT_SIZE.x, STAT_HEIGHT if tall else STAT_SIZE.y))
		var cell := HudStyle.panel(self, rect, HudStyle.DARK, 1, 4)
		cell.name = "stat_" + key
		cell.add_theme_stylebox_override("panel", HudStyle.style(HudStyle.DARK, Color(0, 0, 0, 0.5), 1, 4))
		stat_cells[key] = cell
		var icon_rect := Rect2(14, 6, 28, 28) if tall else Rect2(3, 5, 22, 22)
		var icon := HudStyle.icon(cell, icon_rect, ICON_DIR + key + ".png")
		stat_icons[key] = icon
		var label_rect := Rect2(0, 34, 56, 34) if tall else Rect2(27, 0, 27, 32)
		var l := HudStyle.compact_label(cell, label_rect, "", 22 if tall else 15)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if tall else HORIZONTAL_ALIGNMENT_LEFT
		stat_labels[key] = l
	y += STAT_HEIGHT + SECTION_GAP
	for i in range(mini(3, view.items.size())):
		var id: String = view.items[i]
		var row := HudStyle.panel(self, Rect2(INSET, y, WIDTH - 2 * INSET, ITEM_HEIGHT), HudStyle.DARK, 1, 5)
		item_rows.append(row)
		var badge := ItemBadge.new()
		badge.icon = ItemData.icon_texture(id)
		badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		HudStyle.place(row, badge, Rect2(3, 2, 22, 22))
		var item_name := ItemData.name_of(id)
		var item_stats := ItemData.describe_stats(id)
		var l := HudStyle.compact_label(row, Rect2(30, 0, 130, 26), item_name, HudStyle.fit_font_size(HudStyle.font(), item_name, 130, 15, 10))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l = HudStyle.compact_label(row, Rect2(160, 0, 140, 26), item_stats, HudStyle.fit_font_size(HudStyle.font(), item_stats, 140, 13, 8), HudStyle.MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += ITEM_PITCH
	if not item_rows.is_empty():
		y += SECTION_GAP - (ITEM_PITCH - ITEM_HEIGHT)
	if not view.ability.is_empty():
		var description := str(view.ability.markup) if view.ability.has("markup") else str(view.ability.description)
		var lines := _wrapped_lines(strip_markup(description), 300, 15)
		var h := ceili(lines.size() * HudStyle.font().get_height(15))
		var footer_height := FOOTER_TEXT_OFFSET + h + 8
		ability_footer = HudStyle.panel(self, Rect2(0, y, WIDTH, footer_height), HudStyle.SHADOW.darkened(0.15), 0, 0)
		var footer_style := HudStyle.style(HudStyle.SHADOW.darkened(0.15), Color.BLACK, 0, 0)
		footer_style.corner_radius_bottom_left = 10
		footer_style.corner_radius_bottom_right = 10
		ability_footer.add_theme_stylebox_override("panel", footer_style)
		HudStyle.panel(self, Rect2(0, y, WIDTH, FOOTER_TITLE_HEIGHT), HudStyle.SHADOW, 0, 0)
		ability_name_label = _label(Rect2(10, y, 300, FOOTER_TITLE_HEIGHT), str(view.ability.name), 18)
		ability_description_label = _description_label(Rect2(10, y + FOOTER_TEXT_OFFSET, 300, h), description)
		y += footer_height
	size = Vector2(WIDTH, maxi(MIN_HEIGHT, y))

func _description_label(rect: Rect2, markup: String) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = false
	l.scroll_active = false
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("normal_font", HudStyle.font())
	l.add_theme_font_size_override("normal_font_size", 15)
	l.add_theme_color_override("default_color", Color.WHITE)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.28))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.add_theme_constant_override("line_separation", 0)
	l.text = markup
	HudStyle.place(self, l, rect)
	return l

func _make_bar(y: int, kind: String) -> DetailBar:
	var b := DetailBar.new()
	b.kind = kind
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self, b, Rect2(Vector2(INSET, y), BAR_SIZE))
	return b

static func _wrapped_lines(value: String, width: int, font_size: int) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in value.split(" "):
		var candidate: String = word if line.is_empty() else line + " " + word
		if not line.is_empty() and HudStyle.font().get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
			lines.append(line)
			line = word
		else:
			line = candidate
	lines.append(line)
	return lines

func _update_values() -> void:
	var title := str(view.name) + ("" if bool(view.alive) else " (KO)")
	name_label.text = title
	name_label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), title, NAME_RECT.size.x, 20, 13))
	name_label.add_theme_color_override("font_color", Color.WHITE if view.alive else HudStyle.MUTED)
	hp_bar.set_values(int(view.hp), int(view.max_hp), int(view.shield), CombatView.ALLY_HP_COLOR if view.is_ally else CombatView.ENEMY_HP_COLOR)
	if pp_bar != null:
		pp_bar.set_values(int(view.pp), int(view.max_pp), 0, CombatView.PP_COLOR)
	for stat in view.stats:
		var key: String = stat.stat
		var l: Label = stat_labels[key]
		l.text = str(stat.text)
		l.add_theme_font_size_override("font_size", 22 if key == "RANGE" else HudStyle.fit_font_size(HudStyle.font(), l.text, 27, 15, 10))
		var delta := float(stat.value) - float(stat.base)
		l.add_theme_color_override("font_color", HudStyle.POSITIVE if delta > 0 else (HudStyle.NEGATIVE if delta < 0 else Color.WHITE))
		var icon: TextureRect = stat_icons[key]
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		icon.tooltip_text = "%s (%s %s %s)" % [key, str(stat.base), "+" if delta >= 0 else "-", str(absf(delta))]
