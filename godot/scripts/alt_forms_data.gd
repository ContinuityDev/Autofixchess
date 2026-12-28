extends RefCounted
class_name AltFormsData
const PATH: String = "res://data/alt_forms/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const SAVE_KEY: String = "alt_forms"
const CUSTOMS_PATH: String = "user://pokemon_customs.json"
const BACKGROUND: String = "res://assets/backgrounds/crystal_cave1.png"
const DIRECTIONS: Array[String] = ["down","downright","right","upright","up","upleft","left","downleft"]

static var _textures: Dictionary = {}
static var _metadata: Dictionary = {}

static func is_int(v: Variant, low: int = 0, high: int = 2147483647) -> bool:
	return (v is int or v is float) and float(v) >= low and float(v) <= high and float(v) == floor(float(v))


static func is_arr(v: Variant) -> bool:
	return typeof(v) == TYPE_ARRAY


static func allowed_form(c: Dictionary, base: String, target: Variant) -> bool:
	if not is_str(target) or not c.forms.has(base) or not c.forms.has(target):
		return false
	return target == base or (c.forms[target].category != "base" and c.forms[target].base == base)


static func is_str(v: Variant) -> bool:
	return typeof(v) == TYPE_STRING


static func member(a: Array, v: Variant) -> bool:
	if not is_str(v):
		return false
	for x in a:
		if is_str(x) and x == v:
			return true
	return false


static func strings(v: Variant) -> bool:
	if not is_arr(v):
		return false
	for x in v:
		if not is_str(x):
			return false
	return true


static func season(c: Dictionary, stage: int) -> String:
	var index: int = int(maxi(1,stage)-1) / int(c.season_length)
	return str(c.seasons[index % c.seasons.size()])


static func dominant(c: Dictionary, counts: Dictionary, candidates: Array) -> String:
	var best: String = ""
	var best_count: int = 0
	var order: Array = c.synergy_order.duplicate()
	var extra: Array = counts.keys()
	extra.sort()
	for k in extra:
		if not order.has(k):
			order.append(k)
	for k in order:
		if not candidates.has(k):
			continue
		var n: Variant = counts.get(k,0)
		if is_int(n) and int(n) > best_count:
			best = str(k)
			best_count = int(n)
	return best


static func _matches(c: Dictionary, r: Dictionary, ctx: Dictionary, top: String) -> bool:
	match str(r.kind):
		"region":
			return member(r.values,ctx.get("area",""))
		"season":
			return member(r.values,season(c,int(ctx.get("stage",1))))
		"weather":
			return member(r.values,ctx.get("weather","NEUTRAL"))
		"stage":
			return int(ctx.get("stage",1)) >= int(r.values[0])
		"item":
			for item in ctx.get("items",[]):
				if member(r.values,item):
					return true
		"synergy":
			return not top.is_empty() and member(r.values,top)
		"hp":
			var hp: int = int(ctx.get("hp",100))
			var maximum: int = maxi(1,int(ctx.get("max_hp",100)))
			return hp > 0 and hp * 100 < int(r.values[0]) * maximum
	return false


static func resolve_form(c: Dictionary, base: String, ctx: Dictionary = {}, override: String = "") -> String:
	if not c.forms.has(base):
		return base
	if allowed_form(c,base,override):
		return override
	var rules: Array = c.rules.get(base,[])
	var candidates: Array = []
	for r in rules:
		if r.kind == "synergy":
			candidates.append_array(r.values)
	var top: String = dominant(c,ctx.get("synergies",{}),candidates)
	var current: String = base
	for r in rules:
		if r.kind != "hp" and _matches(c,r,ctx,top):
			current = str(r.target)
			break
	for r in c.rules.get(current,[]):
		if r.kind == "hp" and _matches(c,r,ctx,top):
			return str(r.target)
	return current


static func roll(seed_value: int, key: String, denominator: int) -> bool:
	if denominator <= 0:
		return false
	var h: int = 5381
	for b in ("%d:%s" % [seed_value,key]).to_utf8_buffer():
		h = (h*33+int(b)) % 2147483647
	h = (h*48271) % 2147483647
	h = (h*48271) % 2147483647
	return h % denominator == 0


static func pack_custom(c: Dictionary, shiny: bool, emotion: String) -> int:
	var index: int = c.collection_emotions.find(emotion)
	return (128 if shiny else 0) | maxi(0,index)


static func unpack_custom(c: Dictionary, value: int) -> Dictionary:
	var index: int = value & 127
	return {"shiny":(value & 128) != 0,"emotion":str(c.collection_emotions[index]) if index < c.collection_emotions.size() else "Normal"}


