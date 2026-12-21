extends RefCounted
class_name DpsMeterData

const PATH: String = "res://data/dps_meter/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const TAB_DAMAGE: int = 0
const TAB_HEAL: int = 1
const TAB_LOG: int = 2
const COLOR_KEYS: Array[String] = ["physical", "special", "true_damage", "heal", "shield",
	"log_damage", "log_cast", "log_death", "log_heal", "log_shield", "log_synergy", "log_item"]

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return {}
	var cfg: Dictionary = parser.data
	return cfg if validate(cfg) else {}

static func _positive_count(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) >= 1.0 and floorf(float(v)) == float(v)

static func validate(cfg: Dictionary) -> bool:
	var version: Variant = cfg.get("version")
	if not (version is int or version is float) or float(version) != 1.0:
		return false
	if not cfg.get("enabled") is bool:
		return false
	for key in ["max_rows_ally", "max_rows_enemy", "max_log_entries"]:
		if not _positive_count(cfg.get(key)):
			return false
	var tabs: Variant = cfg.get("tabs")
	if not tabs is Array or tabs.size() != 3:
		return false
	var ids: Array[String] = ["damage", "heal", "log"]
	for i in range(ids.size()):
		var tab: Variant = tabs[i]
		if not tab is Dictionary or tab.get("id") != ids[i]:
			return false
		for key in ["label", "subtitle", "icon"]:
			if not tab.get(key) is String or str(tab[key]).is_empty():
				return false
	var colors: Variant = cfg.get("colors")
	if not colors is Dictionary:
		return false
	for key in COLOR_KEYS:
		var value: Variant = colors.get(key)
		if not value is String or not Color.html_is_valid(value):
			return false
	return true

static func color_for(cfg: Dictionary, key: String) -> Color:
	var colors: Variant = cfg.get("colors", {})
	if colors is Dictionary:
		var value: Variant = colors.get(key)
		if value is String and Color.html_is_valid(value):
			return Color(value)
	return Color.WHITE

static func portrait_path_for(species: String, stars: int, evo_cfg: Dictionary) -> String:
	return RosterWave3Data.portrait_path_for(species, stars, evo_cfg)

static func display_name_for(species: String, stars: int, evo_cfg: Dictionary) -> String:
	var base: String = species.split("#")[0]
	var names: Variant = evo_cfg.get("names", {})
	if names is Dictionary:
		var chain: Variant = names.get(base, [])
		if chain is Array and stars >= 1 and stars <= chain.size():
			return str(chain[stars - 1])
	return base.capitalize()

static func format_time_ms(t_ms: int) -> String:
	var clamped: int = maxi(0, t_ms)
	@warning_ignore("integer_division")
	return "%d.%ds" % [clamped / 1000, (clamped % 1000) / 100]
