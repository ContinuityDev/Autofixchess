extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP C4 (More status effects and combat rules).
var fails: int = 0
var cfg: Dictionary = {}
var c: CombatModel
var r: CombatRulesModel
var a: CombatEntity
var b: CombatEntity
var ally: CombatEntity

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _b(v: bool) -> int:
	return 1 if v else 0

func _initialize() -> void:
	call_deferred("_run")

func _fixture(variant: int = 0, synergies: bool = true) -> void:
	match variant:
		1: c = ItemCombatModel.new(7,true)
		2: c = BerryCombatModel.new(7,true)
		3: c = SynergyEffectsCombatModel.new(7,true)
		4: c = SynergyS3CombatModel.new(7,true)
		5: c = SynergyS4CombatModel.new(7,true)
		_: c = CombatModel.new(7,true)
	c.use_synergies = synergies
	a = CombatEntity.new("a","squirtle",0,Vector2i(3,1),{"hp":1000,"atk":20,"defense":10,"special_defense":8,"range":1,"speed":50,"max_pp":100,"ability":{"type":"single","power":20}})
	b = CombatEntity.new("b","gastly",1,Vector2i(3,2),{"hp":1000,"atk":20,"defense":10,"special_defense":8,"range":1,"speed":50,"max_pp":100,"ability":{"type":"single","power":20}})
	ally = CombatEntity.new("ally","bulbasaur",0,Vector2i(2,1),{"hp":1000,"atk":20,"defense":10,"special_defense":8,"range":1,"speed":50,"max_pp":100,"ability":{"type":"heal","power":40}})
	c.entities = [a,b,ally]
	r = CombatRulesModel.new(cfg)
	r.auto_triggers = false
	_check(r.attach(c),"attach variant %d" % variant)
	_hold()

func _hold() -> void:
	for e in c.entities:
		e.cooldown = 100000

func _advance(ms: int) -> void:
	var elapsed: int = 0
	while elapsed < ms and not c.finished:
		c.step(20)
		elapsed += 20

func _rect_str(v: Rect2) -> String:
	return "%d,%d,%d,%d" % [roundi(v.position.x),roundi(v.position.y),roundi(v.size.x),roundi(v.size.y)]

