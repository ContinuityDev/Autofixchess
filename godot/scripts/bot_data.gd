extends RefCounted
class_name BotData

static func integer(value: Variant, low: int, high: int = 2147483647) -> bool:
	return (value is int or value is float) and float(value) == floor(float(value)) and float(value) >= low and float(value) <= high

static func avatar_valid(value: Variant) -> bool:
	return value is String and not value.is_empty() and FileAccess.file_exists("res://assets/pokemon/%s.png" % value)

static func board_valid(board: Variant, stats: Dictionary, no_merge: Array, species_key: String, stars_required: bool) -> bool:
	if not board is Array:
		return false
	var cells: Dictionary = {}
	for u in board:
		if not u is Dictionary:
			return false
		var species: String = str(u.get(species_key, ""))
		if not stats.has(species) or not bool(stats[species].get("enabled", true)):
			return false
		if not integer(u.get("x"), 0, 7) or not integer(u.get("y"), 1, 3):
			return false
		var stars: Variant = u.get("stars", null if stars_required else 1)
		if not integer(stars, 1, 3) or (int(stars) > 1 and species in no_merge):
			return false
		var cell: Vector2i = Vector2i(int(u.x), int(u.y))
		if cells.has(cell):
			return false
		cells[cell] = true
	return true

static func validate(data: Variant) -> bool:
	if not data is Dictionary or data.get("format") != "pac_bot_steps_v1" or not data.get("bots") is Array or data.bots.is_empty():
		return false
	var stats: Dictionary = CombatData.load_stats()
	var evolution: Dictionary = EvolutionData.load_config()
	var ids: Dictionary = {}
	var names: Dictionary = {}
	for b in data.bots:
		if not b is Dictionary:
			return false
		var id: String = str(b.get("id", ""))
		var name: String = str(b.get("name", ""))
		if not b.get("id") is String or not b.get("name") is String or id.is_empty() or id == "self" or ids.has(id) or name.is_empty() or names.has(name):
			return false
		if not avatar_valid(b.get("avatar")) or not integer(b.get("elo"), 0) or not b.get("steps") is Array or b.steps.is_empty():
			return false
		ids[id] = true
		names[name] = true
		for step in b.steps:
			if not step is Dictionary or not integer(step.get("roundsRequired"), 1) or not board_valid(step.get("board"), stats, evolution.get("no_merge", []), "name", true):
				return false
	return true

static func load_bots(path: String = "res://data/bots.json") -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if validate(data) else {}
