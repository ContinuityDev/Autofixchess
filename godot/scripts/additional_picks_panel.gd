extends Control
class_name AdditionalPicksPanel

signal card_clicked(index: int)
signal closed
const MODE_NONE = "none"
const MODE_OFFERS = "offers"
const MODE_RESULT = "result"

var mode: String = MODE_NONE
var title_label: Label
var subtitle_label: Label
var card_buttons: Array[Button] = []
var card_portraits: Array[TextureRect] = []
var card_names: Array[Label] = []
var card_coins: Array[TextureRect] = []
var card_costs: Array[Label] = []
var card_types: Array[Array] = []
var card_tiers: Array[Label] = []
var card_stats: Array[Label] = []
var card_abilities: Array[Label] = []
var card_item_icons: Array[TextureRect] = []
var card_item_names: Array[Label] = []
var result_portrait: TextureRect
var result_title: Label
var result_detail: Label
var hovered_index: int = -1
var _model: AdditionalPicksModel
var _stats: Dictionary = {}
var _synergy_config: Dictionary = {}
var _offers_background: Panel
var _result_background: Panel
var _result_remaining: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = AdditionalPicksLayout.PANEL.position
	size = AdditionalPicksLayout.PANEL.size
	_offers_background = HudStyle.panel(self,Rect2(Vector2.ZERO,AdditionalPicksLayout.PANEL.size))
	_offers_background.add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DEEP))
	title_label = HudStyle.compact_label(_offers_background,AdditionalPicksLayout.TITLE,"",28)
	subtitle_label = HudStyle.compact_label(_offers_background,AdditionalPicksLayout.SUBTITLE,"",18,HudStyle.MUTED)
	for i in range(AdditionalPicksLayout.CARD_COUNT):
		var b: Button = HudStyle.card_button(_offers_background,AdditionalPicksLayout.card(i))
		b.focus_mode = Control.FOCUS_NONE
		card_buttons.append(b)
		b.pressed.connect(_emit_card.bind(i))
		b.mouse_entered.connect(set_hover.bind(i))
		b.mouse_exited.connect(_exit_hover.bind(i))
		card_portraits.append(HudStyle.icon(b,AdditionalPicksLayout.CARD_PORTRAIT,""))
		card_names.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_NAME,"",22))
		card_coins.append(HudStyle.icon(b,AdditionalPicksLayout.CARD_COIN,"res://assets/hud/money.png"))
		card_costs.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_COST,"",22))
		var types: Array[TextureRect] = []
		for j in range(3):
			types.append(HudStyle.icon(b,AdditionalPicksLayout.type_icon(j),""))
		card_types.append(types)
		card_tiers.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_TIER,"",16))
		card_stats.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_STATS,"",16))
		card_abilities.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_ABILITY,"",16))
		card_item_icons.append(HudStyle.icon(b,AdditionalPicksLayout.CARD_ITEM_ICON,""))
		card_item_names.append(HudStyle.compact_label(b,AdditionalPicksLayout.CARD_ITEM_NAME,"",16))
		for label in [card_names[i],card_costs[i],card_tiers[i],card_stats[i],card_abilities[i],card_item_names[i]]:
			label.add_theme_color_override("font_outline_color",HudStyle.DEEP)
			label.add_theme_constant_override("outline_size",2)
	_result_background = HudStyle.panel(self,Rect2(Vector2.ZERO,AdditionalPicksLayout.TOAST.size))
	_result_background.add_theme_stylebox_override("panel",HudStyle.box_style(HudStyle.DEEP))
	result_portrait = HudStyle.icon(_result_background,AdditionalPicksLayout.TOAST_PORTRAIT,"")
	result_title = HudStyle.compact_label(_result_background,AdditionalPicksLayout.TOAST_TITLE,"",28)
	result_detail = HudStyle.compact_label(_result_background,AdditionalPicksLayout.TOAST_DETAIL,"",18,Color.WHITE,20.0)
	result_detail.autowrap_mode = TextServer.AUTOWRAP_OFF
	_offers_background.hide()
	_result_background.hide()
	hide()

static func portrait(species: String) -> Texture2D:
	var path: String = EvolutionData.portrait_path(species,1)
	var tex: Texture2D = UnitView._get_cached_texture(path)
	return tex if tex != null else UnitView._get_cached_texture(EvolutionData.sprite_path(species,1))

static func card_texts(offer: Dictionary, stats: Dictionary, synergy_config: Dictionary) -> Dictionary:
	var species: String = str(offer.get("species",""))
	var data: Dictionary = stats.get(species,{})
	var ability_data: Dictionary = data.get("ability",{})
	var ability: String = str(ability_data.get("name","")).capitalize()
	if not ability.is_empty() and int(ability_data.get("power",0)) > 0:
		ability += " · %d" % int(ability_data.power)
	var types: Array[String] = []
	types.assign(synergy_config.get("species_types",{}).get(species,[]).slice(0,3))
	var stat_text: String = ""
	if not data.is_empty():
		stat_text = "HP %d  ATK %d  DEF %d  RNG %d" % [int(data.get("hp",0)),int(data.get("atk",0)),int(data.get("defense",0)),int(data.get("range",0))]
	var tier: String = "%s · %d copies" % [str(offer.tier),int(offer.copies)] if offer.has("tier") and offer.has("copies") else ""
	var item: String = str(offer.get("item",""))
	return {"name":species.capitalize(),"cost":str(offer.get("cost","")),"tier":tier,"stats":stat_text,"ability":ability,"item":"+ "+ItemData.name_of(item) if not item.is_empty() else "","types":types}

