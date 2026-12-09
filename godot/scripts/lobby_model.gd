extends RefCounted
class_name LobbyModel

var config: Dictionary
var bots_data: Dictionary
var evolution: Dictionary
var players: Array[Dictionary] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var self_level: int = 2
var stage: int = 1
var game_over: bool = false
var pending_matchups: Array[Dictionary] = []
var current_opponent: Dictionary = {}
var self_board: Array[Dictionary] = []
var _resolved: bool = false
var _last_resolution: Dictionary = {}
var _bots_by_id: Dictionary = {}

func _init(seed: int = 1, p_config: Dictionary = {}, p_bots_data: Dictionary = {}, p_evolution: Dictionary = {}) -> void:
	config = LobbyData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	bots_data = BotData.load_bots() if p_bots_data.is_empty() else p_bots_data.duplicate(true)
	evolution = EvolutionData.load_config() if p_evolution.is_empty() else p_evolution.duplicate(true)
	if not config.is_empty() and not bots_data.is_empty():
		reset(seed)

func reset(seed: int) -> void:
	rng.seed = seed
	players.clear()
	_bots_by_id.clear()
	pending_matchups.clear()
	current_opponent.clear()
	self_board.clear()
	_resolved = false
	_last_resolution.clear()
	stage = 1
	self_level = 2
	game_over = false
	var sorted: Array = bots_data.bots.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.elo) < int(b.elo))
	for b in sorted:
		_bots_by_id[str(b.id)] = b
	var p: Dictionary = config.player
	players.append(_entry("self", str(p.name), str(p.avatar), true, self_level, {}))
	var count: int = int(config.bots.count)
	var start: int = 0
	for i in range(count):
		var length: int = floori(float(sorted.size()) / count) + (1 if i < sorted.size() % count else 0)
		var b: Dictionary = sorted[start + rng.randi_range(0, length - 1)]
		players.append(_entry(str(b.id), str(b.name), str(b.avatar), false, int(config.bots.start_level), {"bot_id": str(b.id), "step": 0, "progress": 0}))
		start += length

func _entry(id: String, name: String, species: String, own: bool, level: int, bot: Dictionary) -> Dictionary:
	return {"id": id, "name": name, "species": species, "is_self": own, "life": int(config.player.start_life), "alive": true, "rank": players.size() + 1, "level": level, "history": [], "opponents": {}, "bot": bot}

func player(id: String) -> Dictionary:
	for p in players:
		if str(p.id) == id:
			return p
	return {}

func alive_count() -> int:
	var n: int = 0
	for p in players:
		if bool(p.alive):
			n += 1
	return n

func current_board(player_id: String) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	if player_id == "self":
		return self_board.duplicate(true)
	var p: Dictionary = player(player_id)
	if p.is_empty():
		return units
	var bot: Dictionary = _bots_by_id[str(p.bot.bot_id)]
	var step: Dictionary = bot.steps[int(p.bot.step)]
	for u in step.board:
		units.append({"id": str(u.name), "x": int(u.x), "y": int(u.y), "stars": int(u.stars)})
	return units

func advance_stage(next_stage: int) -> void:
	stage = next_stage
	for p in players:
		if bool(p.is_self) or not bool(p.alive):
			continue
		var b: Dictionary = p.bot
		var steps: Array = _bots_by_id[str(b.bot_id)].steps
		b.progress = int(b.progress) + 1
		var next: int = int(b.step) + 1
		if next < steps.size() and int(b.progress) >= int(steps[next].roundsRequired):
			b.step = next
			b.progress = int(b.progress) - int(steps[next].roundsRequired)
		p.level = mini(int(config.bots.max_level), roundi(next_stage / 2.0))

func round_damage(round_stage: int, survivors: int) -> int:
	return ceili(float(round_stage) / int(config.damage.stage_divisor)) + int(config.damage.per_survivor) * survivors

func _count(a: String, b: String) -> int:
	var counts: Dictionary = player(a).opponents
	return int(counts.get(b, 0)) + int(counts.get("ghost-" + b, 0))

func _distance(a: String, b: String) -> int:
	var history: Array = player(a).history
	for i in range(history.size() - 1, -1, -1):
		if str(history[i].id) in [b, "ghost-" + b]:
			return history.size() - i
	return history.size() + 1

func _pairings(ids: Array[String]) -> Array:
	if ids.is_empty():
		return [[]]
	var result: Array = []
	for i in range(1, ids.size()):
		var rest: Array[String] = ids.duplicate()
		var red: String = rest[i]
		rest.remove_at(i)
		var blue: String = rest.pop_front()
		for tail in _pairings(rest):
			var pairs: Array = [{"blue": blue, "red": red, "ghost": false}]
			pairs.append_array(tail)
			result.append(pairs)
	return result

