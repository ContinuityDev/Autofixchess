extends SceneTree

# Synergy effects S3 reference. Run from the project root after --import:
#   godot --headless --path . --script /absolute/path/to/tools/synergy_s3_reference.gd
# Goldens never print Vector2 / Rect2 / floats with str(): floats use pct().

var syn: Dictionary = {}
var c2: Dictionary = {}
var c3: Dictionary = {}
var fails: int = 0

func pct(v: float) -> String:
	return str(roundi(v * 100.0))

func out(s: String) -> void:
	print(s)

func mk(id: String, x: int, y: int, stars: int = 1, items: Array = []) -> UnitData:
	var u := UnitData.new(id, id, "Common", stars, x, y)
	for it in items:
		u.items.append(str(it))
	return u

func full_syn() -> Dictionary:
	var s: Dictionary = SynergyModel.load_config()
	RosterData.inject_types(RosterData.load_config(2), s)
	UniqueData.inject_types(UniqueData.load_config(), s)
	EvoData.inject_types(EvoData.load_config(), s)
	SynergyEffectsData.inject_synergy_config(c2, s)
	SynergyS3Data.inject_synergy_config(c3, s)
	return s

func model(seed: int = 1, enemy: bool = true, s3: bool = true) -> SynergyS3CombatModel:
	var m := SynergyS3CombatModel.new(seed, false)
	m.use_synergies = true
	m.synergy_config = syn
	m.effects_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/item_effects.json"))
	m.berries_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/berries.json"))
	m.s2_config = c2
	m.s2_enemy_synergies = enemy
	m.s3_config = c3 if s3 else {}
	RosterData.inject_species(RosterData.load_config(2), m)
	UniqueData.inject_species(UniqueData.load_config(), m)
	EvoData.inject_species(EvoData.load_config(), m)
	return m

func ent(m, id: String) -> CombatEntity:
	for e in m.entities:
		if e.id == id:
			return e
	return null

func st(m, id: String) -> Dictionary:
	return m.s3_state.get(id, {})

# Scratch copy of the synergy config where some species also carry a type (to reach high tiers).
func scratch(extra: Dictionary) -> Dictionary:
	var s: Dictionary = syn.duplicate(true)
	var types: Dictionary = s.species_types
	for sid in extra:
		if not types.has(sid):
			types[sid] = []
		var list: Array = types[sid]
		if str(extra[sid]) not in list:
			list.append(str(extra[sid]))
	return s

func unit_str(m, id: String) -> String:
	var e: CombatEntity = ent(m, id)
	if e == null:
		return id + " missing"
	return "%s hp=%d/%d atk=%d ap=%d spd=%d spd_def=%d shield=%d pp=%d/%d cd=%d cell=%d,%d" % [id, e.hp, e.max_hp, e.atk, e.ap, e.speed,
		e.spe_def, e.shield, e.pp, e.max_pp, e.cooldown, e.x, e.y]

func ev_str(m, types: Array = []) -> String:
	var parts: Array[String] = []
	for ev in m.s3_events:
		if types.is_empty() or str(ev.type) in types:
			var extra := ""
			if str(ev.type) == "knockback":
				extra = " from=%d,%d to=%d,%d" % [int(ev.from_x), int(ev.from_y), int(ev.to_x), int(ev.to_y)]
			parts.append("%d:%s:%s>%s:%d%s" % [int(ev.t), str(ev.type), str(ev.src), str(ev.dst), int(ev.amount), extra])
	return " | ".join(parts)

