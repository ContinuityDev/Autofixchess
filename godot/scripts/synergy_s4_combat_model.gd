extends SynergyS3CombatModel
class_name SynergyS4CombatModel

var s4_config: Dictionary = {}
var s4_state: Dictionary = {}
var s4_team_tiers: Dictionary = {}
var s4_wave_next_ms: int = 0
var s4_wave_counter: int = 0
var s4_events: Array[Dictionary] = []
var s4_enemy_wave_next_ms: int = 0
var s4_enemy_wave_counter: int = 0

class S4LobbyModel extends BotsV2LobbyModel:
	var sim_s4_config: Dictionary = {}

	func _init(seed: int = 1, p_config: Dictionary = {}, p_bots_data: Dictionary = {}, p_evolution: Dictionary = {}) -> void:
		super._init(seed, p_config, p_bots_data, p_evolution)

	func create_sim_model(seed: int) -> CombatModel:
		var original: CombatModel = super.create_sim_model(seed)
		if not original is SynergyS3CombatModel or sim_s4_config.is_empty():
			return original
		var old: SynergyS3CombatModel = original as SynergyS3CombatModel
		var model: SynergyS4CombatModel = SynergyS4CombatModel.new(seed, old.crit_enabled)
		model.stats = old.stats
		model.star_stats = old.star_stats
		model.star_no_merge = old.star_no_merge
		model.star_max_stars = old.star_max_stars
		model.use_synergies = old.use_synergies
		model.synergy_config = old.synergy_config
		model.synergy_context = old.synergy_context
		model.emera_params = old.emera_params
		model.effects_config = old.effects_config
		model.berries_config = old.berries_config
		model.held = old.held
		model.s2_config = old.s2_config
		model.s2_enemy_synergies = old.s2_enemy_synergies
		model.s2_dragon = old.s2_dragon
		model.s3_config = old.s3_config
		model.s4_config = sim_s4_config
		return model

static func upgrade_lobby(old_lobby: BotsV2LobbyModel, s4_cfg: Dictionary) -> S4LobbyModel:
	var upgraded: S4LobbyModel = S4LobbyModel.new(int(old_lobby.rng.seed), old_lobby.config, old_lobby.bots_data, old_lobby.evolution)
	upgraded.players = old_lobby.players.duplicate(true)
	upgraded.rng.state = old_lobby.rng.state
	upgraded.stage = old_lobby.stage
	upgraded.self_level = old_lobby.self_level
	upgraded.game_over = old_lobby.game_over
	upgraded.pending_matchups = old_lobby.pending_matchups.duplicate(true)
	upgraded.current_opponent = old_lobby.current_opponent.duplicate(true)
	upgraded.self_board = old_lobby.self_board.duplicate(true)
	upgraded._resolved = old_lobby._resolved
	upgraded._last_resolution = old_lobby._last_resolution.duplicate(true)
	upgraded._bots_by_id = old_lobby._bots_by_id.duplicate(true)
	upgraded.sim_roster_config = old_lobby.sim_roster_config
	upgraded.sim_unique_config = old_lobby.sim_unique_config
	upgraded.sim_eggs_config = old_lobby.sim_eggs_config
	upgraded.sim_evolutions_config = old_lobby.sim_evolutions_config
	upgraded.sim_item_effects_config = old_lobby.sim_item_effects_config
	upgraded.sim_berries_config = old_lobby.sim_berries_config
	upgraded.sim_synergy_config = old_lobby.sim_synergy_config
	upgraded.sim_s2_config = old_lobby.sim_s2_config
	upgraded.sim_s2_enemy_synergies = old_lobby.sim_s2_enemy_synergies
	upgraded.sim_s3_config = old_lobby.sim_s3_config
	upgraded.sim_emera_params = old_lobby.sim_emera_params
	upgraded.sim_s4_config = s4_cfg
	return upgraded

func _s4_entry(e: CombatEntity) -> Dictionary:
	if not s4_state.has(e.id):
		s4_state[e.id] = {"is_clone": false, "flying_prot": 0, "dodge_until": 0,
			"skydive_until": 0, "skydive_target": "", "aquatic_reduction": 0.0}
	return s4_state[e.id]

