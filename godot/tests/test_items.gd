extends SceneTree

var passed := 0
var failed := 0
var config: Dictionary

class IconProbe extends Control:
	func _draw() -> void:
		ItemIcons.draw(self, [], Vector2.ZERO)
		ItemIcons.draw(self, ["unknown", "magnet", "charcoal", "heart_scale"], Vector2.ZERO)

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, message: String) -> void:
	if cond:
		passed += 1
		print("PASS: " + message)
	else:
		failed += 1
		push_error("FAIL: " + message)

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	config = ItemData.load_config()
	check(not config.is_empty() and ItemData.validate(config), "Valid item config")
	if config.is_empty():
		quit(1)
		return
	_test_data()
	_test_inventory()
	_test_equip()
	_test_merge()
	_test_combat()
	await _test_scene()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_data() -> void:
	var ids := ItemData.all_ids()
	var components: Array = config.components
	check(ids.size() == 64 and components.size() == 10 and ids.slice(0, 10) == components, "Roster and component prefix")
	var unique := {}
	var statuses := {}
	var recipes := {}
	for id in ids:
		var data := ItemData.get_item(id)
		check(not unique.has(id) and data.id == id and ItemData.has_item(id), "Unique ID " + id)
		unique[id] = true
		statuses[data.effect_status] = int(statuses.get(data.effect_status, 0)) + 1
		check(not ItemData.name_of(id).is_empty() and not ItemData.description_of(id).is_empty() and ItemData.is_component(id) != ItemData.is_crafted(id), "Metadata " + id)
		var path := ItemData.icon_path(id)
		var icon := ItemData.icon_texture(id)
		check(ResourceLoader.exists(path) and icon != null and icon.get_size() == Vector2(90, 90), "90px icon " + id)
		for stat in ItemData.stats_of(id):
			var v: float = float(data.stats[stat])
			check(v == float(int(v)), "Integral stat " + id + " " + stat)
		if ItemData.is_crafted(id):
			var r := ItemData.recipe_of(id)
			check(r.size() == 2 and ItemData.is_component(r[0]) and ItemData.is_component(r[1]), "Recipe " + id)
			check(ItemData.combine(r[0], r[1]) == id and ItemData.combine(r[1], r[0]) == id, "Commutative " + id)
			recipes[id] = true
	check(recipes.size() == 54 and statuses == {"implemented":5, "stats_only":13, "type_grant":9, "not_modelled":37}, "Crafted and status counts")
	var seen := {}
	for i in range(components.size()):
		for j in range(i, components.size()):
			var a := str(components[i])
			var b := str(components[j])
			var id := ItemData.combine(a, b)
			if a == "silk_scarf" and b == a:
				check(id.is_empty(), "No double silk recipe")
			else:
				check(recipes.has(id) and not seen.has(id) and id == ItemData.combine(b, a), "Unique unordered pair " + a + "+" + b)
				seen[id] = true
	check(ItemData.combine("magnet", "punching_glove") == "" and ItemData.combine("nope", "magnet") == "", "Reject noncomponents")
	check(ItemData.combine("magnet", "magnet") == "xray_vision" and ItemData.combine("fossil_stone", "magnet") == "thunder_stone", "Known recipes")
	check(int(ItemData.stats_of("twisted_spoon").ap) == 10 and int(ItemData.stats_of("punching_glove").speed) == 10 and int(ItemData.stats_of("punching_glove").atk) == 3, "Component and glove stats")
	check(int(ItemData.stats_of("kings_rock").hp) == 100 and int(ItemData.stats_of("razor_claw").crit_chance) == 50 and int(ItemData.stats_of("razor_claw").atk) == 3 and int(ItemData.stats_of("wide_lens").range) == 2, "Crafted spot stats")
	check(ItemData.describe_stats("punching_glove") == "+10 SPEED, +3 ATK" and ItemData.describe_stats("old_amber") == "No stat bonus", "Stat descriptions")
	var invalid := config.duplicate(true)
	invalid.erase("items")
	check(not ItemData.validate(invalid), "Missing items")
	invalid = config.duplicate(true)
	invalid.items.magnet.id = "charcoal"
	check(not ItemData.validate(invalid), "ID mismatch")
	invalid = config.duplicate(true)
	invalid.items.punching_glove.recipe[0] = "xray_vision"
	check(not ItemData.validate(invalid), "Noncomponent recipe")
	invalid = config.duplicate(true)
	invalid.items.magnet.stats.speed = 2.5
	check(not ItemData.validate(invalid), "Fractional stat")
	invalid = config.duplicate(true)
	invalid.items.magnet.effect_status = "unknown"
	check(not ItemData.validate(invalid), "Unknown status")
	var rng := RandomNumberGenerator.new()
	var other := RandomNumberGenerator.new()
	rng.seed = 42
	other.seed = 42
	for i in range(30):
		var id := ItemData.roll_component(rng)
		check(id == components[other.randi_range(0, 9)] and ItemData.is_component(id) and rng.state == other.state, "One deterministic RNG roll")

