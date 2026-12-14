extends RefCounted
class_name RosterData

const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1
const ALL_WAVES := -1
const DIR := "res://data/roster"
const TIERS := ["Common", "Uncommon", "Rare", "Epic", "Ultra"]
const STAT_KEYS := ["hp", "atk", "defense", "special_defense"]
const COMBAT_KEYS := ["hp", "atk", "defense", "special_defense", "range", "speed", "max_pp"]
const ABILITY_TYPES := ["single", "area", "line", "heal", "buff", "teleport", "noop"]

static func wave_number(file: String) -> int:
	# "wave12.json" -> 12; every other name -> 0
	if not file.begins_with("wave") or not file.ends_with(".json") or file.length() <= 9:
		return 0
	var digits := file.substr(4, file.length() - 9)
	if not digits.is_valid_int() or int(digits) < 1:
		return 0
	return int(digits)

static func wave_paths(max_wave: int = ALL_WAVES) -> Array[String]:
	var numbers: Array[int] = []
	var by_number: Dictionary = {}
	if DirAccess.dir_exists_absolute(DIR):
		for f in DirAccess.get_files_at(DIR):
			var n := wave_number(str(f))
			if n > 0 and (max_wave < 0 or n <= max_wave) and not by_number.has(n):
				numbers.append(n)
				by_number[n] = DIR + "/" + str(f)
	numbers.sort()
	var out: Array[String] = []
	for n in numbers:
		out.append(str(by_number[n]))
	return out

