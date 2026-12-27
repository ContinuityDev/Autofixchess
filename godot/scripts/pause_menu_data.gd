extends RefCounted
class_name PauseMenuData

const CONFIG_PATH: String = "res://data/pause_menu/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const TAB_PAUSE: int = 0
const TAB_AUDIO: int = 1
const TAB_HOTKEYS: int = 2
const SETTINGS_VERSION: int = 1
const SPECIAL_KEYS: Dictionary = {
	"Escape": KEY_ESCAPE, "Space": KEY_SPACE, "Tab": KEY_TAB,
	"Backspace": KEY_BACKSPACE, "Delete": KEY_DELETE, "Enter": KEY_ENTER,
	"KP Enter": KEY_KP_ENTER, "Print": KEY_PRINT, "SysReq": KEY_SYSREQ,
	"Up": KEY_UP, "Down": KEY_DOWN, "Left": KEY_LEFT, "Right": KEY_RIGHT,
	"F1": KEY_F1, "F2": KEY_F2, "F3": KEY_F3, "F4": KEY_F4,
	"F5": KEY_F5, "F6": KEY_F6, "F7": KEY_F7, "F8": KEY_F8,
	"F9": KEY_F9, "F10": KEY_F10, "F11": KEY_F11, "F12": KEY_F12
}
const RESERVED: Array[String] = ["Enter", "KP Enter", "Print", "SysReq"]
const CHANNELS: Array[String] = ["master", "music", "sfx"]
const TAB_IDS: Array[String] = ["pause", "audio", "hotkeys"]
const ACTION_IDS: Array[String] = ["toggle_pause", "reroll_shop", "buy_xp", "lock_shop", "toggle_dps", "start_fight"]

