extends RefCounted
class_name BotEditorSaveCompat

# Immutable D6 compatibility validator for saved lobbies containing D8 bots.
static func _int(v: Variant, low: int, high: int) -> bool:
	if not (v is int or v is float):
		return false
	var f: float = float(v)
	return is_finite(f) and floorf(f) == f and f >= low and f <= high

static func validate(data: Variant) -> bool:
	if not data is Dictionary or data.get("format") != BotsV2Data.FORMAT or not _int(data.get("version"), 1, 1) or not data.get("bots") is Array:
		return false
	var roster: Dictionary = RosterData.load_config()
	RosterWave3Data.merge_into(RosterWave3Data.load_config(), roster)
	var unique: Dictionary = UniqueData.load_config()
	var stats: Dictionary = BotsV2Data.all_stats(roster, unique)
	var no_merge: Array = BotsV2Data.no_merge_species(EvolutionData.load_config(), unique)
	var items: Dictionary = ItemData.load_config().get("items", {})
	var berries: Dictionary = BerryData.load_config().get("berries", {})
	var builtin: Array = []
	var ids: Dictionary = {}
	var names: Dictionary = {}
	var custom_count: int = 0
	for b in data.bots:
		if not b is Dictionary or not b.get("id") is String or not b.get("name") is String:
			return false
		if str(b.id).is_empty() or b.id == "self" or str(b.name).is_empty() or ids.has(b.id) or names.has(b.name):
			return false
		ids[b.id] = true
		names[b.name] = true
		if not b.has("custom"):
			builtin.append(b)
			continue
		custom_count += 1
		if not b.custom is bool or not bool(b.custom) or not str(b.id).begins_with("custom_"):
			return false
		if not BotData.avatar_valid(b.get("avatar")) or not _int(b.get("elo"), 500, 1600):
			return false
		if not b.get("author") is String or not b.get("steps") is Array or b.steps.is_empty() or b.steps.size() > 31:
			return false
		for step in b.steps:
			if not step is Dictionary or not _int(step.get("roundsRequired"), 1, 30) or not step.get("board") is Array or step.board.size() > 9:
				return false
			var cells: Dictionary = {}
			for u in step.board:
				if not u is Dictionary or not u.get("name") is String or not stats.has(u.name) or not bool(stats[u.name].get("enabled", true)):
					return false
				if not _int(u.get("x"), 0, 7) or not _int(u.get("y"), 1, 3) or not _int(u.get("stars"), 1, 3):
					return false
				if int(u.stars) > 1 and no_merge.has(u.name):
					return false
				var cell: String = "%d,%d" % [int(u.x), int(u.y)]
				if cells.has(cell):
					return false
				cells[cell] = true
				if not u.get("items") is Array or u.items.size() > 3:
					return false
				var seen: Array = []
				for it in u.items:
					if not it is String or not items.has(it) or seen.has(it):
						return false
					seen.append(it)
				if u.has("berry") and (not u.berry is String or not berries.has(u.berry)):
					return false
	if custom_count == 0:
		return false
	if not builtin.is_empty():
		var rest: Dictionary = data.duplicate(false)
		rest["bots"] = builtin
		return BotsV2Data.validate(rest)
	return true
