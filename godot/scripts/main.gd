extends Control

const HUD_SCRIPT = preload("res://scripts/hud.gd")

var emera: EmeraModel
var emera_orb: EmeraOrb
var atlas_panel: AtlasPanel
var emera_rng := RandomNumberGenerator.new()
var emera_enabled := true
var _emera_sounds: Dictionary = {}
var unit_detail: UnitDetailPanel
var inventory: InventoryModel
var item_rng := RandomNumberGenerator.new()
var item_dock: ItemDock
var board: BoardView
var hud: BoardHUD
var sell_zone_node: SellZone
var combat: CombatModel
var combat_view: CombatView
var fight_accumulator := 0.0
var economy: EconomyModel
var shop: ShopModel
var shop_view: ShopView
var _result_recorded := false
var lobby: LobbyModel
var lobby_enabled: bool = true
var current_opponent: Dictionary = {}
var game_over_view: GameOverView
static var _next_lobby_seed: int = 0
var _legacy_life: int = 100
var player_life: int:
	get:
		return maxi(0, lobby.self_life()) if lobby != null else _legacy_life
	set(value):
		if lobby != null:
			lobby.set_self_life(value)
		else:
			_legacy_life = value
var synergy_config: Dictionary = {}
var evolution_config: Dictionary = {}
# Tests or alternate modes can opt out before the scene enters the tree.
var area_selection_enabled := true
var area: AreaModel
var area_picker: AreaPickerView
var phase_timers_mode: int = StageTimerModel.MODE_AUTO
var stage_timer: StageTimerModel
var stages_config: Dictionary = {}
var last_lazy_moves: Array[Dictionary] = []
var pve_mode: int = PveModel.MODE_AUTO
var pve: PveModel
var pve_config: Dictionary = {}
var pve_panel: PveRewardPanel
var last_pve_summary: Dictionary = {}
var _pve_round_active: bool = false
var carousel_mode: int = CarouselModel.MODE_AUTO
var carousel: CarouselModel
var carousel_config: Dictionary = {}
var carousel_view: CarouselView
var last_carousel_summary: Dictionary = {}
var _carousel_finalized: int = 0
var additional_picks_mode: int = AdditionalPicksModel.MODE_AUTO
var additional_picks: AdditionalPicksModel
var additional_picks_config: Dictionary = {}
var additional_picks_panel: AdditionalPicksPanel
var additional_picks_badge: AdditionalPicksBadge
var last_additional_summary: Dictionary = {}
var _additional_pending: Array[String] = []
var _additional_granting: bool = false
var weather_mode: int = WeatherModel.MODE_AUTO
var weather: WeatherModel
var weather_config: Dictionary = {}
var weather_force: String = ""
var weather_overlay: WeatherOverlay
var weather_badge: WeatherBadge
var last_weather_summary: Dictionary = {}
var item_effects_mode: int = ItemEffectsData.MODE_AUTO
var item_effects_config: Dictionary = {}
var item_effects_on: bool = false
var item_proc_overlay: ItemProcOverlay
var berries_mode: int = BerryData.MODE_AUTO
var berries_config: Dictionary = {}
var berries_on: bool = false
var berries: BerryModel
var berry_panel: BerryPanel
var berry_badges: BerryBadgeLayer
var berry_selected: int = -1
var last_berry_report: Dictionary = {}
var eggs_mode: int = EggData.MODE_AUTO
var eggs_config: Dictionary = {}
var eggs_on: bool = false
var eggs: EggModel
var egg_panel: EggPanel
var egg_badges: EggBadgeLayer
var last_egg_report: Dictionary = {}
var evolutions_mode: int = EvoData.MODE_AUTO
var evolutions_config: Dictionary = {}
var evolutions_on: bool = false
var evolutions: EvoModel
var evo_panel: EvoPanel
var evo_badges: EvoBadgeLayer
var last_evo_report: Dictionary = {}
var roster_mode: int = RosterData.MODE_AUTO
var roster_max_wave: int = RosterData.ALL_WAVES
var roster_config: Dictionary = {}
var roster_on: bool = false
var synergy_tooltip_mode: int = -1  # S1: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var synergy_tooltip: SynergyTooltip
var synergy_tooltip_on: bool = false
var directions8_mode: int = -1  # 8-direction sprites: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var directions8_on: bool = false

func _ready() -> void:
	board = $BoardView as BoardView
	sell_zone_node = $SellZone as SellZone
	board.set_sell_zone(sell_zone_node)
	sell_zone_node.z_index = 3
	_setup_directions8()
	if not directions8_on:
		combat_view = CombatView.new()
	combat_view.z_index = 2
	add_child(combat_view)
	combat_view.hide()
	combat_view.return_requested.connect(end_fight)
	synergy_config = SynergyModel.load_config()
	evolution_config = EvolutionData.load_config()
	if lobby_enabled:
		var lobby_config: Dictionary = LobbyData.load_config()
		var bot_data: Dictionary = BotData.load_bots()
		if not lobby_config.is_empty() and bool(lobby_config.enabled) and not bot_data.is_empty():
			var seed: int = _next_lobby_seed if _next_lobby_seed > 0 else int(lobby_config.seed)
			_next_lobby_seed = 0
			lobby = LobbyModel.new(seed, lobby_config, bot_data, evolution_config)
	hud = HUD_SCRIPT.new() as BoardHUD
	hud.z_index = 4
	add_child(hud)
	hud.level_changed.connect(_on_level_changed)
	hud.phase_changed.connect(_on_phase_changed)
	var config := EconomyData.load_config()
	_setup_roster(config)
	_setup_roster_wave3(config)
	_setup_abilities_wave4(config)
	_setup_abilities_wave5(config)
	_setup_abilities_wave6(config)
	_setup_abilities_wave7(config)
	_setup_abilities_wave8(config)
	_setup_abilities_wave9(config)
	_setup_abilities_wave10(config)
	_setup_abilities_wave11(config)
	_setup_abilities_wave12(config)
	_setup_abilities_wave13(config)
	_setup_abilities_wave14(config)
	if not config.is_empty():
		economy = EconomyModel.new(board.model, config)
		shop = ShopModel.new(board.model, 1, config)
		shop.unit_bought.connect(_on_shop_bought)
		shop.unit_merged.connect(_on_shop_merged)
		_setup_additional_picks()
		shop.roll_all()
		shop_view = ShopView.new()
		shop_view.model = shop
		shop_view.economy = economy
		shop_view.synergy_config = synergy_config
		shop_view.z_index = 4
		add_child(shop_view)
	inventory = InventoryModel.new()
	item_rng.seed = 1
	inventory.give_back_all(["magnet", "charcoal", "heart_scale"])
	item_dock = ItemDock.new()
	item_dock.name = "ItemDock"
	item_dock.z_index = 4
	item_dock.model = inventory
	item_dock.external_hover = true
	item_dock.drop_handler = _on_item_dropped
	add_child(item_dock)
	inventory.changed.connect(_update_item_targeting)
	board.unit_clicked.connect(_on_item_unit_clicked)
	board.item_targeting_cancelled.connect(inventory.clear_selection)
	board.model.unit_sold.connect(_on_item_unit_sold)
	board.board_changed.connect(_refresh_hud)
	_setup_areas()
	unit_detail = UnitDetailPanel.new()
	unit_detail.name = "UnitDetailPanel"
	add_child(unit_detail)
	unit_detail.closed.connect(_update_item_hover)
	_setup_emera()
	game_over_view = GameOverView.new()
	game_over_view.name = "GameOverView"
	add_child(game_over_view)
	game_over_view.new_game_requested.connect(new_game)
	_setup_pve()
	_setup_carousel()
	_setup_weather()
	_setup_item_effects()
	_setup_berries()
	_setup_eggs()
	_setup_evolutions()
	_setup_roster_late()
	_setup_synergy_tooltip()
	_setup_unique()
	_setup_synergy_s2()
	_setup_synergy_s3()
	_setup_bots_v2()
	_setup_synergy_s4()
	_setup_roster_wave3_late()
	_setup_dps_meter()
	_setup_offline_menu()
	_setup_after_game()
	_setup_pause_menu()
	if _phase_timers_active():
		stages_config = StagesData.load_config()
		if not stages_config.is_empty():
			stage_timer = StageTimerModel.new(stages_config)
			stage_timer.pick_expired.connect(_on_pick_expired)
			stage_timer.post_fight_expired.connect(_on_post_fight_expired)
			hud.ready_pressed.connect(ready_now)
			_begin_pick_timer()
	if stage_timer == null:
		hud.update_timeline({})
	_setup_local_save()
	_refresh_hud()
	_setup_stage_audio()
	_setup_bot_editor()
	_setup_team_planner()
	_setup_special_rules()
	_setup_combat_rules()
	_setup_town_encounters()
	_setup_side_mechanics()
	_setup_synergy_s5()
	_setup_alt_forms()
	_setup_abilities_wave4_late()
	_setup_abilities_wave5_late()
	_setup_abilities_wave6_late()
	_setup_abilities_wave7_late()
	_setup_abilities_wave8_late()
	_setup_abilities_wave9_late()
	_setup_abilities_wave10_late()
	_setup_abilities_wave11_late()
	_setup_abilities_wave12_late()
	_setup_abilities_wave13_late()
	_setup_abilities_wave14_late()

func _on_level_changed(delta: int) -> void:
	if economy != null:
		economy.manual_level(delta)
	elif board.model.phase == BoardModel.PHASE_PICK:
		board.model.set_level(board.model.level + delta)
	_refresh_hud()

func _on_shop_bought(_unit_id: String) -> void:
	board.refresh()
	_refresh_hud()

func _on_shop_merged(event: Dictionary) -> void:
	inventory.give_back_all(event.get("returned_items", []))
	board.refresh()
	board.flash_merge(str(event.unit_id))
	_refresh_hud()

func _on_phase_changed(_value: String) -> void:
	# Modal user interaction is blocked; start_fight() remains a public test API.
	if _game_over_visible() or (area != null and area.is_open()) or is_carousel_open():
		return
	if board.model.phase == BoardModel.PHASE_PICK:
		start_fight()
	else:
		end_fight()

func start_fight() -> void:
	if town_encounters_on and town_encounters != null and town_encounters.menu_open:
		return
	if side_mechanics_on and side_mechanics != null and side_mechanics.menu_open:
		return
	if synergy_s5_on and synergy_s5 != null and synergy_s5.menu_open:
		return
	if alt_forms_on and alt_forms != null and alt_forms.menu_open:
		return
	if special_rules_on and special_rules != null and special_rules.menu_open:
		return
	if team_planner_on and team_planner != null and team_planner.menu_open:
		return
	if bot_editor_on and bot_editor != null and bot_editor.menu_open:
		return
	if local_save_on and local_save != null and local_save.menu_open:
		return
	if is_unique_pick_open():
		unique_pick_auto(UniqueModel.REASON_FORCED)
	if lobby != null and lobby.is_game_over():
		return
	if board.model.phase == BoardModel.PHASE_FIGHT:
		return
	if is_carousel_open():
		carousel_skip()
	if carousel_view != null:
		carousel_view.close()
	if is_additional_picks_open():
		additional_picks_skip()
	if additional_picks_panel != null:
		additional_picks_panel.close()
	if special_rules_on and special_rules != null:
		special_rules.before_fight()
	if town_encounters_on and town_encounters != null:
		town_encounters.before_fight()
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.before_fight()
	if alt_forms_on and alt_forms != null:
		alt_forms.before_fight()
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.before_fight()
	if pve != null:
		_pve_before_fight()
	unit_detail.close()
	inventory.clear_selection()
	if berries_on:
		berry_selected = -1
		_update_item_targeting()
	board.cancel_drag()
	if eggs_on:
		_eggs_fight_start()
	var players: Array[UnitData] = []
	for u in board.model.units.values():
		if u.position_y > 0:
			players.append(u)
	var enemies := CombatData.ENEMY_ROSTER.slice(0,clampi(players.size(),1,CombatData.ENEMY_ROSTER.size()))
	if lobby != null:
		lobby.self_board.clear()
		var stats: Dictionary = CombatData.load_stats()
		for u in players:
			var species: String = u.id.split("#")[0]
			if u.can_be_placed and species in stats and bool(stats[species].get("enabled", true)):
				lobby.self_board.append({"id": species, "x": u.position_x, "y": u.position_y, "stars": u.stars})
		if pve != null:
			lobby.config["pve_rounds"] = PveData.lobby_rounds(pve_config, _pve_marowak())
		current_opponent = lobby.begin_round(economy.round_number if economy != null else 1)
		enemies = []
		for d in current_opponent.get("enemies", []):
			var definition: Dictionary = {"id": str(d.id), "x": int(d.x), "y": int(d.y), "stars": int(d.get("stars", 1))}
			if pve != null and d.has("items"):
				definition["items"] = d.items
			enemies.append(definition)
	_result_recorded = false
	if item_effects_on:
		var item_combat: ItemCombatModel
		if berries_on:
			var berry_combat: BerryCombatModel = BerryCombatModel.new()
			berry_combat.berries_config = berries_config
			berry_combat.held = berries.held.duplicate()
			item_combat = berry_combat
		else:
			item_combat = ItemCombatModel.new()
		item_combat.effects_config = item_effects_config
		combat = item_combat
	else:
		combat = CombatModel.new()
	combat.star_stats = evolution_config.get("star_stats", {})
	combat.star_no_merge = evolution_config.get("no_merge", [])
	combat.star_max_stars = int(evolution_config.get("max_stars", 3))
	_synergy_s2_prepare_combat()
	_synergy_s3_prepare_combat()
	_synergy_s4_prepare_combat()
	if eggs_on:
		EggData.inject_species(eggs_config, combat)
	if evolutions_on:
		EvoData.inject_species(evolutions_config, combat)
	if roster_on:
		RosterData.inject_species(roster_config, combat)
	if unique_on:
		UniqueData.inject_species(unique_config, combat)
	combat.use_synergies = true
	combat.synergy_config = synergy_config
	var round_number := economy.round_number if economy != null else 1
	combat.synergy_context = {"ground_depth": clampi(round_number - 1, 0, int(synergy_config.get("ground_max_depth", 5)))}
	if emera != null:
		var params := emera.combat_params()
		if not params.is_empty():
			combat.emera_params = params
	_bots_v2_prepare_combat(players, enemies)
	if special_rules_on and special_rules != null:
		special_rules.prepare_combat()
	if town_encounters_on and town_encounters != null:
		town_encounters.prepare_combat()
	combat.setup(players,enemies)
	if eggs_on:
		EggData.prepare_combat(eggs_config, combat, eggs.melmetal_hp)
	if pve != null:
		_pve_after_setup()
	if weather != null:
		_weather_begin()
	if item_proc_overlay != null:
		_item_effects_begin()
	if special_rules_on and special_rules != null:
		special_rules.begin_combat()
	if combat_rules_on:
		_begin_combat_rules()
	if town_encounters_on and town_encounters != null:
		town_encounters.begin_combat()
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.begin_combat()
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.begin_combat()
	if alt_forms_on and alt_forms != null:
		alt_forms.begin_combat()
	_abilities_wave4_begin_combat()
	_abilities_wave5_begin_combat()
	_abilities_wave6_begin_combat()
	_abilities_wave7_begin_combat()
	_abilities_wave8_begin_combat()
	_abilities_wave9_begin_combat()
	_abilities_wave10_begin_combat()
	_abilities_wave11_begin_combat()
	_abilities_wave12_begin_combat()
	_abilities_wave13_begin_combat()
	_abilities_wave14_begin_combat()
	fight_accumulator = 0.0
	board.model.set_phase(BoardModel.PHASE_FIGHT)
	board.refresh()
	combat_view.model = combat
	combat_view.show()
	combat_view.refresh()
	_dps_meter_begin()
	_after_game_note_fight_start()
	if stage_audio_on:
		stage_audio_player.tick(0.0)
	_refresh_hud()
	if stage_timer != null:
		stage_timer.begin_fight()
		_refresh_hud()

func end_fight() -> void:
	if town_encounters_on and town_encounters != null and town_encounters.menu_open:
		return
	if side_mechanics_on and side_mechanics != null and side_mechanics.menu_open:
		return
	if synergy_s5_on and synergy_s5 != null and synergy_s5.menu_open:
		return
	if alt_forms_on and alt_forms != null and alt_forms.menu_open:
		return
	if special_rules_on and special_rules != null and special_rules.menu_open:
		return
	if local_save_on and local_save != null and local_save.menu_open:
		return
	if _game_over_visible():
		return
	unit_detail.close()
	if weather != null:
		_weather_end()
	if item_proc_overlay != null:
		_item_effects_end()
	# Only completed fights earn income and advance the round.
	var completed := board.model.phase == BoardModel.PHASE_FIGHT and combat != null and combat.finished
	_record_fight_result()
	_after_game_record_round(completed)
	if stage_audio_on:
		stage_audio_player.sync_combat()
	board.cancel_drag()
	board.model.set_phase(BoardModel.PHASE_PICK)
	var eggs_shop_locked: bool = shop != null and shop.locked
	if completed:
		if _pve_round_active:
			_pve_resolve()
		else:
			give_random_component()
	elif _pve_round_active:
		pve.cancel_stage()
	if completed and economy != null:
		if emera != null:
			board.model.gold += combat.emera_gold
			emera.note_interest(economy.interest())
		if _pve_round_active:
			PveModel.complete_round_neutral(economy)
		else:
			economy.complete_round()
		shop.next_round()
		if emera != null:
			emera.on_round_entered(economy.round_number)
		if lobby != null:
			lobby.advance_stage(economy.round_number)
		_synergy_s4_after_fight()
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.refresh_systems()
	if alt_forms_on and alt_forms != null:
		alt_forms.sync()
	if berries_on:
		_berries_after_fight(completed)
	if eggs_on:
		_eggs_after_fight(completed, eggs_shop_locked)
	if evolutions_on:
		_evolutions_after_fight(completed)
	if completed and economy != null and special_rules_on and special_rules != null:
		special_rules.after_round(economy.round_number - 1)
	if completed and economy != null and town_encounters_on and town_encounters != null:
		town_encounters.after_round(economy.round_number - 1)
	if completed and economy != null and synergy_s5_on and synergy_s5 != null:
		synergy_s5.prepare_round()
	if completed and economy != null and alt_forms_on and alt_forms != null:
		alt_forms.sync()
	if completed and economy != null and side_mechanics_on and side_mechanics != null:
		side_mechanics.after_round(economy.round_number - 1)
	if completed and economy != null and synergy_s5_on and synergy_s5 != null:
		synergy_s5.after_round(economy.round_number - 1)
	if completed and economy != null and alt_forms_on and alt_forms != null:
		alt_forms.sync()
	_pve_round_active = false
	board.refresh()
	combat_view.hide()
	if combat_rules_on:
		_end_combat_rules()
	_dps_meter_end()
	combat_view.model = null
	combat = null
	fight_accumulator = 0.0
	if completed and economy != null:
		if lobby != null and lobby.is_game_over():
			_show_game_over(economy.round_number - 1)
		else:
			_maybe_begin_area(economy.round_number)
			if carousel != null:
				begin_carousel(economy.round_number)
			if additional_picks != null:
				begin_additional_picks(economy.round_number)
	_refresh_hud()
	if stage_timer != null:
		_begin_pick_timer()
		_refresh_hud()
	if local_save_on:
		_local_save_after_round(completed)

func is_fight_running() -> bool:
	return combat != null and not combat.finished

