extends RefCounted
class_name BotEditorModel
var config: Dictionary = {}
var bot: Dictionary = {}
var active_step: int = 0
var selected_x: int = -1
var selected_y: int = -1
var library: Array = []
var include_custom: bool = true
var prefer_custom: bool = true
var disabled_ids: Array = []
var menu_open: bool = false
var dirty: bool = false
var status_message: String = ""
var storage_path: String = ""
var builtins: Array = []
var _host_ref: WeakRef
var _corrupt: bool = false
var _original_pool: Dictionary = {}
var _menu_changed: bool = false
var _menu_signature: String = ""

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = BotEditorData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	if p_host != null:
		_host_ref = weakref(p_host)
		if p_host.get("offline_menu") != null:
			_original_pool = p_host.offline_menu.bots_data.duplicate(true)
	storage_path = str(config.get("storage_path","user://bot_editor/custom_bots.json"))
	builtins = BotEditorData.builtin_bots()
	load_library()
	new_bot()

func host() -> Object:
	return _host_ref.get_ref() if _host_ref != null else null

func _saved_index(id: String) -> int:
	for i in range(library.size()):
		if library[i].id == id:
			return i
	return -1

func fresh_id() -> String:
	var number: int = 1
	while _saved_index("custom_%d" % number) >= 0:
		number += 1
	return "custom_%d" % number

func _draft(value: Dictionary) -> void:
	bot = value.duplicate(true)
	active_step = 0
	selected_x = -1
	selected_y = -1
	dirty = false

func _changed(message: String = "") -> bool:
	dirty = true
	status_message = message
	return true

func _fail(message: String) -> bool:
	status_message = message
	return false

func new_bot() -> bool:
	_draft(BotEditorData.new_bot(fresh_id(),config))
	status_message = "New draft."
	return true

func set_metadata(key: String, value: Variant) -> bool:
	match key:
		"name","author":
			if not BotEditorData.valid_text(value):
				return _fail("Enter 1–32 characters.")
		"avatar":
			if not value is String or not BotEditorData.catalog().species.has(value):
				return _fail("Unknown avatar.")
		"elo":
			if not BotEditorData.is_int(value,500,1600):
				return _fail("Elo must be 500–1600.")
			value = int(value)
		_:
			return _fail("Unknown metadata.")
	if bot.get(key) != value:
		bot[key] = value
		return _changed()
	return true

func current_board() -> Array:
	return bot.steps[active_step].board

func switch_step(index: int) -> bool:
	if index < 0 or index >= bot.steps.size():
		return false
	active_step = index
	selected_x = -1
	selected_y = -1
	return true

func _first_round() -> void:
	bot.steps[0].roundsRequired = 1

func add_step() -> bool:
	if bot.steps.size() >= 31:
		return _fail("Maximum 31 steps.")
	bot.steps.insert(active_step + 1,{"roundsRequired":1,"board":[]})
	switch_step(active_step + 1)
	return _changed("Added step.")

func duplicate_step() -> bool:
	if bot.steps.size() >= 31:
		return _fail("Maximum 31 steps.")
	var copy: Dictionary = bot.steps[active_step].duplicate(true)
	bot.steps.insert(active_step + 1,copy)
	switch_step(active_step + 1)
	return _changed("Duplicated step.")

func delete_step() -> bool:
	if bot.steps.size() <= 1:
		return _fail("Keep at least one step.")
	bot.steps.remove_at(active_step)
	_first_round()
	switch_step(mini(active_step,bot.steps.size()-1))
	return _changed("Deleted step.")

func move_step(delta: int) -> bool:
	var target: int = active_step + delta
	if delta == 0 or target < 0 or target >= bot.steps.size():
		return false
	var step: Dictionary = bot.steps.pop_at(active_step)
	bot.steps.insert(target,step)
	_first_round()
	switch_step(target)
	return _changed("Moved step.")

