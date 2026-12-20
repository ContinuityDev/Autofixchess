extends LobbyModel
class_name BotsV2LobbyModel

# Upgraded PAC-style lobby model (bots_v2): preserves bot items and berries on
# current_board() and runs bot-vs-bot simulations through the full active combat
# stack (star scaling, wave 1/2/U1/eggs/evolutions species, item effects, berries,
# and S1/S2/S3 synergies).

var sim_roster_config: Dictionary = {}
var sim_unique_config: Dictionary = {}
var sim_eggs_config: Dictionary = {}
var sim_evolutions_config: Dictionary = {}
var sim_item_effects_config: Dictionary = {}
var sim_berries_config: Dictionary = {}
var sim_synergy_config: Dictionary = {}
var sim_s2_config: Dictionary = {}
var sim_s2_enemy_synergies: bool = true
var sim_s3_config: Dictionary = {}
var sim_emera_params: Dictionary = {}

func _init(seed: int = 1, p_config: Dictionary = {}, p_bots_data: Dictionary = {}, p_evolution: Dictionary = {}) -> void:
	super._init(seed, p_config, p_bots_data, p_evolution)

func current_board(player_id: String) -> Array[Dictionary]:
	var units: Array[Dictionary] = []
	if player_id == "self":
		return self_board.duplicate(true)
	var p: Dictionary = player(player_id)
	if p.is_empty():
		return units
	var bot: Dictionary = _bots_by_id[str((p.bot as Dictionary).bot_id)]
	var steps: Array = bot.steps
	var step_idx := clampi(int((p.bot as Dictionary).step), 0, steps.size() - 1)
	var step: Dictionary = steps[step_idx]
	for u in step.board:
		var ud: Dictionary = u
		var items_copy: Array[String] = []
		for it in ud.get("items", []):
			items_copy.append(str(it))
		var entry: Dictionary = {
			"id": str(ud.name),
			"x": int(ud.x),
			"y": int(ud.y),
			"stars": int(ud.stars),
			"items": items_copy
		}
		var berry := str(ud.get("berry", ""))
		if not berry.is_empty():
			entry["berry"] = berry
		units.append(entry)
	return units

func create_sim_model(seed: int) -> CombatModel:
	var model: CombatModel
	if not sim_item_effects_config.is_empty() and not sim_berries_config.is_empty() and not sim_s2_config.is_empty() and not sim_s3_config.is_empty():
		var s3 := SynergyS3CombatModel.new(seed)
		s3.effects_config = sim_item_effects_config
		s3.berries_config = sim_berries_config
		s3.s2_config = sim_s2_config
		s3.s2_enemy_synergies = sim_s2_enemy_synergies and bool(sim_s2_config.get("enemy_synergies", true))
		s3.s3_config = sim_s3_config
		model = s3
	elif not sim_item_effects_config.is_empty() and not sim_berries_config.is_empty() and not sim_s2_config.is_empty():
		var s2 := SynergyEffectsCombatModel.new(seed)
		s2.effects_config = sim_item_effects_config
		s2.berries_config = sim_berries_config
		s2.s2_config = sim_s2_config
		s2.s2_enemy_synergies = sim_s2_enemy_synergies and bool(sim_s2_config.get("enemy_synergies", true))
		model = s2
	elif not sim_item_effects_config.is_empty() and not sim_berries_config.is_empty():
		var bm := BerryCombatModel.new(seed)
		bm.effects_config = sim_item_effects_config
		bm.berries_config = sim_berries_config
		model = bm
	elif not sim_item_effects_config.is_empty():
		var im := ItemCombatModel.new(seed)
		im.effects_config = sim_item_effects_config
		model = im
	else:
		model = CombatModel.new(seed)
	model.star_stats = evolution.get("star_stats", {})
	model.star_no_merge = evolution.get("no_merge", [])
	model.star_max_stars = int(evolution.get("max_stars", 3))
	if not sim_eggs_config.is_empty():
		EggData.inject_species(sim_eggs_config, model)
	if not sim_evolutions_config.is_empty():
		EvoData.inject_species(sim_evolutions_config, model)
	if not sim_roster_config.is_empty():
		RosterData.inject_species(sim_roster_config, model)
	if not sim_unique_config.is_empty():
		UniqueData.inject_species(sim_unique_config, model)
	if not sim_synergy_config.is_empty():
		model.use_synergies = true
		model.synergy_config = sim_synergy_config
		var max_depth: int = int(sim_synergy_config.get("ground_max_depth", 5))
		model.synergy_context = {"ground_depth": clampi(stage - 1, 0, max_depth)}
	if not sim_emera_params.is_empty():
		model.emera_params = sim_emera_params.duplicate(true)
	return model

func simulate_matchup(blue_id: String, red_id: String, seed: int) -> Dictionary:
	var blue: Array[Dictionary] = current_board(blue_id)
	var red: Array[Dictionary] = current_board(red_id)
	if blue.is_empty() or red.is_empty():
		return {
			"result": "DRAW" if blue.is_empty() and red.is_empty() else ("LOSS" if blue.is_empty() else "WIN"),
			"blue_survivors": blue.size(),
			"red_survivors": red.size()
		}
	var units: Array[UnitData] = []
	var held_map: Dictionary = {}
	for i in range(blue.size()):
		var u: Dictionary = blue[i]
		var uid := "%s#%d" % [str(u.id), i]
		var ud := UnitData.new(uid, str(u.id), "Common", int(u.stars), int(u.x), int(u.y))
		for it in u.get("items", []):
			ud.items.append(str(it))
		units.append(ud)
		var b_berry := str(u.get("berry", ""))
		if not b_berry.is_empty():
			held_map[uid] = b_berry
	for i in range(red.size()):
		var r: Dictionary = red[i]
		var r_berry := str(r.get("berry", ""))
		if not r_berry.is_empty():
			held_map["enemy_%d" % i] = r_berry
	var model: CombatModel = create_sim_model(seed)
	if model is BerryCombatModel:
		(model as BerryCombatModel).held = held_map
	model.setup(units, red)
	model.run_until_finished(CombatData.LIMIT)
	return {
		"result": model.result if model.finished else "DRAW",
		"blue_survivors": survivors(model, 0),
		"red_survivors": survivors(model, 1)
	}