func _initialize() -> void:
	c2 = SynergyEffectsData.load_config()
	c3 = SynergyS3Data.load_config()
	if c3.is_empty() or c2.is_empty():
		print("REFERENCE fails=1 (data/synergy_s3/s3.json missing or invalid)")
		quit(1)
		return
	syn = full_syn()
	_data()
	_monster()
	_fossil()
	_sound()
	_fighting()
	_ice()
	_grass()
	_enemy()
	_same()
	_fight()
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _data() -> void:
	var bad := {"version": 1}
	out("DATA valid=%s invalid_rejected=%s missing_rejected=%s" % [str(SynergyS3Data.validate(c3)), str(not SynergyS3Data.validate(bad)),
		str(SynergyS3Data.load_config("res://data/synergy_s3/none.json").is_empty())])
	var tiers: Array[String] = []
	for n in range(0, 10):
		tiers.append(str(SynergyS3Data.tier_for(n, [2, 4, 6, 8])))
	out("DATA tiers 0..9 = %s" % ",".join(tiers))
	var base_syn: Dictionary = SynergyModel.load_config()
	RosterData.inject_types(RosterData.load_config(2), base_syn)
	out("DATA before restore swinub=%s piloswine=%s mamoswine=%s ice_defined=%s" % [",".join(base_syn.species_types.get("swinub", [])),
		",".join(base_syn.species_types.get("piloswine", [])), ",".join(base_syn.species_types.get("mamoswine", [])), str(base_syn.types.has("ICE"))])
	var once: Dictionary = syn.duplicate(true)
	SynergyS3Data.inject_synergy_config(c3, once)
	out("DATA after restore swinub=%s piloswine=%s mamoswine=%s ice_defined=%s ice_thresholds=%s idempotent=%s" % [",".join(syn.species_types.get("swinub", [])),
		",".join(syn.species_types.get("piloswine", [])), ",".join(syn.species_types.get("mamoswine", [])), str(syn.types.has("ICE")),
		",".join(_ints(syn.types.ICE.thresholds)), str(JSON.stringify(once) == JSON.stringify(syn))])

func _ints(a: Array) -> Array[String]:
	var r: Array[String] = []
	for v in a:
		r.append(str(int(v)))
	return r

