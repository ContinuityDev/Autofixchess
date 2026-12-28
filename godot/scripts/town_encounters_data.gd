extends RefCounted
class_name TownEncountersData

const PATH: String = "res://data/town_encounters/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SAVE_KEY: String = "town_encounters"
const BACKGROUND: String = "res://assets/backgrounds/crystal_cave1.png"
const STATS: Array[String] = ["hp","atk","ap","def","spe_def","speed"]
const EVENTS: Array[String] = ["gift","encounter","portal","carousel","travel"]
const WANDERER_TYPES: Array[String] = ["CATCHABLE","UNOWN","UNOWN_SPELL","DIALOG","OUTLAW"]
const EFFECTS: Array[String] = ["gold","income","items","item","sweets","team","random","gems","xp","emera","heal","heal_uncapped","ticket","rerolls","refresh","refresh_type","unit","copy","ditto","hatch","legendary","evolve","train","dojo","treasure","next_fight","outlaw","skip","flag"]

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

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not same(c.get("schema_version"),1) or c.get("background") != BACKGROUND or c.get("hotkey") != "Ctrl+T" or not safe_art(BACKGROUND):
		return false
	for key in ["gifts","encounters","encounter_schedule","pools","units","items","berries","wanderers","rules","palette","layout","art","spells","shard_exchange","carousel","portal_tiers"]:
		if not c.get(key) is Dictionary:
			return false
	for key in ["gift_stages","gift_tiers","portal_stages","item_carousel_stages","encounter_order","hatch","areas"]:
		if not c.get(key) is Array:
			return false
	if not c.get("art_sources") is Dictionary:
		return false
	for k in ["atlas_unlock_stage","stage_zero_maps_to","meowth_gold","spoink_gold"]:
		if not is_int(c.get(k),1):
			return false
	for k in ["gift_stages","portal_stages","item_carousel_stages"]:
		for stage in c[k]:
			if not is_int(stage,1):
				return false
	for id in c.units:
		var u: Variant = c.units[id]
		if not u is Dictionary or not u.get("tier") is String or not u.get("types") is Array or not u.get("names") is Array or u.names.is_empty() or not u.get("base") is bool:
			return false
		for value in u.types + u.names:
			if not value is String or value.is_empty():
				return false
	for id in c.hatch:
		if not c.units.has(id):
			return false
	for k in ["unown_chance_per_mille","shiny_chance_per_mille","catchable_chance_per_mille"]:
		if not is_int(c.wanderers.get(k),0,1000):
			return false
	for k in ["catchable_stages_min","unown_shards","shiny_unown_shards","outlaw_gold","outlaw_min","outlaw_max","delay_min_ms","delay_max_ms","max_active"]:
		if not is_int(c.wanderers.get(k),1):
			return false
	if int(c.wanderers.delay_min_ms) > int(c.wanderers.delay_max_ms) or int(c.wanderers.outlaw_min) > int(c.wanderers.outlaw_max):
		return false
	for k in ["treasure_life","mission_wins","mission_gold","leader_gold","marowak_hp_percent","marowak_atk","dojo_delay"]:
		if not is_int(c.rules.get(k),1):
			return false
	if not c.rules.get("dojo") is Array or not c.rules.get("treasure") is Array or not _bonus(c.rules.get("star_fallback")):
		return false
	for row in c.rules.dojo:
		if not row is Dictionary or not is_int(row.get("stage")):
			return false
		for k in ["hp","atk","ap"]:
			if not is_int(row.get(k)):
				return false
	for row in c.rules.treasure:
		if not row is Dictionary or row.get("id") not in ["gold","mushrooms","sweets","itemComponents","componentsAndTickets","craftableItems","goldBow"] or not is_int(row.get("weight"),1):
			return false
	if c.rules.treasure.is_empty() or not is_int(c.spells.get("stage_interval"),1) or not is_int(c.spells.get("shield")) or not is_int(c.shard_exchange.get("cost"),1) or not is_int(c.shard_exchange.get("gold"),1):
		return false
	if not c.pools.has(c.carousel.get("pool")) or not is_int(c.carousel.get("count"),1,3):
		return false
	for k in ["text","muted","card","row","button","selected","active","border"]:
		if not c.palette.get(k) is String or not Color.html_is_valid(c.palette[k]):
			return false
	if c.gifts.size() != 26 or c.encounters.size() != 31 or c.gift_tiers.size() != 3:
		return false
	var seen: Array = []
	for i in range(3):
		if not c.gift_tiers[i] is Array:
			return false
		for id in c.gift_tiers[i]:
			if id in seen or not c.gifts.has(id) or not c.gifts[id] is Dictionary or not same(c.gifts[id].get("tier"),i+1):
				return false
			seen.append(id)
	if seen.size() != c.gifts.size() or c.encounter_order.size() != c.encounters.size():
		return false
	var encounter_ids: Array = []
	for id in c.encounter_order:
		if not c.encounters.has(id) or id in encounter_ids:
			return false
		encounter_ids.append(id)
	for table in [c.gifts,c.encounters]:
		for id in table:
			var d: Variant = table[id]
			if not d is Dictionary or not safe_art(d.get("icon")) or not d.get("name") is String or not d.get("description") is String or not is_int(d.get("price")) or not d.get("effects") is Array:
				return false
			for e in d.effects:
				if not e is Dictionary or not e.get("type") in EFFECTS:
					return false
				for field in ["count","delay","hp","atk","ap","def","spe_def","speed"]:
					if e.has(field) and not is_int(e[field]):
						return false
				if e.type in ["items","sweets","ticket","rerolls","hatch","xp","emera","heal","heal_uncapped","gems","gold","income","skip"] and not is_int(e.get("count"),1):
					return false
				if e.type == "items" and not c.pools.has(e.get("pool")):
					return false
				if e.type == "item" and not c.items.has(e.get("id")):
					return false
				if e.type == "unit" and (e.get("tier") not in ["Common","Uncommon","Rare","Epic","Ultra","Unique"] or not is_int(e.get("stars"),1,3)):
					return false
				if e.type == "ticket" and e.get("ticket") not in ["exchange","recycle","passport"]:
					return false
				if e.type == "flag" and not initial_flags().has(e.get("flag")):
					return false
				if e.type == "hatch" and not is_int(e.get("chance"),0,100):
					return false
				if e.type == "train" and not is_int(e.get("delay"),1):
					return false
				if e.has("pool") and not c.pools.has(e.pool):
					return false
				if e.has("id") and not c.items.has(e.id):
					return false
			if table == c.encounters:
				if not d.get("mode") in ["claim","items","units"]:
					return false
				if d.mode == "items" and not str(d.get("pool","")) in ["egg"] and not c.pools.has(d.get("pool")):
					return false
	for stage in c.encounter_schedule:
		if not c.encounter_schedule[stage] is Array:
			return false
		var total: float = 0.0
		for row in c.encounter_schedule[stage]:
			if not row is Dictionary or not c.encounters.has(row.get("id")) or not is_int(row.get("num")) or not is_int(row.get("den"),1) or int(row.num) > int(row.den):
				return false
			total += float(row.num)/float(row.den)
		if total > 1.000001:
			return false
	for table in [c.items,c.berries]:
		for id in table:
			if not table[id] is Dictionary or not safe_art(table[id].get("icon")):
				return false
	for pool in c.pools.values():
		if not pool is Array or pool.is_empty():
			return false
		for id in pool:
			if not c.items.has(id) and not c.berries.has(id):
				return false
	for a in c.areas:
		if not a is Dictionary or not safe_art(a.get("icon")) or not a.get("synergies") is Array:
			return false
	for key in ["gift","egg","ditto","melmetal","reroll","exchange","recycle","passport","shards","carousel"]:
		if not safe_art(c.art.get(key)):
			return false
	for path in c.art_sources.keys() + c.art.values():
		if not safe_art(path):
			return false
	if not c.wanderers.get("art") is Dictionary:
		return false
	for path in c.wanderers.art.values():
		if not safe_art(path):
			return false
	for key in ["viewport","hud","card"]:
		if not valid_rect(c.layout.get(key)):
			return false
	var layout_fields: Dictionary = {"controls":["Title","Close","Subtitle","Info","Card0","Card1","Card2","Status","Prev","Page","Next","Secondary","Tertiary","TabGifts","TabTown","TabWanderers","TabSupplies","TabGuide"],"info":["Image","Name","Description","Details"],"offer":["Image","Name","Description","Action"]}
	for key in layout_fields:
		if not c.layout.get(key) is Dictionary or c.layout[key].is_empty():
			return false
		for field in layout_fields[key]:
			if not valid_rect(c.layout[key].get(field)):
				return false
		for rect in c.layout[key].values():
			if not valid_rect(rect):
				return false
	return true

