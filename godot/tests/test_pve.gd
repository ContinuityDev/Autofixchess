extends SceneTree

var passed: int = 0
var failed: int = 0
var config: Dictionary
const STAGES = [1,2,3,9,14,19,24,28,32,36,40]
const FIXED = ["choice_specs","assault_vest","razor_claw"]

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
	config = PveData.load_config()
	check(not config.is_empty() and PveData.validate(config), "Valid PvE data")
	if config.is_empty():
		quit(1)
		return
	_data()
	_helpers()
	_rewards()
	_resolve()
	_economy()
	await _panel()
	_gate_off()
	_scene()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed,failed])
	quit(1 if failed > 0 else 0)

func _data() -> void:
	check(PveData.stage_ids(config) == STAGES, "Eleven stages")
	var stage_list: Array[int] = []
	for n in StagesData.load_config().pve_stages:
		stage_list.append(int(n))
	check(stage_list == STAGES, "Timeline PvE stages agree")
	var sizes: Dictionary = {"components":8,"components_plus_fossil":9,"crafted":36,"crafted_with_stones":45}
	for key in sizes:
		var ids: Array[String] = PveData.pool(config,key)
		var sorted: Array[String] = ids.duplicate()
		sorted.sort()
		check(ids.size() == int(sizes[key]) and ids == sorted, "Sorted pool " + key)
		for id in ids:
			check(ItemData.has_item(id) and ids.count(id) == 1, "Unique pool item " + id)
			check(ItemData.is_component(id) if key.begins_with("components") else ItemData.is_crafted(id), "Pool kind " + id)
			if key == "crafted":
				var recipe: Array = ItemData.recipe_of(id)
				check("fossil_stone" not in recipe and "silk_scarf" not in recipe, "Nonstone recipe " + id)
	check("fossil_stone" not in PveData.pool(config,"components") and "silk_scarf" not in PveData.pool(config,"components"), "Eight base components")
	var stats: Dictionary = CombatData.load_stats()
	var no_merge: Array = EvolutionData.load_config().get("no_merge",[])
	var counts: Array[int] = [2,2,3,1,2,2,3,3,3,6,4]
	for i in range(STAGES.size()):
		var n: int = STAGES[i]
		var d: Dictionary = PveData.stage_info(config,n)
		check(str(d.name).length() in range(1,15), "Header length " + str(n))
		check(BotData.avatar_valid(d.avatar), "Avatar " + str(n))
		check(d.enemies.size() == counts[i], "Enemy count " + str(n))
		var seen: Array[Vector2i] = []
		for u in d.enemies:
			var species: String = str(u.species)
			var cell: Vector2i = Vector2i(int(u.x),int(u.y))
			check(stats.has(species) and bool(stats[species].get("enabled",true)) and bool(stats[species].get("counts",true)), "Enabled counted species")
			check(cell.x >= 0 and cell.x < 8 and cell.y >= 1 and cell.y <= 3 and not seen.has(cell), "Unique PAC cell")
			check(int(u.stars) in [1,2,3] and (int(u.stars) == 1 or species not in no_merge), "Legal stars")
			check(not str(u.pac).is_empty(), "Source species")
			seen.append(cell)
		for stat in PveData.boosts(config,n):
			check(stat in PveData.STAT_KEYS, "Known boost")
		check(d.marowak_items.size() <= d.enemies.size(), "Enemy Marowak rows")
		for row in d.marowak_items:
			check(row.size() <= 3, "Enemy item cap")
			for id in row:
				check(ItemData.has_item(id) and id != "looplet", "Known enemy item")
		check(d.rewards.grant != null or d.rewards.proposition != null, "Reward rule exists")
	var stage_nine_boosts: Dictionary = PveData.stage_info(config,9).stat_boosts
	check(stage_nine_boosts.size() == 1 and int(stage_nine_boosts.get("ap",0)) == -50, "Stage nine AP")
	check(PveData.boosts(config,19) == {"hp":310,"defense":9,"special_defense":5,"atk":8}, "Stage nineteen sum")
	check(int(PveData.boosts(config,28).pp) == 80, "Stage twenty-eight PP")
	check(int(PveData.boosts(config,40).hp) == 50, "Stage forty tuning")
	var giants: Array[Dictionary] = PveData.enemies(config,36)
	for i in range(giants.size()):
		check(int(giants[i].x) == i+1 and int(giants[i].y) == 3, "Giant front row")
	# Mutate independent deep copies to exercise validation failures.
	var mutations: Array[Dictionary] = [
		{"path":["version"],"value":2},
		{"path":["stages_order"],"value":[1,2]},
		{"path":["stages_order"],"value":[2,1,3,9,14,19,24,28,32,36,40]},
		{"path":["stages_order"],"value":[1,2,3,9,14,19,24,28,32,36,40,41]},
		{"path":["stages","41"],"value":{}},
		{"path":["stages","1","enemies",0,"species"],"value":"nope"},
		{"path":["stages","1","enemies",0,"x"],"value":8},
		{"path":["stages","1","enemies",0,"y"],"value":0},
		{"path":["stages","1","enemies",0,"y"],"value":4},
		{"path":["stages","1","enemies",0,"x"],"value":5},
		{"path":["stages","1","enemies",0,"stars"],"value":4},
		{"path":["stages","1","enemies",0,"stars"],"value":2},
		{"path":["stages","1","enemies"],"value":[]},
		{"path":["stages","1","avatar"],"value":"nope"},
		{"path":["stages","1","name"],"value":""},
		{"path":["stages","1","name"],"value":"123456789012345"},
		{"path":["stages","1","tuning_boosts"],"value":{"luck":1}},
		{"path":["stages","1","stat_boosts"],"value":{"hp":1.5}},
		{"path":["stages","1","marowak_items"],"value":[[],[],[]]},
		{"path":["stages","1","marowak_items"],"value":[["magnet","magnet","magnet","magnet"]]},
		{"path":["stages","1","marowak_items"],"value":[["nope"]]},
		{"path":["reward_pools"],"value":{}},
		{"path":["reward_pools","components"],"value":[]},
		{"path":["reward_pools","components"],"value":["kings_rock"]},
		{"path":["stages","1","rewards","grant","count"],"value":5},
		{"path":["stages","2","rewards","proposition","size"],"value":2},
		{"path":["stages","2","rewards","proposition","groups",0,"count"],"value":4},
		{"path":["stages","1","rewards","grant","pool"],"value":"nope"},
		{"path":["stages","1","rewards","grant"],"value":null},
		{"path":["stages","19","rewards","grant"],"value":{"mode":"weighted","pool":"components","count":2}},
		{"path":["rules","win_gold"],"value":1},
		{"path":["rules","streak_bonus"],"value":true}
	]
	for mutation in mutations:
		var bad: Dictionary = config.duplicate(true)
		var path: Array = mutation.path
		var cursor: Variant = bad
		for i in range(path.size()-1):
			cursor = cursor[path[i]]
		cursor[path.back()] = mutation.value
		check(not PveData.validate(bad), "Reject mutation " + str(path))
	for bad in [null,[],{},1,"bad"]:
		check(not PveData.validate(bad), "Reject invalid root")

