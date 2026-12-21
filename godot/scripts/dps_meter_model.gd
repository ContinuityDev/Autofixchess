extends RefCounted
class_name DpsMeterModel

var config: Dictionary = {}
var evo_config: Dictionary = {}
var entries: Dictionary = {}
var entity_order: Array[String] = []
var log_entries: Array[Dictionary] = []
var total_log_count: int = 0
var elapsed_ms: int = 0
var fight_active: bool = false
var opponent_name: String = "Opponent"
var result: String = ""

# A cursor for each append-only event stream. No mutation of the combat model.
var _combat_cursor: int = 0
var _s2_cursor: int = 0
var _s3_cursor: int = 0
var _s4_cursor: int = 0
var _item_cursor: int = 0
var _last_action: Dictionary = {}
var _tidal_times: Dictionary = {}
var _last_shield: Dictionary = {}
var _ability_names: Dictionary = {}

func _init(p_config: Dictionary = {}) -> void:
	config = DpsMeterData.load_config() if p_config.is_empty() else p_config

func clear() -> void:
	evo_config = {}
	entries.clear()
	entity_order.clear()
	log_entries.clear()
	total_log_count = 0
	elapsed_ms = 0
	fight_active = false
	opponent_name = "Opponent"
	result = ""
	_combat_cursor = 0
	_s2_cursor = 0
	_s3_cursor = 0
	_s4_cursor = 0
	_item_cursor = 0
	_last_action.clear()
	_tidal_times.clear()
	_last_shield.clear()
	_ability_names.clear()

func begin(combat: CombatModel, p_evo_config: Dictionary = {}, p_opponent_name: String = "Opponent") -> void:
	clear()
	evo_config = p_evo_config
	opponent_name = p_opponent_name if not p_opponent_name.is_empty() else "Opponent"
	if combat != null:
		sync(combat)

func _register(e: CombatEntity) -> void:
	if entries.has(e.id):
		return
	var portrait: String = DpsMeterData.portrait_path_for(e.species, e.stars, evo_config)
	entries[e.id] = {
		"id": e.id, "species": e.species, "stars": e.stars, "team": e.team,
		"display_name": DpsMeterData.display_name_for(e.species, e.stars, evo_config),
		"portrait_path": portrait,
		"physical": 0, "special": 0, "true_damage": 0, "damage_total": 0,
		"heal": 0, "shield": 0, "heal_shield_total": 0, "shield_absorbed": 0,
		"damage_taken": 0, "kills": 0
	}
	entity_order.append(e.id)
	_last_shield[e.id] = 0
	_ability_names[e.id] = str(e.ability.get("name", "Ability"))

func _name(id: String) -> String:
	if entries.has(id):
		return str(entries[id].display_name)
	return "Environment" if id.is_empty() else id.capitalize()

func _add(id: String, key: String, amount: int) -> void:
	if entries.has(id):
		var entry: Dictionary = entries[id]
		entry[key] = int(entry.get(key, 0)) + amount

func _log(kind: String, t: int, source: String, target: String, amount: int, message: String, detail: String = "") -> void:
	total_log_count += 1
	var stamp: String = DpsMeterData.format_time_ms(t)
	log_entries.append({"kind": kind, "t": t, "src": source, "dst": target, "amount": amount,
		"detail": detail, "message": message, "text": "[%s] %s" % [stamp, message], "seq": total_log_count})
	var capacity: int = maxi(1, int(config.get("max_log_entries", 200)))
	while log_entries.size() > capacity:
		log_entries.pop_front()

func _synergy_event(ev: Dictionary) -> void:
	var t: int = int(ev.get("t", 0))
	var kind: String = str(ev.get("type", "synergy"))
	var source: String = str(ev.get("src", ""))
	var target: String = str(ev.get("dst", ""))
	var amount: int = int(ev.get("amount", 0))
	if kind == "tidal_wave":
		_tidal_times[t] = true
	var action: String = kind.replace("_", " ").capitalize()
	var message: String = action
	if not source.is_empty():
		message = "%s: %s" % [_name(source), action]
		if source != target and not target.is_empty():
			message += " → " + _name(target)
	elif ev.has("team"):
		message = "%s: %s" % ["Your Team" if int(ev.team) == 0 else opponent_name, action]
	if amount > 0:
		message += " (%d)" % amount
	_log("synergy", t, source, target, amount, message, kind)

func _consume_combat(ev: Dictionary) -> void:
	var kind: String = str(ev.get("type", ""))
	var t: int = int(ev.get("t", 0))
	var source: String = str(ev.get("src", ""))
	var target: String = str(ev.get("dst", ""))
	var amount: int = int(ev.get("amount", 0))
	match kind:
		"attack":
			_last_action[source] = {"t": t, "kind": "attack"}
		"cast":
			_last_action[source] = {"t": t, "kind": "cast"}
			_log("cast", t, source, target, amount, "%s casts %s" % [_name(source), str(_ability_names.get(source, "Ability"))])
		"damage":
			if amount <= 0:
				return
			var last: Dictionary = _last_action.get(source, {})
			var category: String = "true_damage"
			if int(last.get("t", -1)) == t and str(last.get("kind", "")) == "attack":
				category = "physical"
			elif (int(last.get("t", -1)) == t and str(last.get("kind", "")) == "cast") or _tidal_times.has(t):
				category = "special"
			_add(source, category, amount)
			_add(source, "damage_total", amount)
			_add(target, "damage_taken", amount)
			_log("damage", t, source, target, amount, "%s → %s: %d %s" % [
				_name(source), _name(target), amount, category.replace("_", " ")], category)
		"heal":
			if amount <= 0:
				return
			_add(source, "heal", amount)
			_add(source, "heal_shield_total", amount)
			_log("heal", t, source, target, amount, "%s heals %s for %d" % [_name(source), _name(target), amount])
		"death":
			if not source.is_empty() and source != target:
				_add(source, "kills", 1)
			_log("death", t, source, target, amount, "%s is knocked out" % _name(target) if source == target or source.is_empty() else "%s KOs %s" % [_name(source), _name(target)])

