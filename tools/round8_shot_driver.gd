extends SceneTree
# Round 8 screenshots: starter cards, merge board (+ shop badge), fight result.
# Run: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path godot --rendering-driver opengl3 \
#   --resolution 1920x1080 --script ../tools/round8_shot_driver.gd
var out_dir := "/workspace/pac-port/shots/"
var main: Node

func _settle(n: int = 8) -> void:
	for _i in range(n):
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out_dir + name + ".png")
	print("saved ", name, " ", img.get_size())

func _buy(slot: int, species: String) -> void:
	main.shop.slots[slot] = species
	main.board.model.gold = 50
	print("buy ", species, " -> ", main.shop.buy(slot))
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
	main.area_picker.area_cards[0].pressed.emit()
	await _settle()
	await _shot("round8_starter")
	main.area_picker.starter_cards[0].pressed.emit()
	await _settle()
	# Merge: demo charmander (bench) + two bought -> 2-star. Squirtle: demo + 1 bought, so a third squirtle card shows the badge.
	main.shop.slots[3] = "squirtle"
	main.shop.slots[4] = "squirtle"
	_buy(0, "charmander")
	_buy(1, "charmander")
	_buy(5, "squirtle")
	main.shop.slots[3] = "squirtle"
	main.board.model.gold = 50
	for u in main.board.model.units.values():
		print("unit ", u.id, " ", u.unit_name, " stars=", u.stars, " @", u.position_x, ",", u.position_y)
	var merged_id := ""
	for u in main.board.model.units.values():
		if u.stars == 2: merged_id = u.id
	print("place merged ", main.board.place_unit(merged_id, 3, 3))
	print("place pikachu ", main.board.place_unit("pikachu", 4, 3))
	await _settle()
	print("badges ", main.shop_view.model.would_merge(3), main.shop_view.model.would_merge(4))
	await create_timer(1.0).timeout
	await _settle()
	await _shot("round8_merge_board")
	main.start_fight()
	var guard := 0
	while not main.combat.finished and guard < 200:
		main.advance_fight(500)
		guard += 1
		if guard == 4:
			await _settle(3)
			await _shot("round8_fight_mid")
	await _settle()
	print("result=", main.combat.result)
	await _shot("round8_fight_result")
	quit(0)

func _initialize() -> void:
	call_deferred("_run")
