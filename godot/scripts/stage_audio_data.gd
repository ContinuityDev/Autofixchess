extends RefCounted
class_name StageAudioData
const CONFIG_PATH: String = "res://data/stage_audio/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SCHEMA_VERSION: int = 1
const REQUIRED_TRACKS: Array[String] = ["menu", "town_early", "town_mid", "town_late", "carousel", "pve", "boss", "battle", "victory", "defeat", "after_game"]
const REQUIRED_SFX: Array[String] = ["buy", "sell", "reroll", "level_up", "merge", "equip", "craft", "click", "pick_start", "fight_start", "hit", "ko", "victory", "defeat", "carousel"]
const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const BADGE: Rect2 = Rect2(1480, 16, 166, 56)
const BADGE_TITLE: Rect2 = Rect2(8, 3, 150, 26)
const BADGE_SUBTITLE: Rect2 = Rect2(8, 30, 150, 22)
const MENU_CARD: Rect2 = Rect2(20, 760, 420, 236)
const PAUSE_CARD: Rect2 = Rect2(10, 700, 420, 236)
const CARD: Rect2 = Rect2(900, 150, 420, 236)
const TITLE: Rect2 = Rect2(16, 10, 388, 52)
const SUBTITLE: Rect2 = Rect2(16, 64, 388, 30)
const INFO: Rect2 = Rect2(16, 102, 388, 30)
const MUTE: Rect2 = Rect2(16, 158, 122, 56)
const SKIP: Rect2 = Rect2(149, 158, 122, 56)
const CLOSE: Rect2 = Rect2(282, 158, 122, 56)

const REQUIRED_AREAS: Array[String] = ["magma_cavern3", "tiny_woods", "amp_plains", "mt_travail", "grass_maze", "northwind_field", "barren_valley", "crystal_cave1", "beach_cave", "mt_blaze", "forest_path", "murky_cave", "craggy_coast", "waterfall_cave"]
const ALIASES: Dictionary = {"buy_unit":"buy", "sell_unit":"sell", "refresh":"reroll", "level":"level_up", "combine":"craft", "button_click":"click", "damage":"hit", "death":"ko", "WIN":"victory", "LOSS":"defeat"}

static func is_number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func is_int(v: Variant) -> bool:
	return v is int or (v is float and is_finite(v) and floorf(v) == v)

static func _in_range(v: Variant, low: int, high: int) -> bool:
	return is_int(v) and float(v) >= float(low) and float(v) <= float(high)

static func parse_json(text: String) -> Dictionary:
	var j: JSON = JSON.new()
	if j.parse(text) != OK or not j.data is Dictionary:
		return {}
	return j.data