static func load_config(path: String = CONFIG_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	if not validate(parser.data):
		return {}
	return parser.data

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _valid_version(value: Variant) -> bool:
	return _number(value) and float(value) == float(SETTINGS_VERSION)

static func validate(config: Variant) -> bool:
	if not config is Dictionary or not _valid_version(config.get("version")):
		return false
	for key in ["title", "subtitle", "background_path", "settings_path"]:
		if not config.get(key) is String or str(config[key]).strip_edges().is_empty():
			return false
	var bg: String = config.background_path
	if not bg.begins_with("res://assets/backgrounds/") or bg.contains("..") or bg.to_lower().contains("town") or not ResourceLoader.exists(bg, "Texture2D"):
		return false
	if not config.get("tabs") is Array or config.tabs.size() != TAB_IDS.size():
		return false
	for i in range(TAB_IDS.size()):
		var entry: Variant = config.tabs[i]
		if not entry is Dictionary or entry.get("id") != TAB_IDS[i] or not entry.get("label") is String:
			return false
	var audio: Variant = config.get("audio")
	if not audio is Dictionary:
		return false
	for key in ["master", "music", "sfx", "min", "max", "step", "min_db"]:
		if not _number(audio.get(key)):
			return false
	if float(audio.min) != 0.0 or float(audio.max) != 100.0 or float(audio.step) != 5.0 or float(audio.min_db) != -60.0:
		return false
	for channel in CHANNELS:
		if float(audio[channel]) < 0.0 or float(audio[channel]) > 100.0:
			return false
	if not audio.get("muted") is bool:
		return false
	var gameplay: Variant = config.get("gameplay")
	if not gameplay is Dictionary or not gameplay.get("enemy_synergies") is bool or not gameplay.get("phase_timers") is bool:
		return false
	if not config.get("hotkeys") is Array or config.hotkeys.size() != ACTION_IDS.size():
		return false
	var seen: Dictionary = {}
	for entry in config.hotkeys:
		if not entry is Dictionary or not entry.get("id") is String or not entry.get("label") is String or not entry.get("default") is String:
			return false
		var action: String = entry.id
		if not ACTION_IDS.has(action) or seen.has(action) or is_reserved_key(entry.default, config):
			return false
		seen[action] = normalize_key_label(entry.default)
	if not find_conflicts(seen).is_empty():
		return false
	var reserved: Variant = config.get("reserved_keys")
	if not reserved is Array or reserved.size() != RESERVED.size():
		return false
	for key in RESERVED:
		if not reserved.has(key):
			return false
	var actions: Variant = config.get("actions")
	if not actions is Dictionary:
		return false
	for key in ["resume", "restart", "main_menu", "save", "reset", "pause_btn"]:
		if not actions.get(key) is String or str(actions[key]).strip_edges().is_empty():
			return false
	return true

static func normalize_key_label(label: String) -> String:
	var trimmed: String = label.strip_edges()
	if trimmed.length() == 1:
		var c: int = trimmed.unicode_at(0)
		if c >= 97 and c <= 122:
			c -= 32
		if (c >= KEY_A and c <= KEY_Z) or (c >= KEY_0 and c <= KEY_9):
			return String.chr(c)
	if trimmed.to_lower() == "esc":
		return "Escape"
	for key in SPECIAL_KEYS:
		if trimmed.nocasecmp_to(str(key)) == 0:
			return str(key)
	return ""

static func key_label_to_code(label: String) -> int:
	var normalized: String = normalize_key_label(label)
	if normalized.length() == 1:
		return normalized.unicode_at(0)
	return int(SPECIAL_KEYS.get(normalized, KEY_NONE))

static func key_code_to_label(keycode: int) -> String:
	if (keycode >= KEY_A and keycode <= KEY_Z) or (keycode >= KEY_0 and keycode <= KEY_9):
		return String.chr(keycode)
	for key in SPECIAL_KEYS:
		if int(SPECIAL_KEYS[key]) == keycode:
			return str(key)
	return ""

static func is_reserved_key(label: String, cfg: Dictionary) -> bool:
	var normalized: String = normalize_key_label(label)
	if normalized.is_empty() or RESERVED.has(normalized):
		return true
	var extra: Variant = cfg.get("reserved_keys", [])
	if extra is Array:
		for key in extra:
			if normalized == normalize_key_label(str(key)):
				return true
	return false

static func percent_to_db(percent: int, muted: bool = false, min_db: int = -60) -> int:
	var p: int = clampi(percent, 0, 100)
	if muted or p == 0:
		return min_db
	if p == 100:
		return 0
	return clampi(roundi(20.0 * log(p / 100.0) / log(10.0)), min_db, 0)

static func default_hotkeys(cfg: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for entry in cfg.get("hotkeys", []):
		out[str(entry.id)] = normalize_key_label(str(entry.default))
	return out

static func find_conflicts(hotkeys: Dictionary) -> Array[String]:
	var conflicts: Array[String] = []
	var actions: Array = hotkeys.keys()
	for i in range(actions.size()):
		var a: String = str(actions[i])
		var key: String = normalize_key_label(str(hotkeys[a]))
		if key.is_empty():
			continue
		for j in range(i + 1, actions.size()):
			var b: String = str(actions[j])
			if key == normalize_key_label(str(hotkeys[b])):
				if not conflicts.has(a):
					conflicts.append(a)
				if not conflicts.has(b):
					conflicts.append(b)
	return conflicts

static func validate_rebind(action_id: String, key_label: String, hotkeys: Dictionary, cfg: Dictionary) -> Dictionary:
	var normalized: String = normalize_key_label(key_label)
	var result: Dictionary = {"ok": false, "reason": "", "conflict_with": "", "key": normalized}
	if normalized.is_empty():
		result.reason = "Unsupported key"
	elif is_reserved_key(normalized, cfg):
		result.reason = "Reserved key"
	elif not default_hotkeys(cfg).has(action_id):
		result.reason = "Unknown action"
	else:
		for other in hotkeys:
			if str(other) != action_id and normalize_key_label(str(hotkeys[other])) == normalized:
				result.reason = "Key already assigned"
				result.conflict_with = str(other)
				return result
		result.ok = true
	return result

static func default_settings(cfg: Dictionary) -> Dictionary:
	var audio: Dictionary = cfg.get("audio", {})
	var gameplay: Dictionary = cfg.get("gameplay", {})
	return {
		"version": SETTINGS_VERSION,
		"master": int(audio.get("master", 80)), "music": int(audio.get("music", 30)),
		"sfx": int(audio.get("sfx", 30)), "muted": bool(audio.get("muted", false)),
		"enemy_synergies": bool(gameplay.get("enemy_synergies", true)),
		"phase_timers": bool(gameplay.get("phase_timers", true)),
		"hotkeys": default_hotkeys(cfg)
	}

static func sanitize_settings(raw: Variant, cfg: Dictionary) -> Dictionary:
	var out: Dictionary = default_settings(cfg)
	if not raw is Dictionary:
		return out
	for channel in CHANNELS:
		if _number(raw.get(channel)):
			out[channel] = int(clampf(float(raw[channel]), 0.0, 100.0))
	for flag in ["muted", "enemy_synergies", "phase_timers"]:
		if raw.get(flag) is bool:
			out[flag] = raw[flag]
	var saved: Variant = raw.get("hotkeys")
	if saved is Dictionary:
		var keys: Dictionary = out.hotkeys.duplicate()
		for action in keys:
			var label: Variant = saved.get(action)
			if label is String and not is_reserved_key(label, cfg):
				keys[action] = normalize_key_label(label)
		if find_conflicts(keys).is_empty():
			out.hotkeys = keys
	return out

static func serialize_settings(settings: Dictionary) -> String:
	var payload: Dictionary = {
		"version": SETTINGS_VERSION,
		"master": int(settings.get("master", 80)), "music": int(settings.get("music", 30)),
		"sfx": int(settings.get("sfx", 30)), "muted": bool(settings.get("muted", false)),
		"enemy_synergies": bool(settings.get("enemy_synergies", true)),
		"phase_timers": bool(settings.get("phase_timers", true)),
		"hotkeys": settings.get("hotkeys", {})
	}
	return JSON.stringify(payload, "  ")

static func parse_settings(raw_json: String, cfg: Dictionary) -> Dictionary:
	var parser: JSON = JSON.new()
	if parser.parse(raw_json) != OK:
		return {}
	var raw: Variant = parser.data
	if not raw is Dictionary or not _valid_version(raw.get("version")):
		return {}
	return sanitize_settings(raw, cfg)
