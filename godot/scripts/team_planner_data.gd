extends RefCounted
class_name TeamPlannerData
const PATH: String = "res://data/team_planner/config.json"
const PLAN_FORMAT: String = "pac_team_plan_v1"
const LIBRARY_FORMAT: String = "pac_team_plan_library_v1"
const TIER_FORMAT: String = "pac_team_tiers_v1"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const MAX_JSON: int = 2097152
const TIERS: Array[String] = ["S", "A", "B", "C", "D"]
const POOLS: Array[String] = ["All", "Base", "Wave 1", "Wave 2", "Wave 3", "Unique"]

static var _texts: Dictionary = {}
static var _rarities: Dictionary = {}

static func is_int(v: Variant, low: int, high: int) -> bool:
	return BotEditorData.is_int(v, low, high)

static func parse_json(text: String) -> Variant:
	if text.to_utf8_buffer().size() > MAX_JSON:
		return null
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK:
		return null
	return parser.data

static func read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	if file.get_length() > MAX_JSON:
		file.close()
		return null
	var value: Variant = parse_json(file.get_as_text())
	file.close()
	return value

static func write_json(path: String, value: Dictionary, preserve_bad: bool = false) -> bool:
	if not BotEditorData.valid_user_path(path):
		return false
	var absolute: String = ProjectSettings.globalize_path(path)
	if preserve_bad and FileAccess.file_exists(path):
		if DirAccess.copy_absolute(absolute, absolute + ".corrupt") != OK:
			return false
	return BotEditorData.write_json(path, value)

static func catalog() -> Dictionary:
	return BotEditorData.catalog()

static func portrait_path(species: String, stars: int = 1) -> String:
	return BotEditorData.portrait_path(species, stars)

static func display_name(species: String, stars: int = 1) -> String:
	return BotEditorData.display_name(species, stars)

static func max_stars(species: String) -> int:
	return BotEditorData.max_stars(species)

static func synergy_texts() -> Dictionary:
	if _texts.is_empty():
		var raw: Variant = read_json("res://data/synergy_text.json")
		if raw is Dictionary and raw.get("types") is Dictionary:
			_texts = raw.types
	return _texts

static func synergy_ids() -> Array:
	return synergy_texts().keys()

static func synergy_name(type: String) -> String:
	return str(synergy_texts().get(type, {}).get("name", type))

static func species_types(species: String) -> Array:
	return catalog().synergy.get("species_types", {}).get(species, []).duplicate()

static func rarity_of(species: String) -> String:
	if _rarities.is_empty():
		var eco: Variant = read_json("res://data/economy.json")
		if eco is Dictionary:
			_rarities = eco.get("unit_tiers",{}).duplicate(true)
		var roster: Dictionary = RosterData.load_config(2)
		RosterWave3Data.merge_into(RosterWave3Data.load_config(),roster)
		for id in roster.get("species",{}):
			_rarities[id] = str(roster.species[id].get("tier",""))
		for id in catalog().get("unique_names",{}):
			_rarities[id] = "Unique"
	return str(_rarities.get(species,"Special"))

static func filter_species(type: String = "", pool: String = "All", query: String = "") -> Array:
	var out: Array = []
	var cat: Dictionary = catalog()
	var q: String = query.strip_edges().to_lower()
	for id in cat.species_ids:
		if not type.is_empty() and not type in species_types(str(id)):
			continue
		if pool != "All" and cat.groups[id] != pool:
			continue
		var matches: bool = q.is_empty() or str(id).to_lower().contains(q)
		for star in range(1, max_stars(str(id)) + 1):
			matches = matches or display_name(str(id), star).to_lower().contains(q)
		if matches:
			out.append(id)
	return out

static func valid_tiers(t: Variant) -> bool:
	if not t is Dictionary or t.size() != TIERS.size():
		return false
	var seen: Dictionary = {}
	for rank in TIERS:
		if not t.get(rank) is Array:
			return false
		for id in t[rank]:
			if not id is String or not catalog().species.has(id) or seen.has(id):
				return false
			seen[id] = true
	return seen.size() == catalog().species.size()

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not is_int(c.get("schema_version"), 1, 1):
		return false
	if c.get("background") != "res://assets/backgrounds/crystal_cave1.png":
		return false
	for key in ["title", "subtitle"]:
		if not c.get(key) is String or str(c[key]).strip_edges().is_empty():
			return false
	var seen: Array = []
	for key in ["storage_path", "tier_path", "plan_export_path", "tier_export_path"]:
		if not BotEditorData.valid_user_path(c.get(key)) or c[key] in seen:
			return false
		seen.append(c[key])
	var limits: Dictionary = {"max_units":10,"max_active":9,"max_items":3,"max_plans":50}
	for key in limits:
		if not is_int(c.get(key), int(limits[key]), int(limits[key])):
			return false
	return valid_tiers(c.get("default_tiers"))

