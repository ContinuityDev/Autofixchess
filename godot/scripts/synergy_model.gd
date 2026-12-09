extends RefCounted
class_name SynergyModel

const PATH := "res://data/synergies.json"

static func load_config() -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not raw is Dictionary:
		push_error("Unable to load " + PATH)
		return {}
	if not raw.get("species_types") is Dictionary or not raw.get("types") is Dictionary:
		push_error("Invalid synergy configuration")
		return {}
	for type in raw.types:
		var def: Dictionary = raw.types[type]
		if not def.get("thresholds") is Array or not def.get("tiers") is Array or def.thresholds.size() != def.tiers.size():
			push_error("Invalid thresholds or tiers for " + str(type))
			return {}
	return raw

static func compute_counts(units, config: Dictionary) -> Dictionary:
	var counts := {}
	var seen := {}
	for unit in units:
		if unit.position_y <= 0:
			continue
		var species: String = unit.id.split("#")[0]
		if seen.has(species):
			continue
		seen[species] = true
		for type in config.get("species_types", {}).get(species, []):
			counts[type] = int(counts.get(type, 0)) + 1
	# TODO: Dragon's second-type counting rule at 3+ is intentionally not implemented.
	return counts

static func tier_of(type: String, count: int, config: Dictionary) -> int:
	var thresholds: Array = config.get("types", {}).get(type, {}).get("thresholds", [])
	var tier := 0
	for threshold in thresholds:
		if count >= int(threshold):
			tier += 1
		else:
			break
	return tier

static func sorted_entries(counts: Dictionary, config: Dictionary) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var order: Array = config.get("sort_order", [])
	for type in counts:
		var count := int(counts[type])
		if count <= 0:
			continue
		var definition: Dictionary = config.get("types", {}).get(type, {})
		entries.append({"type": type, "count": count, "tier": tier_of(type, count, config),
			"thresholds": definition.get("thresholds", []), "order": order.find(type)})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.count != b.count:
			return a.count > b.count
		if a.tier != b.tier:
			return a.tier > b.tier
		if a.order != b.order:
			return a.order > b.order
		return str(a.type) < str(b.type)
	)
	return entries

static func active_effects(counts: Dictionary, config: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in sorted_entries(counts, config):
		if int(entry.tier) == 0:
			continue
		var definition: Dictionary = config.types[entry.type]
		var tier: Dictionary = definition.tiers[int(entry.tier)-1]
		for effect in tier.effects:
			var copy: Dictionary = effect.duplicate(true)
			copy["type"] = entry.type
			copy["tier"] = entry.tier
			copy["scope"] = copy.get("scope", definition.get("scope", "holders"))
			out.append(copy)
	return out
