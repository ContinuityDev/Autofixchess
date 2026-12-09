extends Control
class_name CombatView

signal return_requested
var model: CombatModel
var return_button: Button

const RESULT_BANNER_SIZE := Vector2(280, 88)
const RETURN_BUTTON_SIZE := Vector2(160, 52)
const RESULT_GAP := 10.0
const BAR_WIDTH := 70.0
const ALLY_HP_COLOR := Color("#76c442")
const ENEMY_HP_COLOR := Color("#e76e55")
const PP_COLOR := Color("#209cee")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var banner := _result_banner_rect()
	var pos := Vector2(banner.get_center().x - RETURN_BUTTON_SIZE.x * 0.5, banner.end.y + RESULT_GAP)
	return_button = HudStyle.bubbly_button(self, Rect2(pos, RETURN_BUTTON_SIZE), "Return")
	return_button.pressed.connect(func(): return_requested.emit())
	return_button.hide()

func refresh() -> void:
	return_button.visible = model != null and model.finished
	queue_redraw()

func center(x: int, y: int) -> Vector2:
	return Vector2(672 + 96*x, 664 - 96*y)

func _result_banner_rect() -> Rect2:
	# Keep the complete result group in the free right-hand column.
	var board_center := (center(0, 0) + center(7, 5)) * 0.5
	var group_height := RESULT_BANNER_SIZE.y + RESULT_GAP + RETURN_BUTTON_SIZE.y
	return Rect2(
		Vector2(1600.0, board_center.y) - Vector2(RESULT_BANNER_SIZE.x * 0.5, group_height * 0.5),
		RESULT_BANNER_SIZE
	)

func form_id_of(e: CombatEntity) -> String:
	return EvolutionData.form_id(e.species, e.stars)

func _draw() -> void:
	if model == null:
		return
	for y in range(6):
		for x in range(8):
			var rect := Rect2(center(x,y)-Vector2(37.5,37.5),Vector2(75,75))
			var fill := Color("#46596D", 0.18) if y < 3 else Color("#614950", 0.18)
			draw_rect(rect, fill)
			draw_rect(rect, Color("#AAB8C8", 0.35), false, 1)
	for e in model.entities:
		if e.hp <= 0:
			continue
		var p := center(e.x,e.y)
		var sprite := UnitView._get_cached_texture(EvolutionData.sprite_path(e.species, e.stars))
		var shadow := UnitView._get_cached_texture(EvolutionData.shadow_path(e.species, e.stars))
		draw_arc(p,29,0,TAU,40,Color("#e47777") if e.team == 1 else Color("#a0ceef"),2)
		if shadow != null:
			draw_texture_rect(shadow,Rect2(p-shadow.get_size()+Vector2(0,5),shadow.get_size()*2),false)
		if sprite != null:
			draw_texture_rect(sprite,Rect2(p-sprite.get_size(),sprite.get_size()*2),false)
		else:
			draw_circle(p,20,Color.SLATE_GRAY)
		var hp_pos := p + Vector2(-35, 28)
		_bar(hp_pos, float(e.hp) / maxi(1, e.max_hp), ALLY_HP_COLOR if e.team == 0 else ENEMY_HP_COLOR, 7, Color("#303030"))
		_bar(p + Vector2(-35, 36), float(e.pp) / maxi(1, e.max_pp), PP_COLOR, 4, Color("#282828"))
		var interval := hp_tick_interval(e.max_hp)
		for tick in range(1, hp_tick_count(e.max_hp) + 1):
			var x := hp_pos.x + clampf(roundf(BAR_WIDTH * tick * interval / float(e.max_hp)), 1.0, BAR_WIDTH - 2)
			draw_rect(Rect2(x, hp_pos.y + 1, 1, 5), Color("#202020"))
		var value := UnitView.display_name(e.species, e.stars)
		var font_size := UnitView.name_font_size(value)
		var face := HudStyle.font()
		var name_box := name_rect(p, value)
		var baseline := name_box.position + Vector2(0, face.get_ascent(font_size))
		StarBadge.draw(self, e.stars, p + Vector2(0, -54))
		draw_string_outline(face, baseline, value, HORIZONTAL_ALIGNMENT_CENTER, 75, font_size, 4, StarBadge.EDGE)
		draw_string(face, baseline, value, HORIZONTAL_ALIGNMENT_CENTER, 75, font_size, Color.WHITE)
	for i in range(model.events.size()-1,-1,-1):
		var ev: Dictionary = model.events[i]
		var age := model.time_ms-int(ev.t)
		if age > 500:
			break
		if ev.type == "damage":
			var pos := center(int(ev.x), int(ev.y)) + Vector2(15, -20 - age * 0.04)
			var value := str(ev.amount)
			draw_string_outline(HudStyle.font(), pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 4, StarBadge.EDGE)
			draw_string(HudStyle.font(), pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#ffb4a8"))
	if model.finished:
		var label: String = {"WIN":"VICTORY","LOSS":"DEFEAT","DRAW":"DRAW"}[model.result]
		var color: Color = {"WIN":HudStyle.POSITIVE,"LOSS":HudStyle.NEGATIVE,"DRAW":HudStyle.MUTED}[model.result]
		var banner := _result_banner_rect()
		var face := HudStyle.font()
		var baseline := banner.get_center().y + (face.get_ascent(44) - face.get_descent(44)) * 0.5
		var pos := Vector2(banner.position.x, baseline)
		draw_style_box(HudStyle.box_style(HudStyle.PANEL), banner)
		draw_string_outline(face, pos, label, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, 44, 5, Color.BLACK)
		draw_string(face, pos, label, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, 44, color)

static func name_rect(p: Vector2, value: String) -> Rect2:
	# Start below the badge's bottom (-33); allow for the text outline.
	return Rect2(p + Vector2(-37.5, -30), Vector2(75, HudStyle.font().get_height(UnitView.name_font_size(value))))

static func hp_tick_interval(max_hp: int) -> int:
	return 25 if max_hp < 325 else ceili(max_hp / 12.0)

static func hp_tick_count(max_hp: int) -> int:
	return clampi(floori(max_hp / float(hp_tick_interval(max_hp))), 0, 12)

func _bar(p: Vector2, fraction: float, color: Color, height: float, background: Color) -> void:
	draw_rect(Rect2(p, Vector2(BAR_WIDTH, height)), Color.BLACK)
	draw_rect(Rect2(p + Vector2.ONE, Vector2(BAR_WIDTH - 2, height - 2)), background)
	draw_rect(Rect2(p + Vector2.ONE, Vector2((BAR_WIDTH - 2) * clampf(fraction, 0, 1), height - 2)), color)
