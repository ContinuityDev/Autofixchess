extends RefCounted
class_name PveModel

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
signal rewards_rolled(stage: int, grant: Array, proposition: Array)
signal rewards_resolved(summary: Dictionary)
signal choice_opened(options: Array)
signal choice_closed(item_id: String, auto: bool)

var config: Dictionary
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var given: Array[String] = []
var active_stage: int = 0
var marowak: bool = false
var pending_grant: Array[String] = []
var pending_proposition: Array[String] = []
var choice_stage: int = 0
var choice_options: Array[String] = []
var history: Array[Dictionary] = []

func _init(seed: int = 1, p_config: Dictionary = {}) -> void:
	config = PveData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	reset(seed)

func reset(seed: int) -> void:
	rng.seed = seed
	given.clear()
	history.clear()
	choice_stage = 0
	choice_options.clear()
	cancel_stage()

func enabled() -> bool:
	return not config.is_empty()

func is_pve_stage(stage: int) -> bool:
	return PveData.is_pve_stage(config, stage)

func stage_info(stage: int) -> Dictionary:
	return PveData.stage_info(config, stage)

func _pick_one(pool: Array[String]) -> String:
	return pool[rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else ""

func _pick_n(pool: Array[String], n: int) -> Array[String]:
	var copy: Array[String] = pool.duplicate()
	var count: int = mini(n, copy.size())
	for i in range(count):
		var j: int = rng.randi_range(i, copy.size() - 1)
		var tmp: String = copy[i]
		copy[i] = copy[j]
		copy[j] = tmp
	var out: Array[String] = []
	out.assign(copy.slice(0, count))
	return out

func _pick_weighted(pool: Array[String], weights: Array[int]) -> String:
	var total: int = 0
	for w in weights:
		total += w
	if total <= 0:
		return ""
	var roll: int = rng.randi_range(0, total - 1)
	for i in range(pool.size()):
		if roll < weights[i]:
			return pool[i]
		roll -= weights[i]
	return ""

func _filtered(rule: Dictionary) -> Array[String]:
	var pool: Array[String] = PveData.pool(config, str(rule.get("pool", "")))
	if not bool(rule.get("exclude_given", false)):
		return pool
	var unseen: Array[String] = []
	for id in pool:
		if not given.has(id):
			unseen.append(id)
	return pool if unseen.is_empty() else unseen

func begin_stage(stage: int, p_marowak: bool = false) -> Dictionary:
	cancel_stage()
	if not is_pve_stage(stage):
		return {}
	active_stage = stage
	marowak = p_marowak
	var rewards: Dictionary = stage_info(stage).rewards
	var grant: Variant = rewards.grant
	if grant != null:
		var count: int = int(grant.count)
		match str(grant.mode):
			"fixed":
				pending_grant.assign(grant.fixed)
			"random":
				var pool: Array[String] = _filtered(grant)
				for i in range(count):
					pending_grant.append(_pick_one(pool))
			"weighted":
				var pool: Array[String] = _filtered(grant)
				var weights: Array[int] = []
				for id in pool:
					weights.append(int(grant.weight_seen) if given.has(id) else int(grant.weight_unseen))
				for i in range(count):
					pending_grant.append(_pick_weighted(pool, weights))
		if bool(grant.get("track_given", false)):
			given.append_array(pending_grant)
	var proposition: Variant = rewards.proposition
	if proposition != null:
		for group in proposition.groups:
			var pool: Array[String] = _filtered(group)
			if bool(group.get("distinct", false)):
				for id in pending_proposition:
					pool.erase(id)
			pending_proposition.append_array(_pick_n(pool, int(group.count)))
	var extra: Variant = rewards.marowak_extra
	if marowak and extra != null:
		if extra.has("fixed"):
			for id in extra.fixed:
				pending_grant.append(str(id))
		else:
			var pool: Array[String] = PveData.pool(config, str(extra.pool))
			for i in range(int(extra.count)):
				pending_grant.append(_pick_one(pool))
	var result: Dictionary = {"stage": stage, "grant": pending_grant.duplicate(), "proposition": pending_proposition.duplicate()}
	rewards_rolled.emit(stage, pending_grant.duplicate(), pending_proposition.duplicate())
	return result

func cancel_stage() -> void:
	active_stage = 0
	marowak = false
	pending_grant.clear()
	pending_proposition.clear()

func resolve(result: String, inventory: InventoryModel) -> Dictionary:
	if has_open_choice():
		auto_pick(inventory)
	var stage: int = active_stage
	var rewarded: bool = result == "WIN" and stage > 0
	var granted: Array[String] = []
	var proposition: Array[String] = []
	if rewarded:
		granted.assign(pending_grant)
		proposition.assign(pending_proposition)
	cancel_stage()
	if rewarded:
		inventory.give_back_all(granted)
		if not proposition.is_empty():
			choice_stage = stage
			choice_options.assign(proposition)
			choice_opened.emit(choice_options.duplicate())
	var summary: Dictionary = {"stage": stage, "result": result, "rewarded": rewarded, "granted": granted, "proposition": proposition, "choice_open": has_open_choice()}
	history.append(summary.duplicate(true))
	rewards_resolved.emit(summary.duplicate(true))
	return summary

func has_open_choice() -> bool:
	return not choice_options.is_empty()

func _close_choice(index: int, inventory: InventoryModel, automatic: bool) -> String:
	if not has_open_choice() or index < 0 or index >= choice_options.size():
		return ""
	var id: String = choice_options[index]
	choice_stage = 0
	choice_options.clear()
	inventory.give_back(id)
	choice_closed.emit(id, automatic)
	return id

func pick(index: int, inventory: InventoryModel) -> String:
	return _close_choice(index, inventory, false)

func auto_pick(inventory: InventoryModel) -> String:
	if not has_open_choice():
		return ""
	return _close_choice(rng.randi_range(0, choice_options.size() - 1), inventory, true)

static func complete_round_neutral(economy: EconomyModel) -> int:
	var saved: int = economy.streak_value
	var before: int = economy.board.gold
	economy.streak_value = 0
	economy.complete_round()
	economy.streak_value = saved
	return economy.board.gold - before
