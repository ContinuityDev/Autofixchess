extends RefCounted
class_name ShopModel

signal unit_bought(unit_id: String)

var board: BoardModel
var config: Dictionary
var pool: Dictionary = {} # Species -> remaining unreserved copies.
var slots: Array[String] = [] # Empty string denotes an empty offer.
var locked := false
var rng := RandomNumberGenerator.new()
var _species_by_tier: Dictionary = {}
var regional_species: Dictionary = {}
var regional_multiplier := 1.0

func _init(p_board: BoardModel, seed: int = 1, p_config: Dictionary = {}) -> void:
	board = p_board
	config = EconomyData.load_config() if p_config.is_empty() else p_config
	rng.seed = seed
	if config.is_empty():
		return
	for tier in config.tiers:
		_species_by_tier[tier] = []
	var species: Array = config.unit_tiers.keys()
	species.sort()
	for id in species:
		var tier: String = config.unit_tiers[id]
		if not _species_by_tier.has(tier):
			continue
		_species_by_tier[tier].append(id)
		pool[id] = int(config.pool_copies_by_tier[tier])
	slots.resize(int(config.shop_size))
	slots.fill("")
	board.unit_sold.connect(return_sold_unit)

func tier_of(species_id: String) -> String:
	return str(config.unit_tiers.get(species_id, "Special"))

func cost_of(species_id: String) -> int:
	return int(config.buy_cost_by_tier.get(tier_of(species_id), 0))

func bench_slot() -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if board.get_unit_at(x, 0) == null:
			return x
	return -1

func _pool_total(tier: String) -> int:
	var total := 0
	for id in _species_by_tier[tier]:
		total += int(pool[id])
	return total

func _roll_one() -> String:
	var tiers: Array = config.tiers
	var level := clampi(board.level, int(config.starting_level), int(config.max_level))
	var odds: Array = config.tier_odds_by_level[str(level)]
	var r := rng.randf()
	var cumulative := 0.0
	var selected := tiers.size() - 1
	for i in range(tiers.size()):
		cumulative += float(odds[i])
		if r <= cumulative:
			selected = i
			break
	# Search the rolled tier, then all lower tiers, then all higher tiers.
	var order: Array[int] = []
	for i in range(selected, -1, -1):
		order.append(i)
	for i in range(selected + 1, tiers.size()):
		order.append(i)
	for i in order:
		var tier: String = tiers[i]
		var total := _pool_total(tier)
		if total == 0:
			continue
		if not regional_species.is_empty() and regional_multiplier != 1.0:
			return _roll_weighted(tier)
		# Keep this original integer-ticket path (including RNG consumption)
		# exactly as before when no regional bonus is active.
		var ticket := rng.randi_range(1, total)
		for id in _species_by_tier[tier]:
			ticket -= int(pool[id])
			if ticket <= 0:
				pool[id] = int(pool[id]) - 1
				return id
	return ""

func set_regional(species: Array, multiplier: float) -> void:
	regional_species.clear()
	regional_multiplier = maxf(1.0, multiplier)
	for id in species:
		if pool.has(id):
			regional_species[id] = true

func _weight(id: String) -> float:
	return float(pool[id]) * (regional_multiplier if regional_species.has(id) else 1.0)

func _roll_weighted(tier: String) -> String:
	var total_weight := 0.0
	for id in _species_by_tier[tier]:
		total_weight += _weight(id)
	var ticket := rng.randf() * total_weight
	var last := ""
	for id in _species_by_tier[tier]:
		var weight := _weight(id)
		if weight <= 0.0:
			continue
		last = id
		if ticket < weight:
			pool[id] = int(pool[id]) - 1
			return id
		ticket -= weight
	# randf can equal 1.0; the last nonempty species owns that endpoint.
	if not last.is_empty():
		pool[last] = int(pool[last]) - 1
	return last

func _return_offers() -> void:
	for i in range(slots.size()):
		if slots[i] != "":
			pool[slots[i]] = int(pool[slots[i]]) + 1
			slots[i] = ""

func _fill_empty() -> void:
	for i in range(slots.size()):
		if slots[i] == "":
			slots[i] = _roll_one()

func roll_all() -> void:
	_return_offers()
	_fill_empty()

func can_refresh() -> bool:
	return board.phase == BoardModel.PHASE_PICK and board.gold >= int(config.refresh_cost)

func refresh() -> bool:
	if not can_refresh():
		return false
	board.gold -= int(config.refresh_cost)
	roll_all()
	return true

func toggle_lock() -> void:
	locked = not locked

func next_round() -> void:
	if locked:
		_fill_empty()
	else:
		roll_all()
	locked = false

func can_buy(index: int) -> bool:
	return (board.phase == BoardModel.PHASE_PICK
		and index >= 0 and index < slots.size()
		and slots[index] != "" and board.gold >= cost_of(slots[index])
		and bench_slot() >= 0)

func _insert_unit(species: String) -> String:
	var x := bench_slot()
	if x < 0 or not config.unit_tiers.has(species):
		return ""
	var id := species
	var suffix := 1
	while board.units.has(id):
		id = "%s#%d" % [species, suffix]
		suffix += 1
	var unit := UnitData.new(id, species.capitalize(), tier_of(species), 1, x, 0)
	return id if board.add_unit(unit) else ""

func buy(index: int) -> bool:
	if not can_buy(index):
		return false
	var species := slots[index]
	var id := _insert_unit(species)
	if id.is_empty():
		return false
	board.gold -= cost_of(species)
	slots[index] = ""
	unit_bought.emit(id)
	return true

# Free starter: no gold or offer changes. Only a newly granted shop
# species consumes an unreserved copy, when configured to do so.
func grant_unit(species: String, take_from_pool: bool = true) -> String:
	if take_from_pool and pool.has(species) and int(pool[species]) <= 0:
		return ""
	var id := _insert_unit(species)
	if id.is_empty():
		return ""
	if take_from_pool and pool.has(species):
		pool[species] = int(pool[species]) - 1
	unit_bought.emit(id)
	return id

func return_sold_unit(unit: UnitData) -> void:
	var species: String = unit.id.split("#")[0]
	if pool.has(species):
		pool[species] = int(pool[species]) + roundi(pow(float(config.copies_per_star), unit.stars - 1))
