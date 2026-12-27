extends RefCounted
class_name PauseMenuModel
var config: Dictionary = {}
var settings_path: String = "user://pause_menu_settings.json"
var menu_open: bool = false
var active_tab: int = PauseMenuData.TAB_PAUSE
var capturing_action: String = ""
var master_volume: int = 80
var music_volume: int = 30
var sfx_volume: int = 30
var muted: bool = false
var enemy_synergies: bool = true
var phase_timers: bool = true
var hotkeys: Dictionary = {}
var status_message: String = ""

func _init(p_config: Dictionary = {}) -> void:
	config = PauseMenuData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	settings_path = str(config.get("settings_path", settings_path))
	reset_defaults()

func snapshot() -> Dictionary:
	return {
		"version": PauseMenuData.SETTINGS_VERSION,
		"master": master_volume, "music": music_volume, "sfx": sfx_volume,
		"muted": muted, "enemy_synergies": enemy_synergies, "phase_timers": phase_timers,
		"hotkeys": hotkeys.duplicate(true)
	}

func set_open(is_open: bool) -> void:
	menu_open = is_open
	if not is_open:
		cancel_capture()

func toggle_open() -> bool:
	set_open(not menu_open)
	return menu_open

func set_tab(tab_idx: int) -> void:
	active_tab = clampi(tab_idx, PauseMenuData.TAB_PAUSE, PauseMenuData.TAB_HOTKEYS)
	if active_tab != PauseMenuData.TAB_HOTKEYS:
		cancel_capture()

func min_db() -> int:
	var audio: Dictionary = config.get("audio", {})
	return int(audio.get("min_db", -60))

func set_volume(channel: String, percent: int) -> int:
	var value: int = clampi(percent, 0, 100)
	match channel.to_lower():
		"master": master_volume = value
		"music": music_volume = value
		"sfx": sfx_volume = value
		_: return 0
	apply_audio()
	return value

func set_muted(is_muted: bool) -> void:
	muted = is_muted
	apply_audio()

func _volume(channel: String) -> int:
	match channel.to_lower():
		"master": return master_volume
		"music": return music_volume
		"sfx": return sfx_volume
	return 0

func effective_db(channel: String) -> int:
	return PauseMenuData.percent_to_db(_volume(channel), muted, min_db())

func apply_audio() -> void:
	for bus in ["Master", "Music", "SFX"]:
		var idx: int = AudioServer.get_bus_index(bus)
		if idx < 0:
			AudioServer.add_bus()
			idx = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus)
			AudioServer.set_bus_send(idx, "Master")
		elif bus != "Master":
			AudioServer.set_bus_send(idx, "Master")
		AudioServer.set_bus_volume_db(idx, float(effective_db(bus)))
		AudioServer.set_bus_mute(idx, muted or _volume(bus) == 0)

func begin_capture(action_id: String) -> bool:
	if not hotkeys.has(action_id):
		return false
	capturing_action = action_id
	status_message = "Press a key for %s." % action_label(action_id)
	return true

func cancel_capture() -> void:
	if not capturing_action.is_empty():
		status_message = ""
	capturing_action = ""

func action_label(action_id: String) -> String:
	for entry in config.get("hotkeys", []):
		if str(entry.id) == action_id:
			return str(entry.label)
	return action_id

func rebind_key(action_id: String, key_label: String) -> Dictionary:
	var result: Dictionary = PauseMenuData.validate_rebind(action_id, key_label, hotkeys, config)
	if bool(result.ok):
		hotkeys[action_id] = str(result.key)
		capturing_action = ""
		status_message = "%s: %s" % [action_label(action_id), str(result.key)]
	else:
		status_message = str(result.reason)
		if not str(result.conflict_with).is_empty():
			status_message += ": " + action_label(str(result.conflict_with))
	return result

func action_for_keycode(keycode: int) -> String:
	var key: String = PauseMenuData.key_code_to_label(keycode)
	if not key.is_empty():
		for action in hotkeys:
			if str(hotkeys[action]) == key:
				return str(action)
	return ""

func _apply_settings(settings: Dictionary) -> void:
	master_volume = int(settings.master)
	music_volume = int(settings.music)
	sfx_volume = int(settings.sfx)
	muted = bool(settings.muted)
	enemy_synergies = bool(settings.enemy_synergies)
	phase_timers = bool(settings.phase_timers)
	hotkeys = settings.hotkeys.duplicate(true)
	capturing_action = ""
	apply_audio()

func reset_defaults() -> void:
	_apply_settings(PauseMenuData.default_settings(config))
	status_message = "Defaults restored."

func load_settings(path: String = "") -> bool:
	var target: String = settings_path if path.is_empty() else path
	if not FileAccess.file_exists(target):
		return false
	var settings: Dictionary = PauseMenuData.parse_settings(FileAccess.get_file_as_string(target), config)
	if settings.is_empty():
		return false
	_apply_settings(settings)
	status_message = "Settings loaded."
	return true

func save_settings(path: String = "") -> bool:
	var target: String = settings_path if path.is_empty() else path
	var file: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if file == null:
		status_message = "Could not save settings; changes remain active."
		return false
	file.store_string(PauseMenuData.serialize_settings(snapshot()))
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	status_message = "Settings saved." if ok else "Could not save settings; changes remain active."
	return ok
