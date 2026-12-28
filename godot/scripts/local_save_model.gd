extends RefCounted
class_name LocalSaveModel
var config: Dictionary = {}
var menu_open: bool = false
var read_only: bool = false
var status_message: String = ""
var autosave_count: int = 0
var last_trigger: String = ""
var restoring: bool = false
const SYSTEMS: Array[String] = ["area", "weather", "unique", "pve", "carousel", "additional_picks", "berries", "eggs", "evolutions", "emera", "dps_meter"]
const PROGRESS: Array[String] = ["current_opponent", "_result_recorded", "_legacy_life", "last_lazy_moves", "last_pve_summary", "_pve_round_active", "last_carousel_summary", "_carousel_finalized", "last_additional_summary", "_additional_pending", "last_weather_summary", "berry_selected", "last_berry_report", "last_egg_report", "last_evo_report", "unique_pending", "last_unique_summary", "_unique_area_seen", "_unique_area_picks_seen", "synergy_s4_last_nest", "item_rng", "emera_rng", "_after_game_hp_before"]
const FEATURES: Array[String] = ["directions8_on", "item_effects_on", "berries_on", "eggs_on", "evolutions_on", "roster_on", "synergy_tooltip_on", "unique_on", "synergy_s2_on", "synergy_s3_on", "synergy_s4_on", "bots_v2_on", "roster_wave3_on", "dps_meter_on", "lobby_enabled", "emera_enabled"]

const SHOP_FIELDS: Array[String] = ["pool", "rng", "regional_species", "regional_multiplier", "_species_by_tier"]
const LOBBY_FIELDS: Array[String] = ["rng", "stage", "self_level", "game_over", "pending_matchups", "current_opponent", "self_board", "_resolved", "_last_resolution", "sim_s2_enemy_synergies", "sim_emera_params"]
const AFTER_FIELDS: Array[String] = ["match_active", "match_finished", "seed", "difficulty", "final_stage", "human_placement", "rounds", "standings"]
const TIMER_FIELDS: Array[String] = ["stage", "phase", "remaining", "total", "timed_out", "fight_result", "_expired", "_bar_fraction"]
const SKIP: Array[String] = ["config", "synergy_config", "species_types", "shop", "evo_config", "_offer_shop_config", "atlas_open_flag", "dev_open_flag"]
var _host_ref: WeakRef

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config = LocalSaveData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	if p_host != null:
		_host_ref = weakref(p_host)

func set_open(value: bool) -> void:
	menu_open = value

func host() -> Object:
	return _host_ref.get_ref() if _host_ref != null else null

func can_load(game: Object = null) -> bool:
	if game == null:
		game = host()
	return is_instance_valid(game) and game.board != null and game.board.model != null and game.economy != null and game.shop != null and game.inventory != null and game.board.model.phase == BoardModel.PHASE_PICK and game.combat == null and not restoring

func can_save(game: Object = null) -> bool:
	if game == null:
		game = host()
	if not can_load(game) or game.player_life <= 0 or game._game_over_visible() or game._lobby_ended():
		return false
	if game.offline_menu_on and game.offline_menu != null and not game.offline_menu.has_active_run:
		return false
	return game.after_game == null or not game.after_game.match_finished

func _rng_state(rng: RandomNumberGenerator) -> Dictionary:
	return {"seed": LocalSaveData.int64_string(rng.seed), "state": LocalSaveData.int64_string(rng.state)}

func _copy(value: Variant) -> Variant:
	if value is RandomNumberGenerator:
		return _rng_state(value)
	if value is Dictionary or value is Array:
		return value.duplicate(true)
	if value is StringName:
		return str(value)
	return value

