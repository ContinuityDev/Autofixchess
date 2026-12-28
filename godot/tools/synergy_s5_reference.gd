extends SceneTree

# Deterministic Appendix A reference for ROADMAP S5.
# Self-contained so the same goldens are available with the stubbed base.
var fails: int = 0
var cfg: Dictionary = {}

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _initialize() -> void:
	call_deferred("_run")

func _roll(seed_value: int, stage: int, n: int) -> int:
	var h: int = 5381
	for b in ("%d:%d:spotlight" % [seed_value,stage]).to_utf8_buffer():
		h = (h*33+int(b)) % 2147483646
	var v: int = h+1
	v = (v*48271) % 2147483647
	v = (v*48271) % 2147483647
	return v % n

func _join(a: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for x in a:
		if typeof(x) == TYPE_INT or typeof(x) == TYPE_FLOAT:
			parts.append("%d" % int(x))
		elif typeof(x) == TYPE_STRING:
			parts.append(x)
	return ",".join(parts) if not parts.is_empty() else "-"

func _rect(v: Array, w: int, h: int) -> String:
	var sx: float = float(w)/1920.0
	var sy: float = float(h)/1080.0
	return "%d,%d,%d,%d" % [roundi(float(v[0])*sx),roundi(float(v[1])*sy),roundi(float(v[2])*sx),roundi(float(v[3])*sy)]

func _tier(th: Array, count: int) -> int:
	var t: int = 0
	for n in th:
		if count >= int(n):
			t += 1
		else:
			break
	return t

func _run() -> void:
	var j: JSON = JSON.new()
	var err: int = j.parse(FileAccess.get_file_as_string("res://data/synergy_s5/config.json"))
	_check(err == OK and typeof(j.data) == TYPE_DICTIONARY,"config readable")
	if err != OK or typeof(j.data) != TYPE_DICTIONARY:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = j.data
	_check(cfg.get("background") is String and cfg.background == "res://assets/backgrounds/crystal_cave1.png","Crystal Cave background")
	print("S5_CONFIG systems=%d memory_cost=%d hotkey=%s" % [cfg.order.size(),int(cfg.memory.cost),str(cfg.hotkey)])
	for type in cfg.order:
		var th: Array = []
		for t in cfg.synergies[type].tiers:
			th.append(int(t.threshold))
		var sequence: Array = []
		for count in range(11):
			sequence.append(_tier(th,count))
		print("S5_TIERS %s thresholds=%s tiers=%s" % [str(type),_join(th),_join(sequence)])
	for seed_value in [1,42,2026]:
		var cells: Array = []
		var previous: int = -1
		for stage in range(1,7):
			var cell: int = 0
			if previous < 0:
				cell = _roll(seed_value,stage,24)
			else:
				cell = _roll(seed_value,stage,23)
				if cell >= previous:
					cell += 1
			_check(cell >= 0 and cell < 24 and cell != previous,"spotlight moves")
			cells.append(cell)
			previous = cell
		print("S5_SPOTLIGHT seed=%d cells=%s" % [seed_value,_join(cells)])
	var l: Dictionary = cfg.light
	print("S5_LIGHT ap=%d atk_pct=%d pp=%d def_pct=%d safeguard=%d shield=%d heal=%s near_ap=%d near_shield=%s near_heal=%d" % [int(l.ap),int(l.atk_pct),int(l.pp_per_sec),int(l.def_pct),int(l.safeguard_ms),int(l.shield),_join(l.heal),int(l.near_ap),_join(l.near_shield),int(l.near_heal)])
	for ground_tier in range(1,5):
		for depth in [0,2,5]:
			var rows: int = 3 if ground_tier == 4 and depth == 5 else 0
			var defense: int = depth*int(cfg.ground.defense[ground_tier])
			var attack: int = int(cfg.ground.attack[ground_tier]) if depth == int(cfg.ground.max_depth) else 0
			if ground_tier == 4:
				defense += rows*int(cfg.ground.row_defense)
				if rows == 3:
					attack += int(cfg.ground.full_attack)
			var armor: int = int(cfg.ground.armor[ground_tier]) if depth > 0 else 0
			print("S5_GROUND tier=%d depth=%d rows=%d def=%d atk=%d armor=%d" % [ground_tier,depth,rows,defense,attack,armor])
	print("S5_FLORA hp=%d ap=%s mulch=%s bloom_shield=%d" % [int(cfg.flora.hp_per_growth),_join(cfg.flora.ap_per_growth),_join(cfg.flora.extra_mulch),int(cfg.flora.bloom_shield)])
	print("S5_FAIRY shield=%s crit=%s luck=%d charms=%d" % [_join(cfg.fairy.shield),_join(cfg.fairy.crit),int(cfg.fairy.luck),int(cfg.fairy.charm_per_tier)])
	print("S5_ARTIFICIAL item_pct=%s" % _join(cfg.artificial.item_pct))
	print("S5_GOURMET hats=%s dishes=%s" % [_join(cfg.gourmet.hats),_join(cfg.gourmet.dishes)])
	for stellar in range(4):
		var boosted: Array = []
		for count2 in [0,2,3,5]:
			var value: int = count2
			if stellar >= 3:
				value = maxi(count2,9)
			elif stellar > 0 and count2 >= 3:
				value = count2+int(cfg.stellar.bonus[stellar])
			boosted.append(value)
		print("S5_STELLAR tier=%d normal_counts=%s" % [stellar,_join(boosted)])
	print("S5_NORMAL shield=%s atk_pct=%d ap=%d scarves=%s" % [_join(cfg.normal.shield),int(cfg.normal.atk_pct),int(cfg.normal.ap),_join(cfg.normal.scarves.keys())])
	print("S5_GRASS heal=%s interval=%d overheal=%d berry_ap=%d" % [_join(cfg.grass.heal),int(cfg.grass.interval_ms),int(cfg.grass.overheal_pct),int(cfg.grass.berry_ap)])
	print("S5_BABY chance=%d hatch=%d earlier=%d golden_sell=%d emera=%d" % [int(cfg.baby.egg_pct),int(cfg.baby.hatch_stages),int(cfg.baby.earlier),int(cfg.baby.golden_sell),int(cfg.baby.golden_emera)])
	for size in [Vector2i(1920,1080),Vector2i(1280,720)]:
		var layout: Dictionary = cfg.layout
		print("S5_LAYOUT viewport=%dx%d hud=%s badge=%s card=%s tier0=%s card5=%s" % [size.x,size.y,_rect(layout.hud,size.x,size.y),_rect(layout.badge,size.x,size.y),_rect(layout.card,size.x,size.y),_rect(layout.controls.Tier0,size.x,size.y),_rect(layout.controls.Card5,size.x,size.y)])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
