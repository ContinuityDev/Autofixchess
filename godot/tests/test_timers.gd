extends SceneTree

var passed: int = 0
var failed: int = 0
var config: Dictionary
var stats: Dictionary
var types: Dictionary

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
	root.size = Vector2i(1920, 1080)
	root.content_scale_size = Vector2i(1920, 1080)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	await process_frame
	config = StagesData.load_config()
	stats = CombatData.load_stats()
	types = SynergyModel.load_config().get("species_types", {})
	check(not config.is_empty() and StagesData.validate(config), "Stage data validates")
	if config.is_empty():
		quit(1)
		return
	_data()
	_pick()
	_pause()
	_fight()
	_ready_model()
	_lazy()
	_scene()
	await _hud()
	await _regression()
	_pins()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func _data() -> void:
	var explicit: Dictionary = {0:23,1:20,2:20,3:20,5:40,8:40,9:40,10:50,11:40,15:40,19:40,20:50}
	for i in range(21,40):
		explicit[i] = 40
	for i in range(-1,46):
		check(StagesData.pick_seconds(config, i) == float(explicit.get(i,30)), "Pick duration " + str(i))
	check(StagesData.fight_seconds(config) == 45.0 and StagesData.fight_seconds(config) == CombatData.LIMIT / 1000.0, "Fight duration")
	var pve: Array[int] = []
	for n in config.pve_stages:
		pve.append(int(n))
	check(pve == [1,2,3,9,14,19,24,28,32,36,40], "PvE list")
	var tags: Dictionary = {1:"AREA",2:"PVE",3:"PVE",4:"PVP",9:"PVE",10:"AREA",14:"PVE",19:"PVE",20:"EMERA",21:"PVP",40:"PVE"}
	for n in tags:
		var info: Dictionary = StagesData.stage_info(config, int(n))
		check(str(info.tag) == str(tags[n]), "Tag " + str(n))
		check(str(info.kind) == ("pve" if n in pve else "pvp") and bool(info.ported_pve) == (n in [1,2,3]), "Kind and ported PvE " + str(n))
		check(bool(info.area) == (n in [1,10,20]) and bool(info.emera) == (n == 20), "Milestones " + str(n))
	var badges: Array[Dictionary] = StagesData.badges(config, 1)
	check(badges.size() == 6, "Six upcoming badges")
	for i in range(badges.size()):
		check(int(badges[i].stage) == i + 1 and bool(badges[i].current) == (i == 0), "Badge order/current")
	badges = StagesData.badges(config, 38)
	check(badges.size() == 3 and int(badges[2].stage) == 40, "Stop at max stage")
	check(StagesData.badges(config, 41).is_empty(), "Past max stage")
	var bad: Dictionary = config.duplicate(true)
	bad.pick_seconds.erase("default")
	check(not StagesData.validate(bad), "Missing default")
	for key in ["01","1.5","-1"]:
		bad = config.duplicate(true)
		bad.pick_seconds[key] = 20
		check(not StagesData.validate(bad), "Invalid stage key " + key)
	for value in [-1, 301, NAN, INF, "20", 20.5]:
		bad = config.duplicate(true)
		bad.pick_seconds["1"] = value
		check(not StagesData.validate(bad), "Invalid duration " + str(value))
	for value in [44, NAN, INF, "45"]:
		bad = config.duplicate(true)
		bad.fight_seconds = value
		check(not StagesData.validate(bad), "Invalid fight time")
	for key in ["A","E","I","ab","1","r",""]:
		bad = config.duplicate(true)
		bad.ready_key = key
		check(not StagesData.validate(bad), "Invalid ready key " + key)
	bad = config.duplicate(true)
	bad.lazy_team.row_order["2"] = [1,1,3]
	check(not StagesData.validate(bad), "Invalid row permutation")
	bad = config.duplicate(true)
	bad.ported.pve_stages.append(8)
	check(not StagesData.validate(bad), "Ported PvE subset")
	bad = config.duplicate(true)
	bad.pve_stages.append(1)
	check(not StagesData.validate(bad), "Duplicate stage")
	check(not StagesData.validate([]), "Reject array root")
	check(not StagesData.validate(null), "Reject null root")
	var invalid: StageTimerModel = StageTimerModel.new({"version":0})
	invalid.begin_pick(1)
	check(not invalid.enabled() and invalid.total == 30, "Invalid config pick fallback")
	invalid.begin_fight()
	check(invalid.total == 45, "Invalid config fight fallback")