func set_rounds(value: Variant) -> bool:
	if not BotEditorData.is_int(value,1,1 if active_step == 0 else 30):
		return _fail("First step is 1 round; later steps are 1–30.")
	if int(bot.steps[active_step].roundsRequired) != int(value):
		bot.steps[active_step].roundsRequired = int(value)
		return _changed()
	return true

func _in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < 8 and y >= 0 and y < 4

func unit_at(x: int, y: int) -> Dictionary:
	for u in current_board():
		if int(u.x) == x and int(u.y) == y:
			return u
	return {}

func selected_unit() -> Dictionary:
	return unit_at(selected_x,selected_y)

func select_cell(x: int, y: int) -> bool:
	if not _in_bounds(x,y):
		return false
	selected_x = x
	selected_y = y
	return true

func team_count() -> int:
	var count: int = 0
	for u in current_board():
		if int(u.y) > 0:
			count += 1
	return count

func active_synergies() -> Array:
	return BotEditorData.synergies(current_board())

func place_unit(species: String, x: int, y: int, stars: int = 1) -> bool:
	if not _in_bounds(x,y) or not unit_at(x,y).is_empty():
		return _fail("Choose an empty board cell.")
	if stars < 1 or stars > BotEditorData.max_stars(species):
		return _fail("Invalid species or stars.")
	if y > 0 and team_count() >= 9:
		return _fail("Active team is full (9).")
	current_board().append({"name":species,"stars":stars,"x":x,"y":y,"items":[]})
	select_cell(x,y)
	return _changed()

func move_unit(x: int, y: int, to_x: int, to_y: int) -> bool:
	var unit: Dictionary = unit_at(x,y)
	if unit.is_empty() or not _in_bounds(to_x,to_y):
		return false
	if x == to_x and y == to_y:
		return select_cell(x,y)
	var other: Dictionary = unit_at(to_x,to_y)
	if other.is_empty() and y == 0 and to_y > 0 and team_count() >= 9:
		return _fail("Active team is full (9).")
	if not other.is_empty():
		other.x = x
		other.y = y
	unit.x = to_x
	unit.y = to_y
	select_cell(to_x,to_y)
	return _changed()

func remove_unit(x: int, y: int) -> bool:
	var unit: Dictionary = unit_at(x,y)
	if unit.is_empty():
		return false
	current_board().erase(unit)
	if x == selected_x and y == selected_y:
		selected_x = -1
		selected_y = -1
	return _changed()

func set_stars(stars: int) -> bool:
	var u: Dictionary = selected_unit()
	if u.is_empty() or stars < 1 or stars > BotEditorData.max_stars(str(u.name)):
		return _fail("That star level is unavailable.")
	if int(u.stars) != stars:
		u.stars = stars
		return _changed()
	return true

func equip_item(item: String) -> bool:
	var u: Dictionary = selected_unit()
	if u.is_empty() or not item in BotEditorData.catalog().item_ids or u.items.size() >= 3 or item in u.items:
		return _fail("Select a unit with a free item slot; duplicates are not allowed.")
	u.items.append(item)
	return _changed()

func remove_item(index: int) -> bool:
	var u: Dictionary = selected_unit()
	if u.is_empty() or index < 0 or index >= u.items.size():
		return false
	u.items.remove_at(index)
	return _changed()

func validate_current() -> Array:
	return BotEditorData.validate_bot(bot)