func select_matchups(_stage: int) -> Array[Dictionary]:
	var ids: Array[String] = []
	for p in players:
		if bool(p.alive):
			ids.append(str(p.id))
	var chosen: Array[Dictionary] = []
	if ids.size() < 2:
		return chosen
	for i in range(ids.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: String = ids[i]
		ids[i] = ids[j]
		ids[j] = tmp
	# Enumerate every perfect matching. For odd lobbies, enumerate both
	# the unpaired participant and every possible ghost owner.
	var candidates: Array = []
	if ids.size() % 2 == 0:
		candidates = _pairings(ids)
	else:
		for i in range(ids.size()):
			var rest: Array[String] = ids.duplicate()
			var leftover: String = rest[i]
			rest.remove_at(i)
			for pairs in _pairings(rest):
				for owner in rest:
					var candidate: Array = pairs.duplicate()
					candidate.append({"blue": leftover, "red": owner, "ghost": true})
					candidates.append(candidate)
	var best: Array = []
	var best_count: int = 2147483647
	var best_distance: int = -1
	for pairs in candidates:
		var count: int = 0
		var distance: int = 0
		for pair in pairs:
			var a: String = str(pair.blue)
			var b: String = str(pair.red)
			count += _count(a, b)
			distance += _distance(a, b)
			if not bool(pair.ghost):
				count += _count(b, a)
				distance += _distance(b, a)
		if count < best_count or (count == best_count and distance > best_distance):
			best.clear()
			best_count = count
			best_distance = distance
		if count == best_count and distance == best_distance:
			best.append(pairs)
	chosen.assign(best[rng.randi_range(0, best.size() - 1)])
	return chosen

func begin_round(round_stage: int) -> Dictionary:
	stage = round_stage
	_resolved = false
	pending_matchups.clear()
	current_opponent = {}
	if game_over:
		return {}
	var wild: Dictionary = config.pve_rounds.get(str(stage), {})
	if not wild.is_empty():
		current_opponent = {"kind": "pve", "opponent_id": "pve", "opponent_name": str(wild.name), "opponent_species": str(wild.avatar), "ghost": false, "enemies": wild.enemies.duplicate(true)}
	else:
		pending_matchups = select_matchups(stage)
		for pair in pending_matchups:
			if str(pair.blue) != "self" and (bool(pair.ghost) or str(pair.red) != "self"):
				continue
			var opponent_id: String = str(pair.red) if str(pair.blue) == "self" else str(pair.blue)
			var p: Dictionary = player(opponent_id)
			var enemies: Array[Dictionary] = current_board(opponent_id)
			if enemies.is_empty():
				enemies.append({"id": str(p.species), "x": 3, "y": 3, "stars": 1})
			current_opponent = {"kind": "pvp", "opponent_id": opponent_id, "opponent_name": str(p.name), "opponent_species": str(p.species), "ghost": bool(pair.ghost), "enemies": enemies}
			break
	return current_opponent.duplicate(true)

static func survivors(model: CombatModel, team: int) -> int:
	var total: int = 0
	for e in model.alive(team):
		if e.counts:
			total += 1
	return total

func simulate_matchup(blue_id: String, red_id: String, seed: int) -> Dictionary:
	var blue: Array[Dictionary] = current_board(blue_id)
	var red: Array[Dictionary] = current_board(red_id)
	if blue.is_empty() or red.is_empty():
		return {"result": "DRAW" if blue.is_empty() and red.is_empty() else ("LOSS" if blue.is_empty() else "WIN"), "blue_survivors": blue.size(), "red_survivors": red.size()}
	var units: Array[UnitData] = []
	for i in range(blue.size()):
		var u: Dictionary = blue[i]
		units.append(UnitData.new("%s#%d" % [u.id, i], str(u.id), "Common", int(u.stars), int(u.x), int(u.y)))
	var model: CombatModel = CombatModel.new(seed)
	model.star_stats = evolution.get("star_stats", {})
	model.star_no_merge = evolution.get("no_merge", [])
	model.star_max_stars = int(evolution.get("max_stars", 3))
	model.setup(units, red)
	model.run_until_finished(CombatData.LIMIT)
	return {"result": model.result if model.finished else "DRAW", "blue_survivors": survivors(model, 0), "red_survivors": survivors(model, 1)}

func _record(id: String, opponent_id: String, name: String, result: String, damage: int) -> void:
	var p: Dictionary = player(id)
	p.life = int(p.life) - damage
	p.history.append({"id": opponent_id, "name": name, "result": result, "damage": damage, "stage": stage})
	if opponent_id != "pve":
		p.opponents[opponent_id] = int(p.opponents.get(opponent_id, 0)) + 1

func _mirror(result: String) -> String:
	return "LOSS" if result == "WIN" else ("WIN" if result == "LOSS" else "DRAW")

func resolve_round(result: String, enemy_survivors: int, player_survivors: int) -> Dictionary:
	if _resolved or current_opponent.is_empty() or game_over:
		return _last_resolution.duplicate(true)
	_resolved = true
	players[0].level = self_level
	var id: String = str(current_opponent.opponent_id)
	var ghost: bool = bool(current_opponent.ghost)
	var damage: int = 0 if result == "WIN" else round_damage(stage, enemy_survivors)
	var bot_damage: Dictionary = {}
	_record("self", "ghost-" + id if ghost else id, str(current_opponent.opponent_name), result, damage)
	if id != "pve" and not ghost:
		var amount: int = 0 if result == "LOSS" else round_damage(stage, player_survivors)
		_record(id, "self", str(players[0].name), _mirror(result), amount)
		bot_damage[id] = amount
	for i in range(pending_matchups.size()):
		var pair: Dictionary = pending_matchups[i]
		var a: String = str(pair.blue)
		var b: String = str(pair.red)
		var is_ghost: bool = bool(pair.ghost)
		if a == "self" or (b == "self" and not is_ghost):
			continue
		var sim: Dictionary = simulate_matchup(a, b, int(config.bots.sim_seed) + stage * 100 + i)
		var blue_result: String = str(sim.result)
		var blue_damage: int = 0 if blue_result == "WIN" else round_damage(stage, int(sim.red_survivors))
		_record(a, "ghost-" + b if is_ghost else b, str(player(b).name), blue_result, blue_damage)
		bot_damage[a] = blue_damage
		if not is_ghost:
			var red_damage: int = 0 if blue_result == "LOSS" else round_damage(stage, int(sim.blue_survivors))
			_record(b, a, str(player(a).name), _mirror(blue_result), red_damage)
			bot_damage[b] = red_damage
	var deaths: Array[String] = rank_players()
	_last_resolution = {"self_damage": damage, "bot_damage": bot_damage, "deaths": deaths, "game_over": game_over, "self_rank": self_rank()}
	return _last_resolution.duplicate(true)

func rank_players() -> Array[String]:
	var living: Array[Dictionary] = []
	for p in players:
		if bool(p.alive):
			living.append(p)
	living.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.life) != int(b.life):
			return int(a.life) > int(b.life)
		if int(a.level) != int(b.level):
			return int(a.level) > int(b.level)
		if bool(a.is_self) != bool(b.is_self):
			return bool(a.is_self)
		return players.find(a) < players.find(b))
	var deaths: Array[String] = []
	for i in range(living.size()):
		var p: Dictionary = living[i]
		p.rank = i + 1
		if int(p.life) <= 0:
			p.alive = false
			deaths.append(str(p.id))
	game_over = alive_count() <= 1 or not bool(players[0].alive)
	return deaths