func _pick() -> void:
	var timer: StageTimerModel = StageTimerModel.new(config)
	var signals: Array[int] = []
	timer.pick_expired.connect(func(): signals.append(1))
	timer.begin_pick(1)
	check(timer.enabled() and timer.phase == "PICK" and timer.total == 20.0 and timer.remaining == 20.0, "Begin PICK")
	check(timer.countdown_text() == "20s" and timer.fraction() == 1.0, "Full timer")
	for i in range(1,21):
		check(timer.advance(0.5) == "" and timer.remaining == 20.0 - i * 0.5, "Half-second step")
	check(timer.fraction() == 0.5, "Half fraction")
	check(timer.advance(0.0) == "" and timer.advance(-10.0) == "" and timer.remaining == 10.0, "Nonpositive delta")
	timer.begin_pick(1)
	timer.advance(0.8)
	check(timer.countdown_text() == "20s", "Ceiling text")
	timer.advance(14.19)
	check(not timer.is_low(), "5.01 not low")
	timer.advance(0.010001)
	check(timer.is_low(), "At low threshold")
	timer.begin_pick(1)
	timer.advance(15.0)
	check(timer.is_low() and timer.remaining == 5.0, "Exactly 5 low")
	timer.advance(4.99)
	check(timer.countdown_text() == "1s", "0.01 rounds up")
	check(timer.advance(100) == "pick_expired" and timer.remaining == 0 and timer.phase == "PICK", "Single huge delta")
	check(timer.countdown_text() == "0s" and timer.fraction() == 0.0 and timer.is_low(), "Expired view")
	check(timer.advance(100) == "" and signals.size() == 1, "One expiry signal")
	for n in range(1,41):
		timer.begin_pick(n)
		var seconds: int = int(StagesData.pick_seconds(config,n))
		var expired_at: int = 0
		for step in range(1,seconds+1):
			if timer.advance(1) == "pick_expired":
				expired_at = step
		check(expired_at == seconds and timer.remaining == 0, "Exact stage expiry " + str(n))
	check(signals.size() == 41, "Each begin re-arms")

func _pause() -> void:
	var timer: StageTimerModel = StageTimerModel.new(config)
	timer.begin_pick(1)
	for reason in ["area","game_over","custom"]:
		timer.set_paused(reason,true)
		check(timer.is_paused() and reason in timer.pause_reasons(), "Pause reason " + reason)
		check(timer.advance(100) == "" and timer.remaining == 20.0, "Paused advance")
		check(not timer.request_ready(), "Paused Ready")
	var snap: Dictionary = timer.snapshot()
	check(bool(snap.paused) and not bool(snap.can_ready) and snap.pause_reasons == ["area","custom","game_over"], "Sorted pause snapshot")
	timer.set_paused("area",false)
	check(timer.is_paused(), "One reason removed")
	timer.set_paused("game_over",false)
	check(timer.is_paused(), "Other reason remains")
	timer.begin_pick(10)
	check(timer.remaining == 50 and timer.is_paused(), "Begin retains pauses")
	timer.set_paused("custom",false)
	check(not timer.is_paused() and bool(timer.snapshot().can_ready), "Resume")
	timer.advance(49.9999)
	timer.set_paused("area",true)
	check(timer.advance(100) == "" and timer.remaining > 0, "Pause immediately before expiry")
	timer.set_paused("area",false)
	check(timer.advance(0.001) == "pick_expired" and timer.advance(1) == "", "Resume expires once")