func _read_library() -> Dictionary:
	var result: Dictionary = {"bots":[],"include_custom":true,"prefer_custom":true,"disabled_ids":[],"ok":false,"exists":false}
	if not BotEditorData.valid_user_path(storage_path) or not FileAccess.file_exists(storage_path):
		return result
	result.exists = true
	var f: FileAccess = FileAccess.open(storage_path,FileAccess.READ)
	if f == null or f.get_length() > BotEditorData.MAX_JSON:
		return result
	var raw: Variant = BotEditorData.parse_json(f.get_as_text())
	f.close()
	if not raw is Dictionary or raw.get("format") != BotEditorData.LIBRARY_FORMAT or not BotEditorData.is_int(raw.get("version"),1,1) or not raw.get("bots") is Array:
		return result
	var good: bool = true
	var ids: Dictionary = {}
	for entry in raw.bots:
		if not BotEditorData.validate_bot(entry).is_empty() or ids.has(entry.id) or result.bots.size() >= 50:
			good = false
			continue
		ids[entry.id] = true
		result.bots.append(BotEditorData.normalize(entry))
	for key in ["include_custom","prefer_custom"]:
		if raw.get(key) is bool:
			result[key] = raw[key]
		else:
			good = false
	if raw.get("disabled_ids") is Array:
		for id in raw.disabled_ids:
			if not id is String or not ids.has(id) or id in result.disabled_ids:
				good = false
			else:
				result.disabled_ids.append(id)
	else:
		good = false
	result.ok = good
	return result

func load_library() -> bool:
	var data: Dictionary = _read_library()
	library = data.bots
	include_custom = bool(data.include_custom)
	prefer_custom = bool(data.prefer_custom)
	disabled_ids = data.disabled_ids
	_corrupt = bool(data.exists) and not bool(data.ok)
	if _corrupt:
		status_message = "Some library data could not be read; valid bots were kept."
	sync_menu(true)
	return bool(data.ok)

func _commit(next: Array, inc: bool, prefer: bool, disabled: Array) -> bool:
	if not BotEditorData.valid_user_path(storage_path):
		return _fail("Invalid local storage path.")
	# Preserve the exact bytes of a corrupt source before replacing it.
	var disk: Dictionary = _read_library()
	if (_corrupt or (bool(disk.exists) and not bool(disk.ok))) and FileAccess.file_exists(storage_path):
		var src: String = ProjectSettings.globalize_path(storage_path)
		if DirAccess.copy_absolute(src,src + ".corrupt") != OK:
			return _fail("Could not back up the damaged library.")
	var wire: Dictionary = {"format":BotEditorData.LIBRARY_FORMAT,"version":1,"bots":next,"include_custom":inc,"prefer_custom":prefer,"disabled_ids":disabled}
	if not BotEditorData.write_json(storage_path,wire):
		return _fail("Could not write the local library.")
	library = next
	include_custom = inc
	prefer_custom = prefer
	disabled_ids = disabled
	_corrupt = false
	sync_menu(true)
	return true

func _validated() -> bool:
	var errors: Array = validate_current()
	return true if errors.is_empty() else _fail(str(errors[0]))

func save_bot() -> bool:
	if not _validated():
		return false
	if _saved_index(str(bot.id)) >= 0:
		return _fail("Id already saved. Use Overwrite or Save as Copy.")
	if library.size() >= 50:
		return _fail("Library is full (50 bots).")
	var next: Array = library.duplicate(true)
	next.append(BotEditorData.normalize(bot))
	if not _commit(next,include_custom,prefer_custom,disabled_ids.duplicate()):
		return false
	bot = BotEditorData.normalize(bot)
	dirty = false
	status_message = "Saved bot."
	return true

func overwrite_bot(id: String = "") -> bool:
	if not _validated():
		return false
	var target: String = str(bot.id) if id.is_empty() else id
	var index: int = _saved_index(target)
	if index < 0:
		return _fail("Choose a saved bot to overwrite.")
	var value: Dictionary = BotEditorData.normalize(bot)
	value.id = target
	var next: Array = library.duplicate(true)
	next[index] = value
	if not _commit(next,include_custom,prefer_custom,disabled_ids.duplicate()):
		return false
	bot = value.duplicate(true)
	dirty = false
	status_message = "Overwritten."
	return true

func save_copy() -> bool:
	if not _validated():
		return false
	if library.size() >= 50:
		return _fail("Library is full (50 bots).")
	var copy: Dictionary = BotEditorData.normalize(bot)
	copy.id = fresh_id()
	copy.name = str(copy.name).left(25) + " (copy)"
	var next: Array = library.duplicate(true)
	next.append(copy)
	if not _commit(next,include_custom,prefer_custom,disabled_ids.duplicate()):
		return false
	bot = copy.duplicate(true)
	dirty = false
	status_message = "Saved a separate copy."
	return true