func _monster() -> void:
	# tier 1: two MONSTER units; kill buffs and Flinch on attack
	var m := model(1)
	var units: Array[UnitData] = [mk("larvitar", 0, 1), mk("gible", 1, 1)]
	m.setup(units, [{"species": "caterpie", "x": 0, "y": 1}, {"species": "magikarp", "x": 1, "y": 1}])
	var l: CombatEntity = ent(m, "larvitar")
	out("MONSTER tier=%d larvitar=%s" % [m.s3_tier(0, "monster"), unit_str(m, "larvitar")])
	var e0: CombatEntity = ent(m, "enemy_0")
	m._synergy_damage(l, e0, 9999, false, true)
	out("MONSTER kill1 victim_max=%d | %s" % [e0.max_hp, unit_str(m, "larvitar")])
	var flinches := 0
	var attacks := 0
	for seed in range(1, 41):
		var mm := model(seed)
		var mu: Array[UnitData] = [mk("larvitar", 0, 1), mk("gible", 1, 1)]
		mm.setup(mu, [{"species": "geodude", "x": 0, "y": 1}, {"species": "aron", "x": 2, "y": 1}])
		for e in mm.entities:
			e.max_hp *= 20
			e.hp = e.max_hp
		for k in range(250):
			mm.step()
		for ev in mm.events:
			if str(ev.type) == "attack" and str(ev.src) in ["larvitar", "gible"]:
				attacks += 1
		for ev in mm.s3_events:
			if str(ev.type) == "flinch":
				flinches += 1
	out("MONSTER flinch over 40 seeds: monster attacks=%d flinches=%d" % [attacks, flinches])
	# Flinch shield bypass
	for fl in [false, true]:
		var mf := model(1)
		var fu: Array[UnitData] = [mk("pikachu", 0, 1)]
		mf.setup(fu, [{"species": "larvitar", "x": 0, "y": 1}])
		var p: CombatEntity = ent(mf, "pikachu")
		p.shield = 100
		if fl:
			mf.trigger_flinch(p, ent(mf, "enemy_0"), 3000)
		var d: int = mf._synergy_damage(ent(mf, "enemy_0"), p, 30, false, true)
		out("MONSTER flinch=%s shield100 true30: dealt=%d hp=%d shield=%d flinched=%s" % [str(fl), d, p.hp, p.shield, str(mf.is_flinched(p))])
	var mt := model(1)
	var tu: Array[UnitData] = [mk("pikachu", 0, 1)]
	mt.setup(tu, [{"species": "larvitar", "x": 0, "y": 1}])
	var pt: CombatEntity = ent(mt, "pikachu")
	mt.trigger_flinch(pt, ent(mt, "enemy_0"), 3000)
	mt.time_ms = 2980
	var before: bool = mt.is_flinched(pt)
	mt.time_ms = 3000
	out("MONSTER flinch timing: at2980=%s at3000=%s" % [str(before), str(mt.is_flinched(pt))])
	# Merciless (tier 4) via scratch types
	for scen in ["lowest", "ally"]:
		var m4 := model(2)
		m4.synergy_config = scratch({"pikachu": "MONSTER", "eevee": "MONSTER"})
		var m4u: Array[UnitData] = [mk("larvitar", 0, 1), mk("gible", 1, 1), mk("aron", 2, 1), mk("seviper", 3, 1), mk("carnivine", 4, 1),
			mk("treecko", 5, 1), mk("pikachu", 6, 1), mk("eevee", 7, 1)]
		m4.setup(m4u, [{"species": "timburr", "x": 0, "y": 1, "stars": 3}, {"species": "caterpie", "x": 2, "y": 1}, {"species": "magikarp", "x": 4, "y": 1}])
		var lv: CombatEntity = ent(m4, "larvitar")
		lv.x = 2
		lv.y = 3
		var s: CombatEntity = ent(m4, "enemy_0")
		s.x = 3
		s.y = 3
		var c: CombatEntity = ent(m4, "enemy_1")
		c.x = 2
		c.y = 4
		var gk: CombatEntity = ent(m4, "enemy_2")
		gk.x = 7
		gk.y = 5
		for e in m4.entities:
			e.cooldown = 100000
		lv.cooldown = 0
		lv.pp = 0
		c.hp = 12
		if scen == "ally":
			var gb: CombatEntity = ent(m4, "gible")
			gb.x = 1
			gb.y = 3
			gb.hp = 8
		var hp_before := {}
		for e in m4.entities:
			hp_before[e.id] = e.hp
		m4._update(lv)
		var hit: Array[String] = []
		for e in m4.entities:
			if int(hp_before[e.id]) != e.hp or e.shield > 0:
				hit.append(e.id)
		out("MERCILESS %s tier=%d merciless=%s attacked=%s target_id=%s" % [scen, m4.s3_tier(0, "monster"), str(st(m4, "larvitar").get("merciless", false)),
			",".join(hit), lv.target_id])
	# Merciless last-enemy bonus
	var ml := model(2)
	ml.synergy_config = scratch({"pikachu": "MONSTER", "eevee": "MONSTER"})
	var mlu: Array[UnitData] = [mk("larvitar", 0, 1), mk("gible", 1, 1), mk("aron", 2, 1), mk("seviper", 3, 1), mk("carnivine", 4, 1),
		mk("treecko", 5, 1), mk("pikachu", 6, 1), mk("eevee", 7, 1)]
	ml.setup(mlu, [{"species": "caterpie", "x": 2, "y": 1}, {"species": "magikarp", "x": 4, "y": 1}])
	var lk: CombatEntity = ent(ml, "larvitar")
	ml._synergy_damage(lk, ent(ml, "enemy_0"), 9999, false, true)
	out("MERCILESS kill1 tier=%d | %s" % [ml.s3_tier(0, "monster"), unit_str(ml, "larvitar")])
	ml._synergy_damage(lk, ent(ml, "enemy_1"), 9999, false, true)
	out("MERCILESS kill2 (last) | %s | %s" % [unit_str(ml, "larvitar"), ev_str(ml, ["monster_kill", "merciless"])])

