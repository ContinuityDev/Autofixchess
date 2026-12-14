extends SceneTree

var passed := 0
var failed := 0
var config: Dictionary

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
	# Match the logical viewport used by the existing layout suite.
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	win.content_scale_factor = 1.0
	await process_frame
	config = EvolutionData.load_config()
	check(not config.is_empty() and EvolutionData.validate(config), "Evolution data loads and validates")
	if config.is_empty():
		quit(1)
		return
	_test_data()
	_test_buy()
	_test_no_mixing()
	_test_cells()
	_test_full_bench()
	_test_cascade()
	_test_special_and_starter()
	_test_atomic_and_preview()
	_test_combat()
	_test_scene()
	_test_layout()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_data() -> void:
	check(int(config.copies_required) == 3 and int(config.max_stars) == 3, "Default copy threshold and maximum stars")
	check(config.no_merge == ["eevee", "magikarp", "egg", "nest"], "All four exclusions")
	check(config.names.size() == 18 and config.star_stats.size() == 19, "Eighteen named species and nineteen scaling blocks")
	for species in config.names:
		var names: Array = config.names[species]
		var valid := names.size() == 3
		for label in names:
			valid = valid and label is String and not label.is_empty()
		check(valid, "Three evolution names for " + str(species))
	for species in config.star_stats:
		var block: Dictionary = config.star_stats[species]
		var valid := block.has("2") and block.has("3")
		for key in EvolutionData.STAT_KEYS:
			valid = valid and float(block["2"][key]) >= 1.0 and float(block["3"][key]) >= float(block["2"][key])
		check(valid, "Nondecreasing stat multipliers for " + str(species))
	var invalid := config.duplicate(true)
	invalid.star_stats["default"].erase("3")
	check(not EvolutionData.validate(invalid), "Missing third-star block rejected")
	invalid = config.duplicate(true)
	invalid.star_stats["default"]["2"].hp = 0.99
	check(not EvolutionData.validate(invalid), "Sub-one factor rejected")
	invalid = config.duplicate(true)
	invalid.star_stats["default"]["3"].atk = 1.1
	check(not EvolutionData.validate(invalid), "Decreasing factor rejected")
	invalid = config.duplicate(true)
	invalid.copies_required = 2.5
	check(not EvolutionData.validate(invalid), "Fractional copies rejected")
	var disabled := MergeModel.new(BoardModel.new(), {})
	check(not disabled.would_merge_on_buy("charmander") and disabled.try_merge("charmander").is_empty(), "Empty config disables merging")

func _shop() -> ShopModel:
	var board := BoardModel.new()
	board.gold = 50
	return ShopModel.new(board)

func _unit(board: BoardModel, id: String, x: int, y: int = 0, stars: int = 1, rarity: String = "Common") -> UnitData:
	var u := UnitData.new(id, id.split("#")[0].capitalize(), rarity, stars, x, y)
	board.add_unit(u)
	return u

# A rolled offer reserves one copy before the purchase, as in the real shop.
func _reserve(shop: ShopModel, species: String, index: int = 0) -> void:
	if not shop.slots[index].is_empty() and shop.pool.has(shop.slots[index]):
		var old := shop.slots[index]
		shop.pool[old] = int(shop.pool[old]) + 1
	shop.slots[index] = species
	if shop.pool.has(species):
		shop.pool[species] = int(shop.pool[species]) - 1

func _buy(shop: ShopModel, species: String) -> bool:
	_reserve(shop, species)
	return shop.buy(0)

func _watch(shop: ShopModel) -> Dictionary:
	var log := {"merged": [], "bought": []}
	shop.unit_merged.connect(func(event: Dictionary): log.merged.append(event))
	shop.unit_bought.connect(func(id: String): log.bought.append(id))
	return log

func _only(board: BoardModel) -> UnitData:
	if board.units.size() == 1:
		return board.units.values()[0] as UnitData
	return null

