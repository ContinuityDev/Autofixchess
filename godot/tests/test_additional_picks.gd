extends SceneTree

const STAGES = [5,8,11]
const CANDIDATES = ["machop","horsea","treecko","omanyte","bulbasaur","abra","larvitar","gible","gastly","timburr"]
const ITEMS = ["miracle_seed","mystic_water","heart_scale","never_melt_ice","charcoal","magnet","black_glasses","twisted_spoon","fossil_stone"]
var passed: int = 0
var failed: int = 0
var config: Dictionary
var economy: Dictionary
var stats: Dictionary
var synergies: Dictionary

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
	config = AdditionalPicksData.load_config()
	check(not config.is_empty() and AdditionalPicksData.validate(config),"Valid data")
	if config.is_empty():
		quit(1)
		return
	economy = EconomyData.load_config()
	stats = CombatData.load_stats()
	synergies = SynergyModel.load_config()
	_data()
	_draws()
	_state()
	_geometry()
	await _views()
	_main_checks()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func _data() -> void:
	check(AdditionalPicksData.stages(config)==STAGES,"Stage ids")
	for s in range(41):
		check(AdditionalPicksData.is_pick_stage(config,s)==(s in STAGES),"Stage gate "+str(s))
	check(AdditionalPicksData.candidates(config,5)==CANDIDATES.slice(0,4) and AdditionalPicksData.candidates(config,8)==CANDIDATES.slice(4,7) and AdditionalPicksData.candidates(config,11)==CANDIDATES.slice(7),"Candidate arrays")
	check(AdditionalPicksData.all_candidates(config)==CANDIDATES and AdditionalPicksData.stage_entry(config,6).is_empty(),"All candidates and no nonstage")
	var evo: Dictionary = EvolutionData.load_config()
	for stage in STAGES:
		for species in AdditionalPicksData.candidates(config,stage):
			var tier: String = str(economy.unit_tiers[species])
			check(tier in AdditionalPicksData.stage_entry(config,stage).tiers and bool(stats[species].get("enabled",true)) and stats[species].has("ability"),"Tier and stats "+species)
			var types: Array = synergies.species_types[species]
			check(types.size() in [2,3] and species not in evo.no_merge and evo.names[species].size()==3,"Types and evolution "+species)
			for type in types:
				check(ResourceLoader.exists("res://assets/types/%s.png" % type),"Type icon")
			for star in range(1,4):
				check(ResourceLoader.exists(EvolutionData.sprite_path(species,star)) and ResourceLoader.exists(EvolutionData.portrait_path(species,star)) and ResourceLoader.exists(EvolutionData.shadow_path(species,star)) and FileAccess.file_exists(EvolutionData.anim_dir(species,star)+"/anim.json"),"Art "+species+" "+str(star))
	var table: Dictionary = {"Common":[1,18,27],"Uncommon":[1,13,22],"Rare":[1,9,18],"Epic":[1,7,14],"Ultra":[1,5,10]}
	for tier in table:
		for n in range(1,4):
			check(AdditionalPicksData.pool_copies(config,tier,n)==int(table[tier][n-1]),"Pool table "+tier)
	check(AdditionalPicksData.pool_copies(config,"unknown",2)==0 and AdditionalPicksData.species_stages(config,"unknown")==3,"Safe defaults")
	check(AdditionalPicksData.species_stages(config,"omanyte")==2 and AdditionalPicksData.pool_copies(config,"Uncommon",2)==13,"Two-form count")
	check(AdditionalPicksData.item_pool(config)==ITEMS,"Item pool order")
	for id in ITEMS:
		check(ItemData.has_item(id) and ItemData.is_component(id) and ItemData.icon_texture(id)!=null,"Component "+id)
	var mutations: Array[Dictionary] = [
		{"p":["version"],"v":2},{"p":["version"],"v":"1"},
		{"p":["stages"],"v":[]},{"p":["stages"],"v":[8,5,11]},{"p":["stages"],"v":[5,5,11]},{"p":["stages"],"v":[5,8,12]},
		{"p":["stages"],"v":["5",8,11]},{"p":["offers","count"],"v":0},{"p":["offers","count"],"v":4},
		{"p":["offers","item_count"],"v":2},{"p":["offers","bot_slots"],"v":-1},{"p":["withhold_candidates"],"v":0},
		{"p":["pool_size_by_tier_and_stages","Rare"],"v":[1,2]},{"p":["pool_size_by_tier_and_stages","Rare"],"v":[1,-1,3]},
		{"p":["species_stages","machop"],"v":0},{"p":["species_stages","omanyte"],"v":4},
		{"p":["stage_picks","5","pac_rarity"],"v":5},{"p":["stage_picks","5","tiers"],"v":[]},{"p":["stage_picks","5","tiers"],"v":["Other"]},
		{"p":["stage_picks","5","candidates"],"v":["machop","horsea"]},{"p":["stage_picks","5","candidates"],"v":["machop","horsea","machop"]},
		{"p":["stage_picks","5","candidates"],"v":["machop","horsea","abra"]},{"p":["stage_picks","5","candidates"],"v":["machop","horsea","unknown"]},
		{"p":["items","pool"],"v":["magnet","magnet","charcoal"]},{"p":["items","pool"],"v":["magnet"]},
		{"p":["timing","result_seconds"],"v":0},{"p":["timing","result_seconds"],"v":"3"},{"p":["rules"],"v":null}
	]
	for mutation in mutations:
		var bad: Dictionary = config.duplicate(true)
		var path: Array = mutation.p
		var cursor: Variant = bad
		for i in range(path.size()-1):
			cursor = cursor[path[i]]
		cursor[path.back()] = mutation.v
		check(not AdditionalPicksData.validate(bad),"Invalid "+str(path))
	for value in [null,[],{},3,"x"]:
		check(not AdditionalPicksData.validate(value),"Invalid root")
	var missing: Dictionary = config.duplicate(true)
	missing.stage_picks["5"].erase("tiers")
	check(not AdditionalPicksData.validate(missing),"Missing tiers")
	check(AdditionalPicksData.load_config("res://missing_additional_picks.json").is_empty(),"Missing file")

func _pairs(cards: Array) -> String:
	var out: PackedStringArray = []
	for card in cards:
		out.append(str(card.species)+":"+str(card.item))
	return ",".join(out)

func _peek(model: AdditionalPicksModel) -> int:
	var saved: int = model.rng.state
	var value: int = model.rng.randi()
	model.rng.state = saved
	return value

