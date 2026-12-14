extends RefCounted
class_name InventoryModel

signal changed
signal item_lost(item_id: String)

var items: Array[String] = []
var capacity: int
var selected_index := -1

func _init() -> void:
	capacity = int(ItemData.load_config().get("inventory_slots", 10))

func add(item_id: String) -> bool:
	if is_full() or not ItemData.has_item(item_id):
		return false
	items.append(item_id)
	changed.emit()
	return true

func give_back(item_id: String) -> void:
	if ItemData.has_item(item_id):
		items.append(item_id)
		changed.emit()

func give_back_all(ids: Array) -> void:
	var added := false
	for id in ids:
		if ItemData.has_item(str(id)):
			items.append(str(id))
			added = true
	if added:
		changed.emit()

func remove_at(index: int) -> String:
	if index < 0 or index >= items.size():
		return ""
	var id := items[index]
	items.remove_at(index)
	if selected_index == index:
		selected_index = -1
	elif selected_index > index:
		selected_index -= 1
	changed.emit()
	return id

func remove_item(id: String) -> bool:
	return not remove_at(items.find(id)).is_empty()

func count_of(id: String) -> int:
	return items.count(id)

func is_full() -> bool:
	return items.size() >= capacity

func overflow() -> int:
	return maxi(0, items.size() - capacity)

func select(index: int) -> bool:
	if index < 0 or index >= items.size():
		return false
	selected_index = -1 if selected_index == index else index
	changed.emit()
	return true

func clear_selection() -> void:
	if selected_index != -1:
		selected_index = -1
		changed.emit()

func selected_item() -> String:
	return items[selected_index] if selected_index >= 0 and selected_index < items.size() else ""

func equip(unit: UnitData, index: int) -> Dictionary:
	var result := {"ok": false, "reason": "no_item", "item": "", "combined": "", "popped": ""}
	if unit == null or index < 0 or index >= items.size():
		return result
	var id := items[index]
	result.item = id
	if not ItemData.has_item(id):
		return result
	var held_index := -1
	if ItemData.is_component(id):
		for i in range(unit.items.size()):
			if ItemData.is_component(unit.items[i]):
				held_index = i
				break
	if held_index >= 0:
		var crafted := ItemData.combine(id, unit.items[held_index])
		if crafted.is_empty():
			result.reason = "no_recipe"
			return result
		result.combined = crafted
		if unit.items.has(crafted):
			unit.items.remove_at(held_index)
			result.popped = crafted
		else:
			unit.items[held_index] = crafted
	else:
		if unit.items.has(id):
			result.reason = "already_held"
			return result
		if unit.items.size() >= int(ItemData.load_config().get("max_items_per_unit", 3)):
			result.reason = "full"
			return result
		unit.items.append(id)
	remove_at(index)
	if not str(result.popped).is_empty():
		give_back(str(result.popped))
	result.ok = true
	result.reason = ""
	return result

# Drag-and-drop crafting: two components in the inventory become the combined item before it is placed.
# Anything else (a crafted item, a pair without a recipe, the same slot, a bad index) changes nothing.
func craft(index_a: int, index_b: int) -> Dictionary:
	var result := {"ok": false, "reason": "no_item", "item": ""}
	if index_a == index_b or index_a < 0 or index_b < 0 or index_a >= items.size() or index_b >= items.size():
		return result
	var a := items[index_a]
	var b := items[index_b]
	if not ItemData.is_component(a) or not ItemData.is_component(b):
		result.reason = "not_components"
		return result
	var crafted := ItemData.combine(a, b)
	if crafted.is_empty():
		result.reason = "no_recipe"
		return result
	var low := mini(index_a, index_b)
	var high := maxi(index_a, index_b)
	items.remove_at(high)
	items[low] = crafted
	selected_index = -1
	result.ok = true
	result.reason = ""
	result.item = crafted
	changed.emit()
	return result

func unequip(unit: UnitData, item_id: String) -> bool:
	if unit == null or not unit.items.has(item_id):
		return false
	unit.items.erase(item_id)
	give_back(item_id)
	return true
