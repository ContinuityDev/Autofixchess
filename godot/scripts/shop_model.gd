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
		var ticket := rng.randi_range(1, total)
		for id in _species_by_tier[tier]:
			ticket -= int(pool[id])
			if ticket <= 0:
				pool[id] = int(pool[id]) - 1
				return id
	return ""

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

func buy(index: int) -> bool:
	if not can_buy(index):
		return false
	var species := slots[index]
	var id := species
	var suffix := 1
	while board.units.has(id):
		id = "%s#%d" % [species, suffix]
		suffix += 1
	var unit := UnitData.new(id, species.capitalize(), tier_of(species), 1, bench_slot(), 0)
	if not board.add_unit(unit):
		return false
	board.gold -= cost_of(species)
	slots[index] = ""
	unit_bought.emit(id)
	return true

func return_sold_unit(unit: UnitData) -> void:
	var species: String = unit.id.split("#")[0]
	if pool.has(species):
		pool[species] = int(pool[species]) + roundi(pow(float(config.copies_per_star), unit.stars - 1))
