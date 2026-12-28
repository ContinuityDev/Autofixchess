extends RefCounted
class_name TeamPlannerModel
var config: Dictionary = {}
var plan: Dictionary = {}
var library: Array = []
var tiers: Dictionary = {}
var selected_x: int = -1
var selected_y: int = -1
var selected_synergy: String = "ELECTRIC"
var inspected_species: String = ""
var tier_species: String = ""
var highlight_shop: bool = true
var menu_open: bool = false
var dirty: bool = false
var tier_dirty: bool = false
var status_message: String = ""
var storage_path: String = ""
var tier_path: String = ""

var _host_ref: WeakRef
var _bad_library: bool = false
var _bad_tiers: bool = false
var _current_id: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = TeamPlannerData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	if p_host != null:
		_host_ref = weakref(p_host)
	storage_path = str(config.get("storage_path","user://team_planner/plans.json"))
	tier_path = str(config.get("tier_path","user://team_planner/tier_list.json"))
	_rng.randomize()
	_draft(TeamPlannerData.new_plan("plan_1"))
	load_library()
	var warning: String = status_message
	load_tiers()
	if not warning.is_empty():
		status_message = warning + (" " + status_message if not status_message.is_empty() else "")

func host() -> Object:
	return _host_ref.get_ref() if _host_ref != null else null

func _fail(message: String) -> bool:
	status_message = message
	return false

func _changed(message: String = "") -> bool:
	dirty = true
	status_message = message
	return true

func _draft(value: Dictionary) -> void:
	plan = value.duplicate(true)
	selected_x = -1
	selected_y = -1
	dirty = false

func saved_index(id: String) -> int:
	for i in range(library.size()):
		if library[i].id == id:
			return i
	return -1

func fresh_id() -> String:
	var number: int = 1
	while saved_index("plan_%d" % number) >= 0:
		number += 1
	return "plan_%d" % number

func new_plan() -> bool:
	_draft(TeamPlannerData.new_plan(fresh_id()))
	status_message = "New team."
	return true

func set_name(value: String) -> bool:
	if not TeamPlannerData.valid_name(value):
		return _fail("Enter a team name of 1–32 characters.")
	var trimmed: String = value.strip_edges()
	if plan.name != trimmed:
		plan.name = trimmed
		return _changed()
	return true

func _valid_cell(x: int,y: int) -> bool:
	return x >= 0 and x < 8 and y >= 0 and y < 4

func unit_at(x: int, y: int) -> Dictionary:
	for u in plan.board:
		if int(u.x) == x and int(u.y) == y:
			return u
	return {}

func selected_unit() -> Dictionary:
	return unit_at(selected_x,selected_y)

func select_cell(x: int, y: int) -> bool:
	if not _valid_cell(x,y):
		return false
	selected_x = x
	selected_y = y
	return true

func active_count() -> int:
	var count: int = 0
	for u in plan.board:
		if int(u.y) > 0:
			count += 1
	return count

func place_unit(species: String, x: int, y: int, stars: int = 1) -> bool:
	if not _valid_cell(x,y) or not unit_at(x,y).is_empty():
		return _fail("Choose an empty cell.")
	if stars < 1 or stars > TeamPlannerData.max_stars(species):
		return _fail("Invalid Pokémon or star level.")
	if plan.board.size() >= int(config.get("max_units",10)) or (y > 0 and active_count() >= int(config.get("max_active",9))):
		return _fail("Team limit reached.")
	plan.board.append({"name":species,"stars":stars,"x":x,"y":y,"items":[]})
	select_cell(x,y)
	return _changed()

func add_species(species: String) -> bool:
	if _valid_cell(selected_x,selected_y) and selected_unit().is_empty() and (selected_y == 0 or active_count() < 9):
		return place_unit(species,selected_x,selected_y)
	for y in [3,2,1,0]:
		if y > 0 and active_count() >= 9:
			continue
		for x in range(8):
			if unit_at(x,y).is_empty():
				return place_unit(species,x,y)
	return _fail("No free cell.")

func move_unit(x: int,y: int,to_x: int,to_y: int) -> bool:
	var unit: Dictionary = unit_at(x,y)
	if unit.is_empty() or not _valid_cell(to_x,to_y):
		return _fail("Invalid move.")
	if x == to_x and y == to_y:
		return select_cell(x,y)
	var target: Dictionary = unit_at(to_x,to_y)
	if y == 0 and to_y > 0 and target.is_empty() and active_count() >= 9:
		return _fail("Maximum nine active Pokémon.")
	if not target.is_empty():
		target.x = x
		target.y = y
	unit.x = to_x
	unit.y = to_y
	select_cell(to_x,to_y)
	return _changed()

