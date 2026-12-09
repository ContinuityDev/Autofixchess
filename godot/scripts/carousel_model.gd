extends RefCounted
class_name CarouselModel

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
const PHASE_IDLE = "idle"
const PHASE_ACTIVE = "active"
const PHASE_DONE = "done"
const REASON_COMPLETE = "complete"
const REASON_TIMEOUT = "timeout"
const REASON_FORCED = "forced"

signal started(stage: int, item_ids: Array)
signal turn_changed(player_id: String, is_self: bool)
signal item_claimed(pick: Dictionary)
signal finished(result: Dictionary)

var config: Dictionary
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var phase: String = PHASE_IDLE
var stage: int = 0
var items: Array[Dictionary] = []
var participants: Array[Dictionary] = []
var turn: int = 0
var picks: Array[Dictionary] = []
var remaining: float = 0.0
var total: float = 0.0
var elapsed: float = 0.0
var step_elapsed: float = 0.0
var last_reject: String = ""
var last_result: Dictionary = {}
var history: Array[Dictionary] = []
var _finish_reason: String = REASON_COMPLETE

func _init(seed: int = 1, p_config: Dictionary = {}) -> void:
	config = CarouselData.load_config() if p_config.is_empty() else (p_config.duplicate(true) if CarouselData.validate(p_config) else {})
	reset(seed)

func reset(seed: int) -> void:
	rng.seed = seed
	phase = PHASE_IDLE
	stage = 0
	items.clear()
	participants.clear()
	picks.clear()
	history.clear()
	last_result.clear()
	turn = 0
	remaining = 0.0
	total = 0.0
	elapsed = 0.0
	step_elapsed = 0.0
	last_reject = ""
	_finish_reason = REASON_COMPLETE

func enabled() -> bool:
	return not config.is_empty()

func is_carousel_stage(p_stage: int) -> bool:
	return CarouselData.is_carousel_stage(config,p_stage)

func is_active() -> bool:
	return phase == PHASE_ACTIVE

func is_done() -> bool:
	return phase == PHASE_DONE

static func entries_from_lobby(lobby: LobbyModel) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if lobby == null:
		return out
	for i in range(lobby.players.size()):
		var p: Dictionary = lobby.players[i]
		if bool(p.alive):
			out.append({"id":str(p.id),"name":str(p.name),"species":str(p.species),"life":maxi(0,int(p.life)),"level":int(p.level),"index":i,"is_self":bool(p.is_self)})
	return out

func item_count(p_stage: int, alive: int) -> int:
	return CarouselData.item_count(config,p_stage,alive)

func duration(p_stage: int, alive: int) -> float:
	return CarouselData.duration(config,p_stage,alive)

func roll_items(p_stage: int, alive: int) -> Array[String]:
	var out: Array[String] = []
	if not enabled():
		return out
	var crafted: bool = CarouselData.is_crafted_stage(config,p_stage)
	var rules: Dictionary = config.items
	var max_copies: int = int(rules.crafted_max_copies if crafted else rules.components_max_copies)
	var pool: Array[String] = CarouselData.pool(config,"crafted" if crafted else "components")
	for j in range(item_count(p_stage,alive)):
		var id: String = ""
		var tries: int = 0
		while true:
			id = pool[rng.randi_range(0,pool.size()-1)]
			tries += 1
			if out.count(id) < max_copies or tries >= int(rules.max_attempts):
				break
		out.append(id)
	if crafted:
		var stones: Array[String] = CarouselData.pool(config,"stones")
		var plain: Array[String] = CarouselData.pool(config,"crafted_no_stones")
		var count: int = 0
		for id in out:
			if id in stones:
				count += 1
		while count > int(rules.max_stones):
			for i in range(out.size()):
				if out[i] in stones:
					out[i] = plain[rng.randi_range(0,plain.size()-1)]
					count -= 1
					break
	elif rng.randf() < float(rules.fossil_chance):
		var fossil: Array[String] = CarouselData.pool(config,"fossil_extra")
		out.append(fossil[rng.randi_range(0,fossil.size()-1)])
	for i in range(out.size()-1,0,-1):
		var j: int = rng.randi_range(0,i)
		var tmp: String = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out

func turn_order(entries: Array, p_stage: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(entries.size()):
		var entry: Dictionary = entries[i].duplicate(true)
		entry["index"] = int(entry.get("index",i))
		out.append(entry)
	out.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if int(a.life) != int(b.life):
			return int(a.life) < int(b.life)
		if int(a.level) != int(b.level):
			return int(a.level) < int(b.level)
		return int(a.index) > int(b.index))
	if p_stage < int(config.get("rules",{}).get("flat_release_below_stage",5)):
		for i in range(out.size()):
			if bool(out[i].is_self):
				var entry: Dictionary = out.pop_at(i)
				out.push_front(entry)
				break
	return out