func _run() -> void:
	cfg = CombatRulesData.load_config()
	_check(CombatRulesData.validate_config(cfg),"config valid")
	if not CombatRulesData.validate_config(cfg):
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	print("C4_CONFIG ver=%d statuses=%d tick=%d cc=%d" % [int(cfg.schema_version),cfg.order.size(),int(cfg.tick_ms),int(cfg.cc_cooldown_ms)])

	for id in cfg.order:
		_fixture()
		var source: CombatEntity = a
		var target: CombatEntity = b
		var ok: bool = r.apply_status(target,str(id),source)
		var initial: int = r.remaining(target,str(id))
		var act: int = _b(r.can_act(target))
		var move: int = _b(r.can_move(target))
		var casting: int = _b(r.can_cast(target))
		_advance(1000)
		var after: int = r.remaining(target,str(id))
		var hp: int = target.hp
		_check(ok,"apply " + str(id))
		var cleaned: int = r.cleanse(target)
		var remaining: int = r.remaining(target,str(id))
		if str(cfg.statuses[id].kind) == "negative":
			_check(remaining == 0,"cleanse " + str(id))
		else:
			_check(remaining > 0,"positive remains " + str(id))
		print("C4_STATUS %s applied=%d initial=%d act=%d move=%d cast=%d after1000=%d hp=%d cleansed=%d left=%d" % [str(id),_b(ok),initial,act,move,casting,after,hp,cleaned,remaining])

	_fixture()
	for i in range(4):
		r.apply_status(b,"poison",a)
	var stacks: int = b.poison_stacks
	r.apply_status(b,"paralysis",a,1000)
	r.apply_status(b,"paralysis",a,500)
	var speed: int = roundi(b.eff_speed())
	r.apply_status(b,"fatigue",a)
	b.add_pp(20)
	print("C4_STACK poison=%d paralysis=%d speed=%d fatigue_pp=%d" % [stacks,b.paralysis,speed,b.pp])
	_check(stacks == 3 and b.paralysis == 1000 and speed == 25 and b.pp == 10,"stack and refresh")

	_fixture()
	r.apply_status(b,"burn",a)
	var rune: bool = r.apply_status(b,"rune_protect",b)
	var denied: int = 0
	for id in cfg.order:
		if str(cfg.statuses[id].kind) == "negative" and not r.apply_status(b,str(id),a):
			denied += 1
	r.cleanse(b)
	r.remove_status(b,"rune_protect")
	r.grant_immunity(b,"freeze")
	var immune: bool = not r.apply_status(b,"freeze",a)
	print("C4_RUNE applied=%d burn=%d denied=%d immune_freeze=%d" % [_b(rune),_b(r.has_status(b,"burn")),denied,_b(immune)])
	_check(rune and denied == 19 and immune,"rune protection")

	_fixture()
	b.hp = 500
	c._heal_synergy(b,40)
	var normal_heal: int = b.hp-500
	r.apply_status(b,"burn",a)
	var before: int = b.hp
	c._heal_synergy(b,40)
	var burn_heal: int = b.hp-before
	r.apply_status(b,"wound",a)
	before = b.hp
	c._heal_synergy(b,40)
	var wound_heal: int = b.hp-before
	b.pp = b.max_pp
	ally.hp = 500
	r.apply_status(ally,"wound",b)
	c.cast(ally,null)
	var direct_heal: int = ally.hp-500
	print("C4_HEAL normal=%d burn=%d wound=%d direct_wound=%d" % [normal_heal,burn_heal,wound_heal,direct_heal])
	_check(normal_heal == 40 and burn_heal == 20 and wound_heal == 0 and direct_heal == 0,"healing")

	_fixture()
	var normal: int = c.damage(a,b,60)
	var normal_special: int = c.damage(a,b,60,true)
	r.apply_status(b,"armor_reduction",a)
	var broken: int = c.damage(a,b,60)
	var broken_special: int = c.damage(a,b,60,true)
	print("C4_ARMOR normal=%d reduced=%d special=%d special_reduced=%d def=%d" % [normal,broken,normal_special,broken_special,r.effective_armor(b)])
	_check(broken > normal and broken_special > normal_special and b.def == 10,"armor reduction")

	_fixture()
	b.shield = 100
	var shielded: int = c.damage(a,b,60)
	var hp_shielded: int = b.hp
	r.apply_status(b,"flinch",a)
	var shield_before: int = b.shield
	c.damage(a,b,60)
	var flinch_hp: int = hp_shielded-b.hp
	var flinch_shield: int = shield_before-b.shield
	_advance(1000)
	var flinch_later: bool = r.can_act(b)
	r.remove_status(b,"flinch")
	r.apply_status(b,"protect",b)
	var protected_damage: int = c.damage(a,b,60)
	r.apply_status(b,"rage",b)
	var rage_speed: int = b.speed
	var rage_damage: int = c.damage(b,a,60)
	print("C4_SHIELD shielded=%d hp_loss=0 flinch_hp=%d flinch_shield=%d flinch_act1000=%d protect=%d rage_speed=%d rage_damage=%d" % [shielded,flinch_hp,flinch_shield,_b(flinch_later),protected_damage,rage_speed,rage_damage])
	_check(hp_shielded == 1000 and flinch_hp > 0 and protected_damage == 0 and flinch_later,"shield and protect")

	_fixture()
	r.apply_status(b,"silence",a)
	b.pp = 100
	c.cast(b,a)
	var silent_pp: int = b.pp
	b.pp = 10
	c.damage(a,b,20)
	var silent_gain: int = b.pp
	r.remove_status(b,"silence")
	b.pp = 100
	c.cast(b,a)
	print("C4_SILENCE blocked_pp=%d damage_pp=%d released_pp=%d" % [silent_pp,silent_gain,b.pp])
	_check(silent_pp == 100 and silent_gain == 10 and b.pp == 0,"silence")

	_fixture()
	r.apply_status(b,"freeze",a,2000)
	var repeat_freeze: bool = r.apply_status(b,"freeze",a,2000)
	r.apply_status(b,"burn",a)
	_advance(1000)
	var frozen_left: int = r.remaining(b,"freeze")
	var cc_block: bool = not r.apply_status(b,"sleep",a)
	_advance(1500)
	var sleep_ok: bool = r.apply_status(b,"sleep",a,2000)
	c.damage(a,b,10)
	var sleep_left: int = r.remaining(b,"sleep")
	for i in range(6):
		c.damage(a,b,10)
	print("C4_CONTROL repeat_freeze=%d frozen_burn1000=%d cc_block=%d sleep=%d sleep_after_hit=%d awake=%d" % [_b(repeat_freeze),frozen_left,_b(cc_block),_b(sleep_ok),sleep_left,_b(not r.has_status(b,"sleep"))])
	_check(not repeat_freeze and frozen_left == 0 and cc_block and sleep_ok and sleep_left == 1700 and not r.has_status(b,"sleep"),"freeze and sleep")

	_fixture()
	a.x = 3
	a.y = 0
	r.apply_status(b,"charm",a,2000)
	b.cooldown = 0
	var charm_target: CombatEntity = c._target(b,c.alive(0))
	c.step(20)
	var charm_y: int = b.y
	var charm_hp: int = a.hp
	c.damage(a,b,10)
	var charm_left: int = r.remaining(b,"charm")
	c.damage(ally,b,10)
	print("C4_CHARM target=%s y=%d charmer_hp=%d after_charmer_hit=%d after_other_hit=%d" % [charm_target.id if charm_target != null else "none",charm_y,charm_hp,charm_left,r.remaining(b,"charm")])
	_check(charm_target == a and charm_y == 1 and charm_hp == 1000 and charm_left == 1480 and r.remaining(b,"charm") == 1480,"charm")

	_fixture()
	r.apply_status(a,"confusion",b,3000)
	var targets: Dictionary = {"a":0,"b":0,"ally":0}
	for i in range(60):
		var t: CombatEntity = c._target(a,c.alive(1))
		if t != null:
			targets[t.id] = int(targets[t.id])+1
	print("C4_CONFUSION self=%d enemy=%d ally=%d" % [int(targets.a),int(targets.b),int(targets.ally)])
	_check(int(targets.a) > 0 and int(targets.b) > 0 and int(targets.ally) > 0,"confusion")

	_fixture()
	r.apply_status(b,"curse",a,1000)
	_advance(400)
	r.cleanse(b)
	var dormant: int = int(r.dormant_curses.get(b.id,0))
	r.apply_status(b,"curse",a,3000)
	var restored: int = r.remaining(b,"curse")
	r.apply_status(b,"curse",a,3000)
	var second_hp: int = b.hp
	_fixture()
	r.apply_status(b,"curse",a,1000)
	_advance(1000)
	print("C4_CURSE dormant=%d reapplied=%d second_hp=%d expired_hp=%d" % [dormant,restored,second_hp,b.hp])
	_check(dormant == 2600 and restored == 2600 and second_hp == 0 and b.hp == 0,"curse")

	_fixture()
	a.range = 4
	r.apply_status(a,"locked",b,1000)
	var locked_range: int = a.range
	_advance(1000)
	r.weather = "SNOW"
	r.apply_status(b,"freeze",a,1000)
	var snow: int = r.remaining(b,"freeze")
	print("C4_LOCK locked_range=%d restored_range=%d snow_freeze=%d" % [locked_range,a.range,snow])
	_check(locked_range == 1 and a.range == 4 and snow == 1300,"lock and weather")

	_fixture()
	c.crit_enabled = true
	a.crit_chance_bonus = 1.0
	var hp0: int = b.hp
	c._single_basic_attack(a,b)
	var crit_damage: int = hp0-b.hp
	b.items = ["rocky_helmet"]
	hp0 = b.hp
	c._single_basic_attack(a,b)
	var negated: int = hp0-b.hp
	b.items = []
	c.crit_enabled = false
	hp0 = b.hp
	c._single_basic_attack(a,b)
	var plain: int = hp0-b.hp
	print("C4_CRIT chance=%d power=%d crit=%d negated=%d plain=%d count=%d" % [roundi(CombatRulesData.crit_chance(cfg)*100.0),roundi(CombatRulesData.crit_multiplier(cfg)*100.0),crit_damage,negated,plain,int(r.breakdown(a).counters.crits)])
	_check(crit_damage == 27 and negated == plain and plain == 13,"critical hits")

	_fixture()
	c.crit_enabled = false
	b.dodge = 1.0
	var dodges: int = 0
	for i in range(100):
		var before_hp: int = b.hp
		c._single_basic_attack(a,b)
		if b.hp == before_hp:
			dodges += 1
	var base_chance: int = roundi(CombatRulesData.dodge_chance(cfg,0.2)*100.0)
	var blind_chance: int = roundi(CombatRulesData.dodge_chance(cfg,0.2,true)*100.0)
	a.items = ["xray_vision"]
	var xray: bool = r.can_dodge(b,a)
	a.items = []
	var disabled: PackedStringArray = []
	for id in ["paralysis","sleep","freeze","locked"]:
		r.apply_status(b,str(id),a,1000)
		disabled.append("%s:%d" % [str(id),_b(r.can_dodge(b,a))])
		r.remove_status(b,str(id))
		r.cc_until.clear()
	print("C4_DODGE base20=%d blind20=%d cap=%d dodges100=%d xray=%d %s" % [base_chance,blind_chance,roundi(CombatRulesData.dodge_chance(cfg,1.0)*100.0),dodges,_b(xray),",".join(disabled)])
	_check(dodges > 0 and dodges < 100 and not xray,"dodge")

	for distance in [1,2,3,5]:
		for speed2 in [25,50,100]:
			var t: Dictionary = CombatRulesData.attack_timing(cfg,float(speed2),distance)
			print("C4_TIMING distance=%d speed=%d windup=%d travel=%d total=%d impact=%d attack=%d" % [distance,speed2,roundi(float(t.windup_ms)),roundi(float(t.travel_ms)),roundi(float(t.total_ms)),CombatRulesData.impact_delay(cfg,float(t.total_ms)),roundi(float(t.attack_ms))])

	_fixture()
	c.crit_enabled = false
	a.range = 3
	a.y = 0
	b.y = 3
	c._single_basic_attack(a,b)
	var queued: int = r.pending.size()
	var impact: int = int(r.pending[0].impact_ms) if queued > 0 else 0
	_advance(impact-20)
	var before_impact: int = b.hp
	_advance(20)
	var after_impact: int = b.hp
	c._single_basic_attack(a,b)
	r.apply_status(a,"freeze",b,2000)
	_advance(impact)
	var frozen_impact: int = b.hp
	print("C4_PROJECTILE queued=%d impact=%d before=%d after=%d frozen_cancel=%d pending=%d" % [queued,impact,before_impact,after_impact,frozen_impact,r.pending.size()])
	_check(queued == 1 and before_impact == 1000 and after_impact < 1000 and frozen_impact == after_impact,"projectile")

	var variants: PackedStringArray = []
	for variant in range(6):
		_fixture(variant,variant != 0)
		r.apply_status(b,"armor_reduction",a)
		var dealt: int = c.damage(a,b,60)
		r.apply_status(b,"protect",b)
		var blocked_damage: int = c.damage(a,b,60)
		_advance(40)
		variants.append("%d:%d/%d" % [variant,dealt,blocked_damage])
		_check(dealt > 0 and blocked_damage == 0,"variant %d" % variant)
	print("C4_VARIANTS " + ",".join(variants))

	_fixture()
	r.auto_triggers = true
	a.types = ["ICE"]
	a.pp = 100
	c.cast(a,b)
	print("C4_TRIGGER ice_cast_freeze=%d" % r.remaining(b,"freeze"))
	_check(r.has_status(b,"freeze"),"automatic cast status")

	var p: Vector2 = CombatView.screen_pos(Vector2(3,2))
	var bars: Array = CombatRulesLayout.bar_rects(cfg,p)
	var badges: Array = CombatRulesLayout.badge_group(cfg,p,3,bars)
	var fl: Rect2 = CombatRulesLayout.floating(cfg,p,0,bars+badges)
	var o1080: int = CombatRulesLayout.overlap_count(cfg,Vector2(1920,1080))
	var o720: int = CombatRulesLayout.overlap_count(cfg,Vector2(1280,720))
	_check(badges.size() == 3 and fl.has_area() and o1080 == 0 and o720 == 0,"layout")
	print("C4_LAYOUT badge=%s float=%s detail=%s overlaps1080=%d overlaps720=%d" % [_rect_str(badges[0]) if not badges.is_empty() else "none",_rect_str(fl),_rect_str(CombatRulesLayout.detail(cfg,[])),o1080,o720])
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
