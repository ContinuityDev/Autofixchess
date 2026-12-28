extends RefCounted
class_name SideMechanicsData
const PATH: String = "res://data/side_mechanics/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SAVE_KEY: String = "side_mechanics"
const BACKGROUND: String = "res://assets/backgrounds/crystal_cave1.png"
const STATS: Array[String] = ["hp","atk","ap","def","spe_def","speed"]
const TABS: Array[String] = ["dojo","flowers","digging","treasure","cooking","fairy"]

static func is_int(v: Variant, low: int = 0, high: int = 2147483647) -> bool:
	return (v is int or v is float) and float(v) >= low and float(v) <= high and float(v) == floor(float(v))

static func parse_json(text: String) -> Variant:
	var j: JSON = JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data

static func normalize(v: Variant) -> Variant:
	if v is Dictionary:
		var d: Dictionary = {}
		for k in v:
			d[k] = normalize(v[k])
		return d
	if v is Array:
		var a: Array = []
		for x in v:
			a.append(normalize(x))
		return a
	if v is float and is_finite(v) and absf(v) < 9007199254740992.0 and floor(v) == v:
		return int(v)
	return v

static func same(a: Variant, b: Variant) -> bool:
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not same(a[k],b[k]):
				return false
		return true
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not same(a[i],b[i]):
				return false
		return true
	if (a is int or a is float) and (b is int or b is float):
		return float(a) == float(b)
	return typeof(a) == typeof(b) and a == b

static func has_int(a: Array, value: int) -> bool:
	for v in a:
		if is_int(v) and int(v) == value:
			return true
	return false

static func valid_rect(v: Variant) -> bool:
	if not v is Array or v.size() != 4:
		return false
	for x in v:
		if not is_int(x):
			return false
	return int(v[2]) > 0 and int(v[3]) > 0

static func safe_art(path: Variant) -> bool:
	return path is String and path.begins_with("res://assets/") and path.ends_with(".png") and not ".." in path and not (path.begins_with("res://assets/backgrounds/") and "town" in path.get_file().to_lower()) and (FileAccess.file_exists(path) or ResourceLoader.exists(path))

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var c: Variant = parse_json(FileAccess.get_file_as_string(path))
	return normalize(c) if validate_config(c) else {}

static func seeded(seed_value: int, stage: int, purpose: String) -> Dictionary:
	var h: int = 5381
	for b in ("%d:%d:%s" % [seed_value,stage,purpose]).to_utf8_buffer():
		h = (h*33+b)%2147483646
	var r: Dictionary = {"v":h+1}
	next_int(r,1)
	return r

static func next_int(r: Dictionary, n: int) -> int:
	var v: int = int(r.get("v",1))
	if v <= 0 or v >= 2147483647:
		v = 1
	v = (v*48271)%2147483647
	r.v = v
	return v%n if n > 0 else 0

static func pick(r: Dictionary, values: Array) -> Variant:
	return values[next_int(r,values.size())] if not values.is_empty() else ""

static func sample(r: Dictionary, values: Array, count: int) -> Array:
	var pool: Array = values.duplicate()
	var out: Array = []
	while not pool.is_empty() and out.size() < count:
		out.append(pool.pop_at(next_int(r,pool.size())))
	return out

static func _ints(v: Variant, minimum_size: int) -> bool:
	if not v is Array or v.size() < minimum_size:
		return false
	for x in v:
		if not is_int(x):
			return false
	return true

static func _strings(v: Variant, minimum_size: int = 0) -> bool:
	if not v is Array or v.size() < minimum_size:
		return false
	for x in v:
		if not x is String:
			return false
	return true

static func _catalog_list(c: Dictionary, v: Variant) -> bool:
	if not _strings(v,1):
		return false
	for x in v:
		if not c.catalog.has(x):
			return false
	return true

static func valid_bonus(v: Variant) -> bool:
	if not v is Dictionary:
		return false
	for k in v:
		if k not in STATS or not is_int(v[k],-2147483647):
			return false
	return true

