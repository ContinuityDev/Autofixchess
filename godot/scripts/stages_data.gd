extends RefCounted
class_name StagesData

const PATH = "res://data/stages.json"

static func load_config(path: String = PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if validate(parsed):
			return parsed
	push_warning("Missing or invalid stage configuration: " + path)
	return {}

static func _number(value: Variant, minimum: float, maximum: float = INF) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum

static func _integer(value: Variant, minimum: int, maximum: int = 2147483647) -> bool:
	return _number(value, minimum, maximum) and floor(float(value)) == float(value)

static func _stage_list(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen: Dictionary = {}
	for stage in value:
		if not _integer(stage, 0) or seen.has(int(stage)):
			return false
		seen[int(stage)] = true
	return true

static func validate(data: Variant) -> bool:
	if not data is Dictionary or not _integer(data.get("version"), 1, 1):
		return false
	var pick: Variant = data.get("pick_seconds")
	if not pick is Dictionary or not pick.has("default"):
		return false
	for key in pick:
		if not key is String:
			return false
		if key != "default" and (not key.is_valid_int() or int(key) < 0 or str(int(key)) != key):
			return false
		if not _integer(pick[key], 5, 300):
			return false
	if not _number(data.get("fight_seconds"), 0) or float(data.fight_seconds) <= 0 or roundi(float(data.fight_seconds) * 1000) != CombatData.LIMIT:
		return false
	if not _number(data.get("post_fight_return_seconds"), 0) or not _number(data.get("low_time_seconds"), 0) or not _integer(data.get("max_stage"), 1):
		return false
	for key in ["pve_stages", "carousel_stages", "portal_stages", "additional_pick_stages", "gift_shop_stages"]:
		if not _stage_list(data.get(key)):
			return false
	var ported: Variant = data.get("ported")
	if not ported is Dictionary or not _stage_list(ported.get("pve_stages")) or not _stage_list(ported.get("area_select_stages")) or not _integer(ported.get("emera_unlock_stage"), 0):
		return false
	for stage in ported.pve_stages:
		if not _contains(data.pve_stages, int(stage)):
			return false
	var timeline: Variant = data.get("timeline")
	if not timeline is Dictionary or not _integer(timeline.get("badge_count"), 1, 8):
		return false
	var lazy: Variant = data.get("lazy_team")
	if not lazy is Dictionary or not lazy.get("enabled") is bool or not _integer(lazy.get("dark_melee_range"), 1, 3):
		return false
	var rows: Variant = lazy.get("row_order")
	if not rows is Dictionary or rows.size() != 3:
		return false
	for key in ["1", "2", "3"]:
		var row: Variant = rows.get(key)
		if not _stage_list(row) or row.size() != 3:
			return false
		for y in row:
			if int(y) < 1 or int(y) > 3:
				return false
	var ready: Variant = data.get("ready_key")
	return ready is String and ready.length() == 1 and ready.unicode_at(0) >= 65 and ready.unicode_at(0) <= 90 and ready not in ["A", "E", "I"]

static func _contains(stages: Array, stage: int) -> bool:
	for n in stages:
		if int(n) == stage:
			return true
	return false

static func pick_seconds(config: Dictionary, stage: int) -> float:
	var pick: Dictionary = config.get("pick_seconds", {})
	return float(pick.get(str(stage), pick.get("default", 30))) if stage >= 0 else float(pick.get("default", 30))

static func fight_seconds(config: Dictionary) -> float:
	return float(config.get("fight_seconds", 45))

static func stage_info(config: Dictionary, stage: int) -> Dictionary:
	var ported: Dictionary = config.get("ported", {})
	var is_pve: bool = _contains(config.get("pve_stages", []), stage)
	var is_area: bool = _contains(ported.get("area_select_stages", []), stage)
	var is_emera: bool = ported.has("emera_unlock_stage") and stage == int(ported.emera_unlock_stage)
	return {"stage": stage, "pve": is_pve, "ported_pve": _contains(ported.get("pve_stages", []), stage), "area": is_area, "emera": is_emera, "kind": "pve" if is_pve else "pvp", "tag": "EMERA" if is_emera else ("AREA" if is_area else ("PVE" if is_pve else "PVP")), "duration": pick_seconds(config, stage)}

static func badges(config: Dictionary, current_stage: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var count: int = int(config.get("timeline", {}).get("badge_count", 6))
	var maximum: int = int(config.get("max_stage", 40))
	for n in range(current_stage, mini(current_stage + count, maximum + 1)):
		var info: Dictionary = stage_info(config, n)
		info.current = n == current_stage
		out.append(info)
	return out
