extends SceneTree

# Upgraded PAC-style bots (bots_v2) reference. Run from the project root after --import:
#   godot --headless --path . --script /absolute/path/to/tools/bots_v2_reference.gd
# Goldens never print Vector2 / Rect2 / floats with str().

var roster_cfg: Dictionary
var unique_cfg: Dictionary
var items_cfg: Dictionary
var effects_cfg: Dictionary
var berries_cfg: Dictionary
var evo_cfg: Dictionary
var syn_cfg: Dictionary
var s2_cfg: Dictionary
var s3_cfg: Dictionary
var lobby_cfg: Dictionary
var bots_v2: Dictionary
var fails: int = 0

func _initialize() -> void:
	roster_cfg = RosterData.load_config(2)
	unique_cfg = UniqueData.load_config()
	items_cfg = ItemData.load_config()
	effects_cfg = ItemEffectsData.load_config()
	berries_cfg = BerryData.load_config()
	evo_cfg = EvolutionData.load_config()
	RosterData.inject_evolution(roster_cfg, evo_cfg)
	syn_cfg = SynergyModel.load_config()
	RosterData.inject_types(roster_cfg, syn_cfg)
	UniqueData.inject_types(unique_cfg, syn_cfg)
	s2_cfg = SynergyEffectsData.load_config()
	SynergyEffectsData.inject_synergy_config(s2_cfg, syn_cfg)
	s3_cfg = SynergyS3Data.load_config()
	SynergyS3Data.inject_synergy_config(s3_cfg, syn_cfg)
	lobby_cfg = LobbyData.load_config()
	bots_v2 = BotsV2Data.load_bots(BotsV2Data.PATH, roster_cfg, unique_cfg, items_cfg, berries_cfg, evo_cfg)
	if bots_v2.is_empty():
		print("REFERENCE fails=1 (data/bots_v2/bots_v2.json missing or invalid)")
		quit(1)
		return
	_data_summary()
	_per_bot_summary()
	_enemy_items_and_berries()
	_bot_vs_bot_sims()
	_lobby_progression()
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)

func _new_lobby(seed: int) -> BotsV2LobbyModel:
	var lm := BotsV2LobbyModel.new(seed, lobby_cfg, bots_v2, evo_cfg)
	lm.sim_roster_config = roster_cfg
	lm.sim_unique_config = unique_cfg
	lm.sim_item_effects_config = effects_cfg
	lm.sim_berries_config = berries_cfg
	lm.sim_synergy_config = syn_cfg
	lm.sim_s2_config = s2_cfg
	lm.sim_s2_enemy_synergies = true
	lm.sim_s3_config = s3_cfg
	return lm

func _data_summary() -> void:
	var w1_d: Dictionary = RosterData.load_config(1)
	var w1_sp: Dictionary = w1_d.get("species", {})
	var w2_sp: Dictionary = roster_cfg.get("species", {})
	var u1_sp: Dictionary = unique_cfg.get("species", {})
	var seen_sp: Dictionary = {}
	var seen_items: Dictionary = {}
	var grp := {"base": 0, "wave1": 0, "wave2": 0, "u1": 0}
	var total_units := 0
	var total_items := 0
	var total_berries := 0
	var bots: Array = bots_v2.bots
	for b in bots:
		for st in (b as Dictionary).steps:
			for u in (st as Dictionary).board:
				var ud: Dictionary = u
				var sp := str(ud.name)
				seen_sp[sp] = true
				total_units += 1
				if u1_sp.has(sp):
					grp["u1"] = int(grp["u1"]) + 1
				elif w1_sp.has(sp):
					grp["wave1"] = int(grp["wave1"]) + 1
				elif w2_sp.has(sp):
					grp["wave2"] = int(grp["wave2"]) + 1
				else:
					grp["base"] = int(grp["base"]) + 1
				for it in ud.get("items", []):
					seen_items[str(it)] = true
					total_items += 1
				if not str(ud.get("berry", "")).is_empty():
					total_berries += 1
	print("DATA format=%s version=%d bots=%d species=%d placements=%d base=%d wave1=%d wave2=%d u1=%d items=%d distinct_items=%d berries=%d" % [
		str(bots_v2.format), int(bots_v2.version), bots.size(), seen_sp.size(), total_units,
		int(grp["base"]), int(grp["wave1"]), int(grp["wave2"]), int(grp["u1"]),
		total_items, seen_items.size(), total_berries
	])