func _helpers() -> void:
	for n in STAGES:
		check(PveData.is_pve_stage(config,n), "PvE " + str(n))
	for n in [0,4,5,8,10,13,15,20,41,-1]:
		check(not PveData.is_pve_stage(config,n), "Not PvE " + str(n))
	check(PveData.stage_info(config,4).is_empty() and PveData.enemies(config,4).is_empty(), "Unknown stage")
	var copy: Dictionary = PveData.stage_info(config,9)
	copy.enemies[0].x = 0
	check(int(PveData.stage_info(config,9).enemies[0].x) == 4, "Deep-copy stage")
	var enemies: Array[Dictionary] = PveData.enemies(config,9)
	check(enemies == [{"id":"horsea","x":4,"y":2,"stars":3}], "Stage 9 definition")
	check(PveData.enemies(config,9,true)[0].items == ["kings_rock"], "Marowak King's Rock")
	enemies = PveData.enemies(config,14,true)
	check(not enemies[0].has("items") and enemies[1].items == ["deep_sea_tooth"], "Marowak Mew only")
	var rounds: Dictionary = PveData.lobby_rounds(config)
	check(rounds.size() == 11, "11 lobby rounds")
	for n in STAGES:
		var d: Dictionary = rounds[str(n)]
		check(d.name == config.stages[str(n)].name and d.avatar == config.stages[str(n)].avatar and d.enemies == PveData.enemies(config,n), "Lobby definition " + str(n))
	var legacy: Dictionary = LobbyData.load_config().pve_rounds["1"]
	check(rounds["1"].name == legacy.name and rounds["1"].avatar == legacy.avatar, "Original Magikarp header")
	for i in range(2):
		for key in ["id","x","y"]:
			check(str(rounds["1"].enemies[i][key]) == str(legacy.enemies[i][key]) if key == "id" else int(rounds["1"].enemies[i][key]) == int(legacy.enemies[i][key]), "Original Magikarp coordinate")
	check(PveData.boosts(config,1).is_empty(), "No stage one boost")
	check(PveData.boosts(config,9) == {"ap":-50}, "Stage 9 boosts")
	check(PveData.boosts(config,14) == {"hp":120,"defense":4,"special_defense":4}, "Stage 14 tuning")
	check(PveData.boosts(config,24) == {"hp":100,"defense":10,"special_defense":10,"ap":50}, "Stage 24 boosts")
	check(PveData.boosts(config,40) == {"hp":50,"defense":15,"special_defense":15,"atk":6,"ap":50}, "Stage 40 summed boosts")
	var combat: CombatModel = CombatModel.new()
	combat.star_stats = EvolutionData.load_config().star_stats
	var allies: Array[UnitData] = [UnitData.new("pikachu","Pikachu","Common",1,0,3)]
	combat.setup(allies,PveData.enemies(config,9))
	var ally: CombatEntity = combat.entities[0]
	var enemy: CombatEntity = combat.entities[1]
	var hp: int = enemy.max_hp
	var ally_hp: int = ally.max_hp
	check(PveData.apply_boosts(combat,PveData.boosts(config,9)) == 1 and enemy.ap == -50 and enemy.max_hp == hp, "Only enemy AP reduction")
	check(PveData.apply_boosts(combat,{"hp":100,"pp":999,"speed":-999,"luck":99}) == 1 and enemy.max_hp == hp+100 and enemy.hp == hp+100 and enemy.pp == enemy.max_pp and enemy.speed == 0, "Boost and clamps")
	check(ally.max_hp == ally_hp and ally.ap == 0, "Ally untouched")
	check(PveData.apply_boosts(combat,{"hp":1},0) == 1 and ally.max_hp == ally_hp+1, "Team override")
	check(PveData.apply_boosts(combat,{}) == 0 and PveData.apply_boosts(combat,{"unknown":5}) == 0, "Empty and unknown ignored")
	PveData.apply_boosts(combat,{"hp":-99999,"atk":-999,"defense":-999,"special_defense":-999})
	check(enemy.max_hp == 1 and enemy.hp == 1 and enemy.atk == 0 and enemy.def == 0 and enemy.spe_def == 0, "Negative boost floors")

