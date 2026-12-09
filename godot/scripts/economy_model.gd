extends RefCounted
class_name EconomyModel

var board: BoardModel
var config: Dictionary
var xp := 0
var round_number: int
var streak_value := 0
var streak_type := ""

func _init(p_board: BoardModel, p_config: Dictionary = {}) -> void:
	board = p_board
	config = EconomyData.load_config() if p_config.is_empty() else p_config
	if config.is_empty():
		return
	board.gold = int(config.starting_gold)
	board.set_level(int(config.starting_level))
	round_number = int(config.starting_round)

func max_level() -> int:
	return int(config.max_level)

func xp_needed() -> int:
	if board.level >= max_level():
		return 0
	return int(config.xp.to_next_level[str(board.level)])

func add_xp(amount: int) -> void:
	xp += maxi(0, amount)
	while board.level < max_level() and xp >= xp_needed():
		xp -= xp_needed()
		board.set_level(board.level + 1)
	if board.level >= max_level():
		xp = 0

func can_buy_xp() -> bool:
	return (board.phase == BoardModel.PHASE_PICK and board.level < max_level()
		and board.gold >= int(config.xp.buy_cost))

func buy_xp() -> bool:
	if not can_buy_xp():
		return false
	board.gold -= int(config.xp.buy_cost)
	add_xp(int(config.xp.buy_amount))
	return true

func manual_level(delta: int) -> void:
	if board.phase != BoardModel.PHASE_PICK:
		return
	var old_level := board.level
	board.set_level(clampi(old_level + delta, int(config.starting_level), max_level()))
	if old_level != board.level:
		xp = 0

func record_result(result: String) -> void:
	# Main calls once when a result becomes known, before round income.
	if result != "WIN" and result != "LOSS":
		return
	if result == "WIN":
		board.gold += int(config.income.win_bonus)
	if streak_type == result:
		streak_value += 1
	else:
		streak_type = result
		streak_value = 0

func interest() -> int:
	return mini(int(config.income.max_interest), floori(float(board.gold) / float(config.income.interest_per_gold)))

func streak_bonus() -> int:
	return mini(int(config.income.max_streak_bonus), streak_value)

func income() -> int:
	return int(config.income.base) + interest() + streak_bonus()

func complete_round() -> void:
	board.gold += income()
	add_xp(int(config.xp.per_round))
	round_number += 1