func _fossil() -> void:
	for tier_case in [1, 3]:
		var m := model(1)
		if tier_case == 3:
			m.synergy_config = scratch({"pikachu": "FOSSIL", "eevee": "FOSSIL", "machop": "FOSSIL", "aron": "FOSSIL"})
		var units: Array[UnitData] = [mk("omanyte", 0, 1), mk("aerodactyl", 1, 1)]
		if tier_case == 3:
			units.append_array([mk("pikachu", 2, 1), mk("eevee", 3, 1), mk("machop", 4, 1), mk("aron", 5, 1)])
		m.setup(units, [{"species": "geodude", "x": 0, "y": 1}])
		var o: CombatEntity = ent(m, "omanyte")
		var src: CombatEntity = ent(m, "enemy_0")
		var maxhp := o.max_hp
		o.hp = floori(0.6 * float(maxhp))
		var start := unit_str(m, "omanyte")
		var d1: int = m._synergy_damage(src, o, maxi(1, floori(0.1 * float(maxhp))), false, true)
		var after1 := unit_str(m, "omanyte")
		var used1 := str(st(m, "omanyte").get("fossil_used", false))
		var d2: int = m._synergy_damage(src, o, maxi(1, floori(0.3 * float(maxhp))), false, true)
		out("FOSSIL tier=%d(case %d) start %s | small hit dealt=%d %s used=%s | trigger hit dealt=%d %s used=%s" % [m.s3_tier(0, "fossil"), tier_case, start, d1, after1,
			used1, d2, unit_str(m, "omanyte"), str(st(m, "omanyte").get("fossil_used", false))])
		var d3: int = m._synergy_damage(src, o, 5, false, true)
		out("FOSSIL tier=%d(case %d) next hit dealt=%d %s | %s" % [m.s3_tier(0, "fossil"), tier_case, d3, unit_str(m, "omanyte"), ev_str(m, ["fossil"])])
	# lethal hit is survived by the trigger
	var m := model(1)
	var units: Array[UnitData] = [mk("omanyte", 0, 1), mk("aerodactyl", 1, 1)]
	m.setup(units, [{"species": "geodude", "x": 0, "y": 1}])
	var o: CombatEntity = ent(m, "omanyte")
	o.hp = 20
	var d: int = m._synergy_damage(ent(m, "enemy_0"), o, 500, false, true)
	out("FOSSIL lethal hp20 hit500: dealt=%d %s deaths=%d" % [d, unit_str(m, "omanyte"), _deaths(m, "omanyte")])
	# non-fossil holder is unaffected
	var mn := model(1)
	mn.setup(units, [{"species": "geodude", "x": 0, "y": 1}])
	var a: CombatEntity = ent(mn, "aerodactyl")
	a.hp = 20
	var dn: int = mn._synergy_damage(ent(mn, "enemy_0"), a, 25, false, true)
	out("FOSSIL aerodactyl hp20 hit25: dealt=%d %s" % [dn, unit_str(mn, "aerodactyl")])

func _count(m, kind: String) -> int:
	var n := 0
	for ev in m.s3_events:
		if str(ev.type) == kind:
			n += 1
	return n

func _deaths(m, id: String) -> int:
	var n := 0
	for ev in m.events:
		if str(ev.type) == "death" and str(ev.dst) == id:
			n += 1
	return n

func _sound() -> void:
	for tier_case in [1, 2, 3]:
		var m := model(1)
		if tier_case >= 2:
			m.synergy_config = scratch({"pikachu": "SOUND"})
		if tier_case >= 3:
			m.synergy_config = scratch({"pikachu": "SOUND", "eevee": "SOUND", "machop": "SOUND"})
		var units: Array[UnitData] = [mk("zubat", 0, 1), mk("whismur", 1, 1), mk("fuecoco", 2, 1)]
		if tier_case >= 2:
			units.append(mk("pikachu", 3, 1))
		if tier_case >= 3:
			units.append(mk("eevee", 4, 1))
			units.append(mk("machop", 5, 1))
		m.setup(units, [{"species": "machop", "x": 0, "y": 1}])
		var z: CombatEntity = ent(m, "zubat")
		m.cast(z, ent(m, "enemy_0"))
		var parts: Array[String] = []
		for e in m.entities:
			parts.append("%s atk=%d spd=%d pp=%d" % [e.id, e.atk, e.speed, e.pp])
		out("SOUND case=%d tier=%d after zubat cast | %s" % [tier_case, m.s3_tier(0, "sound"), " ".join(parts)])
	# tier 3 PP respects Silence
	var m := model(1)
	m.synergy_config = scratch({"pikachu": "SOUND", "eevee": "SOUND", "machop": "SOUND"})
	var units: Array[UnitData] = [mk("zubat", 0, 1), mk("whismur", 1, 1), mk("fuecoco", 2, 1), mk("pikachu", 3, 1), mk("eevee", 4, 1), mk("machop", 5, 1)]
	m.setup(units, [{"species": "machop", "x": 0, "y": 1}])
	var p: CombatEntity = ent(m, "pikachu")
	var w: CombatEntity = ent(m, "whismur")
	m.trigger_silence(p, ent(m, "enemy_0"), 5000)
	# the cry happens inside zubat's own update (as in a fight), so the S2 Silence PP rule applies
	var z3: CombatEntity = ent(m, "zubat")
	z3.pp = z3.max_pp
	z3.cooldown = 0
	var cries0 := _count(m, "sound_cry")
	for k in range(50):
		m.step()
		if _count(m, "sound_cry") > cries0:
			break
	out("SOUND tier3 cry during fight tick t=%d: silenced pikachu pp=%d silenced=%s | whismur pp=%d | %s" % [m.time_ms, p.pp, str(m.is_silenced(p)), w.pp,
		ev_str(m, ["sound_cry"])])
	# non-SOUND caster does not cry
	# a silenced SOUND holder cannot cast, so no cry
	var cries_before := _count(m, "sound_cry")
	var z2: CombatEntity = ent(m, "zubat")
	m.trigger_silence(z2, ent(m, "enemy_0"), 5000)
	z2.pp = z2.max_pp
	for k in range(100):
		m.step()
		if not m.is_silenced(z2):
			break
	out("SOUND silenced zubat could not cast: silenced=%s cries %d -> %d" % [str(m.is_silenced(z2)), cries_before, _count(m, "sound_cry")])
	m.cast(ent(m, "pikachu"), ent(m, "enemy_0"))
	out("SOUND pikachu cast | whismur atk=%d spd=%d pp=%d | %s" % [w.atk, w.speed, w.pp, ev_str(m, ["sound_cry"])])

