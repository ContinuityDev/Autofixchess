extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D6 (Local Save & Resume).
var fails: int = 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _b(v: bool) -> int:
	return 1 if v else 0

func _rect_str(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [int(round(r.position.x)), int(round(r.position.y)), int(round(r.size.x)), int(round(r.size.y))]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var cfg: Dictionary = LocalSaveData.load_config()
	_check(not cfg.is_empty(), "config valid")
	var bg: String = str(cfg.get("background_path", ""))
	print("D6_CONFIG ver=%d autosave=%s slots=%d triggers=%s bg=%s" % [
		int(cfg.get("schema_version", 0)), str(cfg.get("autosave_path", "")),
		int(cfg.get("manual_slot_count", 0)), ",".join(PackedStringArray(cfg.get("autosave_triggers", []))), bg])

	var game = load("res://scenes/main.tscn").instantiate()
	game.area_selection_enabled = false
	game.local_save_mode = LocalSaveData.MODE_OFF
	game.offline_menu_mode = 0
	game.pause_menu_mode = 0
	game.after_game_mode = 0
	game.roster_mode = 1
	game.roster_wave3_mode = 1
	game.directions8_mode = 1
	game.bots_v2_mode = 1
	root.add_child(game)
	game.set_process(false)
	await process_frame

	var test_cfg: Dictionary = cfg.duplicate(true)
	test_cfg["autosave_path"] = "user://d6_reference_auto.json"
	test_cfg["manual_slot_paths"] = ["user://d6_reference_1.json", "user://d6_reference_2.json", "user://d6_reference_3.json"]
	var model = LocalSaveModel.new(test_cfg, game)
	for i in range(4):
		LocalSaveData.remove_file(model.path_for(i))

	game.board.model.units.clear()
	var pichu: UnitData = UnitData.new("pikachu", "Pichu", "Common", 1, 0, 1)
	pichu.items.assign(["magnet"])
	pichu.set_meta("shiny", true)
	game.board.model.add_unit(pichu)
	game.board.model.add_unit(UnitData.new("bulbasaur", "Ivysaur", "Uncommon", 2, 1, 1))
	game.board.model.add_unit(UnitData.new("squirtle", "Squirtle", "Common", 1, 0, 0))
	game.board.model.gold = 37
	game.board.model.level = 4
	game.economy.round_number = 3
	game.lobby.stage = 3
	game.economy.xp = 2
	game.economy.streak_type = "WIN"
	game.economy.streak_value = 1
	game.player_life = 86
	game.shop.locked = true
	game.board.refresh()

	var snap: Dictionary = model.capture()
	var raw: String = LocalSaveData.serialize(snap)
	var parsed: Dictionary = LocalSaveData.deserialize(raw)
	_check(not raw.is_empty() and not parsed.is_empty(), "snapshot serializes")
	_check(LocalSaveData.serialize(parsed) == raw, "deterministic roundtrip")
	if not parsed.is_empty():
		var e: Dictionary = parsed.economy
		print("D6_ECONOMY round=%d stage=%d gold=%d xp=%d level=%d streak=%s:%d hp=%d" % [
			int(e.round), int(e.stage), int(e.gold), int(e.xp), int(e.level),
			str(e.streak_type), int(e.streak_value), int(parsed.player.hp)])
		var units: PackedStringArray = []
		for u in parsed.board:
			units.append("%s@%d,%d*%d" % [str(u.species), int(u.x), int(u.y), int(u.stars)])
		print("D6_UNITS board=%s bench=%d inventory=%d shiny=%d shop=%d locked=%d" % [
			";".join(units), parsed.bench.size(), parsed.inventory.size(),
			_b(bool(parsed.board[0].shiny)), parsed.shop.offers.size(), _b(bool(parsed.shop.locked))])
		print("D6_LOBBY players=%d difficulty=%s seed=%d directions8=%d" % [
			parsed.lobby.players.size(), str(parsed.lobby.difficulty), int(parsed.lobby.seed),
			_b(bool(parsed.toggles.directions8_on))])

	var auto_ok: bool = model.autosave(LocalSaveData.TRIGGER_PICK)
	var manual_ok: bool = model.save_slot(2)
	var has_auto: bool = model.has_autosave()
	game.board.model.gold = 1
	game.board.model.units.clear()
	var loaded: bool = model.load_slot(2)
	var restored: bool = LocalSaveData.serialize(model.capture()) == raw
	_check(auto_ok and manual_ok and has_auto and loaded and restored, "save and restore")
	var preview: Dictionary = model.preview(2)
	var portrait: String = ""
	if bool(preview.get("valid", false)) and not preview.team.is_empty():
		portrait = str(preview.team[0].portrait)
	var deleted: bool = model.delete_slot(2)
	print("D6_SLOTS autosave=%d manual=%d restored=%d deleted=%d portrait=%s combat8=%d" % [
		_b(has_auto), _b(manual_ok), _b(restored), _b(deleted and model.read_slot(2).is_empty()),
		portrait, _b(game.combat_view is CombatView8)])

	var corrupt: int = 0
	for bad in ["", "{broken", "[]", "null", "{}", "{\"schema_version\":99}"]:
		if LocalSaveData.deserialize(bad).is_empty():
			corrupt += 1
	_check(corrupt == 6, "corrupt JSON rejected")
	var missing: bool = LocalSaveData.read_file("user://d6_reference_missing.json").is_empty()
	_check(missing, "missing file rejected")
	var blocked: Dictionary = test_cfg.duplicate(true)
	blocked["manual_slot_paths"] = ["user://d6_reference_no_dir/1.json", "user://d6_reference_2.json", "user://d6_reference_3.json"]
	var fallback = LocalSaveModel.new(blocked, game)
	var failed_write: bool = not fallback.save_slot(1)
	var still_readable: bool = fallback.has_autosave()
	_check(failed_write and fallback.read_only and still_readable, "read-only fallback")
	print("D6_RESILIENCE corrupt=%d missing=%d readonly=%d readable=%d" % [corrupt, _b(missing), _b(fallback.read_only), _b(still_readable)])

	var o1080: int = LocalSaveLayout.overlap_count(Vector2(1920, 1080))
	var o720: int = LocalSaveLayout.overlap_count(Vector2(1280, 720))
	_check(o1080 == 0 and o720 == 0, "layout overlaps")
	print("D6_LAYOUT save_btn=%s card=%s overlaps1080=%d overlaps720=%d" % [
		_rect_str(LocalSaveLayout.SAVE_BUTTON), _rect_str(LocalSaveLayout.CARD), o1080, o720])

	for i in range(4):
		LocalSaveData.remove_file(model.path_for(i))
	game.free()
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
