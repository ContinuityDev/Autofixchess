extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D4 (Pause Menu, Audio, Hotkeys & Local Settings).
var fails: int = 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _rect_str(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [int(round(r.position.x)), int(round(r.position.y)), int(round(r.size.x)), int(round(r.size.y))]

func _initialize() -> void:
	var cfg: Dictionary = PauseMenuData.load_config()
	_check(not cfg.is_empty() and PauseMenuData.validate(cfg), "config valid")

	var tabs: Array = cfg.get("tabs", []) as Array
	var tab_ids: PackedStringArray = []
	for t in tabs:
		tab_ids.append(str((t as Dictionary).get("id", "")))
	var bg: String = str(cfg.get("background_path", ""))
	var ad: Dictionary = cfg.get("audio", {}) as Dictionary
	print("D4_CONFIG ver=%d tabs=%s audio=%d/%d/%d bg=%s exists=%d no_town=%d" % [
		int(cfg.get("version", 0)),
		",".join(tab_ids),
		int(ad.get("master", 0)),
		int(ad.get("music", 0)),
		int(ad.get("sfx", 0)),
		bg,
		1 if ResourceLoader.exists(bg) else 0,
		0 if bg.to_lower().contains("town") else 1
	])

	# Deterministic percent -> integer dB table
	print("D4_AUDIO_DB p0=%d p30=%d p50=%d p80=%d p100=%d mute=%d" % [
		PauseMenuData.percent_to_db(0, false, -60),
		PauseMenuData.percent_to_db(30, false, -60),
		PauseMenuData.percent_to_db(50, false, -60),
		PauseMenuData.percent_to_db(80, false, -60),
		PauseMenuData.percent_to_db(100, false, -60),
		PauseMenuData.percent_to_db(80, true, -60)
	])

	# Default hotkeys & keycode roundtrip
	var def_hk: Dictionary = PauseMenuData.default_hotkeys(cfg)
	var hk_pairs: PackedStringArray = []
	for entry in cfg.get("hotkeys", []) as Array:
		var aid: String = str((entry as Dictionary).get("id", ""))
		var key_lbl: String = str(def_hk.get(aid, ""))
		var code: int = PauseMenuData.key_label_to_code(key_lbl)
		_check(PauseMenuData.key_code_to_label(code) == key_lbl, "key roundtrip: " + aid)
		hk_pairs.append("%s=%s" % [aid, key_lbl])
	print("D4_HOTKEYS %s" % ",".join(hk_pairs))

	# Rebind validation: valid rebind, conflict rejection, reserved key rejection
	var model: PauseMenuModel = PauseMenuModel.new(cfg)
	var r_ok: Dictionary = model.rebind_key("reroll_shop", "R")
	var r_conf: Dictionary = model.rebind_key("buy_xp", "R")
	var r_res: Dictionary = model.rebind_key("buy_xp", "Enter")
	_check(bool(r_ok.ok) and not bool(r_conf.ok) and not bool(r_res.ok), "rebind validation")
	print("D4_REBIND ok=%d new=%s conflict_ok=%d conflict_with=%s reserved_ok=%d" % [
		1 if bool(r_ok.ok) else 0,
		str(model.hotkeys.get("reroll_shop", "")),
		1 if bool(r_conf.ok) else 0,
		str(r_conf.get("conflict_with", "")),
		1 if bool(r_res.ok) else 0
	])

	# Settings JSON roundtrip
	model.set_volume("master", 65)
	model.set_volume("music", 40)
	model.set_volume("sfx", 55)
	model.set_muted(false)
	model.enemy_synergies = false
	model.phase_timers = false
	var raw_json: String = PauseMenuData.serialize_settings(model.snapshot())
	var parsed: Dictionary = PauseMenuData.parse_settings(raw_json, cfg)
	_check(not parsed.is_empty() and int(parsed.master) == 65 and str((parsed.hotkeys as Dictionary).reroll_shop) == "R", "settings roundtrip")
	print("D4_SETTINGS master=%d music=%d sfx=%d muted=%d enemy=%d timers=%d reroll=%s" % [
		int(parsed.master),
		int(parsed.music),
		int(parsed.sfx),
		1 if bool(parsed.muted) else 0,
		1 if bool(parsed.enemy_synergies) else 0,
		1 if bool(parsed.phase_timers) else 0,
		str((parsed.hotkeys as Dictionary).get("reroll_shop", ""))
	])

	# Layout non-overlap sanity on 1920x1080 logical coordinates
	var rects: Array[Rect2] = [
		PauseMenuLayout.TITLE,
		PauseMenuLayout.SUBTITLE,
		PauseMenuLayout.nav_rect(0),
		PauseMenuLayout.nav_rect(1),
		PauseMenuLayout.nav_rect(2),
		PauseMenuLayout.BODY,
		PauseMenuLayout.STATUS,
		PauseMenuLayout.action_btn_rect(0),
		PauseMenuLayout.action_btn_rect(1),
		PauseMenuLayout.action_btn_rect(2)
	]
	var overlaps: int = 0
	for i in range(rects.size()):
		for j in range(i + 1, rects.size()):
			if rects[i].intersects(rects[j]):
				overlaps += 1
	for other in [OfflineMenuLayout.MENU_BUTTON, AfterGameLayout.REOPEN_BUTTON, DpsMeterLayout.TOGGLE]:
		if PauseMenuLayout.PAUSE_BUTTON.intersects(other):
			overlaps += 1
	_check(overlaps == 0, "layout zero overlaps")
	print("D4_LAYOUT pause_btn=%s card=%s overlaps=%d" % [
		_rect_str(PauseMenuLayout.PAUSE_BUTTON),
		_rect_str(PauseMenuLayout.CARD),
		overlaps
	])

	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