func _model(seed: int = 1) -> PveModel:
	return PveModel.new(seed,config)

func _rewards() -> void:
	var grants: Array[int] = [1,0,1,1,0,2,0,0,0,0,3]
	var propositions: Array[int] = [0,3,0,0,3,0,3,3,3,3,0]
	var components: Array[String] = PveData.pool(config,"components")
	var crafted: Array[String] = PveData.pool(config,"crafted")
	var stones: Array[String] = PveData.pool(config,"crafted_with_stones")
	for seed in range(1,13):
		var m: PveModel = _model(seed)
		var twin: PveModel = _model(seed)
		for i in range(STAGES.size()):
			var n: int = STAGES[i]
			var r: Dictionary = m.begin_stage(n)
			check(r == twin.begin_stage(n), "Seed determinism %d:%d" % [seed,n])
			check(r.grant.size() == grants[i] and r.proposition.size() == propositions[i], "Reward count %d:%d" % [seed,n])
			var distinct: bool = true
			for id in r.proposition:
				distinct = distinct and r.proposition.count(id) == 1
			check(distinct, "Distinct options")
			if n == 40:
				check(r.grant == FIXED, "Fixed finale")
			elif n in [24,28,32,36]:
				check(r.proposition[0] in crafted and r.proposition[1] in crafted and r.proposition[2] in stones, "Crafted 2+1 rule")
			elif n == 14:
				for id in r.proposition:
					check(id in PveData.pool(config,"components_plus_fossil"), "Stage fourteen pool")
			else:
				for id in r.grant + r.proposition:
					check(id in components, "Component pool")
		check(m.begin_stage(4).is_empty() and m.active_stage == 0, "Non-PvE clears pending")
	var m: PveModel = _model()
	for n in STAGES:
		var r: Dictionary = m.begin_stage(n,true)
		if n in [24,28,32,36]:
			check(r.grant.size() == 1 and r.grant[0] in crafted and r.proposition.size() == 3, "Marowak crafted extra")
		elif n == 40:
			check(r.grant == FIXED + ["looplet"], "Marowak finale")
		else:
			check(r.grant.size() == grants[STAGES.find(n)], "Early Marowak reward unchanged")
	for id in components:
		m.reset(1)
		m.given.assign([id])
		var r: Dictionary = m.begin_stage(3)
		check(r.grant[0] != id and m.given.size() == 2, "Stage 3 excludes " + id)
		m.reset(1)
		m.given.assign([id])
		r = m.begin_stage(2)
		check(id not in r.proposition and r.proposition.size() == 3, "Stage 2 excludes " + id)
	m.reset(1)
	m.given.assign(components)
	check(m.begin_stage(3).grant[0] in components, "Fallback when all seen")
	var hits: int = 0
	var seen: Dictionary = {}
	for seed in range(1,401):
		m.reset(seed)
		m.given.assign(components.slice(0,7))
		var r: Dictionary = m.begin_stage(19)
		for id in r.grant:
			if id == components[7]:
				hits += 1
			seen[id] = true
	check(float(hits)/800 >= 0.17 and float(hits)/800 <= 0.28 and seen.size() == 8, "Weighted unseen distribution")
	var first: Dictionary = {}
	var varied: bool = false
	for seed in range(1,21):
		m.reset(seed)
		var r: Dictionary = m.begin_stage(1)
		if seed == 1:
			first = r
		else:
			varied = varied or first != r
	check(varied, "Different seeds vary rolls")
	m.reset(1)
	check(m.begin_stage(1) == first and m.given == first.grant, "Reset restores roll")
	var previous: Array[String] = m.given.duplicate()
	m.begin_stage(14)
	check(m.pending_grant.is_empty() and m.pending_proposition.size() == 3, "New roll replaces pending")
	m.cancel_stage()
	check(m.active_stage == 0 and m.pending_proposition.is_empty() and m.given == previous, "Cancel keeps given")

