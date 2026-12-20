extends BerryCombatModel
class_name SynergyEffectsCombatModel

# Synergy effects S2 wrapper around the berry combat model (pinned files unchanged):
# DARK crit chance/power, FIRE 4 Desolate Land (10 s board burn, FIRE +15 speed), GHOST silence on hit,
# WILD speed / base ATK / wound / Berserk, STEEL team DEF and true-damage share, Dragon second-type
# counting, and enemy-team synergies.

var s2_config: Dictionary = {}
var s2_enemy_synergies := true
var s2_dragon := true
var s2_player_units: Array[UnitData] = []
var s2_state: Dictionary = {}       # id -> per-entity S2 state
var s2_team: Dictionary = {}        # team -> {counts, tiers}
var s2_board_burn_done := false
var s2_events: Array[Dictionary] = []

func _s2_entry(e: CombatEntity) -> Dictionary:
	if not s2_state.has(e.id):
		s2_state[e.id] = {"silence_until": 0, "ghost": false, "wild": false, "steel_ratio": 0.0,
			"fire4": false, "berserk": false, "berserk_until": 0, "berserk_atk": 0, "berserk_speed": 0,
			"wound_until": 0, "base_atk": e.atk}
	return s2_state[e.id]

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	s2_state.clear()
	s2_team.clear()
	s2_events.clear()
	s2_board_burn_done = false
	s2_player_units = player_units.duplicate()
	super.setup(player_units, enemy_defs)
	for e in entities:
		_s2_entry(e)
	if use_synergies and not s2_config.is_empty() and s2_enemy_synergies:
		_s2_apply_enemy_synergies()

func _dragon_threshold() -> int:
	if not s2_dragon or s2_config.is_empty():
		return 0
	return int((s2_config.get("dragon", {}) as Dictionary).get("threshold", 3))

func _tier(counts: Dictionary, type: String, thresholds: Array) -> int:
	return SynergyEffectsData.tier_for(int(counts.get(type, 0)), thresholds)

# ---------- team 0 synergies (copy of ItemCombatModel._apply_synergies with S2 additions) ----------
func _apply_synergies(player_units: Array[UnitData]) -> void:
	if s2_config.is_empty():
		super._apply_synergies(player_units)
		return
	var by_id := {}
	for unit in player_units:
		by_id[unit.id] = unit
	var allies := alive(0)
	var actual_units: Array[UnitData] = []
	var dragon_stars := 0
	for entity in entities:
		entity.types = synergy_config.species_types.get(entity.species, []).duplicate()
		for t in grants.get(entity.id, []):
			if t not in entity.types:
				entity.types.append(t)
		if entity.team == 0 and by_id.has(entity.id):
			var unit: UnitData = by_id[entity.id]
			actual_units.append(unit)
			entity.stars = unit.stars if star_stats.is_empty() else clampi(unit.stars, 1, star_max_stars)
			if "DRAGON" in entity.types:
				dragon_stars += entity.stars
	var counts := SynergyCounts.compute_counts(actual_units, synergy_config, effects_config, _dragon_threshold())
	s2_team[0] = {"counts": counts}
	var active_types := 0
	for entry in SynergyModel.sorted_entries(counts, synergy_config):
		if int(entry.tier) > 0:
			active_types += 1
	var depth := clampi(int(synergy_context.get("ground_depth", 0)), 0, int(synergy_config.get("ground_max_depth", 5)))
	for effect in SynergyModel.active_effects(counts, synergy_config):
		if effect.op == "enemy_curse":
			_apply_enemy_curse(effect, allies)
			continue
		if depth < int(effect.get("min_depth", 0)):
			continue
		var amount := int(effect.get("amount", 0))
		match str(effect.get("scale", "")):
			"ground_depth": amount *= depth
			"dragon_stars": amount *= dragon_stars
			"active_types": amount *= active_types
		for e in allies:
			if effect.scope != "team" and str(effect.type) not in e.types:
				continue
			match str(effect.op):
				"shield_adjacent":
					for ally in allies:
						if _distance(e.cell(), ally.cell()) <= int(effect.get("radius", 1)):
							ally.shield += amount
				"heal_interval":
					e.interval_heal = amount
					e.heal_interval_ms = int(effect.interval_ms)
					e.next_heal_ms = e.heal_interval_ms
					e.overheal_ratio = float(effect.overheal_ratio)
				"ap": e.ap += amount
				"atk_flat": e.atk += amount
				"def_flat": e.def += amount
				"spedef_flat": e.spe_def += amount
				"max_hp_flat":
					e.max_hp += amount
					e.hp += amount
				"speed_flat": e.speed += amount
				"pp_per_sec": e.bonus_pp_per_sec += amount
				"dodge": e.dodge += float(effect.chance)
				"lifesteal": e.lifesteal += float(effect.ratio)
				"damage_block": e.damage_block += amount
				"crit_reduction": e.crit_reduction += float(effect.ratio)
				"on_hit_burn": e.on_hit_burn = effect.duplicate(true)
				"on_hit_poison": e.on_hit_poison = effect.duplicate(true)
				"atk_per_attack": e.atk_per_attack += amount
				"triple_attack":
					e.triple_every = int(effect.every)
					e.triple_extra = int(effect.extra_attacks)
					e.triple_drain = int(effect.drain_pp)
				"ally_death_field":
					e.field_heal = int(effect.heal)
					e.field_speed = int(effect.speed)
				"display_only": pass
	_s2_apply_team(0, counts, allies)

