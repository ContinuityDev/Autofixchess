extends RefCounted
class_name EvoData

const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1
const PATH := "res://data/evolutions.json"

static func load_config() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed if parsed is Dictionary else {}

static func validate(c: Dictionary) -> bool:
	for k in ["forms", "mega", "item", "stack", "combat", "art", "text"]:
		if not c.get(k) is Dictionary:
			return false
	for f in c.forms:
		if not c.combat.has(f):
			return false
	for s in c.mega.targets:
		if not c.forms.has(str(c.mega.targets[s])):
			return false
	for s in c.item.stones:
		if not c.forms.has(str(c.item.stones[s])):
			return false
	return c.forms.has(str(c.stack.form))

static func species_of(id: String) -> String:
	return id.split("#")[0]

static func is_form(c: Dictionary, species: String) -> bool:
	return c.forms.has(species)

static func dominant(counts: Dictionary, choices: Array, syn_cfg: Dictionary) -> String:
	# PAC getDominantSynergy over `choices`: higher count, then more thresholds reached, then later in the synergy `types` order.
	var order: Array = syn_cfg.get("types", {}).keys()
	var best := ""
	for t in choices:
		var type := str(t)
		if best.is_empty():
			best = type
			continue
		var c1 := int(counts.get(type, 0))
		var c0 := int(counts.get(best, 0))
		if c1 != c0:
			if c1 > c0:
				best = type
			continue
		var t1 := SynergyModel.tier_of(type, c1, syn_cfg)
		var t0 := SynergyModel.tier_of(best, c0, syn_cfg)
		if t1 != t0:
			if t1 > t0:
				best = type
			continue
		if order.find(type) > order.find(best):
			best = type
	return best

static func mega_form(c: Dictionary, unit: UnitData, counts: Dictionary, syn_cfg: Dictionary) -> String:
	var s := species_of(unit.id)
	if not c.mega.targets.has(s) or unit.stars < int(c.mega.required_stars):
		return ""
	if c.mega.divergent.has(s):
		var d: Dictionary = c.mega.divergent[s]
		return str(d.then) if dominant(counts, d.choices, syn_cfg) == str(d.when) else str(d["else"])
	return str(c.mega.targets[s])

static func stone_form(c: Dictionary, unit: UnitData) -> String:
	if unit == null or species_of(unit.id) != str(c.item.species):
		return ""
	for item in unit.items:
		if c.item.stones.has(item):
			return str(c.item.stones[item])
	return ""

static func inject_types(c: Dictionary, syn_cfg: Dictionary) -> void:
	var types: Dictionary = syn_cfg.get("species_types", {})
	for f in c.forms:
		types[f] = (c.forms[f].types as Array).duplicate()
	syn_cfg["species_types"] = types

static func inject_species(c: Dictionary, combat: CombatModel) -> void:
	var no_merge: Array = combat.star_no_merge.duplicate()
	for s in c.combat:
		combat.stats[s] = (c.combat[s] as Dictionary).duplicate(true)
		if s not in no_merge:
			no_merge.append(s)
	combat.star_no_merge = no_merge

static func mega_line(c: Dictionary, stones: int, granted: bool) -> String:
	if stones > 0:
		return str(c.text.mega_ready) % stones
	if not granted:
		return str(c.text.mega_wait) % int(c.mega.grant_round)
	return str(c.text.mega_used)

static func target_line(c: Dictionary, unit: UnitData, form: String) -> String:
	if unit == null or form.is_empty():
		return str(c.text.target_none)
	return str(c.text.target) % [unit.unit_name, str(c.forms[form].name)]

static func eevee_line(c: Dictionary, board: BoardModel) -> String:
	var n := 0
	for u in board.units.values():
		if species_of(u.id) == str(c.item.species):
			n += 1
	return str(c.text.eevee_none) if n == 0 else str(c.text.eevee) % n

static func magikarp_line(c: Dictionary, board: BoardModel, stacks: Dictionary) -> String:
	var found := false
	var best := 0
	for u in board.units.values():
		if species_of(u.id) == str(c.stack.species):
			found = true
			best = maxi(best, int(stacks.get(u.id, 0)))
	return str(c.text.magikarp) % [best, int(c.stack.stacks_required)] if found else str(c.text.magikarp_none)
