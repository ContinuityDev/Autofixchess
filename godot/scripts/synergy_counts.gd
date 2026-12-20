extends RefCounted
class_name SynergyCounts

# Synergy counts with PAC's Dragon rule (models/colyseus-models/synergies.ts computeSynergies):
# each family (here: species) counts once per type; item-given types are added; when DRAGON
# reaches its first threshold, each Dragon family's second type (not the third) counts once more.

static func _species_of(unit) -> String:
	return str(unit.id).split("#")[0]

# Returns {species: [types...]} for the units on the board (position_y > 0), item grants appended.
static func family_types(units, synergy: Dictionary, effects: Dictionary) -> Dictionary:
	var families := {}
	for unit in units:
		if int(unit.position_y) <= 0:
			continue
		var species := _species_of(unit)
		if not families.has(species):
			var types: Array = []
			for t in synergy.get("species_types", {}).get(species, []):
				if str(t) not in types:
					types.append(str(t))
			families[species] = types
		if not effects.is_empty():
			var known: Array = families[species]
			for item in unit.items:
				var t := ItemCombatModel.grant_of(effects, str(item))
				if t != "" and t not in known:
					known.append(t)
	return families

static func counts_from_families(families: Dictionary, dragon_threshold: int = 3) -> Dictionary:
	var counts := {}
	for species in families:
		for t in families[species]:
			counts[t] = int(counts.get(t, 0)) + 1
	if dragon_threshold > 0 and int(counts.get("DRAGON", 0)) >= dragon_threshold:
		for species in families:
			var types: Array = families[species]
			if "DRAGON" in types and types.size() > 1:
				var second := str(types[1])
				counts[second] = int(counts.get(second, 0)) + 1
	return counts

# Player board counts (units: UnitData list). effects = item effects config, or {} without item grants.
static func compute_counts(units, synergy: Dictionary, effects: Dictionary = {}, dragon_threshold: int = 3) -> Dictionary:
	return counts_from_families(family_types(units, synergy, effects), dragon_threshold)

# Counts for one team from combat entities (used for the enemy team).
static func entity_families(entities: Array, team: int, synergy: Dictionary, grants: Dictionary) -> Dictionary:
	var families := {}
	var list: Array = entities.duplicate()
	list.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for e in list:
		if e.team != team or e.hp <= 0:
			continue
		var species := str(e.species)
		if not families.has(species):
			var types: Array = []
			for t in synergy.get("species_types", {}).get(species, []):
				if str(t) not in types:
					types.append(str(t))
			families[species] = types
		var known: Array = families[species]
		for t in grants.get(e.id, []):
			if str(t) not in known:
				known.append(str(t))
	return families
