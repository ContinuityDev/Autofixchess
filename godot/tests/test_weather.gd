extends SceneTree

const ORDER = ["WINDY","NIGHT","SANDSTORM","ZENITH","RAIN","SMOG","MISTY","DROUGHT","MURKY","BLOODMOON","STORM","SNOW","NEUTRAL"]
const MAPPING = {"GRASS":"ZENITH","FIRE":"DROUGHT","WATER":"RAIN","GROUND":"SANDSTORM","FAIRY":"MISTY","ICE":"SNOW","ELECTRIC":"STORM","DARK":"NIGHT","FLYING":"WINDY","WILD":"BLOODMOON","POISON":"SMOG","GHOST":"MURKY","NORMAL":"NEUTRAL"}
var passed: int = 0
var failed: int = 0
var config: Dictionary
var types: Dictionary
var synergies: Dictionary
var evolution: Dictionary

class ReloadProbe extends "res://scripts/main.gd":
	var reload_called: bool = false
	func _reload_scene() -> void:
		reload_called = true

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
		print("PASS: "+message)
	else:
		failed += 1
		push_error("FAIL: "+message)

func _run() -> void:
	root.size = Vector2i(1920,1080)
	root.content_scale_size = Vector2i(1920,1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	_pins()
	config = WeatherData.load_config()
	check(not config.is_empty() and WeatherData.validate(config),"Valid data")
	if config.is_empty():
		quit(1)
		return
	synergies = SynergyModel.load_config()
	evolution = EvolutionData.load_config()
	types = synergies.species_types
	_data()
	_derive()
	_rng()
	_fights()
	_environment()
	_layout()
	await _views()
	await _main_checks()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func _data() -> void:
	check(WeatherData.ids(config)==ORDER,"Enum order")
	check(WeatherData.selection_mode(config)=="derived","Default derived mode")
	check(WeatherData.random_pool(config)==ORDER.slice(0,12),"Random pool")
	check(config.synergy_weather==MAPPING,"Exact mapping")
	for t in MAPPING:
		check(WeatherData.weather_for_type(config,t)==MAPPING[t],"Type mapping "+t)
	check(WeatherData.weather_for_type(config,"OTHER")=="" and not WeatherData.is_weather(config,"OTHER"),"Unknown mapping")
	check(WeatherData.entry(config,"OTHER").is_empty() and WeatherData.name_of(config,"OTHER")=="" and WeatherData.icon_path(config,"OTHER")=="" and WeatherData.tint(config,"OTHER")==Color(1,1,1,0),"Unknown weather defaults")
	var expected_names: Array[String] = ["Windy","Night","Sandstorm","Zenith","Rain","Smog","Misty","Drought","Murky","Blood Moon","Storm","Snow","Neutral"]
	var expected_summaries: Array[String] = ["+10 speed (Flying +20)","+10% crit chance","3 damage/s to non-Ground","+20% healing","+3 PP per second","+15% dodge, longer poison","+20% special damage","-3 PP per second","-30 luck (non-Ghost)","+20% physical damage","Lightning strikes","-10 speed (non-Ice)","No weather"]
	var expected_synergies: Array[String] = ["FLYING","DARK","GROUND","GRASS","WATER","POISON","FAIRY","FIRE","GHOST","WILD","ELECTRIC","ICE","NORMAL"]
	var expected_tints: Array[float] = [0,0.35,0.2,0.15,0.3,0.15,0.15,0.3,0.3,0.35,0.35,0.3,0]
	var expected_effects: Array = [
		[{"op":"speed_flat","amount":10,"type_amounts":{"FLYING":20}}],
		[{"op":"crit_chance","amount":0.1}],
		[{"op":"damage_per_second","amount":3,"first_ms":0,"interval_ms":1000,"exempt_types":["GROUND"]}],
		[{"op":"heal_ratio","ratio":1.2}],
		[{"op":"pp_per_sec","amount":3}],
		[{"op":"dodge","amount":0.15},{"op":"status_duration_ratio","status":"poison","ratio":1.3}],
		[{"op":"ap_flat","amount":20}],
		[{"op":"pp_per_sec","amount":-3}],
		[{"op":"luck","amount":-30,"exempt_types":["GHOST"]}],
		[{"op":"atk_ratio","ratio":1.2}],
		[{"op":"lightning","damage":100,"initial_min_ms":4000,"initial_max_ms":8000,"interval_min_ms":2000,"interval_max_ms":6000,"immune_type":"ELECTRIC","immune_shield":30,"immune_speed":20},{"op":"status_duration_ratio","status":"paralysis","ratio":1.3}],
		[{"op":"speed_flat","amount":-10,"exempt_types":["ICE"]}],
		[]]
	for i in range(ORDER.size()):
		var id: String = ORDER[i]
		var w: Dictionary = WeatherData.entry(config,id)
		check(WeatherData.is_weather(config,id) and WeatherData.threshold(config,id)==8,"Weather and threshold "+id)
		check(WeatherData.name_of(config,id)==expected_names[i] and WeatherData.summary_of(config,id)==expected_summaries[i] and WeatherData.synergy_of(config,id)==expected_synergies[i] and WeatherData.description_of(config,id)==w.description,"Data text "+id)
		check(_same(WeatherData.effects(config,id),expected_effects[i]),"Effects "+id)
		check(is_equal_approx(WeatherData.tint(config,id).a,expected_tints[i]),"Tint clamp "+id)
		var path: String = WeatherData.icon_path(config,id)
		var tex: Texture2D = load(path) as Texture2D
		check(path=="res://assets/weather/%s.png" % id.to_lower() and tex!=null and tex.get_size()==Vector2(64,64),"Icon "+id)
	var pac: Dictionary = {
		"WINDY":{"speedBonus":10,"flyingSpeedBonus":20},
		"NIGHT":{"critChanceBonusPercent":10,"sleepDurationBonusPercent":30},
		"SANDSTORM":{"damagePerSecond":3,"confusionDurationBonusPercent":30},
		"ZENITH":{"healingBonusPercent":20,"sleepDurationReductionPercent":30},
		"RAIN":{"ppPerSecond":3,"damageReductionPercent":30},
		"SMOG":{"accuracyReductionPercent":15,"poisonDurationBonusPercent":30},
		"MISTY":{"specialDamageBonusPercent":20,"charmDurationBonusPercent":30},
		"DROUGHT":{"burnDamageBonusPercent":30,"freezeDurationReductionPercent":30,"ppPerSecond":3},
		"MURKY":{"luckReduction":30,"silenceDurationBonusPercent":30},
		"BLOODMOON":{"physicalDamageBonusPercent":20,"woundDurationBonusPercent":30},
		"STORM":{"lightningDamage":100,"paralysisDurationBonusPercent":30,"initialDelayMinMs":4000,"initialDelayMaxMs":8000,"intervalMinMs":2000,"intervalMaxMs":6000},
		"SNOW":{"speedReduction":10,"freezeDurationBonusPercent":30},"NEUTRAL":{}}
	for id in pac:
		check(_same(WeatherData.entry(config,id).pac_config,pac[id]),"PAC config "+id)
	var mutations: Array = [
		[["version"],2],[["order"],ORDER.slice(0,12)],[["weathers","RAIN","name"],""],
		[["weathers","RAIN","effects"],[{"op":"unknown"}]],[["weathers","RAIN","tint"],"#nope"],
		[["weathers","RAIN","badge_color"],"bad!"],[["weathers","RAIN","tint_alpha"],1.1],
		[["weathers","RAIN","particles","count"],301],[["weathers","RAIN","particles","count"],2.5],
		[["weathers","RAIN","particles","velocity"],[0]],[["weathers","RAIN","particles","shape"],"square"],
		[["weathers","RAIN","particles","alpha"],-1],[["weathers","RAIN","icon"],"rain.png"],
		[["weathers","RAIN","not_ported"],[3]],[["selection","mode"],"bad"],[["selection","random_pool"],["NEUTRAL"]],
		[["selection","thresholds","RAIN"],0],[["selection","modes"],["derived","invalid"]],
		[["rng","stage_stride"],0],[["rng","seed_offset"],1.1],[["overlay","flash_ms"],0],
		[["overlay","max_tint_alpha"],2],[["overlay","feather_px"],-1],[["synergy_weather","WATER"],"unknown"]]
	for m in mutations:
		var broken: Dictionary = config.duplicate(true)
		var keys: Array = m[0]
		var at: Variant = broken
		for i in range(keys.size()-1):
			at = at[keys[i]]
		at[keys.back()] = m[1]
		check(not WeatherData.validate(broken),"Rejected "+str(keys))
	for bad in [null,[],{},5,"x"]:
		check(not WeatherData.validate(bad),"Invalid root")
	var missing: Dictionary = config.duplicate(true)
	missing.weathers.erase("RAIN")
	check(not WeatherData.validate(missing),"Missing entry")
	check(WeatherData.load_config("res://nope.json").is_empty(),"Missing file")

func _derive() -> void:
	var rows: Array = [
		[["squirtle","magikarp","horsea","omanyte","azurill","squirtle","magikarp","horsea"],"RAIN",{"RAIN":8,"MISTY":1}],
		[["squirtle","magikarp","horsea","omanyte","azurill","squirtle","magikarp"],"NEUTRAL",{"RAIN":7,"MISTY":1}],
		[["bulbasaur","gastly","zubat","bulbasaur","gastly","zubat","bulbasaur","gastly"],"SMOG",{"WINDY":2,"ZENITH":3,"SMOG":8,"MURKY":3}],
		[["charmander","litwick","charmander","litwick","charmander","litwick","charmander","litwick","pikachu"],"DROUGHT",{"MISTY":1,"DROUGHT":8,"MURKY":4,"STORM":1}],
		[["squirtle","squirtle","squirtle","squirtle","charmander","charmander","charmander","charmander","litwick","litwick","litwick","litwick","horsea","horsea","horsea","horsea"],"NEUTRAL",{"RAIN":8,"DROUGHT":8,"MURKY":4}],
		[["eevee","eevee","eevee","eevee","eevee","eevee","eevee","eevee"],"NEUTRAL",{"NEUTRAL":8}],
		[["geodude","gible","geodude","gible","geodude","gible","geodude","gible"],"SANDSTORM",{"SANDSTORM":8}],
		[["egg","nest","caterpie","machop","abra","timburr"],"NEUTRAL",{}],
		[[],"NEUTRAL",{}],
		[["pikachu","pikachu","pikachu","pikachu","pikachu","pikachu","pikachu","pikachu"],"NEUTRAL",{"MISTY":8,"STORM":8}]]
	for i in range(rows.size()):
		var r: Array = rows[i]
		check(WeatherModel.derive(r[0],config,types)==r[1],"Derive golden "+str(i))
		check(WeatherModel.score_species(r[0],config,types)==r[2],"Score golden "+str(i))
	check(WeatherModel.score_species(["pikachu","pikachu","unknown","egg","nest"],config,types)=={"MISTY":2,"STORM":2},"Duplicate units and unknown")
	var lowered: Dictionary = config.duplicate(true)
	lowered.selection.thresholds.RAIN=7
	check(WeatherModel.derive(rows[1][0],lowered,types)=="RAIN","Threshold override")
	check(WeatherModel.best_of({"RAIN":2,"STORM":1,"MISTY":1},config)=={"weather":"RAIN","score":2,"tie":false},"Best of")
	check(WeatherModel.best_of({"STORM":8,"MISTY":8},config)=={"weather":"MISTY","score":8,"tie":true},"Tie in order")
	check(WeatherModel.best_of({},config)=={"weather":"","score":-1,"tie":false},"Empty best")

func _scenario() -> CombatModel:
	var c: CombatModel = CombatModel.new(1,true)
	c.star_stats = evolution.star_stats
	c.star_no_merge = evolution.no_merge
	c.star_max_stars = int(evolution.max_stars)
	c.use_synergies = true
	c.synergy_config = synergies
	c.synergy_context = {"ground_depth":0}
	var team: Array[UnitData] = []
	for row in [["zubat",1,1,1],["pikachu",3,1,2],["geodude",5,1,1],["gastly",2,2,1],["bulbasaur",4,2,1],["squirtle",6,2,1]]:
		var id: String = str(row[0])
		team.append(UnitData.new(id+"#1",id.capitalize(),"Common",int(row[3]),int(row[1]),int(row[2])))
	var enemies: Array = []
	for row in [["charmander",1,1,2],["litwick",3,1,1],["larvitar",5,1,1],["horsea",2,2,1],["abra",4,2,1],["machop",6,2,1]]:
		enemies.append({"species":row[0],"x":int(row[1]),"y":int(row[2]),"stars":int(row[3])})
	c.setup(team,enemies)
	return c

func _hp(c: CombatModel, side: int) -> int:
	var total: int = 0
	for e in c.entities:
		if e.team==side:
			total+=maxi(0,e.hp)
	return total

func _start_sums(c: CombatModel) -> Array:
	var speed: int = 0
	var atk: int = 0
	var ap: int = 0
	var dodge: float = 0
	var crit: float = 0
	var pp: int = 0
	var luck: int = 0
	for e in c.entities:
		speed+=e.speed
		atk+=e.atk
		ap+=e.ap
		dodge+=e.dodge
		crit+=e.crit_chance_bonus
		pp+=e.bonus_pp_per_sec
		luck+=e.luck_bonus
	return [speed,atk,ap,roundi(dodge*100),roundi(crit*100),pp,luck]

func _rng() -> void:
	var schedules: Array = [
		[7002, 1, 4421, [[4421, 4, 2, 3675], [8096, 0, 3, 4973], [13069, 3, 4, 5056], [18125, 0, 1, 4833], [22958, 0, 2, 5989]], 3834247622],
		[7002, 5, 6538, [[6538, 2, 0, 5925], [12463, 0, 1, 5310], [17773, 3, 3, 4231], [22004, 3, 2, 5876], [27880, 5, 0, 2091]], 1898175991],
		[7002, 10, 5095, [[5095, 6, 0, 3057], [8152, 5, 5, 4168], [12320, 6, 3, 3954], [16274, 3, 2, 5283], [21557, 3, 4, 5491]], 1504664175],
		[7002, 20, 4008, [[4008, 2, 3, 4085], [8093, 0, 4, 5136], [13229, 0, 5, 4265], [17494, 5, 1, 5343], [22837, 5, 1, 4766]], 2555945798],
		[7001, 1, 7941, [[7941, 2, 1, 2301], [10242, 7, 3, 2803], [13045, 5, 5, 5998], [19043, 4, 0, 5353], [24396, 0, 4, 3408]], 869476991],
		[7001, 5, 5486, [[5486, 4, 3, 5006], [10492, 0, 2, 3890], [14382, 7, 4, 2599], [16981, 0, 0, 2479], [19460, 1, 4, 2489]], 188574489],
		[7001, 10, 6361, [[6361, 1, 1, 5331], [11692, 1, 0, 4079], [15771, 5, 0, 3767], [19538, 5, 0, 3677], [23215, 1, 3, 3367]], 2675693452],
		[7001, 20, 7715, [[7715, 4, 0, 2770], [10485, 4, 1, 3262], [13747, 2, 4, 5796], [19543, 3, 0, 2860], [22403, 4, 2, 4967]], 3892700530],
		[1, 1, 4173, [[4173, 5, 3, 4919], [9092, 1, 3, 2979], [12071, 6, 5, 4056], [16127, 3, 0, 4259], [20386, 5, 0, 5173]], 2525863836],
		[1, 5, 4783, [[4783, 3, 5, 3161], [7944, 6, 0, 2231], [10175, 6, 2, 5889], [16064, 3, 2, 5271], [21335, 7, 1, 4662]], 3157057103],
		[1, 10, 4929, [[4929, 0, 1, 5379], [10308, 6, 1, 2380], [12688, 3, 4, 5971], [18659, 2, 5, 4168], [22827, 6, 4, 3992]], 3548384087],
		[1, 20, 4471, [[4471, 7, 0, 3070], [7541, 1, 3, 2264], [9805, 4, 0, 4341], [14146, 1, 4, 3349], [17495, 4, 3, 3443]], 2990105029],
	]
	for row in schedules:
		var model: WeatherModel = WeatherModel.new(int(row[0]),config,types)
		var c: CombatModel = _scenario()
		model.begin_fight(int(row[1]),c,"STORM")
		check(model.next_strike_ms==int(row[2]),"Storm first delay "+str(row.slice(0,2)))
		model.reseed(int(row[1]))
		var t: int = model.rng.randi_range(4000,8000)
		check(t==int(row[2]),"Reseed first delay")
		for strike in row[3]:
			var interval: int = model.rng.randi_range(2000,6000)
			var x: int = model.rng.randi_range(0,7)
			var y: int = model.rng.randi_range(0,5)
			check([t,x,y,interval]==strike,"Storm schedule "+str(strike))
			t+=interval
		check(model.rng.randi()==int(row[4]),"Storm next RNG")
		var rain: WeatherModel = WeatherModel.new(int(row[0]),config,types)
		rain.reseed(int(row[1]))
		var before: int = rain.rng.state
		rain.begin_fight(int(row[1]),_scenario(),"RAIN")
		check(rain.rng.state==before,"No RNG for forced non-storm")
		rain.reseed(int(row[1]))
		rain.rng.randi_range(4000,8000)
		var after: int = rain.rng.state
		rain.begin_fight(int(row[1]),_scenario(),"STORM")
		check(rain.rng.state==after,"Exactly one draw for Storm")
	var random_config: Dictionary = config.duplicate(true)
	random_config.selection.mode="random"
	var random_rows: Array = [
		[7002, ["SANDSTORM", "STORM", "SANDSTORM", "ZENITH", "MURKY", "SNOW", "NIGHT", "SNOW", "DROUGHT", "WINDY", "SNOW", "DROUGHT"]],
		[1, ["MISTY", "MISTY", "BLOODMOON", "SNOW", "MISTY", "SNOW", "WINDY", "WINDY", "BLOODMOON", "MURKY", "MISTY", "MURKY"]],
		[42, ["MURKY", "RAIN", "MISTY", "NIGHT", "SNOW", "BLOODMOON", "STORM", "WINDY", "DROUGHT", "SMOG", "NIGHT", "WINDY"]],
	]
	for row in random_rows:
		var w: WeatherModel = WeatherModel.new(int(row[0]),random_config,types)
		for i in range(12):
			w.reseed(i+1)
			check(w.choose([])==row[1][i] and w.mode_used=="random","Random golden %d/%d" % [int(row[0]),i+1])
	var w: WeatherModel = WeatherModel.new(7002,random_config,types)
	w.reseed(3)
	check(w.choose([])=="SANDSTORM" and w.rng.randi()==2177834573,"Random next")
	var frequencies: Dictionary = {}
	for id in ORDER.slice(0,12):
		frequencies[id]=0
	for seed in range(1,1001):
		var trial: WeatherModel = WeatherModel.new(seed,random_config,types)
		trial.reseed(5)
		var id: String = trial.choose([])
		frequencies[id]=int(frequencies[id])+1
	check(frequencies=={"WINDY":93,"NIGHT":66,"SANDSTORM":87,"ZENITH":81,"RAIN":80,"SMOG":91,"MISTY":79,"DROUGHT":85,"MURKY":82,"BLOODMOON":78,"STORM":91,"SNOW":87},"Frequency golden")
	# Draw weather first, then the initial strike delay.
	var storm: WeatherModel = WeatherModel.new(7002,random_config,types)
	storm.reseed(2)
	var id: String = storm.choose([])
	var first: int = storm.rng.randi_range(4000,8000)
	var after: int = storm.rng.state
	check(id=="STORM" and storm.begin_fight(2,_scenario())=="STORM" and storm.next_strike_ms==first and storm.rng.state==after,"Random Storm draw order")

func _fights() -> void:
	var golden: Array = [
		["WINDY", [756, 73, 0, 0, 0, 0, 0], "WIN", 15140, 144, 0, 0, 0, 0, 0, -1],
		["NIGHT", [626, 73, 0, 0, 120, 0, 0], "WIN", 13380, 246, 0, 0, 0, 0, 0, -1],
		["SANDSTORM", [626, 73, 0, 0, 0, 0, 0], "WIN", 10800, 183, 0, 94, 94, 0, 0, -1],
		["ZENITH", [626, 73, 0, 0, 0, 0, 0], "WIN", 13380, 259, 0, 0, 0, 0, 0, -1],
		["RAIN", [626, 73, 0, 0, 0, 36, 0], "WIN", 13900, 216, 0, 0, 0, 0, 0, -1],
		["SMOG", [626, 73, 0, 180, 0, 0, 0], "WIN", 14820, 142, 0, 0, 0, 0, 0, -1],
		["MISTY", [626, 73, 240, 0, 0, 0, 0], "WIN", 14140, 246, 0, 0, 0, 0, 0, -1],
		["DROUGHT", [626, 73, 0, 0, 0, -36, 0], "WIN", 12140, 244, 0, 0, 0, 0, 0, -1],
		["MURKY", [626, 73, 0, 0, 0, 0, -300], "WIN", 13380, 253, 0, 0, 0, 0, 0, -1],
		["BLOODMOON", [626, 88, 0, 0, 0, 0, 0], "WIN", 11200, 236, 0, 0, 0, 0, 0, -1],
		["STORM", [626, 73, 0, 0, 0, 0, 0], "WIN", 10200, 283, 0, 2, 0, 2, 0, 12328],
		["SNOW", [506, 73, 0, 0, 0, 0, 0], "WIN", 17740, 115, 0, 0, 0, 0, 0, -1],
		["NEUTRAL", [626, 73, 0, 0, 0, 0, 0], "WIN", 13380, 253, 0, 0, 0, 0, 0, -1],
	]
	var plain: CombatModel = _scenario()
	check(plain.entities.size()==12 and _start_sums(plain)==[626,73,0,0,0,0,0],"Reference scenario")
	var baseline_stats: Dictionary = CombatData.load_stats()
	var unchanged: CombatModel = _scenario()
	plain.run_until_finished()
	check(plain.finished and plain.result=="WIN" and plain.time_ms==13380 and _hp(plain,0)==253 and _hp(plain,1)==0,"No-weather fight golden")
	for row in golden:
		var id: String = str(row[0])
		var c: CombatModel = _scenario()
		var w: WeatherModel = WeatherModel.new(7002,config,types)
		check(w.begin_fight(10,c,id)==id and w.mode_used=="forced" and w.active,"Begin "+id)
		check(_start_sums(c)==row[1],"Start sums "+id)
		for i in range(c.entities.size()):
			var e: CombatEntity = c.entities[i]
			var base: CombatEntity = unchanged.entities[i]
			var t: Array = types.get(e.species,[])
			var speed: int = base.speed+(20 if "FLYING" in t else 10) if id=="WINDY" else (maxi(0,base.speed-10) if id=="SNOW" and not "ICE" in t else base.speed)
			var atk: int = roundi(base.atk*1.2) if id=="BLOODMOON" else base.atk
			var ap: int = base.ap+20 if id=="MISTY" else base.ap
			var dodge: float = base.dodge+(0.15 if id=="SMOG" else 0.0)
			var crit: float = base.crit_chance_bonus+(0.1 if id=="NIGHT" else 0.0)
			var pp: int = base.bonus_pp_per_sec+(3 if id=="RAIN" else (-3 if id=="DROUGHT" else 0))
			var luck: int = base.luck_bonus+(-30 if id=="MURKY" and not "GHOST" in t else 0)
			check(e.speed==speed and e.atk==atk and e.ap==ap and is_equal_approx(e.dodge,dodge) and is_equal_approx(e.crit_chance_bonus,crit) and e.bonus_pp_per_sec==pp and e.luck_bonus==luck,"Per entity "+id+" "+e.id)
			var expected_ability: Dictionary = base.ability.duplicate(true)
			if id=="ZENITH" and expected_ability.has("heal_ratio"):
				expected_ability.heal_ratio=float(expected_ability.heal_ratio)*1.2
			if id=="STORM" and expected_ability.get("status","")=="paralysis":
				expected_ability.status_ms=roundi(int(expected_ability.status_ms)*1.3)
			check(e.ability==expected_ability,"Ability "+id+" "+e.id)
			var expected_poison: Dictionary = base.on_hit_poison.duplicate(true)
			if id=="SMOG" and not expected_poison.is_empty():
				expected_poison.duration_ms=roundi(int(expected_poison.duration_ms)*1.3)
			check(e.on_hit_poison==expected_poison,"Poison "+id+" "+e.id)
		while not c.finished:
			w.step(c,20)
		var sand: int = 0
		var supercharged: int = 0
		for event in w.events:
			if event.kind=="sandstorm":
				sand+=1
			if bool(event.get("supercharged",false)):
				supercharged+=1
		check(c.result==row[2] and c.time_ms==int(row[3]) and _hp(c,0)==int(row[4]) and _hp(c,1)==int(row[5]),"Fight golden "+id)
		check(w.events.size()==int(row[6]) and sand==int(row[7]) and w.strikes==int(row[8]) and supercharged==int(row[9]) and w.next_strike_ms==int(row[10]),"Weather event golden "+id)
		if id=="STORM":
			var bolts: Array[Dictionary] = w.lightning_events()
			check(bolts==[{"t":5100,"kind":"lightning","x":6,"y":0,"dst":"","amount":0,"supercharged":false},{"t":8160,"kind":"lightning","x":5,"y":5,"dst":"enemy_4","amount":71,"supercharged":false}],"Storm exact events")
		if id=="NEUTRAL" or id=="MURKY":
			check(c.events==plain.events and c.rng.state==plain.rng.state,"Weatherless event equivalence "+id)
		w.end_fight()
		check(not w.active and w.next_strike_ms==-1 and w.next_sand_ms==-1 and w.summary().weather==id,"End keeps summary "+id)
	check(CombatData.load_stats()==baseline_stats and _start_sums(unchanged)==[626,73,0,0,0,0,0],"Data and other scenario unchanged")
	for chunk in [7,333,1000]:
		var c: CombatModel = _scenario()
		var w: WeatherModel = WeatherModel.new(7002,config,types)
		w.begin_fight(10,c,"STORM")
		while not c.finished:
			w.step(c,chunk)
		check(c.result=="WIN" and c.time_ms==10200 and _hp(c,0)==283 and w.strikes==2,"Chunk golden "+str(chunk))
		var before: int = w.events.size()
		w.step(c,6000)
		check(w.events.size()==before,"Finished step ignored")

func _environment() -> void:
	var c: CombatModel = _scenario()
	var w: WeatherModel = WeatherModel.new(7002,config,types)
	w.begin_fight(10,c,"SANDSTORM")
	var target: CombatEntity = c.entities[0]
	target.shield=5
	target.pp=12
	var hp: int = target.hp
	var pp: int = target.pp
	var damage: int = maxi(1,roundi(60.0/(20+target.spe_def)))
	check(w.sandstorm_pulse(c)==11,"Sand hits all non-Ground entities")
	check(target.shield==5-damage and target.hp==hp and target.pp==pp,"Sand shield first, no PP")
	for event in w.events:
		check(event.dst!="geodude#1" and event.t==0,"Sand excludes Ground")
	var ground: CombatEntity = c.entities[2]
	check(ground.hp==ground.max_hp,"Ground HP unchanged")
	target.shield=0
	target.hp=1
	var before_pp: int = target.pp
	check(w.sandstorm_pulse(c)==11 and target.hp==0 and target.pp==before_pp,"Sand can kill, PP unchanged")
	var death: bool = false
	for ev in c.events:
		if ev.type=="death" and ev.dst==target.id:
			death=ev.src=="weather" and ev.t==0 and ev.amount==0
	check(death,"Weather death event")
	check(WeatherModel.environment_damage(c,target,100)==0 and WeatherModel.environment_damage(c,ground,0)==0 and WeatherModel.environment_damage(c,ground,-1)==0,"Environment rejects dead and nonpositive powers")
	c=_scenario()
	w.begin_fight(10,c,"SANDSTORM")
	w.step(c,0)
	w.step(c,-100)
	check(c.time_ms==0 and w.events.is_empty(),"Nonpositive step ignored")
	w.step(c,2000)
	var pulse_times: Array[int] = []
	var exact: bool = true
	for ev in w.events:
		var t: int = int(ev.t)
		if t not in pulse_times:
			pulse_times.append(t)
		var entity: CombatEntity
		for e in c.entities:
			if e.id==ev.dst:
				entity=e
				break
		exact=exact and entity!=null and ev.dst!="geodude#1" and int(ev.amount)<=maxi(1,roundi(60.0/maxf(1,20+entity.spe_def)))
	check(pulse_times==[20,1000,2000] and exact,"Timed sand pulses and damage")
	c=_scenario()
	w.begin_fight(10,c,"STORM")
	var electric: CombatEntity = c.entities[1]
	var speed: int = electric.speed
	var shield: int = electric.shield
	hp=electric.hp
	pp=electric.pp
	var rng_state: int = w.rng.state
	var ev: Dictionary = w.strike(c,electric.x,electric.y)
	check(ev.supercharged and ev.dst==electric.id and ev.amount==0 and electric.speed==speed+20 and electric.shield==shield+30 and electric.hp==hp and electric.pp==pp,"Electric Supercharge")
	var squirtle: CombatEntity = c.entities[5]
	squirtle.shield=0
	hp=squirtle.hp
	pp=squirtle.pp
	ev=w.strike(c,squirtle.x,squirtle.y)
	damage=mini(hp,maxi(1,roundi(2000.0/(20+squirtle.spe_def))))
	check(not ev.supercharged and ev.dst==squirtle.id and ev.amount==damage and squirtle.hp==hp-damage and squirtle.pp==pp,"Non-Electric damage")
	ev=w.strike(c,0,0)
	check(ev.dst=="" and ev.amount==0 and not ev.supercharged and w.strikes==3 and w.lightning_events().size()==3 and w.rng.state==rng_state,"Empty cell, no RNG")
	c.finished=true
	check(w.strike(c,0,0).is_empty() and w.strikes==3,"Finished strike ignored")
	# Explicitly test healing fields not present in the standard scenario.
	c=_scenario()
	target=c.entities[0]
	target.interval_heal=11
	target.lifesteal=0.25
	target.ability={"type":"heal","power":21,"heal_ratio":0.5}
	w.begin_fight(1,c,"ZENITH")
	check(target.interval_heal==13 and is_equal_approx(target.lifesteal,0.3) and int(target.ability.power)==25 and is_equal_approx(float(target.ability.heal_ratio),0.6),"All healing fields")
	c=_scenario()
	target=c.entities[0]
	target.speed=5
	target.types=["ICE"] # The canonical species map, not this combat field, controls immunity.
	w.begin_fight(1,c,"SNOW")
	check(target.speed==0,"Speed clamp and canonical type map")
	var icy: Dictionary = types.duplicate(true)
	icy.zubat=["ICE"]
	w=WeatherModel.new(1,config,icy)
	c=_scenario()
	speed=c.entities[0].speed
	w.begin_fight(1,c,"SNOW")
	check(c.entities[0].speed==speed,"Ice exempt")
	var burn_config: Dictionary = config.duplicate(true)
	burn_config.weathers.SMOG.effects.append({"op":"status_duration_ratio","status":"burn","ratio":1.3})
	w=WeatherModel.new(1,burn_config,types)
	c=_scenario()
	c.entities[0].on_hit_burn={"duration_ms":4000}
	w.begin_fight(1,c,"SMOG")
	check(int(c.entities[0].on_hit_burn.duration_ms)==5200,"Parameterised burn duration")

func _layout() -> void:
	check(WeatherLayout.OVERLAY==Rect2(624,136,768,576) and WeatherLayout.BADGE==Rect2(1384,8,260,72),"Global layout")
	check(WeatherLayout.FEATHER==10 and int(config.overlay.feather_px)==WeatherLayout.FEATHER,"Feather")
	check(WeatherLayout.BADGE_ICON_FRAME==Rect2(8,8,56,56) and WeatherLayout.BADGE_ICON==Rect2(12,12,48,48),"Icon frame")
	check(WeatherLayout.BADGE_NAME==Rect2(72,6,180,30) and WeatherLayout.BADGE_SUMMARY==Rect2(72,38,180,26),"Text rects")
	check(WeatherLayout.NAME_FONT==24 and WeatherLayout.SUMMARY_FONT==16 and WeatherLayout.BOLT_WIDTH==4.0 and WeatherLayout.FLASH_RADIUS==30.0 and WeatherLayout.BOLT_COLOR==Color("#fff8c0"),"Font and lightning constants")
	check(HudLayout.VIEWPORT.encloses(WeatherLayout.BADGE) and HudLayout.VIEWPORT.encloses(WeatherLayout.OVERLAY),"Viewport enclosure")
	check(WeatherLayout.to_global(WeatherLayout.BADGE_ICON,WeatherLayout.BADGE)==Rect2(1396,20,48,48),"Global helper")
	var local: Rect2 = Rect2(Vector2.ZERO,WeatherLayout.BADGE.size)
	var children: Array[Rect2] = [WeatherLayout.BADGE_ICON_FRAME,WeatherLayout.BADGE_NAME,WeatherLayout.BADGE_SUMMARY]
	for i in range(children.size()):
		check(local.encloses(children[i]),"Badge child enclosed")
		for j in range(i):
			check(not children[i].intersects(children[j]),"Badge child disjoint")
	check(WeatherLayout.BADGE_ICON_FRAME.encloses(WeatherLayout.BADGE_ICON),"Icon within frame")
	var pinned: Array[Rect2] = [HudLayout.LEFT_RAIL,HudLayout.LOGO,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,HudLayout.ATLAS,TimerLayout.TIMELINE,TimerLayout.global(TimerLayout.READY),Rect2(620,857,120,24),AdditionalPicksLayout.PANEL,AdditionalPicksLayout.TOAST,AdditionalPicksLayout.BADGE,PveLayout.PANEL,PveLayout.TOAST,CarouselLayout.PANEL,GameOverView.PANEL,Rect2(1460,349,280,88),Rect2(1520,447,160,52)]
	for i in range(8):
		pinned.append(HudLayout.rail_button(i))
		pinned.append(HudLayout.player_cell(i))
		pinned.append(HudLayout.hp_pill(i))
		pinned.append(Rect2(634.5+96*i,770.5,75,75))
	for i in range(6):
		pinned.append(HudLayout.card(i))
		pinned.append(TimerLayout.global(TimerLayout.badge(i)))
	for i in range(7):
		pinned.append(HudLayout.synergy_row(i))
	for y in range(1,4):
		pinned.append(Rect2(634.5,808-96*(y+1)+48-37.5,96*7+75,75))
	for y in range(6):
		pinned.append(Rect2(634.5,664-96*y-37.5,96*7+75,75))
		for x in range(8):
			var center: Vector2 = WeatherLayout.cell_center(x,y)
			check(center==CombatView.screen_pos(Vector2(x,y))-WeatherLayout.OVERLAY.position and Rect2(Vector2.ZERO,WeatherLayout.OVERLAY.size).encloses(Rect2(center-Vector2(37.5,37.5),Vector2(75,75))),"Combat cell "+str(Vector2i(x,y)))
	for r in pinned:
		check(not WeatherLayout.BADGE.intersects(r),"Badge disjoint "+str(r))
	check(not WeatherLayout.OVERLAY.intersects(HudLayout.ATLAS) and not WeatherLayout.OVERLAY.intersects(HudLayout.ITEM_DOCK) and not WeatherLayout.OVERLAY.intersects(TimerLayout.TIMELINE) and not WeatherLayout.OVERLAY.intersects(AdditionalPicksLayout.BADGE),"Overlay avoids live HUD")

func _views() -> void:
	var overlay: WeatherOverlay = WeatherOverlay.new()
	var badge: WeatherBadge = WeatherBadge.new()
	root.add_child(overlay)
	root.add_child(badge)
	await process_frame
	check(not overlay.visible and not badge.visible and overlay.mouse_filter==Control.MOUSE_FILTER_IGNORE and badge.mouse_filter==Control.MOUSE_FILTER_PASS,"Views start hidden and transparent")
	for id in ORDER:
		overlay.begin(id,config)
		var p: Dictionary = WeatherData.particles(config,id)
		check(overlay.visible==(id!="NEUTRAL") and overlay.weather_id==id and overlay.get_rect()==WeatherLayout.OVERLAY,"Overlay visibility "+id)
		check(overlay.tint_color==WeatherData.tint(config,id) and overlay.particles.size()==int(p.count) and overlay.particle_factors.size()==int(p.count),"Overlay tint and count")
		var inside: bool = true
		for j in range(overlay.particles.size()):
			var pos: Vector2 = overlay.particles[j]
			inside=inside and pos.x>=0 and pos.x<overlay.size.x and pos.y>=0 and pos.y<overlay.size.y and overlay.particle_factors[j]>=0.8 and overlay.particle_factors[j]<=1.200001
		check(inside,"Particles in bounds and factors "+id)
		var previous: Array[Vector2] = overlay.particles.duplicate()
		var factors: Array[float] = overlay.particle_factors.duplicate()
		overlay.begin(id,config)
		check(overlay.particles==previous and overlay.particle_factors==factors,"Repeatable particles "+id)
		badge.show_weather(id,{"mode":"forced"},config)
		check(badge.visible and badge.weather_id==id and badge.get_rect()==WeatherLayout.BADGE and badge.icon.texture!=null,"Badge "+id)
		check(badge.name_label.text==WeatherData.name_of(config,id) and badge.summary_label.text==WeatherData.summary_of(config,id),"Badge labels "+id)
		var style: StyleBoxFlat = badge.icon_frame.get_theme_stylebox("panel") as StyleBoxFlat
		check(style.bg_color==WeatherData.badge_color(config,id),"Badge colour "+id)
		check(badge.name_label.get_theme_font_size("font_size")==24 and badge.summary_label.get_theme_font_size("font_size")>=11,"Font fit "+id)
		check(badge.tooltip_text==WeatherBadge.tooltip_for(id,{"mode":"forced"},config),"Badge tooltip")
	overlay.begin("RAIN",config)
	var start: Array[Vector2] = overlay.particles.duplicate()
	for dt in [0.0,-1.0,NAN,INF]:
		overlay.advance(dt)
		check(overlay.particles==start,"Invalid advance ignored")
	overlay.advance(0.5)
	var matches: bool = true
	for i in range(start.size()):
		var expected: Vector2 = start[i]+Vector2(-40,900)*overlay.particle_factors[i]*0.5
		expected=Vector2(fposmod(expected.x,overlay.size.x),fposmod(expected.y,overlay.size.y))
		matches=matches and overlay.particles[i].is_equal_approx(expected)
	check(matches and start!=overlay.particles,"Particle movement and wrap")
	var c: CombatModel = _scenario()
	var model: WeatherModel = WeatherModel.new(1,config,types)
	model.begin_fight(1,c,"STORM")
	c.time_ms=4000
	var ev: Dictionary = model.strike(c,0,0)
	overlay.begin("STORM",config)
	overlay.render(model,3999)
	check(overlay.flashes.is_empty(),"Future flash hidden")
	overlay.render(model,4000)
	check(overlay.flashes==[ev] and is_equal_approx(overlay.flash_alpha(ev),1),"Initial flash")
	overlay.render(model,4150)
	check(overlay.flashes.size()==1 and is_equal_approx(overlay.flash_alpha(ev),0.5),"Half flash")
	overlay.render(model,4300)
	check(overlay.flashes.size()==1 and is_equal_approx(overlay.flash_alpha(ev),0),"Flash inclusive end")
	overlay.render(model,4301)
	check(overlay.flashes.is_empty(),"Expired flash")
	overlay.render(null,4000)
	check(overlay.flashes.is_empty(),"Null model clears flashes")
	for y in range(6):
		for x in range(8):
			var points: PackedVector2Array = overlay.bolt_points({"x":x,"y":y})
			var inside: bool = true
			for p in points:
				inside=inside and Rect2(Vector2.ZERO,overlay.size).has_point(p)
			check(points.size()==5 and points[0].y==0 and points[4]==WeatherLayout.cell_center(x,y) and inside,"Bolt points "+str(Vector2i(x,y)))
	overlay.end()
	check(not overlay.visible and overlay.weather_id=="" and overlay.particles.is_empty() and overlay.flashes.is_empty(),"Overlay end")
	var rain_prefix: String = "Rain · +3 PP per second\nEvery unit gains 3 extra PP every second.\n"
	var rain_suffix: String = "\nNot in this version: burn and poison damage -30% (status tick formula lives in pinned combat_model.gd)"
	check(WeatherBadge.tooltip_for("RAIN",{"mode":"forced"},config)==rain_prefix+"Why: forced"+rain_suffix,"Forced tooltip")
	check(WeatherBadge.tooltip_for("RAIN",{"mode":"derived","scores":{"RAIN":8}},config)==rain_prefix+"Why: 8 Water units on the board (needs 8)"+rain_suffix,"Derived tooltip")
	check(WeatherBadge.tooltip_for("RAIN",{"mode":"random"},config)==rain_prefix+"Why: random weather"+rain_suffix,"Random tooltip")
	var neutral_prefix: String = "Neutral · No weather\n"+WeatherData.description_of(config,"NEUTRAL")+"\n"
	var notes: Array[String] = WeatherData.not_ported(config,"NEUTRAL")
	var neutral_suffix: String = "" if notes.is_empty() else "\nNot in this version: "+"; ".join(notes)
	check(WeatherBadge.tooltip_for("NEUTRAL",{"mode":"off"},config)==neutral_prefix+"Why: weather is off"+neutral_suffix,"Off tooltip")
	check(WeatherBadge.tooltip_for("NEUTRAL",{"mode":"derived","best":"RAIN","best_score":2,"tie":false},config)==neutral_prefix+"Why: strongest is Rain with 2/8"+neutral_suffix,"Below threshold tooltip")
	check(WeatherBadge.tooltip_for("NEUTRAL",{"mode":"derived","best":"RAIN","best_score":8,"tie":true},config)==neutral_prefix+"Why: tie for the strongest weather (8 each)"+neutral_suffix,"Tie tooltip")
	check(WeatherBadge.tooltip_for("NEUTRAL",{"mode":"derived","best":"","best_score":-1},config)==neutral_prefix+"Why: no weather types on the board"+neutral_suffix,"Empty tooltip")
	badge.clear()
	check(not badge.visible and badge.weather_id=="","Badge clear")
	badge.free()
	overlay.free()

func _main(mode: int = WeatherModel.MODE_ON, forced: String = "", select: String = "derived", timers: bool = false, all_features: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.weather_mode=mode
	main.weather_force=forced
	main.area_selection_enabled=false
	main.carousel_mode=CarouselModel.MODE_ON if all_features else CarouselModel.MODE_OFF
	main.pve_mode=PveModel.MODE_ON if all_features else PveModel.MODE_OFF
	main.additional_picks_mode=AdditionalPicksModel.MODE_ON if all_features else AdditionalPicksModel.MODE_OFF
	main.phase_timers_mode=StageTimerModel.MODE_ON if timers else StageTimerModel.MODE_OFF
	if select!="derived":
		var copy: Dictionary = config.duplicate(true)
		copy.selection.mode=select
		main.weather_config=copy
	root.add_child(main)
	main.set_process(false)
	return main

func _place(main) -> void:
	main.board.model.level=6
	var bench: Array[String] = []
	for u in main.board.model.units.values():
		if u.position_y==0 and u.can_be_placed:
			bench.append(u.id)
	bench.sort()
	check(bench.slice(0,4)==["bulbasaur","charmander","nest","pikachu"],"Golden bench order")
	var cells: Array[Vector2i] = [Vector2i(1,1),Vector2i(2,1),Vector2i(5,1),Vector2i(6,1)]
	for i in range(4):
		check(main.board.place_unit(bench[i],cells[i].x,cells[i].y),"Place "+bench[i])

func _scan(node: Node, rects: Dictionary) -> void:
	if node.name in ["WeatherBadge","WeatherOverlay"]:
		return
	if node is Control and (node as Control).is_visible_in_tree():
		var r: Rect2 = (node as Control).get_global_rect()
		if r.has_area() and r.size.x<1800 and r.size.y<1000:
			rects[str(node.get_path())]=r
	for child in node.get_children():
		_scan(child,rects)

func _hud_rects(node: Node, rects: Array[Rect2]) -> void:
	if node is Control:
		rects.append((node as Control).get_rect())
	for child in node.get_children():
		_hud_rects(child,rects)

# Numeric-tolerant deep compare: JSON numbers load as floats, literals in the test are ints.
func _same(a: Variant, b: Variant) -> bool:
	if (a is int or a is float) and (b is int or b is float):
		return is_equal_approx(float(a), float(b))
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size():
			return false
		for k in a:
			if not b.has(k) or not _same(a[k], b[k]):
				return false
		return true
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not _same(a[i], b[i]):
				return false
		return true
	return a == b

func _drive(main,chunk: int = 20) -> void:
	while main.combat!=null and not main.combat.finished:
		main.advance_fight(chunk)

func _main_checks() -> void:
	var off_rng: Array = []
	var old_rects: Array[Rect2] = []
	for mode in [WeatherModel.MODE_AUTO,WeatherModel.MODE_OFF]:
		var main = _main(mode)
		await process_frame
		check(main.weather==null and main.get_node_or_null("WeatherOverlay")==null and main.get_node_or_null("WeatherBadge")==null and main.current_weather()=="","Gate off")
		_place(main)
		old_rects.clear()
		_hud_rects(main.hud,old_rects)
		main.start_fight()
		_drive(main)
		check(main.combat.result=="WIN" and main.combat.time_ms==5340 and _hp(main.combat,0)==298 and _hp(main.combat,1)==0,"Legacy golden")
		main.end_fight()
		off_rng=[main.lobby.rng.state,main.item_rng.state,main.emera_rng.state]
		main.free()
	var rows: Array = [
		["","derived","NEUTRAL","derived",5340,298,0,0],
		["NEUTRAL","derived","NEUTRAL","forced",5340,298,0,0],
		["STORM","derived","STORM","forced",5340,298,1,1],
		["RAIN","derived","RAIN","forced",5340,298,0,0],
		["SANDSTORM","derived","SANDSTORM","forced",3700,259,0,24],
		["SMOG","derived","SMOG","forced",7000,295,0,0],
		["WINDY","derived","WINDY","forced",4940,298,0,0],
		["","random","SANDSTORM","random",3700,259,0,24],
		["","off","NEUTRAL","off",5340,298,0,0],
		["unknown","derived","NEUTRAL","derived",5340,298,0,0]]
	for row in rows:
		var main = _main(WeatherModel.MODE_ON,str(row[0]),str(row[1]))
		await process_frame
		check(main.weather!=null and main.weather.base_seed==7002 and main.weather_overlay.name=="WeatherOverlay" and main.weather_badge.name=="WeatherBadge","Feature initialized")
		check(main.weather_overlay.z_index==3 and main.weather_badge.z_index==4 and main.weather_overlay.mouse_filter==Control.MOUSE_FILTER_IGNORE and main.weather_badge.mouse_filter==Control.MOUSE_FILTER_PASS,"View layer and filters")
		check(not main.weather_overlay.visible and not main.weather_badge.visible and main.current_weather()=="","PICK hidden")
		_place(main)
		var rects: Array[Rect2] = []
		_hud_rects(main.hud,rects)
		check(rects==old_rects,"HUD unchanged")
		main.start_fight()
		var id: String = str(row[2])
		check(main.current_weather()==id and main.weather.mode_used==row[3] and main.weather.active,"Main weather "+str(row[0])+"/"+str(row[1]))
		check(main.weather_overlay.visible==(id!="NEUTRAL") and main.weather_badge.visible and main.weather_badge.name_label.text==WeatherData.name_of(config,id) and main.weather_badge.summary_label.text==WeatherData.summary_of(config,id),"Fight views")
		var summary: Dictionary = main.last_weather_summary
		check(summary.size()==12 and summary.stage==1 and summary.seed==7103 and summary.best=="RAIN" and summary.best_score==2 and not summary.tie and summary.threshold==8,"Main summary")
		check(summary.scores=={"STORM":1,"MISTY":1,"ZENITH":1,"SMOG":1,"DROUGHT":1,"RAIN":2},"Both boards scored")
		_drive(main)
		check(main.combat.result=="WIN" and main.combat.time_ms==int(row[4]) and _hp(main.combat,0)==int(row[5]) and _hp(main.combat,1)==0,"Main fight golden "+id)
		check(main.weather.strikes==int(row[6]) and main.weather.events.size()==int(row[7]),"Main weather events "+id)
		if id=="STORM":
			check(main.weather.lightning_events()==[{"t":4440,"kind":"lightning","x":4,"y":2,"dst":"pikachu","amount":0,"supercharged":true}],"Main strike golden")
		check(main.weather_badge.visible and main.weather_overlay.visible==(id!="NEUTRAL"),"Result retains weather")
		main.end_fight()
		check(not main.weather.active and main.current_weather()=="" and not main.weather_overlay.visible and not main.weather_badge.visible,"Return hides weather")
		check(main.last_weather_summary.strikes==int(row[6]) and main.last_weather_summary.events==int(row[7]),"Last summary retains event counts")
		if str(row[0])=="" and str(row[1])=="derived":
			check([main.lobby.rng.state,main.item_rng.state,main.emera_rng.state]==off_rng,"Independent lobby/item/Emera streams")
			main.start_fight()
			check(main.last_weather_summary.seed==7204 and main.last_weather_summary.stage==2,"Next fight reseeds")
			main.end_fight()
		main.free()
	var main = _main(WeatherModel.MODE_ON,"STORM")
	await process_frame
	_place(main)
	main.start_fight()
	_drive(main,7)
	check(main.combat.result=="WIN" and main.combat.time_ms==5340 and _hp(main.combat,0)==298 and main.weather.strikes==1,"Main irregular chunk")
	main.free()
	main=_main(WeatherModel.MODE_ON,"RAIN","derived",true)
	await process_frame
	main.stage_timer.config["post_fight_return_seconds"]=3
	_place(main)
	main.advance_phase_timer(main.stage_timer.remaining+1)
	check(main.combat!=null and main.current_weather()=="RAIN" and main.stage_timer.phase==StageTimerModel.PHASE_FIGHT,"Timer starts weather fight")
	_drive(main)
	check(main.stage_timer.phase==StageTimerModel.PHASE_POST_FIGHT and main.weather_badge.visible,"Result timer")
	if main.stage_timer.remaining > 0:
		main.advance_phase_timer(main.stage_timer.remaining+1)
	else:
		main.end_fight()
	check(main.combat==null and main.current_weather()=="" and not main.weather_badge.visible,"Return to PICK")
	main.free()
	main=_main(WeatherModel.MODE_ON,"STORM","derived",true,true)
	await process_frame
	main.board.place_unit("pikachu",3,3)
	main.board.place_unit("bulbasaur",4,3)
	var visible_rects: Dictionary = {}
	_scan(main,visible_rects)
	for key in visible_rects:
		check(not WeatherLayout.BADGE.intersects(visible_rects[key]),"PICK badge free "+key)
	main.start_fight()
	check(main.weather_overlay.visible and not main.additional_picks_panel.visible and not main.pve_panel.visible and not main.carousel_view.visible,"Other panels hidden")
	await process_frame
	visible_rects.clear()
	_scan(main,visible_rects)
	for key in visible_rects:
		var r: Rect2 = visible_rects[key]
		check(not WeatherLayout.BADGE.intersects(r) and not WeatherLayout.OVERLAY.intersects(r),"FIGHT rectangles free "+key)
	_drive(main)
	await process_frame
	visible_rects.clear()
	_scan(main,visible_rects)
	for key in visible_rects:
		var r: Rect2 = visible_rects[key]
		check(not WeatherLayout.BADGE.intersects(r) and not WeatherLayout.OVERLAY.intersects(r),"RESULT rectangles free "+key)
	main._show_game_over(1)
	check(not main.weather_overlay.visible and not main.weather_badge.visible and main.current_weather()=="","Game over hides weather")
	main.free()
	var probe = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var probe_script: Script = ReloadProbe
	probe.set_script(probe_script)
	probe.area_selection_enabled=false
	probe.weather_mode=WeatherModel.MODE_ON
	root.add_child(probe)
	probe.set_process(false)
	probe.new_game()
	check(bool(probe.reload_called),"New game reload path")
	probe.free()

func _pins() -> void:
	var pins: Dictionary = {
		"res://data/additional_picks.json":"0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
		"res://data/areas.json":"f1b3de6478213f8e56d05110a2563f0277367e0b04fc939ef299c0b334ee3cbf",
		"res://data/bots.json":"17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"res://data/carousel.json":"b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
		"res://data/combat_stats.json":"1236f3578ad344e8183affd08e719e3f90a4cdf73cc3400f0ee28298dd54379e",
		"res://data/economy.json":"78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
		"res://data/emeras.json":"05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
		"res://data/evolution.json":"9c42d21f480bc32e9377f2478db59d7d4628f1850f046d31dbb94d7e3a77592f",
		"res://data/items.json":"7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"res://data/lobby.json":"dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"res://data/pve_stages.json":"dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
		"res://data/stages.json":"c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
		"res://data/synergies.json":"57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
		"res://project.godot":"a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
		"res://scenes/main.tscn":"71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
		"res://scenes/unit.tscn":"de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
		"res://scripts/area_data.gd":"e901a6080b56932d16430a37234969027b5078dbe10c70e8557868097d0dd793",
		"res://scripts/area_model.gd":"3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
		"res://scripts/area_picker_view.gd":"302d3b96fea7c2be34728c8e763a877a980fbfa56ccba9ace0eaf3c291e1862c",
		"res://scripts/atlas_panel.gd":"68c970b9628d4687243c0b87ef511421b7674b8cd747d6215fa2ac384db63354",
		"res://scripts/board_model.gd":"430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
		"res://scripts/board_view.gd":"904bf52f5b3c1ca1715bd692a39fdba924f631da769d1f081b92a57ef7dd38c4",
		"res://scripts/bot_data.gd":"78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
		"res://scripts/carousel_data.gd":"99e9006fa286d44721943fe73356c9492df4487a73a59b696225d443af3aa20a",
		"res://scripts/carousel_layout.gd":"d87f6d2cca0e934e74e76f6bd05aed8d98803672972ba138a67781f6180d7527",
		"res://scripts/carousel_model.gd":"fba6eeb1fa6808bb49b4fe4fe1206302f09487e036272fb88d76f8b3153bc823",
		"res://scripts/carousel_view.gd":"c50247d9fbb0d9eefe37ae365f022398c5cac4eef2b9773771588ae918770ee8",
		"res://scripts/combat_data.gd":"17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
		"res://scripts/combat_entity.gd":"14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
		"res://scripts/combat_model.gd":"e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
		"res://scripts/combat_view.gd":"87ec92758204c144f7f504b4ced36aeaa35dff154eb910e1f066afb2072b3200",
		"res://scripts/economy_data.gd":"13527c8adad710299f709786f65d17ece5091f50f774cc7bf2aef2247df49c44",
		"res://scripts/economy_model.gd":"614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
		"res://scripts/emera_data.gd":"bee5c6c74a611f20b4b569a08d473904c244283c8266845af94f0ee51bd3cc22",
		"res://scripts/emera_model.gd":"a1b7f971e763936340092c6862760045e676d24e3396a6f6d8f35a85beba6817",
		"res://scripts/emera_orb.gd":"6588b07c3d8f18608661c0bd4f0803dede73b448cf066833aa87a51e1b12d6e2",
		"res://scripts/evolution_data.gd":"d26337e78037c587ca921b43eecb42dad8612e5aa62eaa9531403f2be80448b4",
		"res://scripts/game_over_view.gd":"048c025e7b32ecfc203c7f3226809c8c1e1f708ab983fa7e59b772e7401b63c0",
		"res://scripts/hud.gd":"bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
		"res://scripts/hud_layout.gd":"bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"res://scripts/hud_style.gd":"d8577262c01bb82a3b5d780b42478142d53d60440e0ba9a7a2b54d3785db2d47",
		"res://scripts/inventory_model.gd":"54e5bf0244daf18bdfbc54c318c927b6fba0455fb491478c77684e58b4bddeba",
		"res://scripts/item_data.gd":"cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
		"res://scripts/item_dock.gd":"2134d8887b5e32feb0b9526f0cadecd323a4d43d52396be8bac5255002d563ad",
		"res://scripts/item_icons.gd":"48d975e94da4e200bf16a4af2343d8ef498a2723203846a8c630c412d337a469",
		"res://scripts/item_tooltip.gd":"35fbc271414b2018e1d5151f837d0a5f89e7788b620696ce5dadf4e62c841248",
		"res://scripts/lazy_team.gd":"9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
		"res://scripts/lobby_data.gd":"5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
		"res://scripts/lobby_model.gd":"13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"res://scripts/merge_model.gd":"a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
		"res://scripts/pve_data.gd":"ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
		"res://scripts/pve_layout.gd":"38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
		"res://scripts/pve_model.gd":"2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
		"res://scripts/pve_reward_panel.gd":"1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
		"res://scripts/sell_zone.gd":"35efa0c2f4057a637e912b67b434347fa8b1827b5d73be88e442bac4900f0461",
		"res://scripts/shop_model.gd":"ec124b7c6d6068b25d73b350156555ec4c6330367bb527e08f23e207cdb9e80b",
		"res://scripts/shop_view.gd":"399eeda008054039ea806e00d80dccd27a53ac91aa1914cd808f23c2e5c0726c",
		"res://scripts/sprite_animator.gd":"6db2abab7394f2fca83f5bbfdd8423b83ab617477414e594b2799798ad912e1f",
		"res://scripts/stage_timer_model.gd":"0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
		"res://scripts/stages_data.gd":"bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
		"res://scripts/star_badge.gd":"68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
		"res://scripts/synergy_model.gd":"0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
		"res://scripts/synergy_panel.gd":"37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
		"res://scripts/timer_layout.gd":"0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
		"res://scripts/unit_data.gd":"2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
		"res://scripts/unit_detail_panel.gd":"a03bc7f714b550a5a1b3cc25a3ddfd0d8afa3cb0fa2751c200b6c71f52955340",
		"res://scripts/unit_view.gd":"deeb9353ad11f3dc9486102def77aee3bc53673f12b368e920f73eb42bd1ddb7",
		"res://tests/test_area.gd":"e14f12924b500c04fd08b64be27f2e9d6f9fc6f7b9ffb9db71663b07e665c1d5",
		"res://tests/test_board.gd":"1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
		"res://tests/test_bots.gd":"245ada2f944c2dd53fddeefc130ab9ed628f289bfa8632257872be7743fe1b95",
		"res://tests/test_carousel.gd":"fa8446bace9bfba2fb7629f0b0b8d2ca6a3f46fdfe98b085a93deb9600194b99",
		"res://tests/test_combat.gd":"c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
		"res://tests/test_emera.gd":"0a7185f00768bce5e5930a31c7666f850cde7f932ec9450bb86c4f81e7045d8e",
		"res://tests/test_items.gd":"14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
		"res://tests/test_layout.gd":"0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
		"res://tests/test_merge.gd":"432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
		"res://tests/test_movement_anim.gd":"90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
		"res://tests/test_pve.gd":"68bb290a2bd3a29e234d5e76f1d2ffba2dbbacb6f09f824e4079f8a975f4136e",
		"res://tests/test_roster_evolve.gd":"3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
		"res://tests/test_shop.gd":"eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
		"res://tests/test_synergy.gd":"3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
		"res://tests/test_timers.gd":"ba8f9d22122af3a94111f0fe00f34e3981211a6c3f4a48199f306e719792d005",
		"res://tests/test_ui_polish.gd":"5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"res://tests/test_unit_detail.gd":"acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
		"res://scripts/additional_picks_badge.gd":"9d6055f9ca45acfaee7d8c7c9a1c6b149a295fd2da29036396c8b15e2c324c50",
		"res://scripts/additional_picks_data.gd":"0b30b956b2c21593cefe202738882423296effdeecf8a423d97c760a23d034b3",
		"res://scripts/additional_picks_layout.gd":"6c6e29bc9ac3a05f0e49da523ec3f5baea75fc40377ac8939a2f84f3587d235e",
		"res://scripts/additional_picks_model.gd":"b611848714c9d8dfd4125ceb3a7c1cd92437d713b5fcd06025c18b1b9e62c492",
		"res://scripts/additional_picks_panel.gd":"43b4d625cfad0f62304999b30f35e3c080accb6449cba4021c4ad5ba38e36dd7",
		"res://tests/test_additional_picks.gd":"f355c3f56ccbfceab5e1c9232307eba98bbd07e7759719fe086f8e79148f383f",
		"res://data/weather.json":"a00e4cde041972ba0e9caefb2b66485f31a4801312187b912b6b48e146edacee",
		"res://assets/weather/windy.png":"f359b19b8a6c7d42936039d25b774fec93492e2f39e75dff4827a4caef115c06",
		"res://assets/weather/night.png":"6ea10041959cda9b8d0dd89b786e9d6d874c23c75494944670ec61211a1645d1",
		"res://assets/weather/sandstorm.png":"2ea349fe8131143ff695246d592d3d602cb782402c65a4c1b9a7d42efb7e3e3a",
		"res://assets/weather/zenith.png":"de8d62081828b9af6dd3df30d403286fde9b29e8fb45f37727c21de9fed57be7",
		"res://assets/weather/rain.png":"c3af6908b0ae743529d216493794c552e30da7c027d00d6a091ab45cc85300c3",
		"res://assets/weather/smog.png":"72cd6d34bd8b129a5750a394c60fa823ee61f0183d94bf80b3e2a2ad6ee65c7c",
		"res://assets/weather/misty.png":"934d34f9fc6015a32a92d23fd0c0e8904e6bf8a6cfa632316c7071b5bd245bdb",
		"res://assets/weather/drought.png":"80f1a8e8b3e1b20d3757e744b21e8c02cb7a8dc69ceed887ac8e66a6752a5880",
		"res://assets/weather/murky.png":"5884785e69334eb88f08d7d282ab5482320ec98eabc538bfa5b465870be8b2ab",
		"res://assets/weather/bloodmoon.png":"4f999f69d01dd309e859b5052496cecd990b479fd6dac48c73b9dd401daeba98",
		"res://assets/weather/storm.png":"bb2c4d5fb5706a138b66393f33b909fd1bc72e720ed3e5bbd85675f2ceec21fc",
		"res://assets/weather/snow.png":"c6b9273f4c0e4736f158a14033fe65f0aa8f31a43752924a5591bcb14831de64",
		"res://assets/weather/neutral.png":"55ea56c2914524bb34b7a973531a2e4f9eae21de4a3415ff429c93e6a6797cc5",
	}
	for path in pins:
		check(FileAccess.get_sha256(path)==str(pins[path]),"SHA-256 "+str(path))
	check(FileAccess.file_exists("res://scripts/weather_data.gd"),"New data script")
	check(FileAccess.file_exists("res://scripts/weather_model.gd"),"New model script")
	check(FileAccess.file_exists("res://scripts/weather_layout.gd"),"New layout script")
	check(FileAccess.file_exists("res://scripts/weather_overlay.gd"),"New overlay script")
	check(FileAccess.file_exists("res://scripts/weather_badge.gd"),"New badge script")
	check(FileAccess.file_exists("res://tests/test_weather.gd"),"New weather suite")
