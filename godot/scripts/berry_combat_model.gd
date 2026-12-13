extends ItemCombatModel
class_name BerryCombatModel

var berries_config: Dictionary = {}
var held: Dictionary = {}
var berry_state: Dictionary = {}
var eaten: Array[Dictionary] = []
var rewards: Dictionary = {"gold": 0, "components": 0}

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	if berries_config.is_empty():
		berries_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json"))
	berry_state.clear()
	eaten.clear()
	rewards = {"gold": 0, "components": 0}
	super.setup(player_units, enemy_defs)
	for e in entities:
		if held.has(e.id) and berries_config.berries.has(str(held[e.id])):
			berry_state[e.id] = {"berry": str(held[e.id]), "eaten": false, "heal_buff": 1.0, "spike_until": 0, "spike_factors": [], "wound_ms": 0,
				"bounce_until": 0, "bounce_factors": [], "immune": []}

func _bentry(bs: Dictionary) -> Dictionary:
	return berries_config.berries.get(str(bs.berry), {})

func _star_factor(factors: Array, stars: int) -> float:
	return float(factors[clampi(stars, 1, factors.size()) - 1])

func clear_status(e: CombatEntity, status: String) -> void:
	match status:
		"burn":
			e.burn_until = 0
			e.burn_next = 0
		"poison":
			e.poison_until = 0
			e.poison_next = 0
			e.poison_stacks = 0
		"paralysis":
			e.paralysis = 0
		"fatigue":
			e.fatigue = 0
		"wound":
			if fx.has(e.id):
				fx[e.id].wound_until = 0
		"armor_break":
			if fx.has(e.id):
				fx[e.id].armor_until = 0
		"curse":
			e.curse_death_at = 0

func eat(e: CombatEntity, reason: String) -> bool:
	var bs: Dictionary = berry_state.get(e.id, {})
	if bs.is_empty() or bool(bs.eaten) or e.hp <= 0:
		return false
	bs.eaten = true
	var berry := str(bs.berry)
	var healed := 0
	for op in _bentry(bs).get("ops", []):
		match str(op.op):
			"heal":
				var power := maxi(int(op.amount), roundi(float(op.get("max_hp_ratio", 0.0)) * e.max_hp))
				var before := e.hp
				_heal_synergy(e, power)
				healed += e.hp - before
			"stat":
				match str(op.stat):
					"atk": e.atk += int(op.amount)
					"def": e.def += int(op.amount)
					"spe_def": e.spe_def += int(op.amount)
					"ap": e.ap += int(op.amount)
					"speed": e.speed += int(op.amount)
					"crit_chance": e.crit_chance_bonus += float(op.amount) / 100.0
					"pp": e.add_pp(int(op.amount))
			"shield":
				e.shield += int(op.amount)
			"cure":
				for s in op.statuses:
					clear_status(e, str(s))
			"immunity":
				if str(op.status) not in bs.immune:
					bs.immune.append(str(op.status))
			"safeguard":
				e.safeguard_until = maxi(e.safeguard_until, time_ms + int(op.ms))
			"protect":
				if fx.has(e.id):
					fx[e.id].protect_until = maxi(int(fx[e.id].protect_until), time_ms + int(op.ms))
			"spike_armor":
				bs.spike_until = time_ms + int(op.ms)
				bs.spike_factors = op.def_factor_by_stars
				bs.wound_ms = int(op.wound_ms)
			"magic_bounce":
				bs.bounce_until = time_ms + int(op.ms)
				bs.bounce_factors = op.factor_by_stars
			"heal_buff":
				bs.heal_buff = float(op.ratio)
			"reward_gold":
				if e.team == 0:
					rewards.gold = int(rewards.gold) + int(op.amount)
			"reward_components":
				if e.team == 0:
					rewards.components = int(rewards.components) + int(op.count)
	eaten.append({"t": time_ms, "id": e.id, "berry": berry, "reason": reason, "healed": healed})
	_event(berry, "berry_eat", e, e, healed)
	return true

func _heal_synergy(unit: CombatEntity, power: int, overheal := 0.0) -> void:
	var bs: Dictionary = berry_state.get(unit.id, {})
	if not bs.is_empty() and float(bs.heal_buff) != 1.0:
		power = roundi(power * float(bs.heal_buff))
	super._heal_synergy(unit, power, overheal)

func _update(u: CombatEntity) -> void:
	var bs: Dictionary = berry_state.get(u.id, {})
	if not bs.is_empty():
		for s in bs.immune:
			clear_status(u, str(s))
		if not bool(bs.eaten):
			var triggers: Array = _bentry(bs).get("triggers", [])
			if "burn" in triggers and u.burn_until > time_ms:
				eat(u, "burn")
			elif "poison" in triggers and u.poison_until > time_ms:
				eat(u, "poison")
			elif "paralysis" in triggers and u.paralysis > 0:
				eat(u, "paralysis")
	super._update(u)

func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if dst.hp <= 0 or power <= 0:
		return 0
	var bs: Dictionary = berry_state.get(dst.id, {})
	if special and not bs.is_empty() and time_ms < int(bs.bounce_until) and src != dst and src.team != dst.team:
		if not _retaliating and src.hp > 0 and not _has(src, "retaliation_immune"):
			var back := roundi(_star_factor(bs.bounce_factors, dst.stars) * power * (1.0 + dst.ap / 100.0))
			_retaliating = true
			var dealt_back := _item_damage(dst, src, back, true, false)
			_retaliating = false
			_event(str(bs.berry), "magic_bounce", dst, src, dealt_back)
		return 0
	var dealt := super._synergy_damage(src, dst, power, special, true_damage)
	if not bs.is_empty() and not bool(bs.eaten) and dst.hp > 0 and float(dst.hp) < float(berries_config.rules.low_hp_ratio) * dst.max_hp:
		eat(dst, "low_hp")
	return dealt

func _after_attack(u: CombatEntity, target: CombatEntity, dealt: int, crit: bool, killed: bool, phys: int, true_part: int) -> void:
	super._after_attack(u, target, dealt, crit, killed, phys, true_part)
	var ts: Dictionary = berry_state.get(target.id, {})
	if ts.is_empty():
		return
	if crit and not bool(ts.eaten) and target.hp > 0 and "crit_received" in _bentry(ts).get("triggers", []):
		eat(target, "crit_received")
	if time_ms < int(ts.spike_until) and dealt > 0 and u.hp > 0 and not _retaliating and u.team != target.team \
			and _distance(u.cell(), target.cell()) == 1 and not _has(u, "retaliation_immune"):
		var dmg := roundi(target.def * _star_factor(ts.spike_factors, target.stars) * (1.0 + target.ap / 100.0))
		_wound(u, target, int(ts.wound_ms))
		_retaliating = true
		var back := _item_damage(target, u, dmg, true, false)
		_retaliating = false
		_event(str(ts.berry), "spike_armor", target, u, back)

func cast(u: CombatEntity, target: CombatEntity) -> void:
	super.cast(u, target)
	var bs: Dictionary = berry_state.get(u.id, {})
	if not bs.is_empty() and not bool(bs.eaten) and u.hp > 0 and "cast" in _bentry(bs).get("triggers", []):
		eat(u, "cast")
