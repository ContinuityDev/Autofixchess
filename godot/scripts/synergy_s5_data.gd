extends RefCounted
class_name SynergyS5Data
const PATH: String = "res://data/synergy_s5/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SAVE_KEY: String = "synergy_s5"
const BACKGROUND: String = "res://assets/backgrounds/crystal_cave1.png"
const ORDER: Array[String] = ["LIGHT","GROUND","FLORA","FAIRY","ARTIFICIAL","GOURMET","STELLAR","NORMAL","GRASS","BABY"]
const SIZES: Array[int] = [4,4,4,4,3,3,3,4,4,3]
const SECTIONS: Dictionary = {"memory": {"cost": "int"}, "light": {"ap": "int", "atk_pct": "int", "pp_per_sec": "int", "def_pct": "int", "safeguard_ms": "int", "shield": "int", "heal": "ints:5", "near_ap": "int", "near_shield": "ints:5", "near_heal": "int", "interval_ms": "int", "move_cost": "int"}, "ground": {"max_depth": "int", "defense": "ints:5", "attack": "ints:5", "row_defense": "int", "full_attack": "int", "armor": "ints:5"}, "flora": {"grass_counts": "bool", "hp_per_growth": "int", "ap_per_growth": "ints:5", "extra_mulch": "ints:5", "bloom_shield": "int"}, "fairy": {"shield": "ints:5", "crit": "ints:5", "luck": "int", "charm_per_tier": "int"}, "artificial": {"item_pct": "ints:4"}, "gourmet": {"hats": "ints:4", "dishes": "ints:4"}, "stellar": {"bonus": "ints:4", "hp_per_star": "int", "ap_per_star": "int"}, "normal": {"shield": "ints:5", "atk_pct": "int", "ap": "int", "scarves": "dict", "craft_cost": "int"}, "grass": {"heal": "ints:5", "interval_ms": "int", "overheal_pct": "int", "berry_ap": "int"}, "baby": {"egg_pct": "int", "hatch_stages": "int", "earlier": "int", "golden_sell": "int", "golden_emera": "int"}}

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

static func is_string(v: Variant) -> bool:
	return typeof(v)==TYPE_STRING

static func string_is(v: Variant, expected: String) -> bool:
	return is_string(v) and v==expected

static func _thresholds_valid(v: Variant) -> bool:
	if typeof(v)!=TYPE_ARRAY or v.is_empty():
		return false
	var previous: int=0
	for n in v:
		if not is_int(n,previous+1,100):
			return false
		previous=int(n)
	return true

