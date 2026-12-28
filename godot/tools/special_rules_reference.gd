extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP C7 (Special game rules).
var fails: int = 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _b(v: bool) -> int:
	return 1 if v else 0

func _rect_str(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [int(round(r.position.x)),int(round(r.position.y)),int(round(r.size.x)),int(round(r.size.y))]

func _initialize() -> void:
	call_deferred("_run")

func _canonical(v: Variant) -> String:
	if v is Dictionary:
		var keys: Array = []
		for k in v:
			keys.append(str(k))
		keys.sort()
		var parts: PackedStringArray = []
		for k in keys:
			parts.append(str(k) + "=" + _canonical(v[k]))
		return "{" + ",".join(parts) + "}"
	if v is Array:
		var items: PackedStringArray = []
		for item in v:
			items.append(_canonical(item))
		return "[" + ",".join(items) + "]"
	if v is bool:
		return "1" if v else "0"
	if v is int or v is float:
		return "%d" % int(v)
	return str(v)

func _run() -> void:
	var cfg: Dictionary = SpecialRulesData.load_config()
	_check(SpecialRulesData.validate_config(cfg),"config valid")
	if not SpecialRulesData.validate_config(cfg):
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	print("C7_CONFIG ver=%d rules=%d excluded=%d hotkey=%s portrait=%s" % [int(cfg.schema_version),cfg.order.size(),cfg.excluded.size(),str(cfg.hotkey),SpecialRulesData.portrait_path("pikachu",1).get_file()])
	for id in cfg.order:
		var r: Dictionary = cfg.rules[id]
		print("C7_RULE %s name=%s params=%s" % [str(id),str(r.name),_canonical(r.params)])
	var picks: PackedStringArray = []
	for seed in [1,2,3,7,42,100,2026]:
		var chosen: String = SpecialRulesData.random_rule(cfg,seed)
		_check(chosen == SpecialRulesData.resolve(cfg,"RANDOM",seed),"deterministic random")
		picks.append("%d:%s" % [seed,chosen])
	print("C7_RANDOM " + ",".join(picks))

	var m: SpecialRulesModel = SpecialRulesModel.new(cfg)
	var b: BoardModel = BoardModel.new()
	var shop: ShopModel = ShopModel.new(b,42)
	var economy: EconomyModel = EconomyModel.new(b)
	m._attach(b,SpecialRulesModel.BoardAdapter)
	m._attach(shop,SpecialRulesModel.ShopAdapter)
	m._attach(economy,SpecialRulesModel.EconomyAdapter)
	b.gold = 50
	var normal_cost: int = shop.cost_of("pikachu")
	var normal_interest: int = economy.interest()
	var normal_team: int = b.max_team_size()
	print("C7_NORMAL cost=%d interest=%d team=%d" % [normal_cost,normal_interest,normal_team])

	m.state.started = true
	m.state.active = "FREE_MARKET"
	m.state.selection = "FREE_MARKET"
	shop.roll_all()
	var bought: bool = shop.buy(0)
	var after_buy: int = b.gold
	var sold: bool = false
	for uid in b.units.keys():
		sold = b.sell(str(uid))
		break
	_check(bought and sold and b.gold == 50,"free market")
	print("C7_FREE_MARKET cost=%d bought=%d after_buy=%d sold=%d after_sell=%d" % [shop.cost_of("pikachu"),_b(bought),after_buy,_b(sold),b.gold])

	m.state.active = "CROWDED"
	m.state.selection = "CROWDED"
	var caps: PackedStringArray = []
	for level in [2,3,5,9]:
		b.set_level(level)
		caps.append("%d:%d" % [level,b.max_team_size()])
	print("C7_CROWDED " + ",".join(caps))

	m.state.active = "BLOOD_MONEY"
	m.state.selection = "BLOOD_MONEY"
	_check(economy.interest() == 0,"blood money interest")
	print("C7_BLOOD_MONEY interest=%d" % economy.interest())

	m.state.active = SpecialRulesData.random_rule(cfg,42)
	m.state.selection = "RANDOM"
	m.state.seed = 42
	var saved: Dictionary = m.snapshot()
	var decoded: Variant = SpecialRulesData.parse_json(JSON.stringify(saved))
	var valid: bool = SpecialRulesData.validate_state(cfg,decoded)
	var restored: bool = valid and m.restore_state(decoded)
	var bad: Dictionary = saved.duplicate(true)
	bad.active = "UNKNOWN"
	var rejected: bool = not SpecialRulesData.validate_state(cfg,bad)
	_check(valid and restored and rejected and SpecialRulesData.parse_json("{broken") == null,"state persistence")
	print("C7_SAVE valid=%d restored=%d rejected=%d active=%s" % [_b(valid),_b(restored),_b(rejected),str(m.state.active)])

	var o1080: int = SpecialRulesLayout.overlap_count(cfg,Vector2(1920,1080))
	var o720: int = SpecialRulesLayout.overlap_count(cfg,Vector2(1280,720))
	_check(o1080 == 0 and o720 == 0,"layout overlaps")
	print("C7_LAYOUT menu=%s game=%s card=%s overlaps1080=%d overlaps720=%d" % [_rect_str(SpecialRulesLayout.to_rect(cfg.layout.menu_button)),_rect_str(SpecialRulesLayout.to_rect(cfg.layout.game_button)),_rect_str(SpecialRulesLayout.to_rect(cfg.layout.card)),o1080,o720])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
