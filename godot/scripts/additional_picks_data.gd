extends RefCounted
class_name AdditionalPicksData

const PATH = "res://data/additional_picks.json"

static func _integer(value: Variant, low: int, high: int = 2147483647) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floor(float(value)) == float(value) and float(value) >= low and float(value) <= high

static func _strings(value: Variant, minimum: int) -> bool:
	if not value is Array or value.size() < minimum:
		return false
	var seen: Dictionary = {}
	for entry in value:
		if not entry is String or entry.is_empty() or seen.has(entry):
			return false
		seen[entry] = true
	return true

static func validate(config: Variant) -> bool:
	if not config is Dictionary or not _integer(config.get("version"),1,1):
		return false
	var stage_list: Variant = config.get("stages")
	var entries: Variant = config.get("stage_picks")
	var offer_config: Variant = config.get("offers")
	var table: Variant = config.get("pool_size_by_tier_and_stages")
	var forms: Variant = config.get("species_stages")
	var items_config: Variant = config.get("items")
	var timing: Variant = config.get("timing")
	if not stage_list is Array or stage_list.is_empty() or not entries is Dictionary or entries.size() != stage_list.size():
		return false
	if not offer_config is Dictionary or not _integer(offer_config.get("count"),1,3) or not _integer(offer_config.get("item_count"),1,3) or int(offer_config.item_count) < int(offer_config.count) or not _integer(offer_config.get("bot_slots"),0):
		return false
	if not config.get("withhold_candidates") is bool or not table is Dictionary or table.is_empty() or not forms is Dictionary:
		return false
	for tier in table:
		if not tier is String or tier.is_empty():
			return false
		var row: Variant = table[tier]
		if not row is Array or row.size() != 3:
			return false
		for number in row:
			if not _integer(number,0):
				return false
	for species in forms:
		if not species is String or species.is_empty() or not _integer(forms[species],1,3):
			return false
	var previous: int = 0
	var seen: Dictionary = {}
	for number in stage_list:
		if not _integer(number,previous+1):
			return false
		previous = int(number)
		var entry: Variant = entries.get(str(previous))
		if not entry is Dictionary or not entry.get("pac_rarity") is String or str(entry.pac_rarity).is_empty():
			return false
		if not _strings(entry.get("tiers"),1) or not _strings(entry.get("candidates"),int(offer_config.count)):
			return false
		for tier in entry.tiers:
			if not table.has(tier):
				return false
		for species in entry.candidates:
			if seen.has(species) or not forms.has(species):
				return false
			seen[species] = true
	if not items_config is Dictionary or not _strings(items_config.get("pool"),int(offer_config.item_count)):
		return false
	if not timing is Dictionary:
		return false
	var seconds: Variant = timing.get("result_seconds")
	if not (seconds is int or seconds is float) or not is_finite(float(seconds)) or float(seconds) <= 0:
		return false
	return config.get("rules") is Dictionary

static func load_config(path: String = PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if validate(parsed):
			return parsed
	return {}

static func stages(config: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for number in config.get("stages",[]):
		out.append(int(number))
	return out

static func is_pick_stage(config: Dictionary, stage: int) -> bool:
	return stage in stages(config)

static func stage_entry(config: Dictionary, stage: int) -> Dictionary:
	var entry: Dictionary = config.get("stage_picks",{}).get(str(stage),{})
	return entry.duplicate(true)

static func candidates(config: Dictionary, stage: int) -> Array[String]:
	var out: Array[String] = []
	out.assign(stage_entry(config,stage).get("candidates",[]))
	return out

static func all_candidates(config: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for stage in stages(config):
		out.append_array(candidates(config,stage))
	return out

static func species_stages(config: Dictionary, species: String) -> int:
	return int(config.get("species_stages",{}).get(species,3))

static func pool_copies(config: Dictionary, tier: String, stages: int) -> int:
	var row: Array = config.get("pool_size_by_tier_and_stages",{}).get(tier,[])
	return int(row[clampi(stages,1,3)-1]) if row.size() == 3 else 0

static func item_pool(config: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.assign(config.get("items",{}).get("pool",[]))
	return out
