extends RefCounted
class_name CarouselData

const PATH = "res://data/carousel.json"
const POOL_NAMES = ["components", "fossil_extra", "crafted", "crafted_no_stones", "stones"]
const RULES = {"turn_order":"life_asc_level_asc_index_desc", "flat_release_order":"player_first_then_turn_order", "bots_receive_items":false, "player_timeout":"random_remaining", "bot_pick":"random_remaining", "player_item_goes_to":"inventory_give_back"}

static func _number(v: Variant, low: float, high: float = INF) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) >= low and float(v) <= high

static func _whole(v: Variant, low: int, high: int = 2147483647) -> bool:
	return _number(v, low, high) and floor(float(v)) == float(v)

static func validate(data: Variant) -> bool:
	if not data is Dictionary or not _whole(data.get("version"), 1, 1):
		return false
	var stages: Variant = data.get("stages")
	if not stages is Array or stages.is_empty():
		return false
	var previous: int = 0
	for s in stages:
		if not _whole(s, previous + 1):
			return false
		previous = int(s)
	var t: Variant = data.get("timing")
	var r: Variant = data.get("ring")
	var v: Variant = data.get("items")
	var pools: Variant = data.get("pools")
	var rules: Variant = data.get("rules")
	if not t is Dictionary or not r is Dictionary or not v is Dictionary or not pools is Dictionary or not rules is Dictionary:
		return false
	if not _whole(t.get("base_seconds"),1,120) or not _whole(t.get("per_alive_seconds"),0,10) or not t.get("flat_first_stage") is bool or not _number(t.get("bot_step_seconds"),0,5) or float(t.bot_step_seconds) <= 0 or not _number(t.get("result_seconds"),0,10) or not _whole(t.get("low_seconds"),0,30):
		return false
	if not _number(r.get("rotation_rad_per_second"),0) or float(r.rotation_rad_per_second) <= 0 or not _whole(r.get("direction"),-1,1) or int(r.direction) == 0:
		return false
	for key in ["min_count","max_count","crafted_from_stage","components_max_copies","crafted_max_copies","max_attempts"]:
		if not _whole(v.get(key),1):
			return false
	if int(v.min_count) > int(v.max_count) or not _whole(v.get("alive_offset"),0,8) or not _whole(v.get("crafted_extra"),0,3) or not _whole(v.get("max_stones"),0) or not _number(v.get("fossil_chance"),0,1):
		return false
	if pools.size() != POOL_NAMES.size():
		return false
	for key in POOL_NAMES:
		var ids: Variant = pools.get(key)
		if not ids is Array or ids.is_empty():
			return false
		var seen: Dictionary = {}
		for id in ids:
			if not id is String or not ItemData.has_item(id) or seen.has(id):
				return false
			seen[id] = true
			if key in ["components","fossil_extra"]:
				if not ItemData.is_component(id) or id == "silk_scarf":
					return false
				if key == "components" and id == "fossil_stone":
					return false
			elif not ItemData.is_crafted(id) or "silk_scarf" in ItemData.recipe_of(id):
				return false
	if pools.fossil_extra != ["fossil_stone"]:
		return false
	for id in pools.stones:
		if id not in pools.crafted or id in pools.crafted_no_stones:
			return false
	for id in pools.crafted_no_stones:
		if id not in pools.crafted:
			return false
	if pools.crafted.size() != pools.stones.size() + pools.crafted_no_stones.size():
		return false
	if not _whole(rules.get("flat_release_below_stage"),0):
		return false
	for key in RULES:
		if not rules.has(key) or rules[key] != RULES[key] or (RULES[key] is bool and not rules[key] is bool):
			return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if validate(parsed):
			return parsed
	push_warning("Missing or invalid carousel configuration: " + path)
	return {}

static func stage_ids(config: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for s in config.get("stages", []):
		out.append(int(s))
	return out

static func is_carousel_stage(config: Dictionary, stage: int) -> bool:
	return stage in stage_ids(config)

static func is_crafted_stage(config: Dictionary, stage: int) -> bool:
	return not config.is_empty() and stage >= int(config.items.crafted_from_stage)

static func item_count(config: Dictionary, stage: int, alive: int) -> int:
	if config.is_empty():
		return 0
	var v: Dictionary = config.items
	return clampi(alive + int(v.alive_offset), int(v.min_count), int(v.max_count)) + (int(v.crafted_extra) if is_crafted_stage(config,stage) else 0)

static func duration(config: Dictionary, stage: int, alive: int) -> float:
	if config.is_empty():
		return 0.0
	var t: Dictionary = config.timing
	return float(t.base_seconds) + (0.0 if bool(t.flat_first_stage) and stage == int(config.stages[0]) else float(t.per_alive_seconds) * alive)

static func pool(config: Dictionary, pool_name: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(config.get("pools", {}).get(pool_name, []))
	return out

static func max_ring_items(config: Dictionary) -> int:
	if config.is_empty():
		return 0
	return int(config.items.max_count) + maxi(int(config.items.crafted_extra),1)