# ---------- S2 effects for one team ----------
func _s2_apply_team(team: int, counts: Dictionary, members: Array[CombatEntity]) -> void:
	var dark: Dictionary = s2_config.get("dark", {})
	var dark_tier := _tier(counts, "DARK", dark.get("thresholds", [3, 5, 7]))
	var fire4_tier := int((s2_config.get("fire4", {}) as Dictionary).get("tier", 4))
	var fire_tier := SynergyModel.tier_of("FIRE", int(counts.get("FIRE", 0)), synergy_config)
	var ghost_tier := SynergyModel.tier_of("GHOST", int(counts.get("GHOST", 0)), synergy_config)
	var wild: Dictionary = s2_config.get("wild", {})
	var wild_tier := _tier(counts, "WILD", wild.get("thresholds", [2, 4, 6, 9]))
	var steel: Dictionary = s2_config.get("steel", {})
	var steel_tier := _tier(counts, "STEEL", steel.get("thresholds", [2, 4, 6, 8]))
	var info: Dictionary = s2_team.get(team, {})
	info["counts"] = counts
	info["dark"] = dark_tier
	info["fire"] = fire_tier
	info["ghost"] = ghost_tier
	info["wild"] = wild_tier
	info["steel"] = steel_tier
	s2_team[team] = info
	for e in members:
		var st := _s2_entry(e)
		st.base_atk = e.atk
		if dark_tier > 0 and "DARK" in e.types:
			e.crit_chance_bonus += float((dark.crit_chance as Array)[dark_tier - 1])
			e.crit_power_bonus += float((dark.crit_power as Array)[dark_tier - 1])
		if fire_tier >= fire4_tier and "FIRE" in e.types:
			st.fire4 = true
		if ghost_tier > 0 and "GHOST" in e.types:
			st.ghost = true
		if wild_tier > 0 and "WILD" in e.types:
			st.wild = true
			e.speed += int((wild.speed as Array)[wild_tier - 1])
			var ratio := float((wild.base_atk_ratio as Array)[wild_tier - 1])
			if ratio > 0.0:
				e.atk += ceili(ratio * float(st.base_atk))
			if wild_tier >= 4:
				st.berserk = true
		if steel_tier > 0:
			e.def += int(steel.get("team_defense", 3))
			if "STEEL" in e.types:
				st.steel_ratio = float((steel.true_ratio as Array)[steel_tier - 1])

# ---------- enemy team synergies ----------
func _s2_enemy_units() -> Array:
	# Enemy entities as count inputs: one entry per entity, family = species.
	var out: Array = []
	for e in alive(1):
		out.append(e)
	return out

