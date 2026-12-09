# Verification driver for the roster/evolved-sprite round (does not modify the game).
# Run: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path godot --rendering-driver opengl3 \
#      --resolution 1920x1080 --script tools/roster_shot_driver.gd
# Writes shots/roster_evolve_board.png and shots/roster_evolve_fight.png.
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

func _add(species: String, suffix: String, stars: int, x: int, y: int) -> void:
	var id := species if suffix.is_empty() else "%s#%s" % [species, suffix]
	var unit := UnitData.new(id, UnitView.display_name(species, stars), "Common", stars, x, y)
	var ok: bool = main.board.model.add_unit(unit)
	print("add ", id, " stars=", stars, " ", ok, " form=", EvolutionData.form_id(species, stars))

func _run() -> void:
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	main = load("res://scenes/main.tscn").instantiate()
	if "area_selection_enabled" in main:
		main.area_selection_enabled = false
	root.add_child(main)
	await _settle()
	main.board.model.units.clear()
	# Front row (3), middle row (2), back row (1), bench (0).
	_add("charmander", "", 3, 0, 3)
	_add("squirtle", "", 3, 1, 3)
	_add("gastly", "", 3, 2, 3)
	_add("gible", "", 3, 3, 3)
	_add("larvitar", "", 3, 4, 3)
	_add("timburr", "", 2, 5, 3)
	_add("abra", "", 2, 6, 3)
	_add("gible", "1", 2, 0, 2)
	_add("larvitar", "1", 2, 1, 2)
	_add("litwick", "", 1, 2, 2)
	_add("azurill", "", 1, 3, 2)
	_add("azurill", "1", 2, 4, 2)
	_add("horsea", "", 3, 5, 2)
	_add("treecko", "", 3, 6, 2)
	_add("zubat", "", 2, 0, 1)
	_add("caterpie", "", 3, 1, 1)
	_add("omanyte", "", 2, 2, 1)
	_add("litwick", "1", 3, 3, 1)
	_add("charmander", "1", 1, 0, 0)
	_add("gible", "2", 1, 1, 0)
	_add("larvitar", "2", 1, 2, 0)
	main.board.model.gold = 50
	var wave2: Array = ["gible", "larvitar", "litwick", "azurill", "horsea", "timburr"]
	for i in wave2.size():
		main.shop.slots[i] = wave2[i]
	main.board.refresh()
	main._refresh_hud()
	await _settle()
	await create_timer(1.0).timeout
	await _settle()
	await _shot("roster_evolve_board")
	main.start_fight()
	var enemies := [
		{"species": "garchomp", "x": 3, "y": 3, "stars": 1},
		{"species": "gible", "x": 3, "y": 3, "stars": 3},
		{"species": "larvitar", "x": 4, "y": 3, "stars": 3},
		{"species": "squirtle", "x": 2, "y": 3, "stars": 2},
		{"species": "charmander", "x": 1, "y": 3, "stars": 3},
		{"species": "gastly", "x": 5, "y": 3, "stars": 3},
		{"species": "litwick", "x": 3, "y": 2, "stars": 1},
		{"species": "azurill", "x": 4, "y": 2, "stars": 2},
		{"species": "horsea", "x": 6, "y": 3, "stars": 3},
	]
	enemies.remove_at(0)
	var players: Array[UnitData] = []
	for u in main.board.model.units.values():
		if u.position_y > 0:
			players.append(u)
	main.combat.setup(players, enemies)
	main.combat_view.refresh()
	main.advance_fight(1500)
	await _settle(3)
	await create_timer(0.5).timeout
	await _settle(3)
	await _shot("roster_evolve_fight")
	quit(0)

func _initialize() -> void:
	call_deferred("_run")