func _state(obj: Object, fields: Array[String] = []) -> Dictionary:
	var out: Dictionary = {}
	if obj == null:
		return out
	for p in obj.get_property_list():
		if (int(p.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		var key: String = str(p.name)
		if (not fields.is_empty() and not fields.has(key)) or SKIP.has(key):
			continue
		var value: Variant = obj.get(key)
		if value is Object and not value is RandomNumberGenerator:
			continue
		out[key] = _copy(value)
	return out

func _unit(unit: UnitData) -> Dictionary:
	var metadata: Dictionary = {}
	for key in unit.get_meta_list():
		metadata[str(key)] = _copy(unit.get_meta(key))
	return {
		"id": unit.id, "species": unit.id.split("#")[0], "name": unit.unit_name,
		"rarity": unit.rarity, "stars": unit.stars, "x": unit.position_x, "y": unit.position_y,
		"items": unit.items.duplicate(), "shiny": bool(unit.get_meta("shiny", false)), "metadata": metadata,
		"can_be_placed": unit.can_be_placed, "can_be_benched": unit.can_be_benched,
		"counts_for_team_size": unit.counts_for_team_size, "can_be_sold": unit.can_be_sold
	}

func _difficulty(game: Object) -> String:
	if not game.last_offline_launch.is_empty():
		return str(game.last_offline_launch.get("difficulty", "normal"))
	if game.after_game != null and game.after_game.match_active:
		return str(game.after_game.difficulty)
	if game.offline_menu != null:
		return str(game.offline_menu.difficulty)
	return "normal"

func _lobby(game: Object) -> Dictionary:
	var lobby: Object = game.lobby
	var out: Dictionary = {"enabled": lobby != null, "difficulty": _difficulty(game), "seed": "1", "players": [], "records": [], "bots_data": {}, "state": {}}
	if lobby == null:
		return out
	out.seed = LocalSaveData.int64_string(lobby.rng.seed)
	out.players = lobby.players.duplicate(true)
	out.bots_data = lobby.bots_data.duplicate(true)
	out.state = _state(lobby, LOBBY_FIELDS)
	for p in out.players:
		var wins: int = 0
		var losses: int = 0
		for record in p.history:
			wins += int(record.result == "WIN")
			losses += int(record.result == "LOSS")
		out.records.append({"id": str(p.id), "wins": wins, "losses": losses})
	return out

func _toggles(game: Object) -> Dictionary:
	var t: Dictionary = {"enemy_synergies": bool(game.synergy_s2_enemy_synergies), "phase_timers": true}
	if game.stage_timer != null:
		t.phase_timers = not game.stage_timer.pause_reasons().has("offline_timers_off")
	elif game.offline_menu != null:
		t.phase_timers = bool(game.offline_menu.phase_timers)
	if game.dps_meter_panel != null:
		t.dps_auto_open = not game.dps_meter_panel.user_closed
	elif game.offline_menu != null:
		t.dps_auto_open = bool(game.offline_menu.dps_auto_open)
	for key in FEATURES:
		t[key] = bool(game.get(key))
	return t

func _systems(game: Object) -> Dictionary:
	var states: Dictionary = {}
	for key in SYSTEMS:
		var obj: Object = game.get(key)
		if obj != null:
			states[key] = _state(obj)
	if game.after_game != null:
		states.after_game = _state(game.after_game, AFTER_FIELDS)
	if game.stage_timer != null:
		states.stage_timer = _state(game.stage_timer, TIMER_FIELDS)
	return states

func _progress(game: Object) -> Dictionary:
	var p: Dictionary = {}
	for key in PROGRESS:
		p[key] = _copy(game.get(key))
	p.launch = game.last_offline_launch.duplicate(true)
	p.launch.erase("bots_data")
	p.lobby_pve_rounds = game.lobby.config.get("pve_rounds", {}).duplicate(true) if game.lobby != null else {}
	return p

func capture(game: Object = null) -> Dictionary:
	if game == null:
		game = host()
	if game != null and game.get("side_mechanics_on") == true and game.get("side_mechanics") != null:
		game.get("side_mechanics").persist()
	if game != null and game.get("synergy_s5_on") == true and game.get("synergy_s5") != null:
		game.get("synergy_s5").persist()
	if game != null and game.get("alt_forms_on") == true and game.get("alt_forms") != null:
		game.get("alt_forms").persist()
	if not can_save(game):
		return {}
	var board: Array[Dictionary] = []
	var bench: Array[Dictionary] = []
	for u in game.board.model.units.values():
		var unit: UnitData = u
		if unit.position_y == 0:
			bench.append(_unit(unit))
		else:
			board.append(_unit(unit))
	var world: Dictionary = {
		"area": str(game.area.current_area_id) if game.area != null else "",
		"weather": str(game.weather.weather) if game.weather != null else "NEUTRAL",
		"weather_force": str(game.weather_force),
		"unique": {
			"enabled": bool(game.unique_on), "open": game.unique != null and game.unique.is_open(),
			"pending": game.unique_pending.duplicate(),
			"done_stages": game.unique.done_stages.duplicate() if game.unique != null else []
		}
	}
	return {
		"schema_version": LocalSaveData.SCHEMA_VERSION, "phase": BoardModel.PHASE_PICK,
		"economy": {"round": game.economy.round_number, "stage": game.lobby.stage if game.lobby != null else game.economy.round_number,
			"gold": game.board.model.gold, "xp": game.economy.xp, "level": game.board.model.level,
			"streak_type": game.economy.streak_type, "streak_value": game.economy.streak_value},
		"player": {"hp": game.player_life}, "board": board, "bench": bench,
		"inventory": game.inventory.items.duplicate(),
		"shop": {"offers": game.shop.slots.duplicate(), "locked": game.shop.locked, "state": _state(game.shop, SHOP_FIELDS)},
		"lobby": _lobby(game), "world": world, "toggles": _toggles(game),
		"systems": _systems(game), "progress": _progress(game)
	}

func _same_keys(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for key in a:
		if not b.has(key):
			return false
	return true

func _same_type(value: Variant, type_id: int) -> bool:
	match type_id:
		TYPE_INT: return LocalSaveData.is_int(value)
		TYPE_FLOAT: return LocalSaveData.is_number(value)
		TYPE_STRING_NAME: return value is String or value is StringName
		_: return typeof(value) == type_id

func _compatible(current: Variant, saved: Variant) -> bool:
	if current is RandomNumberGenerator:
		return LocalSaveData._rng_record(saved)
	if not _same_type(saved, typeof(current)):
		return false
	if current is Array and current.is_typed():
		for entry in saved:
			if not _same_type(entry, current.get_typed_builtin()):
				return false
	return true

func _state_compatible(obj: Object, incoming: Variant, fields: Array[String] = []) -> bool:
	if not incoming is Dictionary or not _same_keys(_state(obj, fields), incoming):
		return false
	for key in incoming:
		if not _compatible(obj.get(key), incoming[key]):
			return false
	return true

# Complete preflight, before any property of the target scene is written.
func _preflight(s: Dictionary, game: Object) -> bool:
	if game != null and game.get("side_mechanics_on") == true and game.get("side_mechanics") != null:
		if not game.get("side_mechanics").preflight(s):
			return false
	if game != null and game.get("synergy_s5_on") == true and game.get("synergy_s5") != null:
		if not game.get("synergy_s5").preflight(s):
			return false
	if game != null and game.get("alt_forms_on") == true and game.get("alt_forms") != null:
		if not game.get("alt_forms").preflight(s):
			return false
	if not LocalSaveData.validate_snapshot(s) or not can_load(game):
		return false
	var t: Dictionary = s.toggles
	for flag in FEATURES:
		if not t.has(flag) or bool(t[flag]) != bool(game.get(flag)):
			return false
	if bool(s.lobby.enabled) != (game.lobby != null) or not _same_keys(s.systems, _systems(game)):
		return false
	if not _state_compatible(game.shop, s.shop.state, SHOP_FIELDS):
		return false
	# A save cannot inject a species or a tier that the current roster lacks.
	for id in s.shop.state.pool:
		if not game.shop.pool.has(id):
			return false
	if s.shop.state.pool.size() != game.shop.pool.size():
		return false
	for tier in s.shop.state._species_by_tier:
		if not game.shop._species_by_tier.has(tier):
			return false
		for species in s.shop.state._species_by_tier[tier]:
			if game.shop.tier_of(species) != tier:
				return false
	var stats: Dictionary = CombatData.load_stats().duplicate(true)
	# Special forms are also present in the loaded synergy or evolution maps.
	for u in s.board + s.bench:
		var species: String = str(u.species)
		if not species.is_valid_identifier():
			return false
		if not stats.has(species) and not game.synergy_config.get("species_types", {}).has(species) and not ResourceLoader.exists("res://assets/pokemon/%s.png" % species):
			return false
	if game.lobby != null:
		if not _state_compatible(game.lobby, s.lobby.state, LOBBY_FIELDS) or bool(s.lobby.state.game_over) or int(s.lobby.state.stage) != int(s.economy.stage):
			return false
		if not game.lobby.config.get("pve_rounds", {}) is Dictionary:
			return false
	for key in s.systems:
		var fields: Array[String] = []
		if key == "after_game":
			fields = AFTER_FIELDS
		elif key == "stage_timer":
			fields = TIMER_FIELDS
		if not _state_compatible(game.get(key), s.systems[key], fields):
			return false
	if s.systems.has("stage_timer"):
		var timer: Dictionary = s.systems.stage_timer
		if timer.phase != "PICK" or int(timer.stage) < 1 or float(timer.remaining) < 0.0 or float(timer.total) < float(timer.remaining) or float(timer._bar_fraction) < 0.0 or float(timer._bar_fraction) > 1.0:
			return false
	if s.systems.has("after_game") and bool(s.systems.after_game.match_finished):
		return false
	if game.area != null:
		if str(s.systems.area.current_area_id) != str(s.world.area):
			return false
		if not str(s.world.area).is_empty() and game.area.area_by_id(str(s.world.area)).is_empty():
			return false
		for offer in s.systems.area.offers:
			if not offer.get("area_id") is String or game.area.area_by_id(offer.area_id).is_empty() or not LocalSaveData._matches(offer.get("symbols"), "as"):
				return false
		for id in s.systems.area.starter_options:
			if not game.synergy_config.get("species_types", {}).has(id) and not stats.has(id):
				return false
	if game.weather != null and s.world.weather != s.systems.weather.weather:
		return false
	if bool(s.world.unique.enabled) != bool(game.unique_on):
		return false
	if game.unique != null and (bool(s.world.unique.open) != bool(s.systems.unique.open) or s.world.unique.done_stages != s.systems.unique.done_stages):
		return false
	if game.unique != null:
		for id in s.systems.unique.offers + s.progress.unique_pending:
			if not UniqueData.has_species(game.unique_config, id):
				return false
	if game.pve != null:
		for id in s.systems.pve.choice_options + s.systems.pve.pending_grant + s.systems.pve.pending_proposition:
			if not ItemData.has_item(id):
				return false
	if game.carousel != null:
		var carousel_state: Dictionary = s.systems.carousel
		if carousel_state.phase not in ["idle", "active", "done"] or int(carousel_state.turn) < 0 or int(carousel_state.turn) > carousel_state.participants.size():
			return false
		for entry in carousel_state.items:
			if not entry.get("id") is String or not ItemData.has_item(entry.id) or not entry.get("owner") is String or not LocalSaveData.is_int(entry.get("index")):
				return false
		for participant in carousel_state.participants:
			if not participant.get("id") is String or not participant.get("name") is String or not participant.get("species") is String or not participant.get("is_self") is bool:
				return false
	if game.additional_picks != null:
		for offer in s.systems.additional_picks.offers:
			if not offer.get("species") is String or not game.shop.config.get("unit_tiers", {}).has(offer.species) or not offer.get("item") is String or not ItemData.has_item(offer.item) or not offer.get("tier") is String or not LocalSaveData.is_int(offer.get("cost")) or not LocalSaveData.is_int(offer.get("copies")):
				return false
	var unit_ids: Dictionary = {}
	for unit in s.board + s.bench:
		unit_ids[unit.id] = true
	if game.berries != null:
		var berry_state: Dictionary = s.systems.berries
		var available: Dictionary = game.berries.config.get("berries", {})
		if berry_state.tree_types.size() != 3 or berry_state.stages.size() != 3 or berry_state.pouch.size() > 6:
			return false
		for berry in berry_state.tree_types + berry_state.pouch:
			if not available.has(berry):
				return false
		for stage in berry_state.stages:
			if int(stage) < 0 or int(stage) > int(game.berries.config.trees.max_stage):
				return false
		for id in berry_state.held:
			if not unit_ids.has(id) or not available.has(berry_state.held[id]):
				return false
	if game.eggs != null:
		for id in s.systems.eggs.eggs:
			var egg: Variant = s.systems.eggs.eggs[id]
			if not unit_ids.has(id) or not egg is Dictionary or not LocalSaveData.is_int(egg.get("stacks")) or not egg.get("golden") is bool or not egg.get("hatch") is String:
				return false
		for id in s.systems.eggs.melmetal_hp:
			if not unit_ids.has(id) or not LocalSaveData.is_int(s.systems.eggs.melmetal_hp[id]):
				return false
	if game.evolutions != null:
		for id in s.systems.evolutions.stacks:
			if not unit_ids.has(id) or not LocalSaveData.is_int(s.systems.evolutions.stacks[id]):
				return false
	if game.emera != null:
		for id in s.systems.emera.unlocked:
			if not id is String or EmeraData.node(id).is_empty() or not s.systems.emera.unlocked[id] is bool:
				return false
	if not _same_keys(s.progress, _progress(game)):
		return false
	for key in PROGRESS:
		if not _compatible(game.get(key), s.progress[key]):
			return false
	return s.world.unique.pending == s.progress.unique_pending

func _set_property(obj: Object, key: String, value: Variant) -> void:
	var current: Variant = obj.get(key)
	if current is RandomNumberGenerator:
		current.seed = LocalSaveData.parse_int64(str(value.seed))
		current.state = LocalSaveData.parse_int64(str(value.state))
	elif current is Array and current.is_typed():
		# Assign into an array carrying the target's element type rather than
		# replacing Array[String]/Array[Dictionary] with an untyped JSON array.
		var copy: Array = current.duplicate()
		copy.clear()
		copy.assign(value)
		obj.set(key, copy)
	elif current is int:
		obj.set(key, int(value))
	elif current is float:
		obj.set(key, float(value))
	else:
		obj.set(key, _copy(value))

func _apply_state(obj: Object, state: Dictionary) -> void:
	for key in state:
		_set_property(obj, str(key), state[key])

func _restore_units(game: Object, s: Dictionary) -> void:
	var board_model: BoardModel = game.board.model
	board_model.units.clear()
	for data in s.board + s.bench:
		var u: UnitData = UnitData.new(str(data.id), str(data.name), str(data.rarity), int(data.stars), int(data.x), int(data.y), bool(data.can_be_placed), bool(data.can_be_benched), bool(data.counts_for_team_size), bool(data.can_be_sold))
		u.items.assign(data.items)
		for key in data.metadata:
			u.set_meta(str(key), _copy(data.metadata[key]))
		if bool(data.shiny) and not u.has_meta("shiny"):
			u.set_meta("shiny", true)
		board_model.units[u.id] = u

func _restore_lobby(game: Object, s: Dictionary) -> void:
	if game.lobby == null:
		game.player_life = int(s.player.hp)
		return
	var l: Object = game.lobby
	l.bots_data = s.lobby.bots_data.duplicate(true)
	l._bots_by_id.clear()
	for bot in l.bots_data.bots:
		l._bots_by_id[str(bot.id)] = bot
	_set_property(l, "players", s.lobby.players)
	_apply_state(l, s.lobby.state)
	l.config["pve_rounds"] = s.progress.lobby_pve_rounds.duplicate(true)
	game.player_life = int(s.player.hp)

func _restore_toggles(game: Object, t: Dictionary) -> void:
	game.synergy_s2_enemy_synergies = bool(t.enemy_synergies)
	if game.lobby is BotsV2LobbyModel:
		game.lobby.sim_s2_enemy_synergies = bool(t.enemy_synergies)
	if game.stage_timer != null:
		game.stage_timer.set_paused("offline_timers_off", not bool(t.phase_timers))
	if t.has("dps_auto_open") and game.dps_meter_panel != null:
		game.dps_meter_panel.user_closed = not bool(t.dps_auto_open)
	if game.offline_menu != null:
		game.offline_menu.enemy_synergies = bool(t.enemy_synergies)
		game.offline_menu.phase_timers = bool(t.phase_timers)
		game.offline_menu.dps_auto_open = bool(t.get("dps_auto_open", true))
	if game.pause_menu != null:
		game.pause_menu.enemy_synergies = bool(t.enemy_synergies)
		game.pause_menu.phase_timers = bool(t.phase_timers)
		game.pause_menu_panel.refresh()

func _restore_views(game: Object) -> void:
	# Rebuild without firing board_changed reward/retry listeners. Restore all
	# pending grants exactly as recorded, not as a fresh area or shop roll.
	game.board.set_block_signals(true)
	game.board.cancel_drag()
	game.board._rebuild_unit_nodes()
	game.board.refresh()
	game.board.set_block_signals(false)
	game.inventory.changed.emit()
	game.item_dock.refresh()
	game.unit_detail.close()
	if game.atlas_panel != null:
		game.atlas_panel.close()
	if game.emera != null:
		game.emera.atlas_open_flag = false
		game.emera.dev_open_flag = false
		game._sync_emera_params()
	var bg_path: String = "res://assets/backgrounds/magma_cavern3.png"
	if game.area != null:
		var selected: Dictionary = game.area.current_area()
		if not selected.is_empty():
			bg_path = str(selected.background)
		game._sync_area_view()
	var background: TextureRect = game.get_node("Background")
	if ResourceLoader.exists(bg_path):
		background.texture = load(bg_path) as Texture2D
	if game.carousel_view != null:
		game.carousel_view.close()
		if game.carousel.is_active():
			game.carousel_view.show_carousel(game.carousel)
	if game.additional_picks_panel != null:
		game.additional_picks_panel.close()
		if game.additional_picks.is_open():
			game.additional_picks._offer_shop_config = game.shop.config
			game.additional_picks_panel.show_offers(game.additional_picks, CombatData.load_stats(), game.synergy_config)
	if game.unique_panel != null:
		game.unique_panel.close()
		if game.unique.is_open():
			game.unique_panel.show_offers(game.unique, game.unique_config, game.synergy_config)
	if game.pve_panel != null:
		game.pve_panel.close()
		if game.pve.has_open_choice():
			game.pve_panel.show_choice("Reward", game.pve.choice_options, "Pick 1 of 3")
	if game.dps_meter_panel != null:
		game.dps_meter.evo_config = game.evolution_config
		game.dps_meter_panel.refresh()
	if game.after_game != null:
		game.after_game.summary_open = false
		game.after_game_panel.refresh()
	game.game_over_view.hide()
	game._sync_timer_pauses()
	game._refresh_hud()

func restore(snapshot: Dictionary, game: Object = null) -> bool:
	if game == null:
		game = host()
	if not _preflight(snapshot, game):
		status_message = "Save is invalid or incompatible with this run."
		return false
	restoring = true
	_restore_units(game, snapshot)
	var e: Dictionary = snapshot.economy
	game.board.model.gold = int(e.gold)
	game.board.model.level = int(e.level)
	game.economy.round_number = int(e.round)
	game.economy.xp = int(e.xp)
	game.economy.streak_type = str(e.streak_type)
	game.economy.streak_value = int(e.streak_value)
	game.inventory.items.assign(snapshot.inventory)
	game.inventory.selected_index = -1
	game.shop.slots.assign(snapshot.shop.offers)
	game.shop.locked = bool(snapshot.shop.locked)
	_apply_state(game.shop, snapshot.shop.state)
	_restore_lobby(game, snapshot)
	for key in snapshot.systems:
		_apply_state(game.get(key), snapshot.systems[key])
	for key in PROGRESS:
		_set_property(game, key, snapshot.progress[key])
	game.last_offline_launch = snapshot.progress.launch.duplicate(true)
	if not game.last_offline_launch.is_empty() and game.lobby != null:
		game.last_offline_launch["bots_data"] = game.lobby.bots_data.duplicate(true)
	game.weather_force = str(snapshot.world.weather_force)
	_restore_toggles(game, snapshot.toggles)
	if game.offline_menu != null:
		game.offline_menu.has_active_run = true
		game.offline_menu.difficulty = str(snapshot.lobby.difficulty)
		game.offline_menu.set_seed_text(str(snapshot.lobby.seed))
		game.offline_menu_panel.refresh()
	_restore_views(game)
	if game.get("side_mechanics_on") == true and game.get("side_mechanics") != null:
		game.get("side_mechanics").after_restore(snapshot)
	if game.get("synergy_s5_on") == true and game.get("synergy_s5") != null:
		game.get("synergy_s5").after_restore(snapshot)
	if game.get("alt_forms_on") == true and game.get("alt_forms") != null:
		game.get("alt_forms").after_restore(snapshot)
	restoring = false
	# If the Save/Load modal owns D3's paused mode, its panel closes the
	# modal first, then resumes D3. Direct Continue needs no such handoff.
	if not menu_open and game.offline_menu != null and game.offline_menu.menu_open:
		game.offline_menu_panel.set_menu_open(false)
		game._sync_timer_pauses()
	status_message = "Run loaded."
	return true

func path_for(slot: int) -> String:
	return LocalSaveData.slot_path(config, slot)

func read_slot(slot: int) -> Dictionary:
	return LocalSaveData.read_file(path_for(slot), int(config.get("max_file_bytes", 8388608)))

func has_autosave() -> bool:
	return not read_slot(LocalSaveData.AUTOSAVE).is_empty()

func _write_failed() -> bool:
	read_only = true
	status_message = "Save storage is read-only. Existing saves can still be loaded."
	return false

func save_slot(slot: int) -> bool:
	if read_only:
		return _write_failed()
	if not LocalSaveData.valid_path(path_for(slot)) or not can_save():
		status_message = "Saving is available only during an active pick phase."
		return false
	var snapshot: Dictionary = capture()
	if not LocalSaveData.validate_snapshot(snapshot):
		status_message = "Could not capture a valid run."
		return false
	if LocalSaveData.serialize(snapshot).to_utf8_buffer().size() > int(config.get("max_file_bytes", 8388608)):
		status_message = "Save is too large."
		return false
	if not LocalSaveData.write_file(path_for(slot), snapshot):
		return _write_failed()
	status_message = "%s saved." % LocalSaveData.slot_name(slot)
	return true

func load_slot(slot: int) -> bool:
	if not can_load():
		status_message = "Loading is available only during the pick phase."
		return false
	var snapshot: Dictionary = read_slot(slot)
	if snapshot.is_empty():
		status_message = "This save is empty or unreadable."
		return false
	return restore(snapshot)

func resume_autosave() -> bool:
	return load_slot(LocalSaveData.AUTOSAVE)

func delete_slot(slot: int) -> bool:
	if read_only:
		return _write_failed()
	var path: String = path_for(slot)
	if not LocalSaveData.valid_path(path):
		return false
	if not LocalSaveData.remove_file(path):
		return _write_failed()
	status_message = "%s deleted." % LocalSaveData.slot_name(slot)
	return true

func autosave(trigger: String) -> bool:
	if restoring or trigger not in config.get("autosave_triggers", []):
		return false
	if not save_slot(LocalSaveData.AUTOSAVE):
		return false
	autosave_count += 1
	last_trigger = trigger
	return true

func preview(slot: int) -> Dictionary:
	var path: String = path_for(slot)
	var out: Dictionary = {"slot": slot, "exists": LocalSaveData.valid_path(path) and FileAccess.file_exists(path), "valid": false, "team": []}
	var s: Dictionary = read_slot(slot)
	if s.is_empty():
		return out
	var game: Object = host()
	var evo: Dictionary = game.evolution_config if is_instance_valid(game) else EvolutionData.load_config()
	out.valid = true
	out.stage = int(s.economy.stage)
	out.round = int(s.economy.round)
	out.hp = int(s.player.hp)
	out.gold = int(s.economy.gold)
	out.level = int(s.economy.level)
	out.difficulty = str(s.lobby.difficulty)
	for unit in s.board + s.bench:
		out.team.append({"species": str(unit.species), "name": str(unit.name), "stars": int(unit.stars), "shiny": bool(unit.shiny), "portrait": RosterWave3Data.portrait_path_for(str(unit.species), int(unit.stars), evo)})
	return out