func s4_tier(team: int, key: String) -> int:
	var tiers: Dictionary = s4_team_tiers.get(team, {})
	return int(tiers.get(key.to_lower(), 0))

func is_flyaway_dodging(e: CombatEntity) -> bool:
	var st: Dictionary = s4_state.get(e.id, {})
	return time_ms < int(st.get("dodge_until", 0))

func is_skydiving(e: CombatEntity) -> bool:
	var st: Dictionary = s4_state.get(e.id, {})
	return int(st.get("skydive_until", 0)) > 0

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	s4_state.clear()
	s4_team_tiers.clear()
	s4_events.clear()
	s4_wave_next_ms = 0
	s4_wave_counter = 0
	s4_enemy_wave_next_ms = 0
	s4_enemy_wave_counter = 0
	super.setup(player_units, enemy_defs)
	if s4_config.is_empty() or not use_synergies:
		return
	for e in entities:
		_s4_entry(e)
	_s4_setup_team(0)
	if s2_enemy_synergies:
		_s4_setup_team(1)

func _s4_setup_team(team: int) -> void:
	var counts: Dictionary = _s3_counts(team)
	var tiers: Dictionary = {}
	for key in ["bug", "flying", "aquatic"]:
		var config: Dictionary = s4_config[key]
		tiers[key] = SynergyS4Data.tier_for(int(counts.get(key.to_upper(), 0)), config.thresholds)
	s4_team_tiers[team] = tiers
	var members: Array[CombatEntity] = alive(team)
	for e in members:
		_s4_holder_state(e)
	if int(tiers.bug) > 0:
		_s4_spawn_clones(members, int(tiers.bug))
	if int(tiers.aquatic) > 0:
		var first: int = int(s4_config.aquatic.first_wave_ms)
		if team == 0:
			s4_wave_next_ms = first
		else:
			s4_enemy_wave_next_ms = first

func _s4_holder_state(e: CombatEntity) -> void:
	var st: Dictionary = _s4_entry(e)
	var fly: int = s4_tier(e.team, "flying")
	var aq: int = s4_tier(e.team, "aquatic")
	if fly > 0 and "FLYING" in e.types:
		st.flying_prot = int(s4_config.flying.protections[fly - 1])
	if aq > 0 and "AQUATIC" in e.types:
		st.aquatic_reduction = float(s4_config.aquatic.status_reduction[aq - 1])

func _s4_clone_score(e: CombatEntity) -> int:
	return e.stars * 10000 + e.max_hp + e.atk * 10

func _s4_spawn_clones(members: Array[CombatEntity], tier: int) -> void:
	var bug: Dictionary = s4_config.bug
	var copies: Array = bug.get("copies", bug.get("clones", []))
	var offsets: Array = bug.get("clone_offsets", SynergyS4Data.CLONE_OFFSETS)
	var candidates: Array[CombatEntity] = []
	for e in members:
		if "BUG" in e.types and e.counts:
			candidates.append(e)
	candidates.sort_custom(func(a: CombatEntity, b: CombatEntity) -> bool:
		var sa: int = _s4_clone_score(a)
		var sb: int = _s4_clone_score(b)
		return a.id < b.id if sa == sb else sa > sb
	)
	for i in range(mini(candidates.size(), int(copies[tier - 1]))):
		var original: CombatEntity = candidates[i]
		for offset in offsets:
			var cell: Vector2i = original.cell() + Vector2i(int(offset[0]), int(offset[1]))
			if not _bounds(cell) or entity_at(cell.x, cell.y) != null:
				continue
			var id: String = original.id + "#s4_clone"
			while _entity_by_id(id) != null:
				id += "_"
			var previous: int = entities.size()
			_add(id, original.species, original.team, cell, original.stars)
			if entities.size() == previous:
				continue
			var clone: CombatEntity = entities.back()
			clone.stars = original.stars
			clone.counts = false
			clone.types = (synergy_config.species_types.get(original.species, []) as Array).duplicate()
			fx[clone.id] = {"items": [], "used": {}, "wound_until": 0, "armor_until": 0, "armor_ratio": 0.0,
				"protect_until": 0, "attacks": 0, "casts": 0, "stacks": 0, "gained": 0, "last_shield": 0, "next": {}}
			_s2_entry(clone)
			_s3_entry(clone)
			var st: Dictionary = _s4_entry(clone)
			st.is_clone = true
			_s4_holder_state(clone)
			s4_events.append({"t": time_ms, "type": "bug_clone", "src": original.id, "dst": clone.id, "x": clone.x, "y": clone.y})
			break

