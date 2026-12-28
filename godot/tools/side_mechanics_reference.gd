extends SceneTree

# Deterministic Appendix A reference for ROADMAP C6.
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

func _pick(r: Dictionary, a: Array) -> String:
	return "" if a.is_empty() else str(a[_next(r,a.size())])

func _run() -> void:
	var j: JSON = JSON.new()
	var err: int = j.parse(FileAccess.get_file_as_string("res://data/side_mechanics/config.json"))
	_check(err == OK and j.data is Dictionary,"config readable")
	if err != OK or not j.data is Dictionary:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = j.data
	print("C6_CONFIG pots=%d cells=%d dishes=%d chefs=%d wand_tiers=%d catalog=%d" % [cfg.flowers.pots.size(),int(cfg.buried.cells),cfg.cooking.dishes.size(),cfg.cooking.chefs.size(),cfg.fairy.tiers.size(),cfg.catalog.size()])
	for i in range(cfg.dojo.tiers.size()):
		var t: Dictionary = cfg.dojo.tiers[i]
		print("C6_DOJO tier=%d ticket=%s cost=%d stage=%d duration=%d hp=%d atk=%d ap=%d" % [i+1,str(t.ticket),int(t.cost),int(t.stage),int(cfg.dojo.duration),int(t.bonus.hp),int(t.bonus.atk),int(t.bonus.ap)])
	for p in cfg.flowers.pots:
		var forms: Array = []
		for f in p.forms:
			forms.append("%s:%d:%d" % [str(f.name).to_upper(),int(f.stats.hp),int(f.stats.atk)])
		print("C6_FLOWER %s forms=%s unit=%s" % [str(p.color),_join(forms),str(p.unit)])
	var caps: Array = []
	for x in cfg.flowers.mulch_caps:
		caps.append(int(x))
	print("C6_MULCH caps=%s growth=%d" % [_join(caps),int(cfg.flowers.growth_per_stage)])
	for seed_value in [1,42,2026]:
		var b: Dictionary = cfg.buried
		var r: Dictionary = _rng(seed_value,0,"buried")
		var cells: Array = []
		for i in range(int(b.cells)):
			cells.append("")
		for i in range(3):
			cells[i] = _pick(r,b.gems)
		for i in range(3,7):
			var trash: String = _pick(r,b.trash)
			if trash == "FOSSIL_STONE":
				trash = _pick(r,b.fossils)
			cells[i] = trash
		if _next(r,2) == 0:
			cells[7] = _pick(r,b.tools)
		else:
			cells[7] = _pick(r,b.precious)
		for i in range(cells.size()-1,0,-1):
			var k: int = _next(r,i+1)
			var tmp: Variant = cells[i]
			cells[i] = cells[k]
			cells[k] = tmp
		var found: Array = []
		for i in range(cells.size()):
			if str(cells[i]) != "":
				found.append("%d:%s" % [i,str(cells[i])])
		_check(found.size() == 8,"eight buried items")
		print("C6_BURIED seed=%d %s" % [seed_value,_join(found)])
		for index in range(5):
			var tr: Dictionary = _rng(seed_value,index,"treasure")
			var total: int = 0
			for w in cfg.treasure.weights:
				total += int(w.weight)
			var roll: int = _next(tr,total)
			var kind: String = "gold"
			for w in cfg.treasure.weights:
				if roll < int(w.weight):
					kind = str(w.id)
					break
				roll -= int(w.weight)
			var gold: int = 0
			var items: Array = []
			var inventory: Array = []
			match kind:
				"gold": gold = 10
				"mushrooms": items = ["TINY_MUSHROOM","BIG_MUSHROOM","BALM_MUSHROOM"]
				"sweets": items = _sample(tr,cfg.cooking.sweets,5)
				"itemComponents": inventory = _sample(tr,cfg.treasure.components,4)
				"componentsAndTickets":
					inventory = _sample(tr,cfg.treasure.components,2)
					items = ["BRONZE_DOJO_TICKET","SILVER_DOJO_TICKET"]
				"craftableItems": inventory = _sample(tr,cfg.treasure.crafted,2)
				"goldBow": items = ["GOLD_BOW"]
			print("C6_TREASURE seed=%d index=%d kind=%s gold=%d items=%s inventory=%s" % [seed_value,index,kind,gold,_join(items),_join(inventory)])
		var fr: Dictionary = _rng(seed_value,0,"fairy")
		var choices: Array = []
		for tier_list in cfg.fairy.tiers:
			choices.append("/".join(PackedStringArray(_sample(fr,tier_list,int(cfg.fairy.choices)))))
		var artificial: Array = _sample(fr,cfg.fairy.artificial,3)
		print("C6_FAIRY seed=%d wands=%s artificial=%s" % [seed_value,_join(choices),_join(artificial)])
	for chef in ["BOUNSWEET","FARFETCH_D","CHANSEY","MILCERY","LECHONK","SKWOVET","GUZZLORD"]:
		var dish: String = str(cfg.cooking.chefs.get(chef,""))
		print("C6_CHEF %s dish=%s" % [chef,dish if dish != "" else "-"])
	for dish in cfg.cooking.dishes:
		var d: Dictionary = cfg.catalog[dish]
		var parts: Array = []
		for category in ["stats","permanent"]:
			var keys: Array = d[category].keys()
			keys.sort()
			for k in keys:
				parts.append("%s.%s=%d" % [str(category),str(k),int(d[category][k])])
		print("C6_DISH %s %s" % [str(dish),_join(parts)])
	for size in [[1920,1080],[1280,720]]:
		var w2: int = int(size[0])
		var h2: int = int(size[1])
		var l: Dictionary = cfg.layout
		print("C6_LAYOUT viewport=%dx%d hud=%s card=%s card0=%s card5=%s" % [w2,h2,_rect(l.hud,w2,h2),_rect(l.card,w2,h2),_rect(l.controls.Card0,w2,h2),_rect(l.controls.Card5,w2,h2)])
	_check(str(cfg.background) == "res://assets/backgrounds/crystal_cave1.png","Crystal Cave background")
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
