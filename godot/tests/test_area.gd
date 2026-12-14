extends SceneTree

var passed := 0
var failed := 0
var config: Dictionary
var synergies: Dictionary

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func _run() -> void:
	config = AreaData.load_config()
	synergies = SynergyModel.load_config()
	check(not config.is_empty() and AreaData.validate(config), "Load and validate areas.json")
	if config.is_empty() or synergies.is_empty():
		quit(1)
		return
	_test_data()
	_test_offers()
	_test_starters()
	_test_shop_bonus()
	_test_main()
	_test_timer()
	_test_milestones()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_data() -> void:
	var expected := {
		"magma_cavern3":["FIRE","DRAGON","MONSTER"],
		"tiny_woods":["BUG","BABY","NORMAL"],
		"amp_plains":["ELECTRIC","FIELD","SOUND"],
		"mt_travail":["FIGHTING","HUMAN","FOSSIL"],
		"grass_maze":["GRASS","FIELD","NORMAL"],
		"northwind_field":["WATER","FIELD","SOUND"],
		"barren_valley":["ROCK","FIGHTING","GHOST"],
		"crystal_cave1":["PSYCHIC","SOUND","FAIRY"],
		"beach_cave":["AQUATIC","GROUND","FOSSIL"],
		"mt_blaze":["FIRE","FLYING","WILD"],
		"forest_path":["GRASS","BUG","BABY"],
		"murky_cave":["GHOST","GROUND","HUMAN"],
		"craggy_coast":["WATER","FIGHTING","MONSTER"],
		"waterfall_cave":["WATER","GROUND","SOUND"]
	}
	check(config.areas.size() == 14, "Fourteen area definitions (eight originals plus six Polish 3 maps)")
	for entry in config.areas:
		check(expected.has(entry.id) and entry.synergies == expected[entry.id], "Types for " + str(entry.id))
		check(ResourceLoader.exists(entry.background,"Texture2D") and ResourceLoader.exists(entry.preview,"Texture2D"), "Background and preview for " + str(entry.id))
		var icons_exist := true
		for type in entry.synergies:
			icons_exist = icons_exist and ResourceLoader.exists("res://assets/types/%s.png" % type,"Texture2D")
		check(icons_exist, "All three type icons for " + str(entry.id))
	# JSON numbers parse as floats in Godot, so compare the rounds as ints (same requirement).
	var rounds: Array[int] = []
	for r in config.selection_rounds:
		rounds.append(int(r))
	check(rounds == [1,10,20] and float(config.auto_pick_seconds) == 12.0, "Milestone rounds and timeout")
	var invalid := config.duplicate(true)
	invalid.areas[1].id = invalid.areas[0].id
	check(not AreaData.validate(invalid), "Duplicate area ID rejected")
	invalid = config.duplicate(true)
	invalid.areas[0].preview = "res://missing.png"
	check(not AreaData.validate(invalid), "Missing preview rejected")
	invalid = config.duplicate(true)
	invalid.symbols_per_card = [3,2]
	check(not AreaData.validate(invalid), "Inverted symbol range rejected")
	invalid = config.duplicate(true)
	invalid.regional_bonus.copy_multiplier = 0.5
	check(not AreaData.validate(invalid), "Invalid regional multiplier rejected")
	invalid = config.duplicate(true)
	invalid.selection_rounds = [0,10]
	check(not AreaData.validate(invalid), "Nonpositive milestone rejected")
	invalid = config.duplicate(true)
	invalid.areas[0].synergies = ["FIRE","FIRE","DRAGON"]
	check(not AreaData.validate(invalid), "Repeated area synergy rejected")

func _model(seed: int = 1, shop: ShopModel = null) -> AreaModel:
	return AreaModel.new(seed, config, shop, synergies)

func _test_offers() -> void:
	var first := _model(1)
	var second := _model(1)
	check(first.generate_offers() == second.generate_offers() and first.rng.state == second.rng.state, "Same seed gives identical offers, symbols and RNG state")
	var unique_areas := true
	var best_overlap := true
	var symbols_valid := true
	var valid_ids := true
	var known := {}
	for entry in config.areas:
		known[entry.id] = entry
	for seed in range(1,201):
		var model := _model(seed)
		var offers := model.generate_offers()
		unique_areas = unique_areas and offers.size() == 3
		var used := {}
		var symbol_pool := model.symbol_pool()
		for entry in offers:
			var id: String = entry.area_id
			symbols_valid = symbols_valid and entry.symbols.size() >= 2 and entry.symbols.size() <= 3
			for symbol in entry.symbols:
				symbols_valid = symbols_valid and symbol_pool.has(symbol)
			if not known.has(id):
				valid_ids = false
				continue
			unique_areas = unique_areas and not used.has(id)
			var selected_overlap := model.overlap(known[id],entry.symbols)
			for other in known:
				if not used.has(other):
					best_overlap = best_overlap and selected_overlap >= model.overlap(known[other],entry.symbols)
			used[id] = true
	check(unique_areas and valid_ids, "All 200 seeds offer three distinct known areas")
	check(best_overlap, "Each area's overlap is maximal among still-available areas for all 200 seeds")
	check(symbols_valid, "Every card draws two or three symbols from the union")