func _step_item_count(step: Dictionary) -> int:
	var n := 0
	for u in step.board:
		n += ((u as Dictionary).get("items", []) as Array).size()
	return n

func _per_bot_summary() -> void:
	for b in bots_v2.bots:
		var bd: Dictionary = b
		var steps: Array = bd.steps
		var s0: Dictionary = steps[0]
		var s15: Dictionary = steps[mini(15, steps.size() - 1)]
		var s30: Dictionary = steps[steps.size() - 1]
		print("BOT id=%s name=%s elo=%d avatar=%s steps=%d s0=%d/%d s15=%d/%d s30=%d/%d" % [
			str(bd.id), str(bd.name), int(bd.elo), str(bd.avatar), steps.size(),
			(s0.board as Array).size(), _step_item_count(s0),
			(s15.board as Array).size(), _step_item_count(s15),
			(s30.board as Array).size(), _step_item_count(s30)
		])

func _enemy_items_and_berries() -> void:
	var lm := _new_lobby(1)
	# Find the Venusaur bot step that carries a berry and test it in full S3 combat.
	var venusaur_id := "57247fc1-9d59-4dcb-8efc-910dd799557c"
	var vbot: Dictionary = {}
	for b in bots_v2.bots:
		if str((b as Dictionary).id) == venusaur_id:
			vbot = b
			break
	var berry_step := -1
	var steps: Array = vbot.get("steps", [])
	for si in range(steps.size()):
		for u in (steps[si] as Dictionary).board:
			if not str((u as Dictionary).get("berry", "")).is_empty():
				berry_step = si
				break
		if berry_step >= 0:
			break
	var enemies: Array[Dictionary] = []
	var held_map: Dictionary = {}
	var step_board: Array = (steps[berry_step] as Dictionary).board
	for i in range(step_board.size()):
		var u: Dictionary = step_board[i]
		var its: Array[String] = []
		for it in u.get("items", []):
			its.append(str(it))
		enemies.append({"id": str(u.name), "x": int(u.x), "y": int(u.y), "stars": int(u.stars), "items": its})
		var br := str(u.get("berry", ""))
		if not br.is_empty():
			held_map["enemy_%d" % i] = br
	var p_units: Array[UnitData] = [
		UnitData.new("larvitar#0", "larvitar", "Common", 3, 1, 1),
		UnitData.new("aron#1", "aron", "Common", 3, 2, 1),
		UnitData.new("swinub#2", "swinub", "Common", 3, 3, 1),
		UnitData.new("machop#3", "machop", "Common", 3, 4, 1),
		UnitData.new("aerodactyl#4", "aerodactyl", "Unique", 1, 5, 1),
		UnitData.new("gible#5", "gible", "Common", 3, 6, 1),
		UnitData.new("charmander#6", "charmander", "Common", 3, 0, 1),
	]
	p_units[0].items.append("shell_bell")
	p_units[4].items.append("assault_vest")
	lm.stage = berry_step + 1
	var cm: CombatModel = lm.create_sim_model(42)
	if cm is BerryCombatModel:
		(cm as BerryCombatModel).held = held_map
	cm.setup(p_units, enemies)
	var enemy_cnt := 0
	var enemy_items := 0
	var enemy_berries := 0
	for e in cm.entities:
		if e.team == 1:
			enemy_cnt += 1
			enemy_items += e.items.size()
			if cm is BerryCombatModel and (cm as BerryCombatModel).berry_state.has(e.id):
				enemy_berries += 1
	var s2_syn_cnt := 0
	if cm is SynergyEffectsCombatModel:
		var t1: Dictionary = (cm as SynergyEffectsCombatModel).s2_team.get(1, {})
		s2_syn_cnt = (t1.get("counts", {}) as Dictionary).size()
	cm.run_until_finished(CombatData.LIMIT)
	var eaten_enemy := 0
	if cm is BerryCombatModel:
		for ev in (cm as BerryCombatModel).eaten:
			if str((ev as Dictionary).get("id", "")).begins_with("enemy_"):
				eaten_enemy += 1
	print("COMBAT_BERRY step=%d enemies=%d items=%d berries=%d enemy_syn_types=%d result=%s time=%d p_surv=%d e_surv=%d enemy_berries_eaten=%d" % [
		berry_step, enemy_cnt, enemy_items, enemy_berries, s2_syn_cnt,
		cm.result, cm.time_ms, LobbyModel.survivors(cm, 0), LobbyModel.survivors(cm, 1), eaten_enemy
	])