func load_bot(id: String) -> bool:
	var index: int = _saved_index(id)
	if index < 0:
		return false
	_draft(library[index])
	status_message = "Loaded bot."
	return true

func delete_bot(id: String) -> bool:
	var index: int = _saved_index(id)
	if index < 0:
		return false
	var next: Array = library.duplicate(true)
	next.remove_at(index)
	var disabled: Array = disabled_ids.duplicate()
	disabled.erase(id)
	if not _commit(next,include_custom,prefer_custom,disabled):
		return false
	if bot.id == id:
		dirty = true
	status_message = "Deleted saved bot."
	return true

func export_json() -> String:
	if not _validated():
		return ""
	return JSON.stringify({"format":BotEditorData.FORMAT,"version":1,"bot":BotEditorData.normalize(bot)},"\t")

func import_json(text: String) -> bool:
	var raw: Variant = BotEditorData.parse_json(text)
	if not raw is Dictionary:
		return _fail("Invalid bot JSON.")
	if raw.get("format") == BotEditorData.FORMAT or (raw.has("bot") and not raw.has("steps")):
		if raw.get("format") != BotEditorData.FORMAT or not BotEditorData.is_int(raw.get("version"),1,1) or not raw.get("bot") is Dictionary:
			return _fail("Unsupported bot format.")
		raw = raw.bot
	var copy: Dictionary = raw.duplicate(true)
	if not BotEditorData.custom_id_valid(copy.get("id")) or _saved_index(str(copy.get("id",""))) >= 0:
		copy.id = fresh_id()
	if not copy.has("author"):
		copy.author = "Local Player"
	if copy.get("steps") is Array:
		for step in copy.steps:
			if not step is Dictionary or not step.get("board") is Array:
				continue
			for u in step.board:
				if not u is Dictionary:
					continue
				if not u.has("name") and u.has("species"):
					u.name = u.species
				if not u.has("items"):
					u.items = []
	var errors: Array = BotEditorData.validate_bot(copy)
	if not errors.is_empty():
		return _fail(str(errors[0]))
	_draft(BotEditorData.normalize(copy))
	return _changed("Imported unsaved bot.")

func clone_builtin(id: String) -> bool:
	for entry in builtins:
		if entry.id != id:
			continue
		var copy: Dictionary = entry.duplicate(true)
		copy.id = fresh_id()
		copy.author = "Local Player"
		copy.elo = clampi(int(copy.elo),500,1600)
		var errors: Array = BotEditorData.validate_bot(copy)
		if not errors.is_empty():
			return _fail(str(errors[0]))
		_draft(BotEditorData.normalize(copy))
		return _changed("Cloned template.")
	return false

func set_include_custom(value: bool) -> bool:
	return true if value == include_custom else _commit(library.duplicate(true),value,prefer_custom,disabled_ids.duplicate())

func set_prefer_custom(value: bool) -> bool:
	return true if value == prefer_custom else _commit(library.duplicate(true),include_custom,value,disabled_ids.duplicate())

func set_bot_enabled(id: String, value: bool) -> bool:
	if _saved_index(id) < 0:
		return false
	var disabled: Array = disabled_ids.duplicate()
	if value:
		disabled.erase(id)
	elif id not in disabled:
		disabled.append(id)
	return true if disabled == disabled_ids else _commit(library.duplicate(true),include_custom,prefer_custom,disabled)

func lobby_bots() -> Array:
	var out: Array = []
	if include_custom:
		for entry in library:
			if entry.id not in disabled_ids:
				out.append(BotEditorData.to_lobby_bot(entry))
	return out

func _base_pool() -> Dictionary:
	if not _original_pool.is_empty():
		return _original_pool.duplicate(true)
	return BotsV2Data.load_bots()

