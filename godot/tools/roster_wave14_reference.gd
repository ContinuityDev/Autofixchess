extends SceneTree

# Deterministic, self-contained Appendix A reference for Roster & Abilities Wave 11.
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
	var pattern: String = str(a.pattern)
	if pattern == "body_slam":
		return roundi(float(cb.hp)*float(p)/100.0)
	if pattern == "fury_swipes":
		return maxi(0,ceili(float(cb.atk)))
	return p

func scaled(value: int, ap: int) -> int:
	return maxi(0,roundi(float(value)*maxf(0.0,1.0+float(ap)/100.0)))

func _initialize() -> void:
	var w: Dictionary = read_json("res://data/roster_wave14/wave14.json")
	var c: Dictionary = read_json("res://data/abilities_wave14/config.json")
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
	print("W14_CONFIG species=%d abilities=%d color=%s background=%s" % [w.order.size(),c.order.size(),str(c.ap_color),str(c.background)])
	for raw in w.order:
		var sid: String = str(raw)
		var s: Dictionary = w.species[sid]
		var cb: Dictionary = s.combat
		var hp: Array = [int(cb.hp)]
		var atk: Array = [int(cb.atk)]
		for star in ["2","3"]:
			hp.append(maxi(1,roundi(float(cb.hp)*float(s.star_stats[star].hp))))
			atk.append(maxi(1,roundi(float(cb.atk)*float(s.star_stats[star].atk))))
		print("W14_SPECIES %s tier=%s types=%s forms=%s hp=%s atk=%s def=%d spedef=%d speed=%d range=%d pp=%d" % [
			sid,str(s.tier),strings(s.types),strings(s.forms,">"),nums(hp),nums(atk),
			int(cb.defense),int(cb.special_defense),int(cb.speed),int(cb.range),int(cb.max_pp)])
		var id: String = str(s.pac_ability)
		check(c.abilities.has(id),"ability "+id)
		if not c.abilities.has(id):
			continue
		var a: Dictionary = c.abilities[id]
		check(str(a.species) == sid,"ability owner "+id)
		print("W14_ABILITY %s species=%s pattern=%s power=%s secondary=%s count=%s radius=%d interval=%d duration=%d" % [
			id,sid,str(a.pattern),nums(a.power),nums(a.secondary),nums(a.count),int(a.radius),int(a.interval_ms),int(a.duration_ms)])
		for index in range(3):
			var star_cb: Dictionary = cb.duplicate()
			if index > 0:
				star_cb.atk = maxi(1,roundi(float(cb.atk)*float(s.star_stats[str(index+1)].atk)))
				star_cb.hp = maxi(1,roundi(float(cb.hp)*float(s.star_stats[str(index+1)].hp)))
				star_cb.defense = roundi(float(cb.defense)*float(s.star_stats[str(index+1)].defense))
			var base: int = base_power(a,star_cb,index)
			var values: Array = []
			for ap in [0,50,100]:
				if str(a.pattern) == "payday":
					values.append(maxi(0,roundi(float(base)*maxf(0.0,2.0+float(ap)/100.0))))
				else:
					values.append(scaled(base,ap))
			print("W14_SCALE %s star=%d base=%d ap0_50_100=%s" % [id,index+1,base,nums(values)])
		var seen_forms: Array = []
		for form_value in s.forms:
			var form: String = str(form_value)
			if form in seen_forms:
				continue
			seen_forms.append(form)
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
	print("W14_ART forms=%d clips=%d frames=%d flip_h=0" % [forms,clips,frames])
	var evolution: Dictionary = read_json("res://data/evolution.json")
	var pichu: String = str(evolution.get("forms",{}).get("pikachu",["pikachu"])[0])
	var pichu_path: String = "res://assets/portraits/%s.png" % pichu
	check(pichu == "pichu" and FileAccess.file_exists(pichu_path),"Pichu portrait")
	print("W14_PORTRAIT pichu=%s" % pichu_path)
	for size in [Vector2i(1920,1080),Vector2i(1280,720)]:
		var width: int = roundi(320.0*float(size.x)/1920.0)
		var height: int = roundi(250.0*float(size.y)/1080.0)
		print("W14_LAYOUT viewport=%dx%d detail_width=%d detail_min_height=%d" % [size.x,size.y,width,height])
	var shiny: Dictionary = read_json("res://data/roster_wave14/shiny.json")
	var shiny_count: int = 0
	if shiny.get("forms") is Dictionary and shiny.get("shiny_portraits") is Dictionary:
		for sid_value in w.order:
			for form_value in w.species[str(sid_value)].forms:
				var form: String = str(form_value)
				if shiny.forms.has(form) and shiny.shiny_portraits.has(form):
					var sf: Dictionary = shiny.forms[form]
					var paths: Array = [str(shiny.shiny_portraits[form]),str(sf.portrait_atlas),str(sf.sprite_atlases.shiny)]
					var complete: bool = sf.portraits.shiny.has("Normal") and not sf.sprites.shiny.is_empty()
					for path in paths:
						if not FileAccess.file_exists(str(path)):
							complete = false
					check(complete,"shiny art "+form)
					if complete:
						shiny_count += 1
				else:
					check(false,"missing shiny form "+form)
			# Repeated final forms of two-stage lines are counted twice above;
			# remove the duplicate for those lines.
			var line_forms: Array = w.species[str(sid_value)].forms
			if str(line_forms[0]) == str(line_forms[1]) and str(line_forms[1]) == str(line_forms[2]):
				shiny_count -= 2
			elif str(line_forms[1]) == str(line_forms[2]):
				shiny_count -= 1
	else:
		check(false,"shiny configuration")
	print("W14_SHINY forms=%d" % shiny_count)
	var overlay: String = FileAccess.get_file_as_string("res://scripts/alt_forms_overlay.gd")
	var collection: String = overlay.get_slice("class CollectionCombatView extends CombatView8:",1)
	var no_emotes: bool = not collection.is_empty() and not collection.contains("portrait")
	check(no_emotes,"no floating emotion portraits")
	print("W14_COMBAT emotion_portraits=%d sparkles=%d" % [0 if no_emotes else 1,1 if collection.contains("collection_model.config.art.sparkle") else 0])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
