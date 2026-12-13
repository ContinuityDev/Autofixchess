extends RefCounted
class_name BerryModel

var config: Dictionary = {}
var rng := RandomNumberGenerator.new()
var tree_types: Array[String] = []
var stages: Array[int] = []
var pouch: Array[String] = []
var held: Dictionary = {}

func _init(seed: int, p_config: Dictionary) -> void:
	config = p_config
	rng.seed = seed
	var pool: Array = (config.trees.pool as Array).duplicate()
	for i in range(int(config.trees.count)):
		var idx := rng.randi_range(0, pool.size() - 1)
		tree_types.append(str(pool[idx]))
		pool.remove_at(idx)
		stages.append(int(config.trees.start_stage))

func capacity() -> int:
	return int(config.pouch_capacity)

func unlocked_count(grass: int) -> int:
	var n := 0
	for c in config.trees.unlock_grass_counts:
		if grass >= int(c):
			n += 1
	return mini(n, int(config.trees.count))

func is_unlocked(i: int, grass: int) -> bool:
	return i >= 0 and i < unlocked_count(grass)

func is_golden(grass: int) -> bool:
	return grass >= int(config.trees.golden_min_grass_count)

func berry_of(i: int, grass: int) -> String:
	if i < 0 or i >= tree_types.size():
		return ""
	return str(config.trees.golden_types[i]) if is_golden(grass) else tree_types[i]

func is_ripe(i: int) -> bool:
	return i >= 0 and i < stages.size() and stages[i] >= int(config.trees.ripe_stage)

func on_stage_start(grass: int) -> void:
	for i in range(unlocked_count(grass)):
		stages[i] = mini(int(config.trees.max_stage), stages[i] + 1)

func can_pick(i: int, grass: int) -> bool:
	return is_unlocked(i, grass) and is_ripe(i) and pouch.size() < capacity()

func pick(i: int, grass: int) -> String:
	if not can_pick(i, grass):
		return ""
	var b := berry_of(i, grass)
	stages[i] = 0
	pouch.append(b)
	return b

func feed(slot: int, unit_id: String) -> bool:
	if slot < 0 or slot >= pouch.size() or unit_id.is_empty():
		return false
	var b := pouch[slot]
	pouch.remove_at(slot)
	if held.has(unit_id):
		pouch.insert(slot, str(held[unit_id]))
	held[unit_id] = b
	return true

func unfeed(unit_id: String) -> bool:
	if not held.has(unit_id):
		return false
	var b := str(held[unit_id])
	held.erase(unit_id)
	if pouch.size() < capacity():
		pouch.append(b)
		return true
	return false

func reconcile(unit_ids: Array) -> Array[String]:
	var dropped: Array[String] = []
	var keys: Array = held.keys()
	keys.sort()
	for id in keys:
		if not unit_ids.has(id):
			if not unfeed(str(id)):
				dropped.append(str(id))
	return dropped

func consume(unit_id: String) -> void:
	held.erase(unit_id)

func snapshot() -> Dictionary:
	return {"tree_types": tree_types.duplicate(), "stages": stages.duplicate(), "pouch": pouch.duplicate(), "held": held.duplicate()}