func advance_fight(ms: int) -> void:
	if town_encounters_on and town_encounters != null and town_encounters.menu_open:
		return
	if side_mechanics_on and side_mechanics != null and side_mechanics.menu_open:
		return
	if synergy_s5_on and synergy_s5 != null and synergy_s5.menu_open:
		return
	if alt_forms_on and alt_forms != null and alt_forms.menu_open:
		return
	if special_rules_on and special_rules != null and special_rules.menu_open:
		return
	if is_fight_running():
		if weather != null and weather.active:
			weather.step(combat, ms)
		else:
			combat.step(ms)
	if weather_overlay != null and combat != null and weather != null:
		weather_overlay.render(weather, combat.time_ms)
	_item_effects_render()
	_dps_meter_sync()
	if special_rules_on and special_rules != null:
		special_rules.sync_combat()
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.sync_combat()
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.sync_combat()
	if alt_forms_on and alt_forms != null:
		alt_forms.sync_combat()
	_record_fight_result()
	if stage_timer != null:
		_sync_fight_timer()
	if stage_audio_on:
		stage_audio_player.sync_combat()
	if combat != null:
		combat_view.refresh()
	_refresh_hud()

func _record_fight_result() -> void:
	if combat == null or not combat.finished or _result_recorded:
		return
	_result_recorded = true
	if special_rules_on and special_rules != null:
		special_rules.sync_combat()
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.sync_combat()
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.sync_combat()
	if alt_forms_on and alt_forms != null:
		alt_forms.sync_combat()
	if economy != null and not _pve_round_active:
		economy.record_result(combat.result)
	if lobby != null:
		lobby.self_level = board.model.level
		lobby.resolve_round(combat.result, LobbyModel.survivors(combat, 1), LobbyModel.survivors(combat, 0))
	_dps_meter_sync()
	combat_view.refresh()

func _process(delta: float) -> void:
	if weather_overlay != null:
		weather_overlay.advance(delta)
	if additional_picks_panel != null:
		additional_picks_panel.advance(delta)
	_unique_advance(delta)
	var carousel_was_open: bool = is_carousel_open()
	if carousel_view != null:
		carousel_view.advance(delta)
	if carousel_was_open:
		advance_carousel(minf(delta,0.25))
	if pve_panel != null:
		pve_panel.advance(delta)
	if evolutions_on and evo_panel != null:
		evo_panel.visible = _evo_panel_visible()
	var pick_was_paused: bool = false
	if stage_timer != null:
		_sync_timer_pauses()
		pick_was_paused = stage_timer.phase == StageTimerModel.PHASE_PICK and (stage_timer.is_paused() or carousel_was_open)
	if not _game_over_visible() and area != null and area.is_open():
		area.advance_timer(delta)
	if is_fight_running():
		fight_accumulator += delta*1000.0
		while fight_accumulator >= 20.0 and is_fight_running():
			fight_accumulator -= 20.0
			advance_fight(20)
	_record_fight_result()
	if stage_timer != null:
		advance_phase_timer(0.0 if pick_was_paused else minf(delta, 0.25))
	if special_rules_on and special_rules != null:
		special_rules.sync()
	if town_encounters_on and town_encounters != null:
		town_encounters.sync(delta)
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.sync(delta)
	if alt_forms_on and alt_forms != null:
		alt_forms.sync(delta)
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.sync(delta)
	_refresh_hud()
	_update_item_hover()
	_refresh_unit_detail()
	if combat_rules_on and combat_rules_overlay != null:
		combat_rules_overlay.refresh()

func _refresh_hud() -> void:
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.refresh_systems()
	if alt_forms_on and alt_forms != null:
		alt_forms.sync()
	if hud != null and board != null and board.model != null:
		hud.update_values(board.model.level, board.model.phase, board.model.gold, board.model.team_size(), board.model.max_team_size())
		hud.update_synergies(_hud_synergy_counts(), synergy_config)
		var timer := 1.0
		if combat != null and board.model.phase == BoardModel.PHASE_FIGHT:
			timer = 1.0 - float(combat.time_ms) / CombatData.LIMIT
		if lobby != null:
			hud.update_players(lobby.hud_entries())
			hud.update_opponent(current_opponent)
		if stage_timer != null:
			timer = stage_timer.fraction()
			hud.update_timeline({} if _game_over_visible() else stage_timer.snapshot())
		hud.update_combat_ui(player_life, timer)
		if economy != null:
			hud.update_economy(economy.xp, economy.xp_needed(), economy.round_number, economy.streak_type, economy.streak_value)
	if shop_view != null:
		shop_view.refresh()
		_roster_wave3_fix_shop()
		if abilities_wave4_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave5_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave6_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave7_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave8_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave9_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave10_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave11_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave12_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave13_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
		if abilities_wave14_on:
			RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
	if additional_picks_badge != null:
		additional_picks_badge.render(additional_picks)
	if berries_on:
		_berries_refresh()
	if eggs_on:
		_eggs_refresh()
	if evolutions_on:
		_evolutions_refresh()

func _setup_areas() -> void:
	area = AreaModel.new(-1, {}, shop, synergy_config)
	area_selection_enabled = area_selection_enabled and area.enabled()
	area_picker = AreaPickerView.new()
	area_picker.name = "AreaPickerView"
	add_child(area_picker)
	area_picker.area_chosen.connect(_on_area_chosen)
	area_picker.starter_chosen.connect(_on_starter_chosen)
	area.area_picked.connect(_apply_area)
	area.state_changed.connect(_sync_area_view)
	area.timer_changed.connect(_sync_area_timer)
	if economy != null:
		_maybe_begin_area(economy.round_number)

func _maybe_begin_area(round_number: int) -> void:
	if area_selection_enabled and area != null and area.is_selection_round(round_number):
		board.cancel_drag()
		inventory.clear_selection()
		area.begin_selection(round_number)

func _on_area_chosen(index: int) -> void:
	area.pick_offer(index)

func _on_starter_chosen(index: int) -> void:
	area.pick_starter(index)

func _apply_area(_area_id: String) -> void:
	var picked := area.current_area()
	var background := $Background as TextureRect
	var texture := load(str(picked.background)) as Texture2D
	if texture != null:
		background.texture = texture
	if shop != null:
		shop.set_regional(area.regional_species(true), float(area.config.regional_bonus.copy_multiplier))

func _sync_area_view() -> void:
	# The area modal draws above rewards; let its cards receive mouse input.
	if pve_panel != null:
		pve_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE if area.is_open() else Control.MOUSE_FILTER_STOP
	if atlas_panel != null and area.is_open():
		atlas_panel.close()
	if emera_orb != null:
		emera_orb.orb_button.disabled = area.is_open() or _game_over_visible()
	if unit_detail != null and area.is_open():
		unit_detail.close()
	area_picker.render(area)
	if stage_timer != null:
		_sync_timer_pauses()
	_refresh_hud()

func _sync_area_timer() -> void:
	area_picker.update_timer(area)

func give_random_component() -> String:
	var id := ItemData.roll_component(item_rng)
	return id if inventory.add(id) else ""

func _unhandled_input(event: InputEvent) -> void:
	if town_encounters_on and town_encounters != null and town_encounters.menu_open:
		return
	if side_mechanics_on and side_mechanics != null and side_mechanics.menu_open:
		return
	if synergy_s5_on and synergy_s5 != null and synergy_s5.menu_open:
		return
	if alt_forms_on and alt_forms != null and alt_forms.menu_open:
		return
	if special_rules_on and special_rules != null and special_rules.menu_open:
		return
	if team_planner_on and team_planner != null and team_planner.menu_open:
		return
	if bot_editor_on and bot_editor != null and bot_editor.menu_open:
		return
	if local_save_on and local_save != null and local_save.menu_open:
		return
	if _game_over_visible():
		return
	if alt_forms_on and event is InputEventKey and event.pressed and event.ctrl_pressed and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _pause_menu_handle_key(event as InputEventKey):
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE:
			if atlas_panel != null and atlas_panel.is_open():
				atlas_panel.close()
				get_viewport().set_input_as_handled()
				return
			if unit_detail.is_open():
				unit_detail.close()
				get_viewport().set_input_as_handled()
				return
			inventory.clear_selection()
		elif event.keycode == KEY_A:
			_toggle_atlas()
		elif event.keycode == KEY_E:
			if event.shift_pressed:
				dev_next_emera_stage()
			else:
				dev_grant_emera(1)
		elif event.keycode == KEY_I:
			give_random_component()
		elif stage_timer != null and not event.shift_pressed and event.keycode == str(stages_config.get("ready_key", "R")).unicode_at(0):
			ready_now()

func _on_item_unit_sold(unit: UnitData) -> void:
	inventory.give_back_all(unit.items)

func _update_item_targeting() -> void:
	var cleared_berry: bool = berries_on and inventory.selected_index >= 0 and berry_selected >= 0
	if berries_on and inventory.selected_index >= 0:
		berry_selected = -1
	board.item_targeting = not inventory.selected_item().is_empty() or (berries_on and berry_selected >= 0)
	if cleared_berry:
		_berries_refresh()
	if board.item_targeting and not board.dragging_id.is_empty():
		board.cancel_drag()

func _on_item_unit_clicked(unit_id: String) -> void:
	if _equip_item(unit_id, inventory.selected_index):
		inventory.clear_selection()

# Equips (or crafts onto) a unit from an inventory slot. Shared by the click API and drag and drop.
func _equip_item(unit_id: String, index: int) -> bool:
	if _game_over_visible():
		return false
	if board.model.phase != BoardModel.PHASE_PICK or (area != null and area.is_open()):
		return false
	if eggs_on and EggData.is_egg(eggs_config, EggData.species_of(unit_id)):
		return false
	var result := inventory.equip(board.model.get_unit(unit_id), index)
	if result.ok:
		if stage_audio_on:
			stage_audio_player.emit_sfx("craft" if not str(result.combined).is_empty() else "equip")
		var view := board.unit_nodes.get(unit_id) as UnitView
		if view != null:
			view.queue_redraw()
		if evolutions_on:
			evo_check_items()
	return bool(result.ok)

# Drag and drop from the item dock: the unit (board or bench) under the drop point gets the item.
func _on_item_dropped(index: int, global_point: Vector2) -> bool:
	if _game_over_visible() or (area != null and area.is_open()) or is_carousel_open():
		return false
	var cell := board.cell_from_point(board.get_global_transform().affine_inverse() * global_point)
	if not board.model.is_in_bounds(cell.x, cell.y):
		return false
	var unit := board.model.get_unit_at(cell.x, cell.y)
	if unit == null:
		return false
	return _equip_item(unit.id, index)

func _update_item_hover() -> void:
	if item_dock == null or item_dock.tooltip == null:
		return
	var tip := item_dock.tooltip
	if _game_over_visible() or (area != null and area.is_open()) or is_carousel_open():
		tip.hide()
		return
	var point := get_global_mouse_position()
	var dragging := item_dock.is_dragging()
	if dragging and item_dock.slot_at_global(point) >= 0:
		return
	var id := "" if dragging else item_dock.hovered_item(point)
	if not id.is_empty():
		tip.show_item(id, point)
		return
	var picked := item_dock.dragged_item() if dragging else inventory.selected_item()
	for value in board.unit_nodes.values():
		var view := value as UnitView
		if not view.visible or not view.get_global_rect().has_point(point):
			continue
		if board.model.phase == BoardModel.PHASE_PICK and not picked.is_empty():
			if ItemData.is_component(picked):
				for held in view.unit_data.items:
					if ItemData.is_component(held):
						var crafted := ItemData.combine(picked, held)
						if crafted.is_empty():
							tip.show_details("No recipe", "", point)
						else:
							tip.show_details(ItemData.name_of(held) + " + " + ItemData.name_of(picked) + " = " + ItemData.name_of(crafted), ItemData.describe_stats(crafted), point)
						return
			elif view.unit_data.item_count() >= int(ItemData.load_config().get("max_items_per_unit", 3)):
				tip.show_details("Full", "", point)
				return
		id = ItemIcons.item_at(view.unit_data.items, view.global_position + ItemIcons.unit_origin(), point)
		if not id.is_empty():
			tip.show_item(id, point)
			return
	if combat != null:
		for e in combat.entities:
			if e.hp <= 0 or e.items.is_empty():
				continue
			var visual := combat_view.visual_of(e)
			var origin := combat_view.get_global_transform() * ItemIcons.combat_origin(CombatView.screen_pos(visual.grid))
			id = ItemIcons.item_at(e.items, origin, point)
			if not id.is_empty():
				tip.show_item(id, point)
				return
	tip.hide()

func _refresh_unit_detail() -> void:
	if unit_detail == null or not unit_detail.is_open():
		return
	if (area != null and area.is_open()) or (unit_detail.target_kind == "unit" and board.model.get_unit(unit_detail.target_id) != unit_detail.unit_source):
		unit_detail.close()
		return
	if unit_detail.target_kind == "entity" and (combat == null or not combat.entities.has(unit_detail.entity_source)):
		unit_detail.close()
		return
	unit_detail.refresh()
	if abilities_wave4_on:
		_abilities_wave4_sync()
	if abilities_wave5_on:
		_abilities_wave5_sync()
	if abilities_wave6_on:
		_abilities_wave6_sync()
	if abilities_wave7_on:
		_abilities_wave7_sync()
	if abilities_wave8_on:
		_abilities_wave8_sync()
	if abilities_wave9_on:
		_abilities_wave9_sync()
	if abilities_wave10_on:
		_abilities_wave10_sync()
	if abilities_wave11_on:
		_abilities_wave11_sync()
	if abilities_wave12_on:
		_abilities_wave12_sync()
	if abilities_wave13_on:
		_abilities_wave13_sync()
	if abilities_wave14_on:
		_abilities_wave14_sync()

func _input(event: InputEvent) -> void:
	if town_encounters_on and town_encounters != null and town_encounters.menu_open:
		return
	if side_mechanics_on and side_mechanics != null and side_mechanics.menu_open:
		return
	if synergy_s5_on and synergy_s5 != null and synergy_s5.menu_open:
		return
	if alt_forms_on and alt_forms != null and alt_forms.menu_open:
		return
	if special_rules_on and special_rules != null and special_rules.menu_open:
		return
	if team_planner_on and team_planner != null and team_planner.menu_open:
		return
	if bot_editor_on and bot_editor != null and bot_editor.menu_open:
		return
	if local_save_on and local_save != null and local_save.menu_open:
		return
	if eggs_on and handle_egg_drop(event):
		get_viewport().set_input_as_handled()
		return
	if combat_rules_on and combat_rules_overlay != null and combat_rules_overlay.handle_input(event):
		get_viewport().set_input_as_handled()
		return
	if handle_inspect_input(event):
		if abilities_wave4_on:
			_abilities_wave4_sync()
		if abilities_wave5_on:
			_abilities_wave5_sync()
		if abilities_wave6_on:
			_abilities_wave6_sync()
		if abilities_wave7_on:
			_abilities_wave7_sync()
		if abilities_wave8_on:
			_abilities_wave8_sync()
		if abilities_wave9_on:
			_abilities_wave9_sync()
		if abilities_wave10_on:
			_abilities_wave10_sync()
		if abilities_wave11_on:
			_abilities_wave11_sync()
		if abilities_wave12_on:
			_abilities_wave12_sync()
		if abilities_wave13_on:
			_abilities_wave13_sync()
		if abilities_wave14_on:
			_abilities_wave14_sync()
		get_viewport().set_input_as_handled()

func handle_inspect_input(event: InputEvent) -> bool:
	if _game_over_visible():
		return false
	if unit_detail == null or not event is InputEventMouseButton or not event.pressed:
		return false
	if area != null and area.is_open():
		return false
	if is_carousel_open():
		return false
	var point: Vector2 = event.position
	if atlas_panel != null and atlas_panel.is_open() and atlas_panel.get_global_rect().has_point(point):
		return false
	if unit_detail.is_open() and unit_detail.get_global_rect().has_point(point):
		return false
	if event.button_index == MOUSE_BUTTON_LEFT:
		unit_detail.close()
		return false
	if event.button_index != MOUSE_BUTTON_RIGHT or board.item_targeting or not board.dragging_id.is_empty():
		return false
	if board.model.phase == BoardModel.PHASE_FIGHT and combat != null:
		var entity := combat_view.entity_at(point)
		if entity != null:
			if unit_detail.target_kind == "entity" and unit_detail.entity_source == entity:
				unit_detail.close()
			else:
				var center := CombatView.screen_pos(combat_view.visual_of(entity).grid)
				unit_detail.show_entity(entity, Rect2(center - Vector2(37.5, 37.5), Vector2(75, 75)))
			return true
	var cell := board.cell_from_point(point)
	if board.model.is_in_bounds(cell.x, cell.y):
		var unit := board.model.get_unit_at(cell.x, cell.y)
		if unit != null:
			var node := board.unit_nodes.get(unit.id) as UnitView
			if node != null and node.visible and (board.model.phase != BoardModel.PHASE_FIGHT or unit.position_y == 0):
				if unit_detail.target_kind == "unit" and unit_detail.unit_source == unit:
					unit_detail.close()
				else:
					unit_detail.show_unit(unit, Rect2(node.global_position, Vector2(75, 75)))
				return true
	unit_detail.close()
	return false

func _setup_emera() -> void:
	EmeraData.active_params = {}
	if not emera_enabled:
		return
	var config := EmeraData.load_config()
	if config.is_empty():
		emera_enabled = false
		return
	emera = EmeraModel.new(config)
	emera_rng.seed = 1
	emera_orb = EmeraOrb.new()
	emera_orb.name = "EmeraOrb"
	emera_orb.model = emera
	add_child(emera_orb)
	atlas_panel = AtlasPanel.new()
	atlas_panel.name = "AtlasPanel"
	atlas_panel.model = emera
	add_child(atlas_panel)
	emera_orb.toggled_atlas.connect(_toggle_atlas)
	atlas_panel.node_clicked.connect(_on_atlas_node_clicked)
	atlas_panel.closed.connect(_atlas_closed)
	emera.changed.connect(_sync_emera_params)
	emera.emera_gained.connect(emera_orb.flash_gain)
	if shop != null:
		shop.refreshed.connect(emera.note_reroll)
	_sync_emera_params()
	emera_orb.orb_button.disabled = area != null and area.is_open()

func _emera_context() -> Dictionary:
	return {"round":economy.round_number if economy != null else 0,"life":player_life,"rng":emera_rng,"can_mega":false}

func _sync_emera_params() -> void:
	var params := emera.combat_params()
	var different := EmeraData.active_params != params
	EmeraData.active_params = params
	emera_orb.atlas_open = atlas_panel.is_open()
	emera_orb.refresh()
	atlas_panel.context = _emera_context()
	atlas_panel.refresh()
	# The preparation detail panel caches the unit's item/star signature.
	if different and unit_detail.is_open() and unit_detail.target_kind == "unit":
		unit_detail.show_unit(unit_detail.unit_source,unit_detail.anchor)

func _atlas_closed() -> void:
	emera_orb.atlas_open = false
	emera_orb.refresh()
	_refresh_hud()

func _toggle_atlas() -> void:
	if _lobby_ended():
		return
	if emera == null or not emera.is_atlas_unlocked() or (area != null and area.is_open()):
		return
	atlas_panel.context = _emera_context()
	atlas_panel.toggle()
	emera_orb.atlas_open = atlas_panel.is_open()
	emera_orb.refresh()

func _on_atlas_node_clicked(id: String) -> void:
	if _lobby_ended():
		return
	if emera == null or (area != null and area.is_open()):
		return
	var r := emera.unlock(id,_emera_context())
	if r.ok:
		for effect in r.effects:
			match str(effect.kind):
				"gold":
					board.model.gold += int(effect.amount)
				"life":
					player_life += int(effect.amount)
				"give_item":
					inventory.give_back(str(effect.item))
		var kind := str(EmeraData.node(id).get("type",""))
		_play_emera_sound("keystone" if kind in ["item","keystone"] else "unlock")
		atlas_panel.context = _emera_context()
		atlas_panel.refresh()
		_refresh_hud()
	elif r.reason == "no_emera":
		emera_orb.flash_error()
		_play_emera_sound("error")