static func emotion_for(c: Dictionary, context: String, info: Dictionary = {}, selected: String = "Auto") -> String:
	if member(c.emotions,selected):
		return selected
	if context == "shop":
		return "Happy" if bool(info.get("hovered",false)) else "Normal"
	if context == "combat":
		var hp: int = int(info.get("hp",100))
		var maximum: int = maxi(1,int(info.get("max_hp",100)))
		if hp <= 0:
			return "Crying"
		if bool(info.get("finished",false)):
			if str(info.get("result","")) == "WIN":
				return "Joyous"
			if str(info.get("result","")) == "LOSS":
				return "Sad"
			return "Sigh"
		if bool(info.get("stunned",false)):
			return "Stunned"
		if hp*100 < maximum*25:
			return "Teary-Eyed"
		if bool(info.get("damaged",false)):
			return "Pain"
		if str(info.get("action","")) == "ability":
			return "Shouting"
		if str(info.get("action","")) == "attack":
			return "Angry"
		if hp*100 < maximum*50:
			return "Worried"
		if int(info.get("max_pp",0)) > 0 and int(info.get("pp",0))*100 >= int(info.get("max_pp",0))*80:
			return "Inspired"
		return "Determined"
	if context == "detail":
		return "Happy" if int(info.get("stars",1)) >= 2 else "Normal"
	return "Normal"


static func portrait(c: Dictionary, form: String, shiny: bool, emotion: String) -> Dictionary:
	if not c.forms.has(form):
		return {}
	var f: Dictionary = c.forms[form]
	var requested: String = emotion if member(c.emotions,emotion) else "Normal"
	var variants: Array = ["shiny","normal"] if shiny else ["normal"]
	for variant in variants:
		var available: Dictionary = f.portraits[variant]
		var chain: Array = [requested]
		chain.append_array(c.emotion_fallbacks.get(requested,[]))
		chain.append("Normal")
		for e in chain:
			if available.has(e):
				return {"path":str(f.portrait_atlas),"frame":available[e],"emotion":str(e),"shiny":variant == "shiny","form":form}
	return {}


static func parse_json(text: String) -> Variant:
	var j: JSON = JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data

