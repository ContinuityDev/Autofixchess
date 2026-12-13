extends RefCounted
class_name EggModel

var config: Dictionary = {}
var rng := RandomNumberGenerator.new()
var eggs: Dictionary = {}
var hatch_given: Array[String] = []
var egg_chance := 0.0
var golden_chance := 0.0
var offer := ""
var rerolls_since_ditto := 0
var melmetal_hp: Dictionary = {}
var legendary_done := false

func _init(seed: int, p_config: Dictionary) -> void:
	config = p_config
	rng.seed = seed

func chance(p: float) -> bool:
	if p <= 0.0:
		return false
	return rng.randf() < minf(1.0, p)

func _draw_hatch() -> String:
	var all: Array = config.hatch.species
	var remaining: Array = []
	for s in all:
		if not hatch_given.has(str(s)):
			remaining.append(str(s))
	var pool: Array = remaining if not remaining.is_empty() else all
	var picked := str(pool[rng.randi_range(0, pool.size() - 1)])
	hatch_given.append(picked)
	return picked

static func free_bench(board: BoardModel) -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if board.get_unit_at(x, 0) == null:
			return x
	return -1

static func next_id(board: BoardModel, species: String) -> String:
	var id := species
	var n := 1
	while board.units.has(id):
		id = "%s#%d" % [species, n]
		n += 1
	return id

func adopt(board: BoardModel, id: String) -> bool:
	var u := board.get_unit(id)
	if u == null or eggs.has(id) or not EggData.is_egg(config, EggData.species_of(id)):
		return false
	eggs[id] = {"stacks": 0, "golden": EggData.species_of(id) == "golden_egg", "hatch": _draw_hatch()}
	return true

func create_egg(board: BoardModel, golden: bool) -> String:
	var x := free_bench(board)
	if x < 0:
		return ""
	var species := "golden_egg" if golden else "egg"
	var id := next_id(board, species)
	board.add_unit(EggData.make_unit(config, species, id, x, 0))
	eggs[id] = {"stacks": 0, "golden": golden, "hatch": _draw_hatch()}
	return id

func reconcile(ids: Array) -> void:
	for id in eggs.keys():
		if not ids.has(id):
			eggs.erase(id)
	for id in melmetal_hp.keys():
		if not ids.has(id):
			melmetal_hp.erase(id)

func forget(id: String) -> void:
	eggs.erase(id)
	melmetal_hp.erase(id)

func owns_melmetal(board: BoardModel) -> bool:
	for u in board.units.values():
		if EggData.species_of(u.id) == "melmetal":
			return true
	return false

func rounds_left(id: String, tier: int) -> int:
	return maxi(0, EggData.hatch_time(config, tier) - int(eggs[id].stacks))

func all_rounds_left(tier: int) -> Array[int]:
	var ids: Array = eggs.keys()
	ids.sort()
	var out: Array[int] = []
	for id in ids:
		out.append(rounds_left(str(id), tier))
	return out

# info: {"completed": bool, "lost": bool, "pve": bool}
func after_fight(board: BoardModel, merge: MergeModel, synergy: Dictionary, info: Dictionary) -> Dictionary:
	var report := {"tier": 0, "babies": 0, "found": 0, "golden": false, "eggs": [], "hatched": [], "emera": 0}
	if not bool(info.get("completed", false)):
		return report
	reconcile(board.units.keys())
	var babies := EggData.baby_ids(config, board, synergy)
	var tier := EggData.baby_tier(config, babies.size())
	report.tier = tier
	report.babies = babies.size()
	var found := 0
	var golden := false
	if bool(info.get("lost", false)) and tier >= 1:
		var ep := float(config.eggs.egg_chance)
		var gp := float(config.eggs.golden_egg_chance)
		var stacked_e := egg_chance
		var stacked_g := golden_chance
		for b in babies:
			if tier >= 3 and chance(gp):
				found += 1
				golden = true
			elif chance(ep):
				found += 1
			if tier >= 3 and not golden:
				golden_chance += minf(float(config.eggs.golden_chance_step_cap), gp)
			elif tier == 1 and found == 0:
				egg_chance += minf(float(config.eggs.egg_chance_step_cap), ep)
		if found == 0 and (tier >= 2 or chance(stacked_e)):
			found = 1
		if not golden and tier >= 3 and chance(stacked_g):
			golden = true
	elif not bool(info.get("pve", false)):
		egg_chance = 0.0
		golden_chance = 0.0
	for i in range(found):
		if free_bench(board) < 0:
			continue
		var g := golden and i == 0
		report.eggs.append(create_egg(board, g))
		if tier == 1:
			egg_chance = 0.0
		if tier >= 3 and g:
			golden_chance = 0.0
	report.found = found
	report.golden = golden
	var t := EggData.hatch_time(config, tier)
	var ids: Array = eggs.keys()
	ids.sort()
	for id in ids:
		eggs[id].stacks = int(eggs[id].stacks) + 1
	for id in ids:
		if int(eggs[id].stacks) >= t:
			var h := _hatch(board, merge, str(id))
			report.hatched.append(h)
			if bool(h.golden):
				report.emera = int(report.emera) + int(config.eggs.golden_hatch_emera)
	return report