static func result_texts(summary: Dictionary) -> Dictionary:
	var display_name: String = str(summary.get("species","")).capitalize()
	var parts: PackedStringArray = ["+%d copies in the pool" % int(summary.get("copies",0))]
	if not str(summary.get("granted_unit","")).is_empty():
		parts.append("free %s on your bench" % display_name)
	elif bool(summary.get("pending",false)):
		parts.append("free %s waits for a bench slot" % display_name)
	var id: String = str(summary.get("item",""))
	if not id.is_empty():
		parts.append("+ "+ItemData.name_of(id))
	var names: PackedStringArray = []
	for bonus in summary.get("bonus",[]):
		names.append(str(bonus.get("species","")).capitalize())
	if not names.is_empty():
		parts.append("Also joined: "+", ".join(names))
	return {"title":"%s joined the shop" % display_name,"detail":" · ".join(parts)}

func _fit(label: Label, value: String, maximum: int, minimum: int) -> void:
	label.text = value
	label.add_theme_font_size_override("font_size",HudStyle.fit_font_size(HudStyle.font(),value,label.size.x-2,maximum,minimum))

func show_offers(model: AdditionalPicksModel, stats: Dictionary, synergy_config: Dictionary) -> void:
	_model = model
	_stats = stats
	_synergy_config = synergy_config
	mode = MODE_OFFERS
	position = AdditionalPicksLayout.PANEL.position
	size = AdditionalPicksLayout.PANEL.size
	_result_remaining = 0.0
	hovered_index = -1
	_result_background.hide()
	_offers_background.show()
	show()
	render()

func render(model: AdditionalPicksModel = null) -> void:
	if model != null:
		_model = model
	if _model == null or mode != MODE_OFFERS:
		return
	_fit(title_label,"Additional Picks · Stage %d" % _model.stage,28,16)
	_fit(subtitle_label,"Choose 1 of %d · it joins the shop pool + a free copy (random pick when the fight starts)" % _model.offers.size(),18,12)
	for i in range(card_buttons.size()):
		var b: Button = card_buttons[i]
		b.visible = i < _model.offers.size()
		if not b.visible:
			continue
		var entry: Dictionary = _model.offers[i]
		var species: String = str(entry.species)
		var texts: Dictionary = card_texts(entry,_stats,_synergy_config)
		var rarity: Color = HudStyle.rarity_color(species)
		b.add_theme_stylebox_override("normal",HudStyle.box_style(rarity,rarity,4,12))
		b.add_theme_stylebox_override("hover",HudStyle.box_style(HudStyle.ACCENT,rarity,4,12))
		b.add_theme_stylebox_override("pressed",HudStyle.box_style(HudStyle.ACCENT.darkened(0.2),rarity,4,12))
		card_portraits[i].texture = portrait(species)
		_fit(card_names[i],str(texts.name),22,12)
		card_costs[i].text = str(texts.cost)
		_fit(card_tiers[i],str(texts.tier),16,12)
		_fit(card_stats[i],str(texts.stats),16,12)
		_fit(card_abilities[i],str(texts.ability),16,12)
		card_item_icons[i].texture = ItemData.icon_texture(str(entry.item))
		_fit(card_item_names[i],str(texts.item),16,12)
		var types: Array[String] = []
		types.assign(texts.types)
		for j in range(3):
			var icon: TextureRect = card_types[i][j]
			icon.visible = j < types.size()
			icon.texture = UnitView._get_cached_texture("res://assets/types/%s.png" % types[j]) if icon.visible else null
		b.tooltip_text = "%s · %s · %d gold\n%s" % [texts.name,entry.tier,int(entry.cost),", ".join(types)]
	set_hover(hovered_index)

func set_hover(index: int) -> void:
	hovered_index = index if mode == MODE_OFFERS and index >= 0 and index < card_buttons.size() and card_buttons[index].visible else -1
	for i in range(card_buttons.size()):
		card_buttons[i].modulate = Color(1.12,1.12,1.12,1) if i == hovered_index else Color.WHITE

func _exit_hover(index: int) -> void:
	if hovered_index == index:
		set_hover(-1)

func _emit_card(index: int) -> void:
	if mode == MODE_OFFERS and _model != null and _model.is_open() and index >= 0 and index < _model.offers.size():
		card_clicked.emit(index)

func show_result(summary: Dictionary) -> void:
	mode = MODE_RESULT
	hovered_index = -1
	position = AdditionalPicksLayout.TOAST.position
	size = AdditionalPicksLayout.TOAST.size
	_result_remaining = AdditionalPicksLayout.RESULT_SECONDS
	if _model != null:
		_result_remaining = float(_model.config.timing.result_seconds)
	var texts: Dictionary = result_texts(summary)
	result_portrait.texture = portrait(str(summary.get("species","")))
	_fit(result_title,str(texts.title),28,16)
	_fit(result_detail,str(texts.detail),18,12)
	_offers_background.hide()
	_result_background.show()
	show()

func advance(delta: float) -> void:
	if mode != MODE_RESULT or not is_finite(delta) or delta <= 0:
		return
	_result_remaining -= delta
	if _result_remaining <= 0:
		close()

func close() -> void:
	var was_visible: bool = visible
	mode = MODE_NONE
	hovered_index = -1
	_result_remaining = 0.0
	hide()
	if _offers_background != null:
		_offers_background.hide()
		_result_background.hide()
	if was_visible:
		closed.emit()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if mode == MODE_RESULT and event.button_index == MOUSE_BUTTON_LEFT:
			close()
		accept_event()
