extends RefCounted
class_name AfterGameData

const CONFIG_PATH: String = "res://data/after_game/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const TAB_STANDINGS: int = 0
const TAB_RECAP: int = 1
const TAB_HISTORY: int = 2
const HISTORY_VERSION: int = 1
const VALID_RESULTS: Array[String] = ["WIN", "LOSS", "DRAW"]

static func load_config(path: String = CONFIG_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j: JSON = JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not validate(j.data):
		return {}
	return j.data

static func _integer(v: Variant, low: int, high: int = 2147483647) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and floorf(float(v)) == float(v) and float(v) >= float(low) and float(v) <= float(high)

static func validate(config: Variant) -> bool:
	if not config is Dictionary:
		return false
	var cfg: Dictionary = config
	if not _integer(cfg.get("version"), 1) or not _integer(cfg.get("max_history"), 1) or not _integer(cfg.get("max_team_portraits"), 1, 8) or not _integer(cfg.get("top_cut"), 1, 8):
		return false
	for key in ["title_victory", "title_finish", "background_path", "history_path"]:
		if not cfg.get(key) is String or str(cfg[key]).strip_edges().is_empty():
			return false
	var bg: String = str(cfg.background_path)
	if bg.to_lower().contains("town") or not ResourceLoader.exists(bg):
		return false
	var tabs: Variant = cfg.get("tabs")
	if not tabs is Array or tabs.size() != 3:
		return false
	for i in range(3):
		var tab: Variant = tabs[i]
		if not tab is Dictionary or str(tab.get("id", "")) != ["standings", "recap", "history"][i] or not tab.get("label") is String or str(tab.label).is_empty():
			return false
	for group in ["result_labels", "actions"]:
		var labels: Variant = cfg.get(group)
		if not labels is Dictionary:
			return false
		var keys: Array = VALID_RESULTS if group == "result_labels" else ["play_again", "main_menu", "close", "reopen"]
		for key in keys:
			if not labels.get(key) is String or str(labels[key]).is_empty():
				return false
	return true

static func ordinal(rank: int) -> String:
	var suffix: String = "th"
	if rank % 100 not in [11, 12, 13]:
		match rank % 10:
			1: suffix = "st"
			2: suffix = "nd"
			3: suffix = "rd"
	return "%d%s" % [rank, suffix]

static func _clean_species(species: String) -> String:
	var clean: String = species.get_slice("#", 0).strip_edges().to_lower().replace(" ", "_")
	for i in range(clean.length()):
		var ch: int = clean.unicode_at(i)
		if not ((ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57) or ch == 95 or ch == 45):
			return ""
	return clean

static func portrait_path(species: String, stars: int = 1, evo_cfg: Dictionary = {}) -> String:
	var clean: String = _clean_species(species)
	if clean.is_empty():
		return ""
	return RosterWave3Data.portrait_path_for(clean, clampi(stars, 1, 3), evo_cfg)

static func normalize_team(raw_team: Array, evo_cfg: Dictionary = {}, max_count: int = 8) -> Array[Dictionary]:
	var team: Array[Dictionary] = []
	for raw in raw_team:
		if team.size() >= maxi(0, max_count):
			break
		var species: String = ""
		var stars: int = 1
		if raw is UnitData:
			var u: UnitData = raw
			species = u.id.get_slice("#", 0)
			if species.is_empty():
				species = u.unit_name
			stars = u.stars
		elif raw is Dictionary:
			species = str(raw.get("species", raw.get("id", "")))
			if species.is_empty():
				species = str(raw.get("id", ""))
			if _integer(raw.get("stars", 1), -2147483647):
				stars = int(raw.get("stars", 1))
		else:
			continue
		species = _clean_species(species)
		if species.is_empty():
			continue
		stars = clampi(stars, 1, 3)
		team.append({"species": species, "stars": stars,
			"form": EvolutionData.form_id(species, stars, evo_cfg),
			"portrait_path": portrait_path(species, stars, evo_cfg)})
	return team

static func _number(value: Variant, fallback: int = 0) -> int:
	if not (value is int or value is float) or not is_finite(float(value)):
		return fallback
	return int(clampf(float(value), -2147483647.0, 2147483647.0))

static func build_standings(players: Array, team_by_id: Dictionary, evo_cfg: Dictionary = {}, max_team: int = 8) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for value in players:
		if not value is Dictionary:
			continue
		var p: Dictionary = value
		var pid: String = str(p.get("id", ""))
		if pid.is_empty():
			continue
		var hist: Variant = p.get("history", [])
		var wins: int = 0
		var losses: int = 0
		var draws: int = 0
		var last_stage: int = 0
		if hist is Array:
			for entry in hist:
				if not entry is Dictionary:
					continue
				match str(entry.get("result", "")):
					"WIN": wins += 1
					"LOSS": losses += 1
					"DRAW": draws += 1
				last_stage = maxi(last_stage, _number(entry.get("stage", 0)))
		var life: int = maxi(0, _number(p.get("life", 0)))
		var alive: bool = bool(p.get("alive", life > 0))
		var species: String = _clean_species(str(p.get("species", p.get("avatar", ""))))
		var team: Variant = team_by_id.get(pid, [])
		rows.append({
			"id": pid, "name": str(p.get("name", pid)), "species": species,
			"portrait_path": portrait_path(species, 1, evo_cfg),
			"is_self": bool(p.get("is_self", pid == "self")), "alive": alive, "life": life if alive else 0,
			"eliminated_stage": 0 if alive else maxi(0, _number(p.get("eliminated_stage", last_stage))),
			"raw_rank": _number(p.get("raw_rank", p.get("rank", 0))),
			"wins": maxi(0, _number(p.get("wins", wins))), "losses": maxi(0, _number(p.get("losses", losses))),
			"draws": maxi(0, _number(p.get("draws", draws))), "level": maxi(0, _number(p.get("level", 0))),
			"team": normalize_team(team if team is Array else [], evo_cfg, max_team)
		})
	rows.sort_custom(_standings_less)
	for i in range(rows.size()):
		rows[i]["rank"] = i + 1
	return rows

static func _standings_less(a: Dictionary, b: Dictionary) -> bool:
	if bool(a.alive) != bool(b.alive):
		return bool(a.alive)
	var key: String = "life" if bool(a.alive) else "eliminated_stage"
	if int(a[key]) != int(b[key]):
		return int(a[key]) > int(b[key])
	var ar: int = int(a.raw_rank) if int(a.raw_rank) > 0 else 2147483647
	var br: int = int(b.raw_rank) if int(b.raw_rank) > 0 else 2147483647
	if ar != br:
		return ar < br
	if int(a.wins) != int(b.wins):
		return int(a.wins) > int(b.wins)
	if bool(a.is_self) != bool(b.is_self):
		return bool(a.is_self)
	return str(a.id) < str(b.id)

static func compute_career_stats(history: Array, top_cut: int = 4) -> Dictionary:
	var games: int = 0
	var wins: int = 0
	var top: int = 0
	var sum_places: int = 0
	var current_top: int = 0
	var best_top: int = 0
	var current_win: int = 0
	var best_win: int = 0
	for i in range(history.size() - 1, -1, -1):
		var record: Variant = history[i]
		if not record is Dictionary or not _integer(record.get("placement"), 1, 8):
			continue
		var rank: int = int(record.placement)
		games += 1
		sum_places += rank
		if rank <= top_cut:
			top += 1
			current_top += 1
			best_top = maxi(best_top, current_top)
		else:
			current_top = 0
		if rank == 1:
			wins += 1
			current_win += 1
			best_win = maxi(best_win, current_win)
		else:
			current_win = 0
	return {"games_played": games, "first_place_wins": wins, "top4_count": top,
		"top4_rate_pct": roundi(100.0 * float(top) / float(games)) if games > 0 else 0,
		"avg_placement_x10": roundi(10.0 * float(sum_places) / float(games)) if games > 0 else 0,
		"current_top4_streak": current_top, "best_top4_streak": best_top, "best_win_streak": best_win}

static func format_avg_placement(avg_x10: int) -> String:
	return "-" if avg_x10 <= 0 else "%d.%d" % [floori(float(avg_x10) / 10.0), avg_x10 % 10]

static func serialize_history(history: Array) -> String:
	return JSON.stringify({"version": HISTORY_VERSION, "matches": history}, "\t")

# JSON.parse() returns an error silently, unlike JSON.parse_string().
static func _history_envelope(raw_json: String) -> Dictionary:
	var j: JSON = JSON.new()
	if j.parse(raw_json) != OK or not j.data is Dictionary:
		return {}
	var envelope: Dictionary = j.data
	if not _integer(envelope.get("version"), HISTORY_VERSION, HISTORY_VERSION) or not envelope.get("matches") is Array:
		return {}
	return envelope

static func parse_history(raw_json: String, evo_cfg: Dictionary = {}, max_history: int = 20, max_team: int = 8) -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	var j: JSON = JSON.new()
	if j.parse(raw_json) != OK or not j.data is Dictionary:
		return records
	var envelope: Dictionary = j.data
	if not _integer(envelope.get("version"), HISTORY_VERSION, HISTORY_VERSION) or not envelope.get("matches") is Array:
		return records
	for raw in envelope.matches:
		if records.size() >= maxi(0, max_history):
			break
		if not raw is Dictionary or not _integer(raw.get("placement"), 1, 8):
			continue
		var team: Variant = raw.get("team", [])
		records.append({
			"timestamp": str(raw.get("timestamp", "")), "seed": maxi(1, _number(raw.get("seed", 1), 1)),
			"difficulty": str(raw.get("difficulty", "normal")), "placement": int(raw.placement),
			"final_stage": maxi(1, _number(raw.get("final_stage", 1), 1)), "final_hp": maxi(0, _number(raw.get("final_hp", 0))),
			"wins": maxi(0, _number(raw.get("wins", 0))), "losses": maxi(0, _number(raw.get("losses", 0))),
			"draws": maxi(0, _number(raw.get("draws", 0))),
			"team": normalize_team(team if team is Array else [], evo_cfg, max_team)
		})
	return records