static func seeded(seed_value: int, stage: int, purpose: String) -> Dictionary:
	var h: int = 5381
	for b in ("%d:%d:%s" % [seed_value,stage,purpose]).to_utf8_buffer():
		h = (h*33+int(b)) % 2147483646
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
	return "" if values.is_empty() else values[next_int(r,values.size())]

static func sample(r: Dictionary, values: Array, count: int) -> Array:
	var pool: Array = values.duplicate()
	var out: Array = []
	while out.size() < count and not pool.is_empty():
		out.append(pool.pop_at(next_int(r,pool.size())))
	return out

static func gift_offers(c: Dictionary, seed_value: int, stage: int, given: Array = []) -> Array:
	if not has_int(c.gift_stages,stage):
		return []
	var r: Dictionary = seeded(seed_value,stage,"gifts")
	var out: Array = []
	for tier in c.gift_tiers:
		var pool: Array = []
		for id in tier:
			if id not in given and not (id in ["EMERA","GOLDEN_EMERA","DELUXE_BOX"] and stage <= int(c.atlas_unlock_stage)):
				pool.append(id)
		if not pool.is_empty():
			var id: String = str(pick(r,pool))
			out.append(offer("gift",id,int(c.gifts[id].price)))
	return out

static func select_encounter(c: Dictionary, seed_value: int, stage: int, seen: Array = [], special_rule: bool = false) -> String:
	if stage == 1 and special_rule:
		return ""
	var pac: int = 0 if stage == int(c.stage_zero_maps_to) else stage
	var r: Dictionary = seeded(seed_value,stage,"encounter")
	var roll: int = next_int(r,1000)
	var cursor: int = 0
	for row in c.encounter_schedule.get(str(pac),[]):
		cursor += int(int(row.num)*1000 / int(row.den))
		if roll < cursor:
			return "" if row.id in seen else str(row.id)
	return ""