static func _numbers(v: Variant) -> bool:
	if not v is Dictionary:
		return false
	for k in v:
		if not is_int(v[k],-2147483647):
			return false
	return true

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not is_int(c.get("schema_version"),1,1) or not c.get("background") is String or c.get("background") != BACKGROUND or not c.get("hotkey") is String or c.get("hotkey") != "Ctrl+G" or not c.get("title") is String or not safe_art(BACKGROUND):
		return false
	for k in ["thresholds","dojo","flowers","buried","treasure","cooking","fairy","catalog","inventory_items","units","art","art_sources","palette","layout"]:
		if not c.get(k) is Dictionary:
			return false
	if not c.get("gadgets") is Array:
		return false
	for g in c.gadgets:
		if not g is Dictionary or not g.get("name") is String or not g.get("icon") is String or not is_int(g.get("level_required")):
			return false
	for type in ["FLORA","GROUND","GOURMET","FAIRY","ARTIFICIAL","FIGHTING"]:
		var expected: int = 3 if type in ["GOURMET","ARTIFICIAL"] else 4
		if not _ints(c.thresholds.get(type),expected) or c.thresholds[type].size()!=expected:
			return false
		for n in c.thresholds[type]:
			if int(n) < 1:
				return false
	for k in c.catalog:
		var d: Variant = c.catalog[k]
		if not d is Dictionary or not d.get("name") is String or not d.get("description") is String or d.get("kind") not in ["dish","wand","tool","gem","fossil","gold","treasure","mulch","charm","ticket"] or not safe_art(d.get("icon")) or not valid_bonus(d.get("stats")) or not valid_bonus(d.get("permanent")) or not d.get("extra") is Dictionary:
			return false
		for extra_key in d.extra:
			var v: Variant = d.extra[extra_key]
			if extra_key=="percent":
				if not valid_bonus(v):
					return false
			elif extra_key in ["type","inventory"]:
				if not v is String:
					return false
			elif not is_int(v,-2147483647):
				return false
		if d.kind == "gem" and (not d.extra.get("type") is String or d.extra.type==""):
			return false
		if d.kind == "gold" and not is_int(d.extra.get("gold"),1):
			return false
		if d.kind == "fossil" and not c.inventory_items.has(d.extra.get("inventory")):
			return false
	for d in c.inventory_items.values():
		if not d is Dictionary or not d.get("name") is String or not safe_art(d.get("icon")):
			return false
	for d in c.units.values():
		if not d is Dictionary or not _strings(d.get("names"),1) or not _strings(d.get("types")) or not d.get("tier") is String or not safe_art(d.get("icon")):
			return false
	for p in c.art.values():
		if not safe_art(p):
			return false
	for p in c.art_sources:
		if not safe_art(p) or not c.art_sources[p] is String:
			return false
	for k in ["text","muted","card","row","button","selected","active","border"]:
		if not c.palette.has(k):
			return false
	for p in c.palette.values():
		if not p is String or not Color.html_is_valid(p):
			return false
	var d: Dictionary = c.dojo
	for k in ["duration","fighting_duration","slots"]:
		if not is_int(d.get(k),1):
			return false
	if not _ints(d.get("starting_tickets"),3) or d.starting_tickets.size()!=3 or not d.get("tiers") is Array or d.tiers.size()!=3:
		return false
	for t in d.tiers:
		if not t is Dictionary or not c.catalog.has(t.get("ticket")) or not is_int(t.get("cost")) or not is_int(t.get("stage"),1) or not valid_bonus(t.get("bonus")):
			return false
	d = c.flowers
	if not _ints(d.get("mulch_caps"),1) or not is_int(d.get("growth_per_stage"),1) or not valid_bonus(d.get("amaze")) or not d.get("pots") is Array or d.pots.size()!=5:
		return false
	for n in d.mulch_caps:
		if int(n)<=0:
			return false
	for p in d.pots:
		if not p is Dictionary or not p.get("color") is String or not safe_art(p.get("icon")) or not c.units.has(p.get("unit")) or not p.get("forms") is Array or p.forms.is_empty() or p.forms.size()>3:
			return false
		for f in p.forms:
			if not f is Dictionary or not f.get("name") is String or not safe_art(f.get("icon")) or not _numbers(f.get("stats")) or not _strings(f.get("types"),1):
				return false
	d = c.buried
	if not is_int(d.get("cells"),24,24) or not is_int(d.get("width"),8,8) or not is_int(d.get("max_depth"),1) or not is_int(d.get("dig_cost")) or not _ints(d.get("defense"),5) or not _ints(d.get("attack"),5):
		return false
	for k in ["gems","trash","fossils","tools","precious"]:
		if not _catalog_list(c,d.get(k)):
			return false
	d = c.treasure
	for k in ["starting","interval","cost","life_threshold"]:
		if not is_int(d.get(k),1):
			return false
	if not d.get("weights") is Array or d.weights.size()!=7:
		return false
	var kinds: Array = []
	for w in d.weights:
		if not w is Dictionary or w.get("id") not in ["gold","mushrooms","sweets","itemComponents","componentsAndTickets","craftableItems","goldBow"] or w.id in kinds or not is_int(w.get("weight"),1):
			return false
		kinds.append(w.id)
	for k in ["components","crafted"]:
		if not _strings(d.get(k),4 if k=="components" else 2):
			return false
		for id in d[k]:
			if not c.inventory_items.has(id):
				return false
	d = c.cooking
	for k in ["chefs","rotting","sandwich"]:
		if not d.get(k) is Dictionary:
			return false
	for k in ["dishes","sweets","menu"]:
		if not _catalog_list(c,d.get(k)):
			return false
	for id in d.chefs.values():
		if not id is String or (id!="" and not c.catalog.has(id)):
			return false
	for id in d.rotting:
		if not c.catalog.has(id) or not c.catalog.has(d.rotting[id]):
			return false
	for stats in d.sandwich.values():
		if not _numbers(stats):
			return false
	if not _ints(d.get("per_tier"),4) or not is_int(d.get("cook_cost")) or not is_int(d.get("buy_cost")):
		return false
	d = c.fairy
	if not is_int(d.get("choices"),3,3) or not d.get("tiers") is Array or d.tiers.size()!=4 or not _catalog_list(c,d.get("artificial")) or d.artificial.size()<3:
		return false
	for k in ["wand_cost","charm_cost","tool_cost"]:
		if not is_int(d.get(k)):
			return false
	for t in d.tiers:
		if not _catalog_list(c,t) or t.size()<3:
			return false
	for k in ["viewport","card","hud"]:
		if not valid_rect(c.layout.get(k)):
			return false
	var required: Dictionary = {"controls":["Title","Close","Subtitle","Info","Status","Prev","Page","Next","PrevUnit","NextUnit","Claim","TabDojo","TabFlowers","TabDigging","TabTreasure","TabCooking","TabFairy","Card0","Card1","Card2","Card3","Card4","Card5"],"info":["Image","Name","Description","Details"],"entry":["Image","Name","Description","Action"]}
	for k in required:
		if not c.layout.get(k) is Dictionary or c.layout[k].size()!=required[k].size():
			return false
		for key in required[k]:
			if not valid_rect(c.layout[k].get(key)):
				return false
	return true

