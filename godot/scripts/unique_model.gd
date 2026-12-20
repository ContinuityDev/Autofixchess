extends RefCounted
class_name UniqueModel

# Stage 10 unique pick, following PAC core/pools.ts assignUniquePropositions:
# `count` (6) propositions; slot i prefers a candidate with portal synergy i, falls back to any
# candidate, never repeats a proposition. PAC's Kecleon substitution (1/400) and regional/alt-form
# swaps are not ported in U1 (Kecleon and regional uniques are not in the U1 set).

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
const REASON_PICK = "pick"
const REASON_AUTO = "auto"
const REASON_FORCED = "forced"

var config: Dictionary
var rng := RandomNumberGenerator.new()
var open := false
var offered_stage := -1
var offers: Array[String] = []
var symbols: Array[String] = []
var history: Array[Dictionary] = []
var done_stages: Array[int] = []

func _init(seed: int = 1, p_config: Dictionary = {}) -> void:
	config = p_config
	rng.seed = seed

func stage() -> int:
	return int(config.get("pick", {}).get("stage", 10)) if not config.is_empty() else 10

func count() -> int:
	return int(config.get("pick", {}).get("count", 6)) if not config.is_empty() else 6

func is_open() -> bool:
	return open

func is_pick_stage(round_number: int) -> bool:
	return not config.is_empty() and round_number == stage() and not done_stages.has(round_number)

static func propositions(c: Dictionary, portal_synergies: Array, p_rng: RandomNumberGenerator) -> Array[String]:
	var result: Array[String] = []
	if c.is_empty() or p_rng == null:
		return result
	var all: Array[String] = UniqueData.order(c)
	var n := int(c.pick.get("count", 6))
	var wanted_list: Array = portal_synergies.duplicate()
	if wanted_list.size() > n:
		var kept: Array = []
		var pool_copy: Array = wanted_list.duplicate()
		for i in range(n):
			var j := p_rng.randi_range(0, pool_copy.size() - 1)
			kept.append(pool_copy[j])
			pool_copy.remove_at(j)
		wanted_list = kept
	for i in range(n):
		var wanted: String = str(wanted_list[i]) if i < wanted_list.size() else ""
		var candidates: Array[String] = []
		if wanted != "":
			for sid in all:
				if not result.has(sid) and (c.species[sid].types as Array).has(wanted):
					candidates.append(sid)
		if candidates.is_empty():
			for sid in all:
				if not result.has(sid):
					candidates.append(sid)
		if candidates.is_empty():
			break
		result.append(candidates[p_rng.randi_range(0, candidates.size() - 1)])
	return result

func begin(round_number: int, portal_synergies: Array) -> bool:
	if open or not is_pick_stage(round_number):
		return false
	symbols.clear()
	for s in portal_synergies:
		symbols.append(str(s))
	offers = propositions(config, symbols, rng)
	if offers.is_empty():
		return false
	open = true
	offered_stage = round_number
	return true

func pick(index: int, reason: String = REASON_PICK) -> Dictionary:
	if not open or index < 0 or index >= offers.size():
		return {}
	var result: Dictionary = {"stage": offered_stage, "index": index, "species": offers[index], "offers": offers.duplicate(), "symbols": symbols.duplicate(), "reason": reason}
	open = false
	done_stages.append(offered_stage)
	history.append(result.duplicate(true))
	offers = []
	return result

func auto_pick(reason: String = REASON_AUTO) -> Dictionary:
	if not open or offers.is_empty():
		return {}
	return pick(rng.randi_range(0, offers.size() - 1), reason)
