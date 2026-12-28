extends SceneTree

# Deterministic, self-contained Appendix A reference for Roster & Abilities Wave 4.
# Independent of the four files delegated for implementation.
var fails: int = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: "+message)

func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		check(false,"missing "+path)
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		check(false,"invalid "+path)
		return {}
	return parser.data

func nums(values: Array) -> String:
	var out: PackedStringArray = PackedStringArray()
	for v in values:
		out.append("%d" % int(v))
	return "/".join(out)

func strings(values: Array, separator: String = ",") -> String:
	var out: PackedStringArray = PackedStringArray()
	for v in values:
		out.append(str(v))
	return separator.join(out)

func base_power(a: Dictionary, cb: Dictionary, index: int) -> int:
	var p: int = int(a.power[index])
	match str(a.pattern):
		"double":
			return roundi(float(cb.speed)*float(p)/100.0)
		"ice_ball":
			return p+roundi(float(int(cb.special_defense)+10)*float(a.secondary[index])/100.0)
		"attack_multiple":
			return roundi(float(cb.atk)*float(p)/100.0)
	return p

func scaled(value: int, ap: int) -> int:
	return maxi(0,roundi(float(value)*maxf(0.0,1.0+float(ap)/100.0)))

func _initialize() -> void:
	var w: Dictionary = read_json("res://data/roster_wave4/wave4.json")
	var c: Dictionary = read_json("res://data/abilities_wave4/config.json")
	if fails > 0:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	check(w.get("order") is Array and c.get("order") is Array,"orders")
	if fails > 0:
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	var forms: int = 0
	var frames: int = 0
	var clips: int = 0
	print("W4_CONFIG species=%d abilities=%d color=%s background=%s" % [w.order.size(),c.order.size(),str(c.ap_color),str(c.background)])
	for raw in w.order:
		var sid: String = str(raw)
		var s: Dictionary = w.species[sid]
		var cb: Dictionary = s.combat
		var hp: Array = [int(cb.hp)]
		var atk: Array = [int(cb.atk)]
		for star in ["2","3"]:
			hp.append(maxi(1,roundi(float(cb.hp)*float(s.star_stats[star].hp))))
			atk.append(maxi(1,roundi(float(cb.atk)*float(s.star_stats[star].atk))))
		print("W4_SPECIES %s tier=%s types=%s forms=%s hp=%s atk=%s def=%d spedef=%d speed=%d range=%d pp=%d" % [
			sid,str(s.tier),strings(s.types),strings(s.forms,">"),nums(hp),nums(atk),
			int(cb.defense),int(cb.special_defense),int(cb.speed),int(cb.range),int(cb.max_pp)])
		var id: String = str(s.pac_ability)
		check(c.abilities.has(id),"ability "+id)
		if not c.abilities.has(id):
			continue
		var a: Dictionary = c.abilities[id]
		check(str(a.species) == sid,"ability owner "+id)
		print("W4_ABILITY %s species=%s pattern=%s power=%s secondary=%s count=%s radius=%d interval=%d duration=%d" % [
			id,sid,str(a.pattern),nums(a.power),nums(a.secondary),nums(a.count),int(a.radius),int(a.interval_ms),int(a.duration_ms)])
		for index in range(3):
			var base: int = base_power(a,cb,index)
			var values: Array = []
			for ap in [0,50,100]:
				values.append(scaled(base,ap))
			print("W4_SCALE %s star=%d base=%d ap0_50_100=%s" % [id,index+1,base,nums(values)])
		for form_value in s.forms:
			var form: String = str(form_value)
			forms += 1
			check(FileAccess.file_exists("res://assets/portraits/%s.png" % form),"portrait "+form)
			var dir: String = "res://assets/pokemon/anim8/%s/" % form
			var meta: Dictionary = read_json(dir+"anim8.json")
			for clip in ["walk","attack","ability"]:
				for facing in ["down","downright","right","upright","up","upleft","left","downleft"]:
					if not meta.has(clip) or not meta[clip].has(facing):
						check(false,"missing clip "+form+" "+clip+" "+facing)
						continue
					var info: Dictionary = meta[clip][facing]
					var n: int = int(info.frames)
					clips += 1
					check(n > 0 and info.durations_ms.size() == n,"clip metadata "+form)
					for frame in range(n):
						frames += 1
						check(FileAccess.file_exists(dir+"%s_%s_%d.png" % [clip,facing,frame]),"frame "+form)
	print("W4_ART forms=%d clips=%d frames=%d flip_h=0" % [forms,clips,frames])
	var evolution: Dictionary = read_json("res://data/evolution.json")
	var pichu: String = str(evolution.get("forms",{}).get("pikachu",["pikachu"])[0])
	var pichu_path: String = "res://assets/portraits/%s.png" % pichu
	check(pichu == "pichu" and FileAccess.file_exists(pichu_path),"Pichu portrait")
	print("W4_PORTRAIT pichu=%s" % pichu_path)
	for size in [Vector2i(1920,1080),Vector2i(1280,720)]:
		var width: int = roundi(320.0*float(size.x)/1920.0)
		var height: int = roundi(250.0*float(size.y)/1080.0)
		print("W4_LAYOUT viewport=%dx%d detail_width=%d detail_min_height=%d" % [size.x,size.y,width,height])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