static func validate_config(c: Variant) -> bool:
	if typeof(c)!=TYPE_DICTIONARY or not is_int(c.get("schema_version"),1,1) or not is_string(c.get("title")) or not string_is(c.get("background"),BACKGROUND) or not string_is(c.get("hotkey"),"Ctrl+Y") or not safe_art(BACKGROUND):
		return false
	if typeof(c.get("order"))!=TYPE_ARRAY or not same(c.order,ORDER):
		return false
	for k in ["synergies","all_thresholds","art","art_sources","palette","layout"]:
		if typeof(c.get(k))!=TYPE_DICTIONARY:
			return false
	if c.synergies.size()!=10 or c.all_thresholds.size()!=32:
		return false
	for name_key in c.all_thresholds:
		if not is_string(name_key) or not _thresholds_valid(c.all_thresholds[name_key]):
			return false
	for i in range(ORDER.size()):
		var type: String=ORDER[i]
		var d: Variant=c.synergies.get(type)
		if typeof(d)!=TYPE_DICTIONARY or not is_string(d.get("name")) or not is_string(d.get("description")) or not safe_art(d.get("icon")) or typeof(d.get("tiers"))!=TYPE_ARRAY or d.tiers.size()!=SIZES[i]:
			return false
		var th: Array=[]
		for t in d.tiers:
			if typeof(t)!=TYPE_DICTIONARY or not is_int(t.get("threshold"),1,100) or not is_string(t.get("name")) or not is_string(t.get("text")):
				return false
			th.append(int(t.threshold))
		if not _thresholds_valid(th) or not same(th,c.all_thresholds.get(type)):
			return false
	for section in SECTIONS:
		var block: Variant=c.get(section)
		if typeof(block)!=TYPE_DICTIONARY:
			return false
		for field in SECTIONS[section]:
			var shape: String=SECTIONS[section][field]
			var v: Variant=block.get(field)
			if shape=="int":
				if not is_int(v,0,100000):
					return false
			elif shape=="bool":
				if typeof(v)!=TYPE_BOOL:
					return false
			elif shape=="dict":
				if typeof(v)!=TYPE_DICTIONARY:
					return false
			elif shape.begins_with("ints:"):
				if typeof(v)!=TYPE_ARRAY or v.size()!=int(shape.get_slice(":",1)):
					return false
				for x in v:
					if not is_int(x,0,100000):
						return false
	if int(c.ground.max_depth)!=5 or int(c.light.interval_ms)<1 or int(c.grass.interval_ms)<1 or int(c.baby.egg_pct)>100 or int(c.baby.hatch_stages)<1 or int(c.baby.earlier)>=int(c.baby.hatch_stages):
		return false
	if not c.normal.scarves.has("SILK_SCARF"):
		return false
	for id in c.normal.scarves:
		var d: Variant=c.normal.scarves[id]
		if not is_string(id) or typeof(d)!=TYPE_DICTIONARY or not is_string(d.get("name")) or not is_string(d.get("description")) or typeof(d.get("stats"))!=TYPE_DICTIONARY or not safe_art(c.art.get(id)):
			return false
		for stat in d.stats:
			if stat not in ["hp","atk","ap","def","spe_def","speed","shield","pp","dodge","crit","luck"] or not is_int(d.stats[stat],0,1000):
				return false
	for art_id in ["LIGHT_CELL","SILK_SCARF","CHEF_HAT","STELLAR_SHARD","MEMORY_DISCS","HOLE","FLOWER","WAND","BERRY","GOLDEN_BERRY","EGG"]:
		if not safe_art(c.art.get(art_id)):
			return false
	for path in c.art.values():
		if not safe_art(path):
			return false
	for path in c.art_sources:
		if not safe_art(path) or not is_string(c.art_sources[path]):
			return false
	for k in ["text","muted","card","row","button","selected","active","border"]:
		if not is_string(c.palette.get(k)) or not Color.html_is_valid(c.palette[k]):
			return false
	for k in ["card","hud","badge"]:
		if not valid_rect(c.layout.get(k)):
			return false
	var required: Dictionary={"controls":["Title","Close","Subtitle","Info","ActionsTitle","PrevUnit","NextUnit","Memory","Prev","Page","Next","Status"],"info":["Image","Name","Description"],"tier":["Heading","Status","Text"],"entry":["Image","Name","Description","Action"]}
	for type in ORDER:
		required.controls.append("Tab"+type)
	for i in range(4):
		required.controls.append("Tier%d"%i)
	for i in range(6):
		required.controls.append("Card%d"%i)
	for k in required:
		if typeof(c.layout.get(k))!=TYPE_DICTIONARY:
			return false
		for node_name in required[k]:
			if not valid_rect(c.layout[k].get(node_name)):
				return false
		for node_name in c.layout[k]:
			if not is_string(node_name) or not valid_rect(c.layout[k][node_name]):
				return false
	if typeof(c.layout.get("board"))!=TYPE_DICTIONARY:
		return false
	for k in ["origin_x","origin_y","pitch","size"]:
		if not is_int(c.layout.board.get(k),1):
			return false
	return true

static func thresholds(c: Dictionary, type: String) -> Array:
	return c.get("all_thresholds",{}).get(type,[]).duplicate()

static func tier_for(values: Array, count: int) -> int:
	var n: int=0
	for t in values:
		if count<int(t):
			break
		n+=1
	return n

