# Combat screenshot driver (does not modify the game). Run via tools/run_fight_shots.sh <prefix>
# Assumes (see COMBAT_SPEC.md §2):
#   scenes/main.tscn root script `Main` with: start_fight(), end_fight(), advance_fight(ms:int),
#       is_fight_running() -> bool, var combat (CombatModel: finished:bool, result:String, time_ms:int), var board (BoardView)
#   BoardView: spawn_demo_unit(species_id:String)->String, place_unit(unit_id:String,x:int,y:int)->bool
# Shots: <prefix>_f01_placed, f02_fight_start, f03_fight_t3s, f04_fight_t8s, f05_result, f06_returned
extends SceneTree

var prefix := "fight"
var main: Node
var board: Node
var step := 0
var wait := 0
# Prefer repo-local shots/; fall back to legacy /workspace path if present.
var out_dir := ""

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		prefix = args[0]
	out_dir = _resolve_out_dir()
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(1920, 1080)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	board = main.get_node("BoardView")

func _resolve_out_dir() -> String:
	# Script lives at <repo>/tools/fight_shot_driver.gd when launched with --script.
	var script_path := ProjectSettings.globalize_path("res://")
	# Prefer sibling ../shots from the godot project root.
	var candidate := script_path.path_join("../shots")
	if DirAccess.dir_exists_absolute(candidate) or DirAccess.make_dir_recursive_absolute(candidate) == OK:
		return candidate.simplify_path() + "/"
	if DirAccess.dir_exists_absolute("/workspace/pac-port/shots") or DirAccess.make_dir_recursive_absolute("/workspace/pac-port/shots") == OK:
		return "/workspace/pac-port/shots/"
	return OS.get_user_data_dir().path_join("shots") + "/"

func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(out_dir + "%s_%s.png" % [prefix, name])
	print("saved ", name, " t=", _t())

func _t() -> int:
	return main.combat.time_ms if "combat" in main and main.combat != null else -1

func _need(obj: Object, method: String) -> bool:
	if not obj.has_method(method):
		push_error("MISSING API: %s.%s() (see COMBAT_SPEC.md §2)" % [obj.get_class(), method])
		quit(2)
		return false
	return true

func _process(_delta: float) -> bool:
	wait += 1
	if wait < 6:
		return false
	wait = 0
	match step:
		0:
			for m in ["start_fight", "end_fight", "advance_fight", "is_fight_running"]:
				if not _need(main, m): return true
			for m in ["place_unit"]:
				if not _need(board, m): return true
			# pikachu (bench 0) and bulbasaur (bench 1) -> battle row 3 (front row), x=3 and x=4
			print("place pikachu ", board.place_unit("pikachu", 3, 3))
			print("place bulbasaur ", board.place_unit("bulbasaur", 4, 3))
		1: _shot("f01_placed")
		2: main.start_fight()
		3: _shot("f02_fight_start")
		4: main.advance_fight(3000)
		5: _shot("f03_fight_t3s")
		6: main.advance_fight(5000)
		7: _shot("f04_fight_t8s")
		8:
			# fast-forward in 500 ms slices until the result (max 45 s of fight time)
			var guard := 0
			while not main.combat.finished and guard < 100:
				main.advance_fight(500)
				guard += 1
			print("result=", main.combat.result, " time_ms=", main.combat.time_ms)
		9: _shot("f05_result")
		10: main.end_fight()
		11: _shot("f06_returned")
		12:
			quit(0)
	step += 1
	return false