func _play_emera_sound(key: String) -> void:
	if not _emera_sounds.has(key):
		var path := str(EmeraData.load_config().get("sounds",{}).get(key,""))
		if path.is_empty() or not ResourceLoader.exists(path):
			return
		var stream := load(path) as AudioStream
		if stream == null:
			return
		var new_player := AudioStreamPlayer.new()
		new_player.stream = stream
		add_child(new_player)
		_emera_sounds[key] = new_player
	var player: AudioStreamPlayer = _emera_sounds[key]
	player.play()

func dev_grant_emera(amount: int) -> void:
	if emera != null:
		emera.dev_grant(amount)

func dev_next_emera_stage() -> int:
	if economy == null or emera == null:
		return 0
	var stage := int(emera.config.unlock_stage)
	return dev_jump_to_stage(stage if economy.round_number < stage else economy.round_number + 1)

func dev_jump_to_stage(stage: int) -> int:
	if _game_over_visible():
		return 0
	if emera == null or economy == null or board.model.phase != BoardModel.PHASE_PICK or (area != null and area.is_open()) or stage <= economy.round_number:
		return 0
	var previous: int = economy.round_number
	economy.round_number = stage
	if lobby != null:
		for n in range(previous + 1, stage + 1):
			lobby.advance_stage(n)
	shop.next_round()
	var gained := emera.on_round_entered(stage)
	if stage_timer != null:
		_begin_pick_timer()
	_refresh_hud()
	return gained

func _game_over_visible() -> bool:
	return (game_over_view != null and game_over_view.visible) or (after_game_on and after_game != null and after_game.summary_open)

func _lobby_ended() -> bool:
	return lobby != null and lobby.is_game_over()

func _show_game_over(stage: int) -> void:
	if local_save_on and local_save != null:
		_local_save_finish()
	if weather != null:
		_weather_end()
	if item_proc_overlay != null:
		_item_effects_end()
	if additional_picks_panel != null:
		additional_picks_panel.close()
	if carousel_view != null:
		carousel_view.close()
	if pve_panel != null:
		pve_panel.close()
	if after_game_on and after_game != null and after_game_panel != null:
		_after_game_finish(stage)
	else:
		game_over_view.show_result(lobby, stage)
	if berries_on:
		berry_selected = -1
		_update_item_targeting()
		berry_panel.hide()
		berry_badges.hide()
	if atlas_panel != null:
		atlas_panel.close()
	if emera_orb != null:
		emera_orb.orb_button.disabled = true
	unit_detail.close()
	inventory.clear_selection()
	board.cancel_drag()
	hud.phase_button.disabled = true
	if stage_timer != null:
		_sync_timer_pauses()
		hud.update_timeline({})
	_update_item_hover()

func new_game() -> void:
	if lobby != null:
		var seed: int = int(lobby.config.seed)
		if bool(lobby.config.new_game_random_seed):
			var seed_rng: RandomNumberGenerator = RandomNumberGenerator.new()
			seed_rng.randomize()
			seed = seed_rng.randi_range(1, 2147483647)
		_next_lobby_seed = seed
	_reload_scene()

func _reload_scene() -> void:
	get_tree().reload_current_scene()

func _phase_timers_active() -> bool:
	if phase_timers_mode == StageTimerModel.MODE_ON:
		return true
	if phase_timers_mode == StageTimerModel.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _begin_pick_timer() -> void:
	if stage_timer == null:
		return
	stage_timer.begin_pick(economy.round_number if economy != null else 1)
	_sync_timer_pauses()

func _sync_timer_pauses() -> void:
	if local_save_on and local_save != null:
		if stage_timer != null:
			stage_timer.set_paused("local_save", local_save.menu_open)
		if local_save_panel != null:
			local_save_panel.sync_triggers()
	if stage_timer == null:
		return
	stage_timer.set_paused("area", area != null and area.is_open())
	stage_timer.set_paused("game_over", _game_over_visible() or _lobby_ended())
	if carousel != null:
		stage_timer.set_paused("carousel", is_carousel_open())
	if offline_menu_on and offline_menu != null:
		stage_timer.set_paused("offline_menu", offline_menu.menu_open)
	if pause_menu_on and pause_menu != null:
		stage_timer.set_paused("pause_menu", pause_menu.menu_open)
	_pause_menu_sync_trigger()
	if additional_picks != null:
		stage_timer.set_paused("additional_picks", is_additional_picks_open())
	if bot_editor_on and bot_editor != null:
		stage_timer.set_paused("bot_editor", bot_editor.menu_open)
	if team_planner_on and team_planner != null:
		stage_timer.set_paused("team_planner", team_planner.menu_open)
	if special_rules_on and special_rules != null:
		stage_timer.set_paused("special_rules", special_rules.menu_open)
	if town_encounters_on and town_encounters != null:
		stage_timer.set_paused("town_encounters", town_encounters.menu_open)
	if side_mechanics_on and side_mechanics != null:
		stage_timer.set_paused("side_mechanics", side_mechanics.menu_open)
	if synergy_s5_on and synergy_s5 != null:
		stage_timer.set_paused("synergy_s5", synergy_s5.menu_open)
	if alt_forms_on and alt_forms != null:
		stage_timer.set_paused("alt_forms", alt_forms.menu_open)

func _sync_fight_timer() -> void:
	if stage_timer == null or combat == null or stage_timer.phase != StageTimerModel.PHASE_FIGHT:
		return
	stage_timer.sync_fight(combat.time_ms)
	if combat.finished:
		stage_timer.finish_fight(combat.result, combat.time_ms)
		_sync_timer_pauses()

func advance_phase_timer(seconds: float) -> void:
	if stage_timer == null:
		return
	_sync_timer_pauses()
	stage_timer.advance(seconds)
	_sync_fight_timer()
	if stage_timer.phase == StageTimerModel.PHASE_FIGHT and combat != null and not combat.finished and stage_timer.remaining <= 0.0:
		advance_fight(CombatData.LIMIT - combat.time_ms + CombatData.TICK)
	_refresh_hud()

func _on_pick_expired() -> void:
	if board.model.phase != BoardModel.PHASE_PICK or _game_over_visible() or _lobby_ended() or (area != null and area.is_open()) or is_additional_picks_open():
		return
	last_lazy_moves = LazyTeam.place(board.model, synergy_config.get("species_types", {}), CombatData.load_stats(), stages_config.get("lazy_team", {}))
	if not last_lazy_moves.is_empty():
		board.refresh()
	start_fight()

func ready_now() -> bool:
	if stage_timer == null or board.model.phase != BoardModel.PHASE_PICK:
		return false
	_sync_timer_pauses()
	var accepted: bool = stage_timer.request_ready()
	_refresh_hud()
	return accepted

func _on_post_fight_expired() -> void:
	end_fight()

func _pve_active() -> bool:
	if pve_mode == PveModel.MODE_ON:
		return true
	if pve_mode == PveModel.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_pve() -> void:
	if not _pve_active() or lobby == null:
		return
	pve_config = PveData.load_config()
	if pve_config.is_empty():
		return
	pve = PveModel.new(int(lobby.rng.seed) + 4001, pve_config)
	lobby.config["pve_rounds"] = PveData.lobby_rounds(pve_config, false)
	pve_panel = PveRewardPanel.new()
	pve_panel.name = "PveRewardPanel"
	pve_panel.z_index = 150
	add_child(pve_panel)
	pve_panel.choice_picked.connect(pve_pick)

func _pve_marowak() -> bool:
	return emera != null and emera.is_unlocked(str(pve_config.get("marowak_node", "marowak")))

func _pve_before_fight() -> void:
	if pve == null:
		return
	if pve.has_open_choice():
		var id: String = pve.auto_pick(inventory)
		last_pve_summary["auto_picked"] = id
	pve_panel.close()
	_pve_round_active = false

func _pve_after_setup() -> void:
	_pve_round_active = false
	if pve == null or str(current_opponent.get("kind", "")) != "pve":
		return
	var stage: int = economy.round_number if economy != null else 1
	_pve_round_active = true
	PveData.apply_boosts(combat, PveData.boosts(pve_config, stage))
	pve.begin_stage(stage, _pve_marowak())

func _pve_resolve() -> void:
	var summary: Dictionary = pve.resolve(combat.result, inventory)
	last_pve_summary = summary
	var opponent_name: String = str(current_opponent.get("opponent_name", "Wild Team"))
	var granted: Array = summary.granted
	if bool(summary.choice_open):
		var subtitle: String = "Pick 1 of 3 (random pick when the next fight starts)"
		if not granted.is_empty():
			var names: PackedStringArray = []
			for id in granted:
				names.append(ItemData.name_of(str(id)))
			subtitle += " · Also received: " + ", ".join(names)
		pve_panel.show_choice("%s defeated!" % opponent_name, pve.choice_options, subtitle)
	elif not granted.is_empty():
		pve_panel.show_toast("%s defeated! Received:" % opponent_name, granted)
	else:
		pve_panel.close()

func pve_pick(index: int) -> String:
	if pve == null or _game_over_visible():
		return ""
	var id: String = pve.pick(index, inventory)
	if not id.is_empty():
		pve_panel.show_toast("Added to your items:", [id])
	_refresh_hud()
	return id


func _carousel_active() -> bool:
	if carousel_mode == CarouselModel.MODE_ON:
		return true
	if carousel_mode == CarouselModel.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_carousel() -> void:
	if not _carousel_active() or lobby == null or economy == null:
		return
	carousel_config = CarouselData.load_config()
	if carousel_config.is_empty():
		return
	carousel = CarouselModel.new(int(lobby.rng.seed)+5001,carousel_config)
	carousel_view = CarouselView.new()
	carousel_view.name = "CarouselView"
	carousel_view.z_index = 160
	add_child(carousel_view)
	carousel_view.item_clicked.connect(carousel_pick)

func is_carousel_open() -> bool:
	return carousel != null and carousel.is_active()

func begin_carousel(stage: int) -> bool:
	if carousel == null or _game_over_visible() or _lobby_ended() or (area != null and area.is_open()) or board.model.phase != BoardModel.PHASE_PICK or is_carousel_open() or not carousel.is_carousel_stage(stage):
		return false
	var entries: Array[Dictionary] = CarouselModel.entries_from_lobby(lobby)
	if entries.is_empty():
		return false
	carousel_view.close()
	unit_detail.close()
	inventory.clear_selection()
	board.cancel_drag()
	if pve != null and pve.has_open_choice():
		pve.auto_pick(inventory)
		pve_panel.close()
	if not carousel.begin(stage,entries):
		return false
	carousel_view.show_carousel(carousel)
	_sync_timer_pauses()
	_refresh_hud()
	_update_item_hover()
	return true

func advance_carousel(seconds: float) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if is_carousel_open():
		events = carousel.advance(seconds)
		_carousel_after()
	return events

func carousel_pick(index: int) -> String:
	if not is_carousel_open():
		return ""
	var id: String = carousel.pick(index)
	_carousel_after()
	return id

func carousel_skip() -> Dictionary:
	if not is_carousel_open():
		return {}
	var r: Dictionary = carousel.finish_now(CarouselModel.REASON_FORCED)
	_carousel_after()
	return r

func _carousel_after() -> void:
	if carousel.is_done() and carousel.history.size() > _carousel_finalized:
		_carousel_finalized = carousel.history.size()
		_carousel_finalize()
	elif carousel.is_active():
		carousel_view.render(carousel)

func _carousel_finalize() -> void:
	var r: Dictionary = carousel.result()
	var id: String = str(r.player_item)
	if not id.is_empty():
		inventory.give_back(id)
	last_carousel_summary = r.duplicate(true)
	last_carousel_summary["granted"] = id
	last_carousel_summary["inventory_size"] = inventory.items.size()
	carousel_view.show_result(carousel)
	_sync_timer_pauses()
	_refresh_hud()


func _additional_active() -> bool:
	if additional_picks_mode == AdditionalPicksModel.MODE_ON:
		return true
	if additional_picks_mode == AdditionalPicksModel.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_additional_picks() -> void:
	if not _additional_active() or shop == null:
		return
	if additional_picks_config.is_empty():
		additional_picks_config = AdditionalPicksData.load_config()
	if additional_picks_config.is_empty():
		return
	var seed: int = int(lobby.rng.seed)+6001 if lobby != null else 6001
	var model: AdditionalPicksModel = AdditionalPicksModel.new(seed,additional_picks_config)
	if not model.enabled():
		return
	additional_picks = model
	if bool(additional_picks_config.withhold_candidates):
		AdditionalPicksModel.withhold(shop,additional_picks.withheld_species())
	additional_picks_panel = AdditionalPicksPanel.new()
	additional_picks_panel.name = "AdditionalPicksPanel"
	additional_picks_panel.z_index = 170
	add_child(additional_picks_panel)
	additional_picks_panel.card_clicked.connect(additional_pick)
	additional_picks_badge = AdditionalPicksBadge.new()
	additional_picks_badge.name = "AdditionalPicksBadge"
	additional_picks_badge.z_index = 4
	add_child(additional_picks_badge)
	board.board_changed.connect(_additional_retry_pending)
	additional_picks_badge.render(additional_picks)

func is_additional_picks_open() -> bool:
	return additional_picks != null and additional_picks.is_open()

func begin_additional_picks(stage: int) -> bool:
	if additional_picks == null or _game_over_visible() or _lobby_ended() or (area != null and area.is_open()) or is_carousel_open() or board.model.phase != BoardModel.PHASE_PICK or is_additional_picks_open() or not additional_picks.is_pick_stage(stage):
		return false
	if not additional_picks.begin(stage,shop.config):
		return false
	additional_picks_panel.close()
	unit_detail.close()
	inventory.clear_selection()
	board.cancel_drag()
	if pve != null:
		if pve.has_open_choice():
			pve.auto_pick(inventory)
		pve_panel.close()
	additional_picks_panel.show_offers(additional_picks,CombatData.load_stats(),synergy_config)
	_sync_timer_pauses()
	_refresh_hud()
	_update_item_hover()
	return true

func additional_pick(index: int) -> String:
	if not is_additional_picks_open():
		return ""
	var result: Dictionary = additional_picks.pick(index)
	if result.is_empty():
		return ""
	_additional_apply(result)
	return str(result.species)

func additional_picks_skip() -> Dictionary:
	if not is_additional_picks_open():
		return {}
	var result: Dictionary = additional_picks.auto_pick(AdditionalPicksModel.REASON_FORCED)
	if not result.is_empty():
		_additional_apply(result)
	return result

func additional_pending_units() -> Array[String]:
	return _additional_pending.duplicate()

func _additional_apply(result: Dictionary) -> void:
	var species: String = str(result.species)
	AdditionalPicksModel.unlock(shop,species,int(result.copies))
	for bonus in result.bonus:
		AdditionalPicksModel.unlock(shop,str(bonus.species),int(bonus.copies))
	if area != null and not area.current_area_id.is_empty():
		shop.set_regional(area.regional_species(true),float(area.config.regional_bonus.copy_multiplier))
	_additional_granting = true
	var id: String = shop.grant_unit(species,false)
	_additional_granting = false
	if id.is_empty():
		_additional_pending.append(species)
	inventory.give_back(str(result.item))
	last_additional_summary = result.duplicate(true)
	last_additional_summary["granted_unit"] = id
	last_additional_summary["pending"] = id.is_empty()
	last_additional_summary["granted_item"] = str(result.item)
	last_additional_summary["pool_after"] = int(shop.pool.get(species,0))
	last_additional_summary["inventory_size"] = inventory.items.size()
	if special_rules_on and special_rules != null:
		special_rules.apply_chosen(result)
	additional_picks_panel.show_result(last_additional_summary)
	_sync_timer_pauses()
	_refresh_hud()

func _additional_retry_pending() -> void:
	if _additional_granting or _additional_pending.is_empty() or shop == null or board.model.phase != BoardModel.PHASE_PICK:
		return
	_additional_granting = true
	while not _additional_pending.is_empty() and shop.bench_slot() >= 0:
		var species: String = _additional_pending[0]
		var id: String = shop.grant_unit(species,false)
		if id.is_empty():
			break
		_additional_pending.pop_front()
	_additional_granting = false


func _weather_active() -> bool:
	if weather_mode == WeatherModel.MODE_ON:
		return true
	if weather_mode == WeatherModel.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_weather() -> void:
	if not _weather_active():
		return
	if weather_config.is_empty():
		weather_config = WeatherData.load_config()
	if weather_config.is_empty() or not WeatherData.validate(weather_config):
		return
	var seed: int = int(weather_config.rng.seed_offset)
	if lobby != null:
		seed += int(lobby.rng.seed)
	weather = WeatherModel.new(seed,weather_config,synergy_config.get("species_types",{}))
	weather_overlay = WeatherOverlay.new()
	weather_overlay.name = "WeatherOverlay"
	weather_overlay.z_index = 3
	add_child(weather_overlay)
	weather_badge = WeatherBadge.new()
	weather_badge.name = "WeatherBadge"
	weather_badge.z_index = 4
	add_child(weather_badge)

func _weather_begin() -> void:
	var stage: int = economy.round_number if economy != null else 1
	var id: String = weather.begin_fight(stage,combat,weather_force)
	last_weather_summary = weather.summary()
	weather_overlay.begin(id,weather.config)
	weather_overlay.render(weather,0)
	weather_badge.show_weather(id,last_weather_summary,weather.config)

func _weather_end() -> void:
	if weather.active:
		last_weather_summary = weather.summary()
	weather.end_fight()
	weather_overlay.end()
	weather_badge.clear()

func current_weather() -> String:
	return weather.weather if weather != null and weather.active else ""


func _item_effects_active() -> bool:
	if item_effects_mode == ItemEffectsData.MODE_ON:
		return true
	if item_effects_mode == ItemEffectsData.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_item_effects() -> void:
	if not _item_effects_active():
		return
	if item_effects_config.is_empty():
		item_effects_config = ItemEffectsData.load_config()
	if item_effects_config.is_empty() or not ItemEffectsData.validate(item_effects_config):
		return
	item_effects_on = true
	item_proc_overlay = ItemProcOverlay.new()
	item_proc_overlay.name = "ItemProcOverlay"
	item_proc_overlay.z_index = 3
	add_child(item_proc_overlay)

func _item_effects_begin() -> void:
	item_proc_overlay.begin(BerryData.overlay_config(item_effects_config, berries_config) if berries_on else item_effects_config)
	_item_effects_render()

func _item_effects_render() -> void:
	if item_proc_overlay != null and combat != null:
		item_proc_overlay.render(item_proc_events(), combat.time_ms, combat.finished)

func _item_effects_end() -> void:
	item_proc_overlay.end()

func item_effects_enabled() -> bool:
	return item_effects_on

func item_proc_events() -> Array:
	return (combat as ItemCombatModel).item_events if combat is ItemCombatModel else []

func _hud_synergy_counts() -> Dictionary:
	if synergy_s2_on:
		return synergy_s2_counts()
	if item_effects_on:
		return ItemEffectsData.compute_counts(board.model.units.values(), synergy_config, item_effects_config)
	return SynergyModel.compute_counts(board.model.units.values(), synergy_config)