static func load_config(path: String = CONFIG_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var c: Dictionary = parse_json(FileAccess.get_file_as_string(path))
	return c if validate_config(c) else {}

static func _nonempty_string(v: Variant) -> bool:
	return v is String and not v.strip_edges().is_empty()

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not _in_range(c.get("schema_version"), 1, 1):
		return false
	for key in ["title", "subtitle", "provenance"]:
		if not _nonempty_string(c.get(key)):
			return false
	var ranges: Dictionary = {"sample_rate":[8000,22050], "music_steps":[4,32], "crossfade_ms":[0,5000], "pause_duck_db":[-40,0], "sfx_duck_db":[-40,0], "sfx_duck_ms":[0,5000], "max_sfx_voices":[1,16], "max_queue":[1,64], "music_cache_limit":[2,8]}
	for key in ranges:
		if not _in_range(c.get(key), int(ranges[key][0]), int(ranges[key][1])):
			return false
	for key in ["areas", "tracks", "sfx", "events", "pac_sounds"]:
		if not c.get(key) is Dictionary:
			return false
	if not c.get("boss_stages") is Array or c.boss_stages.is_empty():
		return false
	var seen: Dictionary = {}
	for stage in c.boss_stages:
		if not _in_range(stage, 1, 2147483647) or seen.has(int(stage)):
			return false
		seen[int(stage)] = true
	for id in REQUIRED_TRACKS:
		if not c.tracks.has(id):
			return false
	for id in REQUIRED_AREAS:
		if not c.areas.has(id):
			return false
	for id in c.tracks:
		var t: Variant = c.tracks[id]
		if not _nonempty_string(id) or not t is Dictionary or not _nonempty_string(t.get("title")) or not _nonempty_string(t.get("pac_reference")) or not _in_range(t.get("root"), 24, 96):
			return false
		if not t.get("scale") is Array or t.scale.is_empty() or not t.get("pattern") is Array or t.pattern.is_empty():
			return false
		for offset in t.scale:
			if not _in_range(offset, 0, 24):
				return false
		for degree in t.pattern:
			if not _in_range(degree, 0, t.scale.size() - 1):
				return false
	for id in c.areas:
		if not _nonempty_string(id) or not _nonempty_string(c.areas[id]) or not c.tracks.has(c.areas[id]):
			return false
	for id in REQUIRED_SFX:
		if not c.sfx.has(id) or c.events.get(id) != id:
			return false
	for id in c.sfx:
		var cue: Variant = c.sfx[id]
		if not _nonempty_string(id) or not cue is Dictionary or not cue.get("notes") is Array or cue.notes.is_empty():
			return false
		for note in cue.notes:
			if not _in_range(note, 24, 108):
				return false
		if not _in_range(cue.get("duration_ms"),20,3000) or not _in_range(cue.get("cooldown_ms"),0,10000) or not _in_range(cue.get("max_instances"),1,16) or not _in_range(cue.get("priority"),0,3):
			return false
	for event in c.events:
		if not _nonempty_string(event) or not _nonempty_string(c.events[event]) or not c.sfx.has(c.events[event]):
			return false
	for event in ALIASES:
		if c.events.get(event) != ALIASES[event]:
			return false
	for id in c.pac_sounds:
		if not c.sfx.has(id) or not _nonempty_string(c.pac_sounds[id]):
			return false
	return true

static func town_track(stage: int) -> String:
	if stage >= 20:
		return "town_late"
	if stage >= 10:
		return "town_mid"
	return "town_early"

static func area_track(c: Dictionary, area_id: String, stage: int) -> String:
	var track: String = str(c.get("areas", {}).get(area_id, ""))
	return track if c.get("tracks", {}).has(track) else town_track(stage)

static func resolve_track(c: Dictionary, ctx: Dictionary) -> String:
	var stage: int = maxi(1, int(ctx.get("stage", 1)))
	var rank: int = int(ctx.get("rank", 0))
	match str(ctx.get("screen", "PICK")):
		"MAIN_MENU": return "menu"
		"AFTER_GAME":
			if rank == 1:
				return "victory"
			if rank >= 2 and rank <= 4:
				return "after_game"
			return "defeat"
		"TOWN": return town_track(stage)
		"CAROUSEL": return "carousel"
		"FIGHT":
			if bool(ctx.get("pve", false)):
				for boss in c.get("boss_stages", []):
					if int(boss) == stage:
						return "boss"
				return "pve"
			if stage >= 10:
				return "battle"
	return area_track(c, str(ctx.get("area", "")), stage)

static func sfx_for(c: Dictionary, event: String) -> String:
	var id: String = str(c.get("events", {}).get(event, ""))
	return id if c.get("sfx", {}).has(id) else ""

static func track_title(c: Dictionary, track: String) -> String:
	return str(c.get("tracks", {}).get(track, {}).get("title", ""))

static func gain_db(gain: float) -> float:
	return -80.0 if gain <= 0.001 else linear_to_db(gain)

static func _normalize(v: Variant) -> Variant:
	if v is Dictionary:
		var out: Dictionary = {}
		for key in v:
			out[key] = _normalize(v[key])
		return out
	if v is Array:
		var out: Array = []
		for entry in v:
			out.append(_normalize(entry))
		return out
	if v is float and is_int(v) and absf(v) <= 9007199254740991.0:
		return int(v)
	return v

static func serialize(value: Dictionary) -> String:
	return JSON.stringify(_normalize(value), "", true, true)

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport / OVERLAY.size
	return Rect2(rect.position * factor, rect.size * factor)

static func _check(rects: Array, bounds: Rect2, viewport: Vector2) -> int:
	var failures: int = 0
	for i in range(rects.size()):
		var r: Rect2 = scaled(rects[i], viewport)
		if not scaled(bounds, viewport).grow(0.001).encloses(r):
			failures += 1
		for j in range(i + 1, rects.size()):
			if r.intersects(scaled(rects[j], viewport)):
				failures += 1
	return failures

static func overlap_count(viewport: Vector2 = Vector2(1920, 1080)) -> int:
	var failures: int = _check([BADGE, CARD], OVERLAY, viewport)
	failures += _check([BADGE_TITLE, BADGE_SUBTITLE], Rect2(Vector2.ZERO, BADGE.size), viewport)
	failures += _check([TITLE, SUBTITLE, INFO, MUTE, SKIP, CLOSE], Rect2(Vector2.ZERO, CARD.size), viewport)
	failures += _check([MENU_CARD, OfflineMenuLayout.CARD, LocalSaveLayout.MENU_SAVE_BUTTON], OVERLAY, viewport)
	failures += _check([PAUSE_CARD, PauseMenuLayout.CARD], OVERLAY, viewport)
	# D5 Summary intentionally shares the badge's space, but is mutually exclusive.
	failures += _check([BADGE, LocalSaveLayout.SAVE_BUTTON, DpsMeterLayout.TOGGLE, OfflineMenuLayout.MENU_BUTTON, PauseMenuLayout.PAUSE_BUTTON, HudLayout.STAGE, HudLayout.DEV], OVERLAY, viewport)
	return failures