func remove_unit(x: int,y: int) -> bool:
	var unit: Dictionary = unit_at(x,y)
	if unit.is_empty():
		return false
	plan.board.erase(unit)
	select_cell(x,y)
	return _changed()

func set_stars(stars: int) -> bool:
	var unit: Dictionary = selected_unit()
	if unit.is_empty() or stars < 1 or stars > TeamPlannerData.max_stars(str(unit.name)):
		return _fail("Invalid star level.")
	if int(unit.stars) != stars:
		unit.stars = stars
		return _changed()
	return true

func equip_item(item: String) -> bool:
	var unit: Dictionary = selected_unit()
	if unit.is_empty() or not item in TeamPlannerData.catalog().item_ids or item in unit.items or unit.items.size() >= 3:
		return _fail("Select a Pokémon with a free item slot; no duplicates.")
	unit.items.append(item)
	return _changed()

func remove_item(index: int) -> bool:
	var unit: Dictionary = selected_unit()
	if unit.is_empty() or index < 0 or index >= unit.items.size():
		return false
	unit.items.remove_at(index)
	return _changed()

func synergy_entries() -> Array:
	return TeamPlannerData.synergies(plan.board)

func synergy_count(type: String) -> int:
	for entry in synergy_entries():
		if entry.type == type:
			return int(entry.count)
	return 0

func select_synergy(type: String) -> bool:
	if not type in TeamPlannerData.synergy_ids():
		return false
	selected_synergy = type
	return true

func inspect_species(species: String) -> bool:
	if not TeamPlannerData.catalog().species.has(species):
		return false
	inspected_species = species
	return true

func spin_synergy(seed_value: int = -1) -> String:
	var candidates: Array = TeamPlannerData.synergy_ids()
	candidates.erase(selected_synergy)
	if candidates.is_empty():
		return selected_synergy
	var rng: RandomNumberGenerator = _rng
	if seed_value >= 0:
		rng = RandomNumberGenerator.new()
		rng.seed = seed_value
	selected_synergy = str(candidates[rng.randi_range(0,candidates.size()-1)])
	return selected_synergy

func _library_content(raw: Variant) -> Dictionary:
	if not raw is Dictionary or raw.get("format") != TeamPlannerData.LIBRARY_FORMAT or not TeamPlannerData.is_int(raw.get("version"),1,1) or not raw.get("plans") is Array or raw.plans.size() > 50 or not raw.get("highlight") is bool or not raw.get("current_id") is String:
		return {}
	if raw.current_id != "" and not TeamPlannerData.valid_id(raw.current_id):
		return {}
	var normalized: Array = []
	var ids: Array = []
	for entry in raw.plans:
		var p: Dictionary = TeamPlannerData.normalize_plan(entry)
		if p.is_empty() or p.id in ids:
			return {}
		ids.append(p.id)
		normalized.append(p)
	return {"plans":normalized,"current_id":str(raw.current_id),"highlight":bool(raw.highlight)}

func load_library() -> bool:
	var exists: bool = FileAccess.file_exists(storage_path)
	var parsed: Dictionary = _library_content(TeamPlannerData.read_json(storage_path))
	_bad_library = exists and parsed.is_empty()
	if parsed.is_empty():
		library = []
		_current_id = ""
		highlight_shop = true
		new_plan()
		status_message = "Plan library is corrupt; starting empty." if _bad_library else ""
		return not _bad_library
	library = parsed.plans
	highlight_shop = bool(parsed.highlight)
	var index: int = saved_index(str(parsed.current_id))
	if index < 0 and not library.is_empty():
		index = 0
	if index >= 0:
		_current_id = str(library[index].id)
		_draft(library[index])
	else:
		_current_id = ""
		new_plan()
	status_message = "Library loaded."
	return true

func _write_library(next: Array, current: String, highlight: bool) -> bool:
	var value: Dictionary = {"format":TeamPlannerData.LIBRARY_FORMAT,"version":1,"plans":next,"current_id":current,"highlight":highlight}
	if not TeamPlannerData.write_json(storage_path,value,_bad_library):
		return _fail("Could not write the plan library.")
	library = next
	_current_id = current
	highlight_shop = highlight
	_bad_library = false
	return true

