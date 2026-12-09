extends Control

const HUD_SCRIPT = preload("res://scripts/hud.gd")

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
var player_life := 100
var synergy_config: Dictionary = {}

func _ready() -> void:
	board = $BoardView as BoardView
	sell_zone_node = $SellZone as SellZone
	board.set_sell_zone(sell_zone_node)
	sell_zone_node.z_index = 3
	combat_view = CombatView.new()
	combat_view.z_index = 2
	add_child(combat_view)
	combat_view.hide()
	combat_view.return_requested.connect(end_fight)
	synergy_config = SynergyModel.load_config()
	hud = HUD_SCRIPT.new() as BoardHUD
	hud.z_index = 4
	add_child(hud)
	hud.level_changed.connect(_on_level_changed)
	hud.phase_changed.connect(_on_phase_changed)
	var config := EconomyData.load_config()
	if not config.is_empty():
		economy = EconomyModel.new(board.model, config)
		shop = ShopModel.new(board.model, 1, config)
		shop.unit_bought.connect(_on_shop_bought)
		shop.roll_all()
		shop_view = ShopView.new()
		shop_view.model = shop
		shop_view.economy = economy
		shop_view.synergy_config = synergy_config
		shop_view.z_index = 4
		add_child(shop_view)
	board.board_changed.connect(_refresh_hud)
	_refresh_hud()

func _on_level_changed(delta: int) -> void:
	if economy != null:
		economy.manual_level(delta)
	elif board.model.phase == BoardModel.PHASE_PICK:
		board.model.set_level(board.model.level + delta)
	_refresh_hud()

func _on_shop_bought(_unit_id: String) -> void:
	board.refresh()
	_refresh_hud()

func _on_phase_changed(_value: String) -> void:
	if board.model.phase == BoardModel.PHASE_PICK:
		start_fight()
	else:
		end_fight()

func start_fight() -> void:
	if board.model.phase == BoardModel.PHASE_FIGHT:
		return
	board.cancel_drag()
	var players: Array[UnitData] = []
	for u in board.model.units.values():
		if u.position_y > 0:
			players.append(u)
	var enemies := CombatData.ENEMY_ROSTER.slice(0,clampi(players.size(),1,CombatData.ENEMY_ROSTER.size()))
	_result_recorded = false
	combat = CombatModel.new()
	combat.use_synergies = true
	combat.synergy_config = synergy_config
	var round_number := economy.round_number if economy != null else 1
	combat.synergy_context = {"ground_depth": clampi(round_number - 1, 0, int(synergy_config.get("ground_max_depth", 5)))}
	combat.setup(players,enemies)
	fight_accumulator = 0.0
	board.model.set_phase(BoardModel.PHASE_FIGHT)
	board.refresh()
	combat_view.model = combat
	combat_view.show()
	combat_view.refresh()
	_refresh_hud()

func end_fight() -> void:
	# Only completed fights earn income and advance the round.
	var completed := board.model.phase == BoardModel.PHASE_FIGHT and combat != null and combat.finished
	_record_fight_result()
	board.cancel_drag()
	board.model.set_phase(BoardModel.PHASE_PICK)
	if completed and economy != null:
		economy.complete_round()
		shop.next_round()
	board.refresh()
	combat_view.hide()
	combat_view.model = null
	combat = null
	fight_accumulator = 0.0
	_refresh_hud()

func is_fight_running() -> bool:
	return combat != null and not combat.finished

func advance_fight(ms: int) -> void:
	if is_fight_running():
		combat.step(ms)
	_record_fight_result()
	if combat != null:
		combat_view.refresh()
	_refresh_hud()

func _record_fight_result() -> void:
	if combat == null or not combat.finished or _result_recorded:
		return
	_result_recorded = true
	if economy != null:
		economy.record_result(combat.result)
	combat_view.refresh()

func _process(delta: float) -> void:
	if is_fight_running():
		fight_accumulator += delta*1000.0
		while fight_accumulator >= 20.0 and is_fight_running():
			fight_accumulator -= 20.0
			advance_fight(20)
	_record_fight_result()
	_refresh_hud()

func _refresh_hud() -> void:
	if hud != null and board != null and board.model != null:
		hud.update_values(board.model.level, board.model.phase, board.model.gold, board.model.team_size(), board.model.max_team_size())
		hud.update_synergies(SynergyModel.compute_counts(board.model.units.values(), synergy_config), synergy_config)
		var timer := 1.0
		if combat != null and board.model.phase == BoardModel.PHASE_FIGHT:
			timer = 1.0 - float(combat.time_ms) / CombatData.LIMIT
		hud.update_combat_ui(player_life, timer)
		if economy != null:
			hud.update_economy(economy.xp, economy.xp_needed(), economy.round_number, economy.streak_type, economy.streak_value)
	if shop_view != null:
		shop_view.refresh()