# Use the same fixed-step progression as CombatModel so chunking has no effect.
func step(dt_ms: int = 20) -> void:
	if s4_wave_next_ms <= 0 and s4_enemy_wave_next_ms <= 0:
		super.step(dt_ms)
		return
	remainder += maxi(0, dt_ms)
	while remainder >= CombatData.TICK and not finished:
		remainder -= CombatData.TICK
		if _finish_check():
			break
		time_ms += CombatData.TICK
		_s4_schedule_wave(0)
		_s4_schedule_wave(1)
		for u in entities:
			if u.hp > 0:
				_update(u)
		_finish_check()

func _s4_schedule_wave(team: int) -> void:
	var next_ms: int = s4_wave_next_ms if team == 0 else s4_enemy_wave_next_ms
	if next_ms <= 0 or time_ms < next_ms:
		return
	var counter: int = s4_wave_counter if team == 0 else s4_enemy_wave_counter
	counter += 1
	_s4_handle_tidal_wave(team)
	var tier: int = s4_tier(team, "aquatic")
	var aq: Dictionary = s4_config.aquatic
	if tier >= int(aq.repeat_wave_tier) or (tier >= int(aq.second_wave_tier) and counter < 2):
		next_ms += int(aq.wave_interval_ms)
	else:
		next_ms = 0
	if team == 0:
		s4_wave_next_ms = next_ms
		s4_wave_counter = counter
	else:
		s4_enemy_wave_next_ms = next_ms
		s4_enemy_wave_counter = counter

func _s4_status_duration(e: CombatEntity, ms: int) -> int:
	var st: Dictionary = s4_state.get(e.id, {})
	return roundi(float(ms) * (1.0 - float(st.get("aquatic_reduction", 0.0))))