static func buried_layout(c: Dictionary, seed_value: int) -> Array:
	var r: Dictionary = seeded(seed_value,0,"buried")
	var out: Array = []
	out.resize(24)
	out.fill("")
	for i in range(3):
		out[i] = pick(r,c.buried.gems)
	for i in range(3,7):
		out[i] = pick(r,c.buried.trash)
		if out[i]=="FOSSIL_STONE":
			out[i] = pick(r,c.buried.fossils)
	out[7] = pick(r,c.buried.tools if next_int(r,2)==0 else c.buried.precious)
	for i in range(23,0,-1):
		var j: int = next_int(r,i+1)
		var old: String = out[i]
		out[i] = out[j]
		out[j] = old
	return out

static func treasure_roll(c: Dictionary, seed_value: int, index: int) -> Dictionary:
	var r: Dictionary = seeded(seed_value,index,"treasure")
	var total: int = 0
	for w in c.treasure.weights:
		total += int(w.weight)
	var n: int = next_int(r,total)
	var out: Dictionary = {"kind":"","gold":0,"items":[],"inventory":[]}
	for w in c.treasure.weights:
		n -= int(w.weight)
		if n < 0:
			out.kind = w.id
			break
	match out.kind:
		"gold": out.gold = 10
		"mushrooms": out.items = ["TINY_MUSHROOM","BIG_MUSHROOM","BALM_MUSHROOM"]
		"sweets": out.items = sample(r,c.cooking.sweets,5)
		"itemComponents": out.inventory = sample(r,c.treasure.components,4)
		"componentsAndTickets":
			out.inventory = sample(r,c.treasure.components,2)
			out.items = ["BRONZE_DOJO_TICKET","SILVER_DOJO_TICKET"]
		"craftableItems": out.inventory = sample(r,c.treasure.crafted,2)
		"goldBow": out.items = ["GOLD_BOW"]
	return out