func _bot_vs_bot_sims() -> void:
	var lm := _new_lobby(1)
	var bot_ids: Array[String] = []
	for p in lm.players:
		if not bool((p as Dictionary).is_self):
			bot_ids.append(str((p as Dictionary).id))
	for target_stage in [4, 12, 20, 28]:
		while lm.stage < target_stage:
			lm.advance_stage(lm.stage + 1)
		var b0 := bot_ids[0]
		var b1 := bot_ids[bot_ids.size() - 1]
		var sim := lm.simulate_matchup(b0, b1, 1000 + target_stage)
		var board0 := lm.current_board(b0)
		var board1 := lm.current_board(b1)
		var items0 := 0
		for u in board0:
			items0 += ((u as Dictionary).get("items", []) as Array).size()
		var items1 := 0
		for u in board1:
			items1 += ((u as Dictionary).get("items", []) as Array).size()
		print("SIM stage=%d blue=%s(%du,%di) vs red=%s(%du,%di) result=%s b_surv=%d r_surv=%d" % [
			target_stage, b0, board0.size(), items0, b1, board1.size(), items1,
			str(sim.result), int(sim.blue_survivors), int(sim.red_survivors)
		])

func _lobby_progression() -> void:
	var lm := _new_lobby(7)
	var self_units: Array[UnitData] = [
		UnitData.new("aron#0", "aron", "Common", 2, 1, 1),
		UnitData.new("swinub#1", "swinub", "Common", 2, 2, 1),
		UnitData.new("aerodactyl#2", "aerodactyl", "Unique", 1, 3, 1),
	]
	self_units[0].items.append("assault_vest")
	self_units[2].items.append("choice_specs")
	var all_st := BotsV2Data.all_stats(roster_cfg, unique_cfg)
	lm.self_board = BotsV2Data.build_self_board(self_units, all_st, {"aron#0": "oran_berry"})
	print("SELF_BOARD count=%d first_items=%d first_berry=%s" % [
		lm.self_board.size(), ((lm.self_board[0] as Dictionary).items as Array).size(),
		str((lm.self_board[0] as Dictionary).get("berry", ""))
	])
	for st_i in range(1, 16):
		if st_i > 1:
			lm.advance_stage(st_i)
		var opp := lm.begin_round(st_i)
		if opp.is_empty():
			break
		var e_list: Array = opp.get("enemies", [])
		var e_items := 0
		for e in e_list:
			e_items += ((e as Dictionary).get("items", []) as Array).size()
		var res := lm.resolve_round("WIN", 0, 2)
		if st_i in [1, 4, 8, 12, 15]:
			print("LOBBY stage=%d kind=%s opp=%s units=%d items=%d alive=%d self_rank=%d self_hp=%d" % [
				st_i, str(opp.kind), str(opp.opponent_id), e_list.size(), e_items,
				lm.alive_count(), int(res.self_rank), lm.self_life()
			])
