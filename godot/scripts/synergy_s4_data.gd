extends RefCounted
class_name SynergyS4Data

const PATH := "res://data/synergy_s4/s4.json"
const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1

# The shipped v1 file uses "copies" and omits clone_offsets. This fallback
# visits the 24 neighbouring cells in nearest-first, deterministic order.
# An explicit clone_offsets list takes precedence if supplied.
const CLONE_OFFSETS = [
	[0, -1], [-1, 0], [1, 0], [0, 1],
	[-1, -1], [1, -1], [-1, 1], [1, 1],
	[0, -2], [-2, 0], [2, 0], [0, 2],
	[-1, -2], [1, -2], [-2, -1], [2, -1],
	[-2, 1], [2, 1], [-1, 2], [1, 2],
	[-2, -2], [2, -2], [-2, 2], [2, 2],
]

static func _num(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _values(value: Variant, size_required: int, lo: float, hi: float, whole: bool = false) -> bool:
	if not value is Array or (value as Array).size() != size_required:
		return false
	for v in value:
		if not _num(v) or float(v) < lo or float(v) > hi:
			return false
		if whole and float(v) != floorf(float(v)):
			return false
	return true

static func _fields(d: Dictionary, names: Array, lo: float, hi: float, whole: bool = false) -> bool:
	for key in names:
		if not _values([d.get(key)], 1, lo, hi, whole):
			return false
	return true

static func _thresholds(value: Variant) -> bool:
	if not _values(value, 4, 1, 100, true):
		return false
	var previous: int = 0
	for v in value:
		if int(v) <= previous:
			return false
		previous = int(v)
	return true

static func validate(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	var d: Dictionary = c
	if not _num(d.get("version")) or float(d.version) != 1.0:
		return false
	for key in ["bug", "flying", "aquatic", "new_types"]:
		if not d.get(key) is Dictionary:
			return false
	var bug: Dictionary = d.bug
	var fly: Dictionary = d.flying
	var aq: Dictionary = d.aquatic
	for block in [bug, fly, aq]:
		if not _thresholds(block.get("thresholds")):
			return false
	if not _values(bug.get("copies", bug.get("clones")), 4, 1, 4, true) or not _fields(bug, ["nest_tier"], 1, 4, true):
		return false
	var offsets: Variant = bug.get("clone_offsets", CLONE_OFFSETS)
	if not offsets is Array or (offsets as Array).size() != 24:
		return false
	var seen: Dictionary = {}
	for pair in offsets:
		if not _values(pair, 2, -2, 2, true):
			return false
		var delta: Vector2i = Vector2i(int(pair[0]), int(pair[1]))
		if delta == Vector2i.ZERO or seen.has(delta):
			return false
		seen[delta] = true
	if not _values(fly.get("protections"), 4, 1, 2, true):
		return false
	if not _fields(fly, ["first_hp_ratio", "last_hp_ratio"], 0, 1) or float(fly.first_hp_ratio) < float(fly.last_hp_ratio):
		return false
	if not _fields(fly, ["dodge_tier", "skydive_tier"], 1, 4, true) or not _fields(fly, ["dodge_ms", "skydive_land_ms", "skydive_cooldown_ms"], 1, 2147483647, true) or not _fields(fly, ["skydive_damage_ratio"], 0.0, 100.0):
		return false
	if not _values(aq.get("status_reduction"), 4, 0, 1) or not _values(aq.get("wave_level"), 4, 1, 4, true):
		return false
	if not _fields(aq, ["first_wave_ms", "wave_interval_ms", "knockback_cooldown_ms"], 1, 2147483647, true):
		return false
	if not _fields(aq, ["second_wave_tier", "repeat_wave_tier"], 1, 4, true):
		return false
	if not _fields(aq, ["heal_per_level_ratio", "damage_per_level_ratio"], 0, 1):
		return false
	var new_types: Dictionary = d.new_types
	if not new_types.get("AQUATIC") is Dictionary:
		return false
	var aquatic: Dictionary = new_types.AQUATIC
	if not _thresholds(aquatic.get("thresholds")) or not aquatic.get("tiers") is Array or (aquatic.tiers as Array).size() != 4:
		return false
	for i in range(4):
		if int(aquatic.thresholds[i]) != int(aq.thresholds[i]):
			return false
		var tier: Variant = aquatic.tiers[i]
		if not tier is Dictionary or not tier.get("name") is String or not tier.get("effects") is Array:
			return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if validate(parsed) else {}

static func inject_synergy_config(c: Dictionary, syn: Dictionary) -> void:
	if c.is_empty():
		return
	var types: Dictionary = syn.get("types", {})
	for key in c.get("new_types", {}):
		if not types.has(key):
			types[key] = (c.new_types[key] as Dictionary).duplicate(true)
	syn["types"] = types

static func tier_for(count: int, thresholds: Array) -> int:
	var tier: int = 0
	for threshold in thresholds:
		if count >= int(threshold):
			tier += 1
	return tier

static func bug_nest_spawn(c: Dictionary, board_model: BoardModel, syn: Dictionary, no_merge: Array, bug_count: int) -> Dictionary:
	if c.is_empty() or board_model == null:
		return {}
	var bug: Dictionary = c.bug
	if tier_for(bug_count, bug.thresholds) < int(bug.nest_tier):
		return {}
	var x: int = -1
	for i in range(BoardModel.BOARD_WIDTH):
		if board_model.get_unit_at(i, 0) == null:
			x = i
			break
	if x < 0:
		return {}
	var species_types: Dictionary = syn.get("species_types", {})
	var best: UnitData = null
	var best_rarity: int = 999
	for value in board_model.units.values():
		var u: UnitData = value
		var species: String = u.id.split("#")[0]
		if u.position_y == 0 or not u.can_be_placed or u.stars >= 3 or species in no_merge or "BUG" not in species_types.get(species, []):
			continue
		var rarity: int = int(UnitData.RARITY_COSTS.get(u.rarity, 99))
		if best == null or rarity < best_rarity or (rarity == best_rarity and u.id < best.id):
			best = u
			best_rarity = rarity
	if best == null:
		return {}
	var species: String = best.id.split("#")[0]
	var serial: int = 0
	var id: String = "%s#%d" % [species, serial]
	while board_model.units.has(id):
		serial += 1
		id = "%s#%d" % [species, serial]
	var unit: UnitData = UnitData.new(id, UnitView.display_name(species, 1), best.rarity, 1, x, 0)
	if not board_model.add_unit(unit):
		return {}
	return {"species": species, "id": id, "x": x, "y": 0}
