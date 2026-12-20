extends SynergyEffectsCombatModel
class_name SynergyS3CombatModel

# Synergy effects S3 wrapper around the S2 wrapper (pinned files and S2 files unchanged):
# MONSTER (kill buffs, Flinch, Merciless), FOSSIL (30% HP trigger), SOUND (on-cast team buffs),
# FIGHTING knockback every 10th blocked hit, ICE (team SPE_DEF, Freeze, Sheer Cold), GRASS 4 (+50 AP on berry).
#
# Damage pipeline: _synergy_damage runs the S2/item pipeline once with temporary adjustments that make
# its shield/HP outcome equal PAC's (Flinch shield bypass, Sheer Cold bonus, FOSSIL trigger), then
# corrects the shield and applies the kill/knockback hooks.

const HP_GUARD := 1000000

var s3_config: Dictionary = {}
var s3_state: Dictionary = {}     # id -> per-entity S3 state
var s3_team: Dictionary = {}      # team -> tiers
var s3_events: Array[Dictionary] = []
var s3_retaliation := false
var s3_busy := false

func _s3_entry(e: CombatEntity) -> Dictionary:
	if not s3_state.has(e.id):
		s3_state[e.id] = {"monster": 0, "merciless": false, "fossil": 0, "fossil_used": false, "fighting": false,
			"blocks": 0, "ice": false, "sheer_cold": false, "grass4": false,
			"flinch_until": 0, "freeze_until": 0, "freeze_left": 0, "cc_until": 0,
			"base_hp": _base_stat(e, "hp"), "base_atk": _base_stat(e, "atk"), "kills": 0}
	return s3_state[e.id]

func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	s3_state.clear()
	s3_team.clear()
	s3_events.clear()
	super.setup(player_units, enemy_defs)
	if s3_config.is_empty() or not use_synergies:
		return
	for e in entities:
		_s3_entry(e)
	_s3_apply_team(0)
	if s2_enemy_synergies:
		_s3_apply_team(1)

func _s3_counts(team: int) -> Dictionary:
	var info: Dictionary = s2_team.get(team, {})
	return info.get("counts", {})

func _s3_apply_team(team: int) -> void:
	var counts := _s3_counts(team)
	var mon: Dictionary = s3_config.get("monster", {})
	var fos: Dictionary = s3_config.get("fossil", {})
	var snd: Dictionary = s3_config.get("sound", {})
	var ice: Dictionary = s3_config.get("ice", {})
	var g4: Dictionary = s3_config.get("grass4", {})
	var tiers := {
		"monster": SynergyS3Data.tier_for(int(counts.get("MONSTER", 0)), mon.get("thresholds", [2, 4, 6, 8])),
		"fossil": SynergyS3Data.tier_for(int(counts.get("FOSSIL", 0)), fos.get("thresholds", [2, 4, 6])),
		"sound": SynergyS3Data.tier_for(int(counts.get("SOUND", 0)), snd.get("thresholds", [2, 4, 6])),
		"fighting": SynergyModel.tier_of("FIGHTING", int(counts.get("FIGHTING", 0)), synergy_config),
		"ice": SynergyS3Data.tier_for(int(counts.get("ICE", 0)), ice.get("thresholds", [2, 4, 6, 8])),
		"grass": SynergyModel.tier_of("GRASS", int(counts.get("GRASS", 0)), synergy_config),
	}
	s3_team[team] = tiers
	var members := alive(team)
	for e in members:
		var st := _s3_entry(e)
		st.base_hp = _base_stat(e, "hp")
		st.base_atk = _base_stat(e, "atk")
		if int(tiers.monster) > 0 and "MONSTER" in e.types:
			st.monster = int(tiers.monster)
			st.merciless = int(tiers.monster) >= int(mon.get("merciless_tier", 4))
		if int(tiers.fossil) > 0 and "FOSSIL" in e.types:
			st.fossil = int(tiers.fossil)
		if int(tiers.fighting) > 0 and "FIGHTING" in e.types:
			st.fighting = true
		if int(tiers.ice) > 0:
			e.spe_def += int((ice.get("team_spe_def", [4, 12, 25, 50]) as Array)[int(tiers.ice) - 1])
			# Sheer Cold is a team effect in PAC (simulation.ts applySynergyEffects gives every ally the tier effect).
			st.sheer_cold = int(tiers.ice) >= int(ice.get("sheer_cold_tier", 4))
			if "ICE" in e.types:
				st.ice = true
		# GRASS 4: our data gives +50 AP flat; PAC gives +50 AP only when the holder eats a berry.
		if int(tiers.grass) >= int(g4.get("tier", 4)) and "GRASS" in e.types:
			st.grass4 = true
			e.ap -= int(g4.get("ap_on_berry", 50))

