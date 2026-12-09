extends RefCounted
class_name EvolutionData

const PATH := "res://data/evolution.json"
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

static func validate(config: Dictionary) -> bool:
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
