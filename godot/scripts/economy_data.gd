extends RefCounted
class_name EconomyData

const PATH := "res://data/economy.json"

static func load_config() -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if raw is Dictionary and validate(raw):
		return raw
	push_error("Invalid economy configuration: " + PATH)
	return {}

static func _integer(value: Variant, minimum: int = 0) -> bool:
	return (value is int or value is float) and value >= minimum and float(value) == floorf(float(value))

static func _fields(data: Dictionary, keys: Array, minimum: int = 0) -> bool:
	for key in keys:
		if not _integer(data.get(key), minimum):
			return false
	return true

static func validate(data: Dictionary) -> bool:
	if not _fields(data, ["shop_size", "starting_level", "max_level", "starting_round", "copies_per_star"], 1):
		return false
	if not _fields(data, ["refresh_cost", "starting_gold"]):
		return false
	# The existing board supports levels 2–9; keep economy within that range.
	if int(data.starting_level) < 2 or int(data.max_level) > BoardModel.MAX_LEVEL or data.starting_level > data.max_level:
		return false
	if not data.get("tiers") is Array:
		return false
	var tiers: Array = data.tiers
	if tiers.is_empty():
		return false
	for key in ["unit_tiers", "buy_cost_by_tier", "pool_copies_by_tier", "tier_colors", "tier_odds_by_level", "income", "xp"]:
		if not data.get(key) is Dictionary:
			return false
	if not _fields(data.buy_cost_by_tier, tiers) or not _fields(data.pool_copies_by_tier, tiers):
		return false
	var seen := {}
	for tier in tiers:
		if not tier is String or tier == "Special" or seen.has(tier):
			return false
		seen[tier] = true
		var color: Variant = data.tier_colors.get(tier)
		if not color is String or not Color.html_is_valid(color):
			return false
	for species in data.unit_tiers:
		if not species is String or species.is_empty():
			return false
		var tier: Variant = data.unit_tiers[species]
		if tier != "Special" and not tiers.has(tier):
			return false
	if not _fields(data.income, ["base", "max_interest", "win_bonus", "max_streak_bonus"]):
		return false
	if not _fields(data.income, ["interest_per_gold"], 1):
		return false
	if not _fields(data.xp, ["buy_cost", "buy_amount", "per_round"]):
		return false
	if not data.xp.get("to_next_level") is Dictionary:
		return false
	for level in range(int(data.starting_level), int(data.max_level) + 1):
		var odds: Variant = data.tier_odds_by_level.get(str(level))
		if not odds is Array or odds.size() != tiers.size():
			return false
		var total := 0.0
		for chance in odds:
			if not (chance is int or chance is float) or chance < 0 or chance > 1:
				return false
			total += float(chance)
		if not is_equal_approx(total, 1.0):
			return false
		if level < int(data.max_level) and not _integer(data.xp.to_next_level.get(str(level)), 1):
			return false
	return true
