extends SceneTree

# Deterministic Appendix A reference for ROADMAP C8.
# Self-contained so the same goldens are available with the stubbed base.
var fails: int = 0
var cfg: Dictionary = {}

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _initialize() -> void:
	call_deferred("_run")

func _nums(a: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for x in a:
		parts.append("%d" % int(x))
	return ",".join(parts) if not parts.is_empty() else "-"

func _rect(v: Array, w: int, h: int) -> String:
	var sx: float = float(w)/1920.0
	var sy: float = float(h)/1080.0
	return "%d,%d,%d,%d" % [roundi(float(v[0])*sx),roundi(float(v[1])*sy),roundi(float(v[2])*sx),roundi(float(v[3])*sy)]

func _b(v: bool) -> String:
	return "1" if v else "0"

func is_int(v: Variant, low: int = 0, high: int = 2147483647) -> bool:
	return (v is int or v is float) and float(v) >= low and float(v) <= high and float(v) == floor(float(v))


func is_arr(v: Variant) -> bool:
	return typeof(v) == TYPE_ARRAY


func allowed_form(c: Dictionary, base: String, target: Variant) -> bool:
	if not is_str(target) or not c.forms.has(base) or not c.forms.has(target):
		return false
	return target == base or (c.forms[target].category != "base" and c.forms[target].base == base)


func is_str(v: Variant) -> bool:
	return typeof(v) == TYPE_STRING


func member(a: Array, v: Variant) -> bool:
	if not is_str(v):
		return false
	for x in a:
		if is_str(x) and x == v:
			return true
	return false


func strings(v: Variant) -> bool:
	if not is_arr(v):
		return false
	for x in v:
		if not is_str(x):
			return false
	return true


func season(c: Dictionary, stage: int) -> String:
	var index: int = int(maxi(1,stage)-1) / int(c.season_length)
	return str(c.seasons[index % c.seasons.size()])


func dominant(c: Dictionary, counts: Dictionary, candidates: Array) -> String:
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


func _matches(c: Dictionary, r: Dictionary, ctx: Dictionary, top: String) -> bool:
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


func resolve_form(c: Dictionary, base: String, ctx: Dictionary = {}, override: String = "") -> String:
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


func roll(seed_value: int, key: String, denominator: int) -> bool:
	if denominator <= 0:
		return false
	var h: int = 5381
	for b in ("%d:%s" % [seed_value,key]).to_utf8_buffer():
		h = (h*33+int(b)) % 2147483647
	h = (h*48271) % 2147483647
	h = (h*48271) % 2147483647
	return h % denominator == 0


func pack_custom(c: Dictionary, shiny: bool, emotion: String) -> int:
	var index: int = c.collection_emotions.find(emotion)
	return (128 if shiny else 0) | maxi(0,index)


func unpack_custom(c: Dictionary, value: int) -> Dictionary:
	var index: int = value & 127
	return {"shiny":value >= 128,"emotion":str(c.collection_emotions[index]) if index < c.collection_emotions.size() else "Normal"}


func emotion_for(c: Dictionary, context: String, info: Dictionary = {}, selected: String = "Auto") -> String:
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


func portrait(c: Dictionary, form: String, shiny: bool, emotion: String) -> Dictionary:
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


func _run() -> void:
	var j: JSON = JSON.new()
	var err: int = j.parse(FileAccess.get_file_as_string("res://data/alt_forms/config.json"))
	_check(err == OK and typeof(j.data) == TYPE_DICTIONARY,"config readable")
	if err != OK or typeof(j.data) != TYPE_DICTIONARY:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = j.data
	_check(typeof(cfg.get("background")) == TYPE_STRING and cfg.background == "res://assets/backgrounds/crystal_cave1.png","Crystal Cave background")
	var alternates: int = 0
	var portraits: int = 0
	var shiny_sprites: int = 0
	for fid in cfg.forms:
		var f: Dictionary = cfg.forms[fid]
		if str(f.category) != "base":
			alternates += 1
		portraits += cfg.forms[fid].portraits.normal.size()+cfg.forms[fid].portraits.shiny.size()
		if not f.sprites.shiny.is_empty():
			shiny_sprites += 1
		_check(ResourceLoader.exists(str(f.portrait_atlas)) or str(f.portrait_atlas).is_empty(),"portrait atlas "+str(fid))
	print("C8_CONFIG species=%d forms=%d alternates=%d portraits=%d shiny_sprites=%d hotkey=%s" % [cfg.species.size(),cfg.forms.size(),alternates,portraits,shiny_sprites,str(cfg.hotkey)])
	var cases: Array = [
		["geodude",{"area":"beach_cave"},""],
		["geodude",{"area":"magma_cavern3"},""],
		["geodude",{"area":"beach_cave"},"geodude"],
		["darmanitan",{"area":"tiny_woods","hp":100,"max_hp":100},""],
		["darmanitan",{"area":"tiny_woods","hp":29,"max_hp":100},""],
		["darmanitan",{"area":"magma_cavern3","hp":29,"max_hp":100},""],
		["darmanitan",{"area":"magma_cavern3","hp":30,"max_hp":100},""],
		["mimikyu",{"hp":49,"max_hp":100},""],
		["mimikyu",{"hp":50,"max_hp":100},""],
		["lycanroc_day",{"weather":"NIGHT"},""],
		["lycanroc_day",{"weather":"BLOODMOON"},""],
		["lycanroc_day",{"weather":"DROUGHT"},""],
		["lycanroc_day",{"weather":"ZENITH"},""],
		["pikachu",{"items":["mystic_water"],"stage":20},""],
		["pikachu",{"stage":15},""],
		["charizard",{"stage":20},""],
		["charizard",{"stage":20},"mega_charizard_x"],
		["eevee",{"stage":1},""],
		["eevee",{"stage":6},""],
		["eevee",{"stage":11},""],
		["eevee",{"stage":16},""],
		["eevee",{"stage":21},""],
		["eevee",{"stage":1,"synergies":{"WATER":3,"DARK":2}},""],
		["eevee",{"stage":1,"synergies":{"WATER":2,"DARK":2}},""]
	]
	for i in range(cases.size()):
		var c: Array = cases[i]
		var result: String = resolve_form(cfg,str(c[0]),c[1],str(c[2]))
		_check(cfg.forms.has(result),"resolved form exists")
		print("C8_FORM %d base=%s result=%s" % [i,str(c[0]),result])
	for denominator in [int(cfg.shiny.odds_denominator),int(cfg.shiny.pve_denominator),int(cfg.shiny.charm_denominator)]:
		var hits: Array = []
		for i in range(200):
			if roll(42,"unit:pikachu#%d" % i,denominator):
				hits.append(i)
		print("C8_SHINY denominator=%d hits=%s" % [denominator,_nums(hits)])
	for i in range(cfg.emotions.size()):
		var e: String = str(cfg.emotions[i])
		var packed: int = pack_custom(cfg,true,e)
		var unpacked: Dictionary = unpack_custom(cfg,packed)
		_check(bool(unpacked.shiny) and str(unpacked.emotion) == e,"packed custom")
		var p: Dictionary = portrait(cfg,"pikachu",false,e)
		var sp: Dictionary = portrait(cfg,"pikachu",true,e)
		_check(not p.is_empty() and not sp.is_empty(),"pikachu portraits")
		print("C8_EMOTION %s packed=%d normal=%s normal_frame=%s shiny=%s shiny_frame=%s" % [e,packed,str(p.get("emotion","")),_nums(p.get("frame",[])),str(sp.get("emotion","")),_nums(sp.get("frame",[]))])
	var emotions: Array = [
		["shop",{}],["shop",{"hovered":true}],["detail",{"stars":1}],["detail",{"stars":2}],
		["combat",{"hp":100,"max_hp":100}],["combat",{"hp":0,"max_hp":100}],
		["combat",{"hp":20,"max_hp":100}],["combat",{"hp":40,"max_hp":100}],
		["combat",{"damaged":true}],["combat",{"action":"attack"}],["combat",{"action":"ability"}],
		["combat",{"stunned":true}],["combat",{"pp":90,"max_pp":100}],
		["combat",{"finished":true,"result":"WIN"}],["combat",{"finished":true,"result":"LOSS"}],
		["combat",{"finished":true,"result":"DRAW"}]
	]
	for i in range(emotions.size()):
		print("C8_DYNAMIC %d context=%s emotion=%s" % [i,str(emotions[i][0]),emotion_for(cfg,str(emotions[i][0]),emotions[i][1])])
	for fid in ["pichu","pikachu","pikachu_surfer","alolan_geodude","mimikyu_busted","incineroar"]:
		for variant in ["normal","shiny"]:
			var sp2: Dictionary = cfg.forms[fid].sprites[variant]
			if sp2.is_empty():
				print("C8_SPRITE %s %s fallback" % [fid,variant])
			else:
				var counts: Array = []
				for d in ["down","downright","right","upright","up","upleft","left","downleft"]:
					counts.append(sp2.walk[d].size())
				print("C8_SPRITE %s %s idle=%s walk=%s flip_h=0" % [fid,variant,_nums(sp2.idle),_nums(counts)])
	for size in [Vector2i(1920,1080),Vector2i(1280,720)]:
		var l: Dictionary = cfg.layout
		print("C8_LAYOUT viewport=%dx%d hud=%s badge=%s card=%s roster=%s options=%s preview=%s" % [size.x,size.y,_rect(l.hud,size.x,size.y),_rect(l.badge,size.x,size.y),_rect(l.card,size.x,size.y),_rect(l.controls.Roster,size.x,size.y),_rect(l.controls.Options,size.x,size.y),_rect(l.controls.Preview,size.x,size.y)])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
