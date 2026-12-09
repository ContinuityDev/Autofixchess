extends SceneTree

var checks := 0
var failures := 0
var config: Dictionary

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	checks += 1
	if ok:
		print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)

func _expected_pool_total() -> int:
	var total := 0
	for species in config.unit_tiers:
		var tier: String = config.unit_tiers[species]
		if config.tiers.has(tier):
			total += int(config.pool_copies_by_tier[tier])
	return total

func _total(pool: Dictionary) -> int:
	var total := 0
	for value in pool.values():
		total += int(value)
	return total

func _conserved(shop: ShopModel, initial: Dictionary, owned: Array[String] = []) -> bool:
	var accounted := shop.pool.duplicate()
	for id in shop.slots:
		if id != "":
			accounted[id] = int(accounted[id]) + 1
	for id in owned:
		accounted[id] = int(accounted[id]) + 1
	return accounted == initial

func _run() -> void:
	config = EconomyData.load_config()
	check(not config.is_empty() and EconomyData.validate(config), "Data loads and validates")
	if config.is_empty():
		quit(1)
		return
	check(int(config.shop_size) == 6 and int(config.refresh_cost) == 1, "Shop size and refresh price")
	var costs: Dictionary = config.buy_cost_by_tier
	check(costs.Common == 1 and costs.Uncommon == 2 and costs.Rare == 3 and costs.Epic == 4 and costs.Ultra == 5, "Tier purchase costs")
	var invalid := config.duplicate(true)
	invalid.income.interest_per_gold = 0
	check(not EconomyData.validate(invalid), "Reject invalid interest divisor")
	invalid = config.duplicate(true)
	invalid.tier_odds_by_level["2"] = [0, 0, 0, 0, 0]
	check(not EconomyData.validate(invalid), "Reject invalid odds row")

	_test_pool_and_refresh()
	_test_buy_and_sell()
	_test_lock_and_fallback()
	_test_income()
	_test_xp()
	_test_main()
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_pool_and_refresh() -> void:
	var board := BoardModel.new()
	check(board.gold == 0, "Standalone BoardModel preserves starting gold")
	var economy := EconomyModel.new(board, config)
	var shop := ShopModel.new(board, 17, config)
	var initial := shop.pool.duplicate()
	check(board.gold == 5 and board.level == 2 and economy.xp == 0 and economy.round_number == 1, "New game economy")
	check(initial.pikachu == 27 and initial.machop == 22 and initial.bulbasaur == 18 and initial.gastly == 10, "Initial per-species pool copies")
	check(not initial.has("eevee") and not initial.has("magikarp") and not initial.has("egg") and not initial.has("nest"), "Special units excluded from pool")
	shop.roll_all()
	check(shop.slots.size() == 6 and not shop.slots.has(""), "Initial six filled offers")
	check(_total(initial) - _total(shop.pool) == 6 and _conserved(shop, initial), "Initial offers reserve exactly six copies")
	var same_board := BoardModel.new()
	var same := ShopModel.new(same_board, 17, config)
	var different_board := BoardModel.new()
	var different := ShopModel.new(different_board, 18, config)
	same.roll_all()
	different.roll_all()
	var matching := shop.slots == same.slots
	var divergent := shop.slots != different.slots
	var common_only := true
	var conserved := true
	for i in range(200):
		shop.roll_all()
		same.roll_all()
		different.roll_all()
		matching = matching and shop.slots == same.slots
		divergent = divergent or shop.slots != different.slots
		conserved = conserved and _conserved(shop, initial)
		for id in shop.slots:
			common_only = common_only and shop.tier_of(id) == "Common"
	check(common_only, "Level two always offers Common with a stocked pool")
	check(matching and divergent, "Same seed reproduces sequences; different seed diverges")
	check(conserved, "Repeated rolls return all unsold copies")
	board.gold = 5
	shop.toggle_lock()
	var prior_rng := shop.rng.state
	same.roll_all()
	check(shop.refresh() and board.gold == 4, "Refresh costs one gold")
	check(shop.locked and shop.rng.state != prior_rng and shop.slots == same.slots, "Refresh rerolls every slot and preserves lock")
	check(_conserved(shop, initial), "Refresh returns unsold offers before reserving the next shop")
	board.gold = 0
	var offers := shop.slots.duplicate()
	var pool := shop.pool.duplicate()
	prior_rng = shop.rng.state
	check(not shop.refresh() and board.gold == 0 and shop.slots == offers and shop.pool == pool and shop.rng.state == prior_rng and shop.locked, "Unaffordable refresh is atomic")

