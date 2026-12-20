extends RefCounted
class_name UniqueData

# Unique pool wave U1: PAC UniquePool species offered at the stage 10 unique pick.
const PATH := "res://data/unique/u1.json"

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	var c: Dictionary = parsed
	return c if validate(c) else {}

static func _num(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func validate(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	if not _num(c.get("version")) or float(c.version) != 1.0:
		return false
	if not c.get("order") is Array or not c.get("species") is Dictionary or not c.get("pick") is Dictionary:
		return false
	var order: Array = c.order
	if order.is_empty():
		return false
	var species: Dictionary = c.species
	var seen: Dictionary = {}
	for sid in order:
		if not sid is String or str(sid).is_empty() or seen.has(sid) or not species.get(sid) is Dictionary:
			return false
		seen[sid] = true
		var s: Dictionary = species[sid]
		if not s.get("combat") is Dictionary or not s.get("types") is Array or not s.get("combat").get("ability") is Dictionary:
			return false
		for type in s.types:
			if not type is String:
				return false
		for k in ["hp", "atk", "defense", "special_defense", "range", "speed", "max_pp"]:
			if not _num(s.combat.get(k)):
				return false
	var pick: Dictionary = c.pick
	for k in ["stage", "count", "sell_price", "unit_stars"]:
		if not _num(pick.get(k)):
			return false
	return true

static func has_species(c: Dictionary, species: String) -> bool:
	return not c.is_empty() and c.get("species", {}).has(species)

static func order(c: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not c.is_empty():
		for sid in c.order:
			out.append(str(sid))
	return out

static func inject_species(c: Dictionary, combat: CombatModel) -> void:
	for sid in order(c):
		combat.stats[sid] = (c.species[sid].combat as Dictionary).duplicate(true)

static func inject_types(c: Dictionary, syn: Dictionary) -> void:
	var types: Dictionary = syn.get("species_types", {})
	for sid in order(c):
		types[sid] = (c.species[sid].types as Array).duplicate()
	syn["species_types"] = types

static func inject_caches(c: Dictionary) -> void:
	# Process-wide static caches of pinned classes; additive and idempotent.
	UnitView.display_name("", 1)
	var names: Variant = UnitView._evolution_config.get("names")
	if names is Dictionary:
		for sid in order(c):
			if not names.has(sid):
				names[sid] = [str(c.species[sid].name)]
	HudStyle.rarity_tier("")
	var tiers: Variant = HudStyle._economy_config.get("unit_tiers")
	if tiers is Dictionary:
		for sid in order(c):
			if not tiers.has(sid):
				tiers[sid] = str(c.species[sid].tier)

static func stats_with(c: Dictionary) -> Dictionary:
	var stats: Dictionary = CombatData.load_stats()
	for sid in order(c):
		stats[sid] = (c.species[sid].combat as Dictionary).duplicate(true)
	return stats

static func sell_adjust(c: Dictionary, unit: UnitData) -> int:
	# BoardModel already paid unit.sell_price(); top the refund up to PAC's unique sell price (10).
	if unit == null or c.is_empty() or not has_species(c, unit.id.split("#")[0]):
		return 0
	return maxi(0, int(c.pick.sell_price) - unit.sell_price())

static func preview(c: Dictionary, unit: UnitData, evo: Dictionary) -> CombatEntity:
	if unit == null:
		return null
	var species: String = unit.id.split("#")[0]
	if not has_species(c, species):
		return UnitDetailPanel.preview(unit)
	var model := CombatModel.new(1, false)
	model.star_stats = evo.get("star_stats", {})
	model.emera_params = EmeraData.active_params.duplicate(true)
	model.stats = stats_with(c)
	model.stats[species]["enabled"] = true
	var copy := UnitData.new(unit.id, unit.unit_name, unit.rarity, unit.stars, 0, 1)
	copy.items.assign(unit.items)
	var players: Array[UnitData] = [copy]
	model.setup(players, [])
	return model.entities[0] if not model.entities.is_empty() else null

static func view_of_entity(c: Dictionary, e: CombatEntity, syn: Dictionary) -> Dictionary:
	var view := UnitDetailPanel.view_of_entity(e)
	if view.is_empty() or not has_species(c, str(e.species)):
		return view
	var s: Dictionary = c.species[str(e.species)]
	var raw: Dictionary = s.combat
	var types: Array[String] = []
	types.assign(syn.get("species_types", {}).get(str(e.species), s.types))
	view["types"] = types
	view["stages"] = 1
	view["name"] = str(s.name)
	view["rarity"] = str(s.tier)
	view["rarity_color"] = RosterData.tier_color(str(s.tier))
	var bases: Dictionary = {"DEF": int(raw.defense), "ATK": int(raw.atk), "RANGE": int(raw.range), "SPE_DEF": int(raw.special_defense), "SPEED": int(raw.speed)}
	for st in view.stats:
		if bases.has(str(st.stat)):
			st["base"] = bases[str(st.stat)]
	return view

static func view_of_unit(c: Dictionary, unit: UnitData, evo: Dictionary, syn: Dictionary) -> Dictionary:
	var e := preview(c, unit, evo)
	if e == null:
		return {}
	var result := view_of_entity(c, e, syn)
	result.hp = result.max_hp
	result.items = unit.items.duplicate()
	return result
