extends RefCounted
class_name ItemEffectsData

const PATH = "res://data/item_effects.json"
const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1

const STATUSES = ["base", "base+", "full", "partial", "stats_only", "type_grant"]
const OPS = ["ability_crit", "armor_break_on_hit", "base_atk_ratio", "cast_pp", "cast_shield", "chain_lightning", "cover_ally", "crit_pp_steal", "crit_shield", "damage_reduction", "damage_stacks", "debuff_invert", "dodge", "dodge_ignore", "dot_reduction", "low_hp_protect", "low_hp_smoke", "max_hp_hit", "on_attack_pp", "on_attack_stat", "periodic_heal_area", "periodic_stat", "reflect_special", "resurrect", "retaliate_melee", "retaliation_immune", "row_max_pp_ratio", "row_shield", "row_speed", "safeguard", "self_burn", "shield_breaker", "shield_explode", "special_burn", "splash_attack", "true_part", "type_grant", "wonder_box"]

static func load_config() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if raw is Dictionary and validate(raw):
		return raw
	return {}

static func validate(config: Dictionary) -> bool:
	for key in ["version", "source", "statuses", "ops", "rng", "rules", "type_grants", "wonder_box_pool", "overlay", "not_ported", "op_category", "items"]:
		if not config.has(key):
			return false
	if not (config.version is float or config.version is int):
		return false
	if float(config.version) != 1.0:
		return false
	if not config.statuses is Array or not config.ops is Array:
		return false
	if config.statuses.size() != STATUSES.size() or config.ops.size() != OPS.size():
		return false
	for status in STATUSES:
		if status not in config.statuses:
			return false
	for op in OPS:
		if op not in config.ops:
			return false
	for key in ["rng", "rules", "type_grants", "overlay", "op_category", "items"]:
		if not config[key] is Dictionary:
			return false
	var o: Dictionary = config.overlay
	if o.size() != 13:
		return false
	for key in ["label_ms", "rise_px", "line_ms", "ring_ms", "ring_radius", "max_labels", "icon_px", "font_px", "label_offset_y", "min_label_y"]:
		var value: Variant = o.get(key)
		if not (value is int or value is float) or not is_finite(float(value)):
			return false
		if key == "label_offset_y":
			if float(value) >= 0.0:
				return false
		elif float(value) <= 0.0:
			return false
	if not o.get("colors") is Dictionary or o.colors.size() != 4:
		return false
	for category in ["offense", "defense", "support", "utility"]:
		var color: Variant = o.colors.get(category)
		if not color is String or not Color.html_is_valid(color):
			return false
	for key in ["line_ops", "ring_ops"]:
		if not o.get(key) is Array:
			return false
		for op in o[key]:
			if op not in OPS:
				return false
	for op in OPS:
		if not o.colors.has(config.op_category.get(op)):
			return false
	var ids: Array[String] = ItemData.all_ids()
	var items: Dictionary = config.items
	if ids.size() != 64 or items.size() != ids.size():
		return false
	for id in ids:
		if not items.get(id) is Dictionary:
			return false
		var d: Dictionary = items[id]
		if d.get("status") not in STATUSES or not d.get("ops") is Array:
			return false
		for key in ["summary", "label", "notes"]:
			if not d.get(key) is String:
				return false
		for op in d.ops:
			if not op is Dictionary or op.get("op") not in OPS:
				return false
	var grants: Dictionary = config.type_grants
	for id in grants:
		if not items.has(id) or not grants[id] is String or str(grants[id]).is_empty():
			return false
		var ops: Array = items[id].ops
		if ops.size() != 1 or ops[0].get("op") != "type_grant" or ops[0].get("type") != grants[id]:
			return false
	if not config.wonder_box_pool is Array:
		return false
	for id in config.wonder_box_pool:
		if not id is String or not ItemData.is_crafted(id) or id == "wonder_box" or grants.has(id):
			return false
	if not config.not_ported is Array or config.not_ported.is_empty():
		return false
	for note in config.not_ported:
		if not note is String or str(note).strip_edges().is_empty():
			return false
	return true

static func entry(config: Dictionary, id: String) -> Dictionary:
	return config.get("items", {}).get(id, {})

static func status_of(config: Dictionary, id: String) -> String:
	return str(entry(config, id).get("status", ""))

static func ops_of(config: Dictionary, id: String) -> Array:
	return entry(config, id).get("ops", []).duplicate(true)

static func label_text(config: Dictionary, id: String, amount: int) -> String:
	return str(entry(config, id).get("label", "")).replace("{amount}", str(amount))

static func grant_of(config: Dictionary, id: String) -> String:
	return str(config.get("type_grants", {}).get(id, ""))

static func compute_counts(units, synergy: Dictionary, config: Dictionary) -> Dictionary:
	return ItemCombatModel.compute_counts(units, synergy, config)

static func category_color(config: Dictionary, op: String) -> Color:
	var category: String = str(config.get("op_category", {}).get(op, ""))
	return Color(str(config.get("overlay", {}).get("colors", {}).get(category, "#ffffff")))