func _s2_apply_enemy_synergies() -> void:
	var members := alive(1)
	if members.is_empty():
		return
	var families := SynergyCounts.entity_families(entities, 1, synergy_config, grants)
	var counts := SynergyCounts.counts_from_families(families, _dragon_threshold())
	var dragon_stars := 0
	for e in members:
		if "DRAGON" in e.types:
			dragon_stars += e.stars
	var active_types := 0
	for entry in SynergyModel.sorted_entries(counts, synergy_config):
		if int(entry.tier) > 0:
			active_types += 1
	var depth := clampi(int(synergy_context.get("ground_depth", 0)), 0, int(synergy_config.get("ground_max_depth", 5)))
	for effect in SynergyModel.active_effects(counts, synergy_config):
		if effect.op == "enemy_curse":
			_s2_curse_players(effect, members)
			continue
		if depth < int(effect.get("min_depth", 0)):
			continue
		var amount := int(effect.get("amount", 0))
		match str(effect.get("scale", "")):
			"ground_depth": amount *= depth
			"dragon_stars": amount *= dragon_stars
			"active_types": amount *= active_types
		for e in members:
			if effect.scope != "team" and str(effect.type) not in e.types:
				continue
			match str(effect.op):
				"shield_adjacent":
					for ally in members:
						if _distance(e.cell(), ally.cell()) <= int(effect.get("radius", 1)):
							ally.shield += amount
				"heal_interval":
					e.interval_heal = amount
					e.heal_interval_ms = int(effect.interval_ms)
					e.next_heal_ms = e.heal_interval_ms
					e.overheal_ratio = float(effect.overheal_ratio)
				"ap": e.ap += amount
				"atk_flat": e.atk += amount
				"def_flat": e.def += amount
				"spedef_flat": e.spe_def += amount
				"max_hp_flat":
					e.max_hp += amount
					e.hp += amount
				"speed_flat": e.speed += amount
				"pp_per_sec": e.bonus_pp_per_sec += amount
				"dodge": e.dodge += float(effect.chance)
				"lifesteal": e.lifesteal += float(effect.ratio)
				"damage_block": e.damage_block += amount
				"crit_reduction": e.crit_reduction += float(effect.ratio)
				"on_hit_burn": e.on_hit_burn = effect.duplicate(true)
				"on_hit_poison": e.on_hit_poison = effect.duplicate(true)
				"atk_per_attack": e.atk_per_attack += amount
				"triple_attack":
					e.triple_every = int(effect.every)
					e.triple_extra = int(effect.extra_attacks)
					e.triple_drain = int(effect.drain_pp)
				"ally_death_field":
					e.field_heal = int(effect.heal)
					e.field_speed = int(effect.speed)
				"display_only": pass
	_s2_apply_team(1, counts, members)

# Ghost curse cast by the enemy team hits the player's team (mirror of CombatModel._apply_enemy_curse).
func _s2_curse_players(effect: Dictionary, members: Array[CombatEntity]) -> void:
	var best: CombatEntity
	var best_value := -INF
	var economy := EconomyData.load_config() if effect.criterion == "buy_cost" else {}
	for target in alive(0):
		var score := 0.0
		match str(effect.criterion):
			"defense": score = target.def + target.spe_def
			"atk": score = target.atk
			"ap": score = target.ap
			"buy_cost":
				var tier: String = economy.get("unit_tiers", {}).get(target.species, "Special")
				score = float(stats[target.species].get("buy_cost", economy.get("buy_cost_by_tier", {}).get(tier, 0)))
		if score > best_value:
			best_value = score
			best = target
	if best == null:
		return
	best.def += int(effect.get("def_delta", 0))
	best.spe_def += int(effect.get("spedef_delta", 0))
	best.atk = roundi(best.atk * float(effect.get("atk_ratio", 1.0)))
	best.ap += int(effect.get("ap_delta", 0))
	if not _status_blocked(best):
		best.paralysis = maxi(best.paralysis, int(effect.get("paralysis_ms", 0)))
		best.fatigue = maxi(best.fatigue, int(effect.get("fatigue_ms", 0)))
	if effect.has("death_at_ms") and not _status_blocked(best):
		best.curse_death_at = int(effect.death_at_ms)
		for ally in members:
			if "GHOST" in ally.types:
				best.curse_source = ally.id
				break

# ---------- silence ----------
func is_silenced(e: CombatEntity) -> bool:
	var st: Dictionary = s2_state.get(e.id, {})
	return not st.is_empty() and time_ms < int(st.silence_until)

func _can_cast(u: CombatEntity) -> bool:
	if is_silenced(u):
		return false
	return super._can_cast(u)

