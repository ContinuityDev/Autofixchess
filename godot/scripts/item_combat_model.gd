extends CombatModel
class_name ItemCombatModel

var effects_config: Dictionary = {}
var item_rng := RandomNumberGenerator.new()
var item_events: Array[Dictionary] = []
var fx: Dictionary = {}
var grants: Dictionary = {}
var _retaliating := false

func _init(seed: int = 1, crit_enabled := true) -> void:
	super._init(seed, crit_enabled)

# ---------- data helpers ----------
func _ops_of(e: CombatEntity, op_name: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var st: Dictionary = fx.get(e.id, {})
	if st.is_empty():
		return out
	for id in st.items:
		var entry: Dictionary = effects_config.get("items", {}).get(id, {})
		for op in entry.get("ops", []):
			if str(op.op) == op_name:
				var d: Dictionary = op.duplicate()
				d["item"] = id
				out.append(d)
	return out

func _has(e: CombatEntity, op_name: String) -> bool:
	return not _ops_of(e, op_name).is_empty()

func _event(item: String, op_name: String, src: CombatEntity, dst: CombatEntity, amount: int) -> void:
	item_events.append({"t": time_ms, "item": item, "op": op_name, "src": src.id, "dst": dst.id, "amount": amount, "x": dst.x, "y": dst.y, "sx": src.x, "sy": src.y})

func _consume(e: CombatEntity, item: String) -> void:
	var st: Dictionary = fx.get(e.id, {})
	if not st.is_empty():
		st.items.erase(item)
		st.used[item] = true
	e.items.erase(item)

func _rule(key: String, fallback: Variant) -> Variant:
	return effects_config.get("rules", {}).get(key, fallback)

static func grant_of(effects: Dictionary, item: String) -> String:
	return str(effects.get("type_grants", {}).get(item, ""))

static func compute_counts(units, synergy: Dictionary, effects: Dictionary) -> Dictionary:
	var counts := {}
	var seen := {}
	for unit in units:
		if unit.position_y <= 0:
			continue
		var species: String = unit.id.split("#")[0]
		if not seen.has(species):
			var types: Array = []
			for type in synergy.get("species_types", {}).get(species, []):
				counts[type] = int(counts.get(type, 0)) + 1
				types.append(type)
			seen[species] = types
		var known: Array = seen[species]
		for item in unit.items:
			var t := grant_of(effects, str(item))
			if t != "" and t not in known:
				known.append(t)
				counts[t] = int(counts.get(t, 0)) + 1
	return counts

func _base_stat(e: CombatEntity, key: String) -> int:
	var base: Dictionary = stats.get(e.species, {})
	var fallback := 100 if key == "hp" else (10 if key == "atk" else 0)
	if star_stats.is_empty():
		return int(base.get(key, fallback))
	var rank := clampi(e.stars, 1, star_max_stars)
	var value := float(base.get(key, fallback))
	if rank >= 2 and e.species not in star_no_merge:
		var block: Dictionary = star_stats.get(e.species, star_stats.get("default", {}))
		var factors: Dictionary = block.get(str(rank), {})
		var amount := roundi(value * float(factors.get(key, 1.0)))
		return maxi(1, amount) if key == "hp" or key == "atk" else amount
	return roundi(value)

func _add_item_stats(e: CombatEntity, id: String) -> void:
	var item := ItemData.get_item(id)
	if item.is_empty():
		return
	var bonuses: Dictionary = item.stats
	for key in bonuses:
		var v := int(bonuses[key])
		match str(key):
			"hp":
				e.max_hp += v
				e.hp += v
			"atk": e.atk += v
			"defense": e.def += v
			"special_defense": e.spe_def += v
			"ap": e.ap += v
			"shield": e.shield += v
			"speed": e.speed = maxi(0, e.speed + v)
			"range": e.range = clampi(e.range + v, 1, 8)
			"pp": e.pp = clampi(e.pp + v, 0, e.max_pp)
			"crit_chance": e.crit_chance_bonus += v / 100.0
			"crit_power": e.crit_power_bonus += v / 100.0
	if item.get("effect_status") == "implemented" and item.get("effect") is Dictionary:
		var effect: Dictionary = item.effect
		match str(effect.get("kind", "")):
			"lifesteal": e.lifesteal += float(effect.get("ratio", 0.0))
			"crit_reduction": e.crit_reduction += float(effect.get("ratio", 0.0))
			"pp_per_sec": e.bonus_pp_per_sec += int(effect.get("amount", 0))
			"start_shield_ratio": e.shield += roundi(e.max_hp * float(effect.get("ratio", 0.0)))

# ---------- setup ----------
func setup(player_units: Array[UnitData], enemy_defs: Array) -> void:
	if effects_config.is_empty():
		effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	fx.clear()
	item_events.clear()
	grants.clear()
	_retaliating = false
	item_rng.seed = initial_seed + int(effects_config.get("rng", {}).get("seed_offset", 9100))
	for u in player_units:
		if u.position_y > 0 and u.can_be_placed:
			var g: Array = []
			for item in u.items:
				var t := grant_of(effects_config, str(item))
				if t != "" and t not in g:
					g.append(t)
			if not g.is_empty():
				grants[u.id] = g
	for i in range(enemy_defs.size()):
		var ids: Variant = enemy_defs[i].get("items", [])
		if ids is Array:
			var g: Array = []
			for item in ids:
				var t := grant_of(effects_config, str(item))
				if t != "" and t not in g:
					g.append(t)
			if not g.is_empty():
				grants["enemy_%d" % i] = g
	super.setup(player_units, enemy_defs)
	for e in entities:
		fx[e.id] = {"items": e.items.duplicate(), "used": {}, "wound_until": 0, "armor_until": 0, "armor_ratio": 0.0,
			"protect_until": 0, "attacks": 0, "casts": 0, "stacks": 0, "gained": 0, "last_shield": 0, "next": {}}
	for e in entities:
		if "wonder_box" in fx[e.id].items:
			_open_wonder_box(e)
	if bool(_rule("luck_to_stat", true)):
		for e in entities:
			for id in fx[e.id].items:
				e.luck_bonus += int(ItemData.get_item(str(id)).get("stats", {}).get("luck", 0))
	for e in entities:
		for id in fx[e.id].items.duplicate():
			var entry: Dictionary = effects_config.get("items", {}).get(id, {})
			for op in entry.get("ops", []):
				_start_op(e, str(id), op)
	for e in entities:
		var st: Dictionary = fx[e.id]
		st.gained = e.shield
		st.last_shield = e.shield

func _open_wonder_box(e: CombatEntity) -> void:
	var st: Dictionary = fx[e.id]
	st.items.erase("wonder_box")
	e.items.erase("wonder_box")
	var pool: Array = effects_config.get("wonder_box_pool", [])
	var count := 2
	for op in effects_config.get("items", {}).get("wonder_box", {}).get("ops", []):
		if str(op.op) == "wonder_box":
			count = int(op.count)
	var drawn: Array[String] = []
	for n in range(count):
		var eligible: Array[String] = []
		for id in pool:
			if str(id) not in drawn and str(id) not in st.items:
				eligible.append(str(id))
		if eligible.is_empty():
			break
		drawn.append(eligible[item_rng.randi_range(0, eligible.size() - 1)])
	for id in drawn:
		if st.items.size() < 3:
			st.items.append(id)
			e.items.append(id)
			_add_item_stats(e, id)
			_event("wonder_box", "wonder_box", e, e, 0)
			item_events.back()["drawn"] = id

func _start_op(e: CombatEntity, id: String, op: Dictionary) -> void:
	match str(op.op):
		"row_shield":
			for off in [-1, 0, 1]:
				var ally := entity_at(e.x + off, e.y)
				if ally == null or ally.team != e.team:
					continue
				if off != 0:
					var s := ceili(float(op.ratio) * ally.max_hp)
					ally.shield += s
					_event(id, "row_shield", e, ally, s)
				ally.safeguard_until = maxi(ally.safeguard_until, int(op.safeguard_ms))
		"row_speed":
			for off in [-1, 0, 1]:
				var other := entity_at(e.x + off, e.y)
				if other != null:
					other.speed += int(op.amount)
		"row_max_pp_ratio":
			for off in [-1, 0, 1]:
				var other := entity_at(e.x + off, e.y)
				if other != null:
					other.max_pp = roundi(float(op.ratio) * other.max_pp)
					other.pp = mini(other.pp, other.max_pp)
		"base_atk_ratio":
			e.atk += roundi(_base_stat(e, "atk") * float(op.ratio))
		"self_burn":
			e.burn_until = CombatData.LIMIT + 1000
			e.burn_next = int(synergy_config.get("status_rules", {}).get("tick_ms", 1000))
			e.burn_source = e.id
		"safeguard":
			e.safeguard_until = maxi(e.safeguard_until, int(op.ms))
		"dodge":
			e.dodge += float(op.amount)
		"periodic_stat", "periodic_heal_area":
			fx[e.id].next[id] = int(op.every_ms)

# ---------- synergies with type grants ----------
func _apply_synergies(player_units: Array[UnitData]) -> void:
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
	var counts := compute_counts(actual_units, synergy_config, effects_config)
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

# ---------- periodic ----------
func _update(u: CombatEntity) -> void:
	var st: Dictionary = fx.get(u.id, {})
	if not st.is_empty():
		_sync_shield(u)
		_periodic(u, st)
	if u.hp > 0:
		super._update(u)

func _sync_shield(e: CombatEntity) -> void:
	var st: Dictionary = fx.get(e.id, {})
	if st.is_empty():
		return
	if e.shield > int(st.last_shield):
		st.gained = int(st.gained) + e.shield - int(st.last_shield)
	st.last_shield = e.shield

func _periodic(u: CombatEntity, st: Dictionary) -> void:
	for id in st.items.duplicate():
		if not st.next.has(id) or time_ms < int(st.next[id]):
			continue
		var entry: Dictionary = effects_config.get("items", {}).get(id, {})
		for op in entry.get("ops", []):
			match str(op.op):
				"periodic_stat":
					match str(op.stat):
						"ap": u.ap += int(op.amount)
						"speed": u.speed += int(op.amount)
						"atk": u.atk += int(op.amount)
					_event(id, "periodic_stat", u, u, int(op.amount))
					st.next[id] = int(st.next[id]) + int(op.every_ms)
				"periodic_heal_area":
					for ally in alive(u.team):
						if _distance(u.cell(), ally.cell()) > int(op.radius):
							continue
						var power := roundi(float(op.ratio) * ally.max_hp)
						var ast: Dictionary = fx.get(ally.id, {})
						if not ast.is_empty() and time_ms < int(ast.wound_until):
							continue
						var healed := mini(power, maxi(0, ally.max_hp - ally.hp))
						_heal_synergy(ally, power)
						var over := power - healed
						if over > 0:
							ally.add_pp(roundi(float(op.overheal_pp_ratio) * over))
						if healed > 0:
							_event(id, "periodic_heal_area", u, ally, healed)
					st.next[id] = int(st.next[id]) + int(op.every_ms)

func _heal_synergy(unit: CombatEntity, power: int, overheal := 0.0) -> void:
	var st: Dictionary = fx.get(unit.id, {})
	if not st.is_empty() and time_ms < int(st.wound_until):
		return
	super._heal_synergy(unit, power, overheal)

# ---------- statuses ----------
func _item_burn(dst: CombatEntity, src: CombatEntity, ms: int) -> void:
	if src.team != dst.team and _status_blocked(dst):
		return
	var interval := int(synergy_config.get("status_rules", {}).get("tick_ms", 1000))
	if dst.burn_until <= time_ms:
		dst.burn_next = time_ms + interval
	dst.burn_until = maxi(dst.burn_until, time_ms + ms)
	dst.burn_source = src.id

func _wound(dst: CombatEntity, src: CombatEntity, ms: int) -> void:
	var st: Dictionary = fx.get(dst.id, {})
	if st.is_empty() or (src.team != dst.team and _status_blocked(dst)):
		return
	st.wound_until = maxi(int(st.wound_until), time_ms + ms)

func _armor_break(dst: CombatEntity, src: CombatEntity, ms: int, ratio: float) -> void:
	var st: Dictionary = fx.get(dst.id, {})
	if st.is_empty() or (src.team != dst.team and _status_blocked(dst)):
		return
	st.armor_until = maxi(int(st.armor_until), time_ms + ms)
	st.armor_ratio = ratio

func _tick_synergy(u: CombatEntity) -> void:
	if u.curse_death_at > 0 and time_ms >= u.curse_death_at:
		var source := _entity_by_id(u.curse_source)
		if source == null:
			source = u
		u.curse_death_at = 0
		_synergy_damage(source, u, u.hp + u.shield, false, true)
		return
	if u.heal_interval_ms > 0 and time_ms >= u.next_heal_ms:
		_heal_synergy(u, u.interval_heal, u.overheal_ratio)
		u.next_heal_ms += u.heal_interval_ms
	var rules: Dictionary = synergy_config.get("status_rules", {})
	var interval := int(rules.get("tick_ms", 1000))
	var ratio := float(rules.get("max_hp_ratio", 0.05))
	var vest := 1.0
	for op in _ops_of(u, "dot_reduction"):
		vest *= float(op.ratio)
	if u.burn_next > 0 and u.burn_next <= u.burn_until and time_ms >= u.burn_next:
		var fire_multiplier := float(rules.get("fire_burn_multiplier", 0.5)) if "FIRE" in u.types else 1.0
		var source := _entity_by_id(u.burn_source)
		if source != null:
			_synergy_damage(source, u, maxi(1, roundi(u.max_hp * ratio * fire_multiplier * vest)), false, true)
		u.burn_next += interval
	if u.hp > 0 and u.poison_next > 0 and u.poison_next <= u.poison_until and time_ms >= u.poison_next:
		var source := _entity_by_id(u.poison_source)
		if source != null:
			_synergy_damage(source, u, maxi(1, roundi(u.max_hp * ratio * u.poison_stacks * vest)), false, true)
		u.poison_next += interval
	if u.burn_until <= time_ms:
		u.burn_until = 0
		u.burn_next = 0
	if u.poison_until <= time_ms:
		u.poison_until = 0
		u.poison_next = 0
		u.poison_stacks = 0

# ---------- basic attack ----------
func _single_basic_attack(u: CombatEntity, target: CombatEntity) -> void:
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
	if use_synergies:
		for op in _ops_of(u, "true_part"):
			true_part += roundi(power * float(op.ratio))
		power -= true_part
	var dealt := damage(u, target, power)
	if true_part > 0 and dealt > 0 and target.hp > 0:
		dealt += _synergy_damage(u, target, true_part, false, true)
	var killed := target.hp <= 0
	if use_synergies:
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
		_after_attack(u, target, dealt, crit, killed, power, true_part)

func _after_attack(u: CombatEntity, target: CombatEntity, dealt: int, crit: bool, killed: bool, phys: int, true_part: int) -> void:
	for op in _ops_of(u, "armor_break_on_hit"):
		if dealt > 0 and target.hp > 0:
			_armor_break(target, u, int(op.ms), float(op.reduction))
			_event(str(op.item), "armor_break_on_hit", u, target, int(op.ms))
	for op in _ops_of(u, "on_attack_stat"):
		match str(op.stat):
			"speed": u.speed += int(op.amount)
			"atk": u.atk += int(op.amount)
			"ap": u.ap += int(op.amount)
		_event(str(op.item), "on_attack_stat", u, u, int(op.amount))
	for op in _ops_of(u, "on_attack_pp"):
		var gain := int(op.amount) + (int(op.kill_bonus) if killed else 0)
		u.add_pp(gain)
		_event(str(op.item), "on_attack_pp", u, u, gain)
	for op in _ops_of(u, "crit_pp_steal"):
		if crit and dealt > 0:
			var steal := mini(target.pp, int(op.amount))
			if steal > 0:
				u.add_pp(steal)
				target.pp -= steal
				_event(str(op.item), "crit_pp_steal", u, target, steal)
	for op in _ops_of(u, "crit_shield"):
		if crit and dealt > 0:
			var s := ceili(float(op.ratio) * dealt)
			u.shield += s
			_event(str(op.item), "crit_shield", u, u, s)
	for op in _ops_of(u, "chain_lightning"):
		var st: Dictionary = fx[u.id]
		st.attacks = int(st.attacks) + 1
		if int(st.attacks) >= int(op.every):
			st.attacks = 0
			var near := _closest_enemies(u)
			for i in range(mini(int(op.bounces), near.size())):
				var e: CombatEntity = near[i]
				if e.hp <= 0:
					continue
				var d := _item_damage(u, e, int(op.damage), true, false)
				e.pp = maxi(0, e.pp - int(op.pp_burn))
				_event(str(op.item), "chain_lightning", u, e, d)
	for op in _ops_of(u, "splash_attack"):
		if dealt <= 0:
			continue
		var luck := float(u.luck_bonus)
		var chance := minf(1.0, pow(float(op.chance), 1.0 - luck / 100.0))
		if item_rng.randf() >= chance:
			continue
		var second: CombatEntity = null
		for e in alive(1 - u.team):
			if e == target or _distance(e.cell(), target.cell()) != 1:
				continue
			if second == null or e.hp < second.hp:
				second = e
		if second == null:
			continue
		var d2 := 0
		var p2 := roundi(phys * float(op.ratio))
		var t2 := roundi(true_part * float(op.ratio))
		if p2 > 0:
			d2 += damage(u, second, p2)
		if t2 > 0 and second.hp > 0:
			d2 += _synergy_damage(u, second, t2, false, true)
		if d2 > 0 and second.hp > 0:
			_apply_on_hit(u, second)
			for rf in _ops_of(u, "armor_break_on_hit"):
				_armor_break(second, u, int(rf.ms), float(rf.reduction))
		_event(str(op.item), "splash_attack", u, second, d2)
	for op in _ops_of(target, "retaliate_melee"):
		if dealt <= 0 or u.hp <= 0 or _retaliating or _distance(u.cell(), target.cell()) != 1 or _has(u, "retaliation_immune"):
			continue
		var r := roundi(float(op.base) + float(op.def_ratio) * target.def)
		_retaliating = true
		var d3 := _item_damage(target, u, r, false, true)
		_retaliating = false
		_wound(u, target, int(op.wound_ms))
		_event(str(op.item), "retaliate_melee", target, u, d3)

func _closest_enemies(u: CombatEntity) -> Array[CombatEntity]:
	var list := alive(1 - u.team)
	var keyed: Array = []
	for i in range(list.size()):
		keyed.append([_distance(u.cell(), list[i].cell()), i])
	keyed.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array[CombatEntity] = []
	for k in keyed:
		out.append(list[int(k[1])])
	return out

func _item_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if not special:
		return _synergy_damage(src, dst, power, false, true_damage)
	var saved := src.ap
	src.ap = 0
	var dealt := _synergy_damage(src, dst, power, true, true_damage)
	src.ap = saved
	return dealt

# ---------- cast ----------
func cast(u: CombatEntity, target: CombatEntity) -> void:
	super.cast(u, target)
	var st: Dictionary = fx.get(u.id, {})
	if st.is_empty() or u.hp <= 0:
		return
	st.casts = int(st.casts) + 1
	for op in _ops_of(u, "cast_pp"):
		var gain := maxi(0, mini(u.max_pp - int(op.cap_offset), roundi(float(op.ratio) * u.max_pp + int(op.per_cast) * int(st.casts))))
		u.add_pp(gain)
		_event(str(op.item), "cast_pp", u, u, gain)
	for op in _ops_of(u, "cast_shield"):
		var s := roundi(float(op.ratio) * u.max_pp)
		u.shield += s
		_event(str(op.item), "cast_shield", u, u, s)

func _ability_hit(src: CombatEntity, dst: CombatEntity, power: int, require_status: bool) -> int:
	if dst.hp > 0 and not (require_status and dst.paralysis <= 0 and dst.fatigue <= 0):
		for op in _ops_of(src, "ability_crit"):
			if item_rng.randf() < float(_rule("base_crit_chance", 0.12)) + src.crit_chance_bonus:
				var boosted := roundi(power * (float(_rule("base_crit_power", 1.5)) + src.crit_power_bonus))
				if use_synergies and dst.crit_reduction > 0:
					boosted = power + roundi((boosted - power) * (1.0 - dst.crit_reduction))
				_event(str(op.item), "ability_crit", src, dst, boosted)
				power = boosted
			break
	return super._ability_hit(src, dst, power, require_status)

# ---------- damage ----------
func _synergy_damage(src: CombatEntity, dst: CombatEntity, power: int, special: bool, true_damage: bool) -> int:
	if dst.hp <= 0 or power <= 0:
		return 0
	var ds: Dictionary = fx.get(dst.id, {})
	if not ds.is_empty():
		_sync_shield(dst)
		if time_ms < int(ds.protect_until):
			return 0
	var amount := power
	var reflect := 0
	if not true_damage:
		var can_dodge := not (src.team != dst.team and _has(src, "dodge_ignore"))
		if can_dodge and dst.dodge > 0.0 and dst.paralysis <= 0 and _synergy_roll(dst.dodge):
			return 0
		var scaled_power := float(power)
		if special:
			scaled_power *= maxf(0.0, 1.0 + src.ap / 100.0)
			if scaled_power <= 0.0:
				return 0
		var armor := dst.spe_def if special else dst.def
		if not ds.is_empty() and time_ms < int(ds.armor_until):
			armor = roundi(armor * (1.0 - float(ds.armor_ratio)))
		var reduced := scaled_power * 20.0 / maxf(1.0, 20.0 + armor)
		for op in _ops_of(dst, "damage_reduction"):
			reduced *= float(op.ratio)
		amount = maxi(1, roundi(reduced) - dst.damage_block)
		if special and not _retaliating and src != dst and src.team != dst.team and _has(dst, "reflect_special") and not _has(src, "retaliation_immune"):
			reflect = maxi(0, roundi(scaled_power - scaled_power * 20.0 / maxf(1.0, 20.0 + armor)))
	var hit := amount
	if src != dst and dst.shield > 0:
		for op in _ops_of(src, "shield_breaker"):
			hit = amount + mini(roundi(dst.shield * float(op.bonus_cap_ratio)), amount)
	var absorbed := mini(dst.shield, hit)
	var residual := hit - absorbed
	var protected := false
	for op in _ops_of(dst, "low_hp_protect"):
		if dst.hp - residual < float(op.threshold) * dst.max_hp:
			_consume(dst, str(op.item))
			ds.protect_until = time_ms + int(op.protect_ms)
			dst.add_pp(int(op.pp))
			_event(str(op.item), "low_hp_protect", src, dst, residual)
			residual = 0
			protected = true
		break
	if not protected and residual >= dst.hp and not _has(dst, "cover_ally"):
		for ally in alive(dst.team):
			if ally != dst and _distance(ally.cell(), dst.cell()) == 1 and _has(ally, "cover_ally"):
				_event(_ops_of(ally, "cover_ally")[0].item, "cover_ally", dst, ally, power)
				return _synergy_damage(src, ally, power, special, true_damage)
	dst.shield -= absorbed
	var hp_loss := mini(dst.hp, residual)
	var revived := false
	if hp_loss > 0 and dst.hp - hp_loss <= 0:
		for op in _ops_of(dst, "resurrect"):
			_consume(dst, str(op.item))
			revived = true
			_event(str(op.item), "resurrect", src, dst, dst.max_hp)
			break
	if revived:
		dst.hp = dst.max_hp
		dst.burn_until = 0
		dst.burn_next = 0
		dst.poison_until = 0
		dst.poison_next = 0
		dst.poison_stacks = 0
		dst.paralysis = 0
		dst.fatigue = 0
		dst.curse_death_at = 0
		ds.wound_until = 0
		ds.armor_until = 0
	else:
		dst.hp -= hp_loss
	amount = absorbed + hp_loss
	if amount > 0:
		dst.add_pp(3)
		_emit("damage", src, dst, amount)
	if src != dst and src.team != dst.team and src.lifesteal > 0:
		_heal_synergy(src, ceili(amount * src.lifesteal))
	if dst.hp <= 0:
		_emit("death", src, dst)
		if src != dst and src.team != dst.team and src.gold_on_kill > 0:
			emera_gold += src.gold_on_kill
		_field_death(dst)
	if ds.is_empty():
		return amount
	if absorbed > 0 and dst.shield == 0:
		for op in _ops_of(dst, "shield_explode"):
			_explode(dst, str(op.item), float(op.ratio))
			break
	ds.last_shield = dst.shield
	if amount > 0 and dst.hp > 0:
		for op in _ops_of(dst, "damage_stacks"):
			if int(ds.stacks) < int(op.max_stacks):
				ds.stacks = int(ds.stacks) + 1
				if int(ds.stacks) % int(op.every) == 0:
					dst.atk += int(op.atk)
					dst.def += int(op.defense)
					dst.speed += int(op.speed)
					_event(str(op.item), "damage_stacks", dst, dst, int(ds.stacks))
	if special and amount > 0 and src != dst and dst.hp > 0:
		for op in _ops_of(src, "special_burn"):
			_item_burn(dst, src, int(op.burn_ms))
			var delta := int(op.spe_def)
			if delta < 0 and _has(dst, "debuff_invert"):
				delta = -delta
			if src.team == dst.team or not _status_blocked(dst) or delta > 0:
				dst.spe_def = maxi(0, dst.spe_def + delta)
			_event(str(op.item), "special_burn", src, dst, delta)
	if reflect > 0 and src.hp > 0:
		_retaliating = true
		var back := _item_damage(dst, src, reflect, true, false)
		_retaliating = false
		_event(_ops_of(dst, "reflect_special")[0].item if _has(dst, "reflect_special") else "power_lens", "reflect_special", dst, src, back)
	if dst.hp < dst.max_hp:
		for op in _ops_of(dst, "low_hp_smoke"):
			if dst.hp < float(op.threshold) * dst.max_hp:
				_smoke(dst, str(op.item), op)
			break
	return amount

func _explode(e: CombatEntity, item: String, ratio: float) -> void:
	_consume(e, item)
	var st: Dictionary = fx[e.id]
	var dmg := roundi(ratio * int(st.gained))
	_event(item, "shield_explode", e, e, dmg)
	if dmg <= 0:
		return
	for x in alive(1 - e.team):
		if _distance(x.cell(), e.cell()) <= 1:
			_item_damage(e, x, dmg, true, false)

func _smoke(e: CombatEntity, item: String, op: Dictionary) -> void:
	_consume(e, item)
	for x in alive(1 - e.team):
		if _distance(x.cell(), e.cell()) <= 1 and not _status_blocked(x):
			x.paralysis = maxi(x.paralysis, int(op.paralysis_ms))
	if e.hp > 0:
		e.shield += int(op.shield)
		var c := _teleport_cell(e)
		if c.x >= 0 and c != e.cell():
			e.x = c.x
			e.y = c.y
			_emit("move", e, e)
	_event(item, "low_hp_smoke", e, e, int(op.shield) if e.hp > 0 else 0)
