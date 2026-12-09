class_name EmeraModel
extends RefCounted

signal changed
signal node_unlocked(node_id: String)
signal emera_gained(amount: int)

var config: Dictionary
var emera := 0
var unlocked: Dictionary = {"root":true}
var unlock_order: Array[String] = ["root"]
var atlas_open_flag := false
var dev_open_flag := false
var first_grant_done := false
var last_round_entered := 0
var rerolls := 0
var interest_earned := 0
var grovyle_stage := -1

func _init(p_config: Dictionary = {}) -> void:
	config = EmeraData.load_config() if p_config.is_empty() else p_config

func is_atlas_unlocked() -> bool:
	return atlas_open_flag or dev_open_flag

func _node(id: String) -> Dictionary:
	return config.get("nodes", {}).get(id, {})

func grant(amount: int) -> void:
	var before := emera
	emera = mini(255, emera + maxi(0, amount))
	if emera > before:
		emera_gained.emit(emera - before)
		changed.emit()

func on_round_entered(round_number: int) -> int:
	if round_number <= last_round_entered or config.is_empty():
		return 0
	last_round_entered = round_number
	var total := 0
	var rules: Dictionary = config.emera_rules
	if round_number >= int(rules.first_grant_round) and not first_grant_done:
		first_grant_done = true
		atlas_open_flag = true
		total += int(rules.amount)
	elif round_number > int(config.unlock_stage):
		total += int(rules.amount)
	if grovyle_stage == round_number:
		total += int(_node("grovyle").effect.amount)
		grovyle_stage = -1
	var before := emera
	emera = mini(255, emera + total)
	var gained := emera - before
	if gained > 0:
		emera_gained.emit(gained)
	changed.emit()
	return gained

func dev_open() -> void:
	if not dev_open_flag:
		dev_open_flag = true
		changed.emit()

func dev_grant(amount: int) -> void:
	dev_open()
	grant(amount)

func note_reroll() -> void:
	rerolls += 1
	if unlocked.has("spoink") and rerolls % int(config.spoink_rerolls_per_emera) == 0:
		grant(1)

func note_interest(amount: int) -> void:
	interest_earned += maxi(0, amount)

func is_unlocked(id: String) -> bool:
	return unlocked.has(id)

func is_connected_to_unlocked(id: String) -> bool:
	for link in config.get("connections", []):
		if link[0] == id and unlocked.has(link[1]) or link[1] == id and unlocked.has(link[0]):
			return true
	return false

func condition_met(id: String, ctx: Dictionary = {}) -> bool:
	var n := _node(id)
	if n.is_empty() or n.status == "locked_in_port":
		return false
	if n.type != "condition":
		return true
	match str(n.get("condition", "")):
		"keystone":
			for other in unlocked:
				if _node(other).get("type") in ["keystone","item"]:
					return true
		"mega":
			return bool(ctx.get("can_mega", false))
	return false

func node_state(id: String, ctx: Dictionary = {}) -> String:
	if _node(id).is_empty():
		return "unknown"
	if is_unlocked(id):
		return "unlocked"
	if not is_connected_to_unlocked(id):
		return "locked"
	return "unlockable" if condition_met(id,ctx) else "gated"

func can_unlock(id: String, ctx: Dictionary = {}) -> Dictionary:
	var reason := ""
	if _node(id).is_empty():
		reason = "unknown_node"
	elif int(ctx.get("life",100)) <= 0:
		reason = "dead"
	elif not is_atlas_unlocked():
		reason = "atlas_locked"
	elif is_unlocked(id):
		reason = "already_unlocked"
	elif not is_connected_to_unlocked(id):
		reason = "not_connected"
	elif not condition_met(id, ctx):
		reason = "condition"
	elif emera < 1:
		reason = "no_emera"
	return {"ok":reason.is_empty(),"reason":reason}

func unlock(id: String, ctx: Dictionary = {}) -> Dictionary:
	var check := can_unlock(id,ctx)
	var effects: Array[Dictionary] = []
	var also: Array[String] = []
	var result := {"ok":check.ok,"reason":check.reason,"node":id,"spent":0,"effects":effects,"deferred":false,"also_unlocked":also}
	if not check.ok:
		return result
	emera -= 1
	result.spent = 1
	result.deferred = _node(id).status == "pathway"
	_seal(id,ctx,effects,also)
	changed.emit()
	return result

func _seal(id: String, ctx: Dictionary, effects: Array[Dictionary], also: Array[String]) -> void:
	unlocked[id] = true
	unlock_order.append(id)
	var n := _node(id)
	var effect: Dictionary = n.effect
	if n.status == "implemented":
		match str(effect.get("kind","none")):
			"gold","life":
				effects.append({"kind":effect.kind,"amount":int(effect.amount)})
			"give_item":
				effects.append({"kind":"give_item","item":str(effect.item)})
			"gold_from_interest":
				effects.append({"kind":"gold","amount":floori(float(interest_earned)/int(effect.divisor))})
			"delayed_emera":
				grovyle_stage = int(ctx.get("round",0)) + int(effect.delay_low_life if int(ctx.get("life",100)) <= int(effect.low_life) else effect.delay)
			"emera_per_rerolls":
				grant(floori(float(rerolls)/int(effect.rerolls)))
			"random_encounter":
				var candidates: Array[String] = []
				for other in config.nodes:
					if _node(other).type == "encounter" and not is_unlocked(other):
						candidates.append(other)
				if not candidates.is_empty():
					var rng: RandomNumberGenerator = ctx.get("rng", null)
					if rng == null:
						rng = RandomNumberGenerator.new()
					var chosen := candidates[rng.randi_range(0,candidates.size()-1)]
					also.append(chosen)
					_seal(chosen,ctx,effects,also)
			"reset_atlas":
				_set_unlocked(effect.keep)
	node_unlocked.emit(id)

# test hook: set a graph state without running node effects.
func debug_set_unlocked(ids: Array) -> void:
	_set_unlocked(ids)
	changed.emit()

func _set_unlocked(ids: Array) -> void:
	unlocked.clear()
	unlock_order.clear()
	for id in ids:
		if not _node(id).is_empty() and not unlocked.has(id):
			unlocked[id] = true
			unlock_order.append(id)

func sealed_buffs() -> Array[String]:
	var buffs: Array[String] = []
	for buff in config.get("looplet", {}).get("buff_order", []):
		if is_unlocked(str(config.looplet.buffs[buff].node)):
			buffs.append(buff)
	return buffs

func is_full_set() -> bool:
	var count: int = config.get("looplet", {}).get("buff_order", []).size()
	return count > 0 and sealed_buffs().size() == count

func encounter_count() -> int:
	var count := 0
	for id in unlocked:
		if _node(id).get("type") == "encounter":
			count += 1
	return count

func combat_params() -> Dictionary:
	var params := {}
	var sealed := sealed_buffs()
	if not sealed.is_empty():
		params.sealed = sealed
	var tiers := {}
	for id in unlocked:
		var effect: Dictionary = _node(id).get("effect",{})
		match str(effect.get("kind","none")):
			"start_shield_per_encounter":
				params.start_shield = int(effect.amount) * encounter_count()
			"tier_stats":
				tiers[effect.tier] = {"hp":int(effect.hp),"atk":int(effect.atk),"ap":int(effect.ap)}
			"speed_per_sec":
				params.speed_per_sec = int(effect.amount)
	if not tiers.is_empty():
		params.tier_stats = tiers
	return params

func sealed_count_text() -> String:
	return "Looplet %d/%d" % [sealed_buffs().size(),config.get("looplet",{}).get("buff_order",[]).size()]