func _fight() -> void:
	var timer: StageTimerModel = StageTimerModel.new(config)
	var phases: Array[String] = []
	timer.phase_changed.connect(func(phase: String, stage: int): phases.append("%s:%d" % [phase,stage]))
	timer.begin_pick(5)
	timer.begin_fight()
	timer.begin_fight()
	check(timer.phase == "FIGHT" and timer.remaining == 45.0 and timer.total == 45.0, "Fight starts full")
	for elapsed in [0,22500,45000,60000]:
		timer.sync_fight(elapsed)
		check(timer.remaining == clampf(45.0 - elapsed/1000.0,0,45), "Combat-clock sync")
		check(is_equal_approx(timer.fraction(),timer.remaining/45), "Fight fraction")
	timer.sync_fight(22500)
	timer.set_paused("area",true)
	check(timer.advance(100) == "" and timer.remaining == 22.5, "Wall time ignored in fight")
	timer.sync_fight(45000)
	check(timer.remaining == 0, "Fight clock ignores pause")
	timer.finish_fight("DRAW",45000)
	check(timer.phase == "POST_FIGHT" and timer.timed_out and timer.fight_result == "DRAW", "Timeout result")
	check(timer.countdown_text() == "Done" and timer.phase_text() == "RESULT" and timer.fraction() == 0.0, "Result text and bar")
	timer.finish_fight("WIN",1000)
	check(timer.fight_result == "DRAW" and timer.advance(1000) == "", "Result idempotent, no auto return")
	timer.begin_pick(6)
	check(phases == ["PICK:5","FIGHT:5","POST_FIGHT:5","PICK:6"], "Phase signal sequence")
	check(not timer.timed_out and timer.fight_result.is_empty() and timer.phase_text() == "PICK", "Reset result")
	timer.begin_fight()
	check(timer.phase_text() == "FIGHT", "Fight text")
	timer.finish_fight("WIN",12000)
	check(not timer.timed_out and timer.fight_result == "WIN" and is_equal_approx(timer.fraction(),33.0/45), "Freeze early-finish bar")
	var copy: Dictionary = config.duplicate(true)
	copy.post_fight_return_seconds = 3
	timer = StageTimerModel.new(copy)
	var returns: Array[int] = []
	timer.post_fight_expired.connect(func(): returns.append(1))
	timer.begin_pick(1)
	timer.begin_fight()
	timer.finish_fight("LOSS",10000)
	check(timer.remaining == 3 and timer.total == 3 and timer.countdown_text() == "3s", "Optional auto-return")
	check(timer.advance(2) == "" and timer.countdown_text() == "1s" and is_equal_approx(timer.fraction(),35.0/45), "Return countdown frozen fight bar")
	check(timer.advance(1) == "post_fight_expired" and timer.advance(100) == "" and returns.size() == 1, "Return one-shot")

func _ready_model() -> void:
	var timer: StageTimerModel = StageTimerModel.new(config)
	var expiries: Array[int] = []
	timer.pick_expired.connect(func(): expiries.append(1))
	timer.begin_pick(1)
	check(bool(timer.snapshot().can_ready), "Ready available")
	check(timer.request_ready() and timer.remaining == 0 and expiries.size() == 1, "Ready expires pick")
	check(not timer.request_ready() and not bool(timer.snapshot().can_ready), "Ready one-shot")
	timer.begin_fight()
	check(not timer.request_ready(), "No Ready in fight")
	timer.finish_fight("WIN",100)
	check(not timer.request_ready(), "No Ready in result")
	timer.begin_pick(2)
	timer.set_paused("area",true)
	check(not timer.request_ready() and not bool(timer.snapshot().can_ready), "No Ready paused")
	timer.set_paused("area",false)
	check(timer.request_ready() and expiries.size() == 2, "Ready re-armed")