func _test_inventory() -> void:
	var inv := InventoryModel.new()
	var log := {"changed":0, "lost":0}
	inv.changed.connect(func(): log.changed += 1)
	inv.item_lost.connect(func(_id: String): log.lost += 1)
	for i in range(10):
		check(inv.add("magnet"), "Add within capacity")
	check(inv.capacity == 10 and inv.is_full() and not inv.add("magnet") and not inv.add("unknown") and log.lost == 0, "Full or unknown rewards fail silently")
	inv.give_back("charcoal")
	check(inv.overflow() == 1 and inv.items.back() == "charcoal", "Returned item overflows")
	inv.give_back_all(["nope", "heart_scale", "heart_scale"])
	check(inv.overflow() == 3 and inv.count_of("heart_scale") == 2, "Multiple returns preserve duplicates")
	check(inv.remove_at(-1) == "" and inv.remove_at(99) == "" and not inv.remove_item("nope"), "Invalid removal")
	check(inv.select(10) and inv.selected_item() == "charcoal" and inv.remove_at(0) == "magnet" and inv.selected_index == 9, "Selection follows earlier removal")
	check(inv.remove_item("charcoal") and inv.selected_item() == "" and inv.selected_index == -1, "Selected removal clears")
	check(inv.select(0) and inv.select(0) and inv.selected_index == -1 and not inv.select(99), "Toggle and bounds")
	inv.select(0)
	inv.clear_selection()
	check(inv.selected_item().is_empty() and log.changed >= 17, "Clear selection and changed signal")

func _unit(id := "charmander", x := 0, y := 0, stars := 1, ids: Array = []) -> UnitData:
	var u := UnitData.new(id, id.capitalize(), "Common", stars, x, y)
	u.items.assign(ids)
	return u

func _equip(inv: InventoryModel, u: UnitData, id: String) -> Dictionary:
	inv.give_back(id)
	return inv.equip(u, inv.items.size() - 1)

func _test_equip() -> void:
	var inv := InventoryModel.new()
	var u := _unit()
	check(_equip(inv, u, "kings_rock").ok and u.items == ["kings_rock"], "Crafted append")
	check(_equip(inv, u, "kings_rock").reason == "already_held" and inv.count_of("kings_rock") == 1, "Duplicate crafted remains in inventory")
	check(_equip(inv, u, "magnet").ok and _equip(inv, u, "shell_bell").ok and u.item_count() == 3, "Fill unit")
	check(_equip(inv, u, "wide_lens").reason == "full" and inv.count_of("wide_lens") == 1, "Full unit does not consume")
	var result := _equip(inv, u, "charcoal")
	check(result.ok and result.combined == "punching_glove" and u.items == ["kings_rock", "punching_glove", "shell_bell"], "Combine at held slot even when full")
	u = _unit()
	check(_equip(inv, u, "magnet").ok and _equip(inv, u, "magnet").combined == "xray_vision" and u.items == ["xray_vision"], "Self recipe")
	u = _unit()
	_equip(inv, u, "silk_scarf")
	check(_equip(inv, u, "silk_scarf").reason == "no_recipe" and u.items == ["silk_scarf"] and inv.count_of("silk_scarf") == 1, "Missing recipe atomic")
	u = _unit("charmander", 0, 0, 1, ["punching_glove", "magnet", "kings_rock"])
	result = _equip(inv, u, "charcoal")
	check(result.ok and result.popped == "punching_glove" and inv.items.back() == "punching_glove" and u.items == ["punching_glove", "kings_rock"], "Pop duplicate result")
	check(inv.equip(null, 0).reason == "no_item" and inv.equip(u, -1).reason == "no_item", "Invalid equip")
	while not inv.is_full():
		inv.add("magnet")
	check(inv.unequip(u, "kings_rock") and inv.overflow() == 1 and not inv.unequip(u, "kings_rock"), "Unequip can overflow")
	for id in ItemData.all_ids():
		if not ItemData.is_crafted(id):
			continue
		inv = InventoryModel.new()
		u = _unit()
		var recipe := ItemData.recipe_of(id)
		check(_equip(inv, u, recipe[0]).ok and _equip(inv, u, recipe[1]).ok and u.items == [id] and inv.items.is_empty(), "Equip recipe " + id)