func hud_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for p in players:
		var results: Array[String] = []
		var letters: PackedStringArray = []
		var history: Array = p.history
		for i in range(maxi(0, history.size() - 5), history.size()):
			var result: String = str(history[i].result)
			results.append(result)
			letters.append(result.left(1))
		var life: int = maxi(0, int(p.life)) if bool(p.alive) else 0
		var tooltip: String = "%s  Lvl %d  HP %d" % [p.name, p.level, life]
		if not bool(p.alive):
			tooltip += " (eliminated)"
		tooltip += "\nLast: " + ("-" if letters.is_empty() else " ".join(letters))
		entries.append({"id": str(p.id), "name": str(p.name), "species": str(p.species), "life": life, "alive": bool(p.alive), "is_self": bool(p.is_self), "rank": int(p.rank), "level": int(p.level), "last_results": results, "tooltip": tooltip})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.rank) < int(b.rank))
	return entries

func final_standings() -> Array[Dictionary]:
	return hud_entries()

func is_game_over() -> bool:
	return game_over

func self_rank() -> int:
	return int(players[0].rank)

func self_life() -> int:
	return int(players[0].life)

func set_self_life(value: int) -> void:
	players[0].life = value

func add_self_life(amount: int) -> void:
	set_self_life(self_life() + amount)