func _unit(board: BoardModel, id: String, x: int, y: int = 0, placeable: bool = true, counts: bool = true) -> void:
	var unit: UnitData = UnitData.new(id,id,"Common",1,x,y,placeable,true,counts)
	check(board.add_unit(unit), "Legal test unit " + id)

func _bench(level: int, count: int, species: String = "pikachu") -> BoardModel:
	var board: BoardModel = BoardModel.new()
	board.set_level(level)
	for i in range(count):
		_unit(board, "%s#%d" % [species,i],i)
	return board

func _place(board: BoardModel, custom_types: Dictionary = {}) -> Array[Dictionary]:
	return LazyTeam.place(board, types if custom_types.is_empty() else custom_types, stats, config.lazy_team)

func _lazy() -> void:
	var b: BoardModel = _bench(3,3)
	var moves: Array[Dictionary] = _place(b)
	check(moves.size() == 3 and b.team_size() == 3, "Three empty slots filled")
	for i in range(moves.size()):
		check(str(moves[i].id) == "pikachu#%d" % i and moves[i].from == Vector2i(i,0) and moves[i].to == Vector2i(i,3), "Leftmost first and melee front")
	check(_place(b).is_empty(), "Full team unchanged")
	b = _bench(3,3)
	_unit(b,"charmander#1",0,3)
	moves = _place(b)
	check(moves.size() == 2 and moves[0].to == Vector2i(1,3) and b.team_size() == 3, "Partial cap and occupied cell")
	check(_place(BoardModel.new()).is_empty(), "Empty bench")
	b = BoardModel.new()
	_unit(b,"egg",0,0,false)
	_unit(b,"pikachu#7",6)
	_unit(b,"pikachu#5",5)
	moves = _place(b)
	check(moves.size() == 2 and str(moves[0].id) == "pikachu#5" and str(moves[1].id) == "pikachu#7", "Skip unplaceable; sort by bench x")
	check(b.get_unit("egg").position_y == 0 and str(moves[1].species) == "pikachu", "Egg stays, suffix stripped")
	# BoardModel has exactly eight bench cells. Level nine needs one already
	# deployed unit; do not bypass add_unit to manufacture an illegal bench.
	for level in range(2,10):
		b = _bench(level,8)
		var predeployed: int = 1 if level == 9 else 0
		if predeployed:
			_unit(b,"charmander#front",0,3)
		moves = _place(b)
		check(moves.size() == level - predeployed, "Cap moves level " + str(level))
		check(b.team_size() == level, "Cap team level " + str(level))
		for i in range(moves.size()):
			var index: int = i + predeployed
			check(moves[i].to == Vector2i(index % 8,3 if index < 8 else 2), "Melee spill and row order")
	var custom: Dictionary = {"pikachu":["DARK"],"gastly":["DARK"]}
	b = _bench(2,2)
	moves = _place(b,custom)
	check(moves[0].to == Vector2i(0,1) and moves[1].to == Vector2i(1,1), "Dark melee back")
	for species in ["gastly","squirtle","abra"]:
		b = _bench(2,2,species)
		moves = _place(b,custom)
		check(moves[0].to == Vector2i(0,2 if species == "gastly" else 1), "Range row " + species)
	# Non-counting occupied rows allow us to verify the third preference
	# without exceeding the legal nine-member counted team cap.
	b = _bench(2,2,"gastly")
	for y in [2,1]:
		for x in range(8):
			_unit(b,"nest#%d_%d" % [x,y],x,y,true,false)
	moves = _place(b)
	check(moves.size() == 2 and moves[0].to == Vector2i(0,3), "Range 2 falls through rows 2,1,3")
	b = BoardModel.new()
	b.set_level(2)
	_unit(b,"nest",0,0,true,false)
	_unit(b,"pikachu#1",1)
	_unit(b,"pikachu#2",2)
	moves = _place(b)
	check(moves.size() == 2 and b.team_size() == 1 and b.get_unit("pikachu#2").position_y == 0, "Fixed iteration count for non-counting unit")
	b = _bench(2,2)
	b.gold = 17
	b.get_unit("pikachu#0").items.assign(["magnet"])
	b.set_phase(BoardModel.PHASE_FIGHT)
	check(_place(b).is_empty(), "No placement in fight")
	b.set_phase(BoardModel.PHASE_PICK)
	check(LazyTeam.place(b,types,stats,{"enabled":false}).is_empty(), "Disabled lazy team")
	var other: BoardModel = _bench(2,2)
	moves = _place(b)
	check(moves == _place(other), "Deterministic move list")
	check(b.gold == 17 and b.get_unit("pikachu#0").items == ["magnet"], "Gold and items untouched")

