extends RefCounted
class_name OfflineMenuData

const PATH: String = "res://data/offline_menu/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const VIEW_MAIN: int = 0
const VIEW_NEW_GAME: int = 1
const VIEW_SETTINGS: int = 2
const MAX_SEED: int = 2147483647
const PREF_KEYS: Array[String] = ["enemy_synergies", "dps_auto_open", "phase_timers"]

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return {}
	var cfg: Dictionary = parser.data
	return cfg if validate(cfg) else {}

static func _integer_at_least(v: Variant, low: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and floorf(float(v)) == float(v) and float(v) >= float(low) and float(v) <= float(MAX_SEED)

static func validate(cfg: Dictionary) -> bool:
	if not _integer_at_least(cfg.get("version"), 1) or not _integer_at_least(cfg.get("bot_count"), 1):
		return false
	if not cfg.get("enabled") is bool:
		return false
	for key in ["title", "subtitle", "background", "settings_path", "default_difficulty"]:
		if not cfg.get(key) is String or str(cfg[key]).strip_edges().is_empty():
			return false
	if str(cfg.background).to_lower().contains("town"):
		return false
	var defaults: Variant = cfg.get("defaults")
	if not defaults is Dictionary:
		return false
	for key in PREF_KEYS:
		if not defaults.get(key) is bool:
			return false
	var difficulties: Variant = cfg.get("difficulties")
	if not difficulties is Array or difficulties.size() != 4:
		return false
	var seen: Dictionary = {}
	for entry in difficulties:
		if not entry is Dictionary:
			return false
		for key in ["id", "label", "description"]:
			if not entry.get(key) is String or str(entry[key]).strip_edges().is_empty():
				return false
		if seen.has(entry.id):
			return false
		seen[entry.id] = true
		if not _integer_at_least(entry.get("min_elo"), 0) or not _integer_at_least(entry.get("max_elo"), 0) or int(entry.min_elo) > int(entry.max_elo):
			return false
	return seen.has(cfg.default_difficulty)

static func difficulty_info(cfg: Dictionary, diff_id: String) -> Dictionary:
	var difficulties: Variant = cfg.get("difficulties", [])
	if difficulties is Array:
		for entry in difficulties:
			if entry is Dictionary and str(entry.get("id", "")) == diff_id:
				return entry
	return {}

static func parse_seed(raw: String, fallback_seed: int = 1) -> int:
	var value: String = raw.strip_edges()
	if value.is_empty():
		return maxi(1, fallback_seed)
	if value.is_valid_int():
		# Accumulate only up to MAX_SEED, avoiding overflow on long decimal
		# strings and on INT64_MIN (where absi would overflow).
		var negative: bool = value.begins_with("-")
		var first: int = 1 if negative or value.begins_with("+") else 0
		var magnitude: int = 0
		for i in range(first, value.length()):
			magnitude = mini(MAX_SEED, magnitude * 10 + value.unicode_at(i) - 48)
		if negative or magnitude == 0:
			return mini(MAX_SEED, magnitude + 1)
		return maxi(1, magnitude)
	var h: int = 2166136261
	for i in range(value.length()):
		h = int((h ^ value.unicode_at(i)) * 16777619) & 0x7fffffff
	return maxi(1, h)

static func _elo_less(a: Dictionary, b: Dictionary) -> bool:
	var ea: int = int(a.get("elo", 0))
	var eb: int = int(b.get("elo", 0))
	return str(a.get("id", "")) < str(b.get("id", "")) if ea == eb else ea < eb

static func select_bots(bots_data: Dictionary, cfg: Dictionary, diff_id: String, seed: int, count: int = 7) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if count <= 0:
		return result
	var info: Dictionary = difficulty_info(cfg, diff_id)
	if info.is_empty():
		info = difficulty_info(cfg, str(cfg.get("default_difficulty", "")))
	if info.is_empty():
		return result
	var low: int = int(info.min_elo)
	var high: int = int(info.max_elo)
	var midpoint: float = (float(low) + float(high)) * 0.5
	var in_band: Array[Dictionary] = []
	var out_band: Array[Dictionary] = []
	var source: Variant = bots_data.get("bots", [])
	if not source is Array:
		return result
	var seen: Dictionary = {}
	for raw in source:
		if not raw is Dictionary or not raw.get("id") is String:
			continue
		var id: String = str(raw.id)
		var elo: Variant = raw.get("elo")
		if id.is_empty() or seen.has(id) or not (elo is int or elo is float):
			continue
		seen[id] = true
		if int(elo) >= low and int(elo) <= high:
			in_band.append(raw)
		else:
			out_band.append(raw)
	in_band.sort_custom(_elo_less)
	out_band.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = absf(float(a.elo) - midpoint)
		var db: float = absf(float(b.elo) - midpoint)
		return str(a.id) < str(b.id) if da == db else da < db
	)
	for entry in out_band:
		if in_band.size() >= count:
			break
		in_band.append(entry)
	var indices: Array[int] = []
	for i in range(in_band.size()):
		indices.append(i)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = maxi(1, seed)
	for i in range(indices.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = indices[i]
		indices[i] = indices[j]
		indices[j] = tmp
	for i in range(mini(count, indices.size())):
		var entry: Dictionary = in_band[indices[i]]
		result.append(entry.duplicate(true))
	result.sort_custom(_elo_less)
	return result

static func bot_portrait_path(avatar: String, evo_cfg: Dictionary) -> String:
	var path: String = RosterWave3Data.portrait_path_for(avatar, 1, evo_cfg)
	if not path.is_empty() and FileAccess.file_exists(path):
		return path
	path = "res://assets/portraits/%s.png" % avatar
	if FileAccess.file_exists(path):
		return path
	return "res://assets/portraits/pikachu.png"