func _test_merge() -> void:
	var board := BoardModel.new()
	var shop := ShopModel.new(board)
	board.add_unit(_unit("charmander", 0, 0, 1, ["magnet"]))
	board.add_unit(_unit("charmander#1", 1, 0, 1, ["charcoal", "kings_rock"]))
	board.add_unit(_unit("charmander#2", 2))
	var events := shop.merge.try_merge("charmander")
	var u := board.get_unit("charmander")
	check(events.size() == 1 and u.stars == 2 and u.items == ["magnet", "charcoal", "kings_rock"] and events[0].returned_items.is_empty(), "Merge preserves slot order, not recipes")
	for key in ["unit_id", "species", "stars", "x", "y", "consumed", "returned_items"]:
		check(events[0].has(key), "Merge event key " + key)
	board.add_unit(_unit("charmander#1", 1, 0, 2, ["magnet", "shell_bell"]))
	board.add_unit(_unit("charmander#2", 2, 0, 2, ["wide_lens"]))
	events = shop.merge.try_merge("charmander")
	u = board.get_unit("charmander")
	check(u.stars == 3 and u.items == ["magnet", "charcoal", "kings_rock"] and events[0].returned_items == ["magnet", "shell_bell", "wide_lens"], "3-star overflow and duplicate")
	board = BoardModel.new()
	shop = ShopModel.new(board)
	board.gold = 50
	board.add_unit(_unit("charmander", 0, 0, 1, ["magnet"]))
	board.add_unit(_unit("charmander#1", 1, 0, 1, ["charcoal"]))
	for i in range(2, 8):
		board.add_unit(_unit("filler#%d" % i, i))
	var log: Array[Dictionary] = []
	shop.unit_merged.connect(func(event: Dictionary): log.append(event))
	shop.slots[0] = "charmander"
	shop.pool.charmander = int(shop.pool.charmander) - 1
	check(shop.buy(0) and log.size() == 1 and log[0].returned_items.is_empty() and board.get_unit("charmander").items == ["magnet", "charcoal"], "Virtual full-bench purchase keeps items")

func _combat(ids: Array = [], stars := 1, synergies := false, enemy_items: Array = []) -> CombatModel:
	var m := CombatModel.new(1)
	m.star_stats = EvolutionData.load_config().star_stats
	m.use_synergies = synergies
	var players: Array[UnitData] = [_unit("charmander", 3, 3, stars, ids)]
	m.setup(players, [{"species":"geodude", "x":3, "y":3, "items":enemy_items}])
	return m

