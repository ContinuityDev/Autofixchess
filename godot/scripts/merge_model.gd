extends RefCounted
class_name MergeModel

signal merged(event: Dictionary)

var board: BoardModel
var config: Dictionary

func _init(p_board: BoardModel, p_config: Dictionary) -> void:
	board = p_board
	# Merging depends only on the rules block, not on optional art metadata.
	config = p_config if EvolutionData.validate_merge_config(p_config) else {}

func _mergeable(species: String) -> bool:
	return not config.is_empty() and not species.is_empty() and species not in config.no_merge

func _copies(species: String, stars: int) -> Array[UnitData]:
	var result: Array[UnitData] = []
	for unit in board.units.values():
		if unit.id.split("#")[0] == species and unit.stars == stars:
			result.append(unit)
	return result

func would_merge_on_buy(species: String) -> bool:
	return _mergeable(species) and _copies(species, 1).size() == int(config.copies_required) - 1

func _next_id(species: String) -> String:
	var id := species
	var suffix := 1
	while board.units.has(id):
		id = "%s#%d" % [species, suffix]
		suffix += 1
	return id

func _free_bench() -> int:
	for x in range(BoardModel.BOARD_WIDTH):
		if board.get_unit_at(x, 0) == null:
			return x
	return -1

func try_merge(species: String, virtual_copies := 0) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not _mergeable(species) or board.phase != BoardModel.PHASE_PICK:
		return events
	var required := int(config.copies_required)
	var maximum := int(config.max_stars)
	var remaining_virtual := maxi(0, virtual_copies)
	while true:
		var changed := false
		for stars in range(1, maximum):
			var copies := _copies(species, stars)
			var virtual_used := mini(remaining_virtual, required) if stars == 1 else 0
			var real_required := required - virtual_used
			if copies.size() < real_required:
				continue
			var consumed: Array[String] = []
			var collected: Array[String] = []
			var oldest: UnitData = null
			var best: UnitData = null
			var x := -1
			var y := 0
			for i in range(real_required):
				var copy: UnitData = copies[i]
				if oldest == null:
					oldest = copy
				if best == null or copy.position_y > best.position_y:
					best = copy
				consumed.append(copy.id)
				collected.append_array(copy.items)
			if best != null:
				x = best.position_x
				y = best.position_y
			else:
				x = _free_bench()
				if x < 0:
					continue
			for id in consumed:
				board.remove_unit(id)
			remaining_virtual -= virtual_used
			var next_stars := stars + 1
			var names: Array = config.names.get(species, [])
			var label := str(names[next_stars - 1]) if names.size() >= next_stars else species.capitalize()
			var upgraded := UnitData.new(_next_id(species), label, oldest.rarity if oldest != null else "Common",
				next_stars, x, y, oldest.can_be_placed if oldest != null else true,
				oldest.can_be_benched if oldest != null else true,
				oldest.counts_for_team_size if oldest != null else true,
				oldest.can_be_sold if oldest != null else true)
			var returned_items: Array[String] = []
			if not collected.is_empty():
				var capacity := int(ItemData.load_config().get("max_items_per_unit", 3))
				for item in collected:
					if not ItemData.has_item(item):
						continue
					if upgraded.items.has(item) or upgraded.items.size() >= capacity:
						returned_items.append(item)
					else:
						upgraded.items.append(item)
			# The selected cell is either just freed or was an empty bench cell.
			board.add_unit(upgraded)
			# Virtual copies have no IDs; consumed records only real removed units.
			var event := {"unit_id": upgraded.id, "species": species, "stars": next_stars,
				"x": x, "y": y, "consumed": consumed, "returned_items": returned_items}
			events.append(event)
			merged.emit(event)
			changed = true
			break
		if not changed:
			break
	return events
