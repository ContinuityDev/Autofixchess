class_name RosterDetailPanel
extends UnitDetailPanel

var roster_config: Dictionary = {}
var evolution_config: Dictionary = {}
var synergy_config: Dictionary = {}

func show_unit(unit: UnitData, anchor_rect: Rect2) -> void:
	if unit == null or not RosterData.has_species(roster_config, RosterData.species_of(unit.id)):
		super.show_unit(unit, anchor_rect)
		return
	unit_source = unit
	entity_source = null
	target_kind = "unit"
	target_id = unit.id
	anchor = anchor_rect
	_unit_snapshot = _snapshot_unit()
	show_view(RosterData.view_of_unit(roster_config, unit, evolution_config, synergy_config))

func show_entity(entity: CombatEntity, anchor_rect: Rect2) -> void:
	if entity == null or not RosterData.has_species(roster_config, entity.species):
		super.show_entity(entity, anchor_rect)
		return
	entity_source = entity
	unit_source = null
	target_kind = "entity"
	target_id = entity.id
	anchor = anchor_rect
	show_view(RosterData.view_of_entity(roster_config, entity, synergy_config))

func refresh() -> void:
	if not is_open():
		super.refresh()
		return
	var wave: bool = false
	if target_kind == "unit" and unit_source != null:
		wave = RosterData.has_species(roster_config, RosterData.species_of(unit_source.id))
	elif target_kind == "entity" and entity_source != null:
		wave = RosterData.has_species(roster_config, entity_source.species)
	if not wave:
		super.refresh()
		return
	if target_kind == "unit":
		var snapshot: Array = _snapshot_unit()
		if snapshot == _unit_snapshot:
			return
		_unit_snapshot = snapshot
	var next: Dictionary = RosterData.view_of_unit(roster_config, unit_source, evolution_config, synergy_config) if target_kind == "unit" else RosterData.view_of_entity(roster_config, entity_source, synergy_config)
	if next.is_empty():
		close()
		return
	view = next
	if _signature() != _structure:
		_rebuild()
		global_position = position_for(anchor, size)
	_update_values()
