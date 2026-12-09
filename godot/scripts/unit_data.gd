extends RefCounted
class_name UnitData

var id: String
var unit_name: String
var rarity: String
var stars: int
var can_be_placed: bool
var can_be_benched: bool
var counts_for_team_size: bool
var can_be_sold: bool
var position_x: int
var position_y: int
var items: Array[String] = []

const RARITY_COSTS := {
	"Common": 1,
	"Uncommon": 2,
	"Rare": 3,
	"Epic": 4,
	"Ultra": 5,
}

func _init(
	p_id: String = "",
	p_name: String = "Unit",
	p_rarity: String = "Common",
	p_stars: int = 1,
	p_position_x: int = 0,
	p_position_y: int = 0,
	p_can_be_placed: bool = true,
	p_can_be_benched: bool = true,
	p_counts_for_team_size: bool = true,
	p_can_be_sold: bool = true
) -> void:
	id = p_id
	unit_name = p_name
	rarity = p_rarity
	stars = clampi(p_stars, 1, 3)
	position_x = p_position_x
	position_y = p_position_y
	can_be_placed = p_can_be_placed
	can_be_benched = p_can_be_benched
	counts_for_team_size = p_counts_for_team_size
	can_be_sold = p_can_be_sold

func sell_price() -> int:
	var cost: int = int(RARITY_COSTS.get(rarity, 1))
	if stars <= 1:
		return cost
	return int(ceil(float(cost) * pow(3.0, float(stars - 1)) * 0.75))


func has_item(id: String) -> bool:
	return items.has(id)

func item_count() -> int:
	return items.size()