func _force_offer(model: AreaModel, id: String, round_number: int = 1) -> void:
	# A deterministic fixture for testing a specific region independent of roll ties.
	model.begin_selection(round_number)
	model.offers[0] = {"area_id":id,"symbols":[]}
	model.pick_offer(0)

func _test_starters() -> void:
	var board := BoardModel.new()
	board.gold = 12
	var shop := ShopModel.new(board)
	shop.roll_all()
	var model := _model(7,shop)
	model.current_area_id = "mt_travail"
	var options := model.generate_starters()
	check(options.size() == 3 and options[0] in ["abra","machop"] and options[1] in ["abra","machop"], "Regional candidates have priority until exhausted")
	check(options[0] != options[1] and options[0] != options[2] and options[1] != options[2], "Starter options distinct")
	model.current_area_id = "tiny_woods"
	options = model.generate_starters()
	check(options.size() == 3 and options[0] == "eevee", "Tiny Woods offers Eevee first")
	shop.pool["machop"] = 0
	model.current_area_id = "mt_travail"
	options = model.generate_starters()
	check(options[0] == "abra" and not options.has("machop"), "Exhausted shop species excluded from starters")
	shop.pool["machop"] = 1
	var regional_expected := {
		"magma_cavern3":["charmander","gible","horsea","larvitar","litwick","treecko"],
		"tiny_woods":["azurill","caterpie","eevee"],
		"amp_plains":["eevee","pikachu","squirtle","zubat"],
		"mt_travail":["abra","machop","omanyte","timburr"],
		"grass_maze":["bulbasaur","eevee","squirtle","treecko"],
		"northwind_field":["azurill","eevee","horsea","magikarp","omanyte","squirtle","zubat"],
		"barren_valley":["gastly","geodude","larvitar","litwick","machop","timburr"],
		"crystal_cave1":["abra","azurill","pikachu","zubat"]
	}
	for id in regional_expected:
		model.current_area_id = id
		check(model.regional_species() == regional_expected[id], "Regional species for " + str(id))
	# Fill all bench cells and ensure the pick still closes without side effects.
	for x in range(BoardModel.BOARD_WIDTH):
		board.add_unit(UnitData.new("filler%d" % x,"Filler","Common",1,x,0))
	_force_offer(model,"mt_travail")
	var pool_before := shop.pool.duplicate()
	var slots_before := shop.slots.duplicate()
	check(model.starter_pending and model.pick_starter(0) == "" and not model.is_open(), "Full bench closes starter selection without a grant")
	check(shop.pool == pool_before and shop.slots == slots_before and board.gold == 12 and board.units.size() == 8, "Full bench leaves pool, gold, offers and units unchanged")

	# Configurable pool policy: Special grants never deplete a shop species.
	var fresh_board := BoardModel.new()
	var fresh_shop := ShopModel.new(fresh_board)
	fresh_shop.roll_all()
	var before_special := fresh_shop.pool.duplicate()
	var special := fresh_shop.grant_unit("eevee")
	check(special == "eevee" and fresh_board.get_unit(special).rarity == "Special" and fresh_shop.pool == before_special, "Special starter has correct rarity and consumes no pool copy")
	var custom := config.duplicate(true)
	custom.starters.take_from_pool = false
	var no_take := AreaModel.new(1,custom,fresh_shop,synergies)
	_force_offer(no_take,"magma_cavern3")
	var previous := fresh_shop.pool.duplicate()
	check(no_take.starter_options[0] == "charmander" and not no_take.pick_starter(0).is_empty() and fresh_shop.pool == previous, "Disabled pool consumption preserves stock")

func _sample(shop: ShopModel, target: String, sample_count: int) -> float:
	var hits := 0
	for i in range(sample_count):
		var species := shop._roll_one()
		if species == target:
			hits += 1
		if not species.is_empty():
			shop.pool[species] = int(shop.pool[species]) + 1
	return float(hits) / sample_count

