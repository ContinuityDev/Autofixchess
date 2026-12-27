extends RefCounted
class_name BotEditorData
const PATH: String = "res://data/bot_editor/config.json"
const FORMAT: String = "pac_custom_bot_v1"
const LIBRARY_FORMAT: String = "pac_custom_bot_library_v1"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const MAX_JSON: int = 2097152
static var _catalog: Dictionary = {}
static var _builtin_data: Dictionary = {}

static func is_int(v: Variant, low: int, high: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and floorf(float(v)) == float(v) and float(v) >= low and float(v) <= high

static func parse_json(text: String) -> Variant:
	if text.to_utf8_buffer().size() > MAX_JSON:
		return null
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK:
		return null
	return parser.data

static func valid_user_path(path: Variant) -> bool:
	if not path is String or not path.begins_with("user://") or not path.ends_with(".json") or path.contains("\\") or path.substr(7).contains(":"):
		return false
	for part in path.substr(7).split("/"):
		if part.is_empty() or part == "." or part == "..":
			return false
		for i in range(part.length()):
			if part.unicode_at(i) < 32:
				return false
	return true

static func valid_text(value: Variant) -> bool:
	if not value is String or value.strip_edges().is_empty() or value.length() > 32:
		return false
	for i in range(value.length()):
		var cp: int = value.unicode_at(i)
		if cp < 32 or (cp >= 127 and cp <= 159):
			return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_JSON:
		return {}
	var raw: Variant = parse_json(file.get_as_text())
	file.close()
	return raw if validate_config(raw) else {}

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not is_int(c.get("schema_version"), 1, 1):
		return false
	for key in ["title", "subtitle"]:
		if not c.get(key) is String or str(c[key]).strip_edges().is_empty():
			return false
	if c.get("background") != "res://assets/backgrounds/crystal_cave1.png" or not valid_user_path(c.get("storage_path")):
		return false
	if not valid_text(c.get("default_author")) or not c.get("default_avatar") is String or not catalog().species.has(c.default_avatar):
		return false
	var limits: Dictionary = {"min_elo":500,"max_elo":1600,"max_steps":31,"max_rounds":30,"max_team":9,"max_items":3,"max_bots":50}
	for key in limits:
		if not is_int(c.get(key), int(limits[key]), int(limits[key])):
			return false
	return is_int(c.get("default_elo"), 500, 1600)

static func catalog() -> Dictionary:
	if not _catalog.is_empty():
		return _catalog
	var roster: Dictionary = RosterData.load_config(2)
	RosterWave3Data.merge_into(RosterWave3Data.load_config(), roster)
	var unique: Dictionary = UniqueData.load_config()
	var evolution: Dictionary = EvolutionData.load_config()
	RosterData.inject_evolution(roster, evolution)
	var syn: Dictionary = SynergyModel.load_config()
	RosterData.inject_types(roster, syn)
	UniqueData.inject_types(unique, syn)
	SynergyEffectsData.inject_synergy_config(SynergyEffectsData.load_config(), syn)
	SynergyS3Data.inject_synergy_config(SynergyS3Data.load_config(), syn)
	SynergyS4Data.inject_synergy_config(SynergyS4Data.load_config(), syn)
	var stats: Dictionary = BotsV2Data.all_stats(roster, unique)
	var groups: Dictionary = {}
	var names: Dictionary = {}
	var species: Dictionary = {}
	for id in stats:
		if id in ["egg", "nest"] or not bool(stats[id].get("enabled", true)):
			continue
		species[id] = stats[id]
		var g: String = "Base"
		if roster.species.has(id):
			g = "Wave %d" % int(roster.species[id].wave)
		elif unique.species.has(id):
			g = "Unique"
			names[id] = str(unique.species[id].name)
		groups[id] = g
	var ids: Array = species.keys()
	ids.sort()
	var item_ids: Array[String] = ItemData.all_ids()
	item_ids.sort()
	_catalog = {"species":species,"species_ids":ids,"groups":groups,"unique_names":names,"evolution":evolution,"no_merge":BotsV2Data.no_merge_species(evolution, unique),"item_ids":item_ids,"berries":BerryData.load_config().get("berries",{}),"synergy":syn,"effects":ItemEffectsData.load_config()}
	return _catalog

static func portrait_path(species: String, stars: int = 1) -> String:
	if not catalog().species.has(species):
		return ""
	return RosterWave3Data.portrait_path_for(species, clampi(stars,1,max_stars(species)),catalog().evolution)

static func display_name(species: String, stars: int = 1) -> String:
	if catalog().unique_names.has(species):
		return str(catalog().unique_names[species])
	return DpsMeterData.display_name_for(species, stars, catalog().evolution)

static func max_stars(species: String) -> int:
	if not catalog().species.has(species):
		return 0
	return 1 if species in catalog().no_merge else 3

static func custom_id_valid(id: Variant) -> bool:
	if not id is String or not id.begins_with("custom_") or id.length() < 8 or id.length() > 40:
		return false
	for i in range(7,id.length()):
		var cp: int = id.unicode_at(i)
		if not ((cp >= 97 and cp <= 122) or (cp >= 48 and cp <= 57) or cp == 95):
			return false
	return true

static func validate_bot(b: Variant) -> Array:
	var errors: Array = []
	if not b is Dictionary:
		return ["Bot must be an object."]
	if not custom_id_valid(b.get("id")):
		errors.append("Invalid custom bot id.")
	for key in ["name","author"]:
		if not valid_text(b.get(key)):
			errors.append("Invalid " + key + " (1–32 characters).")
	var cat: Dictionary = catalog()
	if not b.get("avatar") is String or not cat.species.has(b.avatar):
		errors.append("Unknown avatar.")
	if not is_int(b.get("elo"),500,1600):
		errors.append("Elo must be an integer from 500 to 1600.")
	if not b.get("steps") is Array or b.steps.is_empty() or b.steps.size() > 31:
		errors.append("Expected 1–31 steps.")
		return errors
	var has_team: bool = false
	for i in range(b.steps.size()):
		var step: Variant = b.steps[i]
		var prefix: String = "Step %d: " % (i+1)
		if not step is Dictionary:
			errors.append(prefix + "Expected an object.")
			continue
		if not is_int(step.get("roundsRequired"),1,1 if i == 0 else 30):
			errors.append(prefix + "Invalid rounds.")
		if step.has("index") and not is_int(step.index,i,i):
			errors.append(prefix + "Invalid index.")
		if not step.get("board") is Array or step.board.size() > 32:
			errors.append(prefix + "Invalid board.")
			continue
		var cells: Dictionary = {}
		var active: int = 0
		for u in step.board:
			if not u is Dictionary:
				errors.append(prefix + "Invalid unit.")
				continue
			var sid: Variant = u.get("name")
			if not sid is String or not cat.species.has(sid):
				errors.append(prefix + "Unknown species.")
			elif not is_int(u.get("stars"),1,max_stars(sid)):
				errors.append(prefix + "Invalid stars for " + sid + ".")
			if u.has("species") and u.species != sid:
				errors.append(prefix + "Conflicting species.")
			if not is_int(u.get("x"),0,7) or not is_int(u.get("y"),0,3):
				errors.append(prefix + "Invalid cell.")
			else:
				var cell: Vector2i = Vector2i(int(u.x),int(u.y))
				if cells.has(cell):
					errors.append(prefix + "Duplicate cell.")
				cells[cell] = true
				if cell.y > 0:
					active += 1
			if not u.get("items") is Array or u.items.size() > 3:
				errors.append(prefix + "Expected at most three items.")
			else:
				var seen: Array = []
				for item in u.items:
					if not item is String or not item in cat.item_ids or item in seen:
						errors.append(prefix + "Unknown or duplicate item.")
					seen.append(item)
			if u.has("berry") and (not u.berry is String or not cat.berries.has(u.berry)):
				errors.append(prefix + "Unknown berry.")
		if active > 9:
			errors.append(prefix + "Maximum nine active units.")
		has_team = has_team or active > 0
	if not has_team:
		errors.append("Put at least one Pokémon on an active row.")
	return errors

# Normalize the accepted import aliases before validating, never coerce bad numbers.
static func normalize(b: Dictionary) -> Dictionary:
	var source: Dictionary = b.duplicate(true)
	if not source.has("author"):
		source.author = "Local Player"
	if source.get("steps") is Array:
		for step in source.steps:
			if not step is Dictionary or not step.get("board") is Array:
				continue
			for u in step.board:
				if not u is Dictionary:
					continue
				if not u.has("name") and u.has("species"):
					u.name = u.species
				if not u.has("items"):
					u.items = []
	if not validate_bot(source).is_empty():
		return {}
	var steps: Array = []
	for step in source.steps:
		var board: Array = []
		for u in step.board:
			var unit: Dictionary = {"name":str(u.name),"stars":int(u.stars),"x":int(u.x),"y":int(u.y),"items":u.items.duplicate()}
			if u.has("berry"):
				unit["berry"] = str(u.berry)
			board.append(unit)
		steps.append({"roundsRequired":int(step.roundsRequired),"board":board})
	return {"id":str(source.id),"name":str(source.name).strip_edges(),"author":str(source.author).strip_edges(),"avatar":str(source.avatar),"elo":int(source.elo),"steps":steps}

static func new_bot(id: String, c: Dictionary = {}) -> Dictionary:
	return {"id":id,"name":"New Bot","author":str(c.get("default_author","Local Player")),"avatar":str(c.get("default_avatar","pikachu")),"elo":int(c.get("default_elo",1000)),"steps":[{"roundsRequired":1,"board":[]}]}

static func builtin_bots() -> Array:
	if _builtin_data.is_empty():
		_builtin_data = BotsV2Data.load_bots()
	return _builtin_data.get("bots",[]).duplicate(true)

static func to_lobby_bot(b: Dictionary) -> Dictionary:
	var copy: Dictionary = normalize(b)
	copy["custom"] = true
	for step in copy.steps:
		var active: Array = []
		for u in step.board:
			if int(u.y) > 0:
				active.append(u)
		step.board = active
	return copy

static func synergies(board: Array) -> Array:
	var cat: Dictionary = catalog()
	var units: Array = []
	for i in range(board.size()):
		var u: Dictionary = board[i]
		if int(u.y) <= 0:
			continue
		var unit: UnitData = UnitData.new("%s#%d" % [u.name,i], display_name(str(u.name),int(u.stars)), "Common", int(u.stars),int(u.x),int(u.y))
		unit.items.assign(u.items)
		units.append(unit)
	var counts: Dictionary = SynergyCounts.compute_counts(units,cat.synergy,cat.effects)
	var out: Array = []
	for entry in SynergyModel.sorted_entries(counts,cat.synergy):
		if int(entry.tier) > 0:
			out.append(entry)
	return out

static func write_json(path: String, value: Dictionary) -> bool:
	if not valid_user_path(path):
		return false
	var absolute: String = ProjectSettings.globalize_path(path)
	if DirAccess.dir_exists_absolute(absolute):
		return false
	var raw: String = JSON.stringify(value)
	if raw.to_utf8_buffer().size() > MAX_JSON:
		return false
	if not DirAccess.dir_exists_absolute(absolute.get_base_dir()) and DirAccess.make_dir_recursive_absolute(absolute.get_base_dir()) != OK:
		return false
	var temp: String = absolute + ".tmp"
	var file: FileAccess = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(raw)
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	if ok:
		ok = DirAccess.rename_absolute(temp,absolute) == OK
	if not ok and FileAccess.file_exists(temp):
		DirAccess.remove_absolute(temp)
	return ok