func _berries_active() -> bool:
	if berries_mode == BerryData.MODE_ON:
		return true
	if berries_mode == BerryData.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_berries() -> void:
	if not _berries_active() or not item_effects_on:
		return
	if berries_config.is_empty():
		berries_config = BerryData.load_config()
	if berries_config.is_empty() or not BerryData.validate(berries_config):
		return
	var seed: int = int(berries_config.rng.seed_offset) + (int(lobby.rng.seed) if lobby != null else 0)
	berries = BerryModel.new(seed, berries_config)
	berries_on = true
	berry_badges = BerryBadgeLayer.new()
	berry_badges.name = "BerryBadgeLayer"
	berry_badges.z_index = 3
	berry_badges.board = board
	berry_badges.config = berries_config
	add_child(berry_badges)
	berry_panel = BerryPanel.new()
	berry_panel.name = "BerryPanel"
	berry_panel.z_index = 4
	berry_panel.config = berries_config
	add_child(berry_panel)
	berry_panel.tree_pressed.connect(berry_pick)
	berry_panel.pouch_pressed.connect(berry_select)
	board.unit_clicked.connect(_on_berry_unit_clicked)
	board.item_targeting_cancelled.connect(berry_cancel)
	board.model.unit_sold.connect(_on_berry_unit_sold)

func berry_grass_count() -> int:
	return int(_hud_synergy_counts().get("GRASS", 0))

func _berry_interaction_allowed() -> bool:
	return berries_on and board.model.phase == BoardModel.PHASE_PICK and not _game_over_visible() and not (area != null and area.is_open())

func berry_pick(index: int) -> bool:
	if not _berry_interaction_allowed() or berries.pick(index, berry_grass_count()).is_empty():
		return false
	_berries_refresh()
	return true

func berry_select(slot: int) -> bool:
	if not _berry_interaction_allowed() or slot < 0 or slot >= berries.pouch.size():
		return false
	if berry_selected == slot:
		berry_cancel()
		return true
	inventory.clear_selection()
	berry_selected = slot
	_update_item_targeting()
	_berries_refresh()
	return true

func berry_cancel() -> void:
	if not berries_on:
		return
	berry_selected = -1
	_update_item_targeting()
	_berries_refresh()

func berry_feed(unit_id: String) -> bool:
	if not _berry_interaction_allowed() or berry_selected < 0 or board.model.get_unit(unit_id) == null:
		return false
	var fed: bool = berries.feed(berry_selected, unit_id)
	berry_selected = -1
	_update_item_targeting()
	_berries_refresh()
	return fed

func _on_berry_unit_clicked(unit_id: String) -> void:
	if berry_selected >= 0:
		berry_feed(unit_id)

func _on_berry_unit_sold(unit: UnitData) -> void:
	berries.unfeed(unit.id)
	_berries_refresh()

func _berries_refresh() -> void:
	if not berries_on or berry_panel == null or berry_badges == null:
		return
	berries.reconcile(board.model.units.keys())
	if berry_selected >= berries.pouch.size():
		berry_selected = -1
		_update_item_targeting()
	var shown: bool = _berry_interaction_allowed()
	berry_panel.visible = shown
	berry_badges.visible = shown
	berry_panel.render(berries, berry_grass_count(), berry_selected)
	berry_badges.render(berries.held)

func _berries_after_fight(completed: bool) -> void:
	var report: Dictionary = {"eaten": [], "gold": 0, "components": [], "grew": false}
	if combat is BerryCombatModel:
		var berry_combat: BerryCombatModel = combat as BerryCombatModel
		for e in berry_combat.eaten:
			var id: String = str(e.id)
			var berry: String = str(e.berry)
			if str(berries.held.get(id, "")) == berry:
				berries.consume(id)
				report.eaten.append(id + ":" + berry)
		report.gold = int(berry_combat.rewards.gold)
		board.model.gold += int(report.gold)
		for n in range(int(berry_combat.rewards.components)):
			var id: String = ItemData.roll_component(berries.rng)
			if inventory.add(id):
				report.components.append(id)
	if completed:
		berries.on_stage_start(berry_grass_count())
		report.grew = true
	last_berry_report = report

func _eggs_active() -> bool:
	if eggs_mode == EggData.MODE_ON:
		return true
	if eggs_mode == EggData.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_eggs() -> void:
	if not _eggs_active():
		return
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	if not EggData.validate(eggs_config):
		return
	var seed: int = int(eggs_config.rng.seed_offset) + (int(lobby.rng.seed) if lobby != null else 0)
	eggs = EggModel.new(seed, eggs_config)
	var ids: Array = board.model.units.keys()
	ids.sort()
	for id in ids:
		eggs.adopt(board.model, str(id))
	eggs_on = true
	egg_badges = EggBadgeLayer.new()
	egg_badges.name = "EggBadgeLayer"
	egg_badges.z_index = 3
	egg_badges.board = board
	add_child(egg_badges)
	egg_panel = EggPanel.new()
	egg_panel.name = "EggPanel"
	egg_panel.z_index = 4
	egg_panel.config = eggs_config
	add_child(egg_panel)
	egg_panel.offer_pressed.connect(egg_buy_offer)
	board.model.unit_sold.connect(_on_egg_unit_sold)
	if shop != null:
		shop.refreshed.connect(_on_egg_shop_refreshed)

func _eggs_after_fight(completed: bool, locked: bool) -> void:
	var merger: MergeModel = shop.merge if shop != null else null
	var report: Dictionary = eggs.after_fight(board.model, merger, synergy_config,
		{"completed": completed, "lost": combat != null and combat.result == "LOSS", "pve": _pve_round_active})
	if int(report.emera) > 0 and emera != null:
		emera.grant(int(report.emera))
	if completed and economy != null:
		eggs.on_round_advanced(economy.round_number, eggs.owns_melmetal(board.model), locked)
	last_egg_report = report

func handle_egg_drop(event: InputEvent) -> bool:
	if not eggs_on or _game_over_visible() or not event is InputEventMouseButton:
		return false
	if event.button_index != MOUSE_BUTTON_LEFT or event.pressed or board.dragging_id.is_empty():
		return false
	var id: String = board.dragging_id
	if EggData.species_of(id) not in ["ditto", "meltan"]:
		return false
	var cell: Vector2i = board.cell_from_point(event.position)
	if not board.model.is_in_bounds(cell.x, cell.y):
		return false
	var result: Dictionary = egg_drop(id, cell.x, cell.y)
	if bool(result.get("ok", false)):
		board.cancel_drag()
		return true
	return false

func egg_drop(unit_id: String, x: int, y: int) -> Dictionary:
	if not eggs_on or _game_over_visible():
		return {"ok": false}
	var merger: MergeModel = shop.merge if shop != null else null
	if evolutions_on and EvoData.species_of(unit_id) == "ditto":
		var target: UnitData = board.model.get_unit_at(x, y)
		if target != null and EvoData.is_form(evolutions_config, EvoData.species_of(target.id)):
			return {"ok": false}
	var result: Dictionary = eggs.drop(board.model, merger, unit_id, x, y)
	if bool(result.ok):
		inventory.give_back_all(result.returned_items)
		board.refresh()
		_refresh_hud()
	return result

func egg_buy_offer() -> String:
	if not eggs_on or _game_over_visible() or (area != null and area.is_open()):
		return ""
	var id: String = eggs.buy_offer(board.model)
	if not id.is_empty():
		board.refresh()
		_refresh_hud()
	return id

func _eggs_fight_start() -> void:
	if not eggs.on_fight_start(board.model).is_empty():
		board.refresh()

func _on_egg_unit_sold(unit: UnitData) -> void:
	board.model.gold += EggData.sell_adjust(eggs_config, unit)
	eggs.forget(unit.id)
	_refresh_hud()

func _on_egg_shop_refreshed() -> void:
	eggs.roll_offer(economy.round_number, eggs.owns_melmetal(board.model), true, false)
	_eggs_refresh()

func egg_baby_count() -> int:
	return EggData.baby_ids(eggs_config, board.model, synergy_config).size() if eggs_on else 0

func egg_tier() -> int:
	return EggData.baby_tier(eggs_config, egg_baby_count()) if eggs_on else 0

func _eggs_refresh() -> void:
	if not eggs_on or egg_panel == null or egg_badges == null:
		return
	eggs.reconcile(board.model.units.keys())
	egg_panel.visible = board.model.phase == BoardModel.PHASE_PICK and not _game_over_visible() and not (area != null and area.is_open())
	egg_badges.visible = not _game_over_visible()
	var babies: int = egg_baby_count()
	var tier: int = egg_tier()
	egg_panel.render(eggs, babies, tier, board.model.gold)
	egg_badges.render(eggs, tier)

func _evolutions_active() -> bool:
	if evolutions_mode == EvoData.MODE_ON:
		return true
	if evolutions_mode == EvoData.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_evolutions() -> void:
	if not _evolutions_active():
		return
	if evolutions_config.is_empty():
		evolutions_config = EvoData.load_config()
	if not EvoData.validate(evolutions_config):
		return
	evolutions = EvoModel.new(evolutions_config)
	EvoData.inject_types(evolutions_config, synergy_config)
	evolutions_on = true
	evo_badges = EvoBadgeLayer.new()
	evo_badges.name = "EvoBadgeLayer"
	evo_badges.z_index = 3
	evo_badges.board = board
	add_child(evo_badges)
	evo_panel = EvoPanel.new()
	evo_panel.name = "EvoPanel"
	evo_panel.z_index = 4
	evo_panel.config = evolutions_config
	add_child(evo_panel)
	evo_panel.mega_pressed.connect(func(): evo_mega_evolve())
	evo_panel.next_pressed.connect(evo_next_target)
	board.model.unit_sold.connect(_on_evo_unit_sold)
	_evolutions_refresh()

func _evolutions_after_fight(completed: bool) -> void:
	var report: Dictionary = evolutions.after_fight(board.model, {"completed": completed})
	var evolved: Array = report.evolved
	evolved.append_array(evolutions.check_items(board.model))
	var granted: bool = false
	if completed and economy != null:
		granted = evolutions.on_round_advanced(economy.round_number)
	_evolutions_apply(evolved)
	last_evo_report = {"stacked": report.stacked, "evolved": evolved, "granted": granted}

func evo_check_items() -> Array:
	if not evolutions_on:
		return []
	var out: Array[Dictionary] = evolutions.check_items(board.model)
	_evolutions_apply(out)
	return out

func evo_mega_evolve() -> Dictionary:
	if not evolutions_on or _game_over_visible() or (area != null and area.is_open()):
		return {"ok": false}
	var result: Dictionary = evolutions.use_mega(board.model, synergy_config)
	if bool(result.ok):
		_evolutions_apply([result])
	return result

func evo_next_target() -> void:
	if evolutions_on:
		evolutions.cycle_mega(board.model, synergy_config)
		_evolutions_refresh()

func _evolutions_apply(reports: Array) -> void:
	var changed: bool = false
	for report in reports:
		if not bool(report.get("ok", false)):
			continue
		changed = true
		var old_id: String = str(report.old)
		var new_id: String = str(report.new)
		if berries_on and berries.held.has(old_id):
			berries.held[new_id] = berries.held[old_id]
			berries.held.erase(old_id)
		if eggs_on:
			eggs.forget(old_id)
	if changed:
		unit_detail.close()
		board.refresh()
		_refresh_hud()

func _on_evo_unit_sold(unit: UnitData) -> void:
	evolutions.forget(unit.id)

func _evo_panel_visible() -> bool:
	return board.model.phase == BoardModel.PHASE_PICK and not _game_over_visible() and not (area != null and area.is_open()) and not (atlas_panel != null and atlas_panel.visible) and not (dps_meter_panel != null and dps_meter_panel.panel_open)

func _evolutions_refresh() -> void:
	if not evolutions_on or evo_panel == null or evo_badges == null:
		return
	evolutions.reconcile(board.model.units.keys())
	evo_panel.visible = _evo_panel_visible()
	evo_badges.visible = not _game_over_visible()
	evo_panel.render(evolutions, board.model, synergy_config)
	evo_badges.render(evolutions)


func _roster_active() -> bool:
	if roster_mode == RosterData.MODE_ON:
		return true
	if roster_mode == RosterData.MODE_OFF:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_roster(economy_config: Dictionary) -> void:
	if not _roster_active():
		return
	if roster_config.is_empty():
		roster_config = RosterData.load_config(roster_max_wave)
	if roster_config.is_empty() or not RosterData.validate(roster_config):
		roster_config = {}
		return
	roster_on = true
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_config, economy_config)
	RosterData.inject_types(roster_config, synergy_config)
	RosterData.inject_evolution(roster_config, evolution_config)
	RosterData.inject_caches(roster_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_config, eggs_config)

func _setup_roster_late() -> void:
	if not roster_on:
		return
	if shop != null and shop.merge != null:
		RosterData.inject_merge(roster_config, shop.merge.config)
	var index: int = unit_detail.get_index()
	var panel: RosterDetailPanel = RosterDetailPanel.new()
	panel.roster_config = roster_config
	panel.evolution_config = evolution_config
	panel.synergy_config = synergy_config
	unit_detail.closed.disconnect(_update_item_hover)
	remove_child(unit_detail)
	unit_detail.free()
	panel.name = "UnitDetailPanel"
	add_child(panel)
	move_child(panel, index)
	panel.closed.connect(_update_item_hover)
	unit_detail = panel
	_setup_unique_detail()

func _synergy_tooltip_active() -> bool:
	if synergy_tooltip_mode == 1:
		return true
	if synergy_tooltip_mode == 0:
		return false
	var args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not args.has("--script") and not args.has("-s")

func _setup_synergy_tooltip() -> void:
	if not _synergy_tooltip_active():
		return
	synergy_tooltip = SynergyTooltip.new()
	synergy_tooltip.setup(self)
	if synergy_tooltip.text_config.is_empty():
		synergy_tooltip.free()
		synergy_tooltip = null
		return
	add_child(synergy_tooltip)
	synergy_tooltip_on = true

func _directions8_active() -> bool:
	if directions8_mode == 1:
		return true
	if directions8_mode == 0:
		return false
	var d8_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d8_args.has("--script") and not d8_args.has("-s")

# Creates combat_view as a CombatView8 (8-direction sprites) when the gate is on.
func _setup_directions8() -> void:
	if not _directions8_active():
		return
	directions8_on = true
	combat_view = CombatView8.new()

# ---- Unique pool wave U1 (stage 10 unique pick). Additive: nothing above is changed.
var unique_mode: int = UniqueModel.MODE_AUTO  # U1: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var unique_on: bool = false
var unique_config: Dictionary = {}
var unique: UniqueModel
var unique_panel: UniquePanel
var unique_pending: Array[String] = []
var last_unique_summary: Dictionary = {}
var _unique_area_seen: String = ""
var _unique_area_picks_seen: int = 0

func _unique_active() -> bool:
	if unique_mode == UniqueModel.MODE_ON:
		return true
	if unique_mode == UniqueModel.MODE_OFF:
		return false
	var u1_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not u1_args.has("--script") and not u1_args.has("-s")

func _setup_unique() -> void:
	if not _unique_active() or unique_on:
		return
	if unique_config.is_empty():
		unique_config = UniqueData.load_config()
	if unique_config.is_empty():
		return
	unique_on = true
	UniqueData.inject_types(unique_config, synergy_config)
	UniqueData.inject_caches(unique_config)
	unique = UniqueModel.new(1, unique_config)
	unique_panel = UniquePanel.new()
	unique_panel.name = "UniquePanel"
	unique_panel.z_index = 175
	add_child(unique_panel)
	unique_panel.card_clicked.connect(_on_unique_card)
	if area != null:
		_unique_area_seen = area.current_area_id
		_unique_area_picks_seen = area.history.size()
		area.state_changed.connect(_unique_after_area)
	board.model.unit_sold.connect(_on_unique_unit_sold)
	board.board_changed.connect(_unique_retry_pending)
	_setup_unique_detail()

func _setup_unique_detail() -> void:
	if not unique_on or unit_detail == null or unit_detail is UniqueDetailPanel:
		return
	var old: UnitDetailPanel = unit_detail
	var index: int = old.get_index()
	var panel := UniqueDetailPanel.new()
	if old is RosterDetailPanel:
		panel.roster_config = (old as RosterDetailPanel).roster_config
	panel.evolution_config = evolution_config
	panel.synergy_config = synergy_config
	panel.unique_config = unique_config
	if old.closed.is_connected(_update_item_hover):
		old.closed.disconnect(_update_item_hover)
	remove_child(old)
	old.free()
	panel.name = "UnitDetailPanel"
	add_child(panel)
	move_child(panel, index)
	panel.closed.connect(_update_item_hover)
	unit_detail = panel

func is_unique_pick_open() -> bool:
	return unique != null and unique.is_open()

# PAC mini-game.ts: after the stage 10 portal (here: area) choice, assignUniquePropositions(player, portal symbols).
func _unique_after_area() -> void:
	if not unique_on or area == null:
		return
	var current: String = area.current_area_id
	# U1 fix: count area picks, so choosing the same area again at stage 10 still opens the unique pick.
	var picks: int = area.history.size()
	if picks == _unique_area_picks_seen:
		return
	_unique_area_picks_seen = picks
	_unique_area_seen = current
	if area.is_open() or not unique.is_pick_stage(area.current_round):
		return
	begin_unique_pick(area.current_round, unique_area_symbols())

func unique_area_symbols() -> Array[String]:
	var out: Array[String] = []
	if area == null:
		return out
	for offer in area.offers:
		if str(offer.get("area_id", "")) == area.current_area_id:
			for s in offer.get("symbols", []):
				out.append(str(s))
			break
	return out

func begin_unique_pick(round_number: int, portal_synergies: Array) -> bool:
	if not unique_on or unique == null or _game_over_visible() or _lobby_ended():
		return false
	if not unique.begin(round_number, portal_synergies):
		return false
	board.cancel_drag()
	inventory.clear_selection()
	unit_detail.close()
	unique_panel.show_offers(unique, unique_config, synergy_config)
	_refresh_hud()
	return true

func _on_unique_card(index: int) -> void:
	unique_pick(index)

func unique_pick(index: int) -> String:
	if not is_unique_pick_open():
		return ""
	var result: Dictionary = unique.pick(index)
	if result.is_empty():
		return ""
	_unique_apply(result)
	return str(result.species)

func unique_pick_auto(reason: String = UniqueModel.REASON_AUTO) -> Dictionary:
	if not is_unique_pick_open():
		return {}
	var result: Dictionary = unique.auto_pick(reason)
	if not result.is_empty():
		_unique_apply(result)
	return result

func _unique_grant(species: String) -> String:
	var x: int = shop.bench_slot() if shop != null else -1
	if x < 0 or board.model.phase != BoardModel.PHASE_PICK:
		return ""
	var id := species
	var suffix := 1
	while board.model.units.has(id):
		id = "%s#%d" % [species, suffix]
		suffix += 1
	var nm := str(unique_config.species[species].name)
	var unit := UnitData.new(id, nm, "Unique", int(unique_config.pick.unit_stars), x, 0)
	return id if board.model.add_unit(unit) else ""

func _unique_apply(result: Dictionary) -> void:
	var species: String = str(result.species)
	var id: String = _unique_grant(species)
	if id.is_empty():
		unique_pending.append(species)
	last_unique_summary = result.duplicate(true)
	last_unique_summary["granted_unit"] = id
	last_unique_summary["pending"] = id.is_empty()
	unique_panel.show_result(last_unique_summary)
	board.refresh()
	_refresh_hud()

var _unique_retrying := false

func _unique_retry_pending() -> void:
	# board.refresh() emits board_changed again, so guard against re-entry.
	if _unique_retrying or unique_pending.is_empty() or board.model.phase != BoardModel.PHASE_PICK:
		return
	_unique_retrying = true
	var granted := false
	while not unique_pending.is_empty():
		var id: String = _unique_grant(unique_pending[0])
		if id.is_empty():
			break
		unique_pending.pop_front()
		granted = true
	if granted:
		board.refresh()
	_unique_retrying = false

