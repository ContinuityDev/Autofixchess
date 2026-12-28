extends SceneTree

# Deterministic Appendix A reference for ROADMAP C5.
# Self-contained so the same goldens are available with the stubbed base.
var fails: int = 0
var cfg: Dictionary = {}

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _initialize() -> void:
	call_deferred("_run")

func _rng(seed_value: int, stage: int, purpose: String) -> Dictionary:
	var h: int = 5381
	for b in ("%d:%d:%s" % [seed_value,stage,purpose]).to_utf8_buffer():
		h = (h*33+int(b)) % 2147483646
	var r: Dictionary = {"v":h+1}
	_next(r,1)
	return r

func _next(r: Dictionary, n: int) -> int:
	var v: int = (int(r.v)*48271) % 2147483647
	r.v = v
	return v % n if n > 0 else 0

func _sample(r: Dictionary, values: Array, count: int) -> Array:
	var pool: Array = values.duplicate()
	var out: Array = []
	while out.size() < count and not pool.is_empty():
		out.append(pool.pop_at(_next(r,pool.size())))
	return out

func _join(a: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for x in a:
		parts.append(str(x))
	return ",".join(parts) if not parts.is_empty() else "-"

func _rect(v: Array, w: int, h: int) -> String:
	var sx: float = float(w)/1920.0
	var sy: float = float(h)/1080.0
	return "%d,%d,%d,%d" % [roundi(float(v[0])*sx),roundi(float(v[1])*sy),roundi(float(v[2])*sx),roundi(float(v[3])*sy)]

func _has(a: Array, n: int) -> bool:
	for x in a:
		if int(x) == n:
			return true
	return false

func _run() -> void:
	var j: JSON = JSON.new()
	var err: int = j.parse(FileAccess.get_file_as_string("res://data/town_encounters/config.json"))
	_check(err == OK and j.data is Dictionary,"config readable")
	if err != OK or not j.data is Dictionary:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = j.data
	print("C5_CONFIG gifts=%d encounters=%d gift_stages=%s portals=%s carousels=%s" % [cfg.gifts.size(),cfg.encounters.size(),_join(_ints(cfg.gift_stages)),_join(_ints(cfg.portal_stages)),_join(_ints(cfg.item_carousel_stages))])
	_check(cfg.gifts.size() == 26 and cfg.encounters.size() == 31,"definition counts")
	for tier in range(3):
		var parts: Array = []
		for id in cfg.gift_tiers[tier]:
			parts.append("%s:%d" % [str(id),int(cfg.gifts[id].price)])
		print("C5_GIFT_TIER %d %s" % [tier+1,_join(parts)])
	for seed_value in [1,42,2026]:
		var given: Array = []
		var seen: Array = []
		for stage in range(1,35):
			if _has(cfg.gift_stages,stage):
				var r: Dictionary = _rng(seed_value,stage,"gifts")
				var offers: Array = []
				for tier in cfg.gift_tiers:
					var pool: Array = []
					for id in tier:
						if id in given:
							continue
						if id in ["EMERA","GOLDEN_EMERA","DELUXE_BOX"] and stage <= int(cfg.atlas_unlock_stage):
							continue
						pool.append(str(id))
					offers.append(str(pool[_next(r,pool.size())]))
				var choice: int = (stage/2)%3
				given.append(offers[choice])
				print("C5_GIFTS seed=%d stage=%d offers=%s chosen=%s" % [seed_value,stage,_join(offers),str(offers[choice])])
			var pac: int = 0 if stage == int(cfg.stage_zero_maps_to) else stage
			if cfg.encounter_schedule.has(str(pac)):
				var er: Dictionary = _rng(seed_value,stage,"encounter")
				var roll: int = _next(er,1000)
				var cursor: int = 0
				var encounter: String = "-"
				for e in cfg.encounter_schedule[str(pac)]:
					cursor += int(e.num)*1000/int(e.den)
					if roll < cursor:
						encounter = str(e.id)
						if encounter in seen:
							encounter = "-"
						else:
							seen.append(encounter)
						break
				print("C5_ENCOUNTER seed=%d stage=%d roll=%d id=%s" % [seed_value,stage,roll,encounter])
			if _has(cfg.portal_stages,stage):
				var pr: Dictionary = _rng(seed_value,stage,"portal")
				var areas: Array = []
				for a in cfg.areas:
					areas.append(str(a.id))
				print("C5_PORTALS seed=%d stage=%d offers=%s" % [seed_value,stage,_join(_sample(pr,areas,3))])
			if _has(cfg.item_carousel_stages,stage):
				var cr: Dictionary = _rng(seed_value,stage,"carousel")
				print("C5_CAROUSEL seed=%d stage=%d offers=%s" % [seed_value,stage,_join(_sample(cr,cfg.pools[str(cfg.carousel.pool)],int(cfg.carousel.count)))])
		var unown: int = 0
		var shiny: int = 0
		var catchable: int = 0
		var spells: int = 0
		var w: Dictionary = cfg.wanderers
		for stage in range(1,101):
			var wr: Dictionary = _rng(seed_value,stage,"wanderers")
			if _next(wr,1000) < int(w.unown_chance_per_mille):
				_next(wr,26)
				unown += 1
				if _next(wr,1000) < int(w.shiny_chance_per_mille):
					shiny += 1
				_next(wr,int(w.delay_max_ms)-int(w.delay_min_ms)+1)
			if stage >= int(w.catchable_stages_min) and _next(wr,1000) < int(w.catchable_chance_per_mille):
				var tier2: String = "Common" if stage < 10 else ("Uncommon" if stage < 20 else "Rare")
				var pool2: Array = []
				for id in cfg.units:
					if str(cfg.units[id].tier) == tier2 and bool(cfg.units[id].get("base",false)):
						pool2.append(str(id))
				pool2.sort()
				if not pool2.is_empty():
					_next(wr,pool2.size())
					_next(wr,int(w.delay_max_ms)-int(w.delay_min_ms)+1)
					catchable += 1
			if stage % int(cfg.spells.stage_interval) == 0:
				spells += 1
		print("C5_WANDERERS seed=%d stages=100 unown=%d shiny=%d catchable=%d spells=%d" % [seed_value,unown,shiny,catchable,spells])
	for id in cfg.encounter_order:
		var e: Dictionary = cfg.encounters[id]
		print("C5_NPC %s mode=%s price=%d" % [str(id),str(e.mode),int(e.price)])
	for size in [[1920,1080],[1280,720]]:
		var w2: int = int(size[0])
		var h2: int = int(size[1])
		var l: Dictionary = cfg.layout
		print("C5_LAYOUT viewport=%dx%d hud=%s card=%s card0=%s card1=%s card2=%s" % [w2,h2,_rect(l.hud,w2,h2),_rect(l.card,w2,h2),_rect(l.controls.Card0,w2,h2),_rect(l.controls.Card1,w2,h2),_rect(l.controls.Card2,w2,h2)])
	_check(str(cfg.background) == "res://assets/backgrounds/crystal_cave1.png","Crystal Cave background")
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _ints(a: Array) -> Array:
	var out: Array = []
	for x in a:
		out.append(int(x))
	return out
