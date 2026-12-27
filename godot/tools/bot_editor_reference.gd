extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D8 (Offline bot editor).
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
	var cfg: Dictionary = BotEditorData.load_config()
	_check(not cfg.is_empty(), "config valid")
	if cfg.is_empty():
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = cfg.duplicate(true)
	cfg.storage_path = "user://d8_reference_%d.json" % OS.get_process_id()
	var cat: Dictionary = BotEditorData.catalog()
	var counts: Dictionary = {}
	for id in cat.species:
		var g: String = str(cat.groups[id])
		counts[g] = int(counts.get(g, 0)) + 1
	print("D8_CONFIG ver=%d elo=%d-%d steps=%d team=%d items=%d" % [int(cfg.schema_version), int(cfg.min_elo), int(cfg.max_elo), int(cfg.max_steps), int(cfg.max_team), int(cfg.max_items)])
	print("D8_CATALOG pokemon=%d base=%d wave1=%d wave2=%d wave3=%d unique=%d items=%d builtins=%d" % [cat.species.size(), int(counts.get("Base", 0)), int(counts.get("Wave 1", 0)), int(counts.get("Wave 2", 0)), int(counts.get("Wave 3", 0)), int(counts.get("Unique", 0)), cat.item_ids.size(), BotEditorData.builtin_bots().size()])
	var m = BotEditorModel.new(cfg)
	print("D8_DEFAULT id=%s author=%s avatar=%s portrait=%s elo=%d" % [str(m.bot.id), str(m.bot.author), str(m.bot.avatar), BotEditorData.portrait_path(str(m.bot.avatar), 1).get_file(), int(m.bot.elo)])
	_check(m.set_metadata("name", "Reference Bot"), "name")
	_check(m.place_unit("pikachu", 0, 1, 1), "place pichu")
	_check(m.equip_item("magnet"), "equip")
	_check(m.place_unit("mareep", 1, 2, 2), "place mareep")
	_check(m.place_unit("elekid", 2, 3, 3), "place elekid")
	_check(m.place_unit("weedle", 0, 0, 1), "place bench")
	_check(m.move_unit(0, 1, 7, 1), "move")
	var syn: PackedStringArray = []
	for s in m.active_synergies():
		syn.append("%s:%d:%d" % [str(s.type), int(s.count), int(s.tier)])
	print("D8_BOARD team=%d total=%d selected=%d,%d synergies=%s" % [m.team_count(), m.current_board().size(), int(m.selected_x), int(m.selected_y), ",".join(syn)])
	_check(m.duplicate_step(), "duplicate")
	_check(m.set_rounds(2), "rounds")
	_check(m.place_unit("absol", 3, 3, 1), "unique")
	_check(m.add_step(), "add")
	_check(m.delete_step(), "delete")
	_check(m.switch_step(0), "switch")
	print("D8_STEPS count=%d active=%d rounds=%d,%d valid=%d" % [m.bot.steps.size(), int(m.active_step), int(m.bot.steps[0].roundsRequired), int(m.bot.steps[1].roundsRequired), _b(m.validate_current().is_empty())])
	var saved: bool = m.save_bot()
	var exported: String = m.export_json()
	m.set_metadata("elo", 1200)
	var overwritten: bool = m.overwrite_bot()
	var loaded: bool = m.load_bot("custom_1")
	var imported: bool = m.import_json(exported)
	var rejected: bool = not m.import_json("{broken")
	_check(saved and overwritten and loaded and imported and rejected, "persistence")
	print("D8_STORAGE saved=%d overwritten=%d loaded=%d imported=%d rejected=%d library=%d import_id=%s" % [_b(saved), _b(overwritten), _b(loaded), _b(imported), _b(rejected), m.library.size(), str(m.bot.id)])
	var base: Dictionary = BotsV2Data.load_bots()
	var selected: Dictionary = m.select_lobby(base, "normal", 42)
	var custom: int = 0
	for b in selected.get("bots", []):
		if bool(b.get("custom", false)):
			custom += 1
	var lobby = BotsV2LobbyModel.new(42, {}, selected, EvolutionData.load_config())
	var board: Array = lobby.current_board("custom_1")
	var units: PackedStringArray = []
	for u in board:
		units.append("%s:%d:%d,%d" % [str(u.id), int(u.stars), int(u.x), int(u.y)])
	lobby.advance_stage(2)
	var first: int = int(lobby.player("custom_1").bot.step)
	lobby.advance_stage(3)
	var second: int = int(lobby.player("custom_1").bot.step)
	print("D8_LOBBY players=%d custom=%d board=%s steps=%d,%d save_compat=%d" % [lobby.players.size(), custom, ",".join(units), first, second, _b(BotsV2Data.validate(selected) or BotEditorSaveCompat.validate(selected))])
	_check(m.set_include_custom(false), "disable")
	var disabled: bool = m.select_lobby(base, "normal", 42).is_empty()
	var cloned: bool = m.clone_builtin(str(m.builtins[0].id))
	var deleted: bool = m.delete_bot("custom_1")
	_check(disabled and cloned and deleted, "disable clone delete")
	print("D8_FALLBACK disabled=%d cloned=%d clone_steps=%d deleted=%d library=%d" % [_b(disabled), _b(cloned), m.bot.steps.size(), _b(deleted), m.library.size()])
	var o1080: int = BotEditorLayout.overlap_count(Vector2(1920, 1080))
	var o720: int = BotEditorLayout.overlap_count(Vector2(1280, 720))
	_check(o1080 == 0 and o720 == 0, "layout overlaps")
	print("D8_LAYOUT menu=%s card=%s overlaps1080=%d overlaps720=%d" % [_rect_str(BotEditorLayout.MENU_BUTTON), _rect_str(BotEditorLayout.CARD), o1080, o720])
	for suffix in ["", ".tmp", ".corrupt"]:
		var path: String = str(cfg.storage_path) + str(suffix)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
