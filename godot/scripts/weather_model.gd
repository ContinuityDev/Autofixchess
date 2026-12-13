extends RefCounted
class_name WeatherModel

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
const NEUTRAL = "NEUTRAL"

var config: Dictionary
var species_types: Dictionary
var base_seed: int
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var weather: String = NEUTRAL
var mode_used: String = ""
var stage: int = 0
var active: bool = false
var scores: Dictionary = {}
var events: Array[Dictionary] = []
var next_strike_ms: int = -1
var next_sand_ms: int = -1
var strikes: int = 0
var _remainder: int = 0
var _sand: Dictionary = {}
var _lightning: Dictionary = {}

func _init(seed: int, p_config: Dictionary, p_species_types: Dictionary) -> void:
	base_seed = seed
	config = p_config.duplicate(true)
	species_types = p_species_types.duplicate(true)
	rng.seed = seed

static func score_species(species: Array, config: Dictionary, species_types: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for s in species:
		for t in species_types.get(str(s),[]):
			var w: String = WeatherData.weather_for_type(config,str(t))
			if not w.is_empty():
				out[w] = int(out.get(w,0))+1
	return out

static func best_of(scores: Dictionary, config: Dictionary) -> Dictionary:
	var best: String = ""
	var best_v: int = -1
	var second_v: int = -1
	for w in WeatherData.ids(config):
		if not scores.has(w):
			continue
		var v: int = int(scores[w])
		if v > best_v:
			second_v = best_v
			best_v = v
			best = w
		elif v > second_v:
			second_v = v
	return {"weather":best,"score":best_v,"tie":best_v==second_v and not best.is_empty()}

static func derive(species: Array, config: Dictionary, species_types: Dictionary) -> String:
	var best: Dictionary = best_of(score_species(species,config,species_types),config)
	var id: String = str(best.weather)
	if id.is_empty() or bool(best.tie) or int(best.score) < WeatherData.threshold(config,id):
		return NEUTRAL
	return id

func fight_seed(p_stage: int) -> int:
	return base_seed + int(config.get("rng",{}).get("stage_stride",101))*p_stage

func reseed(p_stage: int) -> void:
	stage = p_stage
	rng.seed = fight_seed(stage)

func choose(species: Array, forced: String = "") -> String:
	scores = score_species(species,config,species_types)
	if not forced.is_empty() and WeatherData.is_weather(config,forced):
		weather = forced
		mode_used = "forced"
	elif WeatherData.selection_mode(config) == "random":
		var pool: Array[String] = WeatherData.random_pool(config)
		weather = pool[rng.randi_range(0,pool.size()-1)]
		mode_used = "random"
	elif WeatherData.selection_mode(config) == "off":
		weather = NEUTRAL
		mode_used = "off"
	else:
		weather = derive(species,config,species_types)
		mode_used = "derived"
	return weather

func begin_fight(p_stage: int, combat: CombatModel, forced: String = "") -> String:
	reseed(p_stage)
	events.clear()
	strikes = 0
	next_strike_ms = -1
	next_sand_ms = -1
	_remainder = 0
	_sand = {}
	_lightning = {}
	var species: Array[String] = []
	for e in combat.entities:
		species.append(e.species)
	choose(species,forced)
	apply_start(combat)
	for op in WeatherData.effects(config,weather):
		match str(op.op):
			"lightning":
				_lightning = op
				next_strike_ms = rng.randi_range(int(op.initial_min_ms),int(op.initial_max_ms))
			"damage_per_second":
				_sand = op
				next_sand_ms = int(op.first_ms)
	active = true
	return weather

func _types(e: CombatEntity) -> Array:
	return species_types.get(e.species,[])

func _exempt(types: Array, op: Dictionary) -> bool:
	for t in op.get("exempt_types",[]):
		if t in types:
			return true
	return false

func apply_start(combat: CombatModel) -> void:
	var ops: Array[Dictionary] = WeatherData.effects(config,weather)
	for e in combat.entities:
		var types: Array = _types(e)
		for op in ops:
			if _exempt(types,op):
				continue
			var amount: float = float(op.get("amount",0))
			var ratio: float = float(op.get("ratio",1))
			match str(op.op):
				"speed_flat":
					var type_amounts: Dictionary = op.get("type_amounts",{})
					for t in type_amounts:
						if t in types:
							amount = float(type_amounts[t])
							break
					e.speed = maxi(0,e.speed+int(amount))
				"crit_chance":
					e.crit_chance_bonus += amount
				"dodge":
					e.dodge += amount
				"luck":
					e.luck_bonus += int(amount)
				"pp_per_sec":
					e.bonus_pp_per_sec += int(amount)
				"ap_flat":
					e.ap += int(amount)
				"atk_ratio":
					e.atk = roundi(e.atk*ratio)
				"heal_ratio":
					e.interval_heal = roundi(e.interval_heal*ratio)
					e.lifesteal *= ratio
					if str(e.ability.get("type","")) == "heal":
						e.ability["power"] = roundi(float(e.ability.get("power",20))*ratio)
					if e.ability.has("heal_ratio"):
						e.ability["heal_ratio"] = float(e.ability.heal_ratio)*ratio
				"status_duration_ratio":
					var status: String = str(op.get("status",""))
					if str(e.ability.get("status","")) == status and e.ability.has("status_ms"):
						e.ability["status_ms"] = roundi(int(e.ability.status_ms)*ratio)
					if status == "poison" and not e.on_hit_poison.is_empty():
						e.on_hit_poison["duration_ms"] = roundi(int(e.on_hit_poison.get("duration_ms",0))*ratio)
					if status == "burn" and not e.on_hit_burn.is_empty():
						e.on_hit_burn["duration_ms"] = roundi(int(e.on_hit_burn.get("duration_ms",0))*ratio)

func step(combat: CombatModel, ms: int) -> void:
	if combat == null or combat.finished or ms <= 0:
		return
	_remainder += ms
	while _remainder >= CombatData.TICK and not combat.finished:
		_remainder -= CombatData.TICK
		combat.step(CombatData.TICK)
		if not combat.finished and active:
			_tick(combat)

func _tick(combat: CombatModel) -> void:
	var t: int = combat.time_ms
	if next_sand_ms >= 0 and t >= next_sand_ms:
		next_sand_ms += int(_sand.interval_ms)
		sandstorm_pulse(combat)
	if next_strike_ms >= 0 and t >= next_strike_ms:
		next_strike_ms = t+rng.randi_range(int(_lightning.interval_min_ms),int(_lightning.interval_max_ms))
		var x: int = rng.randi_range(0,7)
		var y: int = rng.randi_range(0,5)
		strike(combat,x,y)

static func environment_damage(combat: CombatModel, entity: CombatEntity, power: int) -> int:
	if entity == null or entity.hp <= 0 or power <= 0:
		return 0
	var raw: int = maxi(1,roundi(power*20.0/maxf(1.0,20.0+entity.spe_def)))
	var absorbed: int = mini(entity.shield,raw)
	entity.shield -= absorbed
	var loss: int = mini(entity.hp,raw-absorbed)
	entity.hp -= loss
	var total: int = absorbed+loss
	if total > 0:
		combat.events.append({"t":combat.time_ms,"type":"damage","src":"weather","dst":entity.id,"amount":total,"x":entity.x,"y":entity.y})
	if entity.hp <= 0:
		combat.events.append({"t":combat.time_ms,"type":"death","src":"weather","dst":entity.id,"amount":0,"x":entity.x,"y":entity.y})
	return total

func _effect_for(id: String, kind: String) -> Dictionary:
	for op in WeatherData.effects(config,id):
		if str(op.op) == kind:
			return op
	return {}

func sandstorm_pulse(combat: CombatModel) -> int:
	if combat == null or combat.finished:
		return 0
	var rule: Dictionary = _sand if not _sand.is_empty() else _effect_for("SANDSTORM","damage_per_second")
	if rule.is_empty():
		return 0
	var hits: int = 0
	for e in combat.entities:
		if e.hp <= 0 or _exempt(_types(e),rule):
			continue
		var dealt: int = environment_damage(combat,e,int(rule.amount))
		events.append({"t":combat.time_ms,"kind":"sandstorm","dst":e.id,"amount":dealt,"x":e.x,"y":e.y})
		hits += 1
	return hits

func strike(combat: CombatModel, x: int, y: int) -> Dictionary:
	if combat == null or combat.finished:
		return {}
	var rule: Dictionary = _lightning if not _lightning.is_empty() else _effect_for("STORM","lightning")
	if rule.is_empty():
		return {}
	strikes += 1
	var ev: Dictionary = {"t":combat.time_ms,"kind":"lightning","x":x,"y":y,"dst":"","amount":0,"supercharged":false}
	var target: CombatEntity = combat.entity_at(x,y)
	if target != null:
		ev.dst = target.id
		if str(rule.immune_type) in _types(target):
			target.shield += int(rule.immune_shield)
			target.speed += int(rule.immune_speed)
			ev.supercharged = true
		else:
			ev.amount = environment_damage(combat,target,int(rule.damage))
	events.append(ev)
	return ev.duplicate(true)

func end_fight() -> void:
	active = false
	next_strike_ms = -1
	next_sand_ms = -1
	_remainder = 0

func summary() -> Dictionary:
	var best: Dictionary = best_of(scores,config)
	var threshold_id: String = weather if weather != NEUTRAL else str(best.weather)
	return {"weather":weather,"name":WeatherData.name_of(config,weather),"mode":mode_used,"stage":stage,"seed":fight_seed(stage),"scores":scores.duplicate(true),"best":str(best.weather),"best_score":int(best.score),"tie":bool(best.tie),"threshold":WeatherData.threshold(config,threshold_id),"strikes":strikes,"events":events.size()}

func lightning_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev in events:
		if str(ev.get("kind","")) == "lightning":
			out.append(ev.duplicate(true))
	return out