func _draws() -> void:
	var rows: Array = [
		[1,5,"treecko:black_glasses,omanyte:magnet,machop:heart_scale","horsea",1,2451211778],
		[1,8,"abra:heart_scale,larvitar:never_melt_ice,bulbasaur:twisted_spoon","",1,1113503278],
		[1,11,"gastly:heart_scale,timburr:never_melt_ice,gible:twisted_spoon","",1,1113503278],
		[7,5,"treecko:never_melt_ice,machop:charcoal,horsea:magnet","omanyte",1,162518773],
		[7,8,"bulbasaur:miracle_seed,abra:black_glasses,larvitar:charcoal","",1,3245635417],
		[7,11,"gible:miracle_seed,gastly:black_glasses,timburr:charcoal","",1,3245635417],
		[42,5,"treecko:heart_scale,machop:magnet,omanyte:fossil_stone","horsea",0,2547725509],
		[42,8,"abra:fossil_stone,bulbasaur:mystic_water,larvitar:magnet","",2,2751175047],
		[42,11,"gastly:fossil_stone,gible:mystic_water,timburr:magnet","",2,2751175047],
		[6002,5,"machop:never_melt_ice,omanyte:miracle_seed,horsea:twisted_spoon","treecko",0,3738630228],
		[6002,8,"abra:never_melt_ice,bulbasaur:magnet,larvitar:twisted_spoon","",1,306574644],
		[6002,11,"gastly:never_melt_ice,gible:magnet,timburr:twisted_spoon","",1,306574644]
	]
	var model: AdditionalPicksModel = AdditionalPicksModel.new(1,config)
	for row in rows:
		model.reset(int(row[0]))
		var draw: Dictionary = model.roll_offers(int(row[1]),economy)
		check(_pairs(draw.offers)==str(row[2]),"Golden offers "+str(row.slice(0,2)))
		check(",".join(draw.leftover)==str(row[3]),"Golden leftover")
		check(model.rng.randi_range(0,draw.offers.size()-1)==int(row[4]),"Golden auto index")
		check(model.rng.randi()==int(row[5]),"Golden next RNG")
		check(model.phase==AdditionalPicksModel.PHASE_IDLE and model.offers.is_empty() and model.unlocked.is_empty(),"Draw is state-pure")
	model.reset(1)
	model.unlocked.assign(["machop"])
	var excl: Dictionary = model.roll_offers(5,economy)
	check(_pairs(excl.offers)=="treecko:heart_scale,omanyte:never_melt_ice,horsea:twisted_spoon" and excl.leftover.is_empty() and model.rng.randi()==144778585,"Exclusion golden")
	model.reset(1)
	var seq: Array = [
		[5,"treecko:black_glasses,omanyte:magnet,machop:heart_scale",1,"omanyte",["omanyte","horsea"],2451211778],
		[8,"bulbasaur:charcoal,abra:heart_scale,larvitar:twisted_spoon",2,"larvitar",["omanyte","horsea","larvitar"],3189708149],
		[11,"gible:never_melt_ice,gastly:black_glasses,timburr:heart_scale",2,"timburr",["omanyte","horsea","larvitar","timburr"],1473070344]
	]
	for i in range(seq.size()):
		var row: Array = seq[i]
		check(model.begin(int(row[0]),economy) and _pairs(model.offers)==str(row[1]),"Sequential draw")
		var r: Dictionary = model.pick(2) if i==1 else model.auto_pick()
		check(int(r.index)==int(row[2]) and r.species==row[3] and model.unlocked==row[4] and _peek(model)==int(row[5]),"Sequential result")
	check(model.chosen==["omanyte","larvitar","timburr"],"Sequential choices")
	var first: Dictionary = {"horsea":0,"machop":0,"omanyte":0,"treecko":0}
	var remains: Dictionary = first.duplicate()
	var fossils: int = 0
	var auto_counts: Array[int] = [0,0,0]
	for seed in range(1,1001):
		model.reset(seed)
		var draw: Dictionary = model.roll_offers(5,economy)
		var id: String = str(draw.offers[0].species)
		first[id]=int(first[id])+1
		id=str(draw.leftover[0])
		remains[id]=int(remains[id])+1
		for card in draw.offers:
			if card.item=="fossil_stone":
				fossils+=1
		model.reset(seed)
		model.roll_offers(8,economy)
		auto_counts[model.rng.randi_range(0,2)]+=1
	check(first=={"horsea":223,"machop":256,"omanyte":280,"treecko":241},"First frequency golden")
	check(remains=={"horsea":254,"machop":253,"omanyte":250,"treecko":243},"Leftover frequency golden")
	check(fossils==346 and auto_counts==[344,330,326],"Component and auto frequency")
	for stage in STAGES:
		var valid: bool = true
		for seed in range(1,201):
			model.reset(seed)
			var draw: Dictionary = model.roll_offers(stage,economy)
			var species_seen: Dictionary = {}
			var items_seen: Dictionary = {}
			for card in draw.offers:
				var id: String = str(card.species)
				var item: String = str(card.item)
				var tier: String = str(economy.unit_tiers[id])
				valid=valid and not species_seen.has(id) and not items_seen.has(item) and id in AdditionalPicksData.candidates(config,stage) and item in ITEMS and card.tier==tier and int(card.cost)==int(economy.buy_cost_by_tier[tier]) and int(card.copies)==AdditionalPicksData.pool_copies(config,tier,AdditionalPicksData.species_stages(config,id))
				species_seen[id]=true
				items_seen[item]=true
			valid=valid and draw.offers.size()==3 and draw.leftover.size()==AdditionalPicksData.candidates(config,stage).size()-3
		check(valid,"200 draws stage "+str(stage))
	var other_config: Dictionary = config.duplicate(true)
	other_config.withhold_candidates=true
	var twin: AdditionalPicksModel = AdditionalPicksModel.new(42,other_config)
	model.reset(42)
	check(twin.roll_offers(5,economy)==model.roll_offers(5,economy) and twin.rng.randi()==model.rng.randi(),"Withhold independent stream")
	model.reset(7)
	var a: Dictionary = model.roll_offers(5,economy)
	model.reset(7)
	check(model.roll_offers(5,economy)==a,"Reset reproducible")
	model.reset(1)
	check(model.roll_offers(5,economy)!=a,"Different seeds")