static func offer(kind: String, id: String, price: int = 0, stars: int = 1) -> Dictionary:
	return {"kind":kind,"id":id,"price":price,"stars":stars}

static func portal_offers(c: Dictionary, seed_value: int, stage: int, current: String = "", purpose: String = "portal") -> Array:
	var pool: Array = []
	for a in c.areas:
		if a.id != current:
			pool.append(a.id)
	var out: Array = []
	for id in sample(seeded(seed_value,stage,purpose),pool,3):
		out.append(offer("portal",str(id)))
	return out

static func base_candidates(c: Dictionary, tier: String) -> Array:
	var out: Array = []
	for id in c.units:
		if c.units[id].tier == tier and (bool(c.units[id].base) or tier == "Unique"):
			out.append(id)
	out.sort()
	return out

static func initial_flags() -> Dictionary:
	return {"marowak":0,"mission":0,"mission_wins":0,"leader":0,"dusknoir":0,"spoink":0,"treasure":0,"amulet":0,"picnic":0,"spell":0}

static func initial_state() -> Dictionary:
	return {"version":1,"started":false,"seed":1,"stage":0,"rng":1,"gifts_given":[],"seen":[],"gift":{},"encounter":{},"portal":{},"carousel":{},"travel":{},"wanderers":[],"pending":[],"training":[],"tickets":{"exchange":0,"recycle":0,"passport":0},"free_rerolls":0,"shards":0,"income":0,"flags":initial_flags(),"outlaw_stage":0,"elapsed_ms":0,"next_wanderer":1,"rotation":1,"last_completed":0}

static func area(c: Dictionary, id: String) -> Dictionary:
	for a in c.areas:
		if a.id == id:
			return a
	return {}

static func _bonus(v: Variant) -> bool:
	if not v is Dictionary:
		return false
	for k in v:
		if not k in STATS or not is_int(v[k]):
			return false
	return true

static func _known_offer(c: Dictionary, o: Variant) -> bool:
	if not o is Dictionary or not o.get("id") is String or not is_int(o.get("price")) or not is_int(o.get("stars"),1,3):
		return false
	match o.get("kind"):
		"gift": return c.gifts.has(o.id)
		"claim": return c.encounters.has(o.id)
		"item": return c.items.has(o.id) or c.berries.has(o.id)
		"unit": return c.units.has(o.id)
		"egg": return o.id in ["egg","golden_egg"]
		"portal": return not area(c,o.id).is_empty()
	return false

