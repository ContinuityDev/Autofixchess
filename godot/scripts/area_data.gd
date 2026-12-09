extends RefCounted
class_name AreaData

const PATH := "res://data/areas.json"

static func load_config() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if raw is Dictionary and validate(raw):
		return raw
	push_warning("Invalid area configuration; area selection is disabled.")
	return {}

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _integer(value: Variant, minimum: int) -> bool:
	return _number(value) and float(value) >= minimum and floorf(float(value)) == float(value)

static func _rounds(value: Variant) -> bool:
	if not value is Array:
		return false
	for number in value:
		if not _integer(number, 1):
			return false
	return true

static func _nonempty_string(value: Variant) -> bool:
	return value is String and not value.strip_edges().is_empty()

static func validate(data: Dictionary) -> bool:
	if not data.get("enabled") is bool or not _integer(data.get("seed"), 0):
		return false
	if not _rounds(data.get("selection_rounds")):
		return false
	if not _integer(data.get("offers_per_selection"), 1):
		return false
	var symbols: Variant = data.get("symbols_per_card")
	if not symbols is Array or symbols.size() != 2:
		return false
	if not _integer(symbols[0], 1) or not _integer(symbols[1], int(symbols[0])):
		return false
	if not _number(data.get("auto_pick_seconds")) or float(data.auto_pick_seconds) < 0.0:
		return false
	var bonus: Variant = data.get("regional_bonus")
	if not bonus is Dictionary or not _number(bonus.get("copy_multiplier")) or float(bonus.copy_multiplier) < 1.0:
		return false
	var starters: Variant = data.get("starters")
	if not starters is Dictionary or not _rounds(starters.get("rounds")) or not _integer(starters.get("count"), 1):
		return false
	if not starters.get("take_from_pool") is bool or not starters.get("candidates") is Array:
		return false
	var candidates := {}
	for id in starters.candidates:
		if not _nonempty_string(id) or candidates.has(id) or not ResourceLoader.exists("res://assets/pokemon/%s.png" % id, "Texture2D"):
			return false
		candidates[id] = true
	if candidates.size() < int(starters.count):
		return false
	var areas: Variant = data.get("areas")
	if not areas is Array or areas.is_empty() or areas.size() < int(data.offers_per_selection):
		return false
	var seen := {}
	for entry in areas:
		if not entry is Dictionary:
			return false
		if not _nonempty_string(entry.get("id")) or seen.has(entry.id) or not _nonempty_string(entry.get("name")):
			return false
		seen[entry.id] = true
		for key in ["background", "preview"]:
			if not _nonempty_string(entry.get(key)) or not ResourceLoader.exists(entry[key], "Texture2D"):
				return false
		if not entry.get("synergies") is Array or entry.synergies.size() != 3:
			return false
		var unique := {}
		for type in entry.synergies:
			if not _nonempty_string(type) or unique.has(type) or not ResourceLoader.exists("res://assets/types/%s.png" % type, "Texture2D"):
				return false
			unique[type] = true
		if entry.has("tint") and (not entry.tint is String or not Color.html_is_valid(entry.tint)):
			return false
	return true
