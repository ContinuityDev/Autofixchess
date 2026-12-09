class_name AtlasPanel
extends Panel

signal node_clicked(node_id: String)
signal closed
var model: EmeraModel
var context := {}
var hovered_id := ""
var selected_id := ""
var view_scale := 4.0
var view_center := Vector2.ZERO
var map: Control
var detail: Control
var title_label: Label
var count_label: Label
var count_icon: TextureRect
var close_button: Button
var detail_title: Label
var detail_status: Label
var detail_body: Label
var _pressed := false
var _dragged := false
var _press_point := Vector2.ZERO
var _last_point := Vector2.ZERO

func _ready() -> void:
	position = HudLayout.ATLAS.position
	size = HudLayout.ATLAS.size
	z_index = 7
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.DEEP, Color.BLACK,3,10))
	title_label = HudStyle.compact_label(self,HudLayout.ATLAS_TITLE,"Atlas",26,HudStyle.GOLD)
	count_label = HudStyle.compact_label(self,HudLayout.ATLAS_COUNT,"0",24)
	count_icon = HudStyle.icon(self,HudLayout.ATLAS_COUNT_ICON,"")
	count_icon.texture = EmeraData.icon("emera")
	close_button = HudStyle.button(self,HudLayout.ATLAS_CLOSE,"×",HudStyle.DARK,16)
	for state in ["normal","hover","pressed","disabled"]:
		var box := HudStyle.style(HudStyle.DARK,Color.BLACK,1,5)
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
			box.set_content_margin(side,0)
		close_button.add_theme_stylebox_override(state,box)
	close_button.size = HudLayout.ATLAS_CLOSE.size
	close_button.pressed.connect(close)
	map = Control.new()
	map.clip_contents = true
	map.mouse_filter = Control.MOUSE_FILTER_STOP
	map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	HudStyle.place(self,map,HudLayout.ATLAS_MAP)
	map.draw.connect(_draw_map)
	map.gui_input.connect(_map_input)
	map.mouse_exited.connect(_clear_hover)
	detail = Control.new()
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(self,detail,HudLayout.ATLAS_DETAIL)
	var back := HudStyle.panel(detail,Rect2(Vector2.ZERO,detail.size),HudStyle.DARK,1,6)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_title = HudStyle.compact_label(detail,Rect2(6,2,396,25),"",20)
	detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_status = HudStyle.compact_label(detail,Rect2(6,27,396,30),"",15)
	detail_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_status.max_lines_visible = 2
	detail_status.add_theme_constant_override("line_spacing",0)
	detail_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	detail_body = HudStyle.label(detail,Rect2(6,57,396,59),"",15,Color.WHITE,HORIZONTAL_ALIGNMENT_LEFT)
	detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body.max_lines_visible = 4
	detail_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	detail_body.add_theme_constant_override("line_spacing",0)
	# Four compact lines fit the fixed details box.
	var font := HudStyle.font()
	var compact := FontVariation.new()
	if font is FontVariation:
		compact.base_font = font.base_font
		compact.variation_opentype = font.variation_opentype
	else:
		compact.base_font = font
	var excess := maxi(0,ceili(font.get_height(15)-14))
	compact.spacing_top = -ceili(excess*0.5)
	compact.spacing_bottom = -floori(excess*0.5)
	detail_body.add_theme_font_override("font",compact)
	detail_status.add_theme_font_override("font",compact)
	if model != null:
		model.changed.connect(refresh)
	reset_view()
	hide()
	refresh()

func open() -> void:
	if model == null or not model.is_atlas_unlocked():
		return
	show()
	refresh()

func close() -> void:
	if not visible:
		return
	hide()
	_pressed = false
	hovered_id = ""
	closed.emit()

func toggle() -> void:
	if is_open():
		close()
	else:
		open()

func is_open() -> bool:
	return visible

func px_per_unit() -> float:
	return HudLayout.ATLAS_MAP.size.x / float(EmeraData.view().get("viewbox",2000)) * view_scale

func world_to_map(p: Vector2) -> Vector2:
	return HudLayout.ATLAS_MAP.size * 0.5 + (p-view_center)*px_per_unit()

func map_to_world(q: Vector2) -> Vector2:
	return view_center + (q-HudLayout.ATLAS_MAP.size*0.5)/px_per_unit()

func _world(id: String) -> Vector2:
	var n := EmeraData.node(id)
	return Vector2(float(n.get("x",0)),float(n.get("y",0)))

func _radius(id: String) -> float:
	return maxf(8.0,float(EmeraData.view().get("node_radius",{}).get(EmeraData.node(id).get("type","step"),20))*px_per_unit())

func node_center_global(id: String) -> Vector2:
	return map.global_position + world_to_map(_world(id))

func node_at(global_point: Vector2) -> String:
	if map == null or not map.get_global_rect().has_point(global_point):
		return ""
	var best := ""
	var smallest := INF
	for id in visible_node_ids():
		var radius := _radius(id)
		if radius < smallest and node_center_global(id).distance_to(global_point) <= radius:
			best = id
			smallest = radius
	return best

func zoom_at(map_point: Vector2, factor: float) -> void:
	var fixed := map_to_world(map_point)
	var settings := EmeraData.view()
	view_scale = clampf(view_scale * factor,float(settings.get("min_scale",1)),float(settings.get("max_scale",8)))
	view_center += fixed - map_to_world(map_point)
	_redraw()

func pan_by(map_delta: Vector2) -> void:
	view_center -= map_delta/px_per_unit()
	var low := Vector2.ZERO
	var high := Vector2.ZERO
	for id in EmeraData.node_ids():
		var p := _world(id)
		low = low.min(p)
		high = high.max(p)
	view_center = view_center.clamp(low-Vector2(100,100),high+Vector2(100,100))
	_redraw()

