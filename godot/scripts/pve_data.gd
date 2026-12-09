extends RefCounted
class_name PveData

const PATH = "res://data/pve_stages.json"
const STAT_KEYS = ["hp", "atk", "defense", "special_defense", "ap", "speed", "pp"]
const POOL_KEYS = ["components", "components_plus_fossil", "crafted", "crafted_with_stones"]
const RULES = {"streak_changes": false, "win_gold": 0, "base_income": true, "interest": true, "streak_bonus": false, "reward_on": "WIN", "auto_pick_on_fight_start": true, "inventory_overflow": "allow"}

static func _whole(value: Variant, low: int = -2147483648, high: int = 2147483647) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floor(float(value)) == float(value) and float(value) >= low and float(value) <= high

static func _text(value: Variant) -> bool:
	return value is String and not value.is_empty()

static func _items(value: Variant, minimum: int, maximum: int, allow_looplet: bool = true) -> bool:
	if not value is Array or value.size() < minimum or value.size() > maximum:
		return false
	for id in value:
		if not _text(id) or not ItemData.has_item(str(id)) or (not allow_looplet and str(id) == "looplet"):
			return false
	return true

static func _pool_ref(rule: Dictionary, pools: Dictionary) -> bool:
	return _text(rule.get("pool")) and pools.has(str(rule.pool))

static func _optional_flags(rule: Dictionary, flags: Array) -> bool:
	for flag in flags:
		if rule.has(flag) and not rule[flag] is bool:
			return false
	return true

static func _rewards(value: Variant, pools: Dictionary) -> bool:
	if not value is Dictionary or not value.has("grant") or not value.has("proposition") or not value.has("marowak_extra"):
		return false
	var grant: Variant = value.grant
	var proposition: Variant = value.proposition
	var extra: Variant = value.marowak_extra
	if grant == null and proposition == null:
		return false
	if grant != null:
		if not grant is Dictionary or not _whole(grant.get("count"), 1, 4) or not _optional_flags(grant, ["track_given", "exclude_given"]):
			return false
		match str(grant.get("mode", "")):
			"fixed":
				if not _items(grant.get("fixed"), int(grant.count), int(grant.count)):
					return false
			"random", "weighted":
				if not _pool_ref(grant, pools):
					return false
				if grant.mode == "weighted" and (not _whole(grant.get("weight_seen"), 1) or not _whole(grant.get("weight_unseen"), 1)):
					return false
			_:
				return false
	if proposition != null:
		if not proposition is Dictionary or not _whole(proposition.get("size"), 3, 3) or not proposition.get("groups") is Array or proposition.groups.is_empty():
			return false
		var count: int = 0
		for group in proposition.groups:
			if not group is Dictionary or not _pool_ref(group, pools) or not _whole(group.get("count"), 1, 3) or not _optional_flags(group, ["exclude_given", "distinct"]):
				return false
			count += int(group.count)
		if count != 3:
			return false
	if extra != null:
		if not extra is Dictionary:
			return false
		if extra.has("fixed"):
			if not _items(extra.fixed, 1, 4):
				return false
		elif not _pool_ref(extra, pools) or not _whole(extra.get("count"), 1, 4):
			return false
	return true