func _test_buy() -> void:
	var shop := _shop()
	var board := shop.board
	var log := _watch(shop)
	var copies := int(shop.pool.charmander)
	check(_buy(shop, "charmander") and _buy(shop, "charmander") and board.units.size() == 2 and log.merged.is_empty(), "First two copies stay separate")
	check(board.get_unit("charmander").stars == 1 and board.get_unit("charmander#1").stars == 1, "Both first copies are one-star")
	log.bought.clear()
	_reserve(shop, "charmander")
	var pool_after_reserve := shop.pool.duplicate()
	check(shop.can_buy(0) and shop.would_merge(0) and shop.buy(0), "Third copy purchases and merges")
	var u := _only(board)
	check(u != null and u.stars == 2 and u.unit_name == "Charmeleon" and u.id == "charmander" and u.rarity == "Common", "Merged unit has correct rank, name, reused ID and rarity")
	check(board.gold == 47 and shop.slots[0].is_empty() and shop.pool == pool_after_reserve and int(shop.pool.charmander) == copies - 3, "Three reservations and purchases cost exactly three gold and three pool copies")
	check(log.merged.size() == 1 and log.merged[0].consumed == ["charmander", "charmander#1", "charmander#2"] and log.bought == ["charmander"], "One merge event and one surviving bought ID")
	check(board.sell("charmander") and int(shop.pool.charmander) == copies, "Selling two-star returns three pool copies")

func _test_no_mixing() -> void:
	var shop := _shop()
	_unit(shop.board, "charmander", 0)
	_unit(shop.board, "charmander#1", 1, 0, 2)
	_unit(shop.board, "charmander#2", 2, 0, 2)
	var log := _watch(shop)
	check(_buy(shop, "charmander") and shop.board.units.size() == 4 and log.merged.is_empty(), "Two one-star and two two-star copies never mix")
	var other := _shop()
	check(_buy(other, "charmander") and _buy(other, "pikachu") and _buy(other, "geodude") and other.board.units.size() == 3, "Different species never merge")

func _test_cells() -> void:
	var shop := _shop()
	var board := shop.board
	board.level = 3
	var oldest := _unit(board, "charmander", 1, 0, 1, "Rare")
	oldest.can_be_sold = false
	_unit(board, "charmander#1", 4, 2)
	check(_buy(shop, "charmander"), "Purchase mixed bench and battle copies")
	var u := _only(board)
	check(u != null and u.position_x == 4 and u.position_y == 2 and u.rarity == "Rare" and not u.can_be_sold, "Battle beats bench, oldest copy supplies flags and rarity")
	shop = _shop()
	board = shop.board
	board.level = 3
	_unit(board, "charmander", 2, 1)
	_unit(board, "charmander#1", 5, 3)
	check(board.team_size() == 2 and _buy(shop, "charmander"), "Two battle copies before purchase")
	u = _only(board)
	check(u != null and u.position_x == 5 and u.position_y == 3 and board.team_size() == 1 and board.team_size() <= board.max_team_size(), "Highest battle row wins and team size decreases")
	shop = _shop()
	_unit(shop.board, "charmander", 3)
	_unit(shop.board, "charmander#1", 1)
	check(_buy(shop, "charmander"), "Buy into oldest bench tie fixture")
	u = _only(shop.board)
	check(u != null and u.position_x == 3 and u.position_y == 0, "Oldest wins equal-row tie, not leftmost")
	shop = _shop()
	_unit(shop.board, "charmander", 0, 0, 3)
	_unit(shop.board, "charmander#2", 2)
	_unit(shop.board, "charmander#3", 3)
	check(_buy(shop, "charmander") and shop.board.get_unit("charmander#1") != null and shop.board.get_unit("charmander#1").stars == 2, "First unused ID chosen after removal while existing species ID survives")