func _on_unique_unit_sold(unit: UnitData) -> void:
	var extra: int = UniqueData.sell_adjust(unique_config, unit)
	if extra > 0:
		board.model.gold += extra
		_refresh_hud()

func _unique_advance(delta: float) -> void:
	if unique_panel != null:
		unique_panel.advance(delta)

# ---- Synergy effects S2. Additive: nothing above is changed.
var synergy_s2_mode: int = SynergyEffectsData.MODE_AUTO  # S2: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var synergy_s2_on: bool = false
var synergy_s2_enemy_synergies: bool = true  # enemy-team synergies toggle (PAC gives both teams their synergies)
var synergy_s2_config: Dictionary = {}

func _synergy_s2_active() -> bool:
	if synergy_s2_mode == SynergyEffectsData.MODE_ON:
		return true
	if synergy_s2_mode == SynergyEffectsData.MODE_OFF:
		return false
	var s2_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not s2_args.has("--script") and not s2_args.has("-s")

func _setup_synergy_s2() -> void:
	if not _synergy_s2_active() or synergy_s2_on:
		return
	if synergy_s2_config.is_empty():
		synergy_s2_config = SynergyEffectsData.load_config()
	if synergy_s2_config.is_empty():
		return
	synergy_s2_on = true
	SynergyEffectsData.inject_synergy_config(synergy_s2_config, synergy_config)
	_refresh_hud()

# Swap the fight model for the S2 wrapper (keeps berry and item settings), after the star settings, before species injection.
func _synergy_s2_prepare_combat() -> void:
	if not synergy_s2_on or combat == null or combat is SynergyEffectsCombatModel:
		return
	if not (combat is BerryCombatModel):
		return
	var old: BerryCombatModel = combat as BerryCombatModel
	var s2: SynergyEffectsCombatModel = SynergyEffectsCombatModel.new(old.initial_seed, old.crit_enabled)
	s2.berries_config = old.berries_config
	s2.held = old.held
	s2.effects_config = old.effects_config
	s2.emera_params = old.emera_params
	s2.use_synergies = old.use_synergies
	s2.synergy_config = old.synergy_config
	s2.synergy_context = old.synergy_context
	s2.star_stats = old.star_stats
	s2.star_no_merge = old.star_no_merge
	s2.star_max_stars = old.star_max_stars
	s2.s2_config = synergy_s2_config
	s2.s2_enemy_synergies = synergy_s2_enemy_synergies and bool(synergy_s2_config.get("enemy_synergies", true))
	combat = s2

func synergy_s2_counts() -> Dictionary:
	var effects_cfg: Dictionary = item_effects_config if item_effects_on else {}
	if not synergy_s2_on:
		return _hud_synergy_counts()
	return SynergyCounts.compute_counts(board.model.units.values(), synergy_config, effects_cfg, int((synergy_s2_config.get("dragon", {}) as Dictionary).get("threshold", 3)))

# ---- Synergy effects S3. Additive: nothing above is changed.
var synergy_s3_mode: int = SynergyS3Data.MODE_AUTO  # S3: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var synergy_s3_on: bool = false
var synergy_s3_config: Dictionary = {}

func _synergy_s3_active() -> bool:
	if synergy_s3_mode == SynergyS3Data.MODE_ON:
		return true
	if synergy_s3_mode == SynergyS3Data.MODE_OFF:
		return false
	var s3_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not s3_args.has("--script") and not s3_args.has("-s")

# S3 builds on S2 (enemy-team synergies, Silence), so it only turns on while S2 is on.
func _setup_synergy_s3() -> void:
	if not _synergy_s3_active() or synergy_s3_on or not synergy_s2_on:
		return
	if synergy_s3_config.is_empty():
		synergy_s3_config = SynergyS3Data.load_config()
	if synergy_s3_config.is_empty():
		return
	synergy_s3_on = true
	SynergyS3Data.inject_synergy_config(synergy_s3_config, synergy_config)
	_refresh_hud()

# Swap the S2 fight model for the S3 wrapper, keeping every S2 setting.
func _synergy_s3_prepare_combat() -> void:
	if not synergy_s3_on or combat == null or combat is SynergyS3CombatModel:
		return
	if not (combat is SynergyEffectsCombatModel):
		return
	var old: SynergyEffectsCombatModel = combat as SynergyEffectsCombatModel
	var s3: SynergyS3CombatModel = SynergyS3CombatModel.new(old.initial_seed, old.crit_enabled)
	s3.berries_config = old.berries_config
	s3.held = old.held
	s3.effects_config = old.effects_config
	s3.emera_params = old.emera_params
	s3.use_synergies = old.use_synergies
	s3.synergy_config = old.synergy_config
	s3.synergy_context = old.synergy_context
	s3.star_stats = old.star_stats
	s3.star_no_merge = old.star_no_merge
	s3.star_max_stars = old.star_max_stars
	s3.s2_config = old.s2_config
	s3.s2_enemy_synergies = old.s2_enemy_synergies
	s3.s2_dragon = old.s2_dragon
	s3.s3_config = synergy_s3_config
	combat = s3

# ---- Upgraded PAC-style bots (bots_v2). Additive: nothing above is changed.
var bots_v2_mode: int = BotsV2Data.MODE_AUTO  # bots_v2: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var bots_v2_on: bool = false
var bots_v2_config: Dictionary = {}

func _bots_v2_active() -> bool:
	if bots_v2_mode == BotsV2Data.MODE_ON:
		return true
	if bots_v2_mode == BotsV2Data.MODE_OFF:
		return false
	var bv2_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not bv2_args.has("--script") and not bv2_args.has("-s")

# Upgraded bots use wave 1, wave 2 and U1 species, so bots_v2 turns on only while lobby, roster and unique are active.
func _setup_bots_v2() -> void:
	if not _bots_v2_active() or bots_v2_on or lobby == null or not roster_on or not unique_on:
		return
	var b_cfg: Dictionary = berries_config if berries_on and not berries_config.is_empty() else BerryData.load_config()
	if bots_v2_config.is_empty():
		bots_v2_config = BotsV2Data.load_bots(BotsV2Data.PATH, roster_config, unique_config, ItemData.load_config(), b_cfg, evolution_config)
	if bots_v2_config.is_empty():
		return
	var v2 := BotsV2LobbyModel.new(int(lobby.rng.seed), lobby.config, bots_v2_config, evolution_config)
	v2.sim_roster_config = roster_config
	v2.sim_unique_config = unique_config
	if eggs_on:
		v2.sim_eggs_config = eggs_config
	if evolutions_on:
		v2.sim_evolutions_config = evolutions_config
	if item_effects_on:
		v2.sim_item_effects_config = item_effects_config
	if berries_on:
		v2.sim_berries_config = berries_config
	v2.sim_synergy_config = synergy_config
	if synergy_s2_on:
		v2.sim_s2_config = synergy_s2_config
		v2.sim_s2_enemy_synergies = synergy_s2_enemy_synergies
	if synergy_s3_on:
		v2.sim_s3_config = synergy_s3_config
	lobby = v2
	bots_v2_on = true
	_refresh_hud()

func _bots_v2_prepare_combat(players: Array[UnitData], enemies: Array) -> void:
	if not bots_v2_on or lobby == null or combat == null:
		return
	var held_berries: Dictionary = berries.held if berries_on and berries != null else {}
	lobby.self_board = BotsV2Data.build_self_board(players, combat.stats, held_berries)
	var opp_enemies: Array = current_opponent.get("enemies", [])
	for i in range(mini(enemies.size(), opp_enemies.size())):
		var src: Dictionary = opp_enemies[i]
		var dst: Dictionary = enemies[i]
		if src.has("items") and not dst.has("items"):
			dst["items"] = (src.items as Array).duplicate()
		if combat is BerryCombatModel and src.has("berry"):
			var berry := str(src.get("berry", ""))
			if not berry.is_empty():
				(combat as BerryCombatModel).held["enemy_%d" % i] = berry
	if lobby is BotsV2LobbyModel:
		var v2 := lobby as BotsV2LobbyModel
		v2.sim_synergy_config = synergy_config
		v2.sim_s2_enemy_synergies = synergy_s2_enemy_synergies
		v2.sim_emera_params = combat.emera_params.duplicate(true)

# ---- Synergy effects S4. Additive: nothing above is changed.
var synergy_s4_mode: int = SynergyS4Data.MODE_AUTO  # S4: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var synergy_s4_on: bool = false
var synergy_s4_config: Dictionary = {}
var synergy_s4_last_nest: Dictionary = {}

func _synergy_s4_active() -> bool:
	if synergy_s4_mode == SynergyS4Data.MODE_ON:
		return true
	if synergy_s4_mode == SynergyS4Data.MODE_OFF:
		return false
	var s4_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not s4_args.has("--script") and not s4_args.has("-s")

# S4 builds on S3, so it only turns on while S3 is on. Also upgrades BotsV2LobbyModel if active.
func _setup_synergy_s4() -> void:
	if not _synergy_s4_active() or synergy_s4_on or not synergy_s3_on:
		return
	if synergy_s4_config.is_empty():
		synergy_s4_config = SynergyS4Data.load_config()
	if synergy_s4_config.is_empty():
		return
	synergy_s4_on = true
	SynergyS4Data.inject_synergy_config(synergy_s4_config, synergy_config)
	if lobby is BotsV2LobbyModel:
		var v2_lobby: BotsV2LobbyModel = lobby as BotsV2LobbyModel
		v2_lobby.sim_synergy_config = synergy_config
		lobby = SynergyS4CombatModel.upgrade_lobby(v2_lobby, synergy_s4_config)
	_refresh_hud()

func _synergy_s4_prepare_combat() -> void:
	if not synergy_s4_on or combat == null or combat is SynergyS4CombatModel:
		return
	if not (combat is SynergyS3CombatModel):
		return
	var old: SynergyS3CombatModel = combat as SynergyS3CombatModel
	var s4 := SynergyS4CombatModel.new(old.initial_seed, old.crit_enabled)
	s4.berries_config = old.berries_config
	s4.held = old.held
	s4.effects_config = old.effects_config
	s4.emera_params = old.emera_params
	s4.use_synergies = old.use_synergies
	s4.synergy_config = old.synergy_config
	s4.synergy_context = old.synergy_context
	s4.star_stats = old.star_stats
	s4.star_no_merge = old.star_no_merge
	s4.star_max_stars = old.star_max_stars
	s4.s2_config = old.s2_config
	s4.s2_enemy_synergies = old.s2_enemy_synergies
	s4.s2_dragon = old.s2_dragon
	s4.s3_config = old.s3_config
	s4.s4_config = synergy_s4_config
	combat = s4

func _synergy_s4_after_fight() -> void:
	if not synergy_s4_on or board == null or board.model == null:
		return
	var counts: Dictionary = _hud_synergy_counts()
	var bug_count := int(counts.get("BUG", 0))
	var no_merge: Array[String] = BotsV2Data.no_merge_species(evolution_config, unique_config)
	synergy_s4_last_nest = SynergyS4Data.bug_nest_spawn(synergy_s4_config, board.model, synergy_config, no_merge, bug_count)
	if not synergy_s4_last_nest.is_empty():
		board.refresh()

# ---- Roster wave 3 (C1) + 1-star shop portrait fix. Additive: nothing above is changed.
var roster_wave3_mode: int = RosterWave3Data.MODE_AUTO  # C1: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var roster_wave3_on: bool = false
var roster_wave3_config: Dictionary = {}

func _roster_wave3_active() -> bool:
	if roster_wave3_mode == RosterWave3Data.MODE_ON:
		return true
	if roster_wave3_mode == RosterWave3Data.MODE_OFF:
		return false
	var w3_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w3_args.has("--script") and not w3_args.has("-s")

func _setup_roster_wave3(economy_config: Dictionary) -> void:
	if not _roster_wave3_active() or roster_wave3_on or not roster_on:
		return
	if roster_wave3_config.is_empty():
		roster_wave3_config = RosterWave3Data.load_config()
	if roster_wave3_config.is_empty() or not RosterWave3Data.validate(roster_wave3_config):
		roster_wave3_config = {}
		return
	roster_wave3_on = true
	RosterWave3Data.merge_into(roster_wave3_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave3_config, economy_config)
	RosterData.inject_types(roster_wave3_config, synergy_config)
	RosterData.inject_evolution(roster_wave3_config, evolution_config)
	RosterData.inject_caches(roster_wave3_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave3_config, eggs_config)

func _setup_roster_wave3_late() -> void:
	if not roster_wave3_on:
		return
	if shop_view != null:
		shop_view.refresh_button.pressed.connect(_roster_wave3_fix_shop)
		shop_view.xp_button.pressed.connect(_roster_wave3_fix_shop)
		_roster_wave3_fix_shop()

func _roster_wave3_fix_shop() -> void:
	if not roster_wave3_on or shop_view == null:
		return
	RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

# ---- DPS meter & combat log (D2). Additive: nothing above is changed.
var dps_meter_mode: int = DpsMeterData.MODE_AUTO  # D2: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var dps_meter_on: bool = false
var dps_meter_config: Dictionary = {}
var dps_meter: DpsMeterModel
var dps_meter_panel: DpsMeterPanel

func _dps_meter_active() -> bool:
	if dps_meter_mode == DpsMeterData.MODE_ON:
		return true
	if dps_meter_mode == DpsMeterData.MODE_OFF:
		return false
	var d2_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d2_args.has("--script") and not d2_args.has("-s")

func _setup_dps_meter() -> void:
	if not _dps_meter_active() or dps_meter_on:
		return
	if dps_meter_config.is_empty():
		dps_meter_config = DpsMeterData.load_config()
	if dps_meter_config.is_empty() or not DpsMeterData.validate(dps_meter_config):
		dps_meter_config = {}
		return
	dps_meter_on = true
	dps_meter = DpsMeterModel.new(dps_meter_config)
	dps_meter_panel = DpsMeterPanel.new(dps_meter_config)
	dps_meter_panel.model = dps_meter
	add_child(dps_meter_panel)
	dps_meter_panel.toggled.connect(_on_dps_meter_toggled)

func _on_dps_meter_toggled(_is_open: bool) -> void:
	if evolutions_on and evo_panel != null:
		evo_panel.visible = _evo_panel_visible()

func _dps_meter_begin() -> void:
	if not dps_meter_on or dps_meter == null or combat == null:
		return
	var opp_name: String = str(current_opponent.get("name", "Opponent"))
	if opp_name.is_empty():
		opp_name = "Opponent"
	dps_meter.begin(combat, evolution_config, opp_name)
	if dps_meter_panel != null:
		dps_meter_panel.set_model(dps_meter)
		if not dps_meter_panel.user_closed:
			dps_meter_panel.set_panel_open(true, false)
		else:
			dps_meter_panel.refresh()

func _dps_meter_sync() -> void:
	if not dps_meter_on or dps_meter == null or combat == null:
		return
	dps_meter.sync(combat)
	if dps_meter_panel != null and dps_meter_panel.panel_open:
		dps_meter_panel.refresh()

func _dps_meter_end() -> void:
	if not dps_meter_on or dps_meter == null:
		return
	if combat != null:
		dps_meter.sync(combat)
	dps_meter.fight_active = false
	if dps_meter_panel != null:
		dps_meter_panel.refresh()

# ---- Offline Main Menu (D3). Additive: nothing above is changed.
var offline_menu_mode: int = OfflineMenuData.MODE_AUTO  # D3: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var offline_menu_on: bool = false
var offline_menu_config: Dictionary = {}
var offline_menu: OfflineMenuModel
var offline_menu_panel: OfflineMenuPanel
var last_offline_launch: Dictionary = {}

func _offline_menu_active() -> bool:
	if offline_menu_mode == OfflineMenuData.MODE_ON:
		return true
	if offline_menu_mode == OfflineMenuData.MODE_OFF:
		return false
	var d3_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d3_args.has("--script") and not d3_args.has("-s")

func _setup_offline_menu() -> void:
	if not _offline_menu_active() or offline_menu_on:
		return
	if offline_menu_config.is_empty():
		offline_menu_config = OfflineMenuData.load_config()
	if offline_menu_config.is_empty() or not OfflineMenuData.validate(offline_menu_config):
		offline_menu_config = {}
		return
	var bots_src: Dictionary = BotsV2Data.load_bots()
	offline_menu_on = true
	offline_menu = OfflineMenuModel.new(offline_menu_config, bots_src, evolution_config)
	offline_menu.load_settings()
	offline_menu.menu_open = true
	offline_menu.has_active_run = false
	offline_menu_panel = OfflineMenuPanel.new(offline_menu_config, offline_menu)
	add_child(offline_menu_panel)
	offline_menu_panel.new_game_requested.connect(_on_offline_new_game)
	offline_menu_panel.resume_requested.connect(_on_offline_resume)
	offline_menu_panel.quit_requested.connect(_on_offline_quit)
	offline_menu_panel.menu_opened.connect(_sync_timer_pauses)
	offline_menu_panel.menu_closed.connect(_sync_timer_pauses)
	_sync_timer_pauses()

func _on_offline_new_game(opts: Dictionary) -> void:
	last_offline_launch = opts.duplicate(false)
	synergy_s2_enemy_synergies = bool(opts.get("enemy_synergies", true))
	if dps_meter_panel != null:
		dps_meter_panel.user_closed = not bool(opts.get("dps_auto_open", true))
	var chosen_seed: int = maxi(1, int(opts.get("seed", 1)))
	var chosen_bots: Dictionary = opts.get("bots_data", {}) as Dictionary
	if bot_editor_on and bot_editor != null:
		chosen_bots = bot_editor.launch_bots(opts, chosen_bots)
	if lobby != null and not chosen_bots.is_empty():
		lobby.bots_data = chosen_bots
		lobby.reset(chosen_seed)
		if lobby is BotsV2LobbyModel:
			(lobby as BotsV2LobbyModel).sim_s2_enemy_synergies = synergy_s2_enemy_synergies
	if stage_timer != null:
		var want_timers: bool = bool(opts.get("phase_timers", true))
		stage_timer.set_paused("offline_timers_off", not want_timers)
	if special_rules_on and special_rules != null:
		special_rules.start_match(chosen_seed)
	if town_encounters_on and town_encounters != null:
		town_encounters.start_match(chosen_seed)
	if side_mechanics_on and side_mechanics != null:
		side_mechanics.start_match(chosen_seed)
	if synergy_s5_on and synergy_s5 != null:
		synergy_s5.start_match(chosen_seed)
	if alt_forms_on and alt_forms != null:
		alt_forms.start_match(chosen_seed)
	_after_game_begin_match(opts)
	_sync_timer_pauses()
	_refresh_hud()
	if local_save_on:
		_local_save_autosave(LocalSaveData.TRIGGER_PICK)

func _on_offline_resume() -> void:
	_sync_timer_pauses()
	_refresh_hud()

func _on_offline_quit() -> void:
	if not OS.has_feature("web") and get_tree() != null:
		get_tree().quit()

# ---- After-Game Screen & Local Match History (D5). Additive: nothing above is changed.
var after_game_mode: int = AfterGameData.MODE_AUTO  # D5: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var after_game_on: bool = false
var after_game_config: Dictionary = {}
var after_game: AfterGameModel
var after_game_panel: AfterGamePanel
var _after_game_hp_before: int = 100

func _after_game_active() -> bool:
	if after_game_mode == AfterGameData.MODE_ON:
		return true
	if after_game_mode == AfterGameData.MODE_OFF:
		return false
	var d5_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d5_args.has("--script") and not d5_args.has("-s")

