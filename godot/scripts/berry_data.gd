extends RefCounted
class_name BerryData

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
const PATH = "res://data/berries.json"

const TRIGGERS = ["low_hp", "burn", "poison", "paralysis", "cast", "crit_received"]
const OPS = ["heal", "stat", "shield", "cure", "immunity", "safeguard", "protect", "spike_armor", "magic_bounce", "heal_buff", "reward_gold", "reward_components"]
const STATS = ["atk", "def", "spe_def", "ap", "speed", "crit_chance", "pp"]
const STATUSES = ["burn", "poison", "paralysis", "fatigue", "wound", "armor_break", "curse"]

static func load_config() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return raw if raw is Dictionary and validate(raw) else {}

static func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value)) == float(value)

static func _closed_set(value: Variant, expected: Array) -> bool:
	if not value is Array or value.size() != expected.size():
		return false
	for key in expected:
		if key not in value:
			return false
	return true

static func _texture_path(value: Variant) -> bool:
	return value is String and not str(value).is_empty() and ResourceLoader.exists(str(value), "Texture2D")

static func validate(config: Dictionary) -> bool:
	if not _integer(config.get("version")) or int(config.version) != 1:
		return false
	for key in ["rng", "trees", "rules", "event_ops", "berries"]:
		if not config.get(key) is Dictionary:
			return false
	if not _integer(config.rng.get("seed_offset")) or not _integer(config.get("pouch_capacity")) or int(config.pouch_capacity) < 1:
		return false
	if not _closed_set(config.get("trigger_set"), TRIGGERS) or not _closed_set(config.get("op_set"), OPS) or not _closed_set(config.get("stat_set"), STATS) or not _closed_set(config.get("status_set"), STATUSES):
		return false
	var trees: Dictionary = config.trees
	var entries: Dictionary = config.berries
	if not _integer(trees.get("count")) or int(trees.count) != 3 or entries.size() != 23:
		return false
	for key in ["start_stage", "ripe_stage", "max_stage", "golden_min_grass_count", "frame_ms"]:
		if not _integer(trees.get(key)):
			return false
	if int(trees.start_stage) < 0 or int(trees.ripe_stage) < 1 or int(trees.max_stage) != 3 or int(trees.ripe_stage) > int(trees.max_stage) or int(trees.start_stage) > int(trees.max_stage) or int(trees.frame_ms) <= 0:
		return false
	if not trees.get("unlock_grass_counts") is Array or trees.unlock_grass_counts.size() != int(trees.count):
		return false
	for c in trees.unlock_grass_counts:
		if not _integer(c):
			return false
	if not trees.get("pool") is Array or trees.pool.size() != 20 or not trees.get("golden_types") is Array or trees.golden_types.size() != 3:
		return false
	var seen: Dictionary = {}
	for id in trees.pool + trees.golden_types:
		if not id is String or not entries.has(id) or seen.has(id):
			return false
		seen[id] = true
	if not trees.get("crop_frames") is Array or trees.crop_frames.size() != 2:
		return false
	for path in trees.crop_frames:
		if not _texture_path(path):
			return false
	for id in entries:
		if not entries[id] is Dictionary:
			return false
		var b: Dictionary = entries[id]
		if not b.get("name") is String or not _texture_path(b.get("icon")) or not b.get("tree_frames") is Array or b.tree_frames.size() != 6:
			return false
		for path in b.tree_frames:
			if not _texture_path(path):
				return false
		if not b.get("triggers") is Array or not b.get("ops") is Array or not b.get("label") is String or not str(b.label).contains("{amount}"):
			return false
		for trigger in b.triggers:
			if trigger not in TRIGGERS:
				return false
		for op in b.ops:
			if not op is Dictionary or op.get("op") not in OPS:
				return false
			if op.op == "stat" and op.get("stat") not in STATS:
				return false
			if op.op == "cure":
				if not op.get("statuses") is Array:
					return false
				for status in op.statuses:
					if status not in STATUSES:
						return false
			if op.op == "immunity" and op.get("status") not in STATUSES:
				return false
	if not config.rules.has("low_hp_ratio") or not (config.rules.low_hp_ratio is float or config.rules.low_hp_ratio is int):
		return false
	if not config.get("line_ops") is Array:
		return false
	for op in ["berry_eat", "spike_armor", "magic_bounce"]:
		if config.event_ops.get(op) not in ["offense", "defense", "support", "utility"]:
			return false
	for op in config.line_ops:
		if not config.event_ops.has(op):
			return false
	return true

static func entry(config: Dictionary, id: String) -> Dictionary:
	return config.get("berries", {}).get(id, {})

static func name_of(config: Dictionary, id: String) -> String:
	return str(entry(config, id).get("name", ""))

static func icon_path(config: Dictionary, id: String) -> String:
	return str(entry(config, id).get("icon", ""))

static func tree_frame_path(config: Dictionary, id: String, stage: int, frame: int) -> String:
	var f: int = posmod(frame, 2)
	if stage == 0:
		var crops: Array = config.get("trees", {}).get("crop_frames", [])
		return str(crops[f]) if crops.size() > f else ""
	var frames: Array = entry(config, id).get("tree_frames", [])
	var index: int = 2 * (stage - 1) + f
	return str(frames[index]) if index >= 0 and index < frames.size() else ""

static func overlay_config(item_config: Dictionary, berry_config: Dictionary) -> Dictionary:
	var out: Dictionary = item_config.duplicate(true)
	for id in berry_config.berries:
		out.items[id] = {"label": str(berry_config.berries[id].label), "status": "berry", "ops": []}
	for op in berry_config.event_ops:
		out.op_category[op] = str(berry_config.event_ops[op])
	for op in berry_config.line_ops:
		if op not in out.overlay.line_ops:
			out.overlay.line_ops.append(op)
	return out