func _test_shop_bonus() -> void:
	var base := ShopModel.new(BoardModel.new(),1)
	var boosted := ShopModel.new(BoardModel.new(),1)
	var model := _model(1,boosted)
	model.current_area_id = "magma_cavern3"
	boosted.set_regional(model.regional_species(true),float(config.regional_bonus.copy_multiplier))
	check(boosted.regional_species == {"charmander":true,"gible":true,"horsea":true,"larvitar":true,"litwick":true,"treecko":true} and boosted.regional_multiplier == 2.0, "Only regional shop-eligible species get a weight bonus")
	var before_base := base.pool.duplicate()
	var before_boost := boosted.pool.duplicate()
	var base_share := _sample(base,"charmander",20000)
	var regional_share := _sample(boosted,"charmander",20000)
	check(base_share >= 0.105 and base_share <= 0.145, "Baseline Charmander share: %.2f%%" % (base_share*100))
	check(regional_share >= 0.18 and regional_share <= 0.22, "Regional Charmander share: %.2f%%" % (regional_share*100))
	check(base.pool == before_base and boosted.pool == before_boost, "20,000 rolls preserve pool after returning each copy")

	var plain := ShopModel.new(BoardModel.new(),61)
	var no_area := ShopModel.new(BoardModel.new(),61)
	var unit_multiplier := ShopModel.new(BoardModel.new(),61)
	no_area.set_regional([],2.0)
	unit_multiplier.set_regional(["charmander"],1.0)
	var identical := true
	var area_rng := _model(61,no_area)
	for i in range(100):
		area_rng.generate_offers()
		plain.roll_all()
		no_area.roll_all()
		unit_multiplier.roll_all()
		identical = identical and plain.slots == no_area.slots and plain.slots == unit_multiplier.slots
		identical = identical and plain.rng.state == no_area.rng.state and plain.rng.state == unit_multiplier.rng.state
		identical = identical and plain.pool == no_area.pool and plain.pool == unit_multiplier.pool
	check(identical, "Empty regional set and multiplier one preserve baseline slots, pool and RNG state")
	boosted.set_regional(["machop","abra","eevee"],2.0)
	check(boosted.regional_species == {"machop":true,"abra":true}, "New region replaces old; Special omitted")

func _new_main(enabled: bool = true):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = enabled
	root.add_child(main)
	return main

func _test_main() -> void:
	var main = _new_main()
	var area: AreaModel = main.area
	var picker: AreaPickerView = main.area_picker
	var board: BoardModel = main.board.model
	var shop: ShopModel = main.shop
	var background := main.get_node("Background") as TextureRect
	check(area.pending and picker.visible and picker.area_cards.size() == 3, "Game opens three-card area picker")
	check(background.texture.resource_path == "res://assets/backgrounds/magma_cavern3.png", "Default background before pick")
	check(picker.mouse_filter == Control.MOUSE_FILTER_STOP and picker.z_index > 100 and picker.size == HudLayout.VIEWPORT.size, "Overlay covers viewport above dragged units and stops mouse input")
	var rectangles_ok := true
	for i in range(3):
		rectangles_ok = rectangles_ok and picker.area_cards[i].get_global_rect().is_equal_approx(Rect2(270+480*i,230,420,600))
	check(rectangles_ok, "Area cards use exact screen rectangles")
	main.hud.phase_changed.emit("TOGGLE")
	check(board.phase == "PICK" and main.combat == null, "HUD Fight action is blocked while selection pending")
	check(not area.pick_offer(-1) and not area.pick_offer(3) and area.pending, "Invalid offer indexes leave pending step untouched")
	var chosen: String = area.offers[1].area_id
	var expected := area.area_by_id(chosen)
	var old_size := background.size
	var old_pos := background.position
	var old_stretch := background.stretch_mode
	var old_modulate := background.modulate
	var shop_slots := shop.slots.duplicate()
	var pool := shop.pool.duplicate()
	var gold := board.gold
	var demos := board.units.duplicate()
	var first_free := shop.bench_slot()
	picker.area_cards[1].pressed.emit()
	check(area.current_area_id == chosen and area.history == [chosen] and background.texture.resource_path == expected.background, "Card 1 sets area, history and background")
	check(background.size == old_size and background.position == old_pos and background.stretch_mode == old_stretch and background.modulate == old_modulate, "Background transform and tint unchanged")
	var expected_regional := {}
	for id in area.regional_species(true):
		expected_regional[id] = true
	check(shop.regional_species == expected_regional and shop.regional_multiplier == 2.0, "Picked area updates shop weighting")
	check(shop.slots == shop_slots and shop.pool == pool and board.gold == gold, "Area pick does not reroll, deplete pool or charge")
	check(area.starter_pending and picker.visible and picker.starter_cards.size() == 3, "Round one transitions to three starter options")
	check(area.pick_starter(-1) == "" and area.starter_pending, "Invalid starter index does not close step")
	var species := area.starter_options[0]
	var id := area.pick_starter(0)
	var granted := board.get_unit(id)
	check(granted != null and granted.position_x == first_free and granted.position_y == 0 and granted.stars == 1 and granted.id.split("#")[0] == species and granted.rarity == shop.tier_of(species), "Free one-star starter appears at leftmost bench slot with species and tier")
	check(board.gold == gold and shop.slots == shop_slots and board.units.size() == demos.size()+1, "Starter costs no gold, touches no offers, and adds exactly one unit")
	var demo_intact := true
	for demo in demos:
		demo_intact = demo_intact and board.get_unit(demo) == demos[demo]
	check(demo_intact, "All six demo units preserved")
	var expected_pool := pool.duplicate()
	if expected_pool.has(species):
		expected_pool[species] = int(expected_pool[species]) - 1
	check(shop.pool == expected_pool, "Starter removes exactly one unreserved shop copy when eligible")
	check(not area.is_open() and not picker.visible and main.board.unit_nodes.has(id), "Starter closes modal and synchronizes unit visuals")
	check(area.pick_starter(0) == "" and not area.pick_offer(0), "Duplicate picks ignored")
	main.free()

