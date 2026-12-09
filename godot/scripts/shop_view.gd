extends Control
class_name ShopView

var model: ShopModel
var economy: EconomyModel
var synergy_config: Dictionary = {}
var refresh_button: Button
var lock_button: Button
var xp_button: Button
var cards: Array[Button] = []
var sprites: Array[TextureRect] = []
var captions: Array[Label] = []
var _shown: Array[String] = []
var _styles: Dictionary = {}
var _hovered: Dictionary = {}
var card_coins: Array[TextureRect] = []
var card_types: Array = []
var merge_badges: Array[Label] = []
var merge_borders: Array[Panel] = []
var odds_strip: Panel
var odds_cells: Array[Panel] = []
var odds_labels: Array[Label] = []
var pool_buttons: Array[Button] = []
var level_label: Label
var xp_bar: ProgressBar
var xp_caption: Label
var lock_icon: TextureRect
var _last_lock := -1
var _last_level := -1
const CARD_SIZE := Vector2(143, 115)
const CARD_PITCH := 151
const ART_SIZE := 109
const ART_ORIGIN := Vector2(2, 2)

func _local(rect: Rect2) -> Rect2:
	return HudLayout.relative(rect, HudLayout.SHOP)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = HudLayout.SHOP.position
	size = HudLayout.SHOP.size
	HudStyle.panel(self, Rect2(Vector2.ZERO, size))
	if synergy_config.is_empty():
		synergy_config = SynergyModel.load_config()
	_build_odds()

	lock_button = HudStyle.button(self, _local(HudLayout.LOCK), "", Color("#92cc41"))
	lock_icon = HudStyle.icon(lock_button, Rect2(8, 8, 44, 50), "res://assets/hud/lock-open.png")
	lock_button.pressed.connect(func():
		model.toggle_lock()
		refresh()
	)
	refresh_button = HudStyle.button(self, _local(HudLayout.REFRESH), "Refresh %d" % int(model.config.refresh_cost), Color("#109fff"), 23)
	HudStyle.icon(refresh_button, Rect2(8, 20, 24, 26), "res://assets/hud/refresh.png")
	HudStyle.icon(refresh_button, Rect2(157, 19, 27, 27), "res://assets/hud/money.png")
	refresh_button.pressed.connect(func():
		model.refresh()
		refresh()
	)
	xp_button = HudStyle.button(self, _local(HudLayout.BUY_XP), "Buy XP %d" % int(model.config.xp.buy_cost), Color("#f7d51d"), 22, Color.BLACK)
	xp_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	HudStyle.icon(xp_button, Rect2(116, 13, 26, 26), "res://assets/hud/money.png")
	xp_button.pressed.connect(func():
		economy.buy_xp()
		refresh()
	)
	var pool_top := HudStyle.button(self, _local(HudLayout.POOL_TOP), "")
	HudStyle.icon(pool_top, Rect2(12, 12, 46, 46), "res://assets/hud/pokeball.png")
	pool_top.tooltip_text = "Unit pool (display only)"
	pool_buttons.append(pool_top)
	var pool_bottom := HudStyle.button(self, _local(HudLayout.POOL_BOTTOM), "")
	HudStyle.icon(pool_bottom, Rect2(12, 12, 46, 46), "res://assets/hud/cross.png")
	pool_bottom.tooltip_text = "Reserved control"
	pool_buttons.append(pool_bottom)
	for i in range(model.slots.size()):
		_build_card(i)
	level_label = HudStyle.label(self, _local(HudLayout.LEVEL), "Lvl 2", 25)
	xp_bar = ProgressBar.new()
	xp_bar.show_percentage = false
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.add_theme_stylebox_override("background", HudStyle.style(HudStyle.DARK, Color.BLACK, 3, 15))
	xp_bar.add_theme_stylebox_override("fill", HudStyle.style(Color("#1195ec"), Color.TRANSPARENT, 0, 15))
	HudStyle.place(self, xp_bar, _local(HudLayout.XP))
	xp_caption = HudStyle.label(xp_bar, Rect2(Vector2.ZERO, HudLayout.XP.size), "0/2", 25)
	refresh()

func _build_odds() -> void:
	odds_strip = HudStyle.panel(self, _local(HudLayout.ODDS), HudStyle.DARK, 3, 8)
	odds_strip.clip_contents = true
	var tiers: Array = model.config.tiers
	var width := (HudLayout.ODDS.size.x - 6) / tiers.size()
	for i in range(tiers.size()):
		var cell := HudStyle.panel(odds_strip, Rect2(3 + i * width, 3, width, 33),
			Color(str(model.config.tier_colors[tiers[i]])), 1, 0)
		odds_cells.append(cell)
		odds_labels.append(HudStyle.label(cell, Rect2(0, 0, width, 33), "0%", 18, Color.BLACK))
		cell.tooltip_text = str(tiers[i])

