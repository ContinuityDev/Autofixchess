extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D7 (Sound/music per stage).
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
	var cfg: Dictionary = StageAudioData.load_config()
	_check(not cfg.is_empty(), "config valid")
	if cfg.is_empty():
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	print("D7_CONFIG ver=%d rate=%d tracks=%d areas=%d sfx=%d crossfade_ms=%d" % [
		int(cfg.schema_version), int(cfg.sample_rate), cfg.tracks.size(), cfg.areas.size(), cfg.sfx.size(), int(cfg.crossfade_ms)])

	var areas: Array = cfg.areas.keys()
	areas.sort()
	var mapped: PackedStringArray = []
	for a in areas:
		mapped.append(StageAudioData.resolve_track(cfg, {"screen": "PICK", "stage": 2, "area": a}))
	print("D7_AREAS " + ",".join(mapped))

	var contexts: Array = [
		{"screen": "MAIN_MENU"},
		{"screen": "TOWN", "stage": 1},
		{"screen": "TOWN", "stage": 10},
		{"screen": "TOWN", "stage": 20},
		{"screen": "CAROUSEL", "stage": 4},
		{"screen": "FIGHT", "stage": 4, "area": "tiny_woods"},
		{"screen": "FIGHT", "stage": 12, "area": "tiny_woods"},
		{"screen": "FIGHT", "stage": 2, "pve": true},
		{"screen": "FIGHT", "stage": 9, "pve": true},
		{"screen": "AFTER_GAME", "rank": 1},
		{"screen": "AFTER_GAME", "rank": 3},
		{"screen": "AFTER_GAME", "rank": 8}
	]
	var resolved: PackedStringArray = []
	for c in contexts:
		resolved.append(StageAudioData.resolve_track(cfg, c))
	print("D7_SCREENS " + ",".join(resolved))

	var m = StageAudioModel.new(cfg)
	m.update_context({"screen": "MAIN_MENU"})
	var same: bool = not m.update_context({"screen": "MAIN_MENU"})
	m.update_context({"screen": "PICK", "stage": 1, "area": "crystal_cave1"})
	m.advance(400)
	var mid: int = roundi(m.fade_progress() * 100.0)
	m.advance(400)
	var ended: bool = m.previous_track.is_empty()
	m.set_paused(true)
	var pause_db: int = m.duck_db()
	m.set_paused(false)
	_check(same and mid == 50 and ended and pause_db == -8, "crossfade and ducking")
	print("D7_TRANSITION track=%s same=%d mid_percent=%d ended=%d pause_db=%d transitions=%d" % [
		m.current_track, _b(same), mid, _b(ended), pause_db, m.transitions])

	var first: bool = m.queue_sfx("buy")
	var repeat: bool = m.queue_sfx("buy")
	var unknown: bool = m.queue_sfx("unknown")
	m.queue_sfx("merge")
	var started: Array = m.drain_sfx()
	var duck: int = m.duck_db()
	m.advance(1000)
	var again: bool = m.queue_sfx("buy")
	_check(first and not repeat and not unknown and again, "sfx cooldown")
	print("D7_SFX first=%d repeat=%d unknown=%d started=%d duck_db=%d remaining=%d again=%d" % [
		_b(first), _b(repeat), _b(unknown), started.size(), duck, m.voices.size(), _b(again)])

	var settings = PauseMenuModel.new()
	settings.set_volume("master", 70)
	settings.set_volume("music", 40)
	settings.set_volume("sfx", 20)
	settings.set_muted(false)
	var player = StageAudioPlayer.new(cfg, m)
	root.add_child(player)
	player.set_process(false)
	m.sync_settings(settings)
	var music = player.music_stream("area_crystal_cave1")
	var effect = player.sfx_stream("buy")
	_check(music != null and effect != null, "streams generated")
	var music_ok: bool = music != null and music.loop_mode == AudioStreamWAV.LOOP_FORWARD and music.data.size() > 0
	var sfx_ok: bool = effect != null and effect.data.size() > 0
	print("D7_STREAM music_loop=%d music_bytes=%d sfx_bytes=%d music_bus=%s sfx_bus=%s" % [
		_b(music_ok), music.data.size() if music != null else 0, effect.data.size() if effect != null else 0,
		str(player.music_players[0].bus), str(player.sfx_players[0].bus)])
	settings.set_muted(true)
	m.sync_settings(settings)
	var muted_rejected: bool = not m.queue_sfx("sell")
	_check(m.music_silent() and m.sfx_silent() and muted_rejected, "mute respected")
	print("D7_SETTINGS master=%d music=%d sfx=%d muted=%d rejected=%d" % [
		m.master_volume, m.music_volume, m.sfx_volume, _b(m.muted), _b(muted_rejected)])

	var o1080: int = StageAudioData.overlap_count(Vector2(1920, 1080))
	var o720: int = StageAudioData.overlap_count(Vector2(1280, 720))
	_check(o1080 == 0 and o720 == 0, "layout overlaps")
	print("D7_LAYOUT badge=%s card=%s overlaps1080=%d overlaps720=%d" % [
		_rect_str(StageAudioData.BADGE), _rect_str(StageAudioData.CARD), o1080, o720])
	player.stop_all()
	player.free()
	music = null
	effect = null
	for i in range(3):
		await process_frame
	OS.delay_msec(100)
	await process_frame
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