func _test_full_bench() -> void:
	var shop := _shop()
	var board := shop.board
	for x in range(6):
		_unit(board, "filler%d" % x, x)
	_unit(board, "charmander", 6)
	_unit(board, "charmander#1", 7)
	_reserve(shop, "charmander")
	var pool := shop.pool.duplicate()
	var log := _watch(shop)
	check(shop.bench_slot() == -1 and shop.can_buy(0) and shop.buy(0), "Full bench permits virtual completing copy")
	check(board.units.size() == 7 and board.gold == 49 and shop.slots[0].is_empty() and shop.pool == pool and board.get_unit("charmander").stars == 2, "Virtual copy merges without extra pool change")
	check(log.merged.size() == 1 and log.merged[0].consumed.size() == 2 and log.bought == ["charmander"], "Virtual purchase emits only real consumed IDs and one surviving ID")
	shop = _shop()
	for x in range(8):
		_unit(shop.board, "filler%d" % x, x)
	_reserve(shop, "charmander")
	var before := _snapshot(shop)
	check(not shop.can_buy(0) and not shop.buy(0) and _snapshot(shop) == before, "Full bench without pair is atomic")

func _test_cascade() -> void:
	var shop := _shop()
	var board := shop.board
	_unit(board, "charmander", 0, 0, 2)
	_unit(board, "charmander#1", 1, 0, 2)
	_unit(board, "charmander#2", 2)
	_unit(board, "charmander#3", 3)
	var log := _watch(shop)
	check(_buy(shop, "charmander"), "Purchase cascades from one to two to three stars")
	var u := _only(board)
	check(u != null and u.stars == 3 and u.unit_name == "Charizard" and u.id == "charmander" and u.position_x == 0, "Cascade creates one three-star unit at oldest cell")
	check(log.merged.size() == 2 and int(log.merged[0].stars) == 2 and int(log.merged[1].stars) == 3 and log.bought == ["charmander"], "Two ordered events and final surviving ID")
	shop = _shop()
	for x in range(3):
		_unit(shop.board, "charmander" if x == 0 else "charmander#%d" % x, x, 0, 3)
	log = _watch(shop)
	check(_buy(shop, "charmander") and shop.board.units.size() == 4 and log.merged.is_empty(), "Three-star units never merge")
	var custom := config.duplicate(true)
	custom.copies_required = 2
	custom.max_stars = 2
	for species in custom.names:
		custom.names[species].resize(2)
	var custom_board := BoardModel.new()
	_unit(custom_board, "unknown", 0)
	_unit(custom_board, "unknown#1", 1)
	var merger := MergeModel.new(custom_board, custom)
	var events := merger.try_merge("unknown")
	u = _only(custom_board)
	check(events.size() == 1 and u != null and u.unit_name == "Unknown" and u.stars == 2, "Configurable threshold, max rank and fallback name")

func _test_special_and_starter() -> void:
	var shop := _shop()
	var log := _watch(shop)
	for i in range(3):
		shop.grant_unit("eevee", false)
	check(shop.board.units.size() == 3 and log.merged.is_empty() and not shop.merge.would_merge_on_buy("eevee"), "No-merge species remain separate")
	shop = _shop()
	_unit(shop.board, "pikachu", 0)
	_unit(shop.board, "pikachu#1", 1)
	var pool := int(shop.pool.pikachu)
	var slots := shop.slots.duplicate()
	log = _watch(shop)
	var id := shop.grant_unit("pikachu", true)
	var u := _only(shop.board)
	check(u != null and id == u.id and u.stars == 2 and u.unit_name == "Pikachu" and log.bought == [id], "Starter merges demo and owned copy and returns survivor")
	check(int(shop.pool.pikachu) == pool - 1 and shop.board.gold == 50 and shop.slots == slots, "Starter is free and reserves exactly one pool copy")

func _snapshot(shop: ShopModel) -> Dictionary:
	return {"units": shop.board.units.duplicate(), "gold": shop.board.gold, "pool": shop.pool.duplicate(), "slots": shop.slots.duplicate()}

