extends RefCounted
class_name StageTimerModel

const PHASE_PICK = "PICK"
const PHASE_FIGHT = "FIGHT"
const PHASE_POST_FIGHT = "POST_FIGHT"
const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1

signal phase_changed(phase: String, stage: int)
signal pick_expired
signal post_fight_expired

var config: Dictionary
var stage: int = 1
var phase: String = PHASE_PICK
var remaining: float = 0.0
var total: float = 0.0
var timed_out: bool = false
var fight_result: String = ""
var _paused: Dictionary = {}
var _expired: bool = false
var _bar_fraction: float = 0.0

func _init(p_config: Dictionary = {}) -> void:
	config = StagesData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	if not config.is_empty() and not StagesData.validate(config):
		config = {}

func enabled() -> bool:
	return not config.is_empty()

func begin_pick(p_stage: int) -> void:
	stage = p_stage
	phase = PHASE_PICK
	total = StagesData.pick_seconds(config, stage)
	remaining = total
	timed_out = false
	fight_result = ""
	_expired = false
	_bar_fraction = 1.0
	phase_changed.emit(phase, stage)

func begin_fight() -> void:
	if phase == PHASE_FIGHT:
		return
	phase = PHASE_FIGHT
	total = StagesData.fight_seconds(config)
	remaining = total
	timed_out = false
	fight_result = ""
	_expired = false
	_bar_fraction = 1.0
	phase_changed.emit(phase, stage)

func sync_fight(elapsed_ms: int) -> void:
	if phase != PHASE_FIGHT:
		return
	remaining = clampf(total - float(elapsed_ms) / 1000.0, 0.0, total)
	_bar_fraction = fraction()

func finish_fight(result: String, elapsed_ms: int) -> void:
	if phase != PHASE_FIGHT:
		return
	sync_fight(elapsed_ms)
	timed_out = elapsed_ms >= roundi(total * 1000.0)
	fight_result = result
	phase = PHASE_POST_FIGHT
	total = float(config.get("post_fight_return_seconds", 0))
	remaining = total
	_expired = false
	phase_changed.emit(phase, stage)

func advance(dt: float) -> String:
	if not is_finite(dt) or dt <= 0.0 or is_paused() or phase == PHASE_FIGHT or (phase == PHASE_POST_FIGHT and total <= 0.0) or _expired:
		return ""
	remaining = maxf(0.0, remaining - dt)
	if phase == PHASE_PICK:
		_bar_fraction = fraction()
	if remaining > 0.0:
		return ""
	_expired = true
	if phase == PHASE_PICK:
		pick_expired.emit()
		return "pick_expired"
	post_fight_expired.emit()
	return "post_fight_expired"

func request_ready() -> bool:
	if not _can_ready():
		return false
	remaining = 0.0
	_bar_fraction = 0.0
	_expired = true
	pick_expired.emit()
	return true

func _can_ready() -> bool:
	return phase == PHASE_PICK and not is_paused() and not _expired

func set_paused(reason: String, on: bool) -> void:
	if on:
		_paused[reason] = true
	else:
		_paused.erase(reason)

func is_paused() -> bool:
	return not _paused.is_empty()

func pause_reasons() -> Array[String]:
	var reasons: Array[String] = []
	reasons.assign(_paused.keys())
	reasons.sort()
	return reasons

func fraction() -> float:
	if phase == PHASE_POST_FIGHT:
		return _bar_fraction
	return clampf(remaining / total, 0.0, 1.0) if total > 0.0 else 0.0

func is_low() -> bool:
	return phase in [PHASE_PICK, PHASE_FIGHT] and total > 0.0 and remaining <= float(config.get("low_time_seconds", 5))

func countdown_text() -> String:
	return "Done" if phase == PHASE_POST_FIGHT and total == 0.0 else "%ds" % ceili(remaining)

func phase_text() -> String:
	return "RESULT" if phase == PHASE_POST_FIGHT else phase

func snapshot() -> Dictionary:
	return {"enabled": enabled(), "ready_key": str(config.get("ready_key", "R")), "stage": stage, "phase": phase, "phase_text": phase_text(), "countdown_text": countdown_text(), "remaining": remaining, "total": total, "fraction": fraction(), "low": is_low(), "paused": is_paused(), "pause_reasons": pause_reasons(), "timed_out": timed_out, "can_ready": _can_ready(), "badges": StagesData.badges(config, stage)}