func _save_as(id: String) -> bool:
	var p: Dictionary = TeamPlannerData.normalize_plan(plan)
	if p.is_empty():
		return _fail("Invalid plan.")
	p.id = id
	var next: Array = library.duplicate(true)
	var index: int = saved_index(id)
	if index < 0:
		if next.size() >= 50:
			return _fail("Library is full (50 plans).")
		next.append(p)
	else:
		next[index] = p
	if not _write_library(next,id,highlight_shop):
		return false
	plan = p.duplicate(true)
	dirty = false
	status_message = "Saved " + str(plan.name) + "."
	return true

func save_plan() -> bool:
	return _save_as(str(plan.id))

func save_copy() -> bool:
	return _save_as(fresh_id())

func overwrite_plan(id: String) -> bool:
	return _save_as(id) if saved_index(id) >= 0 else _fail("Select a saved plan.")

func load_plan(id: String) -> bool:
	var stored: Dictionary = _library_content(TeamPlannerData.read_json(storage_path))
	if stored.is_empty():
		return _fail("Saved library unavailable.")
	for p in stored.plans:
		if p.id == id:
			if not _write_library(stored.plans,id,bool(stored.highlight)):
				return false
			_draft(p)
			status_message = "Loaded " + str(plan.name) + "."
			return true
	return _fail("Saved plan not found.")

func delete_plan(id: String) -> bool:
	var index: int = saved_index(id)
	if index < 0:
		return _fail("Select a saved plan.")
	var next: Array = library.duplicate(true)
	next.remove_at(index)
	if not _write_library(next,"" if id == _current_id else _current_id,highlight_shop):
		return false
	if plan.id == id:
		plan.id = fresh_id()
		dirty = true
	status_message = "Plan deleted."
	return true

func set_highlight(value: bool) -> bool:
	if not _write_library(library.duplicate(true),_current_id,value):
		return false
	status_message = "Shop highlighting on." if value else "Shop highlighting off."
	return true

func planned_species() -> Array:
	var out: Array = []
	for u in plan.board:
		if not u.name in out:
			out.append(u.name)
	return out

func is_planned(species: String) -> bool:
	return species in planned_species()

func owned_species() -> Dictionary:
	var out: Dictionary = {}
	var game = host()
	if game == null or game.board == null:
		return out
	for u in game.board.model.units.values():
		var species: String = str(u.id).split("#")[0]
		out[species] = int(out.get(species,0)) + 1
	return out

func checklist() -> Array:
	var owned: Dictionary = owned_species()
	var out: Array = []
	for species in planned_species():
		var count: int = 0
		for u in plan.board:
			if u.name == species:
				count += 1
		out.append({"species":species,"planned":count,"owned":int(owned.get(species,0))})
	return out

func copy_current_team() -> bool:
	var game = host()
	if game == null or game.board == null:
		return _fail("No current match.")
	var copied: Dictionary = TeamPlannerData.new_plan(fresh_id())
	copied.name = "Current Team"
	# Active units first, then bench, in stable cell order.
	for y in [3,2,1,0]:
		for x in range(8):
			var unit = game.board.model.get_unit_at(x,y)
			if unit == null or copied.board.size() >= 10:
				continue
			var species: String = str(unit.id).split("#")[0]
			if TeamPlannerData.max_stars(species) < int(unit.stars):
				continue
			var items: Array = []
			for item in unit.items:
				if item in TeamPlannerData.catalog().item_ids and not item in items and items.size() < 3:
					items.append(item)
			var entry: Dictionary = {"name":species,"stars":int(unit.stars),"x":x,"y":y,"items":items}
			copied.board.append(entry)
			if not TeamPlannerData.validate_plan(copied).is_empty():
				copied.board.pop_back()
	_draft(copied)
	return _changed("Copied current team into an unsaved plan.")

func export_plan() -> String:
	return JSON.stringify({"format":TeamPlannerData.PLAN_FORMAT,"version":1,"plan":plan},"  ")