func _resolve() -> void:
	var m: PveModel = _model()
	var inventory: InventoryModel = InventoryModel.new()
	var rolled: Array[Array] = []
	var resolved: Array[Dictionary] = []
	var opened: Array[Array] = []
	var closed: Array[Array] = []
	m.rewards_rolled.connect(func(stage: int, grant: Array, prop: Array): rolled.append([stage,grant,prop]))
	m.rewards_resolved.connect(func(summary: Dictionary): resolved.append(summary))
	m.choice_opened.connect(func(options: Array): opened.append(options))
	m.choice_closed.connect(func(id: String, automatic: bool): closed.append([id,automatic]))
	var roll: Dictionary = m.begin_stage(1)
	var r: Dictionary = m.resolve("WIN",inventory)
	check(bool(r.rewarded) and r.granted == roll.grant and inventory.items == roll.grant, "Win grants rolled item")
	check(rolled.size() == 1 and resolved.size() == 1 and m.history.size() == 1 and m.active_stage == 0, "Roll and resolve signals")
	for result in ["LOSS","DRAW"]:
		var before: int = inventory.items.size()
		m.begin_stage(3)
		var given_before: Array[String] = m.given.duplicate()
		r = m.resolve(result,inventory)
		check(not bool(r.rewarded) and r.granted.is_empty() and r.proposition.is_empty() and inventory.items.size() == before and not m.has_open_choice(), "No reward " + result)
		check(m.given == given_before, "Tracking persists after " + result)
	r = m.resolve("WIN",inventory)
	check(int(r.stage) == 0 and not bool(r.rewarded), "Resolve no active stage")
	m.reset(2)
	roll = m.begin_stage(2)
	var count: int = inventory.items.size()
	r = m.resolve("WIN",inventory)
	check(bool(r.choice_open) and inventory.items.size() == count and m.choice_options == roll.proposition and int(m.choice_stage) == 2, "Win opens choice without grant")
	check(opened.back() == roll.proposition, "Choice opened signal")
	check(m.pick(-1,inventory) == "" and m.pick(3,inventory) == "" and m.has_open_choice(), "Invalid picks no-op")
	var chosen: String = str(roll.proposition[1])
	check(m.pick(1,inventory) == chosen and inventory.items.back() == chosen and not m.has_open_choice(), "Manual choice")
	check(closed.back() == [chosen,false] and m.pick(0,inventory) == "", "Manual close signal")
	m.begin_stage(14)
	m.resolve("WIN",inventory)
	var options: Array[String] = m.choice_options.duplicate()
	count = inventory.items.size()
	chosen = m.auto_pick(inventory)
	check(chosen in options and inventory.items.size() == count+1 and closed.back() == [chosen,true], "Auto-pick")
	m.begin_stage(2)
	m.resolve("WIN",inventory)
	count = inventory.items.size()
	m.begin_stage(1)
	m.resolve("LOSS",inventory)
	check(inventory.items.size() == count+1 and not m.has_open_choice(), "Defensive auto-pick")
	inventory.items.clear()
	for i in range(inventory.capacity):
		inventory.give_back("magnet")
	m.begin_stage(24,true)
	r = m.resolve("WIN",inventory)
	check(inventory.overflow() == 1 and r.granted.size() == 1 and m.choice_options.size() == 3, "Overflow Marowak grant and choice")
	chosen = m.pick(0,inventory)
	check(not chosen.is_empty() and inventory.overflow() == 2 and inventory.items.back() == chosen, "Overflow choice retained")
	m.reset(1)
	check(m.history.is_empty() and m.given.is_empty() and m.choice_options.is_empty() and m.active_stage == 0, "Reset all reward state")
	var twin: PveModel = _model(1)
	var a: InventoryModel = InventoryModel.new()
	var b: InventoryModel = InventoryModel.new()
	for n in [1,2,3,14,24,40]:
		check(m.begin_stage(n,true) == twin.begin_stage(n,true), "Identical sequence roll")
		check(m.resolve("WIN",a) == twin.resolve("WIN",b), "Identical sequence resolve")
		check(m.auto_pick(a) == twin.auto_pick(b) and a.items == b.items, "Identical sequence pick")

func _economy() -> void:
	for gold in [0,9,10,19,20,49,50,99]:
		var a: EconomyModel = EconomyModel.new(BoardModel.new())
		var b: EconomyModel = EconomyModel.new(BoardModel.new())
		for i in range(3):
			a.record_result("WIN")
			b.record_result("WIN")
		a.board.gold = gold
		b.board.gold = gold
		var amount: int = 5 + a.interest()
		var stage: int = a.round_number
		var plain_bonus: int = b.streak_bonus()
		check(PveModel.complete_round_neutral(a) == amount and a.board.gold == gold + amount, "Neutral income " + str(gold))
		check(a.streak_value == 2 and a.streak_type == "WIN" and a.round_number == stage+1, "Neutral preserves streak and advances")
		b.complete_round()
		check(a.board.level == b.board.level and a.xp == b.xp and b.board.gold-a.board.gold == plain_bonus, "Same XP, no streak bonus")
	var economy: EconomyModel = EconomyModel.new(BoardModel.new())
	check(PveModel.complete_round_neutral(economy) == 5 and economy.streak_type == "", "Empty streak")