func _main(mode: int, areas: bool = false):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.phase_timers_mode = mode
	main.area_selection_enabled = areas
	root.add_child(main)
	main.set_process(false)
	return main

func _key(main, key: int, shift: bool = false, echo: bool = false) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.shift_pressed = shift
	event.echo = echo
	main._unhandled_input(event)

func _scene() -> void:
	var main = _main(StageTimerModel.MODE_ON)
	var timer: StageTimerModel = main.stage_timer
	check(timer != null and timer.phase == "PICK" and timer.total == 20, "Explicit timer gate")
	check(main.board.model.team_size() == 0, "Initial empty deployed team")
	main._process(10)
	check(timer.remaining == 19.75 and main.combat == null, "Frame delta clamped")
	timer.begin_pick(1)
	main.advance_phase_timer(19.9)
	check(main.combat == null and main.board.model.phase == "PICK", "No early fight")
	main.advance_phase_timer(0.2)
	check(main.combat != null and main.board.model.phase == "FIGHT" and timer.phase == "FIGHT" and timer.total == 45, "Automatic fight")
	check(main.last_lazy_moves.size() == 2 and main.board.model.team_size() == 2, "Auto-placed bench")
	check(not main.ready_now(), "No Ready during fight")
	var before: int = main.combat.time_ms
	main.advance_phase_timer(100)
	check(main.combat.time_ms == before and timer.remaining == 45, "No wall-clock combat stepping")
	main.advance_fight(20)
	check(is_equal_approx(timer.remaining,45.0-float(main.combat.time_ms)/1000.0), "Combat tick sync")
	while not main.combat.finished:
		main.advance_fight(20)
	check(timer.phase == "POST_FIGHT" and timer.fight_result == main.combat.result, "Natural combat finish")
	check(timer.countdown_text() == "Done", "Manual Return remains")
	main.end_fight()
	check(timer.phase == "PICK" and timer.stage == main.economy.round_number and timer.remaining == StagesData.pick_seconds(config,timer.stage), "New round full timer")
	# Winning stage 1 raised the level to 3, so one slot is open and the bench still holds units.
	var open_slots: int = main.board.model.max_team_size() - main.board.model.team_size()
	check(open_slots == 1 and main.ready_now() and main.last_lazy_moves.size() == open_slots, "Ready fills the open team slot")
	check(not main.ready_now(), "Second Ready ignored")
	var stage: int = main.economy.round_number
	main.end_fight()
	check(timer.stage == stage and timer.remaining == timer.total and timer.phase == "PICK", "Early Return restarts same stage")
	_key(main,KEY_R,true)
	_key(main,KEY_R,false,true)
	_key(main,KEY_SPACE)
	check(main.combat == null, "Shift, echo, Space ignored")
	_key(main,KEY_R)
	check(main.combat != null and timer.phase == "FIGHT", "R starts fight")
	var combat: CombatModel = main.combat
	_key(main,KEY_R)
	check(main.combat == combat, "R during fight ignored")
	main.combat.time_ms = CombatData.LIMIT - 20
	main.advance_fight(20)
	check(main.combat.finished and main.combat.result == "DRAW" and timer.timed_out and timer.fraction() == 0.0, "Forced timeout draw")
	main.end_fight()
	main.dev_jump_to_stage(5)
	check(timer.stage == 5 and timer.total == 40 and timer.remaining == 40, "Dev jump re-arms timer")
	main.free()
	main = _main(StageTimerModel.MODE_ON)
	main.hud.phase_button.pressed.emit()
	check(main.combat != null and main.board.model.team_size() == 0 and main.last_lazy_moves.is_empty() and main.stage_timer.phase == "FIGHT", "DEV Fight bypasses lazy fill")
	main.hud.phase_button.pressed.emit()
	check(main.combat == null and main.stage_timer.phase == "PICK", "DEV Return")
	main.free()
	main = _main(StageTimerModel.MODE_ON,true)
	timer = main.stage_timer
	check(main.area.is_open() and timer.is_paused(), "Area pauses initial timer")
	main.advance_phase_timer(1000)
	check(timer.remaining == 20 and main.combat == null and not main.ready_now(), "Cannot skip area picker")
	main.area.advance_timer(12)
	main.area.advance_timer(12)
	check(not main.area.is_open(), "Area and starter auto-picked")
	main.advance_phase_timer(1)
	check(timer.remaining == 19 and not timer.is_paused(), "Resume full stage")
	main.free()