func _test_combat() -> void:
	ItemData.reset_cache()
	var plain := _combat()
	var same := _combat([])
	check(not ItemData.cache_loaded(), "Empty item list never loads item config")
	for prop in plain.entities[0].get_property_list():
		if int(prop.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			check(plain.entities[0].get(prop.name) == same.entities[0].get(prop.name), "Empty items identical " + str(prop.name))
	check(plain.run_until_finished() == same.run_until_finished() and plain.events == same.events and plain.rng.state == same.rng.state, "Empty fights identical")
	var fields := {"miracle_seed":["max_hp",15], "charcoal":["atk",3], "heart_scale":["def",3], "never_melt_ice":["spe_def",3], "twisted_spoon":["ap",10], "silk_scarf":["shield",15], "magnet":["speed",10], "mystic_water":["pp",15], "wide_lens":["range",2]}
	for id in fields:
		var a := _combat().entities[0]
		var b := _combat([id]).entities[0]
		var field: String = fields[id][0]
		check(int(b.get(field)) == int(a.get(field)) + int(fields[id][1]) and b.items == [id], "Flat bonus " + id)
	for rank in [1, 2, 3]:
		var a := _combat([], rank).entities[0]
		var b := _combat(["kings_rock", "punching_glove", "rocky_helmet"], rank).entities[0]
		check(b.max_hp == a.max_hp + 100 and b.hp == b.max_hp and b.atk == a.atk + 3 and b.speed == a.speed + 10 and b.def == a.def + 25 and b.stars == rank, "Stack after star scaling")
		check(b.shield == roundi(b.max_hp * 0.2) and is_equal_approx(b.crit_reduction, 1.0), "Starting shield and crit reduction")
	var m := _combat(["shell_bell", "soul_dew", "ability_shield"], 1, true)
	var e := m.entities[0]
	check(is_equal_approx(e.lifesteal, 0.33) and e.bonus_pp_per_sec == 5 and e.shield >= roundi(e.max_hp * 0.2), "Implemented effects")
	e.hp -= 20
	var before := e.hp
	m._single_basic_attack(e, m.entities[1])
	check(e.hp > before and m.events.any(func(ev: Dictionary): return ev.type == "heal"), "Synergy damage path heals Shell Bell holder")
	# Flat bonuses still apply without synergies; lifesteal and shield absorption do not.
	m = _combat(["shell_bell"])
	e = m.entities[0]
	e.hp -= 20
	before = e.hp
	m._single_basic_attack(e, m.entities[1])
	check(e.hp == before, "No lifesteal in legacy damage path")
	m = _combat(["razor_claw"])
	check(is_equal_approx(m.entities[0].crit_chance_bonus, 0.5), "Razor Claw crit bonus")
	check(_crit_count(m) > _crit_count(_combat()), "Seeded tank dummy sees more crits")
	m = _combat(["magnet", "unknown"], 1, false, ["heart_scale"])
	check(m.entities[0].items == ["magnet"] and m.entities[1].def == _combat().entities[1].def + 3, "Unknown ignored and enemy items apply")
	var custom := config.duplicate(true)
	custom.items.magnet.stats = {"speed":-9999, "range":999, "pp":9999}
	m._item_config = custom
	e = m.entities[0]
	m._apply_items(e, ["magnet"])
	check(e.speed == 0 and e.range == 8 and e.pp == e.max_pp, "Upper PP/range and lower speed clamps")
	custom.items.magnet.stats = {"range":-999, "pp":-999}
	m._apply_items(e, ["magnet"])
	check(e.range == 1 and e.pp == 0, "Lower PP and range clamps")
	m = _combat(["shell_bell", "razor_claw"], 2, true)
	same = _combat(["shell_bell", "razor_claw"], 2, true)
	check(m.run_until_finished() == same.run_until_finished() and m.events == same.events, "Seeded item fights deterministic")

func _crit_count(m: CombatModel) -> int:
	var attacker := m.entities[0]
	var target := m.entities[1]
	attacker.atk = 40
	target.max_hp = 100000
	target.hp = target.max_hp
	var base := roundi(attacker.atk * 20.0 / (20 + target.def))
	for i in range(200):
		m._single_basic_attack(attacker, target)
	var count := 0
	for ev in m.events:
		if ev.type == "damage" and int(ev.amount) > base:
			count += 1
	return count

func _main():
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = false
	root.add_child(main)
	return main

func _test_scene() -> void:
	var main = _main()
	var inv: InventoryModel = main.inventory
	var dock: ItemDock = main.item_dock
	check(inv.items == ["magnet", "charcoal", "heart_scale"], "Initial inventory")
	check(dock.get_rect() == HudLayout.ITEM_DOCK and dock.slot_buttons.size() == 10, "Dock geometry and count")
	for rect in [HudLayout.SYNERGIES, HudLayout.DEV, HudLayout.SHOP, HudLayout.STAGE, HudLayout.TIMER, HudLayout.LEFT_RAIL, HudLayout.TEAM, HudLayout.GOLD, HudLayout.LIFE]:
		check(not dock.get_rect().intersects(rect), "Dock avoids HUD")
	for y in range(6):
		for x in range(8):
			var cell := Rect2(main.combat_view.center(x,y) - Vector2(37.5,37.5), Vector2(75,75))
			check(not dock.get_rect().intersects(cell), "Dock avoids battle cell")
	for i in range(10):
		check(dock.slot_buttons[i].get_rect() == Rect2(5 + 52 * (i % 5), 38 + 52 * floori(i / 5.0), 46, 46), "Dock slot rect")
		check(dock.slot_icons[i].texture == (ItemData.icon_texture(inv.items[i]) if i < 3 else null), "Dock icon")
	dock.slot_buttons[0].pressed.emit()
	check(main.board.item_targeting and inv.selected_item() == "magnet" and (dock.slot_buttons[0].get_theme_stylebox("normal") as StyleBoxFlat).border_color == HudStyle.GOLD, "Selection and gold border")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = main.board.cell_center(0, 0)
	main.board._gui_input(click)
	check(main.board.dragging_id.is_empty(), "Item click suppresses drag")
	var u: UnitData = main.board.model.get_unit("pikachu")
	check(u.items == ["magnet"] and inv.selected_index == -1 and not main.board.item_targeting, "Click equips and deselects")
	dock.slot_buttons[0].pressed.emit()
	main.board.unit_clicked.emit("pikachu")
	check(u.items == ["punching_glove"] and not main.board.item_targeting, "Click crafts")
	inv.give_back("punching_glove")
	inv.select(1)
	main.board.unit_clicked.emit("pikachu")
	check(inv.selected_item() == "punching_glove", "Failed equip stays selected")
	click.button_index = MOUSE_BUTTON_RIGHT
	main.board._gui_input(click)
	check(inv.selected_index == -1, "Right click cancels")
	inv.select(0)
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = Vector2(400, 400)
	main.board._gui_input(click)
	check(inv.selected_index == -1, "Empty click cancels")
	main.start_fight()
	inv.select(0)
	main.board.unit_clicked.emit("pikachu")
	check(u.items == ["punching_glove"] and inv.selected_item() == "heart_scale", "Fight click cannot equip")
	inv.clear_selection()
	main.advance_fight(20)
	var old_count := inv.items.size()
	main.end_fight()
	check(inv.items.size() == old_count + 1 and ItemData.is_component(inv.items.back()), "Completed round reward")
	var reward: String = inv.items.back()
	var second = _main()
	second.start_fight()
	second.advance_fight(20)
	second.end_fight()
	check(second.inventory.items.back() == reward, "Deterministic round reward")
	second.free()
	while not inv.is_full():
		inv.add("magnet")
	check(main.give_random_component() == "", "Full reward ignored")
	u.items.append("shell_bell")
	var gold: int = main.board.model.gold
	var price := u.sell_price()
	check(main.board.model.sell("pikachu") and inv.overflow() == 2 and inv.items.slice(-2) == ["punching_glove", "shell_bell"] and main.board.model.gold == gold + price, "Sell returns item above capacity and gold unchanged")
	u = main.board.model.get_unit("bulbasaur")
	old_count = inv.items.size()
	check(main.board.model.sell(u.id) and inv.items.size() == old_count, "Sell no items changes no inventory")
	var model: BoardModel = main.board.model
	model.get_unit("charmander").items.assign(["magnet", "kings_rock", "wide_lens"])
	model.add_unit(_unit("charmander#1", 0, 0, 1, ["charcoal", "heart_scale"]))
	model.add_unit(_unit("charmander#2", 1))
	var merged: Array[Dictionary] = main.shop.merge.try_merge("charmander")
	check(merged.size() == 1 and inv.items.slice(-2) == ["charcoal","heart_scale"] and dock.overflow_badge.visible, "Main returns merge overflow and shows badge")
	var standalone := ItemDock.new()
	standalone.model = InventoryModel.new()
	root.add_child(standalone)
	standalone.model.add("magnet")
	standalone.slot_buttons[0].pressed.emit()
	check(standalone.model.selected_item() == "magnet", "Standalone dock")
	var probe := IconProbe.new()
	root.add_child(probe)
	probe.queue_redraw()
	var view := UnitView.new()
	view.set_unit(_unit("charmander",0,0,1,["magnet","shell_bell"]))
	root.add_child(view)
	view.queue_redraw()
	var battle := CombatView.new()
	root.add_child(battle)
	battle.model = _combat(["punching_glove"])
	battle.refresh()
	await process_frame
	await process_frame
	check(view.unit_data.item_count() == 2 and battle.model.entities[0].items == ["punching_glove"], "Item views draw in tree")
	battle.free()
	view.free()
	probe.free()
	standalone.free()
	main.free()