func begin(p_stage: int, entries: Array) -> bool:
	if not enabled() or is_active() or not is_carousel_stage(p_stage) or entries.is_empty():
		return false
	items.clear()
	picks.clear()
	last_result.clear()
	stage = p_stage
	participants = turn_order(entries,p_stage)
	turn = 0
	elapsed = 0.0
	step_elapsed = 0.0
	total = duration(stage,entries.size())
	remaining = total
	last_reject = ""
	_finish_reason = REASON_COMPLETE
	var ids: Array[String] = roll_items(stage,entries.size())
	for i in range(ids.size()):
		items.append({"index":i,"id":ids[i],"owner":""})
	phase = PHASE_ACTIVE
	started.emit(stage,ids.duplicate())
	_emit_turn()
	return true

func current_entry() -> Dictionary:
	return participants[turn] if is_active() and turn < participants.size() else {}

func is_player_turn() -> bool:
	return bool(current_entry().get("is_self",false))

func player_position() -> int:
	for i in range(participants.size()):
		if bool(participants[i].is_self):
			return i
	return -1

func turns_before_player() -> int:
	return maxi(0,player_position()-turn) if is_active() else 0

func player_has_picked() -> bool:
	for p in picks:
		if bool(p.is_self):
			return true
	return false

func free_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(items.size()):
		if str(items[i].owner).is_empty():
			out.append(i)
	return out

func item_id(index: int) -> String:
	return str(items[index].id) if index >= 0 and index < items.size() else ""

func owner_of(index: int) -> String:
	return str(items[index].owner) if index >= 0 and index < items.size() else ""

func pick(index: int) -> String:
	if not is_active():
		last_reject = "inactive"
	elif not is_player_turn():
		last_reject = "not_your_turn"
	elif index < 0 or index >= items.size():
		last_reject = "bad_index"
	elif not owner_of(index).is_empty():
		last_reject = "taken"
	else:
		last_reject = ""
		return str(_claim(index,false).item)
	return ""

func _emit_turn() -> void:
	var entry: Dictionary = current_entry()
	turn_changed.emit(str(entry.id),bool(entry.is_self))

func _claim(index: int, automatic: bool) -> Dictionary:
	var entry: Dictionary = current_entry()
	items[index]["owner"] = str(entry.id)
	var p: Dictionary = {"order":turn,"player_id":str(entry.id),"name":str(entry.name),"species":str(entry.species),"is_self":bool(entry.is_self),"item_index":index,"item":item_id(index),"auto":automatic}
	picks.append(p)
	item_claimed.emit(p.duplicate(true))
	turn += 1
	step_elapsed = 0.0
	if turn >= participants.size() or free_indices().is_empty():
		_finish(_finish_reason)
	else:
		_emit_turn()
	return p.duplicate(true)

func _random_claim() -> Dictionary:
	var free: Array[int] = free_indices()
	return _claim(free[rng.randi_range(0,free.size()-1)],is_player_turn())

func advance(seconds: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not is_active() or not is_finite(seconds) or seconds <= 0:
		return events
	elapsed += seconds
	remaining = maxf(0.0,remaining-seconds)
	if not is_player_turn():
		step_elapsed += seconds
		var step: float = float(config.timing.bot_step_seconds)
		while is_active() and not is_player_turn() and step_elapsed + 1e-9 >= step:
			var carry: float = maxf(0.0,step_elapsed-step)
			events.append(_random_claim())
			if is_active() and not is_player_turn():
				step_elapsed = carry
	if is_active() and remaining <= 0:
		var before: int = picks.size()
		finish_now(REASON_TIMEOUT)
		for i in range(before,picks.size()):
			events.append(picks[i].duplicate(true))
	return events

func finish_now(reason: String = REASON_FORCED) -> Dictionary:
	if not is_active():
		return {}
	_finish_reason = reason
	while is_active():
		_random_claim()
	return result()

func _finish(reason: String) -> void:
	phase = PHASE_DONE
	var ids: Array[String] = []
	var leftover: Array[String] = []
	for item in items:
		ids.append(str(item.id))
		if str(item.owner).is_empty():
			leftover.append(str(item.id))
	var player_item: String = ""
	var player_index: int = -1
	var player_auto: bool = false
	for p in picks:
		if bool(p.is_self):
			player_item = str(p.item)
			player_index = int(p.item_index)
			player_auto = bool(p.auto)
	last_result = {"stage":stage,"reason":reason,"alive":participants.size(),"items":ids,"picks":picks.duplicate(true),"player_item":player_item,"player_item_index":player_index,"player_auto":player_auto,"duration":total,"elapsed":elapsed,"leftover":leftover}
	history.append(last_result.duplicate(true))
	finished.emit(last_result.duplicate(true))

func fraction() -> float:
	return clampf(remaining/total,0.0,1.0) if total > 0 else 0.0

func is_low() -> bool:
	return is_active() and remaining <= float(config.timing.low_seconds)

func countdown_text() -> String:
	return "%ds" % ceili(remaining)

func status_text() -> String:
	if is_done():
		var id: String = str(last_result.get("player_item",""))
		return "Carousel finished" if id.is_empty() else "You took %s" % ItemData.name_of(id)
	if not is_active():
		return ""
	if is_player_turn():
		return "Your turn: pick an item"
	var name: String = str(current_entry().name)
	if not player_has_picked():
		return "%s is choosing... (%d before you)" % [name,turns_before_player()]
	return "%s is choosing..." % name

func result() -> Dictionary:
	return last_result.duplicate(true)