func _test_timer() -> void:
	var main = _new_main()
	var area: AreaModel = main.area
	var chosen: String = area.offers[0].area_id
	area.advance_timer(12)
	check(area.current_area_id == chosen and area.starter_pending and area.timer_left == 12.0 and main.area_picker.visible, "Timeout chooses area zero and resets starter countdown")
	var starter := area.starter_options[0]
	area.advance_timer(12)
	var granted: UnitData = main.board.model.get_unit_at(6,0)
	check(not area.is_open() and not main.area_picker.visible and granted != null and granted.id.split("#")[0] == starter, "Second timeout chooses starter zero and closes modal")
	main.free()
	main = _new_main()
	area = main.area
	chosen = area.offers[2].area_id
	main.area_picker.area_cards[2].pressed.emit()
	check(area.current_area_id == chosen, "Clicking third area card selects correct offer")
	main.free()
	var no_timeout := config.duplicate(true)
	no_timeout.auto_pick_seconds = 0
	var model := AreaModel.new(1,no_timeout,null,synergies)
	model.begin_selection(1)
	model.advance_timer(100)
	check(model.pending and model.timer_left == 0.0, "Zero timeout disables automatic pick")
	main = _new_main(false)
	check(not main.area_selection_enabled and not main.area.is_open() and not main.area_picker.visible and main.area.history.is_empty(), "Pre-tree opt-out skips initial picker")
	main.free()

func _complete(main) -> void:
	main.start_fight()
	for entity in main.combat.entities:
		if entity.team == 1:
			entity.hp = 0
	main.advance_fight(20)
	main.end_fight()

func _test_milestones() -> void:
	var main = _new_main()
	var area: AreaModel = main.area
	area.pick_offer(0)
	area.pick_starter(0)
	check(main.board.place_unit("pikachu",2,3), "Place unit for round simulation")
	var premature := false
	for i in range(1,10):
		_complete(main)
		if i < 9:
			premature = premature or area.is_open()
	check(not premature and main.economy.round_number == 10 and area.pending and area.offers.size() == 3 and main.area_picker.visible, "Completed rounds open next selection exactly at round ten")
	var next_id: String = area.offers[1].area_id
	var previous_count: int = main.board.model.units.size()
	area.pick_offer(1)
	check(area.current_area_id == next_id and area.history.size() == 2 and not area.starter_pending and not area.is_open() and main.board.model.units.size() == previous_count, "Round ten selection replaces area with no starter")
	var offers := area.offers.duplicate(true)
	var history := area.history.duplicate()
	var state := area.rng.state
	main.start_fight()
	main.end_fight()
	check(main.economy.round_number == 10 and area.history == history and area.offers == offers and area.rng.state == state and not area.is_open(), "Early exit leaves round, offers and picker unchanged")
	for i in range(10,20):
		_complete(main)
	check(main.economy.round_number == 20 and area.pending and area.offers.size() == 3, "Round twenty opens new selection")
	area.pick_offer(0)
	check(area.history.size() == 3 and not area.is_open(), "Round twenty selection completes without starter")
	main.free()