func _test_atomic_and_preview() -> void:
	var shop := _shop()
	var board := shop.board
	_reserve(shop, "charmander")
	check(not shop.would_merge(0) and not shop.would_merge(1) and not shop.would_merge(-1), "No copies, empty and invalid slots not marked")
	_unit(board, "charmander", 0)
	check(not shop.would_merge(0), "One copy does not qualify")
	_unit(board, "charmander#1", 1)
	var before := _snapshot(shop)
	check(shop.would_merge(0) and _snapshot(shop) == before, "Exactly two copies marked with no mutation")
	_unit(board, "charmander#2", 2)
	check(not shop.would_merge(0), "Three already-owned copies not marked")
	board.remove_unit("charmander#2")
	board.set_phase(BoardModel.PHASE_FIGHT)
	before = _snapshot(shop)
	check(not shop.buy(0) and shop.grant_unit("charmander") == "" and _snapshot(shop) == before, "Fight prevents purchases and starter grants atomically")
	board.set_phase(BoardModel.PHASE_PICK)
	board.gold = 0
	before = _snapshot(shop)
	check(not shop.buy(0) and _snapshot(shop) == before, "Insufficient gold leaves state unchanged")
	shop.slots[0] = "eevee"
	check(not shop.would_merge(0), "No-merge species never marked")

func _combat(stars: int, species: String = "charmander", scaled: bool = true, enemy_stars: int = 1) -> CombatModel:
	var m := CombatModel.new(1)
	if scaled:
		m.star_stats = config.star_stats
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), "Common", stars, 3, 3)]
	m.setup(players, [{"species": species, "x": 3, "y": 3, "stars": enemy_stars}])
	return m

func _test_combat() -> void:
	var one := _combat(1)
	var two := _combat(2)
	var three := _combat(3)
	var a := one.entities[0]
	var b := two.entities[0]
	var c := three.entities[0]
	check(a.max_hp == 60 and a.atk == 4 and a.def == 3 and a.stars == 1, "One-star stats unchanged")
	check(b.max_hp == 120 and b.hp == 120 and b.atk == 8 and b.def == roundi(3 * 1.33) and b.spe_def == roundi(3 * 1.33) and b.stars == 2, "Two-star Charmander stats")
	check(c.max_hp == 220 and c.atk == 18 and c.stars == 3, "Three-star Charmander stats")
	check(b.range == a.range and b.speed == a.speed and b.max_pp == a.max_pp and b.ability == a.ability and c.range == a.range and c.speed == a.speed and c.max_pp == a.max_pp, "Range, speed, PP and ability unchanged")
	var unscaled := _combat(2, "charmander", false)
	check(unscaled.entities[0].max_hp == a.max_hp and unscaled.entities[0].atk == a.atk and unscaled.entities[0].def == a.def and unscaled.entities[0].spe_def == a.spe_def, "Empty star stats preserve old combat stats")
	var enemy := _combat(1, "charmander", true, 2)
	check(enemy.entities[1].max_hp == 120 and enemy.entities[1].stars == 2, "Enemy stars scale too")
	check(float(two.stats.charmander.hp) == 60.0 and float(two.stats.charmander.atk) == 4.0 and _combat(1).entities[0].max_hp == 60, "Scaling does not mutate base stat dictionaries")
	var special := _combat(3, "eevee")
	check(special.entities[0].max_hp == special.entities[1].max_hp and special.entities[0].atk == special.entities[1].atk, "Excluded species never scale")
	var fallback := CombatModel.new(1)
	fallback.star_stats = {"default": config.star_stats["default"], "eevee": config.star_stats["default"]}
	var players: Array[UnitData] = [UnitData.new("charmander", "Charmander", "Common", 2, 3, 3)]
	fallback.setup(players, [{"species": "eevee", "x": 3, "y": 3, "stars": 3}])
	check(fallback.entities[0].max_hp == roundi(60 * 1.9) and fallback.entities[1].max_hp == 60, "Default block applies when species missing and exclusions override explicit block")
	var fight := _combat(3, "squirtle")
	check(fight.run_until_finished() == "WIN" and fight.finished, "Three-star Squirtle beats one-star in seeded fight")