static func load_wave(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

static func _num(v: Variant) -> bool:
	return v is int or v is float

static func validate_wave(w: Dictionary) -> bool:
	if not _num(w.get("version")) or int(w.version) != 1 or not _num(w.get("wave")) or int(w.wave) < 1:
		return false
	if not w.get("order") is Array or not w.get("species") is Dictionary:
		return false
	var order: Array = w.order
	var species: Dictionary = w.species
	if order.is_empty() or order.size() != species.size():
		return false
	for id in order:
		var sid := str(id)
		if not species.get(sid) is Dictionary:
			return false
		var s: Dictionary = species[sid]
		if not s.get("name") is String or not s.get("tier") is String or not TIERS.has(str(s.tier)):
			return false
		for k in ["names", "forms", "types"]:
			if not s.get(k) is Array:
				return false
		if (s.names as Array).size() != 3 or (s.forms as Array).size() != 3 or (s.types as Array).is_empty():
			return false
		if str(s.forms[0]) != sid or sid.contains("#"):
			return false
		if not s.get("combat") is Dictionary or not s.combat.get("ability") is Dictionary:
			return false
		for k in COMBAT_KEYS:
			if not _num(s.combat.get(k)):
				return false
		if not ABILITY_TYPES.has(str(s.combat.ability.get("type", ""))):
			return false
		if not s.get("star_stats") is Dictionary:
			return false
		for star in ["2", "3"]:
			if not s.star_stats.get(star) is Dictionary:
				return false
			for k in STAT_KEYS:
				if not _num(s.star_stats[star].get(k)) or float(s.star_stats[star][k]) < 1.0:
					return false
		for k in STAT_KEYS:
			if float(s.star_stats["3"][k]) < float(s.star_stats["2"][k]):
				return false
	return true

static func load_config(max_wave: int = ALL_WAVES) -> Dictionary:
	var out: Dictionary = {"waves": [], "order": [], "species": {}, "hatch": []}
	for path in wave_paths(max_wave):
		var w := load_wave(path)
		if not validate_wave(w):
			return {}
		for id in w.order:
			var sid := str(id)
			if (out.species as Dictionary).has(sid):
				return {}
			var entry: Dictionary = (w.species[sid] as Dictionary).duplicate(true)
			entry["wave"] = int(w.wave)
			out.species[sid] = entry
			out.order.append(sid)
			if bool(w.get("hatch", false)):
				out.hatch.append(sid)
		out.waves.append(int(w.wave))
	return out

static func validate(c: Dictionary) -> bool:
	# A merged config: at least one species, no id (or form id) that the pinned data already uses.
	if not c.get("species") is Dictionary or not c.get("order") is Array or not c.get("hatch") is Array:
		return false
	if (c.species as Dictionary).is_empty() or (c.order as Array).size() != (c.species as Dictionary).size():
		return false
	# Taken ids (as tools/build_roster_wave.py): combat species, economy tier keys, evolution.json forms, B11 egg units/combat, B12 forms.
	var taken: Dictionary = {}
	for k in CombatData.load_stats():
		taken[str(k)] = true
	for k in EconomyData.load_config().get("unit_tiers", {}):
		taken[str(k)] = true
	var evo_forms: Dictionary = EvolutionData.load_config().get("forms", {})
	for k in evo_forms:
		for f in evo_forms[k]:
			taken[str(f)] = true
	for k in EvoData.load_config().get("forms", {}):
		taken[str(k)] = true
	var eggs: Dictionary = EggData.load_config()
	for k in eggs.get("units", {}):
		taken[str(k)] = true
	for k in eggs.get("combat", {}):
		taken[str(k)] = true
	for sid in c.order:
		if not (c.species as Dictionary).has(str(sid)):
			return false
		for f in c.species[str(sid)].forms:
			if taken.has(str(f)):
				return false
	for sid in c.hatch:
		if not (c.species as Dictionary).has(str(sid)):
			return false
	return true

static func species_of(id: String) -> String:
	return id.split("#")[0]

static func has_species(c: Dictionary, species: String) -> bool:
	return c.get("species", {}).has(species)

static func inject_economy(c: Dictionary, eco: Dictionary) -> void:
	var tiers: Dictionary = eco.get("unit_tiers", {})
	for sid in c.order:
		if not tiers.has(sid):
			tiers[sid] = str(c.species[sid].tier)
	eco["unit_tiers"] = tiers

static func inject_types(c: Dictionary, syn: Dictionary) -> void:
	var types: Dictionary = syn.get("species_types", {})
	for sid in c.order:
		types[sid] = (c.species[sid].types as Array).duplicate()
	syn["species_types"] = types

static func inject_evolution(c: Dictionary, evo: Dictionary) -> void:
	for k in ["names", "star_stats", "forms"]:
		if not evo.get(k) is Dictionary:
			evo[k] = {}
	for sid in c.order:
		var s: Dictionary = c.species[sid]
		evo.names[sid] = (s.names as Array).duplicate()
		evo.star_stats[sid] = (s.star_stats as Dictionary).duplicate(true)
		evo.forms[sid] = (s.forms as Array).duplicate()

static func inject_merge(c: Dictionary, merge_config: Dictionary) -> void:
	if not merge_config.get("names") is Dictionary:
		return
	for sid in c.order:
		merge_config.names[sid] = (c.species[sid].names as Array).duplicate()

static func inject_hatch(c: Dictionary, eggs_config: Dictionary) -> void:
	if not eggs_config.get("hatch") is Dictionary:
		return
	var hatch: Dictionary = eggs_config.hatch
	var list: Array = hatch.get("species", [])
	var tiers: Dictionary = hatch.get("tiers", {})
	for sid in c.hatch:
		if not list.has(sid):
			list.append(sid)
		tiers[sid] = str(c.species[sid].tier)
	hatch["species"] = list
	hatch["tiers"] = tiers

static func inject_species(c: Dictionary, combat: CombatModel) -> void:
	for sid in c.order:
		combat.stats[sid] = (c.species[sid].combat as Dictionary).duplicate(true)

static func inject_caches(c: Dictionary) -> void:
	# Process-wide static caches of pinned classes; additive and idempotent (existing entries are never changed).
	var form_config: Dictionary = EvolutionData._form_config({})
	if form_config.get("forms") is Dictionary:
		for sid in c.order:
			form_config.forms[sid] = (c.species[sid].forms as Array).duplicate()
	UnitView.display_name("", 1)
	var names: Variant = UnitView._evolution_config.get("names")
	if names is Dictionary:
		for sid in c.order:
			names[sid] = (c.species[sid].names as Array).duplicate()
	HudStyle.rarity_tier("")
	var tiers: Variant = HudStyle._economy_config.get("unit_tiers")
	if tiers is Dictionary:
		for sid in c.order:
			if not tiers.has(sid):
				tiers[sid] = str(c.species[sid].tier)

static func stats_with(c: Dictionary) -> Dictionary:
	var stats: Dictionary = CombatData.load_stats()
	for sid in c.order:
		stats[sid] = (c.species[sid].combat as Dictionary).duplicate(true)
	return stats

static func tier_color(tier: String) -> Color:
	return Color(str(EconomyData.load_config().get("tier_colors", {}).get(tier, "#a0a0a0")))

static func preview(c: Dictionary, unit: UnitData, evo: Dictionary) -> CombatEntity:
	if unit == null:
		return null
	var species := species_of(unit.id)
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
	view["stages"] = 3
	view["name"] = str(s.names[clampi(e.stars, 1, 3) - 1])
	view["rarity"] = str(s.tier)
	view["rarity_color"] = tier_color(str(s.tier))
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
