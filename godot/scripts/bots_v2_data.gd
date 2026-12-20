extends RefCounted
class_name BotsV2Data

# Upgraded PAC-style bots (bots_v2): preset step boards mapped to our full current
# ported roster (base + wave 1 + wave 2 + U1 uniques; excluding wave 3) with ported
# items and berries preserved (data/bots_v2/bots_v2.json).

const PATH := "res://data/bots_v2/bots_v2.json"
const FORMAT := "pac_bot_steps_v2"
const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1

static func _num(v: Variant) -> bool:
	return v is int or v is float

static func _int_in(v: Variant, low: int, high: int = 2147483647) -> bool:
	return _num(v) and float(v) == floor(float(v)) and float(v) >= low and float(v) <= high

static func all_stats(roster_cfg: Dictionary = {}, unique_cfg: Dictionary = {}, eggs_cfg: Dictionary = {}, evolutions_cfg: Dictionary = {}) -> Dictionary:
	var tmp := CombatModel.new(1, false)
	if not eggs_cfg.is_empty():
		EggData.inject_species(eggs_cfg, tmp)
	if not evolutions_cfg.is_empty():
		EvoData.inject_species(evolutions_cfg, tmp)
	if not roster_cfg.is_empty():
		RosterData.inject_species(roster_cfg, tmp)
	if not unique_cfg.is_empty():
		UniqueData.inject_species(unique_cfg, tmp)
	return tmp.stats

static func no_merge_species(evolution_cfg: Dictionary, unique_cfg: Dictionary = {}) -> Array[String]:
	var out: Array[String] = []
	for sid in evolution_cfg.get("no_merge", []):
		var s := str(sid)
		if s not in out:
			out.append(s)
	for sid in UniqueData.order(unique_cfg):
		if sid not in out:
			out.append(sid)
	return out

static func board_valid(board: Variant, stats: Dictionary, no_merge: Array[String], items_map: Dictionary, max_items: int, berries_map: Dictionary) -> bool:
	if not (board is Array):
		return false
	var cells: Dictionary = {}
	for u in board:
		if not (u is Dictionary):
			return false
		if not (u.get("name") is String):
			return false
		var species := str(u.get("name", ""))
		if not stats.has(species) or not bool((stats[species] as Dictionary).get("enabled", true)):
			return false
		if not _int_in(u.get("x"), 0, 7) or not _int_in(u.get("y"), 1, 3):
			return false
		var stars: Variant = u.get("stars", null)
		if not _int_in(stars, 1, 3) or (int(stars) > 1 and species in no_merge):
			return false
		var cell := Vector2i(int(u.get("x", 0)), int(u.get("y", 0)))
		if cells.has(cell):
			return false
		cells[cell] = true
		var its: Variant = u.get("items", null)
		if not (its is Array) or (its as Array).size() > max_items:
			return false
		var seen_items: Dictionary = {}
		for it in its:
			if not (it is String) or not items_map.has(str(it)) or seen_items.has(it):
				return false
			seen_items[it] = true
		if u.has("berry"):
			var b: Variant = u.get("berry")
			if not (b is String) or not berries_map.has(str(b)):
				return false
	return true

static func validate(data: Variant, roster_cfg: Dictionary = {}, unique_cfg: Dictionary = {}, items_cfg: Dictionary = {}, berries_cfg: Dictionary = {}, evolution_cfg: Dictionary = {}) -> bool:
	if not (data is Dictionary):
		return false
	var d: Dictionary = data
	if str(d.get("format", "")) != FORMAT or not _int_in(d.get("version"), 1, 1):
		return false
	var bots: Variant = d.get("bots")
	if not (bots is Array) or (bots as Array).is_empty():
		return false
	var r_cfg: Dictionary = RosterData.load_config(2) if roster_cfg.is_empty() else roster_cfg
	var u_cfg: Dictionary = UniqueData.load_config() if unique_cfg.is_empty() else unique_cfg
	var i_cfg: Dictionary = ItemData.load_config() if items_cfg.is_empty() else items_cfg
	var b_cfg: Dictionary = BerryData.load_config() if berries_cfg.is_empty() else berries_cfg
	var e_cfg: Dictionary = EvolutionData.load_config() if evolution_cfg.is_empty() else evolution_cfg
	if r_cfg.is_empty() or u_cfg.is_empty() or i_cfg.is_empty() or b_cfg.is_empty() or e_cfg.is_empty():
		return false
	var stats: Dictionary = all_stats(r_cfg, u_cfg)
	var no_merge: Array[String] = no_merge_species(e_cfg, u_cfg)
	var items_map: Dictionary = i_cfg.get("items", {})
	var max_items: int = int(i_cfg.get("max_items_per_unit", 3))
	var berries_map: Dictionary = b_cfg.get("berries", {})
	var ids: Dictionary = {}
	var names: Dictionary = {}
	for b in bots:
		if not (b is Dictionary):
			return false
		var bd: Dictionary = b
		var id_v: Variant = bd.get("id")
		var name_v: Variant = bd.get("name")
		if not (id_v is String) or not (name_v is String):
			return false
		var id := str(id_v)
		var bname := str(name_v)
		if id.is_empty() or id == "self" or ids.has(id) or bname.is_empty() or names.has(bname):
			return false
		if not BotData.avatar_valid(bd.get("avatar")) or not _int_in(bd.get("elo"), 0):
			return false
		var steps: Variant = bd.get("steps")
		if not (steps is Array) or (steps as Array).is_empty():
			return false
		ids[id] = true
		names[bname] = true
		for step in steps:
			if not (step is Dictionary):
				return false
			var sd: Dictionary = step
			if not _int_in(sd.get("roundsRequired"), 1):
				return false
			if not board_valid(sd.get("board"), stats, no_merge, items_map, max_items, berries_map):
				return false
	return true

static func load_bots(path: String = PATH, roster_cfg: Dictionary = {}, unique_cfg: Dictionary = {}, items_cfg: Dictionary = {}, berries_cfg: Dictionary = {}, evolution_cfg: Dictionary = {}) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if validate(parsed, roster_cfg, unique_cfg, items_cfg, berries_cfg, evolution_cfg) else {}

static func build_self_board(players: Array[UnitData], stats: Dictionary, held_berries: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for u in players:
		var species := u.id.split("#")[0]
		if not u.can_be_placed or u.position_y <= 0 or not stats.has(species) or not bool((stats[species] as Dictionary).get("enabled", true)):
			continue
		var items_copy: Array[String] = []
		for it in u.items:
			items_copy.append(str(it))
		var entry: Dictionary = {
			"id": species,
			"x": u.position_x,
			"y": u.position_y,
			"stars": u.stars,
			"items": items_copy
		}
		if held_berries.has(u.id):
			var berry := str(held_berries[u.id])
			if not berry.is_empty():
				entry["berry"] = berry
		out.append(entry)
	return out
