extends RefCounted
class_name AreaModel

signal state_changed
signal timer_changed
signal area_picked(area_id: String)

var config: Dictionary
var synergy_config: Dictionary
var shop: ShopModel
var rng := RandomNumberGenerator.new()
var pending := false
var starter_pending := false
var current_area_id := ""
var history: Array[String] = []
var timer_left := 0.0
var current_round := 0
var offers: Array[Dictionary] = []
var starter_options: Array[String] = []

# A negative seed selects the configured seed. Models without a shop can still
# generate and test offers in isolation.
func _init(seed: int = -1, p_config: Dictionary = {}, p_shop: ShopModel = null, p_synergy_config: Dictionary = {}) -> void:
	config = AreaData.load_config() if p_config.is_empty() else p_config
	synergy_config = SynergyModel.load_config() if p_synergy_config.is_empty() else p_synergy_config
	shop = p_shop
	rng.seed = int(config.get("seed", 1)) if seed < 0 else seed

func enabled() -> bool:
	return bool(config.get("enabled", false))

func is_open() -> bool:
	return pending or starter_pending

func area_by_id(id: String) -> Dictionary:
	for entry in config.get("areas", []):
		if entry.id == id:
			return entry
	return {}

func current_area() -> Dictionary:
	return area_by_id(current_area_id)

func symbol_pool() -> Array[String]:
	var unique := {}
	for entry in config.get("areas", []):
		for type in entry.synergies:
			unique[type] = true
	var symbols: Array[String] = []
	symbols.assign(unique.keys())
	symbols.sort()
	return symbols

func overlap(area: Dictionary, symbols: Array) -> int:
	var total := 0
	for type in area.synergies:
		if type in symbols:
			total += 1
	return total

func generate_offers() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not enabled():
		return result
	var symbols := symbol_pool()
	var remaining: Array = config.areas.duplicate()
	var card_count := mini(int(config.offers_per_selection), remaining.size())
	# Draw every card's symbols first; only afterwards resolve the area ties.
	for i in range(card_count):
		var selected: Array[String] = []
		var count := rng.randi_range(int(config.symbols_per_card[0]), int(config.symbols_per_card[1]))
		for j in range(count):
			selected.append(symbols[rng.randi_range(0, symbols.size() - 1)])
		result.append({"area_id": "", "symbols": selected})
	for entry in result:
		var highest := -1
		var candidates: Array[Dictionary] = []
		for area in remaining:
			var score := overlap(area, entry.symbols)
			if score > highest:
				highest = score
				candidates.clear()
			if score == highest:
				candidates.append(area)
		var chosen: Dictionary = candidates[0] if candidates.size() == 1 else candidates[rng.randi_range(0, candidates.size() - 1)]
		entry.area_id = str(chosen.id)
		remaining.erase(chosen)
	return result

func _contains_round(rounds: Array, round_number: int) -> bool:
	for value in rounds:
		if int(value) == round_number:
			return true
	return false

func is_selection_round(round_number: int) -> bool:
	return enabled() and _contains_round(config.selection_rounds, round_number)

func begin_selection(round_number: int) -> bool:
	if not is_selection_round(round_number):
		return false
	current_round = round_number
	offers = generate_offers()
	starter_options.clear()
	pending = not offers.is_empty()
	starter_pending = false
	timer_left = float(config.auto_pick_seconds) if pending else 0.0
	state_changed.emit()
	return pending

func _is_regional(species: String, selected_area: Dictionary) -> bool:
	var types: Array = synergy_config.get("species_types", {}).get(species, [])
	for type in selected_area.get("synergies", []):
		if type in types:
			return true
	return false

func regional_species(shop_only := false) -> Array[String]:
	var result: Array[String] = []
	var selected_area := current_area()
	if selected_area.is_empty():
		return result
	for species in synergy_config.get("species_types", {}):
		if shop_only and (shop == null or not shop.pool.has(species)):
			continue
		if _is_regional(species, selected_area):
			result.append(species)
	result.sort()
	return result

func generate_starters() -> Array[String]:
	var result: Array[String] = []
	if not enabled() or current_area_id.is_empty():
		return result
	var available: Array[String] = []
	available.assign(config.starters.candidates)
	available.sort()
	var take_from_pool := bool(config.starters.take_from_pool)
	var eligible: Array[String] = []
	var preferred: Array[String] = []
	var selected_area := current_area()
	for species in available:
		if take_from_pool and shop != null and shop.pool.has(species) and int(shop.pool[species]) <= 0:
			continue
		eligible.append(species)
		if _is_regional(species, selected_area):
			preferred.append(species)
	for i in range(mini(int(config.starters.count), eligible.size())):
		var choices: Array[String] = preferred if not preferred.is_empty() else eligible
		var species := choices[rng.randi_range(0, choices.size() - 1)]
		result.append(species)
		eligible.erase(species)
		preferred.erase(species)
	return result

func pick_offer(index: int) -> bool:
	if not pending or index < 0 or index >= offers.size():
		return false
	current_area_id = str(offers[index].area_id)
	history.append(current_area_id)
	pending = false
	starter_pending = false
	timer_left = 0.0
	if _contains_round(config.starters.rounds, current_round):
		starter_options = generate_starters()
		starter_pending = not starter_options.is_empty()
		if starter_pending:
			timer_left = float(config.auto_pick_seconds)
	area_picked.emit(current_area_id)
	state_changed.emit()
	return true

func pick_starter(index: int) -> String:
	if not starter_pending or index < 0 or index >= starter_options.size():
		return ""
	var species := starter_options[index]
	starter_pending = false
	timer_left = 0.0
	var id := ""
	if shop != null:
		id = shop.grant_unit(species, bool(config.starters.take_from_pool))
	state_changed.emit()
	return id

func advance_timer(seconds: float) -> void:
	if not is_open() or float(config.get("auto_pick_seconds", 0.0)) <= 0.0 or seconds <= 0.0:
		return
	var remaining := seconds
	while is_open() and remaining >= timer_left:
		remaining -= timer_left
		timer_left = 0.0
		if pending:
			pick_offer(0)
		else:
			pick_starter(0)
		if not is_open():
			break
	if is_open():
		timer_left = maxf(0.0, timer_left - remaining)
	timer_changed.emit()