static func initial_state(c: Dictionary = {}, seed_value: int = 1, started: bool = false) -> Dictionary:
	var s: Dictionary = {"version":1,"started":started,"seed":absi(seed_value)%2147483647,"stage":1,"last_completed":0,"tickets":[0,0,0],"training":{},"units":{},"mulch":0,"mulch_level":0,"rich_mulch":0,"amaze_mulch":0,"pots":[],"buried":[],"depth":[],"revealed":[],"manual_digs":0,"boxes":0,"opened":0,"last_treasure":{},"pantry":{},"cooked":false,"wand_options":[],"wands":["","","",""],"artificial":[],"tools":[],"tool_holders":{},"gems":{},"charms":[],"charm_stock":0,"pending":[]}
	for i in range(5):
		s.pots.append({"stage":0,"growth":0,"amaze":0,"harvested":false})
	for i in range(24):
		s.buried.append("")
		s.depth.append(0)
		s.revealed.append(false)
	if started and not c.is_empty():
		s.tickets = c.dojo.starting_tickets.duplicate()
		s.buried = buried_layout(c,int(s.seed))
		s.boxes = int(c.treasure.starting)
		var r: Dictionary = seeded(int(s.seed),0,"fairy")
		for t in c.fairy.tiers:
			s.wand_options.append(sample(r,t,int(c.fairy.choices)))
		s.artificial = sample(r,c.fairy.artificial,3)
	return s

static func unit_record() -> Dictionary:
	return {"bonus":{},"meals":[],"xp":0}

static func _known(c: Dictionary, id: Variant, allow_empty: bool = false) -> bool:
	return id is String and ((allow_empty and id=="") or c.catalog.has(id))