func _fighting() -> void:
	var m := model(1)
	var units: Array[UnitData] = [mk("machop", 0, 1), mk("timburr", 1, 1)]
	m.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
	var f: CombatEntity = ent(m, "machop")
	var p: CombatEntity = ent(m, "enemy_0")
	f.x = 2
	f.y = 2
	p.x = 2
	p.y = 3
	p.max_hp = 100000
	p.hp = p.max_hp
	f.max_hp = 100000
	f.hp = f.max_hp
	f.target_id = p.id
	for i in range(9):
		m._synergy_damage(p, f, 10, false, false)
	out("FIGHTING tier=%d after 9 hits: blocks=%d | %s" % [m.s3_tier(0, "fighting"), int(st(m, "machop").get("blocks", 0)), unit_str(m, "enemy_0")])
	p.shield = 20
	m._synergy_damage(p, f, 10, false, false)
	out("FIGHTING 10th hit: blocks=%d | attacker %s | %s" % [int(st(m, "machop").get("blocks", 0)), unit_str(m, "enemy_0"), ev_str(m, ["knockback"])])
	# true damage does not count; ranged target is not knocked
	var m2 := model(1)
	m2.setup(units, [{"species": "pikachu", "x": 0, "y": 1}])
	var f2: CombatEntity = ent(m2, "machop")
	var p2: CombatEntity = ent(m2, "enemy_0")
	f2.x = 2
	f2.y = 2
	p2.x = 3
	p2.y = 3
	p2.max_hp = 100000
	p2.hp = p2.max_hp
	f2.max_hp = 100000
	f2.hp = f2.max_hp
	f2.target_id = p2.id
	for i in range(5):
		m2._synergy_damage(p2, f2, 10, false, true)
	for i in range(10):
		m2._synergy_damage(p2, f2, 10, false, false)
	out("FIGHTING 5 true + 10 hits, target range=%d: blocks=%d | attacker %s | %s" % [p2.range, int(st(m2, "machop").get("blocks", 0)), unit_str(m2, "enemy_0"), ev_str(m2, ["knockback"])])
	# full fights: knockbacks happen
	var kb := 0
	var fights := 0
	for seed in range(1, 21):
		var mf := model(seed)
		var fu: Array[UnitData] = [mk("machop", 0, 1), mk("timburr", 1, 1), mk("pawmi", 2, 1), mk("heracross", 3, 1)]
		mf.setup(fu, [{"species": "pikachu", "x": 0, "y": 1}, {"species": "geodude", "x": 1, "y": 1}, {"species": "squirtle", "x": 2, "y": 1}, {"species": "machop", "x": 3, "y": 1}])
		mf.run_until_finished()
		fights += 1
		for ev in mf.s3_events:
			if str(ev.type) == "knockback":
				kb += 1
	out("FIGHTING 20 fights: knockbacks=%d" % kb)