func trigger_silence(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if target.hp <= 0 or ms <= 0:
		return
	if src.team != target.team and _status_blocked(target):
		return
	var st := _s2_entry(target)
	st.silence_until = maxi(int(st.silence_until), time_ms + ms)
	s2_events.append({"t": time_ms, "type": "silence", "src": src.id, "dst": target.id, "amount": ms})

# ---------- wound (S2 copy, used when the item state is missing) ----------
func s2_wound(dst: CombatEntity, src: CombatEntity, ms: int) -> void:
	if fx.has(dst.id):
		_wound(dst, src, ms)
		return
	if src.team != dst.team and _status_blocked(dst):
		return
	var st := _s2_entry(dst)
	st.wound_until = maxi(int(st.wound_until), time_ms + ms)

func _s2_wounded(e: CombatEntity) -> bool:
	if fx.has(e.id) and time_ms < int(fx[e.id].wound_until):
		return true
	var st: Dictionary = s2_state.get(e.id, {})
	return not st.is_empty() and time_ms < int(st.wound_until)

func _heal_synergy(unit: CombatEntity, power: int, overheal := 0.0) -> void:
	var st: Dictionary = s2_state.get(unit.id, {})
	if not st.is_empty() and time_ms < int(st.wound_until) and not fx.has(unit.id):
		return
	super._heal_synergy(unit, power, overheal)

# ---------- on hit: ghost silence, wild wound ----------
func _apply_on_hit(src: CombatEntity, dst: CombatEntity) -> void:
	super._apply_on_hit(src, dst)
	if s2_config.is_empty() or src.team == dst.team or dst.hp <= 0:
		return
	var st: Dictionary = s2_state.get(src.id, {})
	if st.is_empty():
		return
	var blocked := _status_blocked(dst)
	if bool(st.ghost):
		var ghost: Dictionary = s2_config.get("ghost", {})
		if _synergy_roll(float(ghost.get("silence_chance", 0.15))) and not blocked:
			trigger_silence(dst, src, int(ghost.get("silence_ms", 2000)))
	if bool(st.wild):
		var wild: Dictionary = s2_config.get("wild", {})
		if _synergy_roll(float(wild.get("wound_chance", 0.25))):
			s2_wound(dst, src, int(wild.get("wound_ms", 3000)))

# ---------- basic attack: STEEL true-damage share ----------
func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	var st: Dictionary = s2_state.get(u.id, {})
	var steel_ratio := 0.0 if st.is_empty() else float(st.steel_ratio)
	if steel_ratio <= 0.0 or not use_synergies:
		super._single_basic_attack(u, target)
		return
	_emit("attack", u, target)
	var power := u.atk
	var crit := false
	if crit_enabled and rng.randf() < 0.12 + u.crit_chance_bonus:
		crit = true
		power = roundi(power * (1.5 + u.crit_power_bonus))
		if use_synergies and target.crit_reduction > 0:
			power = u.atk + roundi((power - u.atk) * (1.0 - target.crit_reduction))
	for op in _ops_of(u, "max_hp_hit"):
		power += roundi(float(op.ratio) * target.max_hp)
	var true_part := 0
	for op in _ops_of(u, "true_part"):
		true_part += roundi(power * float(op.ratio))
	# PAC splits a share of the attack into true damage (pokemon-state.ts attack()).
	var steel_part := roundi(power * steel_ratio)
	var rest := power - true_part
	var normal := rest - mini(steel_part, rest)
	var dealt := 0
	if normal > 0:
		dealt = damage(u, target, normal)
	if true_part > 0 and target.hp > 0 and (dealt > 0 or normal <= 0):
		dealt += _synergy_damage(u, target, true_part, false, true)
	if steel_part > 0 and target.hp > 0:
		dealt += _synergy_damage(u, target, steel_part, false, true)
	var killed := target.hp <= 0
	if dealt > 0 and target.hp > 0:
		_apply_on_hit(u, target)
	u.atk += u.atk_per_attack
	if u.next_attack_special > 0 and target.hp > 0:
		damage(u, target, u.next_attack_special, true)
		u.next_attack_special = 0
		u.ability_locked = false
	elif u.next_attack_special > 0:
		u.next_attack_special = 0
		u.ability_locked = false
	u.add_pp(7)
	if u.pp_per_attack > 0:
		u.add_pp(u.pp_per_attack)
	if use_synergies and not fx.is_empty():
		_after_attack(u, target, dealt, crit, killed, normal, true_part + steel_part)

# ---------- damage received: Berserk ----------
func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	var dealt := super._synergy_damage(src, dst, power, special, true_damage)
	_s2_check_berserk(dst)
	return dealt

func _s2_check_berserk(e: CombatEntity) -> void:
	var st: Dictionary = s2_state.get(e.id, {})
	if st.is_empty() or not bool(st.berserk) or e.hp <= 0:
		return
	var wild: Dictionary = s2_config.get("wild", {})
	var b: Dictionary = wild.get("berserk", {})
	if float(e.hp) >= float(b.get("hp_ratio", 0.3)) * float(e.max_hp):
		return
	st.berserk = false
	var speed := int((wild.get("speed", [20, 40, 40, 40]) as Array)[3])
	var atk := ceili(float((wild.get("base_atk_ratio", [0, 0, 0.4, 0.4]) as Array)[3]) * float(st.base_atk))
	e.speed += speed
	e.atk += atk
	e.shield += int(b.get("shield", 30))
	st.berserk_until = time_ms + int(b.get("duration_ms", 3000))
	st.berserk_speed = speed
	st.berserk_atk = atk
	s2_events.append({"t": time_ms, "type": "berserk", "src": e.id, "dst": e.id, "amount": int(b.get("shield", 30))})

func _s2_expire_berserk(u: CombatEntity) -> void:
	var st: Dictionary = s2_state.get(u.id, {})
	if not st.is_empty() and int(st.berserk_until) > 0 and time_ms >= int(st.berserk_until):
		u.speed -= int(st.berserk_speed)
		u.atk -= int(st.berserk_atk)
		st.berserk_until = 0

# ---------- ticks: silence blocks PP gain, berserk expiry, FIRE 4 board burn ----------
func _update(u: CombatEntity) -> void:
	# PAC blocks every PP gain of a silenced unit (pokemon-entity.ts handlePP: `!(value > 0 && this.status.silence)`),
	# including PP granted by other units' actions (damage taken, heals, items). Remember which units were
	# silenced and their PP before this update, then undo any gain they received during it.
	var silenced_before := {}
	if not s2_config.is_empty():
		for e in entities:
			if is_silenced(e):
				silenced_before[e.id] = e.pp
	super._update(u)
	_s2_expire_berserk(u)
	_s2_step_board_burn()
	for e in entities:
		if silenced_before.has(e.id) and e.pp > int(silenced_before[e.id]):
			e.pp = int(silenced_before[e.id])

func _tick_synergy(u: CombatEntity) -> void:
	super._tick_synergy(u)
	if s2_config.is_empty():
		return
	_s2_expire_berserk(u)
	_s2_step_board_burn()

func _s2_step_board_burn() -> void:
	if s2_config.is_empty():
		return
	if not s2_board_burn_done and time_ms >= int((s2_config.get("fire4", {}) as Dictionary).get("board_burn_at_ms", 10000)):
		var any := false
		for team in s2_team:
			if int((s2_team[team] as Dictionary).get("fire", 0)) >= int((s2_config.fire4 as Dictionary).get("tier", 4)):
				any = true
		if any:
			s2_board_burn_done = true
			_s2_board_burn()
		elif time_ms >= int((s2_config.fire4 as Dictionary).get("board_burn_at_ms", 10000)):
			s2_board_burn_done = true

func _s2_board_burn() -> void:
	var fire4: Dictionary = s2_config.get("fire4", {})
	var duration := int(fire4.get("burn_duration_ms", 45000))
	var interval := int(synergy_config.get("status_rules", {}).get("tick_ms", 1000))
	for e in entities:
		if e.hp <= 0:
			continue
		if e.burn_until <= time_ms:
			e.burn_next = time_ms + interval
		e.burn_until = maxi(e.burn_until, time_ms + duration)
		if e.burn_source == "":
			e.burn_source = e.id
		var st: Dictionary = s2_state.get(e.id, {})
		if not st.is_empty() and bool(st.fire4):
			e.speed += int(fire4.get("speed", 15))
	s2_events.append({"t": time_ms, "type": "board_burn", "src": "", "dst": "", "amount": duration})