func _disjoint(rects: Array[Rect2], bounds: Rect2) -> void:
	for i in range(rects.size()):
		check(bounds.encloses(rects[i]), "Local rectangle enclosed")
		for j in range(i):
			check(not rects[i].intersects(rects[j]), "Local rectangles disjoint")

func _panel() -> void:
	check(PveLayout.PANEL == Rect2(648,140,720,280) and PveLayout.TOAST == Rect2(648,140,720,100), "Panel and toast bounds")
	var rects: Array[Rect2] = [HudLayout.LEFT_RAIL,HudLayout.LOGO,HudLayout.RAIL_BUTTON,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,TimerLayout.TIMELINE,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,HudLayout.ATLAS,Rect2(634.5,434.5,765,75),Rect2(620,857,120,24)]
	for i in range(8):
		rects.append(HudLayout.player_cell(i))
		rects.append(HudLayout.hp_pill(i))
	for i in range(6):
		rects.append(HudLayout.card(i))
	for rect in rects:
		check(not PveLayout.PANEL.intersects(rect), "Choice avoids pinned region")
		check(not PveLayout.TOAST.intersects(rect), "Toast avoids pinned region")
	check(HudLayout.VIEWPORT.encloses(PveLayout.PANEL), "Panel enclosed by viewport")
	var choice: Array[Rect2] = [PveLayout.TITLE,PveLayout.SUBTITLE]
	for i in range(3):
		check(PveLayout.card(i) == Rect2(24+232*i,84,216,176), "Card position")
		choice.append(PveLayout.card(i))
	_disjoint(choice,Rect2(Vector2.ZERO,PveLayout.PANEL.size))
	_disjoint([PveLayout.CARD_KEY,PveLayout.CARD_ICON,PveLayout.CARD_NAME,PveLayout.CARD_STATS,PveLayout.CARD_RECIPE],Rect2(Vector2.ZERO,PveLayout.CARD_SIZE))
	var toast: Array[Rect2] = [PveLayout.TOAST_TITLE]
	for i in range(4):
		check(PveLayout.toast_slot(i) == Rect2(16+172*i,48,164,44), "Toast slot position")
		toast.append(PveLayout.toast_slot(i))
	_disjoint(toast,Rect2(Vector2.ZERO,PveLayout.TOAST.size))
	_disjoint([PveLayout.TOAST_ICON,PveLayout.TOAST_NAME],Rect2(Vector2.ZERO,PveLayout.TOAST_SLOT_SIZE))
	var panel: PveRewardPanel = PveRewardPanel.new()
	root.add_child(panel)
	check(not panel.visible and panel.mode == PveRewardPanel.MODE_NONE and panel.mouse_filter == Control.MOUSE_FILTER_STOP, "Panel hidden initially")
	var picked: Array[int] = []
	var closed: Array[int] = []
	panel.choice_picked.connect(func(index: int): picked.append(index))
	panel.closed.connect(func(): closed.append(1))
	var ids: Array[String] = ["kings_rock","charcoal","fossil_stone","magnet","heart_scale"]
	panel.show_choice("Choose an item",ids.slice(0,3),"Pick one")
	await process_frame
	check(panel.mode == PveRewardPanel.MODE_CHOICE and panel.visible and panel.get_global_rect() == PveLayout.PANEL and panel.item_ids == ids.slice(0,3), "Choice display")
	for i in range(3):
		var texts: Dictionary = PveRewardPanel.card_texts(ids[i])
		check(panel.card_buttons[i].visible and panel.card_buttons[i].get_global_rect() == PveLayout.to_global(PveLayout.card(i),PveLayout.PANEL), "Real card bounds")
		check(panel.card_icons[i].texture != null and panel.card_names[i].text == texts.name and panel.card_stats[i].text == texts.stats and panel.card_recipes[i].text == texts.recipe and panel.card_keys[i].text == str(i+1), "Real card contents")
	check(PveRewardPanel.card_texts("kings_rock").recipe == "Miracle Seed + Miracle Seed" and PveRewardPanel.card_texts("kings_rock").stats == "+100 HP", "Crafted texts")
	check(PveRewardPanel.card_texts("charcoal").recipe == "Base component" and PveRewardPanel.card_texts("fossil_stone").stats == "No stat bonus", "Component texts")
	check(PveRewardPanel.card_texts("looplet").recipe == "Special item" and PveRewardPanel.card_texts("unknown").recipe == "Special item", "Safe special texts")
	panel.card_buttons[1].pressed.emit()
	_panel_key(panel,KEY_1)
	_panel_key(panel,KEY_3)
	_panel_key(panel,KEY_ESCAPE)
	panel.advance(100)
	check(picked == [1,0,2] and panel.is_open(), "Button/key selection; choice never expires")
	panel.show_choice("Two",ids.slice(0,2))
	check(not panel.card_buttons[2].visible, "Only two cards")
	panel.show_choice("Five",ids)
	check(panel.item_ids.size() == 3, "Extra cards ignored")
	for count in range(1,6):
		panel.show_toast("Received",ids.slice(0,count))
		check(panel.mode == PveRewardPanel.MODE_TOAST and panel.get_global_rect() == PveLayout.TOAST and panel.item_ids.size() == mini(count,4), "Toast size and count")
		for i in range(4):
			check(panel.toast_slots[i].visible == (i < count), "Toast slot visibility")
			if i < count:
				check(panel.toast_icons[i].texture != null and panel.toast_names[i].text == ItemData.name_of(ids[i]), "Toast content")
	_panel_key(panel,KEY_1)
	panel.advance(-1)
	panel.advance(NAN)
	panel.advance(5.9)
	check(panel.is_open() and picked == [1,0,2], "Toast ignores invalid time and keys")
	panel.advance(0.2)
	check(not panel.is_open() and closed.size() == 1 and panel.item_ids.is_empty(), "Toast closes after six seconds")
	panel.close()
	check(closed.size() == 1, "Close signal once")
	panel.free()

