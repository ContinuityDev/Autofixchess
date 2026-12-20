extends Control
class_name UniquePanel

# Stage 10 unique pick panel: 6 PAC UniquePool cards in two rows of three.
signal card_clicked(index: int)

const PANEL := Rect2(600, 110, 720, 520)
const TITLE := Rect2(16, 6, 688, 34)
const SUBTITLE := Rect2(16, 40, 688, 26)
const CARD_COUNT := 6
const CARD_SIZE := Vector2(216, 210)
const CARD_FIRST := Vector2(24, 76)
const CARD_PITCH_X := 232.0
const CARD_PITCH_Y := 218.0
const CARD_PORTRAIT := Rect2(58, 6, 100, 100)
const CARD_NAME := Rect2(6, 108, 204, 28)
const CARD_TYPE_FIRST := Vector2(60, 138)
const CARD_TYPE_PITCH := 34.0
const CARD_TYPE_SIZE := Vector2(30, 30)
const CARD_STATS := Rect2(6, 170, 204, 18)
const CARD_ABILITY := Rect2(6, 188, 204, 18)
const TOAST := Rect2(600, 110, 720, 96)
const TOAST_PORTRAIT := Rect2(10, 10, 76, 76)
const TOAST_TITLE := Rect2(98, 8, 610, 36)
const TOAST_DETAIL := Rect2(98, 46, 610, 40)
const RESULT_SECONDS := 3.0

var mode := "none"
var background: Panel
var title_label: Label
var subtitle_label: Label
var card_buttons: Array[Button] = []
var card_portraits: Array[TextureRect] = []
var card_names: Array[Label] = []
var card_types: Array[Array] = []
var card_stats: Array[Label] = []
var card_abilities: Array[Label] = []
var toast: Panel
var toast_portrait: TextureRect
var toast_title: Label
var toast_detail: Label
var toast_remaining := 0.0
var unique_config: Dictionary = {}

static func card_rect(i: int) -> Rect2:
	return Rect2(CARD_FIRST + Vector2(CARD_PITCH_X * (i % 3), CARD_PITCH_Y * floori(float(i) / 3.0)), CARD_SIZE)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = PANEL.position
	size = PANEL.size
	background = HudStyle.panel(self, Rect2(Vector2.ZERO, PANEL.size))
	background.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP))
	title_label = HudStyle.compact_label(background, TITLE, "", 28)
	subtitle_label = HudStyle.compact_label(background, SUBTITLE, "", 18, HudStyle.MUTED)
	for i in range(CARD_COUNT):
		var b: Button = HudStyle.card_button(background, card_rect(i))
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_emit_card.bind(i))
		card_buttons.append(b)
		card_portraits.append(HudStyle.icon(b, CARD_PORTRAIT, ""))
		card_names.append(HudStyle.compact_label(b, CARD_NAME, "", 22))
		var types: Array[TextureRect] = []
		for j in range(3):
			types.append(HudStyle.icon(b, Rect2(CARD_TYPE_FIRST + Vector2(CARD_TYPE_PITCH * j, 0), CARD_TYPE_SIZE), ""))
		card_types.append(types)
		card_stats.append(HudStyle.compact_label(b, CARD_STATS, "", 15))
		card_abilities.append(HudStyle.compact_label(b, CARD_ABILITY, "", 15))
	toast = HudStyle.panel(self, Rect2(Vector2.ZERO, TOAST.size))
	toast.add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP))
	toast_portrait = HudStyle.icon(toast, TOAST_PORTRAIT, "")
	toast_title = HudStyle.compact_label(toast, TOAST_TITLE, "", 28)
	toast_detail = HudStyle.compact_label(toast, TOAST_DETAIL, "", 18)
	background.hide()
	toast.hide()
	hide()

static func portrait(species: String) -> Texture2D:
	var tex: Texture2D = UnitView._get_cached_texture(EvolutionData.portrait_path(species, 1))
	return tex if tex != null else UnitView._get_cached_texture(EvolutionData.sprite_path(species, 1))

func show_offers(model: UniqueModel, c: Dictionary, syn: Dictionary) -> void:
	unique_config = c
	mode = "offers"
	mouse_filter = Control.MOUSE_FILTER_STOP
	toast_remaining = 0.0
	position = PANEL.position
	size = PANEL.size
	toast.hide()
	background.show()
	title_label.text = "Unique Pick · Stage %d" % model.offered_stage
	var sym: String = ", ".join(model.symbols.map(func(s: String) -> String: return s.capitalize()))
	subtitle_label.text = "Choose 1 of %d unique Pokémon%s" % [model.offers.size(), (" · portal: " + sym) if sym != "" else ""]
	for i in range(CARD_COUNT):
		var b: Button = card_buttons[i]
		b.visible = i < model.offers.size()
		if not b.visible:
			continue
		var species: String = model.offers[i]
		var s: Dictionary = c.species[species]
		var st: Dictionary = s.combat
		var rarity: Color = HudStyle.rarity_color(species)
		b.add_theme_stylebox_override("normal", HudStyle.box_style(HudStyle.DARK, rarity, 4, 12))
		b.add_theme_stylebox_override("hover", HudStyle.box_style(HudStyle.ACCENT, rarity, 4, 12))
		b.add_theme_stylebox_override("pressed", HudStyle.box_style(HudStyle.ACCENT.darkened(0.2), rarity, 4, 12))
		card_portraits[i].texture = portrait(species)
		card_names[i].text = str(s.name)
		card_stats[i].text = "HP %d · ATK %d · Unique" % [int(st.hp), int(st.atk)]
		card_abilities[i].text = str(st.ability.get("name", "")).capitalize()
		var types: Array = syn.get("species_types", {}).get(species, s.types)
		for j in range(3):
			var icon: TextureRect = card_types[i][j]
			icon.visible = j < types.size()
			icon.texture = UnitView._get_cached_texture("res://assets/types/%s.png" % str(types[j])) if icon.visible else null
		b.tooltip_text = "%s · Unique\n%s" % [str(s.name), ", ".join(types.map(func(t: Variant) -> String: return str(t)))]
	show()

func show_result(result: Dictionary) -> void:
	mode = "result"
	# A result toast is informational; do not intercept board input.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = TOAST.position
	size = TOAST.size
	background.hide()
	toast.show()
	var species := str(result.get("species", ""))
	var nm := str(unique_config.get("species", {}).get(species, {}).get("name", species.capitalize()))
	toast_portrait.texture = portrait(species)
	toast_title.text = "%s joined your bench" % nm if not bool(result.get("pending", false)) else "%s waits for bench space" % nm
	toast_detail.text = "Unique pick%s" % (" (random pick)" if str(result.get("reason", "")) != UniqueModel.REASON_PICK else "")
	toast_remaining = RESULT_SECONDS
	show()

func close() -> void:
	mode = "none"
	toast_remaining = 0.0
	hide()

func advance(delta: float) -> void:
	if mode != "result" or not is_finite(delta) or delta <= 0.0:
		return
	toast_remaining -= delta
	if toast_remaining <= 0.0:
		close()

func _emit_card(index: int) -> void:
	if mode == "offers" and index >= 0 and index < card_buttons.size() and card_buttons[index].visible:
		card_clicked.emit(index)