func _hud() -> void:
	var main = _main(StageTimerModel.MODE_ON)
	await process_frame
	var hud: BoardHUD = main.hud
	check(hud.timeline.get_rect() == TimerLayout.TIMELINE and hud.timeline.visible, "Timeline location")
	check(hud.stage_header.get_rect() == HudLayout.STAGE and hud.timer_bar.get_rect() == HudLayout.TIMER, "Header and bar unchanged")
	check(hud.phase_chip.get_rect() == TimerLayout.PHASE_CHIP and hud.countdown_label.get_rect() == TimerLayout.COUNTDOWN and hud.ready_button.get_rect() == TimerLayout.READY, "Timeline child geometry")
	var children: Array[Control] = [hud.phase_chip,hud.countdown_label,hud.ready_button]
	for i in range(6):
		check(hud.timeline_badges[i].get_rect() == TimerLayout.badge(i), "Badge rect")
		check(hud.badge_tag_labels[i].get_rect() == TimerLayout.BADGE_TAG and hud.badge_number_labels[i].get_rect() == TimerLayout.BADGE_NUMBER, "Badge child rects")
		children.append(hud.timeline_badges[i])
	for i in range(children.size()):
		check(Rect2(Vector2.ZERO,TimerLayout.TIMELINE.size).encloses(children[i].get_rect()), "Child enclosed")
		for j in range(i):
			check(not children[i].get_rect().intersects(children[j].get_rect()), "Disjoint children")
	var rects: Array[Rect2] = [HudLayout.LEFT_RAIL,HudLayout.LOGO,HudLayout.RAIL_BUTTON,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.SYNERGY_ROW,HudLayout.STAGE,HudLayout.TIMER,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ODDS,HudLayout.LOCK,HudLayout.REFRESH,HudLayout.POOL_TOP,HudLayout.POOL_BOTTOM,HudLayout.LEVEL,HudLayout.BUY_XP,HudLayout.XP,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,HudLayout.ATLAS,Rect2(336,56,200,30),Rect2(634.5,146.5,747,699)]
	for i in range(8):
		rects.append(HudLayout.player_cell(i))
		rects.append(HudLayout.hp_pill(i))
	for i in range(6):
		rects.append(HudLayout.card(i))
	for i in range(5):
		rects.append(HudLayout.rail_button(i))
	check(HudLayout.VIEWPORT.encloses(TimerLayout.TIMELINE), "Strip enclosed")
	for r in rects:
		check(not TimerLayout.TIMELINE.intersects(r), "Strip disjoint from pinned rect")
	check(TimerLayout.TIMELINE.intersects(GameOverView.PANEL), "Documented game-over overlap")
	check(hud.phase_chip_label.text == "PICK" and hud.countdown_label.text == "20s" and hud.ready_button.visible and not hud.ready_button.disabled, "Pick view")
	var tags: Array[String] = ["AREA","PVE","PVE","PVP","PVP","PVP"]
	for i in range(6):
		check(hud.badge_tag_labels[i].text == tags[i] and hud.badge_number_labels[i].text == str(i+1), "Initial stage badge")
		check(_style(hud.timeline_badges[i]).border_color == (HudStyle.GOLD if i == 0 else Color.BLACK), "Current badge border")
		check(_style(hud.timeline_badges[i]).bg_color == (Color("#4f8f3a") if i < 3 else HudStyle.DEEP), "Badge PvE/PvP fill")
	main.advance_phase_timer(5)
	check(hud.countdown_label.text == "15s" and is_equal_approx(hud.timer_fill.size.x,(HudLayout.TIMER.size.x-8)*0.75), "Pick bar drains")
	main.advance_phase_timer(10)
	check(hud.countdown_label.text == "5s" and hud.countdown_label.get_theme_color("font_color") == HudStyle.NEGATIVE and _style(hud.timer_fill).bg_color == HudStyle.NEGATIVE, "Low timer red")
	main.stage_timer.set_paused("custom",true)
	main.advance_phase_timer(100)
	check(is_equal_approx(hud.countdown_label.modulate.a,0.55) and hud.ready_button.disabled and hud.countdown_label.text == "5s", "Paused dim and disable")
	main.stage_timer.set_paused("custom",false)
	main.advance_phase_timer(0)
	hud.ready_button.pressed.emit()
	check(hud.phase_chip_label.text == "FIGHT" and hud.countdown_label.text == "45s" and not hud.ready_button.visible, "Ready button/Fight view")
	check(_fits(hud.phase_chip_label) and _fits(hud.countdown_label) and _fits(hud.ready_button), "Fight and Ready text fits")
	main.advance_fight(500)
	check(is_equal_approx(hud.timer_fill.size.x,(HudLayout.TIMER.size.x-8)*main.stage_timer.fraction()), "Fight bar follows model")
	for entity in main.combat.entities:
		if entity.team == 1:
			entity.hp = 0
	main.advance_fight(20)
	check(hud.phase_chip_label.text == "RESULT" and hud.countdown_label.text == "Done" and _fits(hud.phase_chip_label), "Result view")
	main.end_fight()
	main.dev_jump_to_stage(19)
	check(hud.badge_tag_labels[0].text == "PVE" and hud.badge_tag_labels[1].text == "EMERA" and _fits(hud.badge_tag_labels[1]), "Upcoming Emera")
	check(_style(hud.timeline_badges[0]).border_color == HudStyle.GOLD and _style(hud.timeline_badges[1]).border_color == Color.BLACK, "Only current gold")
	main.dev_jump_to_stage(20)
	check(hud.badge_tag_labels[0].text == "EMERA" and main.stage_timer.total == 50, "Stage 20 badge")
	main.dev_jump_to_stage(38)
	for i in range(6):
		check(hud.timeline_badges[i].visible == (i < 3), "Hide past max")
	main._show_game_over(38)
	main.advance_phase_timer(100)
	check(not hud.timeline.visible and main.stage_timer.is_paused() and not main.ready_now() and main.combat == null, "Game-over hides and pauses strip")
	main.free()

