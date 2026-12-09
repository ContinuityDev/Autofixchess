extends Control
class_name CarouselView

signal item_clicked(index: int)
signal closed

const MODE_NONE = "none"
const MODE_ACTIVE = "active"
const MODE_RESULT = "result"

var mode: String = MODE_NONE
var model: CarouselModel
var hovered_index: int = -1
var title_label: Label
var countdown_label: Label
var countdown_fill: Panel
var status_label: Label
var item_buttons: Array[Button] = []
var item_icons: Array[TextureRect] = []
var info_name: Label
var info_stats: Label
var info_recipe: Label
var feed_cells: Array[Panel] = []
var feed_portraits: Array[TextureRect] = []
var feed_icons: Array[TextureRect] = []
var _result_remaining: float = 0.0
var _feed_styles: Dictionary = {}
var _fill_styles: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = CarouselLayout.PANEL.position
	size = CarouselLayout.PANEL.size
	var bg: Panel = HudStyle.panel(self,Rect2(Vector2.ZERO,size))
	bg.add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DEEP))
	title_label = HudStyle.compact_label(bg,CarouselLayout.TITLE,"",30)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	countdown_label = HudStyle.compact_label(bg,CarouselLayout.COUNTDOWN_LABEL,"",28,HudStyle.GOLD)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var bar: Panel = HudStyle.panel(bg,CarouselLayout.COUNTDOWN_BAR,Color.BLACK,0,7)
	countdown_fill = HudStyle.panel(bar,Rect2(3,3,CarouselLayout.COUNTDOWN_BAR.size.x-6,CarouselLayout.COUNTDOWN_BAR.size.y-6),HudStyle.BAR_YELLOW,0,4)
	_fill_styles[false] = HudStyle.style(HudStyle.BAR_YELLOW,Color.BLACK,0,4)
	_fill_styles[true] = HudStyle.style(HudStyle.NEGATIVE,Color.BLACK,0,4)
	status_label = HudStyle.compact_label(bg,CarouselLayout.STATUS,"",22,HudStyle.MUTED)
	var info: Panel = HudStyle.panel(bg,CarouselLayout.INFO,HudStyle.DARK,3,12)
	info_name = HudStyle.compact_label(info,CarouselLayout.INFO_NAME,"",26)
	info_stats = HudStyle.compact_label(info,CarouselLayout.INFO_STATS,"",18,Color.WHITE,21.0)
	info_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_stats.max_lines_visible = 2
	info_recipe = HudStyle.compact_label(info,CarouselLayout.INFO_RECIPE,"",16,HudStyle.MUTED)
	for i in range(CarouselLayout.MAX_ITEMS):
		var b: Button = Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_stylebox_override("normal",HudStyle.box_style(HudStyle.DARK,Color.BLACK,3,12,false))
		b.add_theme_stylebox_override("hover",HudStyle.box_style(HudStyle.ACCENT,Color.BLACK,3,12,false))
		b.add_theme_stylebox_override("pressed",HudStyle.box_style(HudStyle.ACCENT,HudStyle.GOLD,3,12,false))
		b.add_theme_stylebox_override("disabled",HudStyle.box_style(HudStyle.DARK,Color.BLACK,3,12,false))
		HudStyle.place(bg,b,Rect2(Vector2.ZERO,CarouselLayout.ITEM_SIZE))
		item_buttons.append(b)
		item_icons.append(HudStyle.icon(b,Rect2(Vector2.ZERO,CarouselLayout.ITEM_SIZE),""))
		b.mouse_entered.connect(set_hover.bind(i))
		b.mouse_exited.connect(_exit_hover.bind(i))
		b.pressed.connect(_emit_item.bind(i))
		b.hide()
	for border in [Color.BLACK,HudStyle.GOLD,HudStyle.ACCENT]:
		_feed_styles[border] = HudStyle.box_style(HudStyle.DARK,border,3,8,false)
	for k in range(CarouselLayout.FEED_SLOTS):
		var cell: Panel = HudStyle.panel(bg,CarouselLayout.feed_cell(k),HudStyle.DARK,3,8)
		feed_cells.append(cell)
		feed_portraits.append(HudStyle.icon(cell,CarouselLayout.FEED_PORTRAIT,""))
		feed_icons.append(HudStyle.icon(cell,CarouselLayout.FEED_ICON,""))
		cell.hide()
	hide()

func _fit(label: Label, value: String, max_size: int, min_size: int) -> void:
	label.text = value
	label.add_theme_font_size_override("font_size",HudStyle.fit_font_size(HudStyle.font(),value,label.size.x-2,max_size,min_size))

func show_carousel(p_model: CarouselModel) -> void:
	model = p_model
	mode = MODE_ACTIVE
	hovered_index = -1
	_result_remaining = 0.0
	position = CarouselLayout.PANEL.position
	size = CarouselLayout.PANEL.size
	show()
	render()