func _state() -> void:
	var model: AdditionalPicksModel = AdditionalPicksModel.new(1,config)
	check(model.enabled() and not model.is_open() and not model.is_done() and model.stage==0 and model.withheld_species().is_empty(),"Idle defaults")
	var bad: AdditionalPicksModel = AdditionalPicksModel.new(1,{"version":2})
	check(not bad.enabled() and not bad.begin(5) and bad.last_reject=="disabled","Disabled")
	for s in [4,6,9,12]:
		check(not model.begin(s) and model.last_reject=="not_a_pick_stage","Wrong stage")
	check(model.pick(0).is_empty() and model.last_reject=="not_open","Closed pick")
	var opened: Array[int] = []
	var picked: Array[Dictionary] = []
	model.started.connect(func(s: int,_cards: Array): opened.append(s))
	model.picked.connect(func(r: Dictionary): picked.append(r))
	check(model.begin(5,economy) and model.is_open() and opened==[5],"Started signal")
	check(not model.begin(8) and model.last_reject=="already_open","Already opened")
	for i in [-1,3,99]:
		check(model.pick(i).is_empty() and model.last_reject=="bad_index","Bad index")
	var result: Dictionary = model.pick(1)
	check(model.is_done() and not model.is_open() and model.offers.is_empty() and model.leftover.is_empty(),"Done transition")
	check(result.size()==12 and result.stage==5 and result.index==1 and result.species=="omanyte" and result.item=="magnet" and result.tier=="Uncommon" and result.cost==2 and result.copies==13 and result.reason=="pick","Exact result fields")
	check(result.bonus==[{"species":"horsea","tier":"Uncommon","copies":22}] and result.unlocked==["omanyte","horsea"],"Bonus and unlock")
	check(picked.size()==1 and model.history.size()==1 and model.result()==result and model.auto_pick().is_empty(),"One result")
	check(model.begin(5,economy) and model.offers.size()==2,"Repeat excludes unlocked")
	for card in model.offers:
		check(card.species not in model.unlocked,"No duplicate offer")
	model.auto_pick(AdditionalPicksModel.REASON_FORCED)
	check(model.result().reason=="forced","Forced reason")
	model.reset(1)
	check(model.stage==0 and model.history.is_empty() and model.chosen.is_empty() and model.unlocked.is_empty(),"Reset clears state")
	model.unlocked.assign(AdditionalPicksData.candidates(config,5))
	check(not model.begin(5) and model.last_reject=="no_candidates","No candidates")
	for cap in [0,1]:
		var copy: Dictionary = config.duplicate(true)
		copy.offers.bot_slots=cap
		var capped: AdditionalPicksModel = AdditionalPicksModel.new(1,copy)
		capped.begin(5,economy)
		check(capped.auto_pick().bonus.size()==cap,"Bot cap")
	var shop: ShopModel = ShopModel.new(BoardModel.new(),1,economy)
	var before: Dictionary = shop.pool.duplicate()
	check(AdditionalPicksModel.unlock(shop,"omanyte",13)==int(before.omanyte)+13,"Unlock increases count")
	check(AdditionalPicksModel.unlock(shop,"nope",1)==-1 and AdditionalPicksModel.unlock(shop,"omanyte",-1)==-1 and AdditionalPicksModel.unlock(null,"omanyte",1)==-1,"Unlock rejected")
	check(AdditionalPicksModel.withhold(shop,CANDIDATES)==CANDIDATES.size(),"Withhold candidates")
	shop.board.set_level(9)
	var safe: bool = true
	for i in range(400):
		shop.roll_all()
		for id in shop.slots:
			safe=safe and id not in CANDIDATES
	check(safe,"400 withheld rolls")
	shop._return_offers()
	check(AdditionalPicksModel.unlock(shop,"omanyte",13)==13,"Unlock withheld")
	var found: bool = false
	for i in range(400):
		shop.roll_all()
		found=found or "omanyte" in shop.slots
	shop._return_offers()
	check(found and int(shop.pool.omanyte)==13,"Unlocked rolls and conservation")

func _enclosed(parent: Rect2, children: Array, desc: String) -> void:
	for i in range(children.size()):
		check(parent.encloses(children[i]),desc+" enclosed "+str(i))
		for j in range(i):
			check(not children[i].intersects(children[j]),desc+" disjoint %d/%d" % [i,j])