func _main(enabled: bool):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = enabled
	root.add_child(main)
	return main

func _test_scene() -> void:
	var main = _main(false)
	var shop: ShopModel = main.shop
	var board: BoardModel = main.board.model
	var view: ShopView = main.shop_view
	board.gold = 50
	_reserve(shop, "charmander")
	check(shop.buy(0), "First scene purchase beside demo Charmander")
	_reserve(shop, "charmander")
	_reserve(shop, "geodude", 1)
	view.refresh()
	check(view.merge_badges[0].visible and view.merge_badges[0].text == "▲" and view.merge_borders[0].visible and not view.merge_badges[1].visible, "Only completing card gets merge badge and gold border")
	check(shop.buy(0), "Second scene purchase merges demo")
	var merged := board.get_unit("charmander")
	var node: UnitView = main.board.unit_nodes.get("charmander") as UnitView
	var count := 0
	for id in main.board.unit_nodes:
		if str(id).split("#")[0] == "charmander":
			count += 1
	check(merged != null and node != null and node.unit_data == merged and node.unit_data.unit_name == "Charmeleon" and count == 1, "Single surviving board node shows evolved name after ID reuse")
	check(node != null and node.get_child_count() > 0, "Merge flash is attached to the surviving unit")
	check(main.hud.team_label.text == "%d/%d" % [board.team_size(), board.max_team_size()] and not view.merge_badges[0].visible, "HUD count and badge update after merge")
	check(main.board.place_unit("charmander", 3, 2), "Merged unit can be deployed")
	main.start_fight()
	check(not main.combat.star_stats.is_empty() and main.combat.entities[0].stars == 2 and main.combat.entities[0].max_hp == 120, "Main passes evolution stats to combat")
	main.free()

func _test_layout() -> void:
	var main = _main(true)
	var picker: AreaPickerView = main.area_picker
	var area: AreaModel = main.area
	check(picker.countdown_label.get_rect().is_equal_approx(Rect2(0, 182, 1920, 44)), "Area countdown above cards")
	area.pick_offer(0)
	check(picker.countdown_label.get_rect().is_equal_approx(Rect2(0, 182, 1920, 44)), "Starter countdown above cards and bench")
	for card in picker.starter_cards:
		var sprite: TextureRect = null
		for child in card.get_children():
			if child is TextureRect and child.texture != null and child.texture.resource_path.begins_with("res://assets/pokemon/"):
				sprite = child
				break
		check(sprite != null and maxf(sprite.size.x, sprite.size.y) >= 96.0 and sprite.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and sprite.stretch_mode == TextureRect.STRETCH_SCALE and Rect2(Vector2.ZERO, card.size).encloses(sprite.get_rect()), "Starter sprite integer scales within card")
	area.pick_starter(0)
	main.start_fight()
	main.advance_fight(20)
	var combat_view: CombatView = main.combat_view
	var banner := combat_view._result_banner_rect()
	var button := combat_view.return_button.get_global_rect()
	var clear := true
	for y in range(6):
		for x in range(8):
			var cell := Rect2(combat_view.center(x, y) - Vector2(37.5, 37.5), Vector2(75, 75))
			clear = clear and not banner.intersects(cell) and not button.intersects(cell)
	check(main.combat.finished and combat_view.return_button.visible, "Result shown after fight finishes")
	check(clear and banner.position.x > 1390 and button.position.x > 1390 and banner.end.x < 1829 and button.end.x < 1829, "Result group outside all 48 cells and right HUD")
	check(HudLayout.VIEWPORT.encloses(banner) and HudLayout.VIEWPORT.encloses(button) and banner.end.y < 720 and button.end.y < 720, "Result group within viewport above bench")
	main.free()