func _test_buy_and_sell() -> void:
	var board := BoardModel.new()
	var economy := EconomyModel.new(board, config)
	var shop := ShopModel.new(board, 1, config)
	shop.roll_all()
	var species := shop.slots[0]
	var reserved := shop.pool.duplicate()
	# A demo already owns the species, but does not consume a pool copy.
	board.add_unit(UnitData.new(species, species.capitalize(), "Common", 1, 0, 0))
	check(shop.pool == reserved, "Demo units do not deplete the shop pool")
	var gold_before := board.gold
	check(shop.buy(0), "Buy succeeds with gold and bench space")
	var bought := board.get_unit_at(1, 0)
	check(bought != null and bought.id == species + "#1" and bought.stars == 1 and bought.rarity == "Common", "Purchased unit has unique ID in left-most free bench cell")
	check(board.gold == gold_before - shop.cost_of(species) and shop.slots[0] == "" and shop.pool == reserved, "Purchase charges tier cost and retains reservation")
	if bought == null:
		return
	var price := bought.sell_price()
	check(board.sell(bought.id) and board.gold == gold_before - shop.cost_of(species) + price, "Selling uses unchanged UnitData sell price")
	check(int(shop.pool[species]) == int(reserved[species]) + 1, "One-star sale returns one copy")
	for stars in [2, 3]:
		var id := "%s#star%d" % [species, stars]
		var star_unit := UnitData.new(id, species.capitalize(), "Common", stars, 1, 0)
		board.add_unit(star_unit)
		var copies_before := int(shop.pool[species])
		var sale_gold := board.gold
		var legacy_price := star_unit.sell_price()
		check(board.sell(id) and shop.pool[species] == copies_before + (3 if stars == 2 else 9) and board.gold == sale_gold + legacy_price, "%d-star sale returns correct copies and unchanged price" % stars)
	board.add_unit(UnitData.new("egg", "Egg", "Epic", 1, 1, 0))
	var before_special := shop.pool.duplicate()
	check(board.sell("egg") and shop.pool == before_special, "Special sale does not affect pool")
	board.gold = 0
	var before := shop.slots.duplicate()
	var before_pool := shop.pool.duplicate()
	var before_units := board.units.duplicate()
	check(not shop.buy(1) and board.gold == 0 and shop.slots == before and shop.pool == before_pool and board.units == before_units, "Insufficient gold leaves shop and bench unchanged")
	board.gold = 100
	for x in range(BoardModel.BOARD_WIDTH):
		if board.get_unit_at(x, 0) == null:
			board.add_unit(UnitData.new("filler%d" % x, "Filler", "Common", 1, x, 0))
	before_units = board.units.duplicate()
	check(not shop.buy(1) and board.gold == 100 and shop.slots == before and shop.pool == before_pool and board.units == before_units, "Full bench purchase fails atomically")
	check(not shop.buy(-1) and not shop.buy(shop.slots.size()), "Out-of-range offers rejected")
	board.set_phase(BoardModel.PHASE_FIGHT)
	check(not shop.buy(1) and not shop.refresh() and not economy.buy_xp() and board.gold == 100, "Paid shop actions disabled during fight")