func trigger_silence(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if src.team != target.team and is_skydiving(target):
		return
	super.trigger_silence(target, src, _s4_status_duration(target, ms))

func trigger_flinch(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if src.team != target.team and is_skydiving(target):
		return
	super.trigger_flinch(target, src, _s4_status_duration(target, ms))

func trigger_freeze(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if src.team != target.team and is_skydiving(target):
		return
	super.trigger_freeze(target, src, _s4_status_duration(target, ms))

func _s4_clear_status(e: CombatEntity) -> void:
	e.burn_until = 0
	e.burn_next = 0
	e.burn_source = ""
	e.poison_until = 0
	e.poison_next = 0
	e.poison_source = ""
	e.poison_stacks = 0
	e.paralysis = 0
	e.fatigue = 0
	e.curse_death_at = 0
	e.curse_source = ""
	var s2: Dictionary = _s2_entry(e)
	s2.silence_until = 0
	s2.wound_until = 0
	var s3: Dictionary = _s3_entry(e)
	s3.flinch_until = 0
	s3.freeze_until = 0
	s3.freeze_left = 0
	var item_state: Dictionary = fx.get(e.id, {})
	if not item_state.is_empty():
		item_state.wound_until = 0
		item_state.armor_until = 0

func _s4_handle_tidal_wave(team: int) -> void:
	var tier: int = s4_tier(team, "aquatic")
	if tier <= 0:
		return
	var allies: Array[CombatEntity] = alive(team)
	if allies.is_empty():
		return
	var aq: Dictionary = s4_config.aquatic
	var level: int = int(aq.wave_level[tier - 1])
	var source: CombatEntity = allies[0]
	for ally in allies:
		_s4_clear_status(ally)
		if "AQUATIC" in ally.types:
			_heal_synergy(ally, roundi(float(ally.max_hp) * level * float(aq.heal_per_level_ratio)))
			source = ally
	var targets: Array[CombatEntity] = alive(1 - team)
	targets.sort_custom(func(a: CombatEntity, b: CombatEntity) -> bool:
		return a.x < b.x if a.y == b.y else (a.y > b.y if team == 0 else a.y < b.y)
	)
	s4_events.append({"t": time_ms, "type": "tidal_wave", "team": team, "amount": level})
	for target in targets:
		if target.hp <= 0:
			continue
		var saved_pp: int = target.pp
		var power: int = roundi(float(target.max_hp) * level * float(aq.damage_per_level_ratio))
		if is_skydiving(target):
			# Tidal Wave is a whole-board effect, not a targeted attack.
			super._synergy_damage(source, target, power, false, true)
		else:
			_synergy_damage(source, target, power, false, true)
		# The wave itself never grants the target PP.
		target.pp = saved_pp
		if target.hp <= 0 or is_skydiving(target):
			continue
		var direction: int = 1 if team == 0 else -1
		var y: int = target.y
		while _bounds(Vector2i(target.x, y + direction)) and entity_at(target.x, y + direction) == null:
			y += direction
		if y != target.y:
			target.y = y
			target.cooldown = int(aq.knockback_cooldown_ms)
			_emit("move", target, target)

# Selection: ignore airborne opponents without removing them from alive(),
# entity_at(), or the survivor count.
func _s4_targetable(enemies: Array[CombatEntity]) -> Array[CombatEntity]:
	var targets: Array[CombatEntity] = []
	for e in enemies:
		if not is_skydiving(e):
			targets.append(e)
	return targets

func _target(u: CombatEntity, enemies: Array[CombatEntity]) -> CombatEntity:
	return super._target(u, _s4_targetable(enemies)) if not s4_state.is_empty() else super._target(u, enemies)

func _move(u: CombatEntity, enemies: Array[CombatEntity]) -> void:
	if s4_state.is_empty():
		super._move(u, enemies)
	else:
		var targets: Array[CombatEntity] = _s4_targetable(enemies)
		if not targets.is_empty():
			super._move(u, targets)

func _can_cast(u: CombatEntity) -> bool:
	return not is_skydiving(u) and super._can_cast(u)

func cast(u: CombatEntity, target: CombatEntity) -> void:
	if is_skydiving(u) or (target != null and is_skydiving(target)):
		return
	super.cast(u, target)

func _s4_flyaway_cell(holder: CombatEntity, attacker: CombatEntity) -> Dictionary:
	var enemies: Array[CombatEntity] = _s4_targetable(alive(1 - holder.team))
	var best: Vector2i = Vector2i(-1, -1)
	var best_target: CombatEntity = null
	var best_threats: int = 999
	var best_distance: int = -1
	var fallback: Vector2i = Vector2i(-1, -1)
	var fallback_distance: int = -1
	for y in range(CombatData.HEIGHT):
		for x in range(CombatData.WIDTH):
			if entity_at(x, y) != null:
				continue
			var cell: Vector2i = Vector2i(x, y)
			var distance: int = _manhattan(cell, attacker.cell())
			if distance > fallback_distance:
				fallback = cell
				fallback_distance = distance
			if _distance(cell, attacker.cell()) <= attacker.range:
				continue
			var threats: int = 0
			var target: CombatEntity = null
			var closest: int = 999
			for enemy in enemies:
				var dist: int = _distance(cell, enemy.cell())
				if dist <= enemy.range:
					threats += 1
				if dist <= holder.range and dist < closest:
					target = enemy
					closest = dist
			if target != null and (threats < best_threats or (threats == best_threats and distance > best_distance)):
				best = cell
				best_target = target
				best_threats = threats
				best_distance = distance
	if best.x < 0:
		return {"cell": fallback, "target": null}
	return {"cell": best, "target": best_target}

func _s4_try_flyaway(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> bool:
	var st: Dictionary = s4_state.get(dst.id, {})
	var protections: int = int(st.get("flying_prot", 0))
	if protections <= 0 or src == dst or dst.hp <= 0 or power <= 0 or is_frozen(dst) or is_skydiving(dst) or dst.paralysis > 0 or _s3_protected(dst):
		return false
	var fly: Dictionary = s4_config.flying
	var threshold: float = float(fly.first_hp_ratio if protections >= 2 else fly.last_hp_ratio)
	if special and not true_damage and 1.0 + src.ap / 100.0 <= 0.0:
		return false
	var amount: int = power
	var source_state: Dictionary = s3_state.get(src.id, {})
	if bool(source_state.get("sheer_cold", false)) and is_frozen(dst):
		amount = roundi(float(amount) * (1.0 + float(s3_config.ice.frozen_damage_bonus)))
	amount = _s3_reduced(src, dst, amount, special, true_damage)
	for op in _ops_of(src, "shield_breaker"):
		if dst.shield > 0:
			amount += mini(roundi(dst.shield * float(op.bonus_cap_ratio)), amount)
	var shield: int = dst.shield
	if is_flinched(dst):
		shield = mini(shield, ceili(float(amount) * (1.0 - float(s3_config.monster.flinch_shield_bypass))))
	var residual: int = maxi(0, amount - shield)
	if float(dst.hp - residual) >= float(dst.max_hp) * threshold:
		return false
	st.flying_prot = protections - 1
	var destination: Dictionary = _s4_flyaway_cell(dst, src)
	var cell: Vector2i = destination.cell
	var target: CombatEntity = destination.target
	if cell.x >= 0:
		dst.x = cell.x
		dst.y = cell.y
		_emit("move", dst, dst)
	for enemy in alive(1 - dst.team):
		if enemy.target_id == dst.id:
			enemy.target_id = ""
	var tier: int = s4_tier(dst.team, "flying")
	if tier >= int(fly.dodge_tier):
		st.dodge_until = time_ms + int(fly.dodge_ms)
	if tier >= int(fly.skydive_tier) and target != null:
		st.skydive_until = time_ms + int(fly.skydive_land_ms)
		st.skydive_target = target.id
		dst.target_id = target.id
		dst.cooldown = int(fly.skydive_cooldown_ms)
	s4_events.append({"t": time_ms, "type": "flyaway", "src": src.id, "dst": dst.id, "amount": protections - 1})
	return true

func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if not s4_state.is_empty():
		if src != dst and is_skydiving(dst):
			return 0
		if _s4_try_flyaway(src, dst, power, special, true_damage) and not true_damage:
			return 0
	return super._synergy_damage(src, dst, power, special, true_damage)

func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	if is_skydiving(u) or is_skydiving(target):
		return
	if is_flyaway_dodging(target):
		_emit("attack", u, target)
		if not is_silenced(u):
			u.add_pp(7)
			if u.pp_per_attack > 0:
				u.add_pp(u.pp_per_attack)
		return
	super._single_basic_attack(u, target)

func _update(u: CombatEntity) -> void:
	if not is_skydiving(u):
		super._update(u)
		return
	var st: Dictionary = s4_state[u.id]
	if time_ms >= int(st.skydive_until):
		st.skydive_until = 0
		var target: CombatEntity = _entity_by_id(str(st.skydive_target))
		st.skydive_target = ""
		if target != null and target.hp > 0 and not is_skydiving(target):
			_emit("attack", u, target)
			var amount: int = damage(u, target, roundi(float(u.atk) * float(s4_config.flying.skydive_damage_ratio)))
			s4_events.append({"t": time_ms, "type": "skydive", "src": u.id, "dst": target.id, "amount": amount})
		super._update(u)
		return
	# Continue the parent's status timers but suppress movement, attack and cast.
	var saved: int = u.cooldown
	u.cooldown = maxi(saved, 1000)
	super._update(u)
	u.cooldown = maxi(0, saved - CombatData.TICK)