func _ice() -> void:
	var m := model(1)
	var units: Array[UnitData] = [mk("swinub", 0, 1), mk("pikachu", 1, 1, 1, ["ice_stone"]), mk("eevee", 2, 1)]
	m.setup(units, [{"species": "swinub", "x": 0, "y": 1}, {"species": "geodude", "x": 1, "y": 1}])
	var parts: Array[String] = []
	for e in m.entities:
		parts.append("%s types=%s spe_def=%d ice=%s" % [e.id, "+".join(PackedStringArray(e.types)), e.spe_def, str(st(m, e.id).get("ice", false))])
	out("ICE player_tier=%d enemy_tier=%d | %s" % [m.s3_tier(0, "ice"), m.s3_tier(1, "ice"), " ".join(parts)])
	# freeze timing
	var p: CombatEntity = ent(m, "pikachu")
	m.trigger_freeze(p, ent(m, "swinub"), 2000)
	var frozen0: bool = m.is_frozen(p)
	var cell0 := "%d,%d" % [p.x, p.y]
	for k in range(50):
		m.step()
	var mid := "t=%d frozen=%s left=%d cell=%d,%d pp=%d" % [m.time_ms, str(m.is_frozen(p)), int(st(m, "pikachu").get("freeze_left", 0)), p.x, p.y, p.pp]
	for k in range(55):
		m.step()
	out("ICE freeze start=%s cell=%s | %s | t=%d frozen=%s cc_until=%d | %s" % [str(frozen0), cell0, mid, m.time_ms, str(m.is_frozen(p)),
		int(st(m, "pikachu").get("cc_until", 0)), ev_str(m, ["freeze", "unfreeze"])])
	m.trigger_freeze(p, ent(m, "swinub"), 2000)
	out("ICE refreeze during cc cooldown: frozen=%s" % str(m.is_frozen(p)))
	# freeze chance over fights
	var freezes := 0
	var ice_attacks := 0
	for seed in range(1, 41):
		var mi := model(seed)
		var iu: Array[UnitData] = [mk("swinub", 0, 1), mk("pikachu", 1, 1, 1, ["ice_stone"])]
		mi.setup(iu, [{"species": "geodude", "x": 0, "y": 1}, {"species": "aron", "x": 2, "y": 1}])
		for e in mi.entities:
			e.max_hp *= 20
			e.hp = e.max_hp
		for k in range(250):
			mi.step()
		for ev in mi.events:
			if str(ev.type) == "attack" and str(ev.src) in ["swinub", "pikachu"]:
				ice_attacks += 1
		for ev in mi.s3_events:
			if str(ev.type) == "freeze":
				freezes += 1
	out("ICE freeze over 40 seeds: ice attacks=%d freeze attempts=%d" % [ice_attacks, freezes])
	# Sheer Cold (tier 4, scratch)
	for frozen in [false, true]:
		var ms := model(1)
		ms.synergy_config = scratch({"eevee": "ICE", "machop": "ICE", "aron": "ICE", "bulbasaur": "ICE", "charmander": "ICE", "squirtle": "ICE"})
		var su: Array[UnitData] = [mk("swinub", 0, 1), mk("pikachu", 1, 1, 1, ["ice_stone"]), mk("eevee", 2, 1), mk("machop", 3, 1), mk("aron", 4, 1), mk("bulbasaur", 5, 1), mk("charmander", 6, 1), mk("squirtle", 7, 1)]
		ms.setup(su, [{"species": "geodude", "x": 0, "y": 1}])
		var t: CombatEntity = ent(ms, "enemy_0")
		t.max_hp = 10000
		t.hp = 10000
		if frozen:
			ms.trigger_freeze(t, ent(ms, "swinub"), 2000)
		var d: int = ms._synergy_damage(ent(ms, "swinub"), t, 100, false, true)
		var d2: int = ms._synergy_damage(ent(ms, "eevee"), t, 100, false, true)
		out("ICE sheer cold tier=%d frozen=%s: swinub(ICE) hit100 dealt=%d eevee(non-ICE) hit100 dealt=%d spe_def=%d" % [ms.s3_tier(0, "ice"), str(frozen), d, d2,
			ent(ms, "eevee").spe_def])

