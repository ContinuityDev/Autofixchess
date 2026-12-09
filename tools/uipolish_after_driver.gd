extends SceneTree
var out_dir := "/workspace/pac-port/shots/"
var main: Node
func _settle(n: int = 8) -> void:
	for _i in range(n):
		await process_frame
func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir + name + ".png")
	print("saved ", name)
func _buy(slot: int, species: String) -> void:
	main.shop.slots[slot] = species
	main.board.model.gold = 50
	main.shop.buy(slot)
	main.board.refresh()
	main._refresh_hud()
func _run() -> void:
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _settle()
	await _shot("uipolish_after_area")
	main.area_picker.area_cards[0].pressed.emit()
	await _settle()
	await _shot("uipolish_after_starter")
	main.area_picker.starter_cards[0].pressed.emit()
	await _settle()
	main.shop.slots[3] = "squirtle"
	main.shop.slots[4] = "squirtle"
	_buy(0, "charmander")
	_buy(1, "charmander")
	_buy(5, "squirtle")
	main.shop.slots[3] = "squirtle"
	main.board.model.gold = 50
	var merged_id := ""
	for u in main.board.model.units.values():
		if u.stars == 2: merged_id = u.id
	main.board.place_unit(merged_id, 3, 3)
	main.board.place_unit("pikachu", 4, 3)
	main.board.place_unit("squirtle", 2, 3)
	await _settle()
	await create_timer(1.0).timeout
	await _settle()
	await _shot("uipolish_after_board")
	main.start_fight()
	for i in 6:
		main.advance_fight(500)
	await _settle(3)
	await _shot("uipolish_after_fight_mid")
	for e in main.combat.entities:
		if e.team == 1: e.hp = 0
	main.advance_fight(40)
	await _settle(3)
	await _shot("uipolish_after_fight")
	quit(0)
func _initialize() -> void:
	call_deferred("_run")