func render(p_model: CarouselModel = null) -> void:
	if p_model != null:
		model = p_model
	if model == null or mode == MODE_NONE:
		return
	var active: bool = mode == MODE_ACTIVE and model.is_active()
	title_label.text = "Item Carousel · Stage %d" % model.stage
	countdown_label.text = model.countdown_text() if mode == MODE_ACTIVE else "Done"
	var low: bool = active and model.is_low()
	countdown_label.add_theme_color_override("font_color",HudStyle.NEGATIVE if low else HudStyle.GOLD)
	countdown_fill.add_theme_stylebox_override("panel",_fill_styles[low])
	countdown_fill.size.x = (CarouselLayout.COUNTDOWN_BAR.size.x-6)*model.fraction()
	_fit(status_label,model.status_text(),22,14)
	var n: int = model.items.size()
	var player_turn: bool = model.is_player_turn()
	for i in range(item_buttons.size()):
		var b: Button = item_buttons[i]
		b.visible = active and i < n and model.owner_of(i).is_empty()
		if i >= n:
			continue
		b.position = CarouselLayout.item_rect(i,n,model.elapsed).position
		b.size = CarouselLayout.ITEM_SIZE
		var id: String = model.item_id(i)
		var icon: Texture2D = ItemData.icon_texture(id)
		if item_icons[i].texture != icon:
			item_icons[i].texture = icon
			b.tooltip_text = ItemData.name_of(id)+"\n"+ItemData.describe_stats(id)
		b.disabled = not player_turn
		b.modulate = Color(1,1,1,1.0 if player_turn else 0.82)
	for k in range(feed_cells.size()):
		var cell: Panel = feed_cells[k]
		cell.visible = k < model.participants.size()
		if not cell.visible:
			continue
		var entry: Dictionary = model.participants[k]
		var path: String = "res://assets/pokemon/%s.png" % str(entry.species)
		if ResourceLoader.exists(path):
			feed_portraits[k].texture = UnitView._get_cached_texture(path)
		else:
			feed_portraits[k].texture = null
		cell.tooltip_text = str(entry.name)
		var picked: bool = k < model.picks.size()
		feed_icons[k].visible = picked
		if picked:
			var id: String = str(model.picks[k].item)
			feed_icons[k].texture = ItemData.icon_texture(id)
			cell.tooltip_text += ": " + ItemData.name_of(id)
		else:
			feed_icons[k].texture = null
		var border: Color = HudStyle.GOLD if active and k == model.turn else (HudStyle.ACCENT if bool(entry.is_self) else Color.BLACK)
		cell.add_theme_stylebox_override("panel",_feed_styles[border])
	_render_info()

func _render_info() -> void:
	if model == null:
		return
	if mode == MODE_RESULT:
		_fit(info_name,"Carousel complete",26,16)
		var id: String = str(model.last_result.get("player_item",""))
		info_stats.text = "You took nothing" if id.is_empty() else "You took " + ItemData.name_of(id)
		info_recipe.text = ""
	elif hovered_index >= 0 and hovered_index < model.items.size() and model.owner_of(hovered_index).is_empty():
		var texts: Dictionary = PveRewardPanel.card_texts(model.item_id(hovered_index))
		_fit(info_name,str(texts.name),26,16)
		info_stats.text = str(texts.stats)
		_fit(info_recipe,str(texts.recipe),16,12)
	else:
		hovered_index = -1
		_fit(info_name,"Hover an item to inspect it",26,16)
		info_stats.text = "Crafted items" if CarouselData.is_crafted_stage(model.config,model.stage) else "Components"
		info_recipe.text = ""

func set_hover(index: int) -> void:
	hovered_index = index
	_render_info()

func _exit_hover(index: int) -> void:
	if hovered_index == index:
		set_hover(-1)

func _emit_item(index: int) -> void:
	if mode == MODE_ACTIVE and model != null and model.is_active() and index >= 0 and index < model.items.size() and model.owner_of(index).is_empty():
		item_clicked.emit(index)

func show_result(p_model: CarouselModel) -> void:
	model = p_model
	mode = MODE_RESULT
	hovered_index = -1
	_result_remaining = float(model.config.timing.result_seconds)
	position = CarouselLayout.PANEL.position
	size = CarouselLayout.PANEL.size
	show()
	render()

func close() -> void:
	var was_visible: bool = visible
	mode = MODE_NONE
	hovered_index = -1
	_result_remaining = 0.0
	hide()
	if was_visible:
		closed.emit()

func advance(delta: float) -> void:
	if mode != MODE_RESULT or not is_finite(delta) or delta <= 0:
		return
	_result_remaining -= delta
	if _result_remaining <= 0:
		close()

func item_global_rect(index: int) -> Rect2:
	if index < 0 or index >= item_buttons.size():
		return Rect2()
	return Rect2(item_buttons[index].global_position,CarouselLayout.ITEM_SIZE)

func is_result_visible() -> bool:
	return mode == MODE_RESULT and visible

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if mode == MODE_RESULT and event.button_index == MOUSE_BUTTON_LEFT:
			close()
		accept_event()
