extends SceneTree

var passed: int = 0
var failed: int = 0
var config: Dictionary
const STAGES = [4,12,17,22,27,34]
const ORDER12 = ["bot_d","bot_a","bot_f","bot_b","bot_e","self","bot_g","bot_c"]
const ORDER4 = ["self","bot_d","bot_a","bot_f","bot_b","bot_e","bot_g","bot_c"]
const FLOW1 = "heart_scale,black_glasses,charcoal,never_melt_ice,heart_scale,never_melt_ice,mystic_water,fossil_stone,black_glasses,miracle_seed"
const FLOW2 = "twisted_spoon,mystic_water,miracle_seed,charcoal,magnet,mystic_water,never_melt_ice,heart_scale,charcoal"

class ReloadProbe extends "res://scripts/main.gd":
	var reload_called: bool = false
	func _reload_scene() -> void:
		reload_called = true

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func _run() -> void:
	root.size = Vector2i(1920,1080)
	root.content_scale_size = Vector2i(1920,1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	_pins()
	config = CarouselData.load_config()
	check(not config.is_empty() and CarouselData.validate(config),"Valid carousel data")
	if config.is_empty():
		quit(1)
		return
	_data()
	_rolls()
	_order()
	_flow()
	_layout()
	await _view()
	_main_checks()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func _entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lives: Array[int] = [70,40,70,100,20,70,55,90]
	var levels: Array[int] = [5,3,4,6,2,5,4,7]
	var ids: Array[String] = ["self","bot_a","bot_b","bot_c","bot_d","bot_e","bot_f","bot_g"]
	for i in range(8):
		out.append({"id":ids[i],"name":"Trainer" if i == 0 else ids[i],"species":"pikachu","life":lives[i],"level":levels[i],"index":i,"is_self":i==0})
	return out

func _ids(entries: Array) -> Array[String]:
	var out: Array[String] = []
	for e in entries:
		out.append(str(e.id))
	return out

func _data() -> void:
	check(CarouselData.stage_ids(config)==STAGES,"Stage ids")
	var timeline: Array[int] = []
	for s in StagesData.load_config().carousel_stages:
		timeline.append(int(s))
	check(timeline==STAGES,"Timeline matches")
	var sizes: Dictionary = {"components":8,"fossil_extra":1,"crafted":45,"crafted_no_stones":36,"stones":9}
	for key in sizes:
		var pool: Array[String] = CarouselData.pool(config,key)
		var sorted: Array[String] = pool.duplicate()
		sorted.sort()
		check(pool.size()==int(sizes[key]) and pool==sorted,"Pool size and sort "+key)
		for id in pool:
			check(ItemData.has_item(id) and pool.count(id)==1 and (ItemData.is_component(id) if key in ["components","fossil_extra"] else ItemData.is_crafted(id)),"Pool identity "+id)
			check("silk_scarf" not in ItemData.recipe_of(id) and id!="silk_scarf","Scarf excluded")
	var stones: Array[String] = []
	for id in CarouselData.pool(config,"crafted"):
		if str(ItemData.get_item(id).get("effect_status",""))=="type_grant":
			stones.append(id)
	# Type-grant items in this roster have the same stone partition.
	check(stones==CarouselData.pool(config,"stones"),"Type-grant partition")
	var pve: Dictionary = PveData.load_config()
	check(CarouselData.pool(config,"crafted")==PveData.pool(pve,"crafted_with_stones"),"Crafted PvE parity")
	check(CarouselData.pool(config,"crafted_no_stones")==PveData.pool(pve,"crafted"),"Plain PvE parity")
	check(float(config.ring.rotation_rad_per_second)==CarouselLayout.ROTATION_SPEED and float(config.timing.result_seconds)==CarouselLayout.RESULT_SECONDS and CarouselData.max_ring_items(config)==CarouselLayout.MAX_ITEMS,"Data layout contract")
	for s in range(41):
		check(CarouselData.is_carousel_stage(config,s)==(s in STAGES),"Stage gate "+str(s))
		check(CarouselData.is_crafted_stage(config,s)==(s>=20),"Crafted threshold")
	for alive in range(1,9):
		for s in STAGES:
			check(CarouselData.item_count(config,s,alive)==clampi(alive+3,5,9)+(1 if s>=20 else 0),"Item count")
			check(CarouselData.duration(config,s,alive)==(16.0 if s==4 else 16.0+2*alive),"Duration")
	var mutations: Array[Dictionary] = [
		{"p":["version"],"v":2},{"p":["version"],"v":"1"},{"p":["stages"],"v":[]},
		{"p":["stages"],"v":[4,4]},{"p":["stages"],"v":[12,4]},{"p":["stages"],"v":["4"]},
		{"p":["stages"],"v":[0]},{"p":["stages"],"v":[4.5]},{"p":["timing","base_seconds"],"v":0},
		{"p":["timing","base_seconds"],"v":121},{"p":["timing","per_alive_seconds"],"v":-1},
		{"p":["timing","flat_first_stage"],"v":1},{"p":["timing","bot_step_seconds"],"v":0},
		{"p":["timing","result_seconds"],"v":11},{"p":["timing","low_seconds"],"v":31},
		{"p":["ring","direction"],"v":2},{"p":["ring","rotation_rad_per_second"],"v":0},
		{"p":["items","min_count"],"v":10},{"p":["items","max_count"],"v":0},
		{"p":["items","max_attempts"],"v":0},{"p":["items","max_stones"],"v":-1},
		{"p":["items","crafted_extra"],"v":4},{"p":["items","fossil_chance"],"v":1.5},
		{"p":["pools","components"],"v":[]},{"p":["pools","components"],"v":["magnet","magnet"]},
		{"p":["pools","components"],"v":["unknown"]},{"p":["pools","components"],"v":["silk_scarf"]},
		{"p":["pools","crafted"],"v":["magnet"]},{"p":["pools","stones"],"v":["kings_rock"]},
		{"p":["pools","crafted_no_stones"],"v":["kings_rock"]},{"p":["pools","extra"],"v":["magnet"]},
		{"p":["rules","bots_receive_items"],"v":true},{"p":["rules","player_timeout"],"v":"none"}
	]
	for mutation in mutations:
		var copy: Dictionary = config.duplicate(true)
		var path: Array = mutation.p
		var cursor: Variant = copy
		for i in range(path.size()-1):
			cursor=cursor[path[i]]
		cursor[path.back()]=mutation.v
		check(not CarouselData.validate(copy),"Invalid "+str(path))
	var missing: Dictionary = config.duplicate(true)
	missing.pools.erase("stones")
	check(not CarouselData.validate(missing),"Missing pool")
	for v in [null,[],{},3,"x"]:
		check(not CarouselData.validate(v),"Invalid root")
	check(CarouselData.load_config("res://missing_carousel.json").is_empty(),"Missing config")

func _rolls() -> void:
	var rows: Array = [
		[1,4,8,1579087375,"charcoal,charcoal,never_melt_ice,black_glasses,fossil_stone,magnet,mystic_water,mystic_water,magnet,miracle_seed"],
		[1,12,5,2543241777,"charcoal,black_glasses,charcoal,magnet,mystic_water,miracle_seed,fossil_stone,magnet,mystic_water"],
		[1,17,8,1579087375,"charcoal,charcoal,never_melt_ice,black_glasses,fossil_stone,magnet,mystic_water,mystic_water,magnet,miracle_seed"],
		[1,22,8,2543241777,"wide_lens,moon_stone,flame_orb,gracidea_flower,kings_rock,ice_stone,upgrade,poke_doll,choice_specs,scope_lens"],
		[1,27,2,1113503278,"wide_lens,kings_rock,choice_specs,ice_stone,flame_orb,moon_stone"],
		[1,34,8,2543241777,"wide_lens,moon_stone,flame_orb,gracidea_flower,kings_rock,ice_stone,upgrade,poke_doll,choice_specs,scope_lens"],
		[7,4,2,162518773,"twisted_spoon,miracle_seed,mystic_water,charcoal,magnet,fossil_stone"],
		[7,34,5,3706151100,"razor_fang,power_lens,wonder_box,assault_vest,scope_lens,aqua_egg,upgrade,poke_doll,razor_claw"],
		[42,12,8,231587883,"magnet,black_glasses,heart_scale,black_glasses,fossil_stone,charcoal,charcoal,miracle_seed,miracle_seed,twisted_spoon"],
		[42,22,3,4025794437,"old_amber,star_dust,max_revive,soul_dew,ice_stone,punching_glove,reaper_cloth"]
	]
	var m: CarouselModel = CarouselModel.new(1,config)
	for row in rows:
		m.reset(int(row[0]))
		var ids: Array[String] = m.roll_items(int(row[1]),int(row[2]))
		check(",".join(ids)==str(row[4]),"Golden roll "+str(row.slice(0,3)))
		check(m.rng.randi()==int(row[3]),"Golden next RNG")
	var components: Array[String] = CarouselData.pool(config,"components")
	var crafted: Array[String] = CarouselData.pool(config,"crafted")
	var stones: Array[String] = CarouselData.pool(config,"stones")
	var fossil: int = 0
	var varied: bool = false
	var first: Array[String] = []
	for seed in range(1,1001):
		m.reset(seed)
		var ids: Array[String] = m.roll_items(4,8)
		if "fossil_stone" in ids:
			fossil+=1
		if seed==1:
			first=ids
		elif seed<=20:
			varied=varied or first!=ids
	check(fossil==816,"Fossil exact seeded frequency")
	check(varied,"Seeds vary")
	for s in STAGES:
		var valid: bool = true
		for seed in range(1,201):
			m.reset(seed)
			var alive: int = 1+seed%8
			var ids: Array[String] = m.roll_items(s,alive)
			var count: int = m.item_count(s,alive)
			var stone_count: int = 0
			valid=valid and ids.size()==count+(1 if "fossil_stone" in ids else 0)
			for id in ids:
				if s<20:
					valid=valid and (id in components or id=="fossil_stone") and ids.count(id)<=3
				else:
					valid=valid and id in crafted and ids.count(id)<=3
				if id in stones:
					stone_count+=1
			valid=valid and stone_count<=3
		check(valid,"200 seeded draws stage "+str(s))
	for seed in [3,10,30]:
		m.reset(seed)
		var count: int = 0
		for id in m.roll_items(22,8):
			if id in stones:
				count+=1
		check(count==3,"Stone cap golden "+str(seed))
	for seed in range(1,21):
		m.reset(seed)
		var twin: CarouselModel = CarouselModel.new(seed,config)
		check(m.roll_items(22,8)==twin.roll_items(22,8) and m.rng.randi()==twin.rng.randi(),"Independent deterministic RNG")

func _order() -> void:
	var m: CarouselModel = CarouselModel.new(11,config)
	var entries: Array[Dictionary] = _entries()
	check(_ids(m.turn_order(entries,12))==ORDER12,"HP order golden")
	check(_ids(m.turn_order(entries,4))==ORDER4,"Stage four first")
	check(_ids(entries)==["self","bot_a","bot_b","bot_c","bot_d","bot_e","bot_f","bot_g"],"Input unmodified")
	for e in entries:
		e.life=100
		e.level=2
	check(_ids(m.turn_order(entries,12))==["bot_g","bot_f","bot_e","bot_d","bot_c","bot_b","bot_a","self"],"All equal index descending")
	for e in entries:
		e.erase("index")
	check(_ids(m.turn_order(entries,12))==["bot_g","bot_f","bot_e","bot_d","bot_c","bot_b","bot_a","self"],"Missing index fallback")
	for n in range(1,9):
		var slice: Array = entries.slice(0,n)
		var ordered: Array[Dictionary] = m.turn_order(slice,12)
		check(ordered.size()==n and bool(ordered.back().is_self),"Self last ties")
		check(bool(m.turn_order(slice,4)[0].is_self),"Self first stage 4")

func _flow() -> void:
	var m: CarouselModel = CarouselModel.new(11,config)
	var calls: Array[String] = []
	m.started.connect(func(_stage: int,_items: Array): calls.append("started"))
	m.turn_changed.connect(func(id: String,_self: bool): calls.append(id))
	m.item_claimed.connect(func(p: Dictionary): calls.append(str(p.item)))
	m.finished.connect(func(_r: Dictionary): calls.append("finished"))
	check(m.pick(0)=="" and m.last_reject=="inactive","Inactive reject")
	check(not m.begin(5,_entries()) and not m.begin(12,[]),"Invalid begin")
	check(m.begin(12,_entries()),"FLOW1 begin")
	check(not m.begin(4,_entries()),"Active begin rejected")
	var ids: Array[String] = []
	for i in range(m.items.size()):
		ids.append(m.item_id(i))
	check(",".join(ids)==FLOW1 and m.total==32 and m.countdown_text()=="32s" and m.fraction()==1.0,"FLOW1 initial")
	check(m.turns_before_player()==5 and m.status_text()=="bot_d is choosing... (5 before you)","Initial order text")
	check(m.pick(0)=="" and m.last_reject=="not_your_turn","Bot turn rejection")
	for dt in [0.0,-1.0,NAN,INF]:
		check(m.advance(dt).is_empty() and m.elapsed==0.0,"Invalid time")
	var events: Array[Dictionary] = m.advance(0.75)
	check(events.size()==1 and int(events[0].item_index)==6 and m.turn==1,"First bot")
	events=m.advance(3.0)
	check(events.size()==4 and m.is_player_turn() and m.turns_before_player()==0 and m.status_text()=="Your turn: pick an item","Four bots then player")
	check(m.pick(2)=="" and m.last_reject=="taken","Taken rejected")
	for index in [-1,10]:
		check(m.pick(index)=="" and m.last_reject=="bad_index","Invalid index")
	check(m.pick(0)=="heart_scale" and m.last_reject=="" and m.player_has_picked(),"Manual pick")
	check(m.status_text()=="bot_g is choosing...","After self text")
	check(m.advance(0.75).size()==1 and m.advance(0.75).size()==1,"Final two bots")
	var r: Dictionary = m.result()
	check(m.is_done() and r.reason=="complete" and r.player_item=="heart_scale" and not bool(r.player_auto),"FLOW1 result")
	check(r.leftover==["heart_scale","black_glasses"] and int(r.player_item_index)==0 and r.elapsed==5.25,"FLOW1 leftover")
	var expected: Array[int] = [6,9,1,7,2,0,3,5]
	for i in range(8):
		var p: Dictionary = r.picks[i]
		check(str(p.player_id)==ORDER12[i] and int(p.item_index)==expected[i] and p.item==ids[expected[i]] and not bool(p.auto),"FLOW1 exact pick "+str(i))
	check(m.rng.randi()==3233429870,"FLOW1 next RNG")
	check(calls.size()==18 and calls[0]=="started" and calls.back()=="finished","Signal count")
	check(m.history.size()==1 and m.finish_now().is_empty(),"Finished once")
	var carry: CarouselModel = CarouselModel.new(11,config)
	carry.begin(12,_entries())
	check(carry.advance(3.75).size()==5 and carry.turn==5 and carry.step_elapsed==0,"Carry-over")
	check(carry.pick(0)=="heart_scale","Carry same self item")
	carry.advance(1.5)
	check(carry.result()==r,"Carry same result")
	for reason in ["timeout","forced"]:
		m.reset(5)
		m.begin(4,_entries())
		ids.clear()
		for i in range(m.items.size()):
			ids.append(m.item_id(i))
		check(",".join(ids)==FLOW2,"FLOW2 items")
		if reason=="timeout":
			check(m.advance(16.0).size()==8,"Timeout makes every pick")
		else:
			m.finish_now()
		r=m.result()
		check(r.reason==reason and bool(r.player_auto) and r.player_item=="mystic_water","FLOW2 reason")
		expected.assign([5,2,3,7,8,0,1,4])
		for i in range(8):
			var p: Dictionary = r.picks[i]
			check(int(p.item_index)==expected[i] and p.player_id==ORDER4[i] and p.item==ids[expected[i]] and bool(p.auto)==(i==0),"FLOW2 exact pick")
		check(m.rng.randi()==651521064,"FLOW2 next RNG")
	m.reset(11)
	m.begin(12,_entries())
	m.remaining=0.1
	check(m.advance(0.1).size()==8 and m.result().reason=="timeout" and bool(m.result().player_auto),"Timeout from bot turn")
	m.reset(11)
	m.begin(12,_entries())
	m.advance(28.0)
	check(m.is_player_turn() and m.is_low() and m.countdown_text()=="4s" and is_equal_approx(m.fraction(),0.125),"Low countdown")
	m.advance(4.0)
	check(m.result().reason=="timeout" and m.result().player_auto,"Timeout after bots")
	for n in range(1,9):
		m.reset(9)
		m.begin(22,_entries().slice(0,n))
		r=m.finish_now()
		check(r.picks.size()==n and r.leftover.size()+n==r.items.size(),"Every participant picks")
		var used: Array[int] = []
		for p in r.picks:
			var index: int = int(p.item_index)
			check(index not in used and m.owner_of(index)==str(p.player_id),"Unique ownership")
			used.append(index)
		check(m.history.size()==1 and not str(r.player_item).is_empty(),"Player reward recorded")
	m.reset(21)
	var twin: CarouselModel = CarouselModel.new(21,config)
	for stage in [4,12,22]:
		m.begin(stage,_entries())
		twin.begin(stage,_entries())
		check(m.finish_now()==twin.finish_now(),"Continued RNG sequence")
	check(m.history.size()==3,"Three completed rounds")

func _disjoint(rects: Array[Rect2], bounds: Rect2) -> void:
	for i in range(rects.size()):
		check(bounds.encloses(rects[i]),"Local enclosed")
		for j in range(i):
			check(not rects[i].intersects(rects[j]),"Local disjoint")

func _layout() -> void:
	check(CarouselLayout.PANEL==Rect2(648,140,720,600),"Panel")
	check(CarouselLayout.TITLE==Rect2(16,8,500,40) and CarouselLayout.COUNTDOWN_LABEL==Rect2(530,8,174,40),"Header")
	check(CarouselLayout.COUNTDOWN_BAR==Rect2(16,50,688,14) and CarouselLayout.STATUS==Rect2(16,68,688,28),"Bar and status")
	check(CarouselLayout.RING_CENTER==Vector2(360,321) and CarouselLayout.RING_RADIUS==Vector2(290,170) and CarouselLayout.ITEM_SIZE==Vector2(90,90),"Ellipse")
	check(CarouselLayout.INFO==Rect2(190,261,340,120) and CarouselLayout.INFO_NAME==Rect2(8,6,324,34) and CarouselLayout.INFO_STATS==Rect2(8,44,324,44) and CarouselLayout.INFO_RECIPE==Rect2(8,90,324,26),"Info")
	check(CarouselLayout.FEED_FIRST==Vector2(16,542) and CarouselLayout.FEED_CELL==Vector2(84,50) and CarouselLayout.FEED_PITCH==86 and CarouselLayout.FEED_SLOTS==8,"Feed")
	check(CarouselLayout.FEED_PORTRAIT==Rect2(4,9,32,32) and CarouselLayout.FEED_ICON==Rect2(42,5,40,40),"Feed icons")
	var rects: Dictionary = {
		"LEFT_RAIL":HudLayout.LEFT_RAIL,
		"LOGO":HudLayout.LOGO,
		"RAIL_BUTTON":HudLayout.RAIL_BUTTON,
		"EXIT":HudLayout.EXIT,
		"SYNERGIES":HudLayout.SYNERGIES,
		"SYNERGY_ROW":HudLayout.SYNERGY_ROW,
		"STAGE":HudLayout.STAGE,
		"TIMER":HudLayout.TIMER,
		"LIFE":HudLayout.LIFE,
		"GOLD":HudLayout.GOLD,
		"TEAM":HudLayout.TEAM,
		"SHOP":HudLayout.SHOP,
		"ODDS":HudLayout.ODDS,
		"LOCK":HudLayout.LOCK,
		"REFRESH":HudLayout.REFRESH,
		"POOL_TOP":HudLayout.POOL_TOP,
		"POOL_BOTTOM":HudLayout.POOL_BOTTOM,
		"LEVEL":HudLayout.LEVEL,
		"BUY_XP":HudLayout.BUY_XP,
		"XP":HudLayout.XP,
		"ITEM_DOCK":HudLayout.ITEM_DOCK,
		"DEV":HudLayout.DEV,
		"ORB":HudLayout.ORB,
		"ATLAS":HudLayout.ATLAS,
	}
	rects["TIMELINE"]=TimerLayout.TIMELINE
	rects["Bench label"]=Rect2(620,857,120,24)
	for i in range(8):
		rects["player"+str(i)]=HudLayout.player_cell(i)
		rects["hp"+str(i)]=HudLayout.hp_pill(i)
		rects["rail"+str(i)]=HudLayout.rail_button(i)
		rects["bench"+str(i)]=Rect2(Vector2(672+96*i,808)-Vector2(37.5,37.5),Vector2(75,75))
	for i in range(6):
		rects["shop"+str(i)]=HudLayout.card(i)
	for i in range(7):
		rects["synergy"+str(i)]=HudLayout.synergy_row(i)
	check(rects.size()==71,"71 pinned areas")
	for key in rects:
		var r: Rect2 = rects[key]
		check(not CarouselLayout.PANEL.intersects(r),"No overlap "+key)
	check(HudLayout.VIEWPORT.encloses(CarouselLayout.PANEL) and GameOverView.PANEL.encloses(CarouselLayout.PANEL) and CarouselLayout.PANEL.encloses(PveLayout.PANEL),"Panel bounds")
	check(CarouselLayout.PANEL.position.y-TimerLayout.TIMELINE.end.y==13 and HudLayout.ATLAS.position.x-CarouselLayout.PANEL.end.x==24 and CarouselLayout.PANEL.position.x-HudLayout.ITEM_DOCK.end.x==38 and 770.5-CarouselLayout.PANEL.end.y==30.5,"Exact gaps")
	var local: Array[Rect2] = [CarouselLayout.TITLE,CarouselLayout.COUNTDOWN_LABEL,CarouselLayout.COUNTDOWN_BAR,CarouselLayout.STATUS,CarouselLayout.INFO]
	for i in range(8):
		local.append(CarouselLayout.feed_cell(i))
	_disjoint(local,Rect2(Vector2.ZERO,CarouselLayout.PANEL.size))
	_disjoint([CarouselLayout.INFO_NAME,CarouselLayout.INFO_STATS,CarouselLayout.INFO_RECIPE],Rect2(Vector2.ZERO,CarouselLayout.INFO.size))
	_disjoint([CarouselLayout.FEED_PORTRAIT,CarouselLayout.FEED_ICON],Rect2(Vector2.ZERO,CarouselLayout.FEED_CELL))
	for n in range(5,11):
		check(CarouselLayout.item_center(0,n,0).is_equal_approx(Vector2(650,321)),"Initial centre")
		for i in range(n):
			check(CarouselLayout.item_center(i,n,TAU/0.4/n).is_equal_approx(CarouselLayout.item_center((i+1)%n,n,0)),"One slot rotation")
		var valid: bool = true
		for step in range(360):
			var time: float = TAU*step/360.0/0.4
			for i in range(n):
				var r: Rect2 = CarouselLayout.item_rect(i,n,time)
				var d: Vector2 = CarouselLayout.item_center(i,n,time)-CarouselLayout.item_center((i+1)%n,n,time)
				valid=valid and Rect2(25,106,670,430).grow(0.001).encloses(r) and not r.intersects(CarouselLayout.INFO) and maxf(absf(d.x),absf(d.y))>=90.0
				for other in local:
					valid=valid and not r.intersects(other)
		check(valid,"360-angle sweep n="+str(n))

func _view() -> void:
	var view: CarouselView = CarouselView.new()
	root.add_child(view)
	check(not view.visible and view.mode=="none" and view.mouse_filter==Control.MOUSE_FILTER_STOP and view.get_rect()==CarouselLayout.PANEL,"Initial panel")
	check(view.item_buttons.size()==10 and view.feed_cells.size()==8,"Fixed children")
	var m: CarouselModel = CarouselModel.new(11,config)
	m.begin(12,_entries())
	view.show_carousel(m)
	await process_frame
	check(view.visible and view.mode=="active" and view.countdown_label.text=="32s" and view.title_label.text=="Item Carousel · Stage 12","Active mode")
	for i in range(m.items.size()):
		check(view.item_buttons[i].visible and view.item_buttons[i].disabled and view.item_buttons[i].size==CarouselLayout.ITEM_SIZE,"Disabled floating slot")
		check(view.item_global_rect(i).is_equal_approx(CarouselLayout.to_global(CarouselLayout.item_rect(i,m.items.size(),m.elapsed))) and view.item_icons[i].texture!=null,"Slot rect and texture")
	view.set_hover(0)
	var texts: Dictionary = PveRewardPanel.card_texts(m.item_id(0))
	check(view.info_name.text==texts.name and view.info_stats.text==texts.stats and view.info_recipe.text==texts.recipe,"Hover card")
	view.set_hover(-1)
	check(view.info_name.text=="Hover an item to inspect it" and view.info_stats.text=="Components","Hover clear")
	check((view.feed_cells[0].get_theme_stylebox("panel") as StyleBoxFlat).border_color==HudStyle.GOLD,"Current border")
	m.advance(3.75)
	view.render()
	for i in range(m.items.size()):
		check(view.item_buttons[i].visible==m.owner_of(i).is_empty(),"Claimed hidden")
		check(not view.item_buttons[i].disabled and is_equal_approx(view.item_buttons[i].modulate.a,1.0),"Player turn enabled")
	for k in range(8):
		check(view.feed_icons[k].visible==(k<5),"Feed picks")
	check(view.countdown_label.text=="29s" and is_equal_approx(view.countdown_fill.size.x,682*m.fraction()),"Countdown width")
	var clicks: Array[int] = []
	var closes: Array[int] = []
	view.item_clicked.connect(func(i: int): clicks.append(i))
	view.closed.connect(func(): closes.append(1))
	view.item_buttons[0].pressed.emit()
	check(clicks==[0],"Button signal")
	m.advance(24.0)
	view.render()
	check(view.countdown_label.get_theme_color("font_color")==HudStyle.NEGATIVE and view.status_label.text==m.status_text(),"Low color")
	m.pick(0)
	m.finish_now()
	view.show_result(m)
	check(view.is_result_visible() and view.countdown_label.text=="Done" and view.info_name.text=="Carousel complete","Result mode")
	for b in view.item_buttons:
		check(not b.visible,"Result hides ring")
	for i in range(8):
		check(view.feed_icons[i].visible and view.feed_icons[i].texture!=null,"Result feed")
	view.advance(2.99)
	check(view.visible,"Result still visible")
	view.advance(0.01+0.001)
	check(not view.visible and closes.size()==1,"Result expired")
	view.close()
	check(closes.size()==1,"Idempotent close")
	view.show_result(m)
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	view._gui_input(click)
	check(not view.visible and closes.size()==2,"Click closes result")
	view.free()

func _main(mode: int = CarouselModel.MODE_ON,timers: bool = false,pve: bool = false,lobby: bool = true):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.carousel_mode=mode
	main.pve_mode=PveModel.MODE_ON if pve else PveModel.MODE_OFF
	main.area_selection_enabled=false
	main.phase_timers_mode=StageTimerModel.MODE_ON if timers else StageTimerModel.MODE_OFF
	main.lobby_enabled=lobby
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

func _main_checks() -> void:
	for mode in [CarouselModel.MODE_AUTO,CarouselModel.MODE_OFF]:
		var main = _main(mode)
		check(main.carousel==null and main.carousel_view==null and main.get_node_or_null("CarouselView")==null and not main.begin_carousel(4) and not main.is_carousel_open(),"Gate off")
		main.economy.round_number=3
		var before: int = main.inventory.items.size()
		main.start_fight()
		_win(main)
		main.end_fight()
		check(main.economy.round_number==4 and main.inventory.items.size()==before+1 and not main.is_carousel_open(),"Legacy round")
		main.free()
	var main = _main(CarouselModel.MODE_ON,false,false,false)
	check(main.carousel==null and main.carousel_view==null,"Requires lobby")
	main.free()
	main=_main(CarouselModel.MODE_ON,true)
	check(main.carousel!=null and main.carousel_view!=null and main.carousel_view.z_index==160 and not main.carousel_view.visible,"Gated setup")
	var entries: Array[Dictionary] = CarouselModel.entries_from_lobby(main.lobby)
	check(entries.size()==8 and bool(entries[0].is_self),"Lobby entries")
	main.lobby.players[2].alive=false
	entries=CarouselModel.entries_from_lobby(main.lobby)
	check(entries.size()==7 and int(entries[2].index)==3,"Skips eliminated")
	main.lobby.players[2].alive=true
	for s in [3,5,40]:
		check(not main.begin_carousel(s),"Reject stage")
	main.economy.round_number=3
	main.start_fight()
	check(not main.begin_carousel(4),"Reject during fight")
	_win(main)
	main.end_fight()
	check(main.is_carousel_open() and main.economy.round_number==4 and main.carousel.stage==4 and main.carousel_view.get_rect()==CarouselLayout.PANEL,"Round transition opens")
	check(main.carousel.participants.size()==8 and main.carousel.is_player_turn() and main.carousel.items.size() in [9,10],"Stage 4 initial")
	check(not main.begin_carousel(4) and main.stage_timer.is_paused() and "carousel" in main.stage_timer.pause_reasons(),"Pause reason")
	var remaining: float = main.stage_timer.remaining
	main.advance_phase_timer(10.0)
	check(main.stage_timer.remaining==remaining and not main.ready_now(),"Timer and Ready paused")
	main._on_phase_changed("FIGHT")
	check(main.combat==null and main.is_carousel_open(),"Fight button blocked")
	var count: int = main.inventory.items.size()
	var id: String = main.carousel.item_id(0)
	main.carousel_view.item_buttons[0].pressed.emit()
	check(main.carousel.player_has_picked() and main.inventory.items.size()==count,"Reward deferred")
	check(main.advance_carousel(0.75*7).size()==7,"Visible bot turns")
	check(not main.is_carousel_open() and main.carousel_view.is_result_visible() and main.inventory.items.size()==count+1 and main.inventory.items.back()==id,"Player inventory granted")
	check(main.last_carousel_summary.granted==id and int(main.last_carousel_summary.inventory_size)==count+1,"Summary")
	check(not main.stage_timer.is_paused() and main.stage_timer.remaining==remaining,"Resume without time loss")
	check(main.carousel_skip().is_empty() and main.carousel_pick(0)=="" and main.advance_carousel(1).is_empty(),"No duplicate reward")
	main.carousel_view.advance(3.0)
	check(not main.carousel_view.visible,"Result timeout")
	main.free()
	for s in STAGES:
		main=_main()
		main.economy.round_number=s
		for i in range(8):
			main.lobby.players[i].life=100-i
			main.lobby.players[i].level=2
		check(main.begin_carousel(s),"Open stage "+str(s))
		check(main.carousel.player_position()==(0 if s==4 else 7),"Rank order stage "+str(s))
		var n: int = main.carousel.items.size()
		check(n==10 if s>=20 else n in [9,10],"Ring count")
		var pool: Array[String] = CarouselData.pool(config,"crafted" if s>=20 else "components")
		for i in range(n):
			check(main.carousel.item_id(i) in pool or (s<20 and main.carousel.item_id(i)=="fossil_stone"),"Real ring pools")
		count=main.inventory.items.size()
		main.advance_carousel(main.carousel.total)
		check(not main.is_carousel_open() and main.inventory.items.size()==count+1 and bool(main.last_carousel_summary.player_auto),"Timeout reward")
		main.free()
	main=_main()
	main.economy.round_number=12
	while main.inventory.items.size()<main.inventory.capacity:
		main.inventory.give_back("magnet")
	check(main.begin_carousel(12),"Overflow carousel")
	main.start_fight()
	check(main.combat!=null and not main.is_carousel_open() and not main.carousel_view.visible and main.inventory.items.size()==11 and main.item_dock.overflow_badge.text=="+1","Forced fight and overflow")
	check(main.last_carousel_summary.reason=="forced" and bool(main.last_carousel_summary.player_auto),"Forced summary")
	main.end_fight()
	main.free()
	main=_main()
	main.area_selection_enabled=true
	main.area.begin_selection(1)
	check(not main.begin_carousel(4),"Area picker blocks carousel")
	main.free()
	main=_main()
	main.lobby.game_over=true
	check(not main.begin_carousel(4),"Game over blocks carousel")
	main.free()
	# Reduced lobbies retain the original indexes and grant only the human's item.
	for alive in range(2,9):
		main=_main()
		for i in range(8):
			main.lobby.players[i].alive=i<alive
			main.lobby.players[i].life=100-i if i<alive else 0
		main.economy.round_number=22
		check(main.begin_carousel(22),"Reduced lobby begins")
		check(main.carousel.participants.size()==alive and main.carousel.items.size()==CarouselData.item_count(config,22,alive),"Reduced lobby count")
		count=main.inventory.items.size()
		var result: Dictionary = main.carousel_skip()
		check(result.picks.size()==alive and main.inventory.items.size()==count+1,"Reduced lobby grant")
		main.free()
	main=_main()
	main.economy.round_number=3
	main.start_fight()
	main.end_fight()
	check(not main.is_carousel_open() and main.economy.round_number==3,"Cancelled round does not open")
	var unit: UnitData = main.board.model.units["pikachu"]
	main.unit_detail.show_unit(unit,Rect2(650,450,75,75))
	check(main.unit_detail.is_open(),"Unit detail visible")
	check(main.begin_carousel(4) and not main.unit_detail.is_open(),"Carousel closes unit detail")
	main.free()
	main=_main(CarouselModel.MODE_ON,false,true)
	main.economy.round_number=3
	main.start_fight()
	_win(main)
	main.end_fight()
	check(main.is_carousel_open() and main.pve_panel.mode=="toast" and main.pve_panel.visible,"PvE toast retained")
	main.free()
	var probe = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	var probe_script: Script = ReloadProbe
	probe.set_script(probe_script)
	probe.area_selection_enabled=false
	probe.carousel_mode=CarouselModel.MODE_ON
	root.add_child(probe)
	probe.new_game()
	check(bool(probe.reload_called),"New game keeps reload hook")
	probe.free()

func _pins() -> void:
	var pins: Dictionary = {
		"res://data/areas.json": "9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
		"res://data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"res://data/combat_stats.json": "652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
		"res://data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
		"res://data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
		"res://data/evolution.json": "34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
		"res://data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"res://data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"res://data/pve_stages.json": "dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
		"res://data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
		"res://data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
		"res://scripts/area_model.gd": "3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
		"res://scripts/board_model.gd": "430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
		"res://scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
		"res://scripts/combat_model.gd": "e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
		"res://scripts/combat_view.gd": "f9b084ac911b9379e16809c720dc0c5a52791dff481edc4835fe716f2e037c6a",
		"res://scripts/economy_model.gd": "614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
		"res://scripts/hud.gd": "bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
		"res://scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"res://scripts/inventory_model.gd": "657f79e837d0a4310fffef62cef0b13d47e5a7a8ee004ecc2b65bf45f428904d",
		"res://scripts/item_data.gd": "cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
		"res://scripts/lazy_team.gd": "9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
		"res://scripts/lobby_data.gd": "5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
		"res://scripts/lobby_model.gd": "13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"res://scripts/stage_timer_model.gd": "0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
		"res://scripts/stages_data.gd": "bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
		"res://scripts/timer_layout.gd": "0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
		"res://scripts/unit_data.gd": "2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
		"res://tests/test_area.gd": "c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
		"res://tests/test_board.gd": "1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
		"res://tests/test_bots.gd": "05c02973caddb7d65ec7f367d5a64684f471e7af03bab9fcabbe7f2a205d7453",
		"res://tests/test_combat.gd": "c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
		"res://tests/test_emera.gd": "55db15008b9d0ac55ce4a666505875bc85b4703bac643750c3f1bb5aa31e8634",
		"res://tests/test_items.gd": "14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
		"res://tests/test_layout.gd": "0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
		"res://tests/test_merge.gd": "97cc1f67ab783175362f4a553fdcacfd75abdbd64becc4561a24a68dbb1a5d9a",
		"res://tests/test_movement_anim.gd": "90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
		"res://tests/test_roster_evolve.gd": "ebe4b05f64b89dcf481606768062e1b8f6c066bcfbdb81daabf75990263b8cd6",
		"res://tests/test_shop.gd": "eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
		"res://tests/test_synergy.gd": "3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
		"res://tests/test_timers.gd": "08f4083fecd94158d5281618d272b7ddeb99553f057ad5eda3c0418dd85dbd6c",
		"res://tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"res://tests/test_unit_detail.gd": "a2440dd373437b3d8c995b32649c39030b1dd08854e0061ba1d6018f7ac104e5",
		"res://project.godot": "a7bf036f661296033d872f368963ecfedf7e624130710c6e06f315e23f4a02b5",
		"res://scenes/main.tscn": "71723f97eceb57cfc69a32020ea530fa031b294724a0869cd949afc102d50ccd",
		"res://scenes/unit.tscn": "de8cbafd658c1663c04f3cabdce1fa488787fff65c048610d9ca2b8327813477",
		"res://scripts/area_data.gd": "e901a6080b56932d16430a37234969027b5078dbe10c70e8557868097d0dd793",
		"res://scripts/area_picker_view.gd": "302d3b96fea7c2be34728c8e763a877a980fbfa56ccba9ace0eaf3c291e1862c",
		"res://scripts/atlas_panel.gd": "68c970b9628d4687243c0b87ef511421b7674b8cd747d6215fa2ac384db63354",
		"res://scripts/board_view.gd": "d85cefc4b00c3b8fa20b79fe14b44d3a663fa02bf5152287a278b313ec7acf02",
		"res://scripts/bot_data.gd": "78b1fd82479e238a2db0d318102aaca31aa630ee8de27525cca3922da30566e7",
		"res://scripts/combat_entity.gd": "14e78ad968c8773749e24881aad6479dd6fa407bf84c5e91edae5b8e18aed3dc",
		"res://scripts/economy_data.gd": "13527c8adad710299f709786f65d17ece5091f50f774cc7bf2aef2247df49c44",
		"res://scripts/emera_data.gd": "bee5c6c74a611f20b4b569a08d473904c244283c8266845af94f0ee51bd3cc22",
		"res://scripts/emera_model.gd": "a1b7f971e763936340092c6862760045e676d24e3396a6f6d8f35a85beba6817",
		"res://scripts/emera_orb.gd": "6588b07c3d8f18608661c0bd4f0803dede73b448cf066833aa87a51e1b12d6e2",
		"res://scripts/evolution_data.gd": "d26337e78037c587ca921b43eecb42dad8612e5aa62eaa9531403f2be80448b4",
		"res://scripts/game_over_view.gd": "048c025e7b32ecfc203c7f3226809c8c1e1f708ab983fa7e59b772e7401b63c0",
		"res://scripts/hud_style.gd": "d8577262c01bb82a3b5d780b42478142d53d60440e0ba9a7a2b54d3785db2d47",
		"res://scripts/item_dock.gd": "328d481877589acb83d9000a1e1bdfeb81ff69e5e3d1367748569c05631fa902",
		"res://scripts/item_icons.gd": "48d975e94da4e200bf16a4af2343d8ef498a2723203846a8c630c412d337a469",
		"res://scripts/item_tooltip.gd": "35fbc271414b2018e1d5151f837d0a5f89e7788b620696ce5dadf4e62c841248",
		"res://scripts/merge_model.gd": "a8fd25a96f9ffd73ba4c35e30ef34393d065b56dd38e95cd231de19b19cf1c0e",
		"res://scripts/pve_data.gd": "ff507013281fa06ccfc446d4a8e1c21ed841c52ce0d69aced4ea33989beaccaa",
		"res://scripts/pve_layout.gd": "38a59e1c215089503987c9794235d3490f76c186542b94abfdf112364663e553",
		"res://scripts/pve_model.gd": "2597176b805a7248815a05dd15d05315aa8906113511576a9ad0a976535a1726",
		"res://scripts/pve_reward_panel.gd": "1579bf63185b02e67b0b44a674198f4494bab345d4a72a4a2356e85bfa10335a",
		"res://scripts/sell_zone.gd": "35efa0c2f4057a637e912b67b434347fa8b1827b5d73be88e442bac4900f0461",
		"res://scripts/shop_model.gd": "ec124b7c6d6068b25d73b350156555ec4c6330367bb527e08f23e207cdb9e80b",
		"res://scripts/shop_view.gd": "399eeda008054039ea806e00d80dccd27a53ac91aa1914cd808f23c2e5c0726c",
		"res://scripts/sprite_animator.gd": "6db2abab7394f2fca83f5bbfdd8423b83ab617477414e594b2799798ad912e1f",
		"res://scripts/star_badge.gd": "68a7ca7bf4eb94ca83f619a7fc029ffd1e052a2a4659e78df7c8aa45708e4fe8",
		"res://scripts/synergy_model.gd": "0991b831968fb2645939c97f388cec86c835b431986549d5fc010028da85f6e0",
		"res://scripts/synergy_panel.gd": "37073f3aee9dba643ae4240df180cfa8fef77e85c354d21143556faf29a50907",
		"res://scripts/unit_detail_panel.gd": "be97c6d14e41297614c5f64b675064abf2d1a0dbbd9b186940be5223f4356b25",
		"res://scripts/unit_view.gd": "6273fc37261a8adb7a569cc83cef4581053577ce6e3aaafadb61cd7e753ea6a7",
		"res://tests/test_pve.gd": "07ca542100525d401f8638724537fbe29f5d82e717650b6b01d60e549d464aed",
		"res://data/carousel.json": "b13d997172f69df6cfc0dda01eb55906ac9d45ee6f039f38ef0027c3a3689621",
	}
	for path in pins:
		check(FileAccess.get_sha256(path)==str(pins[path]),"SHA-256 "+str(path))
	for name in ["carousel_data","carousel_model","carousel_layout","carousel_view"]:
		check(FileAccess.file_exists("res://scripts/"+name+".gd"),"New file "+name)
	check(FileAccess.file_exists("res://tests/test_carousel.gd"),"New suite")