func _setup_after_game() -> void:
	if not _after_game_active() or after_game_on:
		return
	if after_game_config.is_empty():
		after_game_config = AfterGameData.load_config()
	if after_game_config.is_empty() or not AfterGameData.validate(after_game_config):
		after_game_config = {}
		return
	after_game_on = true
	after_game = AfterGameModel.new(after_game_config, evolution_config)
	after_game.load_history()
	var init_seed: int = int(lobby.rng.seed) if lobby != null else 1
	var init_diff: String = str(last_offline_launch.get("difficulty", "normal"))
	after_game.begin_match({"seed": init_seed, "difficulty": init_diff})
	after_game_panel = AfterGamePanel.new(after_game_config, after_game)
	add_child(after_game_panel)
	after_game_panel.play_again_requested.connect(_on_after_game_play_again)
	after_game_panel.main_menu_requested.connect(_on_after_game_main_menu)
	after_game_panel.closed.connect(_on_after_game_closed)
	after_game_panel.reopened.connect(_sync_timer_pauses)

func _after_game_begin_match(opts: Dictionary = {}) -> void:
	if not after_game_on or after_game == null:
		return
	var launch: Dictionary = opts.duplicate(false)
	if not launch.has("seed") and lobby != null:
		launch["seed"] = int(lobby.rng.seed)
	after_game.begin_match(launch)
	if after_game_panel != null:
		after_game_panel.refresh()

func _after_game_note_fight_start() -> void:
	if not after_game_on or lobby == null:
		return
	_after_game_hp_before = lobby.self_life()

func _after_game_record_round(completed: bool) -> void:
	if not after_game_on or not completed or after_game == null or combat == null:
		return
	var stage_num: int = economy.round_number if economy != null else 1
	var opp_name: String = str(current_opponent.get("opponent_name", current_opponent.get("name", "Opponent")))
	if opp_name.is_empty():
		opp_name = "Opponent"
	var hp_after: int = lobby.self_life() if lobby != null else _after_game_hp_before
	var hp_delta: int = hp_after - _after_game_hp_before
	var top_unit: Dictionary = {}
	if dps_meter_on and dps_meter != null:
		dps_meter.sync(combat)
		var rows: Array[Dictionary] = dps_meter.sorted_rows(0, DpsMeterData.TAB_DAMAGE, 1)
		if not rows.is_empty():
			top_unit = rows[0]
	var active_syns: int = 0
	var syn_counts: Dictionary = synergy_s2_counts() if synergy_s2_on else _hud_synergy_counts()
	for k in syn_counts:
		if int(syn_counts[k]) > 0:
			active_syns += 1
	after_game.record_round(stage_num, opp_name, str(combat.result), hp_delta, hp_after, top_unit, active_syns)

func _after_game_finish(stage: int, timestamp: String = "") -> void:
	if not after_game_on or after_game == null or lobby == null:
		return
	var teams: Dictionary = {}
	for p in lobby.players:
		var pid: String = str(p.id)
		if bool(p.is_self):
			teams[pid] = board.model.units.values() if board != null and board.model != null else []
		else:
			teams[pid] = lobby.current_board(pid)
	after_game.finish_match(lobby.players, teams, stage, timestamp)
	after_game.save_history()
	if after_game_panel != null:
		after_game_panel.refresh()
	_sync_timer_pauses()

func trigger_after_game_summary(stage: int = -1, timestamp: String = "") -> void:
	if not after_game_on or after_game == null:
		return
	var s: int = stage if stage > 0 else (economy.round_number if economy != null else 1)
	_after_game_finish(s, timestamp)

func _on_after_game_play_again() -> void:
	if game_over_view != null:
		game_over_view.hide()
	if board != null and board.model != null:
		board.model.set_phase(BoardModel.PHASE_PICK)
	if hud != null and hud.phase_button != null:
		hud.phase_button.disabled = false
	if not last_offline_launch.is_empty():
		_on_offline_new_game(last_offline_launch)
	elif lobby != null:
		var next_seed: int = maxi(1, int(lobby.rng.seed))
		lobby.reset(next_seed)
		_after_game_begin_match({"seed": next_seed, "difficulty": after_game.difficulty if after_game != null else "normal"})
		_sync_timer_pauses()
		_refresh_hud()
		if local_save_on:
			_local_save_autosave(LocalSaveData.TRIGGER_PICK)

func _on_after_game_main_menu() -> void:
	if offline_menu_on and offline_menu_panel != null:
		offline_menu_panel.set_menu_open(true)
	_sync_timer_pauses()

func _on_after_game_closed() -> void:
	_sync_timer_pauses()
	_refresh_hud()

# ---- Pause Menu, Audio Volume, Hotkeys & Local Settings (D4). Additive: nothing above is changed.
var pause_menu_mode: int = PauseMenuData.MODE_AUTO  # D4: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var pause_menu_on: bool = false
var pause_menu_config: Dictionary = {}
var pause_menu: PauseMenuModel
var pause_menu_panel: PauseMenuPanel

func _pause_menu_active() -> bool:
	if pause_menu_mode == PauseMenuData.MODE_ON:
		return true
	if pause_menu_mode == PauseMenuData.MODE_OFF:
		return false
	var d4_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d4_args.has("--script") and not d4_args.has("-s")

func _setup_pause_menu() -> void:
	if not _pause_menu_active() or pause_menu_on:
		return
	if pause_menu_config.is_empty():
		pause_menu_config = PauseMenuData.load_config()
	if pause_menu_config.is_empty() or not PauseMenuData.validate(pause_menu_config):
		pause_menu_config = {}
		return
	pause_menu_on = true
	pause_menu = PauseMenuModel.new(pause_menu_config)
	pause_menu.load_settings()
	if offline_menu_on and offline_menu != null:
		pause_menu.enemy_synergies = offline_menu.enemy_synergies
		pause_menu.phase_timers = offline_menu.phase_timers
	pause_menu.apply_audio()
	pause_menu_panel = PauseMenuPanel.new(pause_menu_config, pause_menu)
	add_child(pause_menu_panel)
	pause_menu_panel.resumed.connect(_on_pause_resumed)
	pause_menu_panel.restart_requested.connect(_on_pause_restart)
	pause_menu_panel.main_menu_requested.connect(_on_pause_main_menu)
	pause_menu_panel.settings_changed.connect(_on_pause_settings_changed)
	pause_menu_panel.hotkey_triggered.connect(dispatch_pause_hotkey)
	_pause_menu_sync_trigger()

func _pause_menu_can_open() -> bool:
	if local_save_on and local_save != null and local_save.menu_open:
		return false
	if not pause_menu_on or pause_menu == null or pause_menu_panel == null:
		return false
	if _game_over_visible() or _lobby_ended():
		return false
	if offline_menu_on and offline_menu != null and offline_menu.menu_open:
		return false
	if after_game_on and after_game != null and after_game.summary_open:
		return false
	return true

func _pause_menu_sync_trigger() -> void:
	if not pause_menu_on or pause_menu_panel == null:
		return
	var allowed: bool = _pause_menu_can_open()
	if not allowed and pause_menu != null and pause_menu.menu_open:
		pause_menu_panel.set_menu_open(false)
	pause_menu_panel.set_trigger_visible(allowed)

func _pause_menu_handle_key(event: InputEventKey) -> bool:
	if not _pause_menu_can_open():
		return false
	if not pause_menu.menu_open and event.keycode == KEY_ESCAPE:
		if atlas_panel != null and atlas_panel.is_open():
			return false
		if unit_detail != null and unit_detail.is_open():
			return false
	var handled: bool = pause_menu_panel.handle_key_event(event)
	if handled:
		_sync_timer_pauses()
		_pause_menu_sync_trigger()
	return handled

func dispatch_pause_hotkey(action_id: String) -> bool:
	if not _pause_menu_can_open():
		return false
	if action_id == "toggle_pause":
		pause_menu_panel.set_menu_open(not pause_menu.menu_open)
		_sync_timer_pauses()
		_pause_menu_sync_trigger()
		return true
	if pause_menu.menu_open:
		return false
	if action_id == "reroll_shop":
		if shop_view != null and shop_view.refresh_button != null and not shop_view.refresh_button.disabled:
			shop_view.refresh_button.pressed.emit()
			return true
		return false
	if action_id == "buy_xp":
		if shop_view != null and shop_view.xp_button != null and not shop_view.xp_button.disabled:
			shop_view.xp_button.pressed.emit()
			return true
		return false
	if action_id == "lock_shop":
		if shop_view != null and shop_view.lock_button != null and not shop_view.lock_button.disabled:
			shop_view.lock_button.pressed.emit()
			return true
		return false
	if action_id == "toggle_dps":
		if dps_meter_on and dps_meter_panel != null and dps_meter_panel.toggle_button != null:
			dps_meter_panel.toggle_button.pressed.emit()
			return true
		return false
	if action_id == "start_fight":
		if board != null and board.model != null and board.model.phase == BoardModel.PHASE_PICK:
			start_fight()
			return true
		return false
	return false

func _on_pause_resumed() -> void:
	_sync_timer_pauses()
	_pause_menu_sync_trigger()
	_refresh_hud()

func _on_pause_restart() -> void:
	_on_after_game_play_again()
	_sync_timer_pauses()
	_pause_menu_sync_trigger()

func _on_pause_main_menu() -> void:
	if offline_menu_on and offline_menu_panel != null:
		offline_menu_panel.set_menu_open(true)
	_sync_timer_pauses()
	_pause_menu_sync_trigger()

func _on_pause_settings_changed(snap: Dictionary) -> void:
	var want_enemy: bool = bool(snap.get("enemy_synergies", true))
	var want_timers: bool = bool(snap.get("phase_timers", true))
	synergy_s2_enemy_synergies = want_enemy
	if lobby != null and lobby is BotsV2LobbyModel:
		(lobby as BotsV2LobbyModel).sim_s2_enemy_synergies = want_enemy
	if stage_timer != null:
		stage_timer.set_paused("offline_timers_off", not want_timers)
	if offline_menu_on and offline_menu != null:
		offline_menu.enemy_synergies = want_enemy
		offline_menu.phase_timers = want_timers
		if offline_menu_panel != null:
			offline_menu_panel.refresh()
	_sync_timer_pauses()

# ---- Local Save & Resume (D6). Additive: nothing above is changed.
var local_save_mode: int = LocalSaveData.MODE_AUTO  # D6: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var local_save_on: bool = false
var local_save_config: Dictionary = {}
var local_save: LocalSaveModel
var local_save_panel: LocalSavePanel

func _local_save_active() -> bool:
	if local_save_mode == LocalSaveData.MODE_ON:
		return true
	if local_save_mode == LocalSaveData.MODE_OFF:
		return false
	var d6_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d6_args.has("--script") and not d6_args.has("-s")

func _setup_local_save() -> void:
	if not _local_save_active() or local_save_on:
		return
	if local_save_config.is_empty():
		local_save_config = LocalSaveData.load_config()
	if local_save_config.is_empty() or not LocalSaveData.validate_config(local_save_config):
		local_save_config = {}
		return
	local_save_on = true
	local_save = LocalSaveModel.new(local_save_config, self)
	local_save_panel = LocalSavePanel.new(local_save_config, local_save)
	add_child(local_save_panel)
	# Preserve an existing autosave while the launch menu is waiting for Continue.
	if not offline_menu_on:
		_local_save_autosave(LocalSaveData.TRIGGER_PICK)
	_sync_timer_pauses()

func _local_save_autosave(trigger: String) -> bool:
	if not local_save_on or local_save == null or local_save.restoring:
		return false
	if offline_menu_on and offline_menu != null and not offline_menu.has_active_run:
		return false
	if not local_save.can_save():
		return false
	var ok: bool = local_save.autosave(trigger)
	if local_save_panel != null:
		local_save_panel.notify_storage_changed()
	return ok

func _local_save_after_round(completed: bool) -> void:
	if not local_save_on or local_save == null:
		return
	if _game_over_visible() or _lobby_ended():
		return
	if completed:
		_local_save_autosave(LocalSaveData.TRIGGER_ROUND_END)
	_local_save_autosave(LocalSaveData.TRIGGER_PICK)

func _local_save_finish() -> void:
	if local_save == null:
		return
	if not local_save.read_only:
		local_save.delete_slot(LocalSaveData.AUTOSAVE)
		local_save.status_message = ""
	if local_save_panel != null:
		local_save_panel.notify_storage_changed()

# ---- Stage Sound & Music (D7). Additive: nothing above is changed.
var stage_audio_mode: int = StageAudioData.MODE_AUTO  # D7: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var stage_audio_on: bool = false
var stage_audio_config: Dictionary = {}
var stage_audio: StageAudioModel
var stage_audio_player: StageAudioPlayer
var stage_audio_panel: StageAudioPanel

func _stage_audio_active() -> bool:
	if stage_audio_mode == StageAudioData.MODE_ON:
		return true
	if stage_audio_mode == StageAudioData.MODE_OFF:
		return false
	var d7_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d7_args.has("--script") and not d7_args.has("-s")

func _setup_stage_audio() -> void:
	if not _stage_audio_active() or stage_audio_on:
		return
	if stage_audio_config.is_empty():
		stage_audio_config = StageAudioData.load_config()
	if stage_audio_config.is_empty() or not StageAudioData.validate_config(stage_audio_config):
		stage_audio_config = {}
		return
	stage_audio_on = true
	stage_audio = StageAudioModel.new(stage_audio_config)
	stage_audio_player = StageAudioPlayer.new(stage_audio_config, stage_audio)
	add_child(stage_audio_player)
	stage_audio_panel = StageAudioPanel.new(stage_audio_config, stage_audio)
	add_child(stage_audio_panel)

# ---- Offline Bot Editor (D8). Additive: nothing above is changed.
var bot_editor_mode: int = BotEditorData.MODE_AUTO  # D8: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var bot_editor_on: bool = false
var bot_editor_config: Dictionary = {}
var bot_editor: BotEditorModel
var bot_editor_panel: BotEditorPanel

func _bot_editor_active() -> bool:
	if bot_editor_mode == BotEditorData.MODE_ON:
		return true
	if bot_editor_mode == BotEditorData.MODE_OFF:
		return false
	var d8_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d8_args.has("--script") and not d8_args.has("-s")

func _setup_bot_editor() -> void:
	if not _bot_editor_active() or bot_editor_on:
		return
	if bot_editor_config.is_empty():
		bot_editor_config = BotEditorData.load_config()
	if bot_editor_config.is_empty() or not BotEditorData.validate_config(bot_editor_config):
		bot_editor_config = {}
		return
	bot_editor_on = true
	bot_editor = BotEditorModel.new(bot_editor_config, self)
	bot_editor_panel = BotEditorPanel.new(bot_editor_config, bot_editor)
	add_child(bot_editor_panel)
	bot_editor.apply_initial_lobby()
	bot_editor.sync_menu(true)
	_refresh_hud()

# ---- Team Planner (D9). Additive: nothing above is changed.
var team_planner_mode: int = TeamPlannerData.MODE_AUTO  # D9: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var team_planner_on: bool = false
var team_planner_config: Dictionary = {}
var team_planner: TeamPlannerModel
var team_planner_panel: TeamPlannerPanel

func _team_planner_active() -> bool:
	if team_planner_mode == TeamPlannerData.MODE_ON:
		return true
	if team_planner_mode == TeamPlannerData.MODE_OFF:
		return false
	var d9_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not d9_args.has("--script") and not d9_args.has("-s")

func _setup_team_planner() -> void:
	if not _team_planner_active() or team_planner_on:
		return
	if team_planner_config.is_empty():
		team_planner_config = TeamPlannerData.load_config()
	if team_planner_config.is_empty() or not TeamPlannerData.validate_config(team_planner_config):
		team_planner_config = {}
		return
	team_planner_on = true
	team_planner = TeamPlannerModel.new(team_planner_config, self)
	team_planner_panel = TeamPlannerPanel.new(team_planner_config, team_planner)
	add_child(team_planner_panel)

# ---- Special Game Rules (C7). Additive: nothing above is changed.
var special_rules_mode: int = SpecialRulesData.MODE_AUTO  # C7: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var special_rules_on: bool = false
var special_rules_config: Dictionary = {}
var special_rules: SpecialRulesModel
var special_rules_panel: SpecialRulesPanel

func _special_rules_active() -> bool:
	if special_rules_mode == SpecialRulesData.MODE_ON:
		return true
	if special_rules_mode == SpecialRulesData.MODE_OFF:
		return false
	var c7_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not c7_args.has("--script") and not c7_args.has("-s")

func _setup_special_rules() -> void:
	if not _special_rules_active() or special_rules_on:
		return
	if special_rules_config.is_empty():
		special_rules_config = SpecialRulesData.load_config()
	if special_rules_config.is_empty() or not SpecialRulesData.validate_config(special_rules_config):
		special_rules_config = {}
		return
	special_rules_on = true
	special_rules = SpecialRulesModel.new(special_rules_config, self)
	special_rules_panel = SpecialRulesPanel.new(special_rules_config, special_rules)
	add_child(special_rules_panel)

# ---- Combat Rules (C4). Additive: nothing above is changed.
var combat_rules_mode: int = CombatRulesData.MODE_AUTO  # C4: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var combat_rules_on: bool = false
var combat_rules_config: Dictionary = {}
var combat_rules: CombatRulesModel
var combat_rules_overlay: CombatRulesOverlay

func _combat_rules_active() -> bool:
	if combat_rules_mode == CombatRulesData.MODE_ON:
		return true
	if combat_rules_mode == CombatRulesData.MODE_OFF:
		return false
	var c4_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not c4_args.has("--script") and not c4_args.has("-s")

func _setup_combat_rules() -> void:
	if not _combat_rules_active() or combat_rules_on:
		return
	if combat_rules_config.is_empty():
		combat_rules_config = CombatRulesData.load_config()
	if combat_rules_config.is_empty() or not CombatRulesData.validate_config(combat_rules_config):
		combat_rules_config = {}
		return
	combat_rules_on = true
	combat_rules_overlay = CombatRulesOverlay.new(combat_rules_config,self)
	add_child(combat_rules_overlay)

func _begin_combat_rules() -> void:
	if combat == null:
		return
	combat_rules = CombatRulesModel.new(combat_rules_config,self)
	if not combat_rules.attach(combat):
		combat_rules = null
	if combat_rules_overlay != null:
		combat_rules_overlay.bind(combat_rules)

func _end_combat_rules() -> void:
	if combat_rules != null:
		combat_rules.finish()
	if combat_rules_overlay != null:
		combat_rules_overlay.bind(null)
	combat_rules = null

# ---- Town Encounters (C5). Additive: nothing above is changed.
var town_encounters_mode: int = TownEncountersData.MODE_AUTO  # C5: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var town_encounters_on: bool = false
var town_encounters_config: Dictionary = {}
var town_encounters: TownEncountersModel
var town_encounters_overlay: TownEncountersOverlay

func _town_encounters_active() -> bool:
	if town_encounters_mode == TownEncountersData.MODE_ON:
		return true
	if town_encounters_mode == TownEncountersData.MODE_OFF:
		return false
	var c5_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not c5_args.has("--script") and not c5_args.has("-s")

func _setup_town_encounters() -> void:
	if not _town_encounters_active() or town_encounters_on:
		return
	if town_encounters_config.is_empty():
		town_encounters_config = TownEncountersData.load_config()
	if town_encounters_config.is_empty() or not TownEncountersData.validate_config(town_encounters_config):
		town_encounters_config = {}
		return
	town_encounters_on = true
	town_encounters = TownEncountersModel.new(town_encounters_config, self)
	town_encounters_overlay = TownEncountersOverlay.new(town_encounters_config, town_encounters)
	add_child(town_encounters_overlay)

