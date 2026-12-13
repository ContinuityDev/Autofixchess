extends RefCounted
class_name AdditionalPicksModel

const MODE_AUTO = -1
const MODE_OFF = 0
const MODE_ON = 1
const PHASE_IDLE = "idle"
const PHASE_OPEN = "open"
const PHASE_DONE = "done"
const REASON_PICK = "pick"
const REASON_AUTO = "auto"
const REASON_FORCED = "forced"

signal started(stage: int, offers: Array)
signal picked(result: Dictionary)

var config: Dictionary
var rng: RandomNumberGenerator
var phase: String = PHASE_IDLE
var stage: int = 0
var offers: Array[Dictionary] = []
var leftover: Array[String] = []
var chosen: Array[String] = []
var unlocked: Array[String] = []
var history: Array[Dictionary] = []
var last_result: Dictionary = {}
var last_reject: String = ""
var _offer_shop_config: Dictionary = {}

func _init(seed: int = 1, p_config: Dictionary = {}) -> void:
	config = AdditionalPicksData.load_config() if p_config.is_empty() else (p_config.duplicate(true) if AdditionalPicksData.validate(p_config) else {})
	reset(seed)

func reset(seed: int) -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = seed
	phase = PHASE_IDLE
	stage = 0
	offers.clear()
	leftover.clear()
	chosen.clear()
	unlocked.clear()
	history.clear()
	last_result.clear()
	last_reject = ""
	_offer_shop_config = {}

func enabled() -> bool:
	return not config.is_empty()

func is_pick_stage(p_stage: int) -> bool:
	return AdditionalPicksData.is_pick_stage(config,p_stage)

func is_open() -> bool:
	return phase == PHASE_OPEN

func is_done() -> bool:
	return phase == PHASE_DONE

func withheld_species() -> Array[String]:
	var out: Array[String] = []
	if bool(config.get("withhold_candidates",false)):
		out = AdditionalPicksData.all_candidates(config)
	return out

func _available(p_stage: int) -> Array[String]:
	var out: Array[String] = []
	for species in AdditionalPicksData.candidates(config,p_stage):
		if species not in unlocked:
			out.append(species)
	return out

func _shuffle(values: Array[String]) -> void:
	for i in range(values.size()-1,0,-1):
		var j: int = rng.randi_range(0,i)
		var tmp: String = values[i]
		values[i] = values[j]
		values[j] = tmp

func _species_info(species: String, shop_config: Dictionary) -> Dictionary:
	var tier: String = str(shop_config.get("unit_tiers",{}).get(species,""))
	var n: int = AdditionalPicksData.species_stages(config,species)
	return {"species":species,"tier":tier,"cost":int(shop_config.get("buy_cost_by_tier",{}).get(tier,0)),"copies":AdditionalPicksData.pool_copies(config,tier,n),"stages":n}

func roll_offers(p_stage: int, shop_config: Dictionary = {}) -> Dictionary:
	var cards: Array[Dictionary] = []
	var rest: Array[String] = []
	if not enabled() or not is_pick_stage(p_stage):
		return {"offers":cards,"leftover":rest}
	var econ: Dictionary = EconomyData.load_config() if shop_config.is_empty() else shop_config
	var cands: Array[String] = _available(p_stage)
	_shuffle(cands)
	var n: int = mini(int(config.offers.count),cands.size())
	rest.assign(cands.slice(n))
	var pool: Array[String] = AdditionalPicksData.item_pool(config)
	_shuffle(pool)
	for i in range(n):
		var card: Dictionary = _species_info(cands[i],econ)
		card["item"] = pool[i]
		cards.append(card)
	return {"offers":cards,"leftover":rest}

func begin(p_stage: int, shop_config: Dictionary = {}) -> bool:
	if not enabled():
		last_reject = "disabled"
	elif not is_pick_stage(p_stage):
		last_reject = "not_a_pick_stage"
	elif is_open():
		last_reject = "already_open"
	elif _available(p_stage).is_empty():
		last_reject = "no_candidates"
	else:
		_offer_shop_config = EconomyData.load_config() if shop_config.is_empty() else shop_config
		var rolled: Dictionary = roll_offers(p_stage,_offer_shop_config)
		phase = PHASE_OPEN
		stage = p_stage
		offers.assign(rolled.offers)
		leftover.assign(rolled.leftover)
		last_reject = ""
		started.emit(stage,offers.duplicate(true))
		return true
	return false

func pick(index: int, reason: String = REASON_PICK) -> Dictionary:
	if not is_open():
		last_reject = "not_open"
		return {}
	if index < 0 or index >= offers.size():
		last_reject = "bad_index"
		return {}
	var card: Dictionary = offers[index]
	var species: String = str(card.species)
	var offered: Array[String] = []
	var items: Array[String] = []
	for entry in offers:
		offered.append(str(entry.species))
		items.append(str(entry.item))
	chosen.append(species)
	if species not in unlocked:
		unlocked.append(species)
	var bonus: Array[Dictionary] = []
	for id in leftover.slice(0,int(config.offers.bot_slots)):
		if id in unlocked:
			continue
		var info: Dictionary = _species_info(id,_offer_shop_config)
		bonus.append({"species":id,"tier":str(info.tier),"copies":int(info.copies)})
		unlocked.append(id)
	last_result = {"stage":stage,"index":index,"species":species,"item":str(card.item),"tier":str(card.tier),"cost":int(card.cost),"copies":int(card.copies),"reason":reason,"offered":offered,"items":items,"bonus":bonus,"unlocked":unlocked.duplicate()}
	history.append(last_result.duplicate(true))
	phase = PHASE_DONE
	offers.clear()
	leftover.clear()
	last_reject = ""
	picked.emit(last_result.duplicate(true))
	return result()

func auto_pick(reason: String = REASON_AUTO) -> Dictionary:
	if not is_open():
		return {}
	return pick(rng.randi_range(0,offers.size()-1),reason)

func result() -> Dictionary:
	return last_result.duplicate(true)

static func unlock(shop: ShopModel, species: String, copies: int) -> int:
	if shop == null or copies < 0 or not shop.pool.has(species):
		return -1
	var count: int = int(shop.pool[species])+copies
	shop.pool[species] = count
	return count

static func withhold(shop: ShopModel, species: Array) -> int:
	var count: int = 0
	if shop == null:
		return count
	for id in species:
		if shop.pool.has(id) and int(shop.pool[id]) != 0:
			shop.pool[id] = 0
			count += 1
	return count