static func validate_state(c: Dictionary, s: Variant) -> bool:
	if not s is Dictionary:
		return false
	var defaults: Dictionary = initial_state()
	for k in defaults:
		if not s.has(k):
			return false
		if defaults[k] is int:
			if not is_int(s[k],-1 if k == "rotation" else 0):
				return false
		elif typeof(s[k]) != typeof(defaults[k]):
			return false
	if int(s.version) != 1 or int(s.rng) < 1 or int(s.rng) >= 2147483647 or int(s.rotation) not in [-1,1] or int(s.next_wanderer) < 1 or int(s.last_completed) > int(s.stage):
		return false
	for pair in [[s.gifts_given,c.gifts],[s.seen,c.encounters]]:
		var ids: Array = []
		for id in pair[0]:
			if not id is String or not pair[1].has(id) or id in ids:
				return false
			ids.append(id)
	for k in EVENTS:
		var e: Dictionary = s[k]
		if e.is_empty():
			continue
		if not e.get("id") is String or not is_int(e.get("stage"),1,int(s.stage)) or not e.get("resolved") is bool or not e.get("offers") is Array:
			return false
		if int(e.stage) != int(s.stage) or e.offers.size() > 3:
			return false
		if k == "encounter":
			if not c.encounters.has(e.id):
				return false
		elif e.id != k:
			return false
		var kinds: Dictionary = {"gift":["gift"],"encounter":["claim","item","unit","egg"],"portal":["portal"],"carousel":["item"],"travel":["portal"]}
		var offered: Array = []
		for o in e.offers:
			if not _known_offer(c,o) or o.kind not in kinds[k] or o.id in offered:
				return false
			offered.append(o.id)
			if k == "gift" and int(o.price) != int(c.gifts[o.id].price):
				return false
			if k in ["portal","carousel","travel"] and int(o.price) != 0:
				return false
	for k in ["flags","tickets"]:
		for field in defaults[k]:
			if not is_int(s[k].get(field)):
				return false
	var ids: Array = []
	for w in s.wanderers:
		if not w is Dictionary or not w.get("id") is String or w.id.is_empty() or w.id in ids or not w.get("type") in WANDERER_TYPES or not w.get("species") is String or not w.get("shiny") is bool or not w.get("behavior") is String or not w.get("data") is String or not is_int(w.get("delay_ms")):
			return false
		if not c.units.has(w.species) and not c.wanderers.art.has(w.species):
			return false
		ids.append(w.id)
	for r in s.pending:
		if not r is Dictionary or not r.get("kind") in ["unit","item","egg","golden_egg","ditto","melmetal"] or not r.get("id") is String or not is_int(r.get("stars"),1,3) or not _bonus(r.get("bonus")):
			return false
		if r.kind == "unit" and not c.units.has(r.id):
			return false
		if r.kind == "item" and not c.items.has(r.id):
			return false
		if r.kind not in ["unit","item"] and r.id != r.kind:
			return false
	for t in s.training:
		if not t is Dictionary or not t.get("unit") is String or not is_int(t.get("due"),1) or not _bonus(t.get("bonus")):
			return false
	return true

static func unit_name(c: Dictionary, id: String, stars: int = 1) -> String:
	var names: Array = c.units.get(id,{}).get("names",[])
	return id.capitalize() if names.is_empty() else str(names[clampi(stars-1,0,names.size()-1)])

static func unit_icon(c: Dictionary, id: String, stars: int = 1) -> String:
	var form: String = unit_name(c,id,stars).to_lower().replace("'","").replace(" ","_")
	var path: String = "res://assets/portraits/%s.png" % form
	if safe_art(path):
		return path
	return "res://assets/portraits/%s.png" % id

static func describe(c: Dictionary, o: Dictionary) -> Dictionary:
	var id: String = str(o.get("id",""))
	var d: Dictionary = {}
	match o.get("kind"):
		"gift": d = c.gifts.get(id,{})
		"claim": d = c.encounters.get(id,{})
		"portal":
			var a: Dictionary = area(c,id)
			return {"name":a.get("name",id),"description":"Travel to this region. Types: "+" · ".join(PackedStringArray(a.get("synergies",[]))),"icon":a.get("icon","")}
		"unit":
			var stars: int = int(o.get("stars",1))
			return {"name":unit_name(c,id,stars),"description":"%d★ %s Pokémon. %s" % [stars,c.units.get(id,{}).get("tier","")," · ".join(PackedStringArray(c.units.get(id,{}).get("types",[])))],"icon":unit_icon(c,id,stars)}
		"egg": return {"name":id.capitalize(),"description":"A Pokémon will hatch from this egg.","icon":c.art.egg}
		"item":
			d = c.items.get(id,c.berries.get(id,{}))
			var desc: String = ItemData.description_of(id)
			if desc.is_empty() or desc.length() > 110 or "_" in desc:
				desc = "Receive this item in your inventory."
			return {"name":d.get("name",id.capitalize()),"description":desc,"icon":d.get("icon","")}
	return {"name":d.get("name",id.capitalize()),"description":d.get("description",""),"icon":d.get("icon","")}