static func spotlight_for(seed_value: int, stage: int, previous: int = -1) -> int:
	var r: Dictionary=seeded(seed_value,stage,"spotlight")
	if previous<0 or previous>=24:
		return next_int(r,24)
	var n: int=next_int(r,23)
	return n+1 if n>=previous else n

static func initial_state(seed_value: int = 1, started: bool = false) -> Dictionary:
	var seed_n: int=absi(seed_value)%2147483647
	return {"version":1,"started":started,"seed":seed_n,"stage":1,"last_completed":0,"spotlight":spotlight_for(seed_n,1),"spotlight_moved":false,"memories":{},"scarves":[],"chefs":[],"tools_granted":[],"fairy_claimed":0,"buried_claimed":0,"fallback":{}}

static func validate_state(c: Dictionary, s: Variant) -> bool:
	if typeof(s)!=TYPE_DICTIONARY or s.size()!=initial_state().size():
		return false
	for k in initial_state():
		if not s.has(k):
			return false
	if not is_int(s.version,1,1) or not is_int(s.seed,0,2147483646) or not is_int(s.stage,1) or not is_int(s.last_completed) or not is_int(s.spotlight,0,23) or not is_int(s.fairy_claimed,0,4) or not is_int(s.buried_claimed):
		return false
	for k in ["started","spotlight_moved"]:
		if typeof(s[k])!=TYPE_BOOL:
			return false
	for k in ["memories","fallback"]:
		if typeof(s[k])!=TYPE_DICTIONARY:
			return false
	for k in ["scarves","chefs","tools_granted"]:
		if typeof(s[k])!=TYPE_ARRAY:
			return false
	if s.scarves.size()>4 or s.chefs.size()>2:
		return false
	for id in s.memories:
		if not is_string(id) or id.is_empty() or not is_string(s.memories[id]) or s.memories[id] not in ORDER:
			return false
	for entry in s.scarves:
		if typeof(entry)!=TYPE_DICTIONARY or entry.size()!=2 or not is_string(entry.get("item")) or not c.normal.scarves.has(entry.item) or not is_string(entry.get("holder")):
			return false
	var side_cfg: Dictionary=SideMechanicsData.load_config()
	for k in ["chefs","tools_granted"]:
		var seen: Array=[]
		for id in s[k]:
			if not is_string(id) or id.is_empty() or id in seen:
				return false
			if k=="tools_granted" and id not in side_cfg.get("fairy",{}).get("artificial",[]):
				return false
			seen.append(id)
	return s.fallback.is_empty() or SideMechanicsData.validate_state(side_cfg,s.fallback)

static func ground_bonus(c: Dictionary, tier_index: int, depth: int, full_rows: int) -> Dictionary:
	var t: int=clampi(tier_index,0,4)
	var d: int=clampi(depth,0,int(c.ground.max_depth))
	var rows: int=clampi(full_rows,0,3)
	var defense: int=d*int(c.ground.defense[t])
	var attack: int=int(c.ground.attack[t]) if d==int(c.ground.max_depth) else 0
	if t==4:
		defense+=rows*int(c.ground.row_defense)
		if rows==3:
			attack+=int(c.ground.full_attack)
	return {"def":defense,"spe_def":defense,"atk":attack,"armor":int(c.ground.armor[t]) if d>0 else 0}

static func full_rows(c: Dictionary, depths: Array) -> int:
	var n: int=0
	for y in range(3):
		var full: bool=true
		for x in range(8):
			var i: int=y*8+x
			if i>=depths.size() or int(depths[i])<int(c.ground.max_depth):
				full=false
		if full:
			n+=1
	return n

static func boosted_count(c: Dictionary, type: String, count: int, stellar_tier: int) -> int:
	var th: Array=thresholds(c,type)
	if type=="STELLAR" or th.is_empty() or stellar_tier<=0:
		return count
	if stellar_tier>=3:
		return maxi(count,int(th.back()))
	return count+int(c.stellar.bonus[stellar_tier]) if count>=int(th[0]) else count