func s3_tier(team: int, key: String) -> int:
	var t: Dictionary = s3_team.get(team, {})
	return int(t.get(key, 0))

# ---------- statuses ----------
func is_flinched(e: CombatEntity) -> bool:
	var st: Dictionary = s3_state.get(e.id, {})
	return not st.is_empty() and time_ms < int(st.flinch_until)

func is_frozen(e: CombatEntity) -> bool:
	var st: Dictionary = s3_state.get(e.id, {})
	return not st.is_empty() and int(st.freeze_until) > 0

func trigger_flinch(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if target.hp <= 0 or ms <= 0:
		return
	if src.team != target.team and _status_blocked(target):
		return
	var st := _s3_entry(target)
	st.flinch_until = maxi(int(st.flinch_until), time_ms + ms)
	s3_events.append({"t": time_ms, "type": "flinch", "src": src.id, "dst": target.id, "amount": ms})

func trigger_freeze(target: CombatEntity, src: CombatEntity, ms: int) -> void:
	if target.hp <= 0 or ms <= 0:
		return
	var st := _s3_entry(target)
	if int(st.freeze_until) > 0 or time_ms < int(st.cc_until):
		return
	if src.team != target.team and _status_blocked(target):
		return
	st.freeze_until = time_ms + ms
	st.freeze_left = ms
	s3_events.append({"t": time_ms, "type": "freeze", "src": src.id, "dst": target.id, "amount": ms})

func _s3_protected(e: CombatEntity) -> bool:
	var ds: Dictionary = fx.get(e.id, {})
	return not ds.is_empty() and time_ms < int(ds.get("protect_until", 0))

# Frozen units cannot move, attack or cast (pokemon-entity.ts canMove/canAttack). Hold the unit's cooldown
# above zero for this update so it does not act; PP and status timers still run. Then advance its freeze
# timer by one tick (20 ms), twice as fast while burned.
func _update(u: CombatEntity) -> void:
	if s3_config.is_empty() or not is_frozen(u):
		super._update(u)
		return
	var st := _s3_entry(u)
	var ice: Dictionary = s3_config.get("ice", {})
	var saved := u.cooldown
	u.cooldown = maxi(saved, 1000)
	super._update(u)
	u.cooldown = saved
	if int(st.freeze_until) <= 0:
		return
	var dec := 20
	if u.burn_until > time_ms:
		dec = roundi(20.0 * float(ice.get("burn_freeze_factor", 2.0)))
	st.freeze_left = int(st.freeze_left) - dec
	if int(st.freeze_left) <= 0:
		st.freeze_until = 0
		st.freeze_left = 0
		st.cc_until = time_ms + int(ice.get("cc_cooldown_ms", 1500))
		s3_events.append({"t": time_ms, "type": "unfreeze", "src": u.id, "dst": u.id, "amount": 0})

# ---------- GRASS 4 ----------
func eat(e: CombatEntity, reason: String) -> bool:
	var ate := super.eat(e, reason)
	if ate and not s3_config.is_empty():
		var st: Dictionary = s3_state.get(e.id, {})
		if not st.is_empty() and bool(st.grass4) and e.hp > 0:
			var bonus := int((s3_config.get("grass4", {}) as Dictionary).get("ap_on_berry", 50))
			e.ap += bonus
			s3_events.append({"t": time_ms, "type": "overgrow", "src": e.id, "dst": e.id, "amount": bonus})
	return ate

# ---------- MONSTER Merciless targeting ----------
func _basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	var st: Dictionary = s3_state.get(u.id, {})
	if s3_config.is_empty() or st.is_empty() or not bool(st.merciless) or u.pp >= u.max_pp:
		super._basic_attack(u, target)
		return
	var best: CombatEntity = null
	var min_life := 0
	var limit := int((s3_config.get("monster", {}) as Dictionary).get("merciless_ally_hp", 10))
	for x in range(maxi(0, u.x - u.range), mini(CombatData.WIDTH - 1, u.x + u.range) + 1):
		for y in range(maxi(0, u.y - u.range), mini(CombatData.HEIGHT - 1, u.y + u.range) + 1):
			if _distance(u.cell(), Vector2i(x, y)) > u.range:
				continue
			var v := entity_at(x, y)
			if v == null or v.hp <= 0 or v == u:
				continue
			var targetable := v.team != u.team or v.hp <= limit
			if not targetable:
				continue
			if best == null or v.hp + v.shield < min_life:
				best = v
				min_life = v.hp + v.shield
	if best == null:
		best = target
	u.target_id = best.id
	super._basic_attack(u, best)

# ---------- basic attack: Flinch, Freeze ----------
func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
	if s3_config.is_empty():
		super._single_basic_attack(u, target)
		return
	super._single_basic_attack(u, target)
	var st: Dictionary = s3_state.get(u.id, {})
	if st.is_empty() or target.hp <= 0 or u.team == target.team:
		return
	var mon: Dictionary = s3_config.get("monster", {})
	if int(st.monster) > 0 and _synergy_roll(float(mon.get("flinch_chance", 0.3))):
		trigger_flinch(target, u, int(mon.get("flinch_ms", 3000)))
	if bool(st.ice):
		var ice: Dictionary = s3_config.get("ice", {})
		if _synergy_roll(float(ice.get("freeze_chance", 0.2))):
			trigger_freeze(target, u, int(ice.get("freeze_ms", 2000)))

# ---------- SOUND cries ----------
func cast(u: CombatEntity, target: CombatEntity) -> void:
	super.cast(u, target)
	if s3_config.is_empty() or not use_synergies or "SOUND" not in u.types:
		return
	var tier := s3_tier(u.team, "sound")
	if tier <= 0:
		return
	var snd: Dictionary = s3_config.get("sound", {})
	var atk := int((snd.get("atk", [2, 1, 1]) as Array)[tier - 1])
	var spd := int((snd.get("speed", [0, 5, 5]) as Array)[tier - 1])
	var pp := int((snd.get("pp", [0, 0, 3]) as Array)[tier - 1])
	for ally in alive(u.team):
		ally.atk += atk
		ally.speed += spd
		# Check at the point of the grant as well as relying on the S2 tick-wide PP
		# rollback. This also respects Silence when cast() is invoked directly.
		if pp > 0 and not is_silenced(ally) and not _s3_protected(ally):
			ally.add_pp(pp)
	s3_events.append({"t": time_ms, "type": "sound_cry", "src": u.id, "dst": u.id, "amount": tier})

# ---------- damage pipeline ----------
func _s3_reduced(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	# Damage after armour and FIGHTING block, before shields (same formula as ItemCombatModel).
	if true_damage:
		return power
	var scaled := float(power)
	if special:
		scaled *= maxf(0.0, 1.0 + src.ap / 100.0)
	var armor := float(dst.spe_def if special else dst.def)
	var ds: Dictionary = fx.get(dst.id, {})
	if not ds.is_empty() and time_ms < int(ds.get("armor_until", 0)):
		armor = float(roundi(armor * (1.0 - float(ds.armor_ratio))))
	var reduced := scaled * 20.0 / maxf(1.0, 20.0 + armor)
	for op in _ops_of(dst, "damage_reduction"):
		reduced *= float(op.ratio)
	return maxi(1, roundi(reduced) - dst.damage_block)

func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if s3_config.is_empty() or s3_busy or dst.hp <= 0 or power <= 0:
		return super._synergy_damage(src, dst, power, special, true_damage)
	s3_busy = true
	var result := _s3_damage(src, dst, power, special, true_damage)
	s3_busy = false
	return result

func _s3_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	var st := _s3_entry(dst)
	var ice: Dictionary = s3_config.get("ice", {})
	var mon: Dictionary = s3_config.get("monster", {})
	var fos: Dictionary = s3_config.get("fossil", {})
	var hp0 := dst.hp
	var shield0 := dst.shield
	# Sheer Cold: a frozen target takes +30% damage from an attacker with Sheer Cold.
	var p := power
	var sst: Dictionary = s3_state.get(src.id, {})
	if not sst.is_empty() and bool(sst.sheer_cold) and is_frozen(dst):
		p = roundi(float(power) * (1.0 + float(ice.get("frozen_damage_bonus", 0.3))))
	# Flinch: half of the damage bypasses the shield.
	var flinch := is_flinched(dst) and shield0 > 0 and src != dst
	var shield_after_flinch := shield0
	if flinch:
		var a := _s3_reduced(src, dst, p, special, true_damage)
		var half := ceili(float(a) * (1.0 - float(mon.get("flinch_shield_bypass", 0.5))))
		dst.shield = mini(shield0, half)
		shield_after_flinch = dst.shield
	# FOSSIL: keep HP high through the pipeline so the trigger can be applied before HP is lost.
	var fossil := int(st.fossil) > 0 and not bool(st.fossil_used)
	if fossil:
		dst.hp = hp0 + HP_GUARD
	var dealt := super._synergy_damage(src, dst, p, special, true_damage)
	if flinch:
		# Restore the part of the shield that the bypass kept out of the hit.
		dst.shield = dst.shield + (shield0 - shield_after_flinch)
	if not fossil:
		_s3_after_damage(src, dst, hp0, true_damage, dealt)
		return dealt
	var residual := hp0 + HP_GUARD - dst.hp
	dst.hp = hp0
	var landed := dealt > 0 or residual > 0
	if landed and float(hp0 - residual) <= float(fos.get("hp_ratio", 0.3)) * float(dst.max_hp):
		var tier := int(st.fossil)
		var ratio := float((fos.get("ratio", [0.4, 0.7, 1.0]) as Array)[tier - 1])
		var shield := roundi(float(st.base_hp) * ratio)
		st.fossil_used = true
		dst.shield += shield
		var on_shield := mini(residual, floori(float(fos.get("trigger_shield_cap", 0.5)) * float(shield)))
		dst.shield -= on_shield
		dst.atk += roundi(float(st.base_atk) * ratio)
		dst.cooldown = int(fos.get("cooldown_ms", 500))
		s3_events.append({"t": time_ms, "type": "fossil", "src": dst.id, "dst": dst.id, "amount": shield})
		_s3_after_damage(src, dst, hp0, true_damage, dealt)
		return dealt - (residual - on_shield)
	# No trigger: apply the HP loss now, with the item revive check the pipeline skipped.
	var revived := false
	if residual >= hp0:
		for op in _ops_of(dst, "resurrect"):
			_consume(dst, str(op.item))
			revived = true
			_event(str(op.item), "resurrect", src, dst, dst.max_hp)
			break
	if revived:
		dst.hp = dst.max_hp
	else:
		dst.hp = maxi(0, hp0 - residual)
	if dst.hp <= 0:
		_s3_death(src, dst)
	elif residual > 0:
		_s3_berry_low_hp(dst)
	_s3_after_damage(src, dst, hp0, true_damage, dealt)
	return dealt

func _s3_berry_low_hp(dst: CombatEntity) -> void:
	var bs: Dictionary = berry_state.get(dst.id, {})
	if not bs.is_empty() and not bool(bs.eaten) and dst.hp > 0 and float(dst.hp) < float(berries_config.rules.low_hp_ratio) * dst.max_hp:
		eat(dst, "low_hp")

func _s3_death(src: CombatEntity, dst: CombatEntity) -> void:
	_emit("death", src, dst)
	if src != dst and src.team != dst.team and src.gold_on_kill > 0:
		emera_gold += src.gold_on_kill
	_field_death(dst)

func _s3_after_damage(src: CombatEntity, dst: CombatEntity, hp0: int, true_damage: bool, dealt: int) -> void:
	var st: Dictionary = s3_state.get(dst.id, {})
	# FIGHTING block counter: every non-true hit on a FIGHTING holder.
	if not st.is_empty() and bool(st.fighting) and not true_damage and dealt > 0:
		st.blocks = int(st.blocks) + 1
		var every := int((s3_config.get("fighting", {}) as Dictionary).get("knockback_every", 10))
		if every > 0 and int(st.blocks) % every == 0 and not s3_retaliation and not _retaliating and dst.hp > 0:
			_s3_knockback(dst)
	# MONSTER on kill.
	if hp0 > 0 and dst.hp <= 0 and src != dst and src.team != dst.team:
		_s3_on_kill(src, dst)

func _s3_on_kill(killer: CombatEntity, victim: CombatEntity) -> void:
	var st: Dictionary = s3_state.get(killer.id, {})
	if st.is_empty() or int(st.monster) <= 0 or killer.hp <= 0:
		return
	var mon: Dictionary = s3_config.get("monster", {})
	var tier := int(st.monster)
	var atk := int((mon.get("atk_per_ko", [3, 6, 10, 10]) as Array)[tier - 1])
	var ap := int((mon.get("ap_per_ko", [10, 20, 30, 30]) as Array)[tier - 1])
	var ratio := float((mon.get("max_hp_per_ko_ratio", [0.2, 0.4, 0.6, 0.6]) as Array)[tier - 1])
	var hp_gain := roundi(ratio * float(victim.max_hp))
	killer.atk += atk
	killer.ap += ap
	killer.max_hp += hp_gain
	killer.hp = mini(killer.max_hp, killer.hp + hp_gain)
	st.kills = int(st.kills) + 1
	s3_events.append({"t": time_ms, "type": "monster_kill", "src": killer.id, "dst": victim.id, "amount": hp_gain})
	if bool(st.merciless) and alive(victim.team).is_empty():
		killer.atk += int(mon.get("last_enemy_atk", 3))
		killer.ap += int(mon.get("last_enemy_ap", 10))
		killer.max_hp += int(mon.get("last_enemy_max_hp", 10))
		killer.hp = mini(killer.max_hp, killer.hp + int(mon.get("last_enemy_max_hp", 10)))
		_heal_synergy(killer, int(mon.get("last_enemy_heal", 10)))
		s3_events.append({"t": time_ms, "type": "merciless", "src": killer.id, "dst": victim.id, "amount": int(mon.get("last_enemy_atk", 3))})

# FIGHTING knockback (synergies.ts FightingKnockbackEffect): the holder's current target, if adjacent and
# melee, loses its shield, takes the holder's ATK as physical retaliation damage and is thrown to the empty
# cell on its own side farthest (Manhattan) from its cell.
func _s3_knockback(holder: CombatEntity) -> void:
	var target := _entity_by_id(holder.target_id)
	if target == null or target.hp <= 0 or target == holder:
		return
	if _distance(holder.cell(), target.cell()) != 1 or target.range > 1:
		return
	var dest := _s3_safe_place_away(target)
	if dest.x < 0:
		return
	target.shield = 0
	var from := target.cell()
	s3_retaliation = true
	var dealt := damage(holder, target, holder.atk)
	s3_retaliation = false
	if target.hp > 0:
		target.x = dest.x
		target.y = dest.y
		target.cooldown = 100
		_emit("move", target, target)
	s3_events.append({"t": time_ms, "type": "knockback", "src": holder.id, "dst": target.id, "amount": dealt,
		"from_x": from.x, "from_y": from.y, "to_x": dest.x, "to_y": dest.y})

func _s3_safe_place_away(target: CombatEntity) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := -1
	for y in range(CombatData.HEIGHT):
		var own_side := y < 3 if target.team == 0 else y >= 3
		if not own_side:
			continue
		for x in range(CombatData.WIDTH):
			if entity_at(x, y) != null:
				continue
			var d := _manhattan(Vector2i(x, y), target.cell())
			if d > best_d:
				best_d = d
				best = Vector2i(x, y)
	return best