static func validate_state(c: Dictionary, s: Variant) -> bool:
	if c.is_empty() or not s is Dictionary or s.size()!=initial_state().size():
		return false
	for k in initial_state():
		if not s.has(k):
			return false
	for k in ["started","cooked"]:
		if not s[k] is bool:
			return false
	for k in ["version","seed","stage","last_completed","mulch","mulch_level","rich_mulch","amaze_mulch","manual_digs","boxes","opened","charm_stock"]:
		if not is_int(s[k]):
			return false
	if int(s.version)!=1 or int(s.seed)>=2147483647 or int(s.stage)<1 or int(s.mulch_level)>=c.flowers.mulch_caps.size() or int(s.manual_digs)>2:
		return false
	for k in ["training","units","pantry","tool_holders","gems","last_treasure"]:
		if not s[k] is Dictionary:
			return false
	for k in ["pots","buried","depth","revealed","tickets","wand_options","wands","artificial","tools","charms","pending"]:
		if not s[k] is Array:
			return false
	if not _ints(s.tickets,3) or s.tickets.size()!=3 or s.pots.size()!=5 or s.buried.size()!=24 or s.depth.size()!=24 or s.revealed.size()!=24 or s.wands.size()!=4:
		return false
	if not s.training.is_empty():
		var t: Dictionary = s.training
		if t.size()!=3 or not t.get("unit") is String or not is_int(t.get("tier"),0,2) or not is_int(t.get("remaining"),1,20):
			return false
	for id in s.units:
		if not id is String or id.is_empty():
			return false
		var u: Variant = s.units[id]
		if not u is Dictionary or u.size()!=3 or not valid_bonus(u.get("bonus")) or not is_int(u.get("xp")) or not _strings(u.get("meals")):
			return false
		for meal in u.meals:
			if not _known(c,meal) or c.catalog[meal].kind!="dish":
				return false
	for i in range(5):
		var p: Variant = s.pots[i]
		if not p is Dictionary or p.size()!=4 or not is_int(p.get("stage"),0,c.flowers.pots[i].forms.size()-1) or not is_int(p.get("growth"),0,int(c.flowers.growth_per_stage)-1) or not is_int(p.get("amaze")) or not p.get("harvested") is bool:
			return false
	for i in range(24):
		if not _known(c,s.buried[i],true) or not is_int(s.depth[i],0,int(c.buried.max_depth)) or not s.revealed[i] is bool:
			return false
		if s.revealed[i] and (s.buried[i]=="" or int(s.depth[i])!=int(c.buried.max_depth)):
			return false
	for id in s.pantry:
		if not _known(c,id) or c.catalog[id].kind!="dish" or not is_int(s.pantry[id],1):
			return false
	if s.wand_options.size()!=(4 if s.started else 0) or s.artificial.size()!=(3 if s.started else 0):
		return false
	for i in range(4):
		if not s.wands[i] is String:
			return false
		if s.started:
			if not _strings(s.wand_options[i],3) or s.wand_options[i].size()!=3:
				return false
			for id in s.wand_options[i]:
				if id not in c.fairy.tiers[i]:
					return false
			if s.wands[i]!="" and s.wands[i] not in s.wand_options[i]:
				return false
		elif s.wands[i]!="":
			return false
	for id in s.artificial:
		if id not in c.fairy.artificial:
			return false
	for id in s.tools:
		if not _known(c,id) or c.catalog[id].kind!="tool":
			return false
	for id in s.tool_holders:
		if id not in s.tools or not s.tool_holders[id] is String:
			return false
	for type in s.gems:
		if not type is String or type.is_empty() or not is_int(s.gems[type],1):
			return false
	if not s.last_treasure.is_empty():
		var reward: Dictionary = s.last_treasure
		if reward.size()!=4 or reward.get("kind") not in ["gold","mushrooms","sweets","itemComponents","componentsAndTickets","craftableItems","goldBow"] or not is_int(reward.get("gold")) or not _strings(reward.get("items")) or not _strings(reward.get("inventory")):
			return false
		for id in reward.items:
			if not _known(c,id):
				return false
		for id in reward.inventory:
			if not c.inventory_items.has(id):
				return false
	if not _strings(s.charms):
		return false
	for p in s.pending:
		if not p is Dictionary or p.size()!=4 or not is_int(p.get("stars"),1,3) or not valid_bonus(p.get("bonus")) or not p.get("id") is String:
			return false
		if not ((p.get("kind")=="item" and c.inventory_items.has(p.id)) or (p.get("kind")=="unit" and c.units.has(p.id))):
			return false
	return true

static func tier(c: Dictionary, type: String, count: int) -> int:
	var n: int = 0
	for threshold in c.get("thresholds",{}).get(type,[]):
		if count>=int(threshold):
			n+=1
	return n

static func form_key(c: Dictionary, species: String, stars: int) -> String:
	var names: Array = c.get("units",{}).get(species,{}).get("names",[species])
	var value: String = str(names[clampi(stars-1,0,names.size()-1)]).to_upper().replace("'","").replace("’","").replace(" ","_")
	return "FARFETCH_D" if value=="FARFETCHD" else value

static func bonus_text(b: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in STATS:
		if int(b.get(k,0)) != 0:
			parts.append("%+d %s" % [int(b[k]),k.to_upper().replace("_"," ")])
	return ", ".join(parts) if not parts.is_empty() else "No permanent bonuses"