func import_plan(text: String) -> bool:
	var raw: Variant = TeamPlannerData.parse_json(text)
	if not raw is Dictionary or raw.get("format") != TeamPlannerData.PLAN_FORMAT or not TeamPlannerData.is_int(raw.get("version"),1,1):
		return _fail("Invalid plan export.")
	var p: Dictionary = TeamPlannerData.normalize_plan(raw.get("plan"))
	if p.is_empty() or library.size() >= 50:
		return _fail("Invalid plan or full library.")
	p.id = fresh_id()
	var next: Array = library.duplicate(true)
	next.append(p)
	if not _write_library(next,str(p.id),highlight_shop):
		return false
	_draft(p)
	status_message = "Imported team."
	return true

func default_tiers() -> Dictionary:
	return config.get("default_tiers",{}).duplicate(true)

func tier_of(species: String) -> String:
	for rank in TeamPlannerData.TIERS:
		if species in tiers.get(rank,[]):
			return rank
	return ""

func assign_tier(species: String,tier: String) -> bool:
	var old: String = tier_of(species)
	if old.is_empty() or not tier in TeamPlannerData.TIERS:
		return _fail("Invalid Pokémon or tier.")
	tier_species = species
	if old != tier:
		tiers[old].erase(species)
		tiers[tier].append(species)
		tier_dirty = true
	status_message = "Ranked " + TeamPlannerData.display_name(species) + " in " + tier + "."
	return true

func move_tier(species: String,delta: int) -> bool:
	var index: int = TeamPlannerData.TIERS.find(tier_of(species))
	if index < 0 or index + delta < 0 or index + delta >= TeamPlannerData.TIERS.size():
		return false
	return assign_tier(species,TeamPlannerData.TIERS[index+delta])

func reset_tiers() -> bool:
	tiers = default_tiers()
	tier_dirty = true
	status_message = "Default rankings restored (unsaved)."
	return true

func _tier_content(raw: Variant) -> Dictionary:
	if not raw is Dictionary or raw.get("format") != TeamPlannerData.TIER_FORMAT or not TeamPlannerData.is_int(raw.get("version"),1,1) or not TeamPlannerData.valid_tiers(raw.get("tiers")):
		return {}
	return raw.tiers.duplicate(true)

func _write_tiers(value: Dictionary) -> bool:
	if not TeamPlannerData.valid_tiers(value) or not TeamPlannerData.write_json(tier_path,{"format":TeamPlannerData.TIER_FORMAT,"version":1,"tiers":value},_bad_tiers):
		return _fail("Could not save tier list.")
	tiers = value.duplicate(true)
	_bad_tiers = false
	tier_dirty = false
	status_message = "Tier list saved."
	return true

func save_tiers() -> bool:
	return _write_tiers(tiers)

func load_tiers() -> bool:
	var exists: bool = FileAccess.file_exists(tier_path)
	var value: Dictionary = _tier_content(TeamPlannerData.read_json(tier_path))
	_bad_tiers = exists and value.is_empty()
	tiers = default_tiers() if value.is_empty() else value
	tier_dirty = false
	status_message = "Tier file is corrupt; using defaults." if _bad_tiers else ("Tier list loaded." if exists else "")
	return not _bad_tiers

func export_tiers() -> String:
	return JSON.stringify({"format":TeamPlannerData.TIER_FORMAT,"version":1,"tiers":tiers},"  ")

func import_tiers(text: String) -> bool:
	var value: Dictionary = _tier_content(TeamPlannerData.parse_json(text))
	if value.is_empty():
		return _fail("Invalid tier list export.")
	return _write_tiers(value)

func export_file(kind: String) -> bool:
	if kind not in ["plan","tiers","tier"]:
		return false
	var is_plan: bool = kind == "plan"
	var path: String = str(config.get("plan_export_path" if is_plan else "tier_export_path",""))
	var data: Dictionary = {"format":TeamPlannerData.PLAN_FORMAT,"version":1,"plan":plan} if is_plan else {"format":TeamPlannerData.TIER_FORMAT,"version":1,"tiers":tiers}
	if not TeamPlannerData.write_json(path,data):
		return _fail("Could not export file.")
	status_message = "Exported to " + path
	return true

func import_file(kind: String) -> bool:
	if kind not in ["plan","tiers","tier"]:
		return false
	var is_plan: bool = kind == "plan"
	var raw: Variant = TeamPlannerData.read_json(str(config.get("plan_export_path" if is_plan else "tier_export_path","")))
	if not raw is Dictionary:
		return _fail("Export file missing or invalid.")
	return import_plan(JSON.stringify(raw)) if is_plan else import_tiers(JSON.stringify(raw))