func _hatch(board: BoardModel, merge: MergeModel, id: String) -> Dictionary:
	var e: Dictionary = eggs[id]
	var u := board.get_unit(id)
	var x := u.position_x
	var y := u.position_y
	board.remove_unit(id)
	eggs.erase(id)
	var species := str(e.hatch)
	var nid := next_id(board, species)
	board.add_unit(EggData.make_unit(config, species, nid, x, y))
	var merged: Array[String] = []
	if merge != null:
		for ev in merge.try_merge(species):
			merged.append(str(ev.unit_id))
	return {"egg": id, "unit": nid, "species": species, "golden": bool(e.golden), "x": x, "y": y, "merged": merged}

func roll_offer(round_number: int, owns: bool, manual: bool, locked: bool) -> void:
	if manual:
		rerolls_since_ditto += 1
	if offer == "melmetal" or locked:
		return
	offer = ""
	if round_number < int(config.ditto.min_round):
		return
	var rate := float(config.ditto.base_rate) + float(config.ditto.rate_per_reroll) * float(rerolls_since_ditto)
	for i in range(int(config.ditto.shop_slots)):
		if rng.randf() < rate:
			offer = "meltan" if owns else "ditto"
			rerolls_since_ditto = 0
			break

func on_round_advanced(round_number: int, owns: bool, locked: bool) -> void:
	roll_offer(round_number, owns, false, locked)
	if round_number == int(config.legendary.round) and not legendary_done:
		offer = str(config.legendary.species)
		legendary_done = true

func buy_offer(board: BoardModel) -> String:
	if offer.is_empty() or board.phase != BoardModel.PHASE_PICK:
		return ""
	var price := int(config.prices.buy.get(offer, 0))
	var x := free_bench(board)
	if board.gold < price or x < 0:
		return ""
	var id := next_id(board, offer)
	board.add_unit(EggData.make_unit(config, offer, id, x, 0))
	board.gold -= price
	offer = ""
	return id

func on_fight_start(board: BoardModel) -> String:
	if offer != str(config.legendary.species):
		return ""
	var id := buy_offer(board)
	offer = ""
	return id

func drop(board: BoardModel, merge: MergeModel, unit_id: String, x: int, y: int) -> Dictionary:
	var r := {"ok": false, "kind": "", "unit": "", "target": "", "returned_items": [], "merged": []}
	var unit := board.get_unit(unit_id)
	if unit == null or not board.is_in_bounds(x, y):
		return r
	var target := board.get_unit_at(x, y)
	if target == null or target == unit:
		return r
	if board.phase == BoardModel.PHASE_FIGHT and y > 0:
		return r
	r.target = target.id
	var species := EggData.species_of(unit_id)
	if species == "ditto":
		if unit.position_y != 0 or not EggData.can_clone(config, target):
			return r
		var clone := EggData.species_of(target.id)
		r.returned_items = unit.items.duplicate()
		board.remove_unit(unit_id)
		var bx := free_bench(board)
		var nid := next_id(board, clone)
		board.add_unit(EggData.make_unit(config, clone, nid, bx, 0))
		r.ok = true
		r.kind = "clone"
		r.unit = nid
		if merge != null:
			for ev in merge.try_merge(clone):
				r.merged.append(str(ev.unit_id))
	elif species == "meltan":
		if EggData.species_of(target.id) != "melmetal":
			return r
		melmetal_hp[target.id] = int(melmetal_hp.get(target.id, 0)) + int(config.meltan.melmetal_max_hp)
		r.returned_items = unit.items.duplicate()
		board.remove_unit(unit_id)
		r.ok = true
		r.kind = "merge"
		r.unit = target.id
	return r

func snapshot() -> String:
	var ids: Array = eggs.keys()
	ids.sort()
	var parts: Array[String] = []
	for id in ids:
		var e: Dictionary = eggs[id]
		parts.append("%s:s%d:%s%s" % [id, int(e.stacks), "G:" if bool(e.golden) else "", str(e.hatch)])
	var mids: Array = melmetal_hp.keys()
	mids.sort()
	var mel: Array[String] = []
	for id in mids:
		mel.append("%s:+%d" % [id, int(melmetal_hp[id])])
	return "eggs=[%s] given=%s chance=%.2f/%.2f offer=%s rerolls=%d melmetal=[%s] legendary=%s" % [
		",".join(parts), ",".join(hatch_given), egg_chance, golden_chance, offer if not offer.is_empty() else "-",
		rerolls_since_ditto, ",".join(mel), "true" if legendary_done else "false"]