func _consume_item(ev: Dictionary) -> void:
	var source: String = str(ev.get("src", ""))
	var target: String = str(ev.get("dst", ""))
	var item: String = str(ev.get("item", "Item"))
	var op: String = str(ev.get("op", ""))
	var amount: int = int(ev.get("amount", 0))
	var message: String = "%s: %s (%s)" % [_name(source), item.replace("_", " ").capitalize(), op.replace("_", " ")]
	if not target.is_empty() and source != target:
		message += " → " + _name(target)
	if amount > 0:
		message += " +%d" % amount
	_log("item", int(ev.get("t", 0)), source, target, amount, message, op)

func sync(combat: CombatModel) -> void:
	if combat == null:
		return
	elapsed_ms = combat.time_ms
	fight_active = not combat.finished
	result = combat.result
	# Register every entity (including fight-start or later clones) before
	# consuming events that refer to it.
	for e in combat.entities:
		_register(e)
	if combat is SynergyEffectsCombatModel:
		var s2: SynergyEffectsCombatModel = combat as SynergyEffectsCombatModel
		while _s2_cursor < s2.s2_events.size():
			_synergy_event(s2.s2_events[_s2_cursor])
			_s2_cursor += 1
	if combat is SynergyS3CombatModel:
		var s3: SynergyS3CombatModel = combat as SynergyS3CombatModel
		while _s3_cursor < s3.s3_events.size():
			_synergy_event(s3.s3_events[_s3_cursor])
			_s3_cursor += 1
	if combat is SynergyS4CombatModel:
		var s4: SynergyS4CombatModel = combat as SynergyS4CombatModel
		while _s4_cursor < s4.s4_events.size():
			_synergy_event(s4.s4_events[_s4_cursor])
			_s4_cursor += 1
	while _combat_cursor < combat.events.size():
		_consume_combat(combat.events[_combat_cursor])
		_combat_cursor += 1
	if combat is ItemCombatModel:
		var item_combat: ItemCombatModel = combat as ItemCombatModel
		while _item_cursor < item_combat.item_events.size():
			_consume_item(item_combat.item_events[_item_cursor])
			_item_cursor += 1
	for e in combat.entities:
		var before: int = int(_last_shield.get(e.id, 0))
		var current: int = maxi(0, e.shield)
		var delta: int = current - before
		if delta > 0:
			_add(e.id, "shield", delta)
			_add(e.id, "heal_shield_total", delta)
			_log("shield", elapsed_ms, e.id, e.id, delta, "%s gains %d shield" % [_name(e.id), delta])
		elif delta < 0:
			_add(e.id, "shield_absorbed", -delta)
		_last_shield[e.id] = current

func _total_key(tab: int) -> String:
	return "heal_shield_total" if tab == DpsMeterData.TAB_HEAL else "damage_total"

func sorted_rows(team: int, tab: int, limit: int = 0) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var key: String = _total_key(tab)
	for id in entity_order:
		var entry: Dictionary = entries[id]
		if int(entry.team) == team:
			rows.append(entry.duplicate(true))
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var av: int = int(a.get(key, 0))
		var bv: int = int(b.get(key, 0))
		return str(a.id) < str(b.id) if av == bv else av > bv
	)
	if limit > 0 and rows.size() > limit:
		rows.resize(limit)
	return rows

func team_total(team: int, tab: int) -> int:
	var total: int = 0
	var key: String = _total_key(tab)
	for entry in entries.values():
		if int(entry.team) == team:
			total += int(entry.get(key, 0))
	return total

func team_max(team: int, tab: int) -> int:
	var best: int = 0
	var key: String = _total_key(tab)
	for entry in entries.values():
		if int(entry.team) == team:
			best = maxi(best, int(entry.get(key, 0)))
	return best

func snapshot() -> Dictionary:
	return {
		"elapsed_ms": elapsed_ms, "fight_active": fight_active, "opponent_name": opponent_name,
		"result": result, "ally_damage": team_total(0, DpsMeterData.TAB_DAMAGE),
		"enemy_damage": team_total(1, DpsMeterData.TAB_DAMAGE),
		"ally_heal_shield": team_total(0, DpsMeterData.TAB_HEAL),
		"enemy_heal_shield": team_total(1, DpsMeterData.TAB_HEAL),
		"unit_count": entries.size(), "log_count": log_entries.size(), "total_log_count": total_log_count
	}