func _test_lock_and_fallback() -> void:
	var board := BoardModel.new()
	board.gold = 100
	var shop := ShopModel.new(board, 30, config)
	shop.roll_all()
	check(shop.buy(2), "Create an empty slot for locked round")
	var remaining := shop.slots.duplicate()
	shop.toggle_lock()
	shop.next_round()
	var kept := true
	for i in range(remaining.size()):
		if i != 2:
			kept = kept and remaining[i] == shop.slots[i]
	check(kept and shop.slots[2] != "" and not shop.locked, "Locked shop keeps offers, refills empty slot and unlocks")
	# Mirror the RNG and reservations to confirm an unlocked round is a full roll.
	var same := ShopModel.new(board, 30, config)
	same.slots.assign(shop.slots)
	same.pool = shop.pool.duplicate()
	same.rng.state = shop.rng.state
	same.roll_all()
	shop.next_round()
	check(shop.slots == same.slots and shop.pool == same.pool and shop.rng.state == same.rng.state, "Unlocked round rerolls all slots")

	# Force an absent Epic tier and examine lower/higher fallback and exhaustion.
	var forced := config.duplicate(true)
	forced.tier_odds_by_level["9"] = [0, 0, 0, 1, 0]
	forced.unit_tiers["gible"] = "Special" # the only Epic species leaves the pool, so Epic is absent
	board.set_level(9)
	var fallback := ShopModel.new(board, 1, forced)
	fallback.roll_all()
	var lower_only := true
	for id in fallback.slots:
		lower_only = lower_only and fallback.tier_of(id) == "Rare"
	check(lower_only, "Missing tier falls back to nearest stocked lower tier")
	fallback._return_offers()
	for id in fallback.pool:
		if id != "gastly":
			fallback.pool[id] = 0
	fallback.roll_all()
	check(fallback.slots.count("gastly") == 6, "When no lower tier remains, roll from higher tier")
	fallback._return_offers()
	for id in fallback.pool:
		fallback.pool[id] = 0
	fallback.roll_all()
	check(fallback.slots.count("") == 6, "Exhausted pool yields empty slots")

func _test_income() -> void:
	var board := BoardModel.new()
	var economy := EconomyModel.new(board, config)
	for pair in [[0, 0], [23, 2], [50, 5], [99, 5]]:
		board.gold = pair[0]
		check(economy.interest() == pair[1] and economy.income() == 5 + pair[1], "Base income and interest at %d gold" % pair[0])
	board.gold = 9
	economy.record_result("WIN")
	check(board.gold == 10 and economy.interest() == 1 and economy.streak_type == "WIN" and economy.streak_value == 0, "First win adds bonus before interest and starts streak")
	economy.record_result("WIN")
	check(board.gold == 11 and economy.streak_value == 1, "Two wins")
	economy.record_result("WIN")
	check(board.gold == 12 and economy.streak_value == 2, "Three wins")
	economy.record_result("LOSS")
	check(board.gold == 12 and economy.streak_type == "LOSS" and economy.streak_value == 0, "Loss resets streak and gives no bonus")
	economy.record_result("LOSS")
	economy.record_result("DRAW")
	check(board.gold == 12 and economy.streak_type == "LOSS" and economy.streak_value == 1, "Draw preserves streak and gives no bonus")
	for i in range(5):
		economy.record_result("LOSS")
	check(economy.streak_value == 6 and economy.streak_bonus() == 5, "Seven losses cap streak bonus at five")
	var payout := economy.income()
	var before := board.gold
	economy.complete_round()
	check(board.gold == before + payout and economy.round_number == 2 and board.level == 3 and economy.xp == 0, "Completed round pays income and grants passive XP")