func _style(panel: Panel) -> StyleBoxFlat:
	return panel.get_theme_stylebox("panel") as StyleBoxFlat

func _fits(c: Control) -> bool:
	var face: Font = c.get_theme_font("font")
	var value: String = str(c.get("text"))
	return face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,c.get_theme_font_size("font_size")).x <= c.size.x

func _regression() -> void:
	for mode in [StageTimerModel.MODE_AUTO,StageTimerModel.MODE_OFF]:
		var main = _main(mode)
		await process_frame
		main._process(0)
		check(main.stage_timer == null and not main.hud.timeline.visible, "Headless/off gate")
		check(not main.ready_now(), "No Ready without gate")
		_key(main,KEY_R)
		check(main.combat == null and main.hud.timer_fill.size.x == HudLayout.TIMER.size.x-8, "R inert and full bar")
		main.start_fight()
		check(main.combat != null and main.board.model.team_size() == 0, "Legacy start_fight")
		main.end_fight()
		check(main.hud.timer_fill.size.x == HudLayout.TIMER.size.x-8, "Legacy full bar after return")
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
		"res://tests/test_ui_polish.gd": "5479fc89b721f02d5a51547cbb8c2fa60c7ecaf736e560ea0d1b4cdf4b5a6f4c",
		"res://tests/test_unit_detail.gd": "a2440dd373437b3d8c995b32649c39030b1dd08854e0061ba1d6018f7ac104e5",
		"res://scripts/hud_layout.gd": "bacad99888ed81e52da17576466b541269910531f3254e6c0d23dbcbcab81973",
		"res://scripts/combat_model.gd": "e2bc08bd0c8572fb06422e777fbf86c751a90ac24551c68496df0fcc83253cd1",
		"res://scripts/combat_data.gd": "17ad5253b7256d0fe9e25742904ca60022bd5a2734b60114e6443a22aa246f03",
		"res://scripts/board_model.gd": "430c1da916f2b2799cc4b37f49bf929b6931072b36d7572955b3e8c999075cbd",
		"res://scripts/unit_data.gd": "2e8c45e7954a17a1feac89790db34c0b00c7a7322b596e667bd3005275be90be",
		"res://scripts/lobby_model.gd": "13342bea8ae840e0552ba33f5c8693b108ce9255408bb78cd48b26e0c52e81b9",
		"res://scripts/economy_model.gd": "614bf27230a105dbdbfe83d32d63be5b9cba16eec1a68d8909010240eb6b0c9d",
		"res://scripts/area_model.gd": "3d4e674ef897e0f4fe9da19c8f618b2f5c5ff01fada94b7b5fad33b63c967784",
		"res://data/areas.json": "9d23a63f756e6cbf358d76acb121a223d0072997817f364ebe3b3203a5272d97",
		"res://data/bots.json": "17a272617aac8716a57fbe7d615041377521ba5c862ec0ef8219c8fb7bc31448",
		"res://data/combat_stats.json": "652f19dd56a2d76d8ab8df57ead611124909cd2a0bf0340f749586c33372ae00",
		"res://data/economy.json": "78b939a68e82c459bea7dc75c747afad9b4b0f6623b28a06f3636ed93996c6cb",
		"res://data/emeras.json": "05b51b4a1a199d280d8deeba4268470a901bd0cec5e160874844ccc23e1f8f5d",
		"res://data/evolution.json": "34f8c4e5134ce10072b95926f284818d2fe7bd8531cc055c1a087135b1285b99",
		"res://data/items.json": "7fdfff12cc1d23fecfa389cbd12719152da10b0cc42de6f64b33ebf14e276efa",
		"res://data/lobby.json": "dfbf3d3144092cfb9cbc3dfc2a4cab9241eb7a047a703949f43bc8e26ed5fbaa",
		"res://data/synergies.json": "57326424a9bea00dc064562cba8565d4482a00a0c5a4c6dcc277101f0e4e6a3d",
		"res://data/stages.json": "c3a1e3b6833a4487f52651cb6a36a15ca34e5f6e1fe78426ed49bd16d3728a99",
	}
	for path in pins:
		check(FileAccess.get_sha256(path) == str(pins[path]), "SHA-256 pin " + str(path))