func _geometry() -> void:
	check(AdditionalPicksLayout.PANEL==Rect2(648,140,720,280) and AdditionalPicksLayout.TOAST==Rect2(648,140,720,96) and AdditionalPicksLayout.BADGE==Rect2(340,256,270,56),"Global rectangles")
	check(AdditionalPicksLayout.TITLE==Rect2(16,6,688,34) and AdditionalPicksLayout.SUBTITLE==Rect2(16,40,688,26),"Title constants")
	check(AdditionalPicksLayout.CARD_COUNT==3 and AdditionalPicksLayout.CARD_FIRST==Vector2(24,72) and AdditionalPicksLayout.CARD_SIZE==Vector2(216,200) and AdditionalPicksLayout.CARD_PITCH==232.0,"Card constants")
	check(AdditionalPicksLayout.CARD_PORTRAIT==Rect2(6,6,96,96) and AdditionalPicksLayout.CARD_NAME==Rect2(108,6,102,30) and AdditionalPicksLayout.CARD_COIN==Rect2(108,40,24,24) and AdditionalPicksLayout.CARD_COST==Rect2(136,38,74,28),"Card header")
	check(AdditionalPicksLayout.CARD_TYPE_FIRST==Vector2(108,70) and AdditionalPicksLayout.CARD_TYPE_PITCH==34.0 and AdditionalPicksLayout.CARD_TYPE_SIZE==Vector2(30,30),"Type constants")
	check(AdditionalPicksLayout.CARD_TIER==Rect2(6,106,204,20) and AdditionalPicksLayout.CARD_STATS==Rect2(6,128,204,22) and AdditionalPicksLayout.CARD_ABILITY==Rect2(6,150,204,22) and AdditionalPicksLayout.CARD_ITEM_ICON==Rect2(6,174,24,24) and AdditionalPicksLayout.CARD_ITEM_NAME==Rect2(34,174,176,24),"Card footer")
	check(AdditionalPicksLayout.TOAST_PORTRAIT==Rect2(10,10,76,76) and AdditionalPicksLayout.TOAST_TITLE==Rect2(98,8,610,36) and AdditionalPicksLayout.TOAST_DETAIL==Rect2(98,46,610,40),"Toast constants")
	check(AdditionalPicksLayout.BADGE_TITLE==Rect2(8,2,254,18) and AdditionalPicksLayout.BADGE_CHIP_FIRST==Vector2(8,22) and AdditionalPicksLayout.BADGE_CHIP_PITCH==42.0 and AdditionalPicksLayout.BADGE_CHIP_SIZE==Vector2(38,32) and AdditionalPicksLayout.BADGE_CHIPS==6,"Badge constants")
	check(AdditionalPicksLayout.RESULT_SECONDS==3.0 and AdditionalPicksLayout.RESULT_SECONDS==float(config.timing.result_seconds),"Result time")
	var panel_children: Array = [AdditionalPicksLayout.TITLE,AdditionalPicksLayout.SUBTITLE]
	var card_children: Array = [AdditionalPicksLayout.CARD_PORTRAIT,AdditionalPicksLayout.CARD_NAME,AdditionalPicksLayout.CARD_COIN,AdditionalPicksLayout.CARD_COST,AdditionalPicksLayout.CARD_TIER,AdditionalPicksLayout.CARD_STATS,AdditionalPicksLayout.CARD_ABILITY,AdditionalPicksLayout.CARD_ITEM_ICON,AdditionalPicksLayout.CARD_ITEM_NAME]
	var badge_children: Array = [AdditionalPicksLayout.BADGE_TITLE]
	for i in range(3):
		check(AdditionalPicksLayout.card(i)==Rect2(24+232*i,72,216,200),"Card helper")
		check(AdditionalPicksLayout.type_icon(i)==Rect2(108+34*i,70,30,30),"Type helper")
		panel_children.append(AdditionalPicksLayout.card(i))
		card_children.append(AdditionalPicksLayout.type_icon(i))
	for i in range(6):
		check(AdditionalPicksLayout.badge_chip(i)==Rect2(8+42*i,22,38,32),"Chip helper")
		badge_children.append(AdditionalPicksLayout.badge_chip(i))
	check(AdditionalPicksLayout.to_global(AdditionalPicksLayout.card(0),AdditionalPicksLayout.PANEL)==Rect2(672,212,216,200),"Global helper")
	_enclosed(Rect2(Vector2.ZERO,AdditionalPicksLayout.PANEL.size),panel_children,"Panel")
	_enclosed(Rect2(Vector2.ZERO,AdditionalPicksLayout.CARD_SIZE),card_children,"Card")
	_enclosed(Rect2(Vector2.ZERO,AdditionalPicksLayout.TOAST.size),[AdditionalPicksLayout.TOAST_PORTRAIT,AdditionalPicksLayout.TOAST_TITLE,AdditionalPicksLayout.TOAST_DETAIL],"Toast")
	_enclosed(Rect2(Vector2.ZERO,AdditionalPicksLayout.BADGE.size),badge_children,"Badge")
	var pinned: Array[Rect2] = [HudLayout.LEFT_RAIL,HudLayout.LOGO,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,HudLayout.ATLAS,TimerLayout.TIMELINE,Rect2(620,857,120,24)]
	for i in range(8):
		pinned.append(HudLayout.rail_button(i))
		pinned.append(HudLayout.player_cell(i))
		pinned.append(HudLayout.hp_pill(i))
		pinned.append(Rect2(634.5+96*i,770.5,75,75))
	for i in range(6):
		pinned.append(HudLayout.card(i))
	for i in range(7):
		pinned.append(HudLayout.synergy_row(i))
	for y in range(1,4):
		pinned.append(Rect2(634.5,808-96*(y+1)+48-37.5,96*7+75,75))
	for r in [AdditionalPicksLayout.PANEL,AdditionalPicksLayout.TOAST,AdditionalPicksLayout.BADGE]:
		check(HudLayout.VIEWPORT.encloses(r),"Viewport enclosure")
		for p in pinned:
			check(not r.intersects(p),"No pinned overlap %s / %s" % [r,p])
	check(not AdditionalPicksLayout.PANEL.intersects(AdditionalPicksLayout.BADGE) and not AdditionalPicksLayout.TOAST.intersects(AdditionalPicksLayout.BADGE),"Badge separated")