# ---- Side Mechanics (C6). Additive: nothing above is changed.
var side_mechanics_mode: int = SideMechanicsData.MODE_AUTO  # C6: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var side_mechanics_on: bool = false
var side_mechanics_config: Dictionary = {}
var side_mechanics: SideMechanicsModel
var side_mechanics_overlay: SideMechanicsOverlay

func _side_mechanics_active() -> bool:
	if side_mechanics_mode == SideMechanicsData.MODE_ON:
		return true
	if side_mechanics_mode == SideMechanicsData.MODE_OFF:
		return false
	var c6_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not c6_args.has("--script") and not c6_args.has("-s")

func _setup_side_mechanics() -> void:
	if not _side_mechanics_active() or side_mechanics_on:
		return
	if side_mechanics_config.is_empty():
		side_mechanics_config = SideMechanicsData.load_config()
	if side_mechanics_config.is_empty() or not SideMechanicsData.validate_config(side_mechanics_config):
		side_mechanics_config = {}
		return
	side_mechanics_on = true
	side_mechanics = SideMechanicsModel.new(side_mechanics_config, self)
	side_mechanics_overlay = SideMechanicsOverlay.new(side_mechanics_config, side_mechanics)
	add_child(side_mechanics_overlay)

# ---- Synergy S5. Additive: nothing above is changed.
var synergy_s5_mode: int = SynergyS5Data.MODE_AUTO  # S5: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var synergy_s5_on: bool = false
var synergy_s5_config: Dictionary = {}
var synergy_s5: SynergyS5Model
var synergy_s5_overlay: SynergyS5Overlay

func _synergy_s5_active() -> bool:
	if synergy_s5_mode == SynergyS5Data.MODE_ON:
		return true
	if synergy_s5_mode == SynergyS5Data.MODE_OFF:
		return false
	var s5_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not s5_args.has("--script") and not s5_args.has("-s")

func _setup_synergy_s5() -> void:
	if not _synergy_s5_active() or synergy_s5_on:
		return
	if synergy_s5_config.is_empty():
		synergy_s5_config = SynergyS5Data.load_config()
	if synergy_s5_config.is_empty() or not SynergyS5Data.validate_config(synergy_s5_config):
		synergy_s5_config = {}
		return
	synergy_s5_on = true
	synergy_s5 = SynergyS5Model.new(synergy_s5_config, self)
	synergy_s5_overlay = SynergyS5Overlay.new(synergy_s5_config, synergy_s5)
	add_child(synergy_s5_overlay)

# ---- Alternate forms C8. Additive: nothing above is changed.
var alt_forms_mode: int = AltFormsData.MODE_AUTO  # C8: AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var alt_forms_on: bool = false
var alt_forms_config: Dictionary = {}
var alt_forms: AltFormsModel
var alt_forms_overlay: AltFormsOverlay

func _alt_forms_active() -> bool:
	if alt_forms_mode == AltFormsData.MODE_ON:
		return true
	if alt_forms_mode == AltFormsData.MODE_OFF:
		return false
	var c8_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not c8_args.has("--script") and not c8_args.has("-s")

func _setup_alt_forms() -> void:
	if not _alt_forms_active() or alt_forms_on:
		return
	if alt_forms_config.is_empty():
		alt_forms_config = AltFormsData.load_config()
	if alt_forms_config.is_empty() or not AltFormsData.validate_config(alt_forms_config):
		alt_forms_config = {}
		return
	alt_forms_on = true
	alt_forms = AltFormsModel.new(alt_forms_config, self)
	alt_forms_overlay = AltFormsOverlay.new(alt_forms_config, alt_forms)
	add_child(alt_forms_overlay)

# ---- Roster wave 4 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave4_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave4_on: bool = false
var abilities_wave4_config: Dictionary = {}
var roster_wave4_config: Dictionary = {}
var abilities_wave4_watcher: Node = null

func _abilities_wave4_active() -> bool:
	if abilities_wave4_mode == 1:
		return true
	if abilities_wave4_mode == 0:
		return false
	var w4_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w4_args.has("--script") and not w4_args.has("-s")

func _setup_abilities_wave4(economy_config: Dictionary) -> void:
	if not _abilities_wave4_active() or abilities_wave4_on or not roster_on:
		return
	var w4_data: Script = load("res://scripts/abilities_wave4_data.gd") as Script
	if w4_data == null:
		return
	var w4_abilities: Dictionary = w4_data.call("load_config")
	var w4_roster: Dictionary = w4_data.call("load_roster")
	if w4_abilities.is_empty() or w4_roster.is_empty():
		return
	for w4_id in w4_roster.order:
		if roster_config.get("species",{}).has(w4_id):
			return
	abilities_wave4_config = w4_abilities
	roster_wave4_config = w4_roster
	abilities_wave4_on = true
	w4_data.call("merge_into", roster_wave4_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave4_config, economy_config)
	RosterData.inject_types(roster_wave4_config, synergy_config)
	RosterData.inject_evolution(roster_wave4_config, evolution_config)
	RosterData.inject_caches(roster_wave4_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave4_config, eggs_config)

func _setup_abilities_wave4_late() -> void:
	if not abilities_wave4_on:
		return
	var w4_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w4_background != null:
		w4_background.texture = load(str(abilities_wave4_config.background)) as Texture2D
	var w4_detail: Script = load("res://scripts/abilities_wave4_detail.gd") as Script
	if w4_detail != null and w4_detail.has_method("make_watcher"):
		abilities_wave4_watcher = w4_detail.call("make_watcher",self)
		if abilities_wave4_watcher != null:
			add_child(abilities_wave4_watcher)
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave4_begin_combat() -> void:
	if not abilities_wave4_on or combat == null:
		return
	var w4_engine: Script = load("res://scripts/abilities_wave4_engine.gd") as Script
	if w4_engine != null:
		w4_engine.call("attach",combat,abilities_wave4_config,roster_wave4_config)

func _abilities_wave4_sync() -> void:
	if not abilities_wave4_on or unit_detail == null:
		return
	var w4_detail: Script = load("res://scripts/abilities_wave4_detail.gd") as Script
	if w4_detail != null:
		w4_detail.call("decorate",unit_detail,abilities_wave4_config,roster_config,evolution_config,synergy_config)
	if abilities_wave4_watcher != null:
		abilities_wave4_watcher.call("bind",unit_detail)

# ---- Roster wave 4 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave5_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave5_on: bool = false
var abilities_wave5_config: Dictionary = {}
var roster_wave5_config: Dictionary = {}
var abilities_wave5_watcher: Node = null

func _abilities_wave5_active() -> bool:
	if abilities_wave5_mode == 1:
		return true
	if abilities_wave5_mode == 0:
		return false
	var w5_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w5_args.has("--script") and not w5_args.has("-s")

func _setup_abilities_wave5(economy_config: Dictionary) -> void:
	if not _abilities_wave5_active() or abilities_wave5_on or not roster_on:
		return
	var w5_data: Script = load("res://scripts/abilities_wave5_data.gd") as Script
	if w5_data == null:
		return
	var w5_abilities: Dictionary = w5_data.call("load_config")
	var w5_roster: Dictionary = w5_data.call("load_roster")
	if w5_abilities.is_empty() or w5_roster.is_empty():
		return
	for w5_id in w5_roster.order:
		if roster_config.get("species",{}).has(w5_id):
			return
	abilities_wave5_config = w5_abilities
	roster_wave5_config = w5_roster
	abilities_wave5_on = true
	w5_data.call("merge_into", roster_wave5_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave5_config, economy_config)
	RosterData.inject_types(roster_wave5_config, synergy_config)
	RosterData.inject_evolution(roster_wave5_config, evolution_config)
	RosterData.inject_caches(roster_wave5_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave5_config, eggs_config)

func _setup_abilities_wave5_late() -> void:
	if not abilities_wave5_on:
		return
	var w5_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w5_background != null:
		w5_background.texture = load(str(abilities_wave5_config.background)) as Texture2D
	var w5_detail: Script = load("res://scripts/abilities_wave5_detail.gd") as Script
	if w5_detail != null and w5_detail.has_method("make_watcher"):
		abilities_wave5_watcher = w5_detail.call("make_watcher",self)
		if abilities_wave5_watcher != null:
			add_child(abilities_wave5_watcher)
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave5_begin_combat() -> void:
	if not abilities_wave5_on or combat == null:
		return
	var w5_engine: Script = load("res://scripts/abilities_wave5_engine.gd") as Script
	if w5_engine != null:
		w5_engine.call("attach",combat,abilities_wave5_config,roster_wave5_config)

func _abilities_wave5_sync() -> void:
	if not abilities_wave5_on or unit_detail == null:
		return
	var w5_detail: Script = load("res://scripts/abilities_wave5_detail.gd") as Script
	if w5_detail != null:
		w5_detail.call("decorate",unit_detail,abilities_wave5_config,roster_config,evolution_config,synergy_config)
	if abilities_wave5_watcher != null:
		abilities_wave5_watcher.call("bind",unit_detail)

# ---- Roster wave 6 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave6_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave6_on: bool = false
var abilities_wave6_config: Dictionary = {}
var roster_wave6_config: Dictionary = {}
var abilities_wave6_watcher: Node = null

func _abilities_wave6_active() -> bool:
	if abilities_wave6_mode == 1:
		return true
	if abilities_wave6_mode == 0:
		return false
	var w6_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w6_args.has("--script") and not w6_args.has("-s")

func _setup_abilities_wave6(economy_config: Dictionary) -> void:
	if not _abilities_wave6_active() or abilities_wave6_on or not roster_on:
		return
	var w6_data: Script = load("res://scripts/abilities_wave6_data.gd") as Script
	if w6_data == null:
		return
	var w6_abilities: Dictionary = w6_data.call("load_config")
	var w6_roster: Dictionary = w6_data.call("load_roster")
	if w6_abilities.is_empty() or w6_roster.is_empty():
		return
	for w6_id in w6_roster.order:
		if roster_config.get("species",{}).has(w6_id):
			return
	abilities_wave6_config = w6_abilities
	roster_wave6_config = w6_roster
	abilities_wave6_on = true
	w6_data.call("merge_into", roster_wave6_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave6_config, economy_config)
	RosterData.inject_types(roster_wave6_config, synergy_config)
	RosterData.inject_evolution(roster_wave6_config, evolution_config)
	RosterData.inject_caches(roster_wave6_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave6_config, eggs_config)

func _setup_abilities_wave6_late() -> void:
	if not abilities_wave6_on:
		return
	var w6_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w6_background != null:
		w6_background.texture = load(str(abilities_wave6_config.background)) as Texture2D
	var w6_detail: Script = load("res://scripts/abilities_wave6_detail.gd") as Script
	if w6_detail != null and w6_detail.has_method("make_watcher"):
		abilities_wave6_watcher = w6_detail.call("make_watcher",self)
		if abilities_wave6_watcher != null:
			add_child(abilities_wave6_watcher)
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave6_begin_combat() -> void:
	if not abilities_wave6_on or combat == null:
		return
	var w6_engine: Script = load("res://scripts/abilities_wave6_engine.gd") as Script
	if w6_engine != null:
		w6_engine.call("attach",combat,abilities_wave6_config,roster_wave6_config)

func _abilities_wave6_sync() -> void:
	if not abilities_wave6_on or unit_detail == null:
		return
	var w6_detail: Script = load("res://scripts/abilities_wave6_detail.gd") as Script
	if w6_detail != null:
		w6_detail.call("decorate",unit_detail,abilities_wave6_config,roster_config,evolution_config,synergy_config)
	if abilities_wave6_watcher != null:
		abilities_wave6_watcher.call("bind",unit_detail)

# ---- Roster wave 7 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave7_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave7_on: bool = false
var abilities_wave7_config: Dictionary = {}
var roster_wave7_config: Dictionary = {}
var abilities_wave7_watcher: Node = null

func _abilities_wave7_active() -> bool:
	if abilities_wave7_mode == 1:
		return true
	if abilities_wave7_mode == 0:
		return false
	var w7_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w7_args.has("--script") and not w7_args.has("-s")

func _setup_abilities_wave7(economy_config: Dictionary) -> void:
	if not _abilities_wave7_active() or abilities_wave7_on or not roster_on:
		return
	var w7_data: Script = load("res://scripts/abilities_wave7_data.gd") as Script
	if w7_data == null:
		return
	var w7_abilities: Dictionary = w7_data.call("load_config")
	var w7_roster: Dictionary = w7_data.call("load_roster")
	if w7_abilities.is_empty() or w7_roster.is_empty():
		return
	for w7_id in w7_roster.order:
		if roster_config.get("species",{}).has(w7_id):
			return
	abilities_wave7_config = w7_abilities
	roster_wave7_config = w7_roster
	abilities_wave7_on = true
	w7_data.call("merge_into", roster_wave7_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave7_config, economy_config)
	RosterData.inject_types(roster_wave7_config, synergy_config)
	RosterData.inject_evolution(roster_wave7_config, evolution_config)
	RosterData.inject_caches(roster_wave7_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave7_config, eggs_config)

