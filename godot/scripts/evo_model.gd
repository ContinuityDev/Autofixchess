extends RefCounted
class_name EvoModel

var config: Dictionary = {}
var mega_stones := 0
var mega_granted := false
var mega_used := 0
var mega_index := 0
var stacks: Dictionary = {}
var history: Array[String] = []

func _init(p_config: Dictionary) -> void:
	config = p_config

static func next_id(board: BoardModel, species: String) -> String:
	var id := species
	var n := 1
	while board.units.has(id):
		id = "%s#%d" % [species, n]
		n += 1
	return id

func transform(board: BoardModel, unit_id: String, form: String) -> Dictionary:
	var u := board.get_unit(unit_id)
	if u == null or not config.forms.has(form):
		return {"ok": false}
	var f: Dictionary = config.forms[form]
	board.remove_unit(unit_id)
	var id := next_id(board, form)
	var rarity := u.rarity if str(f.rarity) == "keep" else str(f.rarity)
	var n := UnitData.new(id, str(f.name), rarity, int(f.stars), u.position_x, u.position_y, u.can_be_placed, u.can_be_benched, u.counts_for_team_size, u.can_be_sold)
	n.items.assign(u.items.duplicate())
	board.add_unit(n)
	stacks.erase(unit_id)
	history.append("%s>%s" % [unit_id, id])
	return {"ok": true, "old": unit_id, "new": id, "form": form, "x": n.position_x, "y": n.position_y, "items": n.items.duplicate()}

func check_items(board: BoardModel) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ids: Array = board.units.keys()
	ids.sort()
	for id in ids:
		var form := EvoData.stone_form(config, board.get_unit(str(id)))
		if not form.is_empty():
			out.append(transform(board, str(id), form))
	return out

func mega_candidates(board: BoardModel, syn_cfg: Dictionary) -> Array[Dictionary]:
	var counts := SynergyModel.compute_counts(board.units.values(), syn_cfg)
	var out: Array[Dictionary] = []
	var ids: Array = board.units.keys()
	ids.sort()
	for id in ids:
		var form := EvoData.mega_form(config, board.get_unit(str(id)), counts, syn_cfg)
		if not form.is_empty():
			out.append({"unit": str(id), "form": form})
	return out

func current_mega(board: BoardModel, syn_cfg: Dictionary) -> Dictionary:
	var cands := mega_candidates(board, syn_cfg)
	if cands.is_empty():
		return {}
	return cands[mega_index % cands.size()]

func cycle_mega(board: BoardModel, syn_cfg: Dictionary) -> void:
	var n := mega_candidates(board, syn_cfg).size()
	mega_index = 0 if n == 0 else (mega_index + 1) % n

func use_mega(board: BoardModel, syn_cfg: Dictionary) -> Dictionary:
	if mega_stones <= 0 or board.phase != BoardModel.PHASE_PICK:
		return {"ok": false}
	var cur := current_mega(board, syn_cfg)
	if cur.is_empty():
		return {"ok": false}
	var r := transform(board, str(cur.unit), str(cur.form))
	mega_stones -= 1
	mega_used += 1
	mega_index = 0
	return r

func after_fight(board: BoardModel, info: Dictionary) -> Dictionary:
	var stacked: Array[String] = []
	var evolved: Array[Dictionary] = []
	if not bool(info.get("completed", false)):
		return {"stacked": stacked, "evolved": evolved}
	var ids: Array = board.units.keys()
	ids.sort()
	for id in ids:
		var u := board.get_unit(str(id))
		if EvoData.species_of(u.id) != str(config.stack.species) or u.position_y <= 0:
			continue
		stacks[u.id] = int(stacks.get(u.id, 0)) + 1
		stacked.append(u.id)
		if int(stacks[u.id]) >= int(config.stack.stacks_required):
			evolved.append(transform(board, u.id, str(config.stack.form)))
	return {"stacked": stacked, "evolved": evolved}

func on_round_advanced(round_number: int) -> bool:
	if mega_granted or round_number < int(config.mega.grant_round):
		return false
	mega_granted = true
	mega_stones += int(config.mega.stones_granted)
	return true

func reconcile(ids: Array) -> void:
	for id in stacks.keys():
		if not ids.has(id):
			stacks.erase(id)

func forget(id: String) -> void:
	stacks.erase(id)

func snapshot() -> String:
	var keys: Array = stacks.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		parts.append("%s:%d" % [k, int(stacks[k])])
	return "stones=%d granted=%s used=%d index=%d stacks=[%s] history=[%s]" % [mega_stones, "true" if mega_granted else "false", mega_used, mega_index, ",".join(parts), ",".join(history)]
