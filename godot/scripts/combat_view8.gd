extends CombatView
class_name CombatView8

# 8-direction fight view. combat_view.gd is pinned and picks frames through the static
# SpriteAnimator.sprite_frame, so this subclass swaps in the 8-direction animator and
# draws the same scene with SpriteAnimator8.sprite_frame8. Keep _draw identical to
# CombatView._draw apart from that one call.

func _init() -> void:
	animator = SpriteAnimator8.new()

func _draw() -> void:
	sync_animation()
	if model == null:
		return
	# No cell grid here: during a fight nobody is dragging, so no grid is drawn (BoardView draws it
	# only while a unit is dragged, including a bench drag during a fight).
	for e in model.entities:
		if e.hp <= 0:
			continue
		var v := visual_of(e)
		var p: Vector2 = screen_pos(v.grid)
		var frame: Dictionary = SpriteAnimator8.sprite_frame8(e.species, e.stars, str(v.state), str(v.facing), float(v.state_ms), float(v.state_total_ms))
		var sprite: Texture2D = frame.texture
		var flip_h := bool(v.flip_h)
		var shadow := UnitView._get_cached_texture(EvolutionData.shadow_path(e.species, e.stars))
		if shadow != null:
			_draw_frame(shadow, p + Vector2(0, 5), flip_h)
		if sprite != null:
			_draw_frame(sprite, p, flip_h)
		else:
			draw_circle(p,20,Color.SLATE_GRAY)
		var hp_pos := p + Vector2(-35, 28)
		_bar(hp_pos, float(e.hp) / maxi(1, e.max_hp), ALLY_HP_COLOR if e.team == 0 else ENEMY_HP_COLOR, HP_BAR_HEIGHT, Color("#303030"))
		_bar(p + Vector2(-35, 36), float(e.pp) / maxi(1, e.max_pp), PP_COLOR, PP_BAR_HEIGHT, Color("#282828"))
		var interval := hp_tick_interval(e.max_hp)
		for tick in range(1, hp_tick_count(e.max_hp) + 1):
			var x := hp_pos.x + clampf(roundf(BAR_WIDTH * tick * interval / float(e.max_hp)), 1.0, BAR_WIDTH - 2)
			draw_rect(Rect2(x, hp_pos.y + 1, 1, HP_BAR_HEIGHT - 2), Color("#202020"))
		ItemIcons.draw(self, e.items, ItemIcons.combat_origin(p))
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