func _setup_abilities_wave7_late() -> void:
	if not abilities_wave7_on:
		return
	var w7_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w7_background != null:
		w7_background.texture = load(str(abilities_wave7_config.background)) as Texture2D
	var w7_detail: Script = load("res://scripts/abilities_wave7_detail.gd") as Script
	if w7_detail != null and w7_detail.has_method("make_watcher"):
		abilities_wave7_watcher = w7_detail.call("make_watcher",self)
		if abilities_wave7_watcher != null:
			add_child(abilities_wave7_watcher)
	if alt_forms_on and alt_forms != null:
		var w7_parser: JSON = JSON.new()
		if w7_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave7/shiny.json")) == OK and typeof(w7_parser.data) == TYPE_DICTIONARY:
			var w7_shiny: Dictionary = w7_parser.data
			if typeof(w7_shiny.get("species")) == TYPE_DICTIONARY and typeof(w7_shiny.get("forms")) == TYPE_DICTIONARY:
				for w7_section in ["species","forms"]:
					var w7_target: Dictionary = alt_forms.config[w7_section]
					for w7_key in w7_shiny[w7_section]:
						if not w7_target.has(w7_key):
							w7_target[w7_key] = w7_shiny[w7_section][w7_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave7_begin_combat() -> void:
	if not abilities_wave7_on or combat == null:
		return
	var w7_engine: Script = load("res://scripts/abilities_wave7_engine.gd") as Script
	if w7_engine != null:
		w7_engine.call("attach",combat,abilities_wave7_config,roster_wave7_config)

func _abilities_wave7_sync() -> void:
	if not abilities_wave7_on or unit_detail == null:
		return
	var w7_detail: Script = load("res://scripts/abilities_wave7_detail.gd") as Script
	if w7_detail != null:
		w7_detail.call("decorate",unit_detail,abilities_wave7_config,roster_config,evolution_config,synergy_config)
	if abilities_wave7_watcher != null:
		abilities_wave7_watcher.call("bind",unit_detail)

# ---- Roster wave 7 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave8_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave8_on: bool = false
var abilities_wave8_config: Dictionary = {}
var roster_wave8_config: Dictionary = {}
var abilities_wave8_watcher: Node = null

func _abilities_wave8_active() -> bool:
	if abilities_wave8_mode == 1:
		return true
	if abilities_wave8_mode == 0:
		return false
	var w8_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w8_args.has("--script") and not w8_args.has("-s")

func _setup_abilities_wave8(economy_config: Dictionary) -> void:
	if not _abilities_wave8_active() or abilities_wave8_on or not roster_on:
		return
	var w8_data: Script = load("res://scripts/abilities_wave8_data.gd") as Script
	if w8_data == null:
		return
	var w8_abilities: Dictionary = w8_data.call("load_config")
	var w8_roster: Dictionary = w8_data.call("load_roster")
	if w8_abilities.is_empty() or w8_roster.is_empty():
		return
	for w8_id in w8_roster.order:
		if roster_config.get("species",{}).has(w8_id):
			return
	abilities_wave8_config = w8_abilities
	roster_wave8_config = w8_roster
	abilities_wave8_on = true
	w8_data.call("merge_into", roster_wave8_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave8_config, economy_config)
	RosterData.inject_types(roster_wave8_config, synergy_config)
	RosterData.inject_evolution(roster_wave8_config, evolution_config)
	RosterData.inject_caches(roster_wave8_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave8_config, eggs_config)

func _setup_abilities_wave8_late() -> void:
	if not abilities_wave8_on:
		return
	var w8_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w8_background != null:
		w8_background.texture = load(str(abilities_wave8_config.background)) as Texture2D
	var w8_detail: Script = load("res://scripts/abilities_wave8_detail.gd") as Script
	if w8_detail != null and w8_detail.has_method("make_watcher"):
		abilities_wave8_watcher = w8_detail.call("make_watcher",self)
		if abilities_wave8_watcher != null:
			add_child(abilities_wave8_watcher)
	if alt_forms_on and alt_forms != null:
		var w8_parser: JSON = JSON.new()
		if w8_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave8/shiny.json")) == OK and typeof(w8_parser.data) == TYPE_DICTIONARY:
			var w8_shiny: Dictionary = w8_parser.data
			if typeof(w8_shiny.get("species")) == TYPE_DICTIONARY and typeof(w8_shiny.get("forms")) == TYPE_DICTIONARY:
				for w8_section in ["species","forms"]:
					var w8_target: Dictionary = alt_forms.config[w8_section]
					for w8_key in w8_shiny[w8_section]:
						if not w8_target.has(w8_key):
							w8_target[w8_key] = w8_shiny[w8_section][w8_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave8_begin_combat() -> void:
	if not abilities_wave8_on or combat == null:
		return
	var w8_engine: Script = load("res://scripts/abilities_wave8_engine.gd") as Script
	if w8_engine != null:
		w8_engine.call("attach",combat,abilities_wave8_config,roster_wave8_config)

func _abilities_wave8_sync() -> void:
	if not abilities_wave8_on or unit_detail == null:
		return
	var w8_detail: Script = load("res://scripts/abilities_wave8_detail.gd") as Script
	if w8_detail != null:
		w8_detail.call("decorate",unit_detail,abilities_wave8_config,roster_config,evolution_config,synergy_config)
	if abilities_wave8_watcher != null:
		abilities_wave8_watcher.call("bind",unit_detail)

# ---- Roster wave 7 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave9_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave9_on: bool = false
var abilities_wave9_config: Dictionary = {}
var roster_wave9_config: Dictionary = {}
var abilities_wave9_watcher: Node = null

func _abilities_wave9_active() -> bool:
	if abilities_wave9_mode == 1:
		return true
	if abilities_wave9_mode == 0:
		return false
	var w9_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w9_args.has("--script") and not w9_args.has("-s")

func _setup_abilities_wave9(economy_config: Dictionary) -> void:
	if not _abilities_wave9_active() or abilities_wave9_on or not roster_on:
		return
	var w9_data: Script = load("res://scripts/abilities_wave9_data.gd") as Script
	if w9_data == null:
		return
	var w9_abilities: Dictionary = w9_data.call("load_config")
	var w9_roster: Dictionary = w9_data.call("load_roster")
	if w9_abilities.is_empty() or w9_roster.is_empty():
		return
	for w9_id in w9_roster.order:
		if roster_config.get("species",{}).has(w9_id):
			return
	abilities_wave9_config = w9_abilities
	roster_wave9_config = w9_roster
	abilities_wave9_on = true
	w9_data.call("merge_into", roster_wave9_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave9_config, economy_config)
	RosterData.inject_types(roster_wave9_config, synergy_config)
	RosterData.inject_evolution(roster_wave9_config, evolution_config)
	RosterData.inject_caches(roster_wave9_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave9_config, eggs_config)

func _setup_abilities_wave9_late() -> void:
	if not abilities_wave9_on:
		return
	var w9_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w9_background != null:
		w9_background.texture = load(str(abilities_wave9_config.background)) as Texture2D
	var w9_detail: Script = load("res://scripts/abilities_wave9_detail.gd") as Script
	if w9_detail != null and w9_detail.has_method("make_watcher"):
		abilities_wave9_watcher = w9_detail.call("make_watcher",self)
		if abilities_wave9_watcher != null:
			add_child(abilities_wave9_watcher)
	if alt_forms_on and alt_forms != null:
		var w9_parser: JSON = JSON.new()
		if w9_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave9/shiny.json")) == OK and typeof(w9_parser.data) == TYPE_DICTIONARY:
			var w9_shiny: Dictionary = w9_parser.data
			if typeof(w9_shiny.get("species")) == TYPE_DICTIONARY and typeof(w9_shiny.get("forms")) == TYPE_DICTIONARY:
				for w9_section in ["species","forms"]:
					var w9_target: Dictionary = alt_forms.config[w9_section]
					for w9_key in w9_shiny[w9_section]:
						if not w9_target.has(w9_key):
							w9_target[w9_key] = w9_shiny[w9_section][w9_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave9_begin_combat() -> void:
	if not abilities_wave9_on or combat == null:
		return
	var w9_engine: Script = load("res://scripts/abilities_wave9_engine.gd") as Script
	if w9_engine != null:
		w9_engine.call("attach",combat,abilities_wave9_config,roster_wave9_config)

func _abilities_wave9_sync() -> void:
	if not abilities_wave9_on or unit_detail == null:
		return
	var w9_detail: Script = load("res://scripts/abilities_wave9_detail.gd") as Script
	if w9_detail != null:
		w9_detail.call("decorate",unit_detail,abilities_wave9_config,roster_config,evolution_config,synergy_config)
	if abilities_wave9_watcher != null:
		abilities_wave9_watcher.call("bind",unit_detail)

# ---- Roster wave 7 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave10_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave10_on: bool = false
var abilities_wave10_config: Dictionary = {}
var roster_wave10_config: Dictionary = {}
var abilities_wave10_watcher: Node = null

func _abilities_wave10_active() -> bool:
	if abilities_wave10_mode == 1:
		return true
	if abilities_wave10_mode == 0:
		return false
	var w10_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w10_args.has("--script") and not w10_args.has("-s")

func _setup_abilities_wave10(economy_config: Dictionary) -> void:
	if not _abilities_wave10_active() or abilities_wave10_on or not roster_on:
		return
	var w10_data: Script = load("res://scripts/abilities_wave10_data.gd") as Script
	if w10_data == null:
		return
	var w10_abilities: Dictionary = w10_data.call("load_config")
	var w10_roster: Dictionary = w10_data.call("load_roster")
	if w10_abilities.is_empty() or w10_roster.is_empty():
		return
	for w10_id in w10_roster.order:
		if roster_config.get("species",{}).has(w10_id):
			return
	abilities_wave10_config = w10_abilities
	roster_wave10_config = w10_roster
	abilities_wave10_on = true
	w10_data.call("merge_into", roster_wave10_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave10_config, economy_config)
	RosterData.inject_types(roster_wave10_config, synergy_config)
	RosterData.inject_evolution(roster_wave10_config, evolution_config)
	RosterData.inject_caches(roster_wave10_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave10_config, eggs_config)

func _setup_abilities_wave10_late() -> void:
	if not abilities_wave10_on:
		return
	var w10_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w10_background != null:
		w10_background.texture = load(str(abilities_wave10_config.background)) as Texture2D
	var w10_detail: Script = load("res://scripts/abilities_wave10_detail.gd") as Script
	if w10_detail != null and w10_detail.has_method("make_watcher"):
		abilities_wave10_watcher = w10_detail.call("make_watcher",self)
		if abilities_wave10_watcher != null:
			add_child(abilities_wave10_watcher)
	if alt_forms_on and alt_forms != null:
		var w10_parser: JSON = JSON.new()
		if w10_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave10/shiny.json")) == OK and typeof(w10_parser.data) == TYPE_DICTIONARY:
			var w10_shiny: Dictionary = w10_parser.data
			if typeof(w10_shiny.get("species")) == TYPE_DICTIONARY and typeof(w10_shiny.get("forms")) == TYPE_DICTIONARY:
				for w10_section in ["species","forms"]:
					var w10_target: Dictionary = alt_forms.config[w10_section]
					for w10_key in w10_shiny[w10_section]:
						if not w10_target.has(w10_key):
							w10_target[w10_key] = w10_shiny[w10_section][w10_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave10_begin_combat() -> void:
	if not abilities_wave10_on or combat == null:
		return
	var w10_engine: Script = load("res://scripts/abilities_wave10_engine.gd") as Script
	if w10_engine != null:
		w10_engine.call("attach",combat,abilities_wave10_config,roster_wave10_config)

func _abilities_wave10_sync() -> void:
	if not abilities_wave10_on or unit_detail == null:
		return
	var w10_detail: Script = load("res://scripts/abilities_wave10_detail.gd") as Script
	if w10_detail != null:
		w10_detail.call("decorate",unit_detail,abilities_wave10_config,roster_config,evolution_config,synergy_config)
	if abilities_wave10_watcher != null:
		abilities_wave10_watcher.call("bind",unit_detail)

# ---- Roster wave 7 (C1) + PAC abilities (C2). Additive hooks only.
var abilities_wave11_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave12_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave13_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave14_mode: int = -1  # AUTO (-1), off (0), on (1); AUTO is off headless or under --script
var abilities_wave11_on: bool = false
var abilities_wave12_on: bool = false
var abilities_wave13_on: bool = false
var abilities_wave14_on: bool = false
var abilities_wave11_config: Dictionary = {}
var abilities_wave12_config: Dictionary = {}
var abilities_wave13_config: Dictionary = {}
var abilities_wave14_config: Dictionary = {}
var roster_wave11_config: Dictionary = {}
var roster_wave12_config: Dictionary = {}
var roster_wave13_config: Dictionary = {}
var roster_wave14_config: Dictionary = {}
var abilities_wave11_watcher: Node = null
var abilities_wave12_watcher: Node = null
var abilities_wave13_watcher: Node = null
var abilities_wave14_watcher: Node = null

func _abilities_wave11_active() -> bool:
	if abilities_wave11_mode == 1:
		return true
	if abilities_wave11_mode == 0:
		return false
	var w11_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w11_args.has("--script") and not w11_args.has("-s")
func _abilities_wave12_active() -> bool:
	if abilities_wave12_mode == 1:
		return true
	if abilities_wave12_mode == 0:
		return false
	var w12_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w12_args.has("--script") and not w12_args.has("-s")
func _abilities_wave13_active() -> bool:
	if abilities_wave13_mode == 1:
		return true
	if abilities_wave13_mode == 0:
		return false
	var w13_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w13_args.has("--script") and not w13_args.has("-s")

func _abilities_wave14_active() -> bool:
	if abilities_wave14_mode == 1:
		return true
	if abilities_wave14_mode == 0:
		return false
	var w14_args: PackedStringArray = OS.get_cmdline_args()
	return DisplayServer.get_name() != "headless" and not w14_args.has("--script") and not w14_args.has("-s")

func _setup_abilities_wave11(economy_config: Dictionary) -> void:
	if not _abilities_wave11_active() or abilities_wave11_on or not roster_on:
		return
	var w11_data: Script = load("res://scripts/abilities_wave11_data.gd") as Script
	if w11_data == null:
		return
	var w11_abilities: Dictionary = w11_data.call("load_config")
	var w11_roster: Dictionary = w11_data.call("load_roster")
	if w11_abilities.is_empty() or w11_roster.is_empty():
		return
	for w11_id in w11_roster.order:
		if roster_config.get("species",{}).has(w11_id):
			return
	abilities_wave11_config = w11_abilities
	roster_wave11_config = w11_roster
	abilities_wave11_on = true
	w11_data.call("merge_into", roster_wave11_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave11_config, economy_config)
	RosterData.inject_types(roster_wave11_config, synergy_config)
	RosterData.inject_evolution(roster_wave11_config, evolution_config)
	RosterData.inject_caches(roster_wave11_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave11_config, eggs_config)
func _setup_abilities_wave12(economy_config: Dictionary) -> void:
	if not _abilities_wave12_active() or abilities_wave12_on or not roster_on:
		return
	var w12_data: Script = load("res://scripts/abilities_wave12_data.gd") as Script
	if w12_data == null:
		return
	var w12_abilities: Dictionary = w12_data.call("load_config")
	var w12_roster: Dictionary = w12_data.call("load_roster")
	if w12_abilities.is_empty() or w12_roster.is_empty():
		return
	for w12_id in w12_roster.order:
		if roster_config.get("species",{}).has(w12_id):
			return
	abilities_wave12_config = w12_abilities
	roster_wave12_config = w12_roster
	abilities_wave12_on = true
	w12_data.call("merge_into", roster_wave12_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave12_config, economy_config)
	RosterData.inject_types(roster_wave12_config, synergy_config)
	RosterData.inject_evolution(roster_wave12_config, evolution_config)
	RosterData.inject_caches(roster_wave12_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave12_config, eggs_config)
func _setup_abilities_wave13(economy_config: Dictionary) -> void:
	if not _abilities_wave13_active() or abilities_wave13_on or not roster_on:
		return
	var w13_data: Script = load("res://scripts/abilities_wave13_data.gd") as Script
	if w13_data == null:
		return
	var w13_abilities: Dictionary = w13_data.call("load_config")
	var w13_roster: Dictionary = w13_data.call("load_roster")
	if w13_abilities.is_empty() or w13_roster.is_empty():
		return
	for w13_id in w13_roster.order:
		if roster_config.get("species",{}).has(w13_id):
			return
	abilities_wave13_config = w13_abilities
	roster_wave13_config = w13_roster
	abilities_wave13_on = true
	w13_data.call("merge_into", roster_wave13_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave13_config, economy_config)
	RosterData.inject_types(roster_wave13_config, synergy_config)
	RosterData.inject_evolution(roster_wave13_config, evolution_config)
	RosterData.inject_caches(roster_wave13_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave13_config, eggs_config)

func _setup_abilities_wave14(economy_config: Dictionary) -> void:
	if not _abilities_wave14_active() or abilities_wave14_on or not roster_on:
		return
	var w14_data: Script = load("res://scripts/abilities_wave14_data.gd") as Script
	if w14_data == null:
		return
	var w14_abilities: Dictionary = w14_data.call("load_config")
	var w14_roster: Dictionary = w14_data.call("load_roster")
	if w14_abilities.is_empty() or w14_roster.is_empty():
		return
	for w14_id in w14_roster.order:
		if roster_config.get("species",{}).has(w14_id):
			return
	abilities_wave14_config = w14_abilities
	roster_wave14_config = w14_roster
	abilities_wave14_on = true
	w14_data.call("merge_into", roster_wave14_config, roster_config)
	if not economy_config.is_empty():
		RosterData.inject_economy(roster_wave14_config, economy_config)
	RosterData.inject_types(roster_wave14_config, synergy_config)
	RosterData.inject_evolution(roster_wave14_config, evolution_config)
	RosterData.inject_caches(roster_wave14_config)
	if eggs_config.is_empty():
		eggs_config = EggData.load_config()
	RosterData.inject_hatch(roster_wave14_config, eggs_config)

func _setup_abilities_wave11_late() -> void:
	if not abilities_wave11_on:
		return
	var w11_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w11_background != null:
		w11_background.texture = load(str(abilities_wave11_config.background)) as Texture2D
	var w11_detail: Script = load("res://scripts/abilities_wave11_detail.gd") as Script
	if w11_detail != null and w11_detail.has_method("make_watcher"):
		abilities_wave11_watcher = w11_detail.call("make_watcher",self)
		if abilities_wave11_watcher != null:
			add_child(abilities_wave11_watcher)
	if alt_forms_on and alt_forms != null:
		var w11_parser: JSON = JSON.new()
		if w11_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave11/shiny.json")) == OK and typeof(w11_parser.data) == TYPE_DICTIONARY:
			var w11_shiny: Dictionary = w11_parser.data
			if typeof(w11_shiny.get("species")) == TYPE_DICTIONARY and typeof(w11_shiny.get("forms")) == TYPE_DICTIONARY:
				for w11_section in ["species","forms"]:
					var w11_target: Dictionary = alt_forms.config[w11_section]
					for w11_key in w11_shiny[w11_section]:
						if not w11_target.has(w11_key):
							w11_target[w11_key] = w11_shiny[w11_section][w11_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
func _setup_abilities_wave12_late() -> void:
	if not abilities_wave12_on:
		return
	var w12_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w12_background != null:
		w12_background.texture = load(str(abilities_wave12_config.background)) as Texture2D
	var w12_detail: Script = load("res://scripts/abilities_wave12_detail.gd") as Script
	if w12_detail != null and w12_detail.has_method("make_watcher"):
		abilities_wave12_watcher = w12_detail.call("make_watcher",self)
		if abilities_wave12_watcher != null:
			add_child(abilities_wave12_watcher)
	if alt_forms_on and alt_forms != null:
		var w12_parser: JSON = JSON.new()
		if w12_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave12/shiny.json")) == OK and typeof(w12_parser.data) == TYPE_DICTIONARY:
			var w12_shiny: Dictionary = w12_parser.data
			if typeof(w12_shiny.get("species")) == TYPE_DICTIONARY and typeof(w12_shiny.get("forms")) == TYPE_DICTIONARY:
				for w12_section in ["species","forms"]:
					var w12_target: Dictionary = alt_forms.config[w12_section]
					for w12_key in w12_shiny[w12_section]:
						if not w12_target.has(w12_key):
							w12_target[w12_key] = w12_shiny[w12_section][w12_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)
func _setup_abilities_wave13_late() -> void:
	if not abilities_wave13_on:
		return
	var w13_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w13_background != null:
		w13_background.texture = load(str(abilities_wave13_config.background)) as Texture2D
	var w13_detail: Script = load("res://scripts/abilities_wave13_detail.gd") as Script
	if w13_detail != null and w13_detail.has_method("make_watcher"):
		abilities_wave13_watcher = w13_detail.call("make_watcher",self)
		if abilities_wave13_watcher != null:
			add_child(abilities_wave13_watcher)
	if alt_forms_on and alt_forms != null:
		var w13_parser: JSON = JSON.new()
		if w13_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave13/shiny.json")) == OK and typeof(w13_parser.data) == TYPE_DICTIONARY:
			var w13_shiny: Dictionary = w13_parser.data
			if typeof(w13_shiny.get("species")) == TYPE_DICTIONARY and typeof(w13_shiny.get("forms")) == TYPE_DICTIONARY:
				for w13_section in ["species","forms"]:
					var w13_target: Dictionary = alt_forms.config[w13_section]
					for w13_key in w13_shiny[w13_section]:
						if not w13_target.has(w13_key):
							w13_target[w13_key] = w13_shiny[w13_section][w13_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _setup_abilities_wave14_late() -> void:
	if not abilities_wave14_on:
		return
	var w14_background: TextureRect = get_node_or_null("Background") as TextureRect
	if w14_background != null:
		w14_background.texture = load(str(abilities_wave14_config.background)) as Texture2D
	var w14_detail: Script = load("res://scripts/abilities_wave14_detail.gd") as Script
	if w14_detail != null and w14_detail.has_method("make_watcher"):
		abilities_wave14_watcher = w14_detail.call("make_watcher",self)
		if abilities_wave14_watcher != null:
			add_child(abilities_wave14_watcher)
	if alt_forms_on and alt_forms != null:
		var w14_parser: JSON = JSON.new()
		if w14_parser.parse(FileAccess.get_file_as_string("res://data/roster_wave14/shiny.json")) == OK and typeof(w14_parser.data) == TYPE_DICTIONARY:
			var w14_shiny: Dictionary = w14_parser.data
			if typeof(w14_shiny.get("species")) == TYPE_DICTIONARY and typeof(w14_shiny.get("forms")) == TYPE_DICTIONARY:
				for w14_section in ["species","forms"]:
					var w14_target: Dictionary = alt_forms.config[w14_section]
					for w14_key in w14_shiny[w14_section]:
						if not w14_target.has(w14_key):
							w14_target[w14_key] = w14_shiny[w14_section][w14_key]
	if shop_view != null:
		RosterWave3Data.fix_shop_portraits(shop_view, evolution_config)

func _abilities_wave11_begin_combat() -> void:
	if not abilities_wave11_on or combat == null:
		return
	var w11_engine: Script = load("res://scripts/abilities_wave11_engine.gd") as Script
	if w11_engine != null:
		w11_engine.call("attach",combat,abilities_wave11_config,roster_wave11_config)
func _abilities_wave12_begin_combat() -> void:
	if not abilities_wave12_on or combat == null:
		return
	var w12_engine: Script = load("res://scripts/abilities_wave12_engine.gd") as Script
	if w12_engine != null:
		w12_engine.call("attach",combat,abilities_wave12_config,roster_wave12_config)
func _abilities_wave13_begin_combat() -> void:
	if not abilities_wave13_on or combat == null:
		return
	var w13_engine: Script = load("res://scripts/abilities_wave13_engine.gd") as Script
	if w13_engine != null:
		w13_engine.call("attach",combat,abilities_wave13_config,roster_wave13_config)

func _abilities_wave14_begin_combat() -> void:
	if not abilities_wave14_on or combat == null:
		return
	var w14_engine: Script = load("res://scripts/abilities_wave14_engine.gd") as Script
	if w14_engine != null:
		w14_engine.call("attach",combat,abilities_wave14_config,roster_wave14_config)

func _abilities_wave11_sync() -> void:
	if not abilities_wave11_on or unit_detail == null:
		return
	var w11_detail: Script = load("res://scripts/abilities_wave11_detail.gd") as Script
	if w11_detail != null:
		w11_detail.call("decorate",unit_detail,abilities_wave11_config,roster_config,evolution_config,synergy_config)
	if abilities_wave11_watcher != null:
		abilities_wave11_watcher.call("bind",unit_detail)
func _abilities_wave12_sync() -> void:
	if not abilities_wave12_on or unit_detail == null:
		return
	var w12_detail: Script = load("res://scripts/abilities_wave12_detail.gd") as Script
	if w12_detail != null:
		w12_detail.call("decorate",unit_detail,abilities_wave12_config,roster_config,evolution_config,synergy_config)
	if abilities_wave12_watcher != null:
		abilities_wave12_watcher.call("bind",unit_detail)
func _abilities_wave13_sync() -> void:
	if not abilities_wave13_on or unit_detail == null:
		return
	var w13_detail: Script = load("res://scripts/abilities_wave13_detail.gd") as Script
	if w13_detail != null:
		w13_detail.call("decorate",unit_detail,abilities_wave13_config,roster_config,evolution_config,synergy_config)
	if abilities_wave13_watcher != null:
		abilities_wave13_watcher.call("bind",unit_detail)
func _abilities_wave14_sync() -> void:
	if not abilities_wave14_on or unit_detail == null:
		return
	var w14_detail: Script = load("res://scripts/abilities_wave14_detail.gd") as Script
	if w14_detail != null:
		w14_detail.call("decorate",unit_detail,abilities_wave14_config,roster_config,evolution_config,synergy_config)
	if abilities_wave14_watcher != null:
		abilities_wave14_watcher.call("bind",unit_detail)