func _test_xp() -> void:
	var board := BoardModel.new()
	var economy := EconomyModel.new(board, config)
	board.gold = 4
	check(economy.buy_xp() and board.gold == 0 and board.level == 3 and economy.xp == 2, "Four gold buys four XP, carrying two beyond level two")
	check(board.max_team_size() == 3, "Level-up increases team size")
	check(not economy.buy_xp() and board.gold == 0 and economy.xp == 2, "Insufficient gold prevents XP purchase")
	economy.xp = 5
	board.gold = 4
	check(economy.buy_xp() and board.level == 4 and economy.xp == 3 and board.gold == 0, "Excess XP carries from level three to four")
	economy.manual_level(-1)
	check(board.level == 3 and economy.xp == 0, "Manual override resets XP")
	economy.add_xp(16)
	check(board.level == 5 and economy.xp == 0, "XP crosses multiple levels")
	economy.add_xp(10000)
	check(board.level == 9 and economy.xp == 0 and economy.xp_needed() == 0, "Max level discards excess XP")
	board.gold = 4
	check(not economy.buy_xp() and board.gold == 4, "Buying XP at max level fails without charging")
	economy.add_xp(2)
	check(economy.xp == 0, "Passive XP stays zero at max level")

func _test_main() -> void:
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var board: BoardModel = main.board.model
	var shop: ShopModel = main.shop
	var economy: EconomyModel = main.economy
	check(board.gold == 5 and board.phase == "PICK" and board.level == 2 and shop.slots.size() == 6 and not shop.slots.has(""), "Main starts PICK with initial shop, gold and level")
	check(board.units.size() == 6 and _total(shop.pool) == _expected_pool_total() - 6, "Six demo units do not consume pool; only six offers do")
	check(main.shop_view.cards.size() == 6 and main.shop_view.position.y >= 881, "Shop view has six bottom cards")
	check(main.board.place_unit("pikachu", 2, 3), "Place unit for integration fight")
	var offers := shop.slots.duplicate()
	var pool := shop.pool.duplicate()
	var state := shop.rng.state
	var before_gold := board.gold
	shop.toggle_lock()
	main.start_fight()
	check(main.shop_view.refresh_button.disabled and main.shop_view.xp_button.disabled and not main.shop_view.lock_button.disabled, "Fight disables purchases but keeps lock available")
	var cards_disabled := true
	for card in main.shop_view.cards:
		cards_disabled = cards_disabled and card.disabled
	check(cards_disabled, "Every shop card is disabled during FIGHT")
	main.shop_view.lock_button.pressed.emit()
	check(not shop.locked, "Lock can be toggled during FIGHT")
	main.shop_view.lock_button.pressed.emit()
	main.advance_fight(2000)
	check(not main.combat.finished, "Integration fixture still fighting at two seconds")
	main.end_fight()
	check(board.gold == before_gold and board.level == 2 and economy.xp == 0 and economy.round_number == 1 and economy.streak_type == "", "Early exit grants no income, XP or round progress")
	check(offers == shop.slots and pool == shop.pool and shop.rng.state == state and shop.locked, "Early exit leaves shop, RNG and lock unchanged")
	# Force the result through the real combat model, to exercise both result
	# recognition and returning to PICK without waiting for a full fight.
	board.gold = 9
	main.start_fight()
	for entity in main.combat.entities:
		if entity.team == 1:
			entity.hp = 0
	main.advance_fight(20)
	check(main.combat.finished and main.combat.result == "WIN" and board.gold == 10 and economy.round_number == 1, "Result applies one win bonus immediately, not round income")
	main.advance_fight(2000)
	check(board.gold == 10 and economy.streak_value == 0, "Repeated result updates cannot duplicate bonus")
	main.end_fight()
	check(board.gold == 16 and economy.round_number == 2 and board.level == 3 and board.phase == "PICK", "Return pays base plus interest after win bonus and passive XP")
	check(shop.slots == offers and shop.rng.state == state and not shop.locked, "Completed locked round retains all offers and unlocks")
	main.end_fight()
	check(board.gold == 16 and economy.round_number == 2, "Repeated Return cannot pay a round twice")
	check(not main.shop_view.cards[0].disabled, "Affordable card is enabled on return to PICK")
	var purchase_cost := shop.cost_of(shop.slots[0])
	main.shop_view.cards[0].pressed.emit()
	check(shop.slots[0] == "" and board.gold == 16 - purchase_cost, "Integrated card purchase")
	var unit := board.get_unit_at(0, 0)
	check(unit != null and main.board.unit_nodes.has(unit.id), "Bought unit immediately has a board view")
	main.free()
