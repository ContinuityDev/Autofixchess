extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func region(node: Control, expected: Rect2, description: String) -> void:
	check(HudLayout.VIEWPORT.encloses(expected), description + " inside viewport")
	check(node.get_global_rect().is_equal_approx(expected), description + " actual rect")

func _run() -> void:
	# Headless Godot defaults to a 64x64 window, which inflates font metrics and
	# makes fixed HUD controls expand past their layout rectangles. Match the
	# designed 1920x1080 viewport before building the scene.
	var win := root.get_window()
	win.size = Vector2i(1920, 1080)
	win.content_scale_size = Vector2i(1920, 1080)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	win.content_scale_factor = 1.0
	await process_frame

	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	var hud: BoardHUD = main.hud
	var shop: ShopView = main.shop_view
	region(hud.left_rail, Rect2(0,0,84,1080), "Left rail")
	region(hud.logo_cell, Rect2(0,0,80,80), "Logo cell")
	for i in range(5):
		region(hud.rail_buttons[i], Rect2(0,80+70*i,80,70), "Rail button %d" % i)
	region(hud.exit_button, Rect2(0,1010,80,70), "Exit")
	region(hud.synergy_panel, Rect2(94,97,228,756), "Synergy panel")
	region(hud.stage_header, Rect2(635,6,732,60), "Stage header")
	region(hud.timer_bar, Rect2(635,66,732,17), "Timer bar")
	var player_y := [8,136,271,406,541,676,811,946]
	for i in range(8):
		region(hud.player_cells[i], Rect2(1829,player_y[i],89,117), "Player %d" % i)
		region(hud.hp_pills[i], Rect2(1844,player_y[i]+85,62,30), "Player HP pill %d" % i)
	region(hud.life_box, Rect2(268,828,160,58), "Life box")
	region(hud.gold_box, Rect2(454,828,145,58), "Gold box")
	region(hud.team_box, Rect2(1563,828,173,58), "Team box")
	region(shop, Rect2(238,881,1529,191), "Shop")
	region(shop.odds_strip, Rect2(256,919,259,39), "Odds strip")
	region(shop.lock_button, Rect2(256,984,60,66), "Lock")
	region(shop.refresh_button, Rect2(326,984,191,66), "Refresh")
	region(shop.pool_buttons[0], Rect2(536,901,70,70), "Pool top")
	region(shop.pool_buttons[1], Rect2(536,984,70,70), "Pool bottom")
	for i in range(6):
		region(shop.cards[i], Rect2(620+151*i,919,143,115), "Shop card %d" % i)
	region(shop.level_label, Rect2(1536,921,59,37), "Level label")
	region(shop.xp_button, Rect2(1601,912,150,52), "Buy XP")
	region(shop.xp_bar, Rect2(1542,992,216,39), "XP bar")
	region(hud.dev_controls, Rect2(336,8,284,44), "Dev controls")

	var shop_children: Array[Rect2] = [HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP]
	for i in range(6):
		shop_children.append(HudLayout.card(i))
	var nonoverlap := true
	for i in range(shop_children.size()):
		nonoverlap = nonoverlap and HudLayout.SHOP.encloses(shop_children[i])
		for j in range(i+1,shop_children.size()):
			nonoverlap = nonoverlap and not shop_children[i].intersects(shop_children[j])
	check(nonoverlap, "All shop regions contained with no overlap")
	check(not HudLayout.STAGE.intersects(HudLayout.DEV) and not HudLayout.STAGE.intersects(HudLayout.TIMER), "Header, timer and dev controls do not overlap")
	var board_rect := Rect2(634.5,146.5,747,699)
	check(not board_rect.intersects(HudLayout.SHOP) and not board_rect.intersects(HudLayout.SYNERGIES) and not board_rect.intersects(HudLayout.LEFT_RAIL), "Board and bench avoid shop, synergy panel and rail")
	var players_clear := true
	for i in range(8):
		players_clear = players_clear and not HudLayout.player_cell(i).intersects(HudLayout.SHOP)
		if i > 0:
			players_clear = players_clear and not HudLayout.player_cell(i).intersects(HudLayout.player_cell(i-1))
	check(players_clear, "Player cells avoid shop and each other")
	check(HudLayout.SYNERGIES.intersects(HudLayout.LIFE) and HudLayout.SHOP.intersects(HudLayout.LIFE), "Intentional life box layering overlaps")
	check(HudLayout.SHOP.intersects(HudLayout.GOLD) and HudLayout.SHOP.intersects(HudLayout.TEAM), "Stat boxes intentionally tuck behind shop")
	check(main.board.BOARD_ORIGIN == Vector2(672,760), "Board origin unchanged")
	check(hud.z_index > main.combat_view.z_index and shop.z_index > main.combat_view.z_index, "HUD and shop above combat")

	check(main.board.place_unit("pikachu",2,3), "Place first unit")
	check(main.board.place_unit("bulbasaur",3,3), "Place second unit")
	await process_frame
	check(hud.synergy_panel.rows.size() == 5, "Synergy rows update on board placement")
	for i in range(hud.synergy_panel.rows.size()):
		region(hud.synergy_panel.rows[i], Rect2(107,221+93*i,202,79), "Synergy row %d" % i)
	check(hud.synergy_panel.scroll.clip_contents, "Rows clipped within scroll viewport")
	check(hud.phase_button.text == "Fight" and not hud.opponent.visible and is_equal_approx(hud.timer_fill.size.x, HudLayout.TIMER.size.x-8), "PICK header and timer")
	main.start_fight()
	check(main.combat.use_synergies and hud.phase_button.text == "Return" and hud.opponent.visible, "FIGHT enables synergies and opponent")
	main.advance_fight(20)
	check(hud.timer_fill.size.x < HudLayout.TIMER.size.x-8, "FIGHT timer decreases")
	main.end_fight()
	check(hud.phase_button.text == "Fight" and not hud.opponent.visible, "Return restores PICK")
	main.free()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