func _panel_key(panel: PveRewardPanel,key: int) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	panel._input(event)

func _main(mode: int = PveModel.MODE_AUTO, timers: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.pve_mode = mode
	main.area_selection_enabled = false
	main.phase_timers_mode = StageTimerModel.MODE_ON if timers else StageTimerModel.MODE_OFF
	root.add_child(main)
	main.set_process(false)
	main.board.place_unit("pikachu",3,3)
	return main

func _force(main, result: String) -> void:
	for entity in main.combat.entities:
		if result == "DRAW" or (result == "WIN" and entity.team == 1) or (result == "LOSS" and entity.team == 0):
			entity.hp = 0
	main.advance_fight(20)
	check(main.combat.finished and main.combat.result == result, "Forced " + result)

func _enemy_list(main) -> Array[CombatEntity]:
	var out: Array[CombatEntity] = []
	for e in main.combat.entities:
		if e.team == 1:
			out.append(e)
	return out

func _gate_off() -> void:
	var legacy: Dictionary = LobbyData.load_config().pve_rounds
	for mode in [PveModel.MODE_AUTO,PveModel.MODE_OFF]:
		var main = _main(mode)
		check(main.pve == null and main.pve_panel == null and main.get_node_or_null("PveRewardPanel") == null, "Legacy mode no nodes")
		check(main.lobby.config.pve_rounds == legacy and legacy.size() == 3, "Legacy wild rounds")
		var gold: int = main.board.model.gold
		var count: int = main.inventory.items.size()
		main.start_fight()
		var enemies: Array[CombatEntity] = _enemy_list(main)
		check(main.current_opponent.opponent_name == "Wild Magikarp" and enemies.size() == 2 and enemies[0].species == "magikarp" and enemies[1].species == "magikarp", "Legacy wild team")
		_force(main,"WIN")
		check(main.board.model.gold == gold+1 and main.economy.streak_type == "WIN" and not main._pve_round_active, "Legacy immediate win gold")
		main.end_fight()
		check(main.inventory.items.size() == count+1 and main.economy.round_number == 2, "Legacy placeholder drop")
		main.economy.round_number = 3
		main.start_fight()
		enemies = _enemy_list(main)
		check(enemies.size() == 3, "Legacy stage three team")
		for e in enemies:
			check(e.species == "eevee", "Legacy Eevee")
		main.end_fight()
		main.free()

func _scene() -> void:
	var main = _main(PveModel.MODE_ON)
	check(main.pve != null and main.pve_panel != null and main.pve_panel.get_parent() == main and main.pve_panel.z_index == 150 and not main.pve_panel.visible, "Explicit PvE panel")
	check(main.lobby.config.pve_rounds.size() == 11 and LobbyData.load_config().pve_rounds.size() == 3, "Lobby copy only")
	main.economy.streak_type = "WIN"
	main.economy.streak_value = 3
	main.board.model.gold = 29
	var gold: int = main.board.model.gold
	var count: int = main.inventory.items.size()
	var hp: int = main.player_life
	main.start_fight()
	var rolled: Array[String] = main.pve.pending_grant.duplicate()
	check(main._pve_round_active and main.pve.active_stage == 1 and rolled.size() == 1, "Roll at fight start")
	_force(main,"WIN")
	check(main.board.model.gold == gold and main.economy.streak_value == 3 and main.economy.streak_type == "WIN", "PvE no win gold or streak change")
	main.end_fight()
	check(main.board.model.gold == gold+7 and main.player_life == hp and main.economy.streak_value == 3, "PvE neutral income")
	check(main.inventory.items.size() == count+1 and main.inventory.items.back() == rolled[0], "No duplicate placeholder")
	check(main.pve_panel.mode == "toast" and main.pve_panel.get_rect() == PveLayout.TOAST, "Stage one toast")
	count = main.inventory.items.size()
	main.start_fight()
	check(not main.pve_panel.visible, "Fight closes toast")
	_force(main,"WIN")
	main.end_fight()
	check(main.inventory.items.size() == count and main.pve_panel.mode == "choice" and main.pve.choice_options.size() == 3, "Stage two choice")
	var options: Array[String] = main.pve.choice_options.duplicate()
	main.pve_panel.card_buttons[0].pressed.emit()
	check(main.inventory.items.size() == count+1 and main.inventory.items.back() == options[0] and main.pve_panel.mode == "toast", "Choice button adds item")
	var given: Array[String] = main.pve.given.duplicate()
	main.start_fight()
	check(main.pve.pending_grant[0] not in given and _enemy_list(main).size() == 3, "Stage three unseen reward")
	for e in _enemy_list(main):
		check(e.species == "zubat", "Stage three substitutes")
	_force(main,"WIN")
	main.end_fight()
	gold = main.board.model.gold
	count = main.inventory.items.size()
	main.start_fight()
	check(not main._pve_round_active and main.current_opponent.kind == "pvp" and not main.pve_panel.visible, "Stage four PvP")
	var baseline: CombatModel = CombatModel.new()
	baseline.star_stats = EvolutionData.load_config().star_stats
	var no_allies: Array[UnitData] = []
	baseline.setup(no_allies,main.current_opponent.enemies)
	var enemies: Array[CombatEntity] = _enemy_list(main)
	for i in range(enemies.size()):
		check(enemies[i].max_hp == baseline.entities[i].max_hp and enemies[i].items.is_empty(), "No PvE boosts leak")
	_force(main,"WIN")
	check(main.board.model.gold == gold+1 and main.economy.streak_value == 4, "PvP win economy")
	main.end_fight()
	check(main.inventory.items.size() == count+1 and not main.pve_panel.visible, "PvP placeholder")
	main.free()

	for result in ["LOSS","DRAW"]:
		main = _main(PveModel.MODE_ON)
		main.economy.streak_type = "LOSS"
		main.economy.streak_value = 5
		main.board.model.gold = 20
		count = main.inventory.items.size()
		main.start_fight()
		_force(main,result)
		check(main.player_life == (97 if result == "LOSS" else 99), "Wild damage preserved")
		main.end_fight()
		check(main.inventory.items.size() == count and not main.pve_panel.visible and main.economy.streak_value == 5 and main.economy.streak_type == "LOSS" and main.board.model.gold == 27, "No reward, neutral income on " + result)
		main.free()

	# Fresh scenes isolate late-stage boosts/rewards from bot advancement and
	# previous inventory or streak changes.
	for stage in [9,14,19,24,28,32,36,40]:
		main = _main(PveModel.MODE_ON)
		main.economy.round_number = stage
		main.start_fight()
		check(main._pve_round_active and main.current_opponent.opponent_name == config.stages[str(stage)].name, "Boss header " + str(stage))
		baseline = CombatModel.new()
		baseline.star_stats = EvolutionData.load_config().star_stats
		baseline.setup(no_allies,PveData.enemies(config,stage))
		enemies = _enemy_list(main)
		var boosts: Dictionary = PveData.boosts(config,stage)
		check(enemies.size() == config.stages[str(stage)].enemies.size(), "Boss count " + str(stage))
		for i in range(enemies.size()):
			var e: CombatEntity = enemies[i]
			var d: Dictionary = PveData.enemies(config,stage)[i]
			check(e.species == str(d.id) and e.x == int(d.x) and e.y == 6-int(d.y) and e.stars == int(d.stars), "Boss cell/form")
			check(e.max_hp == maxi(1,baseline.entities[i].max_hp+int(boosts.get("hp",0))) and e.ap == baseline.entities[i].ap+int(boosts.get("ap",0)), "Boss HP/AP scaling")
			check(e.items.is_empty() and e.pp == clampi(baseline.entities[i].pp+int(boosts.get("pp",0)),0,e.max_pp), "No Marowak; PP boost")
		count = main.inventory.items.size()
		_force(main,"WIN")
		main.end_fight()
		if stage in [9,19,40]:
			var expected: int = 1 if stage == 9 else (2 if stage == 19 else 3)
			check(main.inventory.items.size() == count+expected and main.pve_panel.mode == "toast" and main.pve_panel.item_ids.size() == expected, "Direct boss loot")
			if stage == 40:
				check(main.pve_panel.item_ids == FIXED, "Final fixed loot")
		else:
			check(main.inventory.items.size() == count and main.pve_panel.mode == "choice" and main.pve.choice_options.size() == 3, "Choice boss loot")
			if stage == 14:
				for id in main.pve.choice_options:
					check(id in PveData.pool(config,"components_plus_fossil"), "Stage 14 pool")
			else:
				check(main.pve.choice_options[0] in PveData.pool(config,"crafted") and main.pve.choice_options[1] in PveData.pool(config,"crafted") and main.pve.choice_options[2] in PveData.pool(config,"crafted_with_stones"), "Crafted boss pool")
		main.free()

	main = _main(PveModel.MODE_ON)
	main.economy.round_number = 9
	main.emera.debug_set_unlocked(["root","marowak"])
	main.start_fight()
	check(_enemy_list(main)[0].items == ["kings_rock"] and _enemy_list(main)[0].ap == -50, "Marowak enemy equipment")
	_force(main,"LOSS")
	check(main.player_life == 94, "Stage nine loss damage")
	main.end_fight()
	main.economy.round_number = 24
	main.start_fight()
	_force(main,"WIN")
	count = main.inventory.items.size()
	main.end_fight()
	check(main.inventory.items.size() == count+1 and main.pve_panel.mode == "choice" and "Also received:" in main.pve_panel.subtitle_label.text, "Marowak grant plus choice")
	options = main.pve.choice_options.duplicate()
	count = main.inventory.items.size()
	main.start_fight()
	check(main.inventory.items.size() == count+1 and main.inventory.items.back() in options and not main.pve_panel.visible and main.last_pve_summary.auto_picked in options, "Unanswered choice auto-picked next fight")
	main.end_fight()
	main.free()

	main = _main(PveModel.MODE_ON)
	main.economy.round_number = 2
	main.start_fight()
	_force(main,"WIN")
	main.end_fight()
	count = main.inventory.items.size()
	main.lobby.game_over = true
	main.start_fight()
	check(main.pve.has_open_choice() and main.inventory.items.size() == count, "Refused fight leaves choice untouched")
	main._show_game_over(2)
	check(not main.pve_panel.visible, "Game-over closes choice")
	main.free()

	main = _main(PveModel.MODE_ON,true)
	main.advance_phase_timer(20.1)
	check(main.combat != null and main._pve_round_active, "Timer starts PvE")
	_force(main,"WIN")
	main.end_fight()
	check(main.ready_now(), "Ready starts stage two")
	_force(main,"WIN")
	main.end_fight()
	count = main.inventory.items.size()
	check(main.pve.has_open_choice() and main.ready_now() and main.inventory.items.size() == count+1 and not main.pve_panel.visible, "Ready auto-picks reward")
	main.end_fight()
	main.free()

	main = _main(PveModel.MODE_ON)
	gold = main.board.model.gold
	count = main.inventory.items.size()
	main.start_fight()
	main.end_fight()
	check(main.pve.active_stage == 0 and not main._pve_round_active and main.pve.history.is_empty() and main.economy.round_number == 1 and main.board.model.gold == gold and main.inventory.items.size() == count, "Early return cancels only pending reward")
	while main.inventory.items.size() < main.inventory.capacity:
		main.inventory.give_back("magnet")
	main.start_fight()
	_force(main,"WIN")
	main.end_fight()
	check(main.inventory.items.size() == 11 and main.inventory.overflow() == 1 and main.item_dock.overflow_badge.text == "+1" and main.item_dock.overflow_badge.visible, "Full inventory reward retained")
	main.free()

func _pins() -> void:
	var pins: Dictionary = {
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
		"res://data/areas.json": "9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
		"res://data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"res://data/combat_stats.json": "652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
		"res://data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
		"res://data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
		"res://data/evolution.json": "34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
		"res://data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"res://data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"res://data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
		"res://data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
		"res://scripts/area_model.gd": "3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
		"res://scripts/board_model.gd": "430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
		"res://scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
		"res://scripts/combat_model.gd": "e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
		"res://scripts/economy_model.gd": "614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
		"res://scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"res://scripts/lobby_model.gd": "13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"res://scripts/unit_data.gd": "2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
		"res://scripts/hud.gd": "bc00ee71f05862339b323fee564a8ab0b47a596db8bf105d3890e2b8db45b68b",
		"res://scripts/combat_view.gd": "f9b084ac911b9379e16809c720dc0c5a52791dff481edc4835fe716f2e037c6a",
		"res://scripts/item_data.gd": "cf9713e70b2a28e08c4a49b22a84bd7dc3d4c4fe2fb1716dca555f4a06fe9192",
		"res://scripts/inventory_model.gd": "657f79e837d0a4310fffef62cef0b13d47e5a7a8ee004ecc2b65bf45f428904d",
		"res://scripts/stage_timer_model.gd": "0834e7f9dede0beccf4ff6ad43450baf75cd8396dc25f57d66de997d087957eb",
		"res://scripts/stages_data.gd": "bec26c46c02649cf1f1f8d6646e2c37425f8292896420c69283759ea7ee8834b",
		"res://scripts/timer_layout.gd": "0b2232bd665e72b6cbf7f39cabdf3e8c3dbfe8d5f884982756e64b198fed9be3",
		"res://scripts/lazy_team.gd": "9b4f9cc7fc762e090008dd8cfc0228611616626cd7d4f21acd34a64e7d016a51",
		"res://scripts/lobby_data.gd": "5e467bc78538a0bcb36eca1a05dca97da3dd15ac0124bdec11d403bfe01589af",
		"res://data/pve_stages.json": "dbd536a24623e15ab13388e0049ee1f03a7f85ed3214c2d6e6967d3c55019bb4",
	}
	for path in pins:
		check(FileAccess.get_sha256(path) == str(pins[path]), "SHA-256 pin " + str(path))