func _builtins_only(base: Dictionary) -> Dictionary:
	var out: Dictionary = base.duplicate(true)
	var entries: Array = []
	for b in base.get("bots",[]):
		if not bool(b.get("custom",false)):
			entries.append(b.duplicate(true))
	out["bots"] = entries
	return out

func _menu_config() -> Dictionary:
	var game = host()
	return game.offline_menu.config if game != null and game.offline_menu != null else OfflineMenuData.load_config()

func _with_unique_names(custom: Array, base: Dictionary) -> void:
	var used: Dictionary = {}
	for entry in base.get("bots",[]):
		used[str(entry.name)] = true
	for entry in custom:
		var original: String = str(entry.name)
		var candidate: String = original
		var n: int = 2
		while used.has(candidate):
			candidate = "%s (%d)" % [original,n]
			n += 1
		entry.name = candidate
		used[candidate] = true

func select_lobby(base: Dictionary, difficulty: String, seed: int) -> Dictionary:
	var custom: Array = lobby_bots()
	if custom.is_empty():
		return {}
	var pool: Dictionary = _builtins_only(base)
	_with_unique_names(custom,pool)
	var selected: Array = []
	var menu_cfg: Dictionary = _menu_config()
	if prefer_custom:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed
		for i in range(custom.size()-1,0,-1):
			var j: int = rng.randi_range(0,i)
			var tmp: Dictionary = custom[i]
			custom[i] = custom[j]
			custom[j] = tmp
		for i in range(mini(7,custom.size())):
			selected.append(custom[i])
		var choices: Array = OfflineMenuData.select_bots(pool,menu_cfg,difficulty,seed,7)
		for i in range(mini(7-selected.size(),choices.size())):
			selected.append(choices[i])
	else:
		pool.bots.append_array(custom)
		selected = OfflineMenuData.select_bots(pool,menu_cfg,difficulty,seed,7)
	pool["format"] = BotsV2Data.FORMAT
	pool["version"] = 1
	pool["bots"] = selected
	return pool

func sync_menu(force: bool = false) -> void:
	var game = host()
	if game == null or game.offline_menu == null:
		return
	var menu = game.offline_menu
	var seed: int = OfflineMenuData.parse_seed(str(menu.seed_text),1)
	var signature: String = "%s:%d" % [str(menu.difficulty),seed]
	if not force and signature == _menu_signature:
		return
	_menu_signature = signature
	var selected: Dictionary = select_lobby(_base_pool(),str(menu.difficulty),seed)
	if selected.is_empty():
		if not _menu_changed:
			return
		menu.bots_data = _base_pool()
		_menu_changed = false
	else:
		menu.bots_data = selected
		_menu_changed = true
	menu.refresh_preview()
	if game.offline_menu_panel != null:
		game.offline_menu_panel.refresh()

func launch_bots(opts: Dictionary, chosen: Dictionary) -> Dictionary:
	var difficulty: String = str(opts.get("difficulty","normal"))
	var seed: int = int(opts.get("seed",1))
	var selected: Dictionary = select_lobby(_base_pool(),difficulty,seed)
	if not selected.is_empty():
		return selected
	for entry in chosen.get("bots",[]):
		if bool(entry.get("custom",false)):
			var base: Dictionary = _base_pool()
			base.bots = OfflineMenuData.select_bots(base,_menu_config(),difficulty,seed,7)
			return base
	return chosen

func apply_initial_lobby() -> void:
	var game = host()
	if game == null or not game.lobby is BotsV2LobbyModel:
		return
	var seed: int = int(game.lobby.rng.seed)
	var difficulty: String = str(game.offline_menu.difficulty) if game.offline_menu != null else "normal"
	var selected: Dictionary = select_lobby(_base_pool(),difficulty,seed)
	if not selected.is_empty() and selected.bots.size() == 7:
		game.lobby.bots_data = selected
		game.lobby.reset(seed)
		game._refresh_hud()
