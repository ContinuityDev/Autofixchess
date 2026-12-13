extends Panel
class_name AdditionalPicksBadge

var title_label: Label
var chips: Array[Panel] = []
var chip_icons: Array[TextureRect] = []
var _last_unlocked: Array[String] = []
var _last_count: int = -1
var _last_total: int = -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = AdditionalPicksLayout.BADGE.position
	size = AdditionalPicksLayout.BADGE.size
	add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DEEP,Color.BLACK,3,10,false))
	title_label = HudStyle.compact_label(self,AdditionalPicksLayout.BADGE_TITLE,"",14)
	for i in range(AdditionalPicksLayout.BADGE_CHIPS):
		var chip: Panel = HudStyle.panel(self,AdditionalPicksLayout.badge_chip(i),HudStyle.DARK,2,6)
		chip.mouse_filter = Control.MOUSE_FILTER_PASS
		chips.append(chip)
		chip_icons.append(HudStyle.icon(chip,Rect2(Vector2.ZERO,AdditionalPicksLayout.BADGE_CHIP_SIZE),""))
		chip.hide()

func render(model: AdditionalPicksModel) -> void:
	if model == null:
		return
	var count: int = model.history.size()
	var total: int = AdditionalPicksData.stages(model.config).size()
	if count == _last_count and total == _last_total and _last_unlocked == model.unlocked:
		return
	_last_count = count
	_last_total = total
	_last_unlocked = model.unlocked.duplicate()
	title_label.text = "Additional picks %d/%d" % [count,total]
	var names: PackedStringArray = []
	for id in model.unlocked:
		names.append(id.capitalize())
	tooltip_text = "Additional picks: none yet" if names.is_empty() else "Additional picks: "+", ".join(names)
	for i in range(chips.size()):
		var chip: Panel = chips[i]
		chip.visible = i < model.unlocked.size()
		if not chip.visible:
			continue
		var id: String = model.unlocked[i]
		chip.add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DARK,HudStyle.rarity_color(id),2,6,false))
		chip.tooltip_text = "%s · %s" % [id.capitalize(),HudStyle.rarity_tier(id)]
		chip_icons[i].texture = AdditionalPicksPanel.portrait(id)