static func load_config(path: String = PATH) -> Dictionary:
	var raw: Variant = read_json(path)
	return raw if validate_config(raw) else {}

static func valid_id(id: Variant) -> bool:
	if not id is String or not id.begins_with("plan_") or id.length() < 6 or id.length() > 40:
		return false
	for i in range(5, id.length()):
		if id.unicode_at(i) < 48 or id.unicode_at(i) > 57:
			return false
	return true

static func valid_name(value: Variant) -> bool:
	if not value is String:
		return false
	for i in range(value.length()):
		var cp: int = value.unicode_at(i)
		if cp < 32 or (cp >= 127 and cp <= 159):
			return false
	return value.strip_edges().length() >= 1 and value.strip_edges().length() <= 32

static func validate_plan(p: Variant) -> Array:
	if not p is Dictionary:
		return ["Expected a plan object."]
	var errors: Array = []
	if not valid_id(p.get("id")):
		errors.append("Invalid plan id.")
	if not valid_name(p.get("name")):
		errors.append("Invalid team name.")
	if not p.get("board") is Array or p.board.size() > 10:
		errors.append("Expected a board of at most ten Pokémon.")
		return errors
	var cells: Dictionary = {}
	var active: int = 0
	var cat: Dictionary = catalog()
	for u in p.board:
		if not u is Dictionary:
			errors.append("Invalid unit.")
			continue
		if not u.get("name") is String or not cat.species.has(u.name):
			errors.append("Unknown Pokémon.")
		elif not is_int(u.get("stars"), 1, max_stars(str(u.name))):
			errors.append("Invalid star level.")
		if not is_int(u.get("x"),0,7) or not is_int(u.get("y"),0,3):
			errors.append("Invalid cell.")
		else:
			var cell: Vector2i = Vector2i(int(u.x),int(u.y))
			if cells.has(cell):
				errors.append("Duplicate cell.")
			cells[cell] = true
			if cell.y > 0:
				active += 1
		if not u.get("items") is Array or u.items.size() > 3:
			errors.append("Expected up to three items.")
		else:
			var items: Array = []
			for item in u.items:
				if not item is String or not item in cat.item_ids or item in items:
					errors.append("Unknown or duplicate item.")
				items.append(item)
	if active > 9:
		errors.append("Maximum nine active units.")
	return errors

static func normalize_plan(p: Variant) -> Dictionary:
	if not validate_plan(p).is_empty():
		return {}
	var board: Array = []
	for u in p.board:
		board.append({"name":str(u.name),"stars":int(u.stars),"x":int(u.x),"y":int(u.y),"items":u.items.duplicate()})
	return {"id":str(p.id),"name":str(p.name).strip_edges(),"board":board}

static func new_plan(id: String) -> Dictionary:
	return {"id":id,"name":"New Team","board":[]}

static func synergies(board: Array) -> Array:
	var units: Array = []
	for i in range(board.size()):
		var u: Dictionary = board[i]
		if int(u.y) == 0:
			continue
		var unit: UnitData = UnitData.new("%s#%d" % [u.name,i],display_name(str(u.name),int(u.stars)),"Common",int(u.stars),int(u.x),int(u.y))
		unit.items.assign(u.items)
		units.append(unit)
	var cat: Dictionary = catalog()
	var counts: Dictionary = SynergyCounts.compute_counts(units,cat.synergy,cat.effects)
	var out: Array = []
	for type in counts:
		var count: int = int(counts[type])
		if count > 0:
			out.append({"type":str(type),"count":count,"tier":SynergyModel.tier_of(str(type),count,cat.synergy)})
	out.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if (int(a.tier) > 0) != (int(b.tier) > 0):
			return int(a.tier) > 0
		if int(a.count) != int(b.count):
			return int(a.count) > int(b.count)
		return str(a.type) < str(b.type))
	return out
