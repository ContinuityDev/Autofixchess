extends RefCounted
class_name SpecialRulesData
const PATH: String = "res://data/special_rules/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const NONE: String = "NONE"
const RANDOM: String = "RANDOM"
const SAVE_KEY: String = "special_rules"
const IDS: Array[String] = ["EVERYONE_IS_HERE","UNIQUE_STARTER","OMELETTE_COOK","DITTO_PARTY","CROWDED","FREE_MARKET","FIRST_PARTNER","SLAMINGO","BLOOD_MONEY","HIGH_ROLLER","GO_BIG_OR_GO_HOME","CHOSEN_ONES"]

static func is_int(v: Variant, low: int, high: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and floor(float(v)) == float(v) and float(v) >= low and float(v) <= high

static func parse_json(text: String) -> Variant:
	var j: JSON = JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var result: Variant = parse_json(FileAccess.get_file_as_string(path))
	return result if validate_config(result) else {}

static func _strings(v: Variant) -> bool:
	if not v is Array:
		return false
	for s in v:
		if not s is String or s.is_empty():
			return false
	return true

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary or not is_int(c.get("schema_version"),1,1):
		return false
	for k in ["title","subtitle","background","hotkey","default_selection","random_selection","random_salt"]:
		if not c.get(k) is String or str(c[k]).is_empty():
			return false
	if c.default_selection != NONE or c.random_selection != RANDOM or c.hotkey != "F10" or c.background != "res://assets/backgrounds/crystal_cave1.png":
		return false
	if not _strings(c.get("order")) or c.order.size() != IDS.size() or not c.get("rules") is Dictionary or c.rules.size() != IDS.size():
		return false
	var seen: Dictionary = {}
	for id in c.order:
		if id not in IDS or seen.has(id) or not c.rules.get(id) is Dictionary:
			return false
		seen[id] = true
		var r: Dictionary = c.rules[id]
		for k in ["name","description","category","icon"]:
			if not r.get(k) is String or str(r[k]).is_empty():
				return false
		if not FileAccess.file_exists(str(r.icon)) or not _strings(r.get("details")) or not r.get("params") is Dictionary:
			return false
	if not c.get("excluded") is Dictionary or c.excluded.size() != 8 or not c.get("palette") is Dictionary or not c.get("layout") is Dictionary:
		return false
	for key in ["text","muted","card","row","button","selected","active","border"]:
		if not c.palette.get(key) is String or not Color.html_is_valid(str(c.palette[key])):
			return false
	var expected: Dictionary = {"controls":["Title","Subtitle","Close","Normal","Random","ModeInfo","List","Detail","Status"],"list":[],"detail":["Icon","Name","Category","Description","Select","BreakdownTitle","Breakdown","ActionTitle","Action0","Action1","Action2","ActionPrev","ActionPage","ActionNext","ActionInfo"]}
	for i in range(12):
		expected.list.append("Rule%d" % i)
	for key in ["overlay","card","menu_button","game_button"]:
		if not valid_rect(c.layout.get(key)):
			return false
	for group in expected:
		if not c.layout.get(group) is Dictionary:
			return false
		for key in expected[group]:
			if not valid_rect(c.layout[group].get(key)):
				return false
	var fields: Dictionary = {"UNIQUE_STARTER":["stage","stars"],"DITTO_PARTY":["count"],"CROWDED":["team_size_bonus"],"FREE_MARKET":["buy_price","sell_price"],"FIRST_PARTNER":["choice_count","first_copy_stage","last_copy_stage"],"SLAMINGO":["starting_components"],"BLOOD_MONEY":["gold_per_ko","max_interest"],"HIGH_ROLLER":["chance_percent","unique_from_stage","legendary_from_stage"],"GO_BIG_OR_GO_HOME":["hp_per_stage","scale_percent_per_stage","max_scale_percent"]}
	for id in fields:
		for k in fields[id]:
			if not is_int(params(c,id).get(k),0,10000):
				return false
	var stages: Variant = params(c,"OMELETTE_COOK").get("after_stages")
	if not stages is Array or stages.size() != 3:
		return false
	for stage in stages:
		if not is_int(stage,1,40):
			return false
	var slam: Dictionary = params(c,"SLAMINGO")
	if not _strings(slam.get("components")) or slam.components.is_empty() or not _strings(slam.get("keep_items")):
		return false
	var high: Dictionary = params(c,"HIGH_ROLLER")
	if not high.get("prices") is Dictionary or not _strings(high.get("legendary")) or high.legendary.is_empty():
		return false
	for tier in ["Hatch","Unique","Legendary"]:
		if not is_int(high.prices.get(tier),0,10000):
			return false
	var bonus: Variant = params(c,"CHOSEN_ONES").get("bonus")
	if not bonus is Dictionary:
		return false
	for tier in ["Uncommon","Rare","Epic","Ultra","default"]:
		if not bonus.get(tier) is Dictionary:
			return false
		for stat in ["hp","atk","ap"]:
			if not is_int(bonus[tier].get(stat),0,10000):
				return false
	return params(c,"DITTO_PARTY").get("species") == "ditto" and params(c,"FREE_MARKET").get("preserve_eggs") is bool and params(c,"EVERYONE_IS_HERE").get("copies_mode") == "tier_and_stages"

static func valid_rect(v: Variant) -> bool:
	if not v is Array or v.size() != 4:
		return false
	for i in range(4):
		if not is_int(v[i],0 if i < 2 else 1,10000):
			return false
	return true

static func rule(c: Dictionary, id: String) -> Dictionary:
	return c.get("rules",{}).get(id,{})

static func params(c: Dictionary, id: String) -> Dictionary:
	return rule(c,id).get("params",{})

static func valid_selection(c: Dictionary, selection: String) -> bool:
	return selection == NONE or selection == RANDOM or (selection in c.get("order",[]) and c.get("rules",{}).has(selection))

static func random_rule(c: Dictionary, seed: int) -> String:
	var order: Array = c.get("order",[])
	if order.is_empty():
		return NONE
	var h: int = 17
	for byte in ("%s:%d" % [str(c.get("random_salt","")),seed]).to_utf8_buffer():
		h = (h * 31 + byte) % 2147483647
	return str(order[h % order.size()])

static func resolve(c: Dictionary, selection: String, seed: int) -> String:
	if selection == RANDOM:
		return random_rule(c,seed)
	return selection if valid_selection(c,selection) else NONE

static func species_of(id: String) -> String:
	return id.split("#")[0]

static func display_name(species: String, stars: int = 1) -> String:
	return BotEditorData.display_name(species_of(species),stars) if not species.is_empty() else ""

static func portrait_path(species: String, stars: int = 1) -> String:
	return RosterWave3Data.portrait_path_for(species_of(species),stars,BotEditorData.catalog().evolution)

static func initial_state() -> Dictionary:
	return {"version":1,"selection":NONE,"active":NONE,"seed":1,"started":false,"last_stage":0,"partner":"","partner_choices":[],"pending":[],"kos":[],"blood_gold":0,"rewards":{},"unlocked":{},"high_offer":{},"rng_state":"0","every_stage":[]}

static func validate_state(c: Dictionary, s: Variant) -> bool:
	if not s is Dictionary:
		return false
	for key in initial_state():
		if not s.has(key):
			return false
	if not is_int(s.version,1,1) or not is_int(s.seed,0,2147483647) or not is_int(s.last_stage,0,100000) or not is_int(s.blood_gold,0,2147483647) or not s.started is bool:
		return false
	if not s.selection is String or not s.active is String or not valid_selection(c,s.selection) or s.active != resolve(c,s.selection,int(s.seed)):
		return false
	if not s.partner is String or not _strings(s.partner_choices) or not _strings(s.kos):
		return false
	if not s.rng_state is String or not s.rng_state.is_valid_int() or str(int(s.rng_state)) != s.rng_state:
		return false
	if not s.pending is Array or not s.every_stage is Array or not s.rewards is Dictionary or not s.unlocked is Dictionary or not s.high_offer is Dictionary:
		return false
	for p in s.pending:
		if not p is Dictionary or not p.get("species") is String or str(p.species).is_empty() or not is_int(p.get("stars"),1,3) or not p.get("kind") in ["normal","unique","legendary","chosen"]:
			return false
		if p.kind == "chosen":
			if not p.get("bonus") is Dictionary:
				return false
			for stat in ["hp","atk","ap"]:
				if not is_int(p.bonus.get(stat),0,100000):
					return false
	for stage in s.every_stage:
		if not is_int(stage,1,100000):
			return false
	if not s.partner.is_empty() and s.partner not in s.partner_choices:
		return false
	for k in s.rewards:
		if not k is String or not is_int(s.rewards[k],0,2147483647):
			return false
	for k in s.unlocked:
		if not k is String or not is_int(s.unlocked[k],0,2147483647):
			return false
	if not s.high_offer.is_empty():
		var offer: Dictionary = s.high_offer
		if not offer.get("species") is String or str(offer.species).is_empty() or not offer.get("tier") in ["Hatch","Unique","Legendary"] or not is_int(offer.get("price"),0,10000):
			return false
	return true
