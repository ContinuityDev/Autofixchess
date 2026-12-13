extends RefCounted
class_name EggData

const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1
const PATH := "res://data/eggs.json"

static func load_config() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return parsed if parsed is Dictionary else {}

static func validate(c: Dictionary) -> bool:
	for k in ["rng", "eggs", "baby", "hatch", "ditto", "meltan", "legendary", "prices", "units", "combat", "melmetal_passive", "art", "text"]:
		if not c.get(k) is Dictionary:
			return false
	if not c.hatch.get("species") is Array or c.hatch.species.is_empty():
		return false
	if not c.baby.get("unit_thresholds") is Array or not c.baby.get("tier_names") is Array or c.baby.unit_thresholds.size() != c.baby.tier_names.size():
		return false
	return true

static func species_of(id: String) -> String:
	return id.split("#")[0]

static func is_egg(c: Dictionary, species: String) -> bool:
	return species in c.eggs.species

static func sell_adjust(c: Dictionary, unit: UnitData) -> int:
	var s := species_of(unit.id)
	if not c.prices.sell.has(s):
		return 0
	return int(c.prices.sell[s]) - unit.sell_price()

static func baby_ids(c: Dictionary, board: BoardModel, synergy: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for u in board.units.values():
		if u.position_y > 0 and str(c.baby.type) in synergy.get("species_types", {}).get(species_of(u.id), []):
			out.append(u.id)
	out.sort()
	return out

static func baby_tier(c: Dictionary, count: int) -> int:
	var tier := 0
	for t in c.baby.unit_thresholds:
		if count >= int(t):
			tier += 1
	return tier

static func hatch_time(c: Dictionary, tier: int) -> int:
	return int(c.eggs.hatch_stages) - (int(c.eggs.breeder_stages_earlier) if tier >= 2 else 0)

static func can_clone(c: Dictionary, unit: UnitData) -> bool:
	return unit != null and species_of(unit.id) not in c.ditto.no_clone

static func make_unit(c: Dictionary, species: String, id: String, x: int, y: int) -> UnitData:
	if c.units.has(species):
		var d: Dictionary = c.units[species]
		var placed := bool(d.can_be_placed)
		return UnitData.new(id, str(d.name), str(d.rarity), int(d.stars), x, y, placed, true, true, true)
	return UnitData.new(id, species.capitalize(), str(c.hatch.tiers.get(species, "Special")), 1, x, y)

static func inject_species(c: Dictionary, combat: CombatModel) -> void:
	var no_merge: Array = combat.star_no_merge.duplicate()
	for s in c.combat:
		combat.stats[s] = (c.combat[s] as Dictionary).duplicate(true)
		if s not in no_merge:
			no_merge.append(s)
	combat.star_no_merge = no_merge

static func prepare_combat(c: Dictionary, combat: CombatModel, melmetal_hp: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for e in combat.entities:
		if e.team != 0 or e.species != "melmetal":
			continue
		var bonus := int(melmetal_hp.get(e.id, 0))
		e.max_hp += bonus
		e.hp += bonus
		var base := int(c.combat.melmetal.speed)
		var converted := 0
		if e.speed > base:
			converted = roundi(float(e.speed - base) * float(c.melmetal_passive.speed_to_atk))
			e.atk += converted
			e.speed = base
		lines.append("%s hp=%d/%d atk=%d speed=%d bonus=%d converted=%d" % [e.id, e.hp, e.max_hp, e.atk, e.speed, bonus, converted])
	return lines

static func egg_line(lefts: Array) -> String:
	if lefts.is_empty():
		return "Eggs 0"
	var low := int(lefts[0])
	for v in lefts:
		low = mini(low, int(v))
	return "Eggs %d: next hatch in %d" % [lefts.size(), low]

static func offer_view(c: Dictionary, offer: String, gold: int) -> Dictionary:
	if offer.is_empty():
		return {"name": str(c.text.offer_empty), "price": "", "hint": str(c.text.idle), "can_buy": false, "art": str(c.art.icons.egg)}
	var price := int(c.prices.buy.get(offer, 0))
	return {"name": str(c.units[offer].name), "price": "Free" if price == 0 else "%d gold" % price, "hint": str(c.text[offer]),
		"can_buy": gold >= price, "art": str(c.art.portraits[offer])}

static func baby_line(c: Dictionary, babies: int, tier: int) -> String:
	if tier <= 0:
		return "Babies %d: need %d for %s" % [babies, int(c.baby.unit_thresholds[0]), str(c.baby.tier_names[0])]
	return "Babies %d: %s" % [babies, str(c.baby.tier_names[tier - 1])]
