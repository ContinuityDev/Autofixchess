extends SceneTree

var passed := 0
var failed := 0
var config: Dictionary

class IconProbe extends Control:
	func _draw() -> void:
		ItemIcons.draw(self, [], Vector2.ZERO)
		ItemIcons.draw(self, ["unknown","looplet"], Vector2.ZERO)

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
	config = EmeraData.load_config()
	check(not config.is_empty() and EmeraData.validate(config),"Valid config")
	if config.is_empty():
		quit(1)
		return
	_data()
	_model()
	_items()
	_combat()
	_regression()
	await _scene()
	EmeraData.active_params = {}
	print("RESULT: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)

func _data() -> void:
	check(int(config.unlock_stage)==20 and int(config.spoink_rerolls_per_emera)==80,"Stage and reroll threshold")
	check(int(config.view.viewbox)==2000 and int(config.view.initial_scale)==4 and int(config.view.min_scale)==1 and int(config.view.max_scale)==8,"View parameters")
	var radii := {"start":50,"keystone":45,"legendary":45,"item":45,"encounter":24,"condition":20,"step":20,"buff":20}
	for kind in radii:
		check(int(config.view.node_radius[kind])==radii[kind],"Radius "+kind)
	check(EmeraData.node_ids().size()==58 and EmeraData.connections().size()==75,"Graph size")
	var expected_types := {"start":1,"encounter":31,"item":11,"legendary":6,"buff":5,"condition":3,"keystone":1}
	for kind in expected_types:
		check(EmeraData.nodes_of_type(kind).size()==expected_types[kind],"Node count "+kind)
	var statuses := {}
	var implemented: Array[String] = []
	for id in EmeraData.node_ids():
		var n := EmeraData.node(id)
		check(n.id==id and n.type in EmeraData.NODE_TYPES,"Node identity "+id)
		check(not str(n.title).is_empty() and not str(n.description).is_empty(),"Node text "+id)
		check(is_finite(float(n.x)) and is_finite(float(n.y)),"Coordinates "+id)
		check(ResourceLoader.exists(n.icon) and EmeraData.node_icon(id)!=null,"Icon "+id)
		check(EmeraData.distance_from_root(id)>=0,"Reachable "+id)
		statuses[n.status]=int(statuses.get(n.status,0))+1
		if n.status=="implemented":
			implemented.append(id)
	check(statuses=={"implemented":20,"pathway":36,"locked_in_port":2},"Status totals")
	var expected := ["root","meowth","regirock","duskull","grovyle","spoink","spinda","dusknoir","ampharos","azurill","bidoof","loudred","ludicolo","looplet","looplet_pink_buff","looplet_red_buff","looplet_gold_buff","looplet_green_buff","looplet_blue_buff","condition_dusknoir"]
	implemented.sort()
	expected.sort()
	check(implemented==expected,"Exactly implemented nodes")
	var seen := {}
	for link in EmeraData.connections():
		var ends: Array = link.duplicate()
		ends.sort()
		var key := "|".join(PackedStringArray(ends))
		check(not seen.has(key) and link[0]!=link[1] and not EmeraData.node(link[0]).is_empty() and not EmeraData.node(link[1]).is_empty(),"Unique edge "+key)
		seen[key]=true
	var distances := {"lapras":1,"marowak":2,"chansey":3,"looplet":4,"ludicolo":2,"electivire":3,"condition_dusknoir":1,"dusknoir":2,"meowth":2,"regirock":3,"spinda":3,"spoink":4,"grovyle":4,"ampharos":4,"azurill":4,"bidoof":4,"loudred":4,"duskull":4,"unknown":-1}
	for id in distances:
		check(EmeraData.distance_from_root(id)==distances[id],"Distance "+id)
	var neighbors := EmeraData.neighbors("root")
	neighbors.sort()
	check(neighbors==["condition_dusknoir","croagunk","lapras","wobbuffet"],"Root neighbors")
	check(EmeraData.neighbors("looplet").size()==7 and EmeraData.node("nope").is_empty() and EmeraData.neighbors("nope").is_empty(),"Looplet neighbors and invalid ID")
	for id in ["chansey","electivire","looplet_pink_buff","looplet_red_buff","looplet_gold_buff","looplet_green_buff","looplet_blue_buff"]:
		check(EmeraData.neighbors("looplet").has(id),"Looplet edge "+id)
	for id in ["root","lapras","legendary1","looplet"]:
		var expected_position := {"root":Vector2.ZERO,"lapras":Vector2(0,190),"legendary1":Vector2(513,0),"looplet":Vector2(0,684)}
		var n := EmeraData.node(id)
		check(Vector2(float(n.x),float(n.y)).distance_to(expected_position[id])<0.01,"Pinned position "+id)
	for id in ["branch3","branch9"]:
		check(EmeraData.node(id).status=="locked_in_port","Mega gate "+id)
	check(EmeraData.buff_ids()==["pink","red","yellow","green","blue"] and EmeraData.buff_node("yellow")=="looplet_gold_buff","Buff order")
	for id in EmeraData.buff_ids():
		check(EmeraData.node(EmeraData.buff_node(id)).buff==id,"Buff backlink "+id)
	check(int(EmeraData.looplet().base_shield)==100 and int(EmeraData.looplet().full_set_safeguard_ms)==5000,"Looplet shield and safeguard")
	for key in ["nodes","items","looplet","connections"]:
		var bad := config.duplicate(true)
		bad.erase(key)
		check(not EmeraData.validate(bad),"Missing "+key)
	var bad := config.duplicate(true)
	bad.nodes.root.id="nope"
	check(not EmeraData.validate(bad),"ID mismatch")
	bad=config.duplicate(true)
	bad.nodes.root.type="nope"
	check(not EmeraData.validate(bad),"Bad type")
	bad=config.duplicate(true)
	bad.connections.append(["root","nope"])
	check(not EmeraData.validate(bad),"Unknown edge")
	bad=config.duplicate(true)
	bad.connections.append([bad.connections[0][1],bad.connections[0][0]])
	check(not EmeraData.validate(bad),"Reverse duplicate")
	bad=config.duplicate(true)
	bad.nodes.stranded=bad.nodes.meowth.duplicate(true)
	bad.nodes.stranded.id="stranded"
	check(not EmeraData.validate(bad),"Unreachable node")
	bad=config.duplicate(true)
	bad.looplet.buffs.pink.node="root"
	check(not EmeraData.validate(bad),"Wrong buff mapping")

func _ready_model(amount := 20) -> EmeraModel:
	var m := EmeraModel.new()
	m.dev_grant(amount)
	return m

func _near(m: EmeraModel,id: String) -> void:
	m.debug_set_unlocked(["root",EmeraData.neighbors(id)[0]])

func _model() -> void:
	var m := EmeraModel.new()
	check(m.emera==0 and m.unlocked=={"root":true} and not m.is_atlas_unlocked() and m.combat_params().is_empty(),"Initial state")
	check(m.can_unlock("lapras").reason=="atlas_locked","Locked stage")
	var gains: Array[int]=[]
	m.emera_gained.connect(func(n: int): gains.append(n))
	check(m.on_round_entered(19)==0 and not m.is_atlas_unlocked(),"Stage 19")
	for stage in range(20,31):
		check(m.on_round_entered(stage)==1,"Grant stage "+str(stage))
		check(m.on_round_entered(stage)==0,"No repeat grant")
	check(m.emera==11 and gains.size()==11 and m.on_round_entered(25)==0,"Stage grants and signals")
	m=EmeraModel.new()
	check(m.on_round_entered(25)==1 and m.on_round_entered(26)==1,"Jump first grant")
	m=_ready_model(3)
	check(not m.first_grant_done and m.on_round_entered(20)==1 and m.emera==4,"Dev does not consume first grant")
	m.grant(-5)
	check(m.emera==4,"Negative ignored")
	m.grant(1000)
	check(m.emera==255,"Currency cap")
	m=_ready_model(9)
	check(m.can_unlock("nope").reason=="unknown_node" and m.can_unlock("lapras",{"life":0}).reason=="dead","Invalid and dead")
	check(m.can_unlock("root").reason=="already_unlocked" and m.can_unlock("looplet").reason=="not_connected","Already and disconnected")
	check(m.can_unlock("condition_dusknoir").reason=="condition","Keystone gate")
	for id in ["lapras","marowak","chansey","looplet"]:
		var r := m.unlock(id)
		check(r.ok and r.spent==1 and m.is_unlocked(id),"Route "+id)
		check(r.deferred==(id!="looplet"),"Route status "+id)
		if id=="looplet":
			check(r.effects==[{"kind":"give_item","item":"looplet"}],"Looplet grant")
	check(m.emera==5 and m.condition_met("condition_dusknoir") and m.unlock_order==["root","lapras","marowak","chansey","looplet"],"Route cost and gate")
	for buff in ["blue","green","pink","yellow","red"]:
		var r := m.unlock(EmeraData.buff_node(buff))
		check(r.ok and r.effects.is_empty(),"Seal buff "+buff)
	check(m.is_full_set() and m.sealed_buffs()==EmeraData.buff_ids() and m.sealed_count_text()=="Looplet 5/5" and m.emera==0,"Full set")
	check(m.unlock("looplet").reason=="already_unlocked" and m.can_unlock("croagunk").reason=="no_emera","Failure atomic")
	m.grant(2)
	check(m.unlock("condition_dusknoir").ok and m.unlock("dusknoir").ok and m.unlock_order==["root","condition_dusknoir","dusknoir"] and m.sealed_buffs().is_empty(),"Reset exact")
	m=_ready_model()
	_near(m,"branch3")
	check(m.can_unlock("branch3").reason=="condition" and m.can_unlock("branch3",{"can_mega":true}).reason=="condition","Mega always gated")
	for id in ["meowth","regirock","duskull"]:
		_near(m,id)
		m.note_interest(23 if id=="duskull" else 0)
		var r := m.unlock(id)
		var expected := {"meowth":{"kind":"gold","amount":10},"regirock":{"kind":"life","amount":15},"duskull":{"kind":"gold","amount":4}}
		check(r.ok and r.effects==[expected[id]],"Effect "+id)
	for life in [100,20]:
		m=_ready_model()
		_near(m,"grovyle")
		check(m.unlock("grovyle",{"round":30,"life":life}).ok,"Seal Grovyle")
		var due := 32 if life==100 else 31
		check(m.grovyle_stage==due and m.on_round_entered(due)==3 and m.grovyle_stage==-1 and m.on_round_entered(due)==0,"Delayed grant")
	m=_ready_model()
	_near(m,"spoink")
	for i in range(160):
		m.note_reroll()
	var before := m.emera
	check(m.unlock("spoink").ok and m.emera==before+1,"Retroactive rerolls")
	before=m.emera
	for i in range(79):
		m.note_reroll()
	check(m.emera==before,"Wait 80 rerolls")
	m.note_reroll()
	check(m.emera==before+1,"80th reward")
	m=_ready_model()
	var encounters := EmeraData.nodes_of_type("encounter")
	encounters.erase("spinda")
	encounters.erase("meowth")
	encounters.append("root")
	m.debug_set_unlocked(encounters)
	var r := m.unlock("spinda",{"rng":RandomNumberGenerator.new()})
	check(r.ok and r.also_unlocked==["meowth"] and r.effects==[{"kind":"gold","amount":10}],"Spinda triggers target effect")
	m.debug_set_unlocked(["root","ampharos","azurill","bidoof","loudred","ludicolo"])
	var params := m.combat_params()
	check(m.encounter_count()==5 and int(params.start_shield)==50 and int(params.speed_per_sec)==1,"Combat passives")
	m.debug_set_unlocked(["root","ampharos","lapras","marowak","chansey"])
	check(m.combat_params().start_shield==40 and m.encounter_count()==4,"Shield counts all sealed encounters")
	m.debug_set_unlocked(["root","awakening"])
	check(m.condition_met("condition_dusknoir"),"Keystone opens condition")
	check(params.tier_stats=={"Common":{"hp":30,"atk":3,"ap":10},"Uncommon":{"hp":30,"atk":3,"ap":10},"Rare":{"hp":30,"atk":3,"ap":10}},"Tier buffs")

func _items() -> void:
	check(ItemData.has_item("looplet") and ItemData.name_of("looplet")=="Looplet" and int(ItemData.stats_of("looplet").get("shield",0))==100,"Looplet metadata")
	check(ItemData.describe_stats("looplet")=="+100 SHIELD" and ItemData.icon_texture("looplet")!=null and not ItemData.is_crafted("looplet") and not ItemData.is_component("looplet"),"Looplet icon and class")
	check(ItemData.load_config().items.size()==64 and not ItemData.all_ids().has("looplet") and not ItemData.has_item("nope"),"Original roster unchanged")
	var inv := InventoryModel.new()
	check(inv.add("looplet"),"Add Looplet")
	var u := _unit("pikachu",0,0,1,[])
	check(inv.equip(u,0).ok and u.items==["looplet"],"Equip Looplet")
	inv.give_back("looplet")
	check(inv.equip(u,0).reason=="already_held","Duplicate Looplet")
	check(inv.unequip(u,"looplet") and inv.count_of("looplet")==2,"Unequip")
	for i in range(10):
		inv.give_back("looplet")
	check(inv.overflow()==2,"Overflow")
	check(ItemIcons.item_at(["looplet"],Vector2.ZERO,Vector2(9,9))=="looplet","Badge hover")
	var tip := ItemTooltip.new()
	root.add_child(tip)
	EmeraData.active_params={}
	tip.show_item("looplet",Vector2.ZERO)
	for buff in EmeraData.buff_ids():
		check(tip.body.text.contains(buff.capitalize()+" (not sealed)"),"Unsealed tooltip "+buff)
	EmeraData.active_params={"sealed":EmeraData.buff_ids()}
	tip.show_item("looplet",Vector2.ZERO)
	check(tip.body.text.contains("Full set") and tip.body.text.contains("Pink (sealed)"),"Full set tooltip")
	check(EmeraData.tooltip_suffix("magnet")=="","Normal tooltip unchanged")
	tip.free()
	EmeraData.active_params={}

func _unit(id: String,x: int,y: int,stars: int,items: Array) -> UnitData:
	var u := UnitData.new(id,id.capitalize(),"Common",stars,x,y)
	u.items.assign(items)
	return u

func _fight(seed: int, synergies: bool, with_star: bool, params: Variant = null) -> Dictionary:
	var units: Array[UnitData] = [
		_unit("pikachu",3,2,2,["magnet","charcoal"]),
		_unit("charmander",4,2,1,["shell_bell"]),
		_unit("squirtle",2,3,1,[]),
		_unit("geodude",5,3,1,["heart_scale","silk_scarf","miracle_seed"])]
	var m := CombatModel.new(seed,true)
	if with_star:
		m.star_stats=EvolutionData.load_config().get("star_stats",{})
	m.use_synergies=synergies
	if synergies:
		m.synergy_config=SynergyModel.load_config()
		m.synergy_context={"ground_depth":3}
	if params!=null:
		m.emera_params=params
	m.setup(units,CombatData.ENEMY_ROSTER.slice(0,4))
	var guard:=0
	while not m.finished and guard<6000:
		m.step(20)
		guard+=1
	return {"time_ms":m.time_ms,"result":m.result,"events":m.events.size(),"hash":JSON.stringify(m.events).hash(),"rng_state":m.rng.state,"entities":m.entities.size()}

func _duel(params: Dictionary,stars:=1,items: Array=["looplet"],synergies:=false) -> CombatModel:
	var m:=CombatModel.new(1,false)
	m.star_stats=EvolutionData.load_config().star_stats
	m.emera_params=params
	m.use_synergies=synergies
	var units: Array[UnitData]=[_unit("pikachu",3,3,stars,items)]
	m.setup(units,[{"species":"geodude","x":3,"y":3,"items":["looplet"]}])
	return m

func _combat() -> void:
	for rank in [1,2]:
		var base:=_duel({},rank,[]).entities[0]
		var plain:=_duel({},rank).entities[0]
		check(plain.shield==100 and plain.atk==base.atk and plain.max_hp==base.max_hp and plain.safeguard_until==0,"Plain Looplet")
		for buff in EmeraData.buff_ids():
			var m:=_duel({"sealed":[buff]},rank)
			var e:=m.entities[0]
			check(e.shield==100 and e.safeguard_until==0,"Partial shield "+buff)
			check(e.atk==base.atk+(roundi(base.atk*0.3) if buff=="red" else 0),"ATK "+buff)
			check(e.max_hp==base.max_hp+(roundi(base.max_hp*0.3) if buff=="green" else 0) and e.hp==e.max_hp,"HP "+buff)
			check(e.speed==base.speed+(30 if buff=="yellow" else 0),"Speed "+buff)
			check(e.pp==(30 if buff=="blue" else 0) and e.pp_per_attack==(5 if buff=="blue" else 0),"PP "+buff)
			check(e.luck_bonus==(30 if buff=="pink" else 0) and e.crit_reduction==(1.0 if buff=="pink" else 0.0),"Crit and luck "+buff)
			check(e.gold_on_kill==(1 if buff=="yellow" else 0) and is_equal_approx(e.lifesteal,0.3 if buff=="green" else 0.0),"Kill gold and heal "+buff)
			check(e.on_hit_burn==({"chance":1.0,"duration_ms":3000} if buff=="red" else {}),"Burn "+buff)
	var m:=_duel({"sealed":EmeraData.buff_ids()},2,["looplet","charcoal"],true)
	var ally:=m.entities[0]
	var enemy:=m.entities[1]
	var base:=_duel({},2,[]).entities[0]
	check(ally.atk==base.atk+3+roundi(base.atk*0.3) and ally.safeguard_until==5000,"Pre-item base and full set")
	check(enemy.shield==100 and enemy.safeguard_until==0 and enemy.luck_bonus==0,"Enemy shield only")
	enemy.ability={"name":"test","type":"single","power":1,"status":"paralysis","status_ms":3000}
	m._apply_ability_status(enemy,ally)
	check(ally.paralysis==0,"Safeguard blocks paralysis")
	enemy.on_hit_burn={"chance":1.0,"duration_ms":3000}
	m._apply_on_hit(enemy,ally)
	check(ally.burn_until==0,"Safeguard blocks burn")
	m.time_ms=5000
	m._apply_ability_status(enemy,ally)
	check(ally.paralysis>0,"Safeguard expires")
	m=_duel({"sealed":["blue"]})
	ally=m.entities[0]
	ally.pp=0
	m._single_basic_attack(ally,m.entities[1])
	check(ally.pp==12,"Blue attack PP")
	m=_duel({"sealed":["green","yellow"]},1,["looplet"],true)
	ally=m.entities[0]
	enemy=m.entities[1]
	ally.hp-=30
	enemy.shield=0
	enemy.hp=1
	m._single_basic_attack(ally,enemy)
	check(m.emera_gold==1 and ally.hp>ally.max_hp-30,"Gold and lifesteal")
	m=_duel({"tier_stats":{"Common":{"hp":30,"atk":3,"ap":10}},"start_shield":20,"speed_per_sec":1},2,[],true)
	ally=m.entities[0]
	base=_duel({},2,[]).entities[0]
	check(ally.max_hp==base.max_hp+60 and ally.atk==base.atk+6 and ally.ap==base.ap+20 and ally.shield==20,"Tier and shield")
	var speed:=ally.speed
	m.entities[1].hp=10000
	m.entities[1].max_hp=10000
	m.step(3000)
	check(ally.speed==speed+3,"Per second speed")
	EmeraData.active_params={"sealed":["red"]}
	var v:=UnitDetailPanel.view_of_unit(_unit("pikachu",0,0,1,["looplet"]))
	check(v.items==["looplet"] and int(v.shield)==100 and int(v.stats[1].value)==5+roundi(5*0.3),"Preview uses Atlas")
	EmeraData.active_params={}

func _regression() -> void:
	var fixtures := [
		[1,false,false,{"entities":8,"events":143,"hash":619760410,"result":"LOSS","rng_state":-1215181520910831469,"time_ms":13820}],
		[7,true,true,{"entities":8,"events":142,"hash":2153389584,"result":"WIN","rng_state":4051195865263149501,"time_ms":10460}],
		[42,true,false,{"entities":8,"events":157,"hash":3994835214,"result":"LOSS","rng_state":6770839332480651264,"time_ms":16820}]
	]
	for f in fixtures:
		check(_fight(f[0],f[1],f[2])==f[3],"Pinned fight "+str(f[0]))
		check(_fight(f[0],f[1],f[2],{})==f[3],"Explicit empty params "+str(f[0]))
	check(_fight(7,true,true,{"sealed":[],"tier_stats":{}})==fixtures[1][3],"Empty substructures no-op")
	var hashes := {
		"tests/test_area.gd":"c9057f4a81296ef5426938e122fb30420dd5b93e916d169f64154997fd97d524",
		"tests/test_board.gd":"1fbf2d00428c8621351f169e478ccd5fae37776957ef6aacd81cfda8b2d81d4c",
		"tests/test_combat.gd":"c8c7833daae801acf79c1d530d3942644e2f76d5449da10fefecf0362e8b95a1",
		"tests/test_items.gd":"14f4ea23f269c3a833d684726baff25746837068cc14c15bb4e73805dbb7f8e8",
		"tests/test_layout.gd":"0b24b6e3ddea95c4be0ec6d2a87f26b039242f37697198ca73f3f599426c6021",
		"tests/test_merge.gd":"432c3b2a52454444d060dbc944b65d3428df9c08d45fa4c1f55480978558d440",
		"tests/test_movement_anim.gd":"90abf8f2e4b09e0b97552b84d879647192b18ffb69f283171ed94f42d46d438d",
		"tests/test_roster_evolve.gd":"3671d31ca16f51d09c3eb74539e352766b26320598cb4029d5b65346a04f7d90",
		"tests/test_shop.gd":"eecc3b405fff51ae2ef0ce475c15104a999904a06f8ff77e8a56a98bd6e944a4",
		"tests/test_synergy.gd":"3cbbfcfdcffc4aa0486a0fd62a95d9e8538ecd66ba8e3af6f6eaa94184d185b4",
		"tests/test_ui_polish.gd":"5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"tests/test_unit_detail.gd":"acf256a9b8a659c658446da91f8bab4a7b3ac353eb9d6320d84b3d5b669932d1",
		"data/items.json":"7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"data/economy.json":"78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
	}
	for path in hashes:
		check(FileAccess.get_sha256("res://"+path)==hashes[path],"Pinned SHA "+path)
	check(HudLayout.VIEWPORT==Rect2(0, 0, 1920, 1080),"Pinned layout VIEWPORT")
	check(HudLayout.LEFT_RAIL==Rect2(0, 0, 84, 1080),"Pinned layout LEFT_RAIL")
	check(HudLayout.LOGO==Rect2(0, 0, 80, 80),"Pinned layout LOGO")
	check(HudLayout.RAIL_BUTTON==Rect2(0, 80, 80, 70),"Pinned layout RAIL_BUTTON")
	check(HudLayout.EXIT==Rect2(0, 1010, 80, 70),"Pinned layout EXIT")
	check(HudLayout.SYNERGIES==Rect2(94, 97, 228, 756),"Pinned layout SYNERGIES")
	check(HudLayout.SYNERGY_ROW==Rect2(107, 221, 202, 79),"Pinned layout SYNERGY_ROW")
	check(HudLayout.SYNERGY_ROW_PITCH==93,"Pinned layout SYNERGY_ROW_PITCH")
	check(HudLayout.STAGE==Rect2(635, 6, 732, 60),"Pinned layout STAGE")
	check(HudLayout.TIMER==Rect2(635, 66, 732, 17),"Pinned layout TIMER")
	check(HudLayout.PLAYER_Y==[8, 136, 271, 406, 541, 676, 811, 946],"Pinned layout PLAYER_Y")
	check(HudLayout.PLAYER_SIZE==Vector2(89, 117),"Pinned layout PLAYER_SIZE")
	check(HudLayout.PLAYER_X==1829,"Pinned layout PLAYER_X")
	check(HudLayout.LIFE==Rect2(268, 828, 160, 58),"Pinned layout LIFE")
	check(HudLayout.GOLD==Rect2(454, 828, 145, 58),"Pinned layout GOLD")
	check(HudLayout.TEAM==Rect2(1563, 828, 173, 58),"Pinned layout TEAM")
	check(HudLayout.SHOP==Rect2(238, 881, 1529, 191),"Pinned layout SHOP")
	check(HudLayout.ODDS==Rect2(256, 919, 259, 39),"Pinned layout ODDS")
	check(HudLayout.LOCK==Rect2(256, 984, 60, 66),"Pinned layout LOCK")
	check(HudLayout.REFRESH==Rect2(326, 984, 191, 66),"Pinned layout REFRESH")
	check(HudLayout.POOL_TOP==Rect2(536, 901, 70, 70),"Pinned layout POOL_TOP")
	check(HudLayout.POOL_BOTTOM==Rect2(536, 984, 70, 70),"Pinned layout POOL_BOTTOM")
	check(HudLayout.CARD==Rect2(620, 919, 143, 115),"Pinned layout CARD")
	check(HudLayout.CARD_PITCH==151,"Pinned layout CARD_PITCH")
	check(HudLayout.LEVEL==Rect2(1536, 921, 59, 37),"Pinned layout LEVEL")
	check(HudLayout.BUY_XP==Rect2(1601, 912, 150, 52),"Pinned layout BUY_XP")
	check(HudLayout.XP==Rect2(1542, 992, 216, 39),"Pinned layout XP")
	check(HudLayout.ITEM_DOCK==Rect2(340, 96, 270, 152),"Pinned layout ITEM_DOCK")
	check(HudLayout.DEV==Rect2(336, 8, 284, 44),"Pinned layout DEV")
	check(HudLayout.BOARD_ORIGIN==Vector2(672, 760),"Pinned layout BOARD_ORIGIN")
	check(not UnitView.SHOWS_FIELD_STARS and not CombatView.SHOWS_FIELD_STARS and StarBadge.STAR_SIZE>=15,"Previous field helpers")
	check(not FileAccess.get_file_as_string("res://scripts/unit_view.gd").contains("StarBadge.draw(") and not FileAccess.get_file_as_string("res://scripts/combat_view.gd").contains("StarBadge.draw("),"No field stars")

func _main(enabled:=true):
	var main=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled=false
	main.emera_enabled=enabled
	root.add_child(main)
	return main

func _key(main,key: int,shift:=false) -> void:
	var event:=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	event.shift_pressed=shift
	main._unhandled_input(event)

func _scene() -> void:
	var main=_main()
	var m: EmeraModel=main.emera
	var panel: AtlasPanel=main.atlas_panel
	var orb: EmeraOrb=main.emera_orb
	check(not orb.visible and not panel.visible and EmeraData.active_params.is_empty(),"Initial hidden UI")
	check(main.inventory.items==["magnet","charcoal","heart_scale"],"Initial items")
	_key(main,KEY_A)
	check(not panel.is_open(),"A locked")
	main.economy.round_number=19
	main.start_fight()
	main.advance_fight(20)
	main.end_fight()
	check(main.economy.round_number==20 and m.emera==1 and orb.visible and orb.count_label.text=="1","Real first grant")
	main.start_fight()
	main.advance_fight(20)
	main.end_fight()
	check(m.emera==2 and main.economy.round_number==21 and m.interest_earned>=0,"Recurring grant and interest tracked")
	main.start_fight()
	main.end_fight()
	check(m.emera==2,"Early return no grant")
	main.board.model.gold=100
	for i in range(3):
		check(main.shop.refresh(),"Refresh shop")
	check(m.rerolls==3,"Successful rerolls counted")
	main.board.model.gold=0
	check(not main.shop.refresh() and m.rerolls==3,"Failed refresh not counted")
	_key(main,KEY_E)
	check(m.emera==3,"Dev E")
	_key(main,KEY_E,true)
	check(m.emera==4 and main.economy.round_number==22,"Shift E")
	_key(main,KEY_A)
	check(panel.is_open() and panel.get_global_rect()==HudLayout.ATLAS and orb.get_global_rect()==HudLayout.ORB,"Open geometry")
	check(panel.view_scale==4 and panel.view_center==Vector2.ZERO and is_equal_approx(panel.px_per_unit(),0.816),"Initial map")
	check(panel.world_to_map(Vector2.ZERO)==Vector2(204,204) and panel.node_at(panel.node_center_global("root"))=="root","Root hit")
	for i in range(20):
		var world:=Vector2(i*27-300,i*14-100)
		check(panel.map_to_world(panel.world_to_map(world)).distance_to(world)<0.01,"Coordinate inverse")
	var cursor:=Vector2(164,130)
	var fixed:=panel.map_to_world(cursor)
	for i in range(20):
		panel.zoom_at(cursor,1.1)
	check(panel.view_scale==8 and panel.map_to_world(cursor).distance_to(fixed)<0.01,"Zoom upper and focus")
	for i in range(40):
		panel.zoom_at(cursor,1.0/1.1)
	check(panel.view_scale==1,"Zoom lower")
	panel.view_center=Vector2.ZERO
	check(panel.visible_node_ids().size()==58,"All nodes far zoom")
	panel.pan_by(Vector2(100000,100000))
	check(absf(panel.view_center.x)<=955 and absf(panel.view_center.y)<=955,"Pan bounds")
	panel.reset_view()
	check(panel.view_scale==4 and panel.view_center==Vector2.ZERO,"Reset view")
	var rects: Array[Rect2]=[HudLayout.LEFT_RAIL,HudLayout.LOGO,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP,HudLayout.ITEM_DOCK,HudLayout.DEV,Rect2(634.5,146.5,747,699)]
	for i in range(8):
		rects.append(HudLayout.player_cell(i))
		rects.append(HudLayout.hp_pill(i))
	for i in range(6):
		rects.append(HudLayout.synergy_row(i))
		rects.append(HudLayout.card(i))
		rects.append(HudLayout.rail_button(i))
	for rect in rects:
		check(not rect.intersects(HudLayout.ORB) and not rect.intersects(HudLayout.ATLAS),"Atlas and orb avoid pinned rect")
	check(not HudLayout.ORB.intersects(HudLayout.ATLAS) and HudLayout.VIEWPORT.encloses(HudLayout.ORB) and HudLayout.VIEWPORT.encloses(HudLayout.ATLAS),"New bounds")
	check(panel.map.get_rect()==HudLayout.ATLAS_MAP and panel.detail.get_rect()==HudLayout.ATLAS_DETAIL,"Panel inner geometry")
	main.dev_grant_emera(5)
	panel.click_node("looplet")
	check(not m.is_unlocked("looplet"),"Disconnected click")
	for id in ["lapras","marowak","chansey","looplet"]:
		panel.click_node(id)
		check(m.is_unlocked(id),"UI seal "+id)
	check(main.inventory.count_of("looplet")==1,"Looplet delivered")
	for buff in EmeraData.buff_ids():
		panel.click_node(EmeraData.buff_node(buff))
	check(m.is_full_set() and m.emera==0,"UI full set")
	panel.click_node("croagunk")
	check(orb.error_flash_ms>0,"No Emera error")
	main.inventory.select(main.inventory.items.find("looplet"))
	main._on_item_unit_clicked("pikachu")
	check(main.board.model.get_unit("pikachu").has_item("looplet"),"Equip from Atlas")
	main.board.place_unit("pikachu",3,3)
	main.start_fight()
	check(main.combat.emera_params==m.combat_params() and main.combat.entities[0].safeguard_until==5000,"Combat receives params")
	main.end_fight()
	_key(main,KEY_ESCAPE)
	check(not panel.is_open(),"Escape Atlas")
	main.dev_grant_emera(5)
	_near(m,"meowth")
	var gold: int = main.board.model.gold
	main._on_atlas_node_clicked("meowth")
	check(main.board.model.gold==gold+10,"Main gold effect")
	_near(m,"regirock")
	var life: int = main.player_life
	main._on_atlas_node_clicked("regirock")
	check(main.player_life==life+15,"Main life effect")
	_near(m,"duskull")
	m.note_interest(23)
	gold=main.board.model.gold
	var gain:=floori(float(m.interest_earned)/5)
	main._on_atlas_node_clicked("duskull")
	check(main.board.model.gold==gold+gain,"Main accumulated interest effect")
	main.dev_grant_emera(1)
	_key(main,KEY_A)
	check(panel.is_open(),"Atlas reopens")
	var unit: UnitData = main.board.model.get_unit("pikachu")
	main.unit_detail.show_unit(unit,Rect2(900,450,75,75))
	_key(main,KEY_ESCAPE)
	check(not panel.is_open() and main.unit_detail.is_open(),"Escape closes Atlas first")
	_key(main,KEY_ESCAPE)
	check(not main.unit_detail.is_open(),"Second Escape closes detail")
	_key(main,KEY_A)
	main.area.begin_selection(20)
	check(not panel.is_open() and orb.orb_button.disabled and main.dev_jump_to_stage(25)==0,"Area modal closes Atlas and disables shortcuts")
	var probe:=IconProbe.new()
	root.add_child(probe)
	await process_frame
	probe.free()
	main.free()
	main=_main()
	_key(main,KEY_E,true)
	check(main.economy.round_number==20 and main.emera.emera==1 and main.emera.first_grant_done,"Shift E first stage")
	_key(main,KEY_E,true)
	check(main.economy.round_number==21 and main.emera.emera==2,"Shift E second stage")
	main.emera.debug_set_unlocked(["root","looplet_gold_buff"])
	var strong: UnitData = main.board.model.get_unit("pikachu")
	strong.stars=3
	strong.items.assign(["looplet"])
	main.board.place_unit("pikachu",3,3)
	main.start_fight()
	main.combat.entities[0].atk=1000
	main.combat.run_until_finished()
	var kills: int = main.combat.emera_gold
	var deaths := 0
	for ev in main.combat.events:
		if ev.type=="death" and ev.src=="pikachu" and str(ev.dst).begins_with("enemy_"):
			deaths+=1
	check(kills==deaths and kills>=1,"Kill credit")
	main.advance_fight(0)
	var before_gold: int = main.board.model.gold
	main.end_fight()
	check(main.board.model.gold>=before_gold+kills,"Main awards kill gold")
	main.emera.debug_set_unlocked(["root"])
	main.start_fight()
	check(main.combat.emera_gold==0,"Next fight resets gold")
	main.end_fight()
	main.free()
	main=_main(false)
	check(main.emera==null and main.emera_orb==null and main.atlas_panel==null,"Disabled creates no nodes")
	main.free()
	EmeraData.active_params={}
