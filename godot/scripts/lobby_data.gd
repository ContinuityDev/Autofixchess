extends RefCounted
class_name LobbyData

static func validate(data: Variant, bots_data: Dictionary = {}) -> bool:
	if not data is Dictionary:
		return false
	for key in ["player", "bots", "damage", "pve_rounds"]:
		if not data.get(key) is Dictionary:
			return false
	var p: Dictionary = data.player
	var b: Dictionary = data.bots
	var damage: Dictionary = data.damage
	if bots_data.is_empty():
		bots_data = BotData.load_bots()
	if not BotData.integer(data.get("seed"), 1) or not data.get("enabled") is bool or not data.get("new_game_random_seed") is bool:
		return false
	if not BotData.integer(p.get("start_life"), 1) or not p.get("name") is String or str(p.get("name", "")).is_empty() or not BotData.avatar_valid(p.get("avatar")):
		return false
	if not BotData.integer(b.get("count"), 1, mini(7, bots_data.get("bots", []).size())) or b.get("selection") != "elo_spread":
		return false
	if not BotData.integer(b.get("start_level"), 1, 9) or not BotData.integer(b.get("max_level"), int(b.start_level), 9) or not BotData.integer(b.get("sim_seed"), 1):
		return false
	if not BotData.integer(damage.get("stage_divisor"), 1) or not BotData.integer(damage.get("per_survivor"), 0):
		return false
	var stats: Dictionary = CombatData.load_stats()
	var no_merge: Array = EvolutionData.load_config().get("no_merge", [])
	for key in data.pve_rounds:
		if not key is String or not key.is_valid_int() or int(key) < 1 or str(int(key)) != key:
			return false
		var round: Variant = data.pve_rounds[key]
		if not round is Dictionary or str(round.get("name", "")).is_empty() or not BotData.avatar_valid(round.get("avatar")):
			return false
		if not BotData.board_valid(round.get("enemies"), stats, no_merge, "id", false) or round.enemies.is_empty():
			return false
	return true

static func load_config(path: String = "res://data/lobby.json") -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if validate(data) else {}
