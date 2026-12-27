extends RefCounted
class_name LocalSaveData
const CONFIG_PATH: String = "res://data/local_save/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SCHEMA_VERSION: int = 1
const BACKGROUND: String = "res://assets/backgrounds/crystal_cave1.png"
const AUTOSAVE: int = 0
const TRIGGER_PICK: String = "pick_phase_start"
const TRIGGER_ROUND_END: String = "round_end"
const MAX_SAFE_INT: int = 9007199254740991

static func load_config(path: String = CONFIG_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j: JSON = JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not validate_config(j.data):
		return {}
	return j.data

static func is_number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func is_int(v: Variant) -> bool:
	return v is int or (v is float and is_finite(v) and absf(v) <= float(MAX_SAFE_INT) and floorf(v) == v)

static func _int_range(v: Variant, low: int, high: int = MAX_SAFE_INT) -> bool:
	return is_int(v) and int(v) >= low and int(v) <= high

static func valid_path(path: Variant) -> bool:
	return path is String and path.begins_with("user://") and path.ends_with(".json") and path.length() > 12 and not path.contains("..") and not path.contains("\\") and not path.substr(7).begins_with("/") and not path.substr(7).contains(":")

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not _int_range(c.get("schema_version"), 1, 1) or not _int_range(c.get("manual_slot_count"), 3, 3):
		return false
	if c.get("background_path") != BACKGROUND or not ResourceLoader.exists(BACKGROUND):
		return false
	if not c.get("title") is String or not c.get("subtitle") is String or not _int_range(c.get("max_file_bytes"), 1, 8388608):
		return false
	if not valid_path(c.get("autosave_path")) or not c.get("manual_slot_paths") is Array or c.manual_slot_paths.size() != 3:
		return false
	var paths: Dictionary = {}
	paths[c.autosave_path] = true
	for path in c.manual_slot_paths:
		if not valid_path(path) or paths.has(path):
			return false
		paths[path] = true
	var triggers: Variant = c.get("autosave_triggers")
	return triggers is Array and triggers.size() == 2 and triggers.has(TRIGGER_PICK) and triggers.has(TRIGGER_ROUND_END)

static func slot_path(c: Dictionary, slot: int) -> String:
	if slot == AUTOSAVE:
		return str(c.get("autosave_path", ""))
	var paths: Array = c.get("manual_slot_paths", [])
	return str(paths[slot - 1]) if slot > 0 and slot <= paths.size() else ""

static func slot_name(slot: int) -> String:
	if slot == AUTOSAVE:
		return "Autosave"
	return "Manual Slot %d" % slot if slot >= 1 and slot <= 3 else ""

# Explicit tags preserve numeric keys, vectors and integers which a JSON double
# cannot represent exactly. String-key maps retain their ordinary JSON shape.
static func encode(v: Variant) -> Variant:
	if v is int:
		if v > MAX_SAFE_INT or v < -MAX_SAFE_INT:
			return {"__d6_type": "int64", "value": int64_string(v)}
		return v
	if v is float:
		return int(v) if is_int(v) else v
	if v is Vector2i or v is Vector2:
		return {"__d6_type": "vector2i" if v is Vector2i else "vector2", "value": [encode(v.x), encode(v.y)]}
	if v is Dictionary:
		var pairs: bool = v.has("__d6_type")
		for key in v:
			if not key is String and not key is StringName:
				pairs = true
		if pairs:
			var entries: Array = []
			for key in v:
				entries.append([encode(key), encode(v[key])])
			entries.sort_custom(func(a: Array, b: Array) -> bool:
				return JSON.stringify(a[0], "", true, true) < JSON.stringify(b[0], "", true, true))
			return {"__d6_type": "pairs", "value": entries}
		var result: Dictionary = {}
		for key in v:
			result[str(key)] = encode(v[key])
		return result
	if v is Array or v is PackedStringArray or v is PackedInt32Array or v is PackedInt64Array or v is PackedFloat32Array or v is PackedFloat64Array or v is PackedVector2Array or v is PackedByteArray:
		var result: Array = []
		for entry in v:
			result.append(encode(entry))
		return result
	if v is StringName:
		return str(v)
	return v

# Godot 4.3 formats and parses the minimum signed 64-bit integer incorrectly.
static func int64_string(v: int) -> String:
	if v == -9223372036854775807 - 1:
		return "-9223372036854775808"
	return "%d" % v

static func parse_int64(v: String) -> int:
	if v == "-9223372036854775808":
		return -9223372036854775807 - 1
	return int(v)

static func _decimal64(v: Variant) -> bool:
	if v is String and v == "-9223372036854775808":
		return true
	if not v is String or v.length() > 20 or not v.is_valid_int():
		return false
	var negative: bool = v.begins_with("-")
	var magnitude: String = v.substr(1) if negative else v
	if magnitude.length() > 19 or (magnitude.length() == 19 and magnitude > ("9223372036854775808" if negative else "9223372036854775807")):
		return false
	return ("%d" % v.to_int()) == v

static func _valid_encoded(v: Variant) -> bool:
	if v is Array:
		for entry in v:
			if not _valid_encoded(entry):
				return false
		return true
	if v is Dictionary:
		if v.has("__d6_type"):
			if v.size() != 2 or not v.has("value"):
				return false
			var data: Variant = v.value
			match v.__d6_type:
				"int64":
					return _decimal64(data)
				"vector2", "vector2i":
					if not data is Array or data.size() != 2:
						return false
					if v.__d6_type == "vector2i":
						return _int_range(data[0], -2147483648, 2147483647) and _int_range(data[1], -2147483648, 2147483647)
					return is_number(data[0]) and is_number(data[1])
				"pairs":
					if not data is Array:
						return false
					var seen: Dictionary = {}
					for pair in data:
						if not pair is Array or pair.size() != 2 or not _valid_encoded(pair[0]) or not _valid_encoded(pair[1]):
							return false
						var key: Variant = decode(pair[0])
						if seen.has(key):
							return false
						seen[key] = true
					return true
				_:
					return false
		for key in v:
			if not _valid_encoded(v[key]):
				return false
		return true
	return v == null or v is String or v is bool or is_number(v)

static func decode(v: Variant) -> Variant:
	if v is Array:
		var result: Array = []
		for entry in v:
			result.append(decode(entry))
		return result
	if v is Dictionary:
		var result: Dictionary = {}
		if v.has("__d6_type"):
			var data: Variant = v.get("value")
			match v.__d6_type:
				"int64": return parse_int64(data) if _decimal64(data) else null
				"vector2":
					if data is Array and data.size() == 2 and is_number(data[0]) and is_number(data[1]):
						return Vector2(float(data[0]), float(data[1]))
				"vector2i":
					if data is Array and data.size() == 2 and is_int(data[0]) and is_int(data[1]):
						return Vector2i(int(data[0]), int(data[1]))
				"pairs":
					if data is Array:
						for pair in data:
							if not pair is Array or pair.size() != 2:
								return null
							result[decode(pair[0])] = decode(pair[1])
						return result
			return null
		for key in v:
			result[key] = decode(v[key])
		return result
	if v is float and is_int(v):
		return int(v)
	return v

static func serialize(snapshot: Dictionary) -> String:
	return JSON.stringify(encode(snapshot), "", true, true)

static func deserialize(text: String) -> Dictionary:
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary or not _valid_encoded(parser.data):
		return {}
	var s: Variant = decode(parser.data)
	return s if validate_snapshot(s) else {}

static func _item_list(value: Variant, limit: int = -1) -> bool:
	if not value is Array or (limit >= 0 and value.size() > limit):
		return false
	for id in value:
		if not id is String or not ItemData.has_item(id):
			return false
	return true

static func _rng_record(value: Variant) -> bool:
	return value is Dictionary and value.size() == 2 and _decimal64(value.get("seed")) and _decimal64(value.get("state"))

static func _check_units(units: Array, bench: bool, ids: Dictionary, cells: Dictionary) -> bool:
	for u in units:
		if not u is Dictionary or not u.get("id") is String or u.id.is_empty() or ids.has(u.id):
			return false
		if not u.get("species") is String or u.species != u.id.split("#")[0] or u.species.is_empty() or not u.get("name") is String or not u.get("rarity") is String:
			return false
		if not _int_range(u.get("stars"), 1, 3) or not _int_range(u.get("x"), 0, 7) or not _int_range(u.get("y"), 0 if bench else 1, 0 if bench else 3):
			return false
		var cell: Vector2i = Vector2i(int(u.x), int(u.y))
		if cells.has(cell) or not _item_list(u.get("items"), 3) or not u.get("metadata") is Dictionary:
			return false
		for flag in ["shiny", "can_be_placed", "can_be_benched", "counts_for_team_size", "can_be_sold"]:
			if not u.get(flag) is bool:
				return false
		for key in u.metadata:
			if not key is String or key.is_empty() or not key.is_valid_identifier():
				return false
		if u.metadata.has("shiny") and u.metadata.shiny != u.shiny:
			return false
		cells[cell] = true
		ids[u.id] = true
	return true

static func _check_lobby(l: Dictionary, hp: int) -> bool:
	if not l.get("enabled") is bool or l.get("difficulty") not in ["easy", "normal", "hard", "master"] or not _decimal64(l.get("seed")):
		return false
	for key in ["players", "records"]:
		if not l.get(key) is Array:
			return false
	if not l.get("bots_data") is Dictionary or not l.get("state") is Dictionary:
		return false
	if not l.enabled:
		return l.players.is_empty() and l.records.is_empty() and l.state.is_empty()
	if l.players.size() != 8 or l.records.size() != 8 or not l.bots_data.get("bots") is Array or not _rng_record(l.state.get("rng")) or l.state.rng.seed != l.seed:
		return false
	var format: String = str(l.bots_data.get("format", ""))
	if format == "pac_bot_steps_v1":
		if not BotData.validate(l.bots_data):
			return false
	elif format == "pac_bot_steps_v2":
		if not BotsV2Data.validate(l.bots_data) and not BotEditorSaveCompat.validate(l.bots_data):
			return false
	else:
		return false
	var state_schema: Dictionary = {"rng":"r", "stage":"i", "self_level":"i", "game_over":"b", "pending_matchups":"ad", "current_opponent":"d", "self_board":"ad", "_resolved":"b", "_last_resolution":"d"}
	if l.state.has("sim_s2_enemy_synergies"):
		state_schema["sim_s2_enemy_synergies"] = "b"
		state_schema["sim_emera_params"] = "d"
	if not _matches_record(l.state, state_schema) or not _int_range(l.state.stage, 1) or not _int_range(l.state.self_level, 1, 9) or bool(l.state.game_over):
		return false
	var bots: Dictionary = {}
	for b in l.bots_data.bots:
		if not b is Dictionary or not b.get("id") is String or bots.has(b.id) or not b.get("steps") is Array or b.steps.is_empty():
			return false
		bots[b.id] = b
	var ids: Dictionary = {}
	var records: Dictionary = {}
	for r in l.records:
		if not r is Dictionary or not r.get("id") is String or records.has(r.id) or not _int_range(r.get("wins"), 0) or not _int_range(r.get("losses"), 0):
			return false
		records[r.id] = r
	for p in l.players:
		if not p is Dictionary or not p.get("id") is String or p.id.is_empty() or ids.has(p.id) or not p.get("is_self") is bool or not p.get("alive") is bool or not is_int(p.get("life")):
			return false
		if not p.get("name") is String or not p.get("species") is String or not _int_range(p.get("rank"), 1, 8) or not _int_range(p.get("level"), 1, 9) or not p.get("history") is Array or not p.get("opponents") is Dictionary or not p.get("bot") is Dictionary:
			return false
		if bool(p.is_self) != (p.id == "self"):
			return false
		if p.is_self:
			if not p.alive or int(p.life) != hp or not p.bot.is_empty():
				return false
		else:
			if not bots.has(p.id) or p.bot.get("bot_id") != p.id or not _int_range(p.bot.get("step"), 0, bots[p.id].steps.size() - 1) or not _int_range(p.bot.get("progress"), 0):
				return false
		var wins: int = 0
		var losses: int = 0
		for record in p.history:
			if not record is Dictionary or record.get("result") not in ["WIN", "LOSS", "DRAW"] or not record.get("id") is String or not record.get("name") is String or not _int_range(record.get("damage"), 0) or not _int_range(record.get("stage"), 1):
				return false
			wins += int(record.result == "WIN")
			losses += int(record.result == "LOSS")
		if not records.has(p.id) or int(records[p.id].wins) != wins or int(records[p.id].losses) != losses:
			return false
		ids[p.id] = true
	for pair in l.state.pending_matchups:
		if not pair.get("blue") is String or not pair.get("red") is String or not pair.get("ghost") is bool or not ids.has(pair.blue) or not ids.has(pair.red) or pair.blue == pair.red:
			return false
	return ids.has("self") and bool(l.players[0].is_self)


# Versioned field/type manifest. The model additionally checks the actual
# script-variable list and typed array element types on the destination scene.
const SYSTEM_SCHEMA: Dictionary = {
	"area": {"rng":"r", "pending":"b", "starter_pending":"b", "current_area_id":"s", "history":"as", "timer_left":"n", "current_round":"i", "offers":"ad", "starter_options":"as"},
	"weather": {"base_seed":"i", "rng":"r", "weather":"s", "mode_used":"s", "stage":"i", "active":"b", "scores":"d", "events":"ad", "next_strike_ms":"i", "next_sand_ms":"i", "strikes":"i", "_remainder":"i", "_sand":"d", "_lightning":"d"},
	"unique": {"rng":"r", "open":"b", "offered_stage":"i", "offers":"as", "symbols":"as", "history":"ad", "done_stages":"ai"},
	"pve": {"rng":"r", "given":"as", "active_stage":"i", "marowak":"b", "pending_grant":"as", "pending_proposition":"as", "choice_stage":"i", "choice_options":"as", "history":"ad"},
	"carousel": {"rng":"r", "phase":"s", "stage":"i", "items":"ad", "participants":"ad", "turn":"i", "picks":"ad", "remaining":"n", "total":"n", "elapsed":"n", "step_elapsed":"n", "last_reject":"s", "last_result":"d", "history":"ad", "_finish_reason":"s"},
	"additional_picks": {"rng":"r", "phase":"s", "stage":"i", "offers":"ad", "leftover":"as", "chosen":"as", "unlocked":"as", "history":"ad", "last_result":"d", "last_reject":"s"},
	"berries": {"rng":"r", "tree_types":"as", "stages":"ai", "pouch":"as", "held":"d"},
	"eggs": {"rng":"r", "eggs":"d", "hatch_given":"as", "egg_chance":"n", "golden_chance":"n", "offer":"s", "rerolls_since_ditto":"i", "melmetal_hp":"d", "legendary_done":"b"},
	"evolutions": {"mega_stones":"i", "mega_granted":"b", "mega_used":"i", "mega_index":"i", "stacks":"d", "history":"as"},
	"emera": {"emera":"i", "unlocked":"d", "unlock_order":"as", "first_grant_done":"b", "last_round_entered":"i", "rerolls":"i", "interest_earned":"i", "grovyle_stage":"i"},
	"dps_meter": {"entries":"d", "entity_order":"as", "log_entries":"ad", "total_log_count":"i", "elapsed_ms":"i", "fight_active":"b", "opponent_name":"s", "result":"s", "_combat_cursor":"i", "_s2_cursor":"i", "_s3_cursor":"i", "_s4_cursor":"i", "_item_cursor":"i", "_last_action":"d", "_tidal_times":"d", "_last_shield":"d", "_ability_names":"d"},
	"after_game": {"match_active":"b", "match_finished":"b", "seed":"i", "difficulty":"s", "final_stage":"i", "human_placement":"i", "rounds":"ad", "standings":"ad"},
	"stage_timer": {"stage":"i", "phase":"s", "remaining":"n", "total":"n", "timed_out":"b", "fight_result":"s", "_expired":"b", "_bar_fraction":"n"}
}
const PROGRESS_SCHEMA: Dictionary = {
	"current_opponent":"d", "_result_recorded":"b", "_legacy_life":"i", "last_lazy_moves":"ad", "last_pve_summary":"d", "_pve_round_active":"b", "last_carousel_summary":"d", "_carousel_finalized":"i", "last_additional_summary":"d", "_additional_pending":"as", "last_weather_summary":"d", "berry_selected":"i", "last_berry_report":"d", "last_egg_report":"d", "last_evo_report":"d", "unique_pending":"as", "last_unique_summary":"d", "_unique_area_seen":"s", "_unique_area_picks_seen":"i", "synergy_s4_last_nest":"d", "item_rng":"r", "emera_rng":"r", "_after_game_hp_before":"i", "launch":"d", "lobby_pve_rounds":"d"
}

static func _matches(value: Variant, kind: String) -> bool:
	match kind:
		"b": return value is bool
		"s": return value is String
		"i": return is_int(value)
		"n": return is_number(value)
		"d": return value is Dictionary
		"r": return _rng_record(value)
		"as", "ai", "ad":
			if not value is Array:
				return false
			for entry in value:
				if not _matches(entry, kind.substr(1)):
					return false
			return true
	return false

static func _matches_record(value: Variant, fields: Dictionary) -> bool:
	if not value is Dictionary or value.size() != fields.size():
		return false
	for key in fields:
		if not value.has(key) or not _matches(value[key], str(fields[key])):
			return false
	return true

static func validate_snapshot(s: Variant) -> bool:
	if not s is Dictionary or not _int_range(s.get("schema_version"), 1, 1) or s.get("phase") != "PICK":
		return false
	for key in ["economy", "player", "shop", "lobby", "world", "toggles", "systems", "progress"]:
		if not s.get(key) is Dictionary:
			return false
	for key in ["board", "bench", "inventory"]:
		if not s.get(key) is Array:
			return false
	var e: Dictionary = s.economy
	for key in ["round", "stage"]:
		if not _int_range(e.get(key), 1):
			return false
	if not _int_range(e.get("gold"), 0) or not _int_range(e.get("xp"), 0) or not _int_range(e.get("level"), 2, 9) or not _int_range(e.get("streak_value"), 0) or e.get("streak_type") not in ["", "WIN", "LOSS"]:
		return false
	if not _int_range(s.player.get("hp"), 1):
		return false
	var ids: Dictionary = {}
	var cells: Dictionary = {}
	if not _check_units(s.board, false, ids, cells) or not _check_units(s.bench, true, ids, cells) or not _item_list(s.inventory):
		return false
	var sh: Dictionary = s.shop
	if not sh.get("offers") is Array or sh.offers.size() != 6 or not sh.get("locked") is bool or not sh.get("state") is Dictionary:
		return false
	var state: Dictionary = sh.state
	if not state.get("pool") is Dictionary or not _rng_record(state.get("rng")) or not state.get("regional_species") is Dictionary or not state.get("_species_by_tier") is Dictionary or not is_number(state.get("regional_multiplier")) or float(state.regional_multiplier) < 1.0:
		return false
	for id in state.pool:
		if not id is String or not _int_range(state.pool[id], 0):
			return false
	for offer in sh.offers:
		if not offer is String or (not offer.is_empty() and not state.pool.has(offer)):
			return false
	for id in state.regional_species:
		if not state.pool.has(id) or state.regional_species[id] != true:
			return false
	var tier_ids: Dictionary = {}
	for tier in state._species_by_tier:
		if not tier is String or not state._species_by_tier[tier] is Array:
			return false
		for id in state._species_by_tier[tier]:
			if not id is String or not state.pool.has(id) or tier_ids.has(id):
				return false
			tier_ids[id] = true
	if tier_ids.size() != state.pool.size():
		return false
	for flag in ["enemy_synergies", "phase_timers"]:
		if not s.toggles.get(flag) is bool:
			return false
	for flag in s.toggles:
		if not s.toggles[flag] is bool:
			return false
	if not _check_lobby(s.lobby, int(s.player.hp)):
		return false
	if not s.world.get("area") is String or not s.world.get("weather") is String or not s.world.get("weather_force") is String or not s.world.get("unique") is Dictionary:
		return false
	var unique: Dictionary = s.world.unique
	if not unique.get("enabled") is bool or not unique.get("open") is bool or not unique.get("pending") is Array or not unique.get("done_stages") is Array:
		return false
	for key in s.systems:
		if not SYSTEM_SCHEMA.has(key) or not _matches_record(s.systems[key], SYSTEM_SCHEMA[key]):
			return false
	return _matches_record(s.progress, PROGRESS_SCHEMA)

static func read_file(path: String, max_bytes: int = 8388608) -> Dictionary:
	if not valid_path(path) or not FileAccess.file_exists(path):
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > max_bytes or f.get_length() == 0:
		return {}
	var text: String = f.get_as_text()
	f.close()
	return deserialize(text)

static func write_file(path: String, snapshot: Dictionary) -> bool:
	if not valid_path(path) or not validate_snapshot(snapshot):
		return false
	var raw: String = serialize(snapshot)
	# Verify the wire representation before touching the existing save.
	if deserialize(raw).is_empty():
		return false
	var temporary: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(temporary, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(raw)
	f.flush()
	var ok: bool = f.get_error() == OK
	f.close()
	if ok:
		ok = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path)) == OK
	if not ok and FileAccess.file_exists(temporary):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
	return ok

static func remove_file(path: String) -> bool:
	if not valid_path(path):
		return false
	var absolute: String = ProjectSettings.globalize_path(path)
	if DirAccess.dir_exists_absolute(absolute):
		return false
	return not FileAccess.file_exists(path) or DirAccess.remove_absolute(absolute) == OK
