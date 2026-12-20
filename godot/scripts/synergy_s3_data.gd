extends RefCounted
class_name SynergyS3Data

# Synergy effects S3: data for MONSTER, FOSSIL, SOUND, FIGHTING knockback, ICE and the GRASS 4 berry
# delta (data/synergy_s3/s3.json).

const PATH := "res://data/synergy_s3/s3.json"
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

static func _fields(d: Dictionary, keys: Array) -> bool:
	for k in keys:
		if not _num(d.get(k)):
			return false
	return true

static func validate(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	var d: Dictionary = c
	if not _num(d.get("version")) or int(d.get("version")) != 1:
		return false
	for key in ["monster", "fossil", "sound", "fighting", "ice", "grass4", "restore_types", "new_types"]:
		if not d.get(key) is Dictionary:
			return false
	var m: Dictionary = d.monster
	if not _num_array(m.get("thresholds"), 4) or not _num_array(m.get("atk_per_ko"), 4) or not _num_array(m.get("ap_per_ko"), 4) \
			or not _num_array(m.get("max_hp_per_ko_ratio"), 4):
		return false
	if not _fields(m, ["flinch_chance", "flinch_ms", "flinch_shield_bypass", "merciless_tier", "merciless_ally_hp",
			"last_enemy_atk", "last_enemy_ap", "last_enemy_max_hp", "last_enemy_heal"]):
		return false
	var f: Dictionary = d.fossil
	if not _num_array(f.get("thresholds"), 3) or not _num_array(f.get("ratio"), 3):
		return false
	if not _fields(f, ["hp_ratio", "trigger_shield_cap", "cooldown_ms"]):
		return false
	var s: Dictionary = d.sound
	if not _num_array(s.get("thresholds"), 3) or not _num_array(s.get("atk"), 3) or not _num_array(s.get("speed"), 3) \
			or not _num_array(s.get("pp"), 3):
		return false
	if not _fields(d.fighting, ["knockback_every"]):
		return false
	var ice: Dictionary = d.ice
	if not _num_array(ice.get("thresholds"), 4) or not _num_array(ice.get("team_spe_def"), 4):
		return false
	if not _fields(ice, ["freeze_chance", "freeze_ms", "cc_cooldown_ms", "burn_freeze_factor", "sheer_cold_tier", "frozen_damage_bonus"]):
		return false
	if not _fields(d.grass4, ["tier", "ap_on_berry"]):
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

# Adds ICE and restores ICE on the Swinub family into Main's synergy config. Idempotent; only touches
# species already present.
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
	return tier