static func normalize(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT:
			if is_finite(v) and v == floor(v) and absf(v) < 9223372036854775808.0:
				return int(v)
		TYPE_DICTIONARY:
			var d: Dictionary = {}
			for key in v:
				d[key] = normalize(v[key])
			return d
		TYPE_ARRAY:
			var a: Array = []
			for element in v:
				a.append(normalize(element))
			return a
	return v

static func same(a: Variant, b: Variant) -> bool:
	if (a is int or a is float) and (b is int or b is float):
		if a is int and b is int:
			return int(a)==int(b)
		return float(a)==float(b)
	if typeof(a) != typeof(b):
		return false
	if a is Dictionary:
		if a.size() != b.size():
			return false
		for key in a:
			if not b.has(key) or not same(a[key], b[key]):
				return false
		return true
	if a is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not same(a[i], b[i]):
				return false
		return true
	return a == b

static func has_int(a: Array, value: int) -> bool:
	for v in a:
		if is_int(v, -2147483648) and int(v) == value:
			return true
	return false

static func valid_rect(v: Variant) -> bool:
	if not v is Array or v.size() != 4:
		return false
	for i in range(4):
		if not is_int(v[i], 1 if i >= 2 else 0):
			return false
	return true

static func safe_art(path: Variant) -> bool:
	return is_str(path) and path.begins_with("res://assets/") and not ".." in path and not "\\" in path and path.ends_with(".png") and (FileAccess.file_exists(path) or ResourceLoader.exists(path))

static func parse_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return parse_json(FileAccess.get_file_as_string(path))

static func load_config(path: String = PATH) -> Dictionary:
	var raw: Variant = parse_file(path)
	return normalize(raw) if validate_config(raw) else {}

static func is_dict(v: Variant) -> bool:
	return typeof(v) == TYPE_DICTIONARY

static func valid_frame(v: Variant) -> bool:
	if not v is Array or v.size() != 8:
		return false
	for i in range(8):
		if not is_int(v[i], 1 if i in [2,3,6,7] else 0):
			return false
	return int(v[4])+int(v[2]) <= int(v[6]) and int(v[5])+int(v[3]) <= int(v[7])

static func _keys(d: Variant, keys: Array) -> bool:
	if not d is Dictionary:
		return false
	for k in keys:
		if not d.has(k):
			return false
	return true

static func _unique(a: Array) -> bool:
	var seen: Dictionary = {}
	for v in a:
		if seen.has(v):
			return false
		seen[v] = true
	return true

static func validate_config(c: Variant) -> bool:
	if not _keys(c, ["schema_version","title","background","hotkey","emotions","collection_emotions","emotion_costs","emotion_fallbacks","shiny","seasons","season_length","regions","species","forms","rules","synergy_order","art","art_sources","palette","layout"]):
		return false
	if not is_int(c.schema_version,1,1) or not is_str(c.title) or not is_str(c.hotkey) or not is_str(c.background) or c.background != BACKGROUND or not safe_art(c.background):
		return false
	for key in ["emotions","collection_emotions","seasons","synergy_order"]:
		if not strings(c[key]) or c[key].is_empty() or not _unique(c[key]):
			return false
	if c.emotions.size()!=20 or c.collection_emotions.size()!=20 or c.seasons.size()!=4 or not is_int(c.season_length,1):
		return false
	for emotion in c.emotions:
		if not c.collection_emotions.has(emotion):
			return false
	if not c.emotion_costs is Array or c.emotion_costs.size()!=20:
		return false
	for cost in c.emotion_costs:
		if not is_int(cost):
			return false
	if not _keys(c.emotion_fallbacks,c.emotions):
		return false
	for emotion in c.emotion_fallbacks:
		if not c.emotions.has(emotion) or not strings(c.emotion_fallbacks[emotion]):
			return false
		for fallback in c.emotion_fallbacks[emotion]:
			if not c.emotions.has(fallback):
				return false
	if not _keys(c.shiny,["odds_denominator","pve_denominator","charm_denominator","collection_percent"]):
		return false
	for key in ["odds_denominator","pve_denominator","charm_denominator","collection_percent"]:
		if not is_int(c.shiny[key],1):
			return false
	if not _keys(c.regions,["ALOLA","GALAR"]):
		return false
	for region in c.regions:
		if not strings(c.regions[region]):
			return false
	for key in ["species","forms","rules","art","art_sources","palette","layout"]:
		if not is_dict(c[key]):
			return false
	if c.species.is_empty() or c.forms.is_empty():
		return false
	for species in c.species:
		var s: Variant = c.species[species]
		if not is_str(species) or not _keys(s,["name","forms"]) or not is_str(s.name) or not strings(s.forms) or s.forms.is_empty():
			return false
		for fid in s.forms:
			if not c.forms.has(fid):
				return false
	for fid in c.forms:
		var f: Variant = c.forms[fid]
		if not is_str(fid) or not _keys(f,["name","index","pac","category","base","portrait_atlas","portraits","sprite_atlases","sprites"]):
			return false
		for key in ["name","index","pac","category","base"]:
			if not is_str(f[key]):
				return false
		if f.category not in ["base","regional","seasonal","weather","stage","item","condition","synergy"] or not c.forms.has(f.base):
			return false
		if f.category == "base" and f.base != fid:
			return false
		if not safe_art(f.portrait_atlas):
			return false
		for key in ["portraits","sprite_atlases","sprites"]:
			if not _keys(f[key],["normal","shiny"]):
				return false
		for variant in ["normal","shiny"]:
			if not is_dict(f.portraits[variant]) or not is_dict(f.sprites[variant]) or not is_str(f.sprite_atlases[variant]):
				return false
			for emotion in f.portraits[variant]:
				if not c.emotions.has(emotion) or not valid_frame(f.portraits[variant][emotion]):
					return false
			var sp: Dictionary = f.sprites[variant]
			if sp.is_empty():
				if not f.sprite_atlases[variant].is_empty():
					return false
				continue
			if not safe_art(f.sprite_atlases[variant]) or not _keys(sp,["idle","walk","attack","ability"]) or not valid_frame(sp.idle):
				return false
			for clip in ["walk","attack","ability"]:
				if not _keys(sp[clip],DIRECTIONS):
					return false
				for direction in DIRECTIONS:
					var frames: Variant = sp[clip][direction]
					if not frames is Array:
						return false
					for frame in frames:
						if not valid_frame(frame):
							return false
	for base in c.rules:
		if not c.forms.has(base) or not c.rules[base] is Array:
			return false
		for r in c.rules[base]:
			if not _keys(r,["kind","values","target"]) or not is_str(r.kind) or not is_str(r.target) or not c.forms.has(r.target) or not r.values is Array or r.values.is_empty():
				return false
			if r.kind not in ["region","season","weather","stage","item","hp","synergy"]:
				return false
			if r.kind in ["stage","hp"]:
				if r.values.size()!=1 or not is_int(r.values[0],1,100 if r.kind=="hp" else 2147483647):
					return false
			elif not strings(r.values):
				return false
			if c.forms[r.target].base != c.forms[base].base:
				return false
			if r.kind in ["season","region","synergy"]:
				var valid_values: Array = []
				match str(r.kind):
					"season": valid_values = c.seasons
					"synergy": valid_values = c.synergy_order
					"region":
						for region in c.regions.values():
							valid_values.append_array(region)
				for value in r.values:
					if not valid_values.has(value):
						return false
	if not _keys(c.art,["sparkle","shiny_charm"]):
		return false
	for key in c.art:
		if not safe_art(c.art[key]):
			return false
	for path in c.art_sources:
		if not safe_art(path) or not is_str(c.art_sources[path]):
			return false
	if not _keys(c.palette,["text","muted","card","row","button","selected","active","border"]):
		return false
	for color in c.palette.values():
		if not is_str(color) or not Color.html_is_valid(color):
			return false
	for key in ["card","hud","badge"]:
		if not valid_rect(c.layout.get(key)):
			return false
	var groups: Dictionary = {
		"controls":["Title","Close","TabForms","TabShiny","TabEmotions","Context","Roster","Options","Preview","Status"],
		"roster":["Title","Prev","Page","Next"],"species_entry":["Image","Name"],
		"options":["Title","Prev","Page","Next","Help"],"option_entry":["Image","Name","Description"],
		"preview":["Name","Sparkle","Form","Portrait","Sprite","PortraitInfo","SpriteInfo","PrevEvolution","Evolution","NextEvolution","Info","PrevDirection","Direction","NextDirection","Apply","Clear","Reset"]}
	for i in range(10):
		groups.roster.append("Species%d"%i)
		groups.options.append("Option%d"%i)
	for key in groups:
		if not _keys(c.layout.get(key),groups[key]):
			return false
		for rect in c.layout[key].values():
			if not valid_rect(rect):
				return false
	return true

static func base_form(c: Dictionary, species: String, stars: int = 1) -> String:
	var forms: Array = c.get("species",{}).get(species.split("#")[0],{}).get("forms",[])
	return "" if forms.is_empty() else str(forms[clampi(stars,1,forms.size())-1])

static func evolutions(c: Dictionary, species: String) -> Array:
	var out: Array = []
	for fid in c.get("species",{}).get(species.split("#")[0],{}).get("forms",[]):
		if not out.has(fid):
			out.append(fid)
	return out

static func alternatives(c: Dictionary, base: String) -> Array:
	var out: Array = []
	for fid in c.get("forms",{}):
		if fid != base and allowed_form(c,base,fid):
			out.append(fid)
	return out

static func sprite(c: Dictionary, form: String, shiny: bool, state: String = "idle", facing: String = "down", elapsed_ms: float = 0.0, total_ms: float = 0.0) -> Dictionary:
	if not c.forms.has(form):
		return {}
	var f: Dictionary = c.forms[form]
	var direction: String = facing if facing in DIRECTIONS else "down"
	var clip: String = state if state in ["walk","attack","ability"] else "idle"
	if clip == "idle" and direction != "down":
		clip = "walk"
	var variant: String = "shiny" if shiny and not f.sprites.shiny.is_empty() else "normal"
	var sp: Dictionary = f.sprites[variant]
	var index: int = 0
	var frames: Array = []
	var path: String = ""
	var frame: Array = []
	if not sp.is_empty():
		path = str(f.sprite_atlases[variant])
		if clip == "idle":
			frame = sp.idle
		else:
			frames = sp[clip][direction]
			# PAC supplies only an idle image for Galarian Darmanitan Zen.
			if frames.is_empty():
				frame = sp.idle
				clip = "idle"
			elif state != "idle" and total_ms > 0.0 and is_finite(elapsed_ms) and is_finite(total_ms):
				var ratio: float = fposmod(elapsed_ms,total_ms)/total_ms if clip=="walk" else clampf(elapsed_ms/total_ms,0.0,1.0)
				index = clampi(floori(ratio*frames.size()),0,frames.size()-1)
			if not frames.is_empty():
				frame = frames[index]
	else:
		var dir: String = "res://assets/pokemon/anim8/"+form
		if clip != "idle":
			if not _metadata.has(form):
				_metadata[form] = parse_file(dir+"/anim8.json")
			var raw: Variant = _metadata[form]
			if raw is Dictionary:
				var meta: Dictionary = raw.get(clip,{}).get(direction,{})
				var duration: Array = meta.get("durations_ms",[])
				index = 0 if state=="idle" else SpriteAnimator.frame_index(duration,total_ms,elapsed_ms,clip=="walk")
				path = "%s/%s_%s_%d.png"%[dir,clip,direction,index]
		if path.is_empty() or not ResourceLoader.exists(path):
			path = "res://assets/pokemon/%s.png"%form
			clip = "idle"
			index = 0
		if not ResourceLoader.exists(path):
			return {}
	return {"path":path,"frame":frame,"clip":clip,"index":index,"direction":direction,"flip_h":false,"shiny":variant=="shiny","form":form}

static func texture(desc: Dictionary) -> Texture2D:
	var path: String = str(desc.get("path",""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var frame: Array = desc.get("frame",[])
	var key: String = path
	for value in frame:
		key += ":%d"%int(value)
	if _textures.has(key):
		return _textures[key]
	if not _textures.has(path):
		_textures[path] = load(path)
	var source: Texture2D = _textures[path] as Texture2D
	if source == null or frame.is_empty():
		return source
	if not valid_frame(frame):
		return null
	var tex: AtlasTexture = AtlasTexture.new()
	tex.atlas = source
	tex.region = Rect2(int(frame[0]),int(frame[1]),int(frame[2]),int(frame[3]))
	tex.margin = Rect2(int(frame[4]),int(frame[5]),int(frame[6])-int(frame[2]),int(frame[7])-int(frame[3]))
	tex.filter_clip = true
	_textures[key] = tex
	return tex

static func clear_cache() -> void:
	_textures.clear()
	_metadata.clear()

static func default_custom() -> Dictionary:
	return {"shiny":"auto","emotion":"Auto","forms":{}}

static func valid_overrides(c: Dictionary, species: String, overrides: Variant) -> bool:
	if not c.species.has(species) or not overrides is Dictionary:
		return false
	var bases: Array = evolutions(c,species)
	for base in overrides:
		if not is_str(base) or not bases.has(base) or not allowed_form(c,base,overrides[base]):
			return false
	return true

static func valid_custom(c: Dictionary, species: String, custom: Variant) -> bool:
	return _keys(custom,["shiny","emotion","forms"]) and custom.size()==3 and is_str(custom.shiny) and custom.shiny in ["auto","on","off"] and is_str(custom.emotion) and (custom.emotion=="Auto" or c.emotions.has(custom.emotion)) and valid_overrides(c,species,custom.forms)

static func empty_customs() -> Dictionary:
	return {"schema_version":1,"customs":{},"discovered":[]}

static func validate_customs(c: Dictionary, data: Variant) -> bool:
	if not _keys(data,["schema_version","customs","discovered"]) or not is_int(data.schema_version,1,1) or not is_dict(data.customs) or not strings(data.discovered) or not _unique(data.discovered):
		return false
	for species in data.customs:
		if not is_str(species) or not valid_custom(c,species,data.customs[species]):
			return false
	for species in data.discovered:
		if not c.species.has(species):
			return false
	return true

static func initial_state(seed_value: int = 1, started: bool = false) -> Dictionary:
	return {"schema_version":1,"started":started,"seed":seed_value,"shop_serial":0,"units":{},"shop":[]}

static func validate_state(c: Dictionary, s: Variant) -> bool:
	if not _keys(s,["schema_version","started","seed","shop_serial","units","shop"]) or s.size()!=6 or not is_int(s.schema_version,1,1) or typeof(s.started)!=TYPE_BOOL or not is_int(s.seed,-2147483648) or not is_int(s.shop_serial) or not is_dict(s.units) or not is_arr(s.shop):
		return false
	for id in s.units:
		var u: Variant = s.units[id]
		if not is_str(id) or not _keys(u,["species","natural_shiny","shiny_mode","emotion_mode","overrides","shiny","emotion","form"]) or u.size()!=8:
			return false
		if not is_str(u.species) or not c.species.has(u.species) or typeof(u.natural_shiny)!=TYPE_BOOL or typeof(u.shiny)!=TYPE_BOOL or not is_str(u.emotion) or not c.emotions.has(u.emotion) or not is_str(u.form):
			return false
		if id.split("#")[0]!=u.species or not valid_custom(c,u.species,{"shiny":u.shiny_mode,"emotion":u.emotion_mode,"forms":u.overrides}):
			return false
		var allowed: bool = false
		for base in evolutions(c,u.species):
			if allowed_form(c,base,u.form):
				allowed = true
		if not allowed:
			return false
	for offer in s.shop:
		if not _keys(offer,["species","shiny"]) or offer.size()!=2 or not is_str(offer.species) or (not offer.species.is_empty() and not c.species.has(offer.species)) or typeof(offer.shiny)!=TYPE_BOOL:
			return false
	return true