func _grass() -> void:
	for s3 in [false, true]:
		var m := model(1, true, s3)
		var gu: Array[UnitData] = [mk("bulbasaur", 0, 1, 1, ["oran_berry"]), mk("treecko", 1, 1), mk("snivy", 2, 1), mk("budew", 3, 1), mk("sprigatito", 4, 1),
			mk("sewaddle", 5, 1), mk("carnivine", 6, 1), mk("pikachu", 7, 1, 1, ["leaf_stone"]), mk("eevee", 0, 2, 1, ["leaf_stone"])]
		m.held = {"bulbasaur": "oran_berry"}
		m.setup(gu, [{"species": "machop", "x": 0, "y": 1}])
		var b: CombatEntity = ent(m, "bulbasaur")
		var t: CombatEntity = ent(m, "treecko")
		var before := "bulbasaur ap=%d treecko ap=%d pikachu ap=%d" % [b.ap, t.ap, ent(m, "pikachu").ap]
		var ate: bool = m.eat(b, "manual")
		out("GRASS4 s3=%s tier=%d start %s | bulbasaur ate=%s ap=%d treecko ap=%d | %s" % [str(s3), m.s3_tier(0, "grass"), before, str(ate), b.ap, t.ap, ev_str(m, ["overgrow"])])

func _enemy() -> void:
	for enemy in [true, false]:
		var m := model(1, enemy)
		var units: Array[UnitData] = [mk("pikachu", 0, 1)]
		m.setup(units, [{"species": "larvitar", "x": 0, "y": 1}, {"species": "aron", "x": 1, "y": 1}, {"species": "swinub", "x": 2, "y": 1},
			{"species": "omanyte", "x": 3, "y": 1}, {"species": "aerodactyl", "x": 4, "y": 1}])
		var l: CombatEntity = ent(m, "enemy_0")
		var before := unit_str(m, "enemy_0")
		m._synergy_damage(l, ent(m, "pikachu"), 9999, false, true)
		var o: CombatEntity = ent(m, "enemy_3")
		o.hp = 20
		m._synergy_damage(ent(m, "pikachu"), o, 500, false, true)
		out("ENEMY enemy_synergies=%s tiers1 monster=%d fossil=%d ice=%d | larvitar %s -> %s | omanyte %s" % [str(enemy), m.s3_tier(1, "monster"),
			m.s3_tier(1, "fossil"), m.s3_tier(1, "ice"), before, unit_str(m, "enemy_0"), unit_str(m, "enemy_3")])

func _same() -> void:
	var res: Array[String] = []
	for s3 in [false, true]:
		var m := model(3, true, s3)
		var units: Array[UnitData] = [mk("pikachu", 0, 1), mk("bulbasaur", 1, 1), mk("charmander", 2, 2), mk("squirtle", 3, 1)]
		m.setup(units, [{"species": "machop", "x": 0, "y": 1}, {"species": "geodude", "x": 1, "y": 1}, {"species": "eevee", "x": 2, "y": 2}])
		var r: String = m.run_until_finished()
		var s := ""
		for e in m.entities:
			s += " %s:%d" % [e.id, e.hp]
		res.append("s3=%s %s t=%d ev=%d%s" % [str(s3), r, m.time_ms, m.events.size(), s])
	out("SAME no S3 types | %s" % " || ".join(res))
	var m0 := model(3, true, false)
	var empty: bool = m0.s3_config.is_empty()
	out("SAME empty s3_config=%s" % str(empty))

func _fight() -> void:
	for s3 in [true, false]:
		var wins := 0
		var losses := 0
		var draws := 0
		var total := 0
		for seed in range(1, 31):
			var m := model(seed, true, s3)
			var units: Array[UnitData] = [mk("larvitar", 0, 1), mk("gible", 1, 1), mk("omanyte", 2, 1), mk("zubat", 3, 1), mk("machop", 4, 1), mk("swinub", 5, 1)]
			m.setup(units, [{"species": "larvitar", "x": 0, "y": 1}, {"species": "aron", "x": 1, "y": 1}, {"species": "aerodactyl", "x": 2, "y": 1},
				{"species": "whismur", "x": 3, "y": 1}, {"species": "timburr", "x": 4, "y": 1}, {"species": "swinub", "x": 5, "y": 1}])
			var r: String = m.run_until_finished()
			if r == "WIN":
				wins += 1
			elif r == "LOSS":
				losses += 1
			else:
				draws += 1
			total += m.time_ms
		out("FIGHT mirror s3=%s seeds=30 win=%d loss=%d draw=%d total_ms=%d" % [str(s3), wins, losses, draws, total])
