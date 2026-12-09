extends Control
class_name CombatView

signal return_requested
var model: CombatModel
var return_button: Button

const RESULT_BANNER_SIZE := Vector2(250, 75)
const RETURN_BUTTON_SIZE := Vector2(100, 38)
const RESULT_GAP := 10.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return_button = Button.new()
	return_button.text = "Return"
	return_button.size = RETURN_BUTTON_SIZE
	var banner := _result_banner_rect()
	return_button.position = Vector2(
		banner.get_center().x - RETURN_BUTTON_SIZE.x * 0.5,
		banner.end.y + RESULT_GAP
	)
	return_button.pressed.connect(func(): return_requested.emit())
	add_child(return_button)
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
		var sprite := UnitView._get_cached_texture("res://assets/pokemon/%s.png" % e.species)
		var shadow := UnitView._get_cached_texture("res://assets/pokemon/%s_shadow.png" % e.species)
		draw_arc(p,29,0,TAU,40,Color("#e47777") if e.team == 1 else Color("#a0ceef"),2)
		if shadow != null:
			draw_texture_rect(shadow,Rect2(p-shadow.get_size()+Vector2(0,5),shadow.get_size()*2),false)
		if sprite != null:
			draw_texture_rect(sprite,Rect2(p-sprite.get_size(),sprite.get_size()*2),false)
		else:
			draw_circle(p,20,Color.SLATE_GRAY)
		_bar(p+Vector2(-30,28),float(e.hp)/e.max_hp,Color.LIME_GREEN)
		_bar(p+Vector2(-30,35),float(e.pp)/maxi(1,e.max_pp),Color.DODGER_BLUE)
		draw_string(ThemeDB.fallback_font,p+Vector2(-30,-30),e.species, HORIZONTAL_ALIGNMENT_LEFT,75,12)
		if e.stars > 1:
			draw_string(ThemeDB.fallback_font, p + Vector2(-30, -44), "★".repeat(e.stars),
				HORIZONTAL_ALIGNMENT_LEFT, 75, 12, Color("#FFD54A") if e.stars == 3 else Color("#FFF2A8"))
	for i in range(model.events.size()-1,-1,-1):
		var ev: Dictionary = model.events[i]
		var age := model.time_ms-int(ev.t)
		if age > 500:
			break
		if ev.type == "damage":
			draw_string(ThemeDB.fallback_font,center(ev.x,ev.y)+Vector2(15,-20-age*0.04),str(ev.amount),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.LIGHT_CORAL)
	if model.finished:
		var label: String = {"WIN":"VICTORY","LOSS":"DEFEAT","DRAW":"DRAW"}[model.result]
		var banner := _result_banner_rect()
		var font := ThemeDB.fallback_font
		var baseline := banner.get_center().y + (font.get_ascent(30) - font.get_descent(30)) * 0.5
		draw_rect(banner, Color("#17202B"))
		draw_string(font, Vector2(banner.position.x, baseline), label, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, 30)

func _bar(p: Vector2, fraction: float, color: Color) -> void:
	draw_rect(Rect2(p,Vector2(60,5)),Color("#17202B"))
	draw_rect(Rect2(p,Vector2(60*clampf(fraction,0,1),5)),color)
