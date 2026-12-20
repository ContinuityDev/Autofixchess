extends RefCounted
class_name SynergyEffectsData

# Synergy effects S2: data for DARK crit, FIRE 4 speed, GHOST silence, WILD, STEEL,
# the Dragon second-type rule and enemy-team synergies (data/synergy_s2/s2.json).

const PATH := "res://data/synergy_s2/s2.json"
const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1

static func _num(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func _num_array(v: Variant, n: int) -> bool:
	if not v is Array or (v as Array).size() != n:
		return false
	for x in v:
		if not _num(x):
			return false
	return true

static func validate(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	var d: Dictionary = c
	if not _num(d.get("version")) or int(d.get("version")) != 1:
		return false
	for key in ["dark", "fire4", "ghost", "wild", "steel", "dragon", "restore_types", "new_types"]:
		if not d.get(key) is Dictionary:
			return false
	var dark: Dictionary = d.dark
	if not _num_array(dark.get("thresholds"), 3) or not _num_array(dark.get("crit_chance"), 3) or not _num_array(dark.get("crit_power"), 3):
		return false
	var fire: Dictionary = d.fire4
	for key in ["tier", "board_burn_at_ms", "burn_duration_ms", "speed"]:
		if not _num(fire.get(key)):
			return false
	var ghost: Dictionary = d.ghost
	if not _num(ghost.get("silence_chance")) or not _num(ghost.get("silence_ms")):
		return false
	var wild: Dictionary = d.wild
	if not _num_array(wild.get("thresholds"), 4) or not _num_array(wild.get("speed"), 4) or not _num_array(wild.get("base_atk_ratio"), 4):
		return false
	if not _num(wild.get("wound_chance")) or not _num(wild.get("wound_ms")) or not wild.get("berserk") is Dictionary:
		return false
	var berserk: Dictionary = wild.berserk
	for key in ["hp_ratio", "shield", "duration_ms"]:
		if not _num(berserk.get(key)):
			return false
	var steel: Dictionary = d.steel
	if not _num_array(steel.get("thresholds"), 4) or not _num_array(steel.get("true_ratio"), 4) or not _num(steel.get("team_defense")):
		return false
	if not _num((d.dragon as Dictionary).get("threshold")):
		return false
	for sid in d.restore_types:
		if not d.restore_types[sid] is Array:
			return false
	for t in d.new_types:
		var def: Variant = d.new_types[t]
		if not def is Dictionary or not (def as Dictionary).get("thresholds") is Array or not (def as Dictionary).get("tiers") is Array:
			return false
		if ((def as Dictionary).thresholds as Array).size() != ((def as Dictionary).tiers as Array).size():
			return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not validate(parsed):
		return {}
	return parsed

# Adds the S2 types (STEEL, WILD) and restores the PAC types earlier rounds dropped
# (WILD, STEEL) into Main's synergy config. Idempotent; only touches species already present.
static func inject_synergy_config(c: Dictionary, syn: Dictionary) -> void:
	if c.is_empty() or syn.is_empty():
		return
	var types: Dictionary = syn.get("types", {})
	var new_types: Dictionary = c.get("new_types", {})
	for t in new_types:
		if not types.has(t):
			types[t] = (new_types[t] as Dictionary).duplicate(true)
	syn["types"] = types
	var species_types: Dictionary = syn.get("species_types", {})
	var restore: Dictionary = c.get("restore_types", {})
	for sid in restore:
		if not species_types.has(sid):
			continue
		var list: Array = species_types[sid]
		for t in restore[sid]:
			if str(t) not in list:
				list.append(str(t))
	syn["species_types"] = species_types

static func tier_for(count: int, thresholds: Array) -> int:
	var tier := 0
	for t in thresholds:
		if count >= int(t):
			tier += 1
		else:
			break
	return tier