func _build_card(index: int) -> void:
	var card := HudStyle.button(self, _local(HudLayout.card(index)), "")
	card.clip_contents = true
	card.pressed.connect(_buy.bind(index))
	card.mouse_entered.connect(_on_card_hover.bind(index, true))
	card.mouse_exited.connect(_on_card_hover.bind(index, false))
	cards.append(card)
	# Full-bleed portrait: square as tall as the art area, anchored top-left.
	var sprite := HudStyle.icon(card, Rect2(ART_ORIGIN, Vector2(ART_SIZE, ART_SIZE)), "")
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprites.append(sprite)
	var caption := HudStyle.label(card, Rect2(5, 78, 39, 35), "", 27, Color.BLACK, HORIZONTAL_ALIGNMENT_LEFT)
	caption.add_theme_color_override("font_outline_color", Color.WHITE)
	caption.add_theme_constant_override("outline_size", 4)
	captions.append(caption)
	card_coins.append(HudStyle.icon(card, Rect2(37, 85, 26, 26), "res://assets/hud/money.png"))
	var icons: Array[TextureRect] = []
	for j in range(3):
		icons.append(HudStyle.icon(card, Rect2(113, 6 + j * 31, 27, 27), ""))
	card_types.append(icons)
	# A separate overlay preserves tier art/styles and paints above portraits.
	var edge := HudStyle.panel(card, Rect2(Vector2.ZERO, CARD_SIZE), Color.TRANSPARENT, 3, 12)
	edge.add_theme_stylebox_override("panel", HudStyle.style(Color.TRANSPARENT, Color("#FFD54A"), 3, 12))
	edge.hide()
	merge_borders.append(edge)
	var badge := HudStyle.label(card, Rect2(116, 0, 26, 25), "▲", 20, Color("#FFD54A"))
	badge.add_theme_color_override("font_outline_color", Color.BLACK)
	badge.add_theme_constant_override("outline_size", 3)
	badge.hide()
	merge_badges.append(badge)
	_shown.append("!")

func _on_card_hover(index: int, hovered: bool) -> void:
	_hovered[index] = hovered
	refresh()

func _buy(index: int) -> void:
	model.buy(index)
	refresh()

func _style(border: Color, fill: Color) -> StyleBoxFlat:
	return HudStyle.style(fill, border, 2, 12)

func _apply_tier(card: Button, tier: String) -> void:
	if not _styles.has(tier):
		var color := Color(str(model.config.tier_colors.get(tier, "#54596b")))
		_styles[tier] = {
			"normal": _style(color, color),
			"hover": _style(color.lightened(0.08), color.lightened(0.08)),
			"pressed": _style(color.darkened(0.08), color.darkened(0.08)),
			"disabled": _style(color, color)
		}
	for state in _styles[tier]:
		card.add_theme_stylebox_override(state, _styles[tier][state])

func _portrait_texture(species: String) -> Texture2D:
	var portrait := UnitView._get_cached_texture("res://assets/portraits/%s.png" % species)
	if portrait != null:
		return portrait
	return UnitView._get_cached_texture("res://assets/pokemon/%s.png" % species)

func _refresh_card(i: int, species: String) -> void:
	var filled := not species.is_empty()
	_apply_tier(cards[i], model.tier_of(species))
	cards[i].tooltip_text = "%s · %s · %d gold" % [species.capitalize(), model.tier_of(species), model.cost_of(species)] if filled else "Empty shop slot"
	sprites[i].visible = filled
	sprites[i].texture = _portrait_texture(species) if filled else null
	if filled and sprites[i].texture != null:
		sprites[i].position = ART_ORIGIN
		sprites[i].size = Vector2(ART_SIZE, ART_SIZE)
		sprites[i].stretch_mode = TextureRect.STRETCH_SCALE
		sprites[i].expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprites[i].texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	captions[i].text = str(model.cost_of(species)) if filled else ""
	card_coins[i].visible = filled
	var types: Array = synergy_config.get("species_types", {}).get(species, [])
	for j in range(3):
		var icon: TextureRect = card_types[i][j]
		icon.visible = filled and j < types.size()
		icon.texture = UnitView._get_cached_texture("res://assets/types/%s.png" % types[j]) if icon.visible else null
	if not filled:
		for state in ["normal", "hover", "pressed", "disabled"]:
			cards[i].add_theme_stylebox_override(state, _style(Color("#9aaac0"), Color("#475565")))

func refresh() -> void:
	if not is_node_ready():
		return
	refresh_button.disabled = not model.can_refresh()
	xp_button.disabled = not economy.can_buy_xp()
	if _last_lock != int(model.locked):
		_last_lock = int(model.locked)
		HudStyle.button_fill(lock_button, Color("#e76e55") if model.locked else Color("#92cc41"))
		lock_icon.texture = UnitView._get_cached_texture("res://assets/hud/lock-close.png" if model.locked else "res://assets/hud/lock-open.png")
		lock_button.tooltip_text = "Unlock" if model.locked else "Lock"
	var level := model.board.level
	if _last_level != level:
		_last_level = level
		var odds: Array = model.config.tier_odds_by_level[str(level)]
		for i in range(odds_labels.size()):
			odds_labels[i].text = "%d%%" % ceili(float(odds[i]) * 100.0)
		level_label.text = "Lvl %d" % level
	var needed := economy.xp_needed()
	xp_bar.max_value = maxi(1, needed)
	xp_bar.value = economy.xp if needed > 0 else 1
	xp_caption.text = "%d/%d" % [economy.xp, needed] if needed > 0 else "Max Level"
	for i in range(cards.size()):
		var species := model.slots[i]
		if _shown[i] != species:
			_shown[i] = species
			_refresh_card(i, species)
		var completes := model.would_merge(i)
		merge_badges[i].visible = completes
		merge_borders[i].visible = completes
		var available := model.can_buy(i)
		cards[i].disabled = not available
		if available and bool(_hovered.get(i, false)):
			cards[i].modulate = Color(1.12, 1.12, 1.12, 1.0)
		else:
			cards[i].modulate = Color.WHITE if available or species.is_empty() else Color(0.8, 0.8, 0.8, 1.0)
	refresh_button.modulate = Color.WHITE if not refresh_button.disabled else Color(0.5, 0.5, 0.5, 1.0)
	xp_button.modulate = Color.WHITE if not xp_button.disabled else Color(0.5, 0.5, 0.5, 1.0)
