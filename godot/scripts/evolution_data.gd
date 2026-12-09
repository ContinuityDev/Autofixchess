extends RefCounted
class_name EvolutionData

const PATH := "res://data/evolution.json"
const POKEMON_DIR := "res://assets/pokemon"
const PORTRAIT_DIR := "res://assets/portraits"

static var _default_config: Dictionary = {}
static var _default_loaded := false
const STAT_KEYS := ["hp", "atk", "defense", "special_defense"]

static func load_config() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if raw is Dictionary and validate(raw):
		return raw
	push_warning("Invalid evolution configuration; merging and star scaling are disabled.")
	return {}

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _integer(value: Variant, minimum: int) -> bool:
	return _number(value) and float(value) >= minimum and floorf(float(value)) == float(value)

static func _species_id(value: Variant) -> bool:
	return value is String and not value.strip_edges().is_empty() and not value.contains("#")

# Form metadata is validated by validate(), but is independent of merge rules.
# A caller can supply a rules-only configuration with a different maximum rank.
static func validate_merge_config(config: Dictionary) -> bool:
	if not _integer(config.get("copies_required"), 2) or not _integer(config.get("max_stars"), 2):
		return false
	var maximum := int(config.max_stars)
	if maximum > 3:
		return false
	var excluded: Variant = config.get("no_merge")
	var names: Variant = config.get("names")
	var stats: Variant = config.get("star_stats")
	if not excluded is Array or not names is Dictionary or not stats is Dictionary:
		return false
	for species in excluded:
		if not _species_id(species):
			return false
	for species in names:
		if not _species_id(species) or not names[species] is Array or names[species].size() != maximum:
			return false
		for label in names[species]:
			if not label is String or label.strip_edges().is_empty():
				return false
	# Empty star_stats is a supported opt-out from scaling.
	if not stats.is_empty() and not stats.has("default"):
		return false
	for species in stats:
		if not _species_id(species):
			return false
		var block: Variant = stats[species]
		if not block is Dictionary or not block.get("2") is Dictionary or not block.get("3") is Dictionary:
			return false
		for key in STAT_KEYS:
			var two: Variant = block["2"].get(key)
			var three: Variant = block["3"].get(key)
			if not _number(two) or not _number(three):
				return false
			if float(two) < 1.0 or float(three) < float(two):
				return false
	return true

static func _valid_form_list(value: Variant, maximum: int) -> bool:
	if not value is Array or value.size() != maximum:
		return false
	for id in value:
		if not _species_id(id):
			return false
	return true

static func validate(config: Dictionary) -> bool:
	if not validate_merge_config(config):
		return false
	if config.has("forms"):
		var forms: Variant = config["forms"]
		if not forms is Dictionary:
			return false
		for species in forms:
			if not _species_id(species) or not _valid_form_list(forms[species], int(config.max_stars)):
				return false
	return true

static func reset_cache() -> void:
	_default_config = {}
	_default_loaded = false

static func _form_config(config: Dictionary) -> Dictionary:
	if not config.is_empty():
		return config
	if not _default_loaded:
		_default_config = load_config()
		_default_loaded = true
	return _default_config

static func form_id(species: String, stars: int, config: Dictionary = {}) -> String:
	var base: String = species.split("#")[0]
	var resolved := _form_config(config)
	var maximum: Variant = resolved.get("max_stars", 3)
	if not _integer(maximum, 1):
		return base
	var forms: Variant = resolved.get("forms", {})
	if not forms is Dictionary:
		return base
	var chain: Variant = forms.get(base)
	if not _valid_form_list(chain, int(maximum)):
		return base
	var chosen: String = chain[clampi(stars, 1, int(maximum)) - 1]
	if ResourceLoader.exists("%s/%s.png" % [POKEMON_DIR, chosen]):
		return chosen
	return base

static func sprite_path(species: String, stars: int, config: Dictionary = {}) -> String:
	return "%s/%s.png" % [POKEMON_DIR, form_id(species, stars, config)]

static func shadow_path(species: String, stars: int, config: Dictionary = {}) -> String:
	var path := "%s/%s_shadow.png" % [POKEMON_DIR, form_id(species, stars, config)]
	if ResourceLoader.exists(path):
		return path
	path = "%s/%s_shadow.png" % [POKEMON_DIR, species.split("#")[0]]
	return path if ResourceLoader.exists(path) else ""

static func portrait_path(species: String, stars: int, config: Dictionary = {}) -> String:
	var path := "%s/%s.png" % [PORTRAIT_DIR, form_id(species, stars, config)]
	if ResourceLoader.exists(path):
		return path
	path = "%s/%s.png" % [PORTRAIT_DIR, species.split("#")[0]]
	return path if ResourceLoader.exists(path) else ""

static func anim_dir(species: String, stars: int, config: Dictionary = {}) -> String:
	var path := "%s/anim/%s" % [POKEMON_DIR, form_id(species, stars, config)]
	if FileAccess.file_exists(path + "/anim.json"):
		return path
	path = "%s/anim/%s" % [POKEMON_DIR, species.split("#")[0]]
	return path if FileAccess.file_exists(path + "/anim.json") else ""
