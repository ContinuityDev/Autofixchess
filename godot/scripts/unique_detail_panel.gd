class_name UniqueDetailPanel
extends RosterDetailPanel

# Shows unique-pool units with their PAC stats, types and Unique rarity; everything else is unchanged.
var unique_config: Dictionary = {}

func _is_unique_unit() -> bool:
	return target_kind == "unit" and unit_source != null and UniqueData.has_species(unique_config, unit_source.id.split("#")[0])

func _is_unique_entity() -> bool:
	return target_kind == "entity" and entity_source != null and UniqueData.has_species(unique_config, entity_source.species)

func show_unit(unit: UnitData, anchor_rect: Rect2) -> void:
	if unit == null or not UniqueData.has_species(unique_config, unit.id.split("#")[0]):
		super.show_unit(unit, anchor_rect)
		return
	unit_source = unit
	entity_source = null
	target_kind = "unit"
	target_id = unit.id
	anchor = anchor_rect
	_unit_snapshot = _snapshot_unit()
	show_view(UniqueData.view_of_unit(unique_config, unit, evolution_config, synergy_config))

func show_entity(entity: CombatEntity, anchor_rect: Rect2) -> void:
	if entity == null or not UniqueData.has_species(unique_config, entity.species):
		super.show_entity(entity, anchor_rect)
		return
	entity_source = entity
	unit_source = null
	target_kind = "entity"
	target_id = entity.id
	anchor = anchor_rect
	show_view(UniqueData.view_of_entity(unique_config, entity, synergy_config))

func refresh() -> void:
	if not is_open() or not (_is_unique_unit() or _is_unique_entity()):
		super.refresh()
		return
	if target_kind == "unit":
		var snapshot: Array = _snapshot_unit()
		if snapshot == _unit_snapshot:
			return
		_unit_snapshot = snapshot
	var next: Dictionary = UniqueData.view_of_unit(unique_config, unit_source, evolution_config, synergy_config) if target_kind == "unit" else UniqueData.view_of_entity(unique_config, entity_source, synergy_config)
	if next.is_empty():
		close()
		return
	view = next
	if _signature() != _structure:
		_rebuild()
		global_position = position_for(anchor, size)
	_update_values()
