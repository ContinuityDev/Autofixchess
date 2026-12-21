extends SceneTree

# Offline Main Menu (D3) reference runner. Must produce byte-identical output on Godot 4.3 and 4.7.2.

var cfg: Dictionary = {}
var bots_v2: Dictionary = {}
var evo_cfg: Dictionary = {}
var fails: int = 0

func _initialize() -> void:
	cfg = OfflineMenuData.load_config()
	if cfg.is_empty() or not OfflineMenuData.validate(cfg):
		print("REFERENCE fails=1 (data/offline_menu/config.json missing or invalid)")
		quit(1)
		return
	bots_v2 = BotsV2Data.load_bots()
	evo_cfg = EvolutionData.load_config()

	_ref_config()
	_ref_difficulties()
	_ref_seeds_and_portraits()
	_ref_layout()

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _ref_config() -> void:
	var bg: String = str(cfg.get("background", ""))
	var bg_exists: int = 1 if FileAccess.file_exists(bg) else 0
	var no_town: int = 1 if not bg.to_lower().contains("town") else 0
	if bg_exists == 0 or no_town == 0:
		fails += 1
	var diffs: Array = cfg.get("difficulties", []) as Array
	var diff_ids: Array[String] = []
	for d in diffs:
		diff_ids.append(str((d as Dictionary).get("id", "")))
	print("D3_CONFIG ver=%d bots=%d default=%s diffs=%s bg=%s exists=%d no_town=%d" % [
		int(cfg.get("version", 0)), int(cfg.get("bot_count", 0)),
		str(cfg.get("default_difficulty", "")), ",".join(diff_ids),
		bg, bg_exists, no_town,
	])

func _ref_difficulties() -> void:
	for did in ["easy", "normal", "hard", "master"]:
		var picked: Array[Dictionary] = OfflineMenuData.select_bots(bots_v2, cfg, did, 42, 7)
		if picked.size() != 7:
			fails += 1
		var min_e: int = 999999
		var max_e: int = -1
		var names: Array[String] = []
		for b in picked:
			var e: int = int(b.get("elo", 0))
			min_e = mini(min_e, e)
			max_e = maxi(max_e, e)
			names.append(str(b.get("name", "")))
		print("D3_DIFF id=%s seed=42 count=%d elo=%d..%d bots=%s" % [
			did, picked.size(), min_e, max_e, "|".join(names),
		])

func _ref_seeds_and_portraits() -> void:
	var s_blank: int = OfflineMenuData.parse_seed("", 17)
	var s_num: int = OfflineMenuData.parse_seed("42", 1)
	var s_neg: int = OfflineMenuData.parse_seed("-7", 1)
	var s_txt: int = OfflineMenuData.parse_seed("pichu", 1)
	print("D3_SEED blank=%d num=%d neg=%d txt=%d" % [s_blank, s_num, s_neg, s_txt])
	for av in ["pikachu", "geodude", "squirtle", "gastly"]:
		var p: String = OfflineMenuData.bot_portrait_path(av, evo_cfg)
		var ex: int = 1 if FileAccess.file_exists(p) else 0
		if ex == 0:
			fails += 1
		print("D3_PORTRAIT av=%s path=%s exists=%d" % [av, p, ex])

func _ref_layout() -> void:
	var mb: Rect2 = OfflineMenuLayout.MENU_BUTTON
	var card: Rect2 = OfflineMenuLayout.CARD
	var board_rect: Rect2 = Rect2(624, 136, 768, 672)
	var player_col: Rect2 = Rect2(HudLayout.PLAYER_X, 0, HudLayout.PLAYER_SIZE.x, 1080)
	var blocked: Array[Rect2] = [
		HudLayout.LEFT_RAIL,
		HudLayout.DEV,
		HudLayout.STAGE,
		HudLayout.TIMER,
		HudLayout.SYNERGIES,
		HudLayout.SHOP,
		HudLayout.ORB,
		HudLayout.TEAM,
		board_rect,
		player_col,
		WeatherLayout.BADGE,
		DpsMeterLayout.TOGGLE,
		DpsMeterLayout.PANEL,
	]
	var overlaps: int = 0
	for b in blocked:
		if mb.intersects(b):
			overlaps += 1
	if not HudLayout.VIEWPORT.encloses(mb) or not HudLayout.VIEWPORT.encloses(card):
		overlaps += 1
	if overlaps > 0:
		fails += 1
	print("D3_LAYOUT menu_btn=%d,%d,%d,%d card=%d,%d,%d,%d overlaps=%d" % [
		int(mb.position.x), int(mb.position.y), int(mb.size.x), int(mb.size.y),
		int(card.position.x), int(card.position.y), int(card.size.x), int(card.size.y),
		overlaps,
	])