static func validate(data: Variant) -> bool:
	if not data is Dictionary or not _whole(data.get("version"), 1, 1) or not _text(data.get("marowak_node")):
		return false
	var order: Variant = data.get("stages_order")
	var stages: Variant = data.get("stages")
	var pools: Variant = data.get("reward_pools")
	var rules: Variant = data.get("rules")
	if not order is Array or order.is_empty() or not stages is Dictionary or stages.size() != order.size() or not pools is Dictionary or not rules is Dictionary:
		return false
	for key in RULES:
		if not rules.has(key):
			return false
		if RULES[key] is bool and not rules[key] is bool:
			return false
		if key == "win_gold":
			if not _whole(rules[key], 0, 0):
				return false
			continue
		if rules[key] != RULES[key]:
			return false
	for key in POOL_KEYS:
		var ids: Variant = pools.get(key)
		if not _items(ids, 1, 2147483647):
			return false
		var seen: Dictionary = {}
		for id in ids:
			if seen.has(id) or (not ItemData.is_component(id) if key.begins_with("components") else not ItemData.is_crafted(id)):
				return false
			seen[id] = true
	# Extra pool names, if supplied, still must contain genuine item ids.
	for key in pools:
		if not _text(key) or not _items(pools[key], 1, 2147483647):
			return false
	var stats: Dictionary = CombatData.load_stats()
	var no_merge: Array = EvolutionData.load_config().get("no_merge", [])
	var previous: int = 0
	for n in order:
		if not _whole(n, 1) or int(n) <= previous or not stages.has(str(int(n))):
			return false
		previous = int(n)
		var entry: Variant = stages[str(previous)]
		if not entry is Dictionary or not _text(entry.get("pac_name")) or not _text(entry.get("name")) or str(entry.name).length() > 14 or not BotData.avatar_valid(entry.get("avatar")) or not entry.get("substitute") is bool:
			return false
		if not entry.get("enemies") is Array or entry.enemies.is_empty():
			return false
		var cells: Dictionary = {}
		for unit in entry.enemies:
			if not unit is Dictionary or not _text(unit.get("species")) or not _text(unit.get("pac")):
				return false
			var species: String = str(unit.species)
			if not stats.has(species) or not bool(stats[species].get("enabled", true)) or not bool(stats[species].get("counts", true)):
				return false
			if not _whole(unit.get("x"), 0, 7) or not _whole(unit.get("y"), 1, 3) or not _whole(unit.get("stars"), 1, 3) or (int(unit.stars) > 1 and species in no_merge):
				return false
			var cell: Vector2i = Vector2i(int(unit.x), int(unit.y))
			if cells.has(cell):
				return false
			cells[cell] = true
		for key in ["stat_boosts", "tuning_boosts"]:
			var boosts: Variant = entry.get(key)
			if not boosts is Dictionary:
				return false
			for stat in boosts:
				if stat not in STAT_KEYS or not _whole(boosts[stat]):
					return false
		if not entry.get("marowak_items") is Array or entry.marowak_items.size() > entry.enemies.size():
			return false
		for row in entry.marowak_items:
			if not _items(row, 0, 3, false):
				return false
		if not _rewards(entry.get("rewards"), pools):
			return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if validate(parsed):
			return parsed
	push_warning("Missing or invalid PvE configuration: " + path)
	return {}

static func stage_ids(config: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for n in config.get("stages_order", []):
		out.append(int(n))
	return out

static func is_pve_stage(config: Dictionary, stage: int) -> bool:
	return config.get("stages", {}).has(str(stage))

static func stage_info(config: Dictionary, stage: int) -> Dictionary:
	var entry: Dictionary = config.get("stages", {}).get(str(stage), {})
	return entry.duplicate(true)

static func pool(config: Dictionary, pool_name: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(config.get("reward_pools", {}).get(pool_name, []))
	return out

static func enemies(config: Dictionary, stage: int, marowak: bool = false) -> Array[Dictionary]:
	var entry: Dictionary = stage_info(config, stage)
	var out: Array[Dictionary] = []
	var rows: Array = entry.get("marowak_items", [])
	var board: Array = entry.get("enemies", [])
	for i in range(board.size()):
		var unit: Dictionary = board[i]
		var enemy: Dictionary = {"id": str(unit.species), "x": int(unit.x), "y": int(unit.y), "stars": int(unit.stars)}
		if marowak and i < rows.size() and not rows[i].is_empty():
			var ids: Array[String] = []
			ids.assign(rows[i])
			enemy["items"] = ids
		out.append(enemy)
	return out

static func lobby_rounds(config: Dictionary, marowak: bool = false) -> Dictionary:
	var out: Dictionary = {}
	for stage in stage_ids(config):
		var entry: Dictionary = stage_info(config, stage)
		out[str(stage)] = {"name": str(entry.name), "avatar": str(entry.avatar), "enemies": enemies(config, stage, marowak)}
	return out

static func boosts(config: Dictionary, stage: int) -> Dictionary:
	var entry: Dictionary = stage_info(config, stage)
	var out: Dictionary = {}
	for key in ["stat_boosts", "tuning_boosts"]:
		var values: Dictionary = entry.get(key, {})
		for stat in values:
			out[stat] = int(out.get(stat, 0)) + int(values[stat])
	return out

static func apply_boosts(model: CombatModel, boosts: Dictionary, team: int = 1) -> int:
	var changed: int = 0
	var applicable: bool = false
	for stat in STAT_KEYS:
		if boosts.has(stat):
			applicable = true
	if not applicable or model == null:
		return 0
	for entity in model.entities:
		if entity.team != team:
			continue
		for stat in boosts:
			var v: int = int(boosts[stat]) if stat in STAT_KEYS else 0
			match stat:
				"hp":
					entity.max_hp += v
					entity.hp += v
				"atk": entity.atk += v
				"defense": entity.def += v
				"special_defense": entity.spe_def += v
				"ap": entity.ap += v
				"speed": entity.speed += v
				"pp": entity.pp = clampi(entity.pp + v, 0, entity.max_pp)
		entity.max_hp = maxi(1, entity.max_hp)
		entity.hp = clampi(entity.hp, 1, entity.max_hp)
		entity.atk = maxi(0, entity.atk)
		entity.def = maxi(0, entity.def)
		entity.spe_def = maxi(0, entity.spe_def)
		entity.speed = maxi(0, entity.speed)
		changed += 1
	return changed
