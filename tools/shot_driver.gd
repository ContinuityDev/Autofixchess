# Screenshot driver (does not modify the game). Usage:
#   xvfb-run -a -s "-screen 0 1920x1080x24" /workspace/tools/godot --path /workspace/pac-port/godot \
#     --rendering-driver opengl3 --script res://../tools/shot_driver.gd -- baseline
# (the script path is absolute below in run_shots.sh)
extends SceneTree

var prefix := "baseline"
var main: Node
var step := 0
var frames_wait := 0
var board: Control
const OUT := "/workspace/pac-port/shots/"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		prefix = args[0]
	root.size = Vector2i(1920, 1080)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	board = main.get_node("BoardView")

func _shot(name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(OUT + "%s_%s.png" % [prefix, name])
	print("saved ", name, " ", img.get_size())

func _mouse(pos: Vector2, pressed := false, button_event := false, release := false) -> void:
	if button_event:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.position = pos
		b.global_position = pos
		b.pressed = not release
		b.button_mask = 0 if release else MOUSE_BUTTON_MASK_LEFT
		root.push_input(b)
	else:
		var m := InputEventMouseMotion.new()
		m.position = pos
		m.global_position = pos
		m.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		root.push_input(m)

func _process(_delta: float) -> bool:
	frames_wait += 1
	if frames_wait < 10:
		return false
	frames_wait = 0
	var bench0: Vector2 = board.cell_center(0, 0)
	var target: Vector2 = board.cell_center(3, 3)
	match step:
		0: _shot("01_initial")
		1:
			_mouse(bench0, false, true)            # press on bench x=0 (first unit)
			_mouse(bench0 + Vector2(0, -60), true)
			_mouse(bench0 + Vector2(120, -200), true)
		2:
			_mouse(target + Vector2(5, 5), true)    # hover over destination
		3: _shot("02_dragging")
		4:
			_mouse(target, false, true, true)       # release
		5: _shot("03_after_drop")
		6:
			# drag bench x=1 up to the sell zone
			var src: Vector2 = board.cell_center(1, 0)
			_mouse(src, false, true)
			_mouse(src + Vector2(0, -100), true)
			_mouse(Vector2(1000, 250), true)
		7: _shot("04_sell_zone")
		8:
			_mouse(Vector2(1000, 250), false, true, true)
		9: _shot("05_after_sell")
		10:
			quit(0)
	step += 1
	return false
