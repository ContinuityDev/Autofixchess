extends RefCounted
class_name AfterGameModel

var config: Dictionary = {}
var evo_config: Dictionary = {}
var history_path: String = "user://after_game_history.json"
var match_active: bool = false
var match_finished: bool = false
var summary_open: bool = false
var active_tab: int = AfterGameData.TAB_STANDINGS
var seed: int = 1
var difficulty: String = "normal"
var final_stage: int = 0
var human_placement: int = 8
var rounds: Array[Dictionary] = []
var standings: Array[Dictionary] = []
var history: Array[Dictionary] = []
var career_stats: Dictionary = {}
var last_saved_record: Dictionary = {}
var status_message: String = ""

func _init(p_config: Dictionary = {}, p_evo_config: Dictionary = {}) -> void:
	config = AfterGameData.load_config() if p_config.is_empty() else p_config
	evo_config = p_evo_config
	history_path = str(config.get("history_path", history_path))
	_refresh_career()

func _history_limit() -> int:
	return maxi(1, int(config.get("max_history", 20)))

func _team_limit() -> int:
	return clampi(int(config.get("max_team_portraits", 8)), 1, 8)

func _refresh_career() -> void:
	career_stats = AfterGameData.compute_career_stats(history, int(config.get("top_cut", 4)))

func set_tab(tab_idx: int) -> void:
	if tab_idx >= AfterGameData.TAB_STANDINGS and tab_idx <= AfterGameData.TAB_HISTORY:
		active_tab = tab_idx

func begin_match(opts: Dictionary = {}) -> void:
	seed = maxi(1, int(opts.get("seed", 1)))
	difficulty = str(opts.get("difficulty", "normal"))
	if difficulty.is_empty():
		difficulty = "normal"
	match_active = true
	match_finished = false
	summary_open = false
	active_tab = AfterGameData.TAB_STANDINGS
	final_stage = 0
	human_placement = 8
	rounds.clear()
	standings.clear()
	last_saved_record = {}
	status_message = ""
	# The locally saved career remains intact across runs.

func record_round(stage: int, opponent_name: String, result: String, hp_delta: int, hp_after: int,
		top_unit: Dictionary = {}, synergy_count: int = 0) -> Dictionary:
	if not match_active or match_finished or stage < 1 or result not in AfterGameData.VALID_RESULTS:
		return {}
	var raw_species: String = str(top_unit.get("species", top_unit.get("id", "")))
	var top_team: Array[Dictionary] = AfterGameData.normalize_team([{"species": raw_species, "stars": top_unit.get("stars", 1)}], evo_config, 1)
	var top: Dictionary = {} if top_team.is_empty() else top_team[0]
	var species: String = str(top.get("species", ""))
	var stars: int = int(top.get("stars", 1))
	var name: String = str(top_unit.get("display_name", top_unit.get("name", "")))
	if name.is_empty() and not species.is_empty():
		name = DpsMeterData.display_name_for(species, stars, evo_config)
	var row: Dictionary = {
		"stage": stage, "opponent": opponent_name if not opponent_name.is_empty() else "Opponent",
		"result": result, "hp_delta": hp_delta, "hp_after": maxi(0, hp_after),
		"top_species": species, "top_stars": stars, "top_form": str(top.get("form", "")),
		"top_portrait_path": str(top.get("portrait_path", "")), "top_name": name if not name.is_empty() else "-",
		"top_damage": maxi(0, int(top_unit.get("damage_total", 0))),
		"synergy_count": maxi(0, synergy_count)
	}
	# A repeated callback for the same stage updates, rather than doubles, the recap.
	for i in range(rounds.size()):
		if int(rounds[i].stage) == stage:
			rounds[i] = row
			return row.duplicate(true)
	rounds.append(row)
	rounds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.stage) < int(b.stage))
	return row.duplicate(true)

func finish_match(players: Array, team_by_id: Dictionary, stage: int, timestamp: String = "") -> Dictionary:
	if match_finished:
		summary_open = true
		return last_saved_record.duplicate(true)
	var ranked: Array[Dictionary] = AfterGameData.build_standings(players, team_by_id, evo_config, _team_limit())
	var human: Dictionary = {}
	for row in ranked:
		if bool(row.is_self):
			human = row
			break
	if human.is_empty():
		return {}
	standings = ranked
	human_placement = int(human.rank)
	final_stage = maxi(1, stage)
	match_active = false
	match_finished = true
	summary_open = true
	active_tab = AfterGameData.TAB_STANDINGS
	last_saved_record = {
		"timestamp": timestamp if not timestamp.is_empty() else Time.get_datetime_string_from_system(false, true),
		"seed": seed, "difficulty": difficulty, "placement": human_placement,
		"final_stage": final_stage, "final_hp": int(human.life),
		"wins": int(human.wins), "losses": int(human.losses), "draws": int(human.draws),
		"team": human.team.duplicate(true)
	}
	history.push_front(last_saved_record.duplicate(true))
	while history.size() > _history_limit():
		history.pop_back()
	_refresh_career()
	status_message = ""
	return last_saved_record.duplicate(true)

func _file_path(path: String) -> String:
	return history_path if path.is_empty() else path

func load_history(path: String = "") -> bool:
	var file: FileAccess = FileAccess.open(_file_path(path), FileAccess.READ)
	if file == null:
		return false
	var raw: String = file.get_as_text()
	file.close()
	# Corrupt or incompatible files cannot erase in-memory history.
	if AfterGameData._history_envelope(raw).is_empty():
		return false
	history = AfterGameData.parse_history(raw, evo_config, _history_limit(), _team_limit())
	_refresh_career()
	return true

func save_history(path: String = "") -> bool:
	var file: FileAccess = FileAccess.open(_file_path(path), FileAccess.WRITE)
	if file == null:
		status_message = "Local storage unavailable. Match history remains available in this session."
		return false
	file.store_string(AfterGameData.serialize_history(history))
	file.flush()
	var ok: bool = file.get_error() == OK
	file.close()
	status_message = "Match saved locally." if ok else "Local storage unavailable. Match history remains available in this session."
	return ok

func clear_history(path: String = "") -> bool:
	history.clear()
	_refresh_career()
	var ok: bool = save_history(path)
	if ok:
		status_message = "Local match history cleared."
	return ok

func title_text() -> String:
	var title: String = str(config.get("title_victory", "Victory!")) if human_placement == 1 else str(config.get("title_finish", "Match Complete"))
	return "%s - %s Place" % [title, AfterGameData.ordinal(human_placement)]

func subtitle_text() -> String:
	return "Stage %d  ·  %s  ·  Seed %d" % [final_stage, difficulty.capitalize(), seed]