func _views() -> void:
	var panel: AdditionalPicksPanel = AdditionalPicksPanel.new()
	var badge: AdditionalPicksBadge = AdditionalPicksBadge.new()
	root.add_child(panel)
	root.add_child(badge)
	await process_frame
	var model: AdditionalPicksModel = AdditionalPicksModel.new(6002,config)
	badge.render(model)
	check(not panel.visible and panel.mode==panel.MODE_NONE and panel.mouse_filter==Control.MOUSE_FILTER_STOP,"Hidden panel")
	check(badge.visible and badge.get_rect()==AdditionalPicksLayout.BADGE and badge.mouse_filter==Control.MOUSE_FILTER_PASS and badge.title_label.text=="Additional picks 0/3" and badge.tooltip_text=="Additional picks: none yet","Empty badge")
	for chip in badge.chips:
		check(not chip.visible,"Empty chip hidden")
	var clicks: Array[int] = []
	var closes: Array[int] = []
	panel.card_clicked.connect(func(i: int): clicks.append(i))
	panel.closed.connect(func(): closes.append(1))
	for stage in STAGES:
		model.reset(6002)
		model.begin(stage,economy)
		for species in AdditionalPicksData.candidates(config,stage):
			var tier: String = str(economy.unit_tiers[species])
			var offer: Dictionary = {"species":species,"tier":tier,"cost":int(economy.buy_cost_by_tier[tier]),"copies":AdditionalPicksData.pool_copies(config,tier,AdditionalPicksData.species_stages(config,species)),"item":"magnet"}
			model.offers[0]=offer
			panel.show_offers(model,stats,synergies)
			check(panel.visible and panel.mode==panel.MODE_OFFERS and panel.get_rect()==AdditionalPicksLayout.PANEL,"Panel geometry "+species)
			check(panel.title_label.text=="Additional Picks · Stage %d" % stage and panel.subtitle_label.text=="Choose 1 of 3 · it joins the shop pool + a free copy (random pick when the fight starts)","Panel headings")
			var t: Dictionary = AdditionalPicksPanel.card_texts(offer,stats,synergies)
			check(t.name==species.capitalize() and t.cost==str(offer.cost) and t.item=="+ Magnet","Card helper "+species)
			check(panel.card_names[0].text==t.name and panel.card_costs[0].text==t.cost and panel.card_tiers[0].text==t.tier and panel.card_stats[0].text==t.stats and panel.card_abilities[0].text==t.ability and panel.card_item_names[0].text==t.item,"All card texts "+species)
			check(panel.card_portraits[0].texture!=null and panel.card_coins[0].texture!=null and panel.card_item_icons[0].texture!=null,"Card textures")
			var style: StyleBoxFlat = panel.card_buttons[0].get_theme_stylebox("normal") as StyleBoxFlat
			check(style.border_color==HudStyle.rarity_color(species),"Rarity border")
			check(panel.card_buttons[0].tooltip_text=="%s · %s · %d gold\n%s" % [t.name,tier,int(offer.cost),", ".join(t.types)],"Tooltip")
			for j in range(3):
				var icon: TextureRect = panel.card_types[0][j]
				check(icon.visible==(j<t.types.size()) and (not icon.visible or icon.texture!=null),"Type icon")
			for i in range(3):
				check(panel.card_buttons[i].visible and panel.card_buttons[i].get_rect()==AdditionalPicksLayout.card(i),"Card rect")
	panel.set_hover(1)
	check(panel.hovered_index==1 and is_equal_approx(panel.card_buttons[1].modulate.r,1.12) and panel.card_buttons[0].modulate==Color.WHITE,"Hover")
	panel.set_hover(-1)
	check(panel.hovered_index==-1 and panel.card_buttons[1].modulate==Color.WHITE,"Clear hover")
	for i in range(3):
		panel.card_buttons[i].pressed.emit()
	check(clicks==[0,1,2],"Clicks forwarded once")
	var summaries: Array[Dictionary] = [
		{"species":"horsea","copies":22,"granted_unit":"horsea","pending":false,"item":"heart_scale","bonus":[]},
		{"species":"horsea","copies":22,"granted_unit":"","pending":true,"item":"heart_scale","bonus":[]},
		{"species":"horsea","copies":22,"granted_unit":"horsea","pending":false,"item":"heart_scale","bonus":[{"species":"treecko","tier":"Uncommon","copies":22}]},
		{"species":"horsea","copies":22,"granted_unit":"","pending":false,"item":"","bonus":[]}]
	var details: Array[String] = ["+22 copies in the pool · free Horsea on your bench · + Heart Scale","+22 copies in the pool · free Horsea waits for a bench slot · + Heart Scale","+22 copies in the pool · free Horsea on your bench · + Heart Scale · Also joined: Treecko","+22 copies in the pool"]
	for i in range(summaries.size()):
		panel.show_result(summaries[i])
		var t: Dictionary = AdditionalPicksPanel.result_texts(summaries[i])
		check(t.title=="Horsea joined the shop" and t.detail==details[i] and panel.result_title.text==t.title and panel.result_detail.text==t.detail and panel.result_portrait.texture!=null,"Result texts")
		check(panel.mode==panel.MODE_RESULT and panel.get_rect()==AdditionalPicksLayout.TOAST,"Toast rect")
		panel.card_buttons[0].pressed.emit()
		panel.advance(NAN)
		panel.advance(-1)
		panel.advance(0)
		check(panel.visible and clicks==[0,1,2],"Invalid result input ignored")
		if i==0:
			panel.advance(2.9)
			check(panel.visible,"Toast before expiry")
			panel.advance(0.2)
		elif i==3:
			var event: InputEventMouseButton = InputEventMouseButton.new()
			event.button_index=MOUSE_BUTTON_LEFT
			event.pressed=true
			panel._gui_input(event)
		else:
			panel.advance(3.0)
		check(not panel.visible and panel.mode==panel.MODE_NONE and closes.size()==i+1,"Toast closes once")
		panel.close()
		check(closes.size()==i+1,"Idempotent closing")
	panel.card_buttons[0].pressed.emit()
	check(clicks==[0,1,2],"Closed click ignored")
	model.reset(6002)
	for stage in STAGES:
		model.begin(stage,economy)
		model.pick(0)
		badge.render(model)
		check(badge.title_label.text=="Additional picks %d/3" % model.history.size(),"Badge history")
		for i in range(6):
			check(badge.chips[i].visible==(i<model.unlocked.size()),"Chip visibility")
			if i<model.unlocked.size():
				var id: String = model.unlocked[i]
				check(badge.chips[i].tooltip_text=="%s · %s" % [id.capitalize(),HudStyle.rarity_tier(id)] and badge.chip_icons[i].texture!=null,"Chip tooltip and portrait")
	panel.free()
	badge.free()

