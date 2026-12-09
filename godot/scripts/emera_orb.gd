class_name EmeraOrb
extends Control

signal toggled_atlas
var model: EmeraModel
var orb_button: Button
var count_label: Label
var emera_icon: TextureRect
var backdrop: Panel
var gain_label: Label
var atlas_open := false
var gain_flash_ms := 0.0
var error_flash_ms := 0.0

func _ready() -> void:
	position = HudLayout.ORB.position
	size = HudLayout.ORB.size
	z_index = 4
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = HudStyle.panel(self, Rect2(Vector2.ZERO,size), HudStyle.PANEL,5,14)
	orb_button = HudStyle.button(self, Rect2(6,6,52,52), "")
	orb_button.flat = true
	orb_button.tooltip_text = "Atlas (A). Dev: E = +1 Emera, Shift+E = next Emera stage (first press: stage 20)."
	var icon := HudStyle.icon(orb_button, Rect2(2,2,48,48), "")
	icon.texture = EmeraData.icon("orb")
	orb_button.pressed.connect(func(): toggled_atlas.emit())
	count_label = HudStyle.compact_label(self, Rect2(62,3,52,58), "0",30)
	emera_icon = HudStyle.icon(self, Rect2(118,14,36,36), "")
	emera_icon.texture = EmeraData.icon("emera")
	gain_label = HudStyle.compact_label(self, Rect2(118,0,36,14), "",12,HudStyle.GOLD)
	gain_label.hide()
	if model != null:
		model.changed.connect(refresh)
	refresh()

func refresh() -> void:
	if backdrop == null:
		return
	visible = model != null and model.is_atlas_unlocked()
	var count := model.emera if model != null else 0
	count_label.text = str(count)
	count_label.add_theme_font_size_override("font_size", HudStyle.fit_font_size(HudStyle.font(), count_label.text,52,30,18))
	count_label.add_theme_color_override("font_color", HudStyle.GOLD if gain_flash_ms > 0 else Color.WHITE)
	backdrop.add_theme_stylebox_override("panel", HudStyle.style(HudStyle.DARK if atlas_open else HudStyle.PANEL, HudStyle.GOLD if count > 0 and not atlas_open else Color.BLACK, 5,14))

func flash_gain(n: int) -> void:
	gain_flash_ms = 1200
	count_label.text = "+%d" % n
	gain_label.text = "+%d" % n
	gain_label.show()
	count_label.add_theme_color_override("font_color", HudStyle.GOLD)

func flash_error() -> void:
	error_flash_ms = 350
	modulate = Color(1,0.4,0.4)

func _process(delta: float) -> void:
	if gain_flash_ms > 0:
		gain_flash_ms = maxf(0,gain_flash_ms-delta*1000)
		if gain_flash_ms <= 0:
			gain_label.hide()
			refresh()
	if error_flash_ms > 0:
		error_flash_ms = maxf(0,error_flash_ms-delta*1000)
		if error_flash_ms <= 0:
			modulate = Color.WHITE
