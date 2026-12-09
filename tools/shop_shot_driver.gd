extends SceneTree

## Capture a 1920x1080 PICK-phase screenshot showing the shop.
## Usage (from repo root):
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --path godot \
##     --rendering-driver opengl3 --script res://../tools/shop_shot_driver.gd

const OUT := "/opt/cursor/artifacts/shop_pick_portraits.png"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	win.content_scale_factor = 1.0
	await process_frame

	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	# Let HUD/shop layout and textures settle.
	for _i in range(8):
		await process_frame

	DirAccess.make_dir_recursive_absolute("/opt/cursor/artifacts")
	var img: Image = root.get_viewport().get_texture().get_image()
	var err := img.save_png(OUT)
	if err != OK:
		push_error("Failed to save screenshot: %s" % error_string(err))
		quit(1)
		return
	print("saved ", OUT, " ", img.get_size())
	quit(0)