func _main(mode: int = AdditionalPicksModel.MODE_ON,timers: bool = false,pve: bool = false,carousel: bool = false,withhold: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.additional_picks_mode=mode
	main.carousel_mode=CarouselModel.MODE_ON if carousel else CarouselModel.MODE_OFF
	main.pve_mode=PveModel.MODE_ON if pve else PveModel.MODE_OFF
	main.area_selection_enabled=false
	main.phase_timers_mode=StageTimerModel.MODE_ON if timers else StageTimerModel.MODE_OFF
	if withhold:
		var cfg: Dictionary = config.duplicate(true)
		cfg.withhold_candidates=true
		main.additional_picks_config=cfg
	root.add_child(main)
	main.set_process(false)
	main.board.place_unit("pikachu",3,3)
	return main

func _win(main) -> void:
	for e in main.combat.entities:
		if e.team==1:
			e.hp=0
	main.advance_fight(20)
	check(main.combat.finished and main.combat.result=="WIN","Forced win")

func _reach(main, stage: int) -> void:
	main.economy.round_number=stage-1
	main.start_fight()
	_win(main)
	main.end_fight()
	check(main.economy.round_number==stage,"Reached stage "+str(stage))

func _scan(node: Node, rects: Dictionary) -> void:
	if node.name in ["AdditionalPicksPanel","AdditionalPicksBadge"]:
		return
	if node is Control and (node as Control).is_visible_in_tree():
		var r: Rect2 = (node as Control).get_global_rect()
		if r.size.x<1800 and r.size.y<1000 and r.has_area():
			rects[str(node.get_path())]=r
	for child in node.get_children():
		_scan(child,rects)

func _hud_rects(node: Node, rects: Array[Rect2]) -> void:
	if node is Control:
		rects.append((node as Control).get_rect())
	for child in node.get_children():
		_hud_rects(child,rects)

func _main_checks() -> void:
	var old_rects: Array[Rect2] = []
	for mode in [AdditionalPicksModel.MODE_AUTO,AdditionalPicksModel.MODE_OFF]:
		var main = _main(mode,true)
		check(main.additional_picks==null and main.get_node_or_null("AdditionalPicksPanel")==null and main.get_node_or_null("AdditionalPicksBadge")==null,"Gate off")
		check(not main.begin_additional_picks(5) and main.additional_pick(0)=="" and main.additional_picks_skip().is_empty(),"Gate off APIs")
		check("additional_picks" not in main.stage_timer.pause_reasons(),"Gate off pause")
		var count: int = main.inventory.items.size()
		_reach(main,5)
		check(main.inventory.items.size()==count+1 and not main.is_additional_picks_open(),"Legacy reward")
		main.shop._return_offers()
		var baseline: ShopModel = ShopModel.new(main.board.model,1)
		check(main.shop.pool==baseline.pool,"Legacy pool")
		main.board.place_unit("bulbasaur",4,3)
		old_rects.clear()
		_hud_rects(main.hud,old_rects)
		main.free()
	var main = _main(AdditionalPicksModel.MODE_ON,true,true,true)
	main.board.place_unit("bulbasaur",4,3)
	check(main.begin_additional_picks(5),"Live scan panel open")
	var rects: Dictionary = {}
	_scan(main,rects)
	for key in rects:
		var rect: Rect2 = rects[key]
		check(not rect.intersects(AdditionalPicksLayout.PANEL) and not rect.intersects(AdditionalPicksLayout.BADGE),"Live rect "+key)
	var new_rects: Array[Rect2] = []
	_hud_rects(main.hud,new_rects)
	check(new_rects==old_rects,"HUD layout unchanged")
	check(main.stage_timer.is_paused() and "additional_picks" in main.stage_timer.pause_reasons(),"Offer pauses timer")
	var remaining: float = main.stage_timer.remaining
	main.advance_phase_timer(10)
	check(main.stage_timer.remaining==remaining and not main.ready_now(),"Paused countdown and Ready")
	main._on_pick_expired()
	check(main.combat==null and main.is_additional_picks_open(),"Expiry blocked")
	main.additional_pick(1)
	check(not main.stage_timer.is_paused() and main.stage_timer.remaining==remaining,"Resumed countdown")
	main.start_fight()
	check(main.combat!=null,"Fight resumes")
	main.free()
	# Both complete sequences use the same RNG stream without consuming peek draws.
	for forced in [false,true]:
		main=_main()
		var expected: Array = []
		if forced:
			expected=[
				[["machop:never_melt_ice","omanyte:miracle_seed","horsea:twisted_spoon"],0,"machop",["machop","treecko"],3738630228],
				[["abra:heart_scale","larvitar:magnet","bulbasaur:never_melt_ice"],2,"bulbasaur",["machop","treecko","bulbasaur"],2353044050],
				[["gible:miracle_seed","gastly:fossil_stone","timburr:twisted_spoon"],2,"timburr",["machop","treecko","bulbasaur","timburr"],2619499755]]
		else:
			expected=[
				[["machop:never_melt_ice","omanyte:miracle_seed","horsea:twisted_spoon"],1,"omanyte",["omanyte","treecko"],306574644],
				[["abra:magnet","larvitar:miracle_seed","bulbasaur:never_melt_ice"],0,"abra",["omanyte","treecko","abra"],3971005168],
				[["timburr:never_melt_ice","gible:miracle_seed","gastly:black_glasses"],2,"gastly",["omanyte","treecko","abra","gastly"],503299370]]
		for j in range(3):
			var stage: int = STAGES[j]
			_reach(main,stage)
			check(main.is_additional_picks_open() and main.additional_picks.stage==stage and not main.begin_additional_picks(stage),"Stage opens once")
			var row: Array = expected[j]
			var strings: Array[String] = []
			for offer in main.additional_picks.offers:
				strings.append("%s:%s" % [offer.species,offer.item])
				check(offer.species not in main.additional_picks.unlocked,"Previously unlocked excluded")
			check(strings==row[0],"Main golden offers")
			var index: int = int(row[1])
			var offer: Dictionary = main.additional_picks.offers[index].duplicate(true)
			var before: Dictionary = main.shop.pool.duplicate()
			var items: int = main.inventory.items.size()
			var units: int = main.board.model.units.size()
			if forced:
				if j==0:
					main.hud.phase_changed.emit("FIGHT")
				else:
					main.start_fight()
			else:
				main.additional_picks_panel.card_buttons[index].pressed.emit()
			var summary: Dictionary = main.last_additional_summary
			check(summary.species==row[2] and summary.index==index and summary.reason==("forced" if forced else "pick"),"Main golden pick")
			check(summary.item==offer.item and main.inventory.items.size()==items+1 and main.inventory.items.back()==offer.item,"Grant component")
			check(main.additional_picks.unlocked==row[3] and main.additional_picks.chosen.size()==j+1,"Main unlock sequence")
			var state_before: int = main.additional_picks.rng.state
			check(main.additional_picks.rng.randi()==int(row[4]),"Main next RNG golden")
			main.additional_picks.rng.state=state_before
			check(int(main.shop.pool[offer.species])==int(before[offer.species])+int(offer.copies) and int(summary.pool_after)==int(main.shop.pool[offer.species]),"Chosen pool increase without grant cost")
			if j==0:
				check(int(main.shop.pool.treecko)==int(before.treecko)+22 and summary.bonus.size()==1,"Bots' share")
			else:
				check(summary.bonus.is_empty(),"No bot share")
			var granted: UnitData = main.board.model.get_unit(str(summary.granted_unit))
			check(granted!=null and granted.stars==1 and granted.position_y==0 and main.board.model.units.size()==units+1 and not summary.pending,"Free bench unit")
			check(summary.granted_item==offer.item and summary.inventory_size==items+1,"Summary fields")
			check(main.additional_picks_badge.title_label.text=="Additional picks %d/3" % (j+1),"Badge update")
			check(not main.is_additional_picks_open() and main.additional_pick(0)=="" and main.additional_picks_skip().is_empty(),"No double reward")
			if forced:
				check(main.combat!=null and not main.additional_picks_panel.visible,"Auto-pick starts fight")
				main.end_fight()
			else:
				check(main.additional_picks_panel.mode=="result","Confirmation")
				main.additional_picks_panel.advance(3)
				check(not main.additional_picks_panel.visible,"Confirmation timeout")
		main.free()
	# Full bench and overflow, then a sale drains the queue.
	main=_main()
	while main.shop.bench_slot()>=0:
		var x: int = main.shop.bench_slot()
		main.board.model.add_unit(UnitData.new("geodude#%d"%x,"Geodude","Common",1,x,0))
	main.board.refresh()
	while main.inventory.items.size()<main.inventory.capacity:
		main.inventory.give_back("magnet")
	check(main.begin_additional_picks(5),"Full bench offer")
	check(main.additional_pick(1)=="omanyte" and main.additional_pending_units()==["omanyte"] and main.last_additional_summary.pending,"Pending grant")
	check(main.inventory.items.size()==11 and main.item_dock.overflow_badge.text=="+1","Overflow component")
	var pending: Array[String] = main.additional_pending_units()
	pending.clear()
	check(main.additional_pending_units()==["omanyte"],"Pending copy")
	main.board.model.sell("squirtle")
	main.board.refresh()
	check(main.additional_pending_units().is_empty() and main.board.model.get_unit("omanyte")!=null,"Sale retries pending")
	main.free()
	main=_main()
	main.begin_additional_picks(5)
	main.additional_pick(1)
	main.board.model.gold=99
	for i in range(2):
		main.shop.slots[0]="omanyte"
		check(main.shop.buy(0),"Unlocked unit purchasable")
	var merged: UnitData
	for u in main.board.model.units.values():
		if u.id.split("#")[0]=="omanyte" and u.stars==2:
			merged=u
	check(merged!=null,"Copies merge")
	if merged!=null:
		main.unit_detail.show_unit(merged,Rect2(650,450,75,75))
		check(main.unit_detail.is_open(),"Merged unit inspectable")
	main.free()
	main=_main()
	for stage in [4,6,7,9,10,12]:
		check(not main.begin_additional_picks(stage),"Reject nonstage")
	main.economy.round_number=4
	main.start_fight()
	check(not main.begin_additional_picks(5),"Fight blocks offer")
	main.end_fight()
	check(not main.is_additional_picks_open() and main.economy.round_number==4,"Cancelled fight")
	main.lobby.game_over=true
	check(not main.begin_additional_picks(5),"Game over blocks offer")
	main.free()
	main=_main(AdditionalPicksModel.MODE_ON,false,false,true)
	_reach(main,4)
	check(main.is_carousel_open() and not main.begin_additional_picks(5),"Carousel blocks offer")
	main.carousel_skip()
	_reach(main,5)
	check(main.is_additional_picks_open() and not main.is_carousel_open(),"Carousel then offer")
	main.free()
	main=_main(AdditionalPicksModel.MODE_ON,false,true)
	_reach(main,4)
	check(main.pve_panel.visible and main.pve_panel.mode=="toast","PvE toast visible")
	_reach(main,5)
	check(main.is_additional_picks_open() and not main.pve_panel.visible,"Offer closes PvE toast")
	main.free()
	main=_main(AdditionalPicksModel.MODE_ON,false,true)
	main.pve.begin_stage(2)
	main.pve.resolve("WIN",main.inventory)
	main.pve_panel.show_choice("PvE reward",main.pve.choice_options)
	check(main.pve.has_open_choice(),"PvE choice open")
	var old_items: int = main.inventory.items.size()
	check(main.begin_additional_picks(5) and not main.pve.has_open_choice() and main.inventory.items.size()==old_items+1 and not main.pve_panel.visible,"PvE choice auto-selected")
	main.free()
	main=_main()
	main.area_selection_enabled=true
	main.area.begin_selection(1)
	check(not main.begin_additional_picks(5),"Area blocks offer")
	main.area.pick_offer(0)
	if main.area.is_open():
		main.area.pick_starter(0)
	main.shop.regional_species.clear()
	check(main.begin_additional_picks(5),"Area selected")
	main.additional_pick(1)
	for id in main.area.regional_species(true):
		check(main.shop.regional_species.has(id),"Regional refresh "+id)
	main.free()
	main=_main(AdditionalPicksModel.MODE_ON,false,false,false,true)
	for id in CANDIDATES:
		check(int(main.shop.pool[id])==0,"Withheld "+id)
	main.board.model.set_level(9)
	var safe: bool = true
	for i in range(300):
		main.shop.roll_all()
		for id in main.shop.slots:
			safe=safe and id not in CANDIDATES
	check(safe,"300 initial withheld rolls")
	main.shop._return_offers()
	main.begin_additional_picks(5)
	main.additional_pick(1)
	check(main.shop.pool.omanyte==13 and main.shop.pool.treecko==22 and main.shop.pool.horsea==0 and main.shop.pool.machop==0,"Withheld unlock exact amounts")
	main.additional_picks.unlocked.assign(AdditionalPicksData.candidates(config,8))
	check(not main.begin_additional_picks(8),"All candidates unlocked")
	main.free()
	var probe = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var probe_script: Script = ReloadProbe
	probe.set_script(probe_script)
	probe.area_selection_enabled=false
	probe.additional_picks_mode=AdditionalPicksModel.MODE_ON
	root.add_child(probe)
	probe.new_game()
	check(bool(probe.reload_called),"New game reload hook")
	probe.free()

func _pins() -> void:
	var pins: Dictionary = {
		"data/areas.json":"9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
		"data/bots.json":"17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"data/combat_stats.json":"652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
		"data/economy.json":"78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
		"data/emeras.json":"05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
		"data/evolution.json":"34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
		"data/items.json":"7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"data/lobby.json":"dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"data/pve_stages.json":"dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
		"data/stages.json":"c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
		"data/synergies.json":"57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
		"scripts/area_model.gd":"3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
		"scripts/board_model.gd":"430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
		"scripts/combat_data.gd":"17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
		"scripts/combat_model.gd":"e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
		"scripts/combat_view.gd":"f9b084ac911b9379e16809c720dc0c5a52791dff481edc4835fe716f2e037c6a",
		"scripts/economy_model.gd":"614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
		"scripts/hud.gd":"bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
		"scripts/hud_layout.gd":"bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"scripts/inventory_model.gd":"657f79e837d0a4310fffef62cef0b13d47e5a7a8ee004ecc2b65bf45f428904d",
		"scripts/item_data.gd":"cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
		"scripts/lazy_team.gd":"9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
		"scripts/lobby_data.gd":"5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
		"scripts/lobby_model.gd":"13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"scripts/stage_timer_model.gd":"0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
		"scripts/stages_data.gd":"bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
		"scripts/timer_layout.gd":"0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
		"scripts/unit_data.gd":"2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
		"tests/test_area.gd":"c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
		"tests/test_board.gd":"1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
		"tests/test_bots.gd":"05c02973caddb7d65ec7f367d5a64684f471e7af03bab9fcabbe7f2a205d7453",
		"tests/test_combat.gd":"c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
		"tests/test_emera.gd":"55db15008b9d0ac55ce4a666505875bc85b4703bac643750c3f1bb5aa31e8634",
		"tests/test_items.gd":"14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
		"tests/test_layout.gd":"0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
		"tests/test_merge.gd":"97cc1f67ab783175362f4a553fdcacfd75abdbd64becc4561a24a68dbb1a5d9a",
		"tests/test_movement_anim.gd":"90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
		"tests/test_roster_evolve.gd":"ebe4b05f64b89dcf481606768062e1b8f6c066bcfbdb81daabf75990263b8cd6",
		"tests/test_shop.gd":"eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
		"tests/test_synergy.gd":"3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
		"tests/test_timers.gd":"08f4083fecd94158d5281618d272b7ddeb99553f057ad5eda3c0418dd85dbd6c",
		"tests/test_ui_polish.gd":"5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"tests/test_unit_detail.gd":"a2440dd373437b3d8c995b32649c39030b1dd08854e0061ba1d6018f7ac104e5",
		"data/carousel.json":"b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
		"project.godot":"a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
		"scenes/main.tscn":"71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
		"scenes/unit.tscn":"de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
		"scripts/area_data.gd":"e901a6080b56932d16430a37234969027b5078dbe10c70e8557868097d0dd793",
		"scripts/area_picker_view.gd":"302d3b96fea7c2be34728c8e763a877a980fbfa56ccba9ace0eaf3c291e1862c",
		"scripts/atlas_panel.gd":"68c970b9628d4687243c0b87ef511421b7674b8cd747d6215fa2ac384db63354",
		"scripts/board_view.gd":"857bebcc37ba0dc4986207b389712c9aa7fb1c3fffe8bf82ec13a7d6b9a96362",
		"scripts/bot_data.gd":"78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
		"scripts/combat_entity.gd":"14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
		"scripts/economy_data.gd":"13527c8adad710299f709786f65d17ece5091f50f774cc7bf2aef2247df49c44",
		"scripts/emera_data.gd":"bee5c6c74a611f20b4b569a08d473904c244283c8266845af94f0ee51bd3cc22",
		"scripts/emera_model.gd":"a1b7f971e763936340092c6862760045e676d24e3396a6f6d8f35a85beba6817",
		"scripts/emera_orb.gd":"6588b07c3d8f18608661c0bd4f0803dede73b448cf066833aa87a51e1b12d6e2",
		"scripts/evolution_data.gd":"d26337e78037c587ca921b43eecb42dad8612e5aa62eaa9531403f2be80448b4",
		"scripts/game_over_view.gd":"048c025e7b32ecfc203c7f3226809c8c1e1f708ab983fa7e59b772e7401b63c0",
		"scripts/hud_style.gd":"d8577262c01bb82a3b5d780b42478142d53d60440e0ba9a7a2b54d3785db2d47",
		"scripts/item_dock.gd":"328d481877589acb83d9000a1e1bdfeb81ff69e5e3d1367748569c05631fa902",
		"scripts/item_icons.gd":"48d975e94da4e200bf16a4af2343d8ef498a2723203846a8c630c412d337a469",
		"scripts/item_tooltip.gd":"35fbc271414b2018e1d5151f837d0a5f89e7788b620696ce5dadf4e62c841248",
		"scripts/merge_model.gd":"a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
		"scripts/pve_data.gd":"ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
		"scripts/pve_layout.gd":"38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
		"scripts/pve_model.gd":"2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
		"scripts/pve_reward_panel.gd":"1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
		"scripts/sell_zone.gd":"35efa0c2f4057a637e912b67b434347fa8b1827b5d73be88e442bac4900f0461",
		"scripts/shop_model.gd":"ec124b7c6d6068b25d73b350156555ec4c6330367bb527e08f23e207cdb9e80b",
		"scripts/shop_view.gd":"399eeda008054039ea806e00d80dccd27a53ac91aa1914cd808f23c2e5c0726c",
		"scripts/sprite_animator.gd":"6db2abab7394f2fca83f5bbfdd8423b83ab617477414e594b2799798ad912e1f",
		"scripts/star_badge.gd":"68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
		"scripts/synergy_model.gd":"0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
		"scripts/synergy_panel.gd":"37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
		"scripts/unit_detail_panel.gd":"be97c6d14e41297614c5f64b675064abf2d1a0dbbd9b186940be5223f4356b25",
		"scripts/unit_view.gd":"6273fc37261a8adb7a569cc83cef4581053577ce6e3aaafadb61cd7e753ea6a7",
		"tests/test_pve.gd":"07ca542100525d401f8638724537fbe29f5d82e717650b6b01d60e549d464aed",
		"scripts/carousel_data.gd":"99e9006fa286d44721943fe73356c9492df4487a73a59b696225d443af3aa20a",
		"scripts/carousel_layout.gd":"d87f6d2cca0e934e74e76f6bd05aed8d98803672972ba138a67781f6180d7527",
		"scripts/carousel_model.gd":"fba6eeb1fa6808bb49b4fe4fe1206302f09487e036272fb88d76f8b3153bc823",
		"scripts/carousel_view.gd":"c50247d9fbb0d9eefe37ae365f022398c5cac4eef2b9773771588ae918770ee8",
		"tests/test_carousel.gd":"15076025eb73533e8a4fb9f052c05310eefb4ea06c84a61d92b02cb9f4b14dc9",
		"data/additional_picks.json":"0edcb1327df0f642dc606cb7b6b0c5cdc6fbb80813c0aebe338dd19fdd827641",
	}
	for path in pins:
		check(FileAccess.get_sha256("res://"+path)==pins[path],"SHA-256 "+path)
	check(FileAccess.file_exists("res://scripts/additional_picks_data.gd"),"New data file")
	check(FileAccess.file_exists("res://scripts/additional_picks_model.gd"),"New model file")
	check(FileAccess.file_exists("res://scripts/additional_picks_layout.gd"),"New layout file")
	check(FileAccess.file_exists("res://scripts/additional_picks_panel.gd"),"New panel file")
	check(FileAccess.file_exists("res://scripts/additional_picks_badge.gd"),"New badge file")
	check(FileAccess.file_exists("res://tests/test_additional_picks.gd"),"New test file")
