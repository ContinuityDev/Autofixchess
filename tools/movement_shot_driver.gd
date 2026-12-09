# Verification driver for the combat movement/animation round (does not modify the game).
# Run: xvfb-run -a -s "-screen 0 1920x1080x24" godot --path godot --rendering-driver opengl3 \
#      --resolution 1920x1080 --script /workspace/pac-port/tools/movement_shot_driver.gd
# Writes shots/movement_f1_glide.png (units caught mid-glide) and shots/movement_f2_attack.png (mid-attack).
extends SceneTree

var out_dir := "/workspace/pac-port/shots/"
var main: Node

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir + name + ".png")
	print("saved ", name)

func _add(species: String, suffix: String, stars: int, x: int, y: int) -> void:
	var id := species if suffix.is_empty() else "%s#%s" % [species, suffix]
	main.board.model.add_unit(UnitData.new(id, UnitView.display_name(species, stars), "Common", stars, x, y))

func _stats() -> Dictionary:
	var c := {"walk": 0, "mid": 0, "attack": 0, "ability": 0, "idle": 0}
	var view: CombatView = main.combat_view
	view.sync_animation()
	for e in main.combat.entities:
		if e.hp <= 0: continue
		var v := view.visual_of(e)
		c[v.state] += 1
		var g: Vector2 = v.grid
		if v.state == "walk" and (absf(g.x - roundf(g.x)) > 0.2 or absf(g.y - roundf(g.y)) > 0.2):
			c.mid += 1
	return c

func _dump(tag: String) -> void:
	var view: CombatView = main.combat_view
	for e in main.combat.entities:
		if e.hp <= 0: continue
		var v := view.visual_of(e)
		if v.state in ["walk", "attack", "ability"]:
			var fr := SpriteAnimator.sprite_frame(e.species, e.stars, v.state, v.facing, float(v.state_ms), float(v.state_total_ms))
			print(tag, " t=", main.combat.time_ms, " ", e.id, " ", e.species, " stars=", e.stars, " team=", e.team, " cell=", e.cell(), " grid=", v.grid, " ", v.state, " ", v.facing, " flip=", v.flip_h, " ", fr.path.get_file())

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
	for _i in 8: await process_frame
	main.board.model.units.clear()
	_add("charmander", "", 3, 0, 1)
	_add("squirtle", "", 3, 1, 1)
	_add("gastly", "", 3, 2, 1)
	_add("gible", "", 3, 3, 1)
	_add("larvitar", "", 3, 4, 1)
	_add("abra", "", 2, 5, 1)
	_add("litwick", "", 1, 6, 1)
	_add("azurill", "", 2, 7, 1)
	_add("pikachu", "", 2, 1, 2)
	_add("machop", "", 3, 3, 2)
	_add("horsea", "", 3, 5, 2)
	main.board.refresh()
	main.start_fight()
	var enemies := [
		{"species": "treecko", "x": 1, "y": 1, "stars": 3}, {"species": "horsea", "x": 2, "y": 1, "stars": 3},
		{"species": "timburr", "x": 3, "y": 1, "stars": 3}, {"species": "caterpie", "x": 4, "y": 1, "stars": 3},
		{"species": "azurill", "x": 5, "y": 1, "stars": 2}, {"species": "gible", "x": 6, "y": 1, "stars": 2},
		{"species": "geodude", "x": 3, "y": 2, "stars": 3}, {"species": "machop", "x": 4, "y": 2, "stars": 3},
		{"species": "zubat", "x": 2, "y": 2, "stars": 3}, {"species": "omanyte", "x": 5, "y": 2, "stars": 2},
	]
	var players: Array[UnitData] = []
	for u in main.board.model.units.values():
		if u.position_y > 0: players.append(u)
	main.combat.setup(players, enemies)
	main.combat_view.refresh()
	main.set_process(false) # freeze the real-time stepping; we advance the model ourselves
	var got_glide := false
	var best_attack := 0
	var shot_attack := false
	var guard := 0
	while guard < 1000 and not main.combat.finished:
		guard += 1
		main.advance_fight(20)
		var c := _stats()
		if guard % 25 == 0 and guard < 200: print(main.combat.time_ms, " ", c)
		if not got_glide and c.mid >= 8:
			await process_frame
			_dump("glide")
			await _shot("movement_f1_glide")
			got_glide = true
		if got_glide and c.attack >= 6 and not shot_attack:
			await process_frame
			_dump("attack")
			await _shot("movement_f2_attack")
			shot_attack = true
		if got_glide and shot_attack:
			break
	print("got_glide=", got_glide, " shot_attack=", shot_attack, " t=", main.combat.time_ms)
	quit(0)

func _initialize() -> void:
	call_deferred("_run")
