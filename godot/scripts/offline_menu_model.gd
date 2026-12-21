extends RefCounted
class_name OfflineMenuModel

var config: Dictionary = {}
var bots_data: Dictionary = {}
var evo_config: Dictionary = {}
var difficulty: String = "normal"
var seed_text: String = "1"
var resolved_seed: int = 1
var enemy_synergies: bool = true
var dps_auto_open: bool = true
var phase_timers: bool = true
var has_active_run: bool = false
var menu_open: bool = true
var active_view: int = OfflineMenuData.VIEW_MAIN
var preview_bots: Array[Dictionary] = []
var status_message: String = ""

func _init(p_config: Dictionary = {}, p_bots_data: Dictionary = {}, p_evo_config: Dictionary = {}) -> void:
	config = OfflineMenuData.load_config() if p_config.is_empty() else p_config
	bots_data = p_bots_data
	evo_config = p_evo_config
	apply_defaults()

func apply_defaults() -> void:
	difficulty = str(config.get("default_difficulty", "normal"))
	var defaults: Dictionary = config.get("defaults", {})
	enemy_synergies = bool(defaults.get("enemy_synergies", true))
	dps_auto_open = bool(defaults.get("dps_auto_open", true))
	phase_timers = bool(defaults.get("phase_timers", true))
	# Settings concern preferences, not the current seed or run lifecycle.
	refresh_preview()

func set_difficulty(diff_id: String) -> void:
	if OfflineMenuData.difficulty_info(config, diff_id).is_empty():
		return
	difficulty = diff_id
	refresh_preview()

func set_seed_text(raw: String) -> void:
	seed_text = raw
	refresh_preview()

func randomize_seed(rng_seed_val: int = 0) -> int:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if rng_seed_val == 0:
		rng.randomize()
	else:
		rng.seed = rng_seed_val
	var generated: int = rng.randi_range(1, OfflineMenuData.MAX_SEED)
	set_seed_text("%d" % generated)
	return resolved_seed

func refresh_preview() -> void:
	resolved_seed = OfflineMenuData.parse_seed(seed_text, 1)
	preview_bots = OfflineMenuData.select_bots(bots_data, config, difficulty, resolved_seed, int(config.get("bot_count", 7)))

func filtered_bots_data() -> Dictionary:
	var filtered: Dictionary = bots_data.duplicate(true)
	filtered["bots"] = preview_bots.duplicate(true)
	return filtered

func build_launch_options() -> Dictionary:
	refresh_preview()
	return {
		"difficulty": difficulty, "seed": resolved_seed, "bots_data": filtered_bots_data(),
		"enemy_synergies": enemy_synergies, "dps_auto_open": dps_auto_open, "phase_timers": phase_timers
	}

func _settings_path(path: String) -> String:
	return str(config.get("settings_path", "user://offline_menu_settings.json")) if path.is_empty() else path

func save_settings(path: String = "") -> bool:
	var file: FileAccess = FileAccess.open(_settings_path(path), FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({
		"difficulty": difficulty,
		"enemy_synergies": enemy_synergies,
		"dps_auto_open": dps_auto_open,
		"phase_timers": phase_timers
	}, "\t"))
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	return ok

func load_settings(path: String = "") -> bool:
	var filename: String = _settings_path(path)
	var file: FileAccess = FileAccess.open(filename, FileAccess.READ)
	if file == null:
		return false
	var contents: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	if parser.parse(contents) != OK or not parser.data is Dictionary:
		return false
	var settings: Dictionary = parser.data
	var chosen: Variant = settings.get("difficulty", settings.get("default_difficulty"))
	if not chosen is String or OfflineMenuData.difficulty_info(config, str(chosen)).is_empty():
		return false
	for key in OfflineMenuData.PREF_KEYS:
		if not settings.get(key) is bool:
			return false
	# Apply only after validating the entire record; invalid files leave the
	# current defaults/preferences unchanged.
	difficulty = str(chosen)
	enemy_synergies = bool(settings.enemy_synergies)
	dps_auto_open = bool(settings.dps_auto_open)
	phase_timers = bool(settings.phase_timers)
	refresh_preview()
	return true

func snapshot() -> Dictionary:
	var ids: Array[String] = []
	for bot in preview_bots:
		ids.append(str(bot.get("id", "")))
	return {
		"difficulty": difficulty, "seed_text": seed_text, "resolved_seed": resolved_seed,
		"enemy_synergies": enemy_synergies, "dps_auto_open": dps_auto_open, "phase_timers": phase_timers,
		"has_active_run": has_active_run, "menu_open": menu_open, "active_view": active_view,
		"preview_bots": preview_bots.duplicate(true), "bot_ids": ids,
		"status_message": status_message
	}