func reset_view() -> void:
	view_scale = float(EmeraData.view().get("initial_scale",4))
	view_center = Vector2.ZERO
	_redraw()

func visible_node_ids() -> Array[String]:
	var ids: Array[String] = []
	var rect := Rect2(Vector2.ZERO,HudLayout.ATLAS_MAP.size)
	for id in EmeraData.node_ids():
		if rect.has_point(world_to_map(_world(id))):
			ids.append(id)
	return ids

func click_node(id: String) -> void:
	selected_id = id
	node_clicked.emit(id)
	refresh()

func _redraw() -> void:
	if map != null:
		map.queue_redraw()

func _clear_hover() -> void:
	hovered_id = ""
	refresh()

func _map_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_at(event.position,1.1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pressed = true
				_dragged = false
				_press_point = event.position
				_last_point = event.position
			elif _pressed:
				_pressed = false
				if not _dragged:
					var id := node_at(map.global_position+event.position)
					if not id.is_empty():
						click_node(id)
		map.accept_event()
	elif event is InputEventMouseMotion:
		if _pressed:
			if _dragged or event.position.distance_to(_press_point) >= 4:
				_dragged = true
				pan_by(event.position-_last_point)
				_last_point = event.position
		else:
			hovered_id = node_at(map.global_position+event.position)
			refresh()

func refresh() -> void:
	if count_label == null or model == null:
		return
	count_label.text = str(model.emera)
	var id := hovered_id if not hovered_id.is_empty() else selected_id
	var n := EmeraData.node(id)
	if n.is_empty():
		detail_title.text = "Connection Orb"
		detail_status.text = ""
		detail_body.text = "Hover a node. Click a highlighted node to seal it with 1 Emera."
	else:
		detail_title.text = str(n.title)
		detail_body.text = str(n.description)
		if id == "looplet":
			detail_body.text += "\n" + model.sealed_count_text()
		var state := model.node_state(id,context)
		var status := ""
		var color := HudStyle.MUTED
		match state:
			"unlocked":
				status = "Sealed"
				color = HudStyle.POSITIVE
			"unlockable":
				status = "Click to seal (1 Emera)" if model.emera > 0 else "Needs 1 Emera"
				color = HudStyle.GOLD if model.emera > 0 else HudStyle.NEGATIVE
			"gated":
				status = str(n.description)
				color = HudStyle.NEGATIVE
			_:
				status = "Connect it to a sealed node first"
		if n.status == "locked_in_port":
			status = "Needs a Pokémon that can mega evolve (not in this game yet)"
			color = HudStyle.NEGATIVE
		elif n.status == "pathway":
			status += ". Effect not ported yet."
		detail_status.text = status
		detail_status.add_theme_color_override("font_color",color)
	_redraw()

func _draw_map() -> void:
	var rect := Rect2(Vector2.ZERO,map.size)
	map.draw_rect(rect,Color("#10151f"))
	for i in range(20,0,-1):
		map.draw_circle(rect.get_center(),rect.size.x*0.5*i/20.0,Color(0.18,0.26,0.42,0.035))
	if model == null:
		return
	for link in EmeraData.connections():
		var a := model.is_unlocked(link[0])
		var b := model.is_unlocked(link[1])
		var color := Color.WHITE if a and b else (Color("#8fb3ff") if a or b else Color(1,1,1,0.18))
		map.draw_line(world_to_map(_world(link[0])),world_to_map(_world(link[1])),color,3.0 if a and b else (2.0 if a or b else 1.5),true)
	for id in EmeraData.node_ids():
		var n := EmeraData.node(id)
		var p := world_to_map(_world(id))
		var r := _radius(id)
		if not rect.grow(r*2).has_point(p):
			continue
		var state := model.node_state(id,context)
		var sealed := state == "unlocked"
		var available := state == "unlockable" and model.emera > 0
		var dimmed: bool = state == "gated" or n.status == "locked_in_port" or (state == "unlockable" and not available)
		var alpha := 0.6 if dimmed else 1.0
		var fill := HudStyle.PANEL if sealed or (available and hovered_id == id) else (Color("#1c2433") if state == "locked" else HudStyle.DARK)
		var ring := Color.WHITE if sealed or (available and hovered_id == id) else (Color("#a5c0e5") if state == "locked" else Color.BLACK)
		if n.type in ["keystone","item"]:
			fill = Color("#c9b24a") if sealed else Color("#8b8356")
		if n.type == "condition" and not model.condition_met(id,context):
			fill = Color("#a56060")
		if sealed:
			map.draw_circle(p,2*r,Color(1,1,1,0.25),true,-1,true)
		fill.a *= alpha
		ring.a *= alpha
		map.draw_circle(p,r,fill,true,-1,true)
		map.draw_arc(p,r,0,TAU,40,ring,2,true)
		var texture := EmeraData.node_icon(id)
		var side := r * (1.5 if n.type in ["encounter","buff"] else 1.33)
		if n.type == "start":
			texture = EmeraData.icon("orb_large")
			side = r*2
		elif n.type == "condition":
			texture = EmeraData.icon("blank" if model.condition_met(id,context) else "locked")
			side = r*1.2
		if texture != null:
			map.draw_texture_rect(texture,Rect2(p-Vector2.ONE*side/2,Vector2.ONE*side),false,Color(1,1,1,alpha if sealed or n.type == "encounter" else alpha*0.5))
		if sealed:
			var frame := EmeraData.icon("unlocked")
			if frame != null:
				map.draw_texture_rect(frame,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false)
