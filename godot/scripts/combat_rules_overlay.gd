extends CanvasLayer
class_name CombatRulesOverlay

var config: Dictionary = {}
var model: CombatRulesModel
var root: Control
var detail_panel: Panel
var controls: Dictionary = {}
var rows: Array[Label] = []
var selected_id: String = ""
var page: int = 0
var marks: Array[Dictionary] = []
var _host_ref: WeakRef
var _art: Control
var _textures: Dictionary = {}
var _fonts: Dictionary = {}
var _row_icons: Array[TextureRect] = []
var _sync_inspection: bool = false

class MarkLayer extends Control:
	var overlay_ref: WeakRef
	func _draw() -> void:
		var overlay = overlay_ref.get_ref() if overlay_ref!=null else null
		if overlay!=null:
			overlay.draw_marks(self)

func _init(p_config: Dictionary = {}, p_host: Object = null) -> void:
	config=p_config
	if p_host!=null:
		_host_ref=weakref(p_host)

func host() -> Object:
	return _host_ref.get_ref() if _host_ref!=null else null

func _ready() -> void:
	name="CombatRulesOverlay"
	layer=20
	root=Control.new()
	root.name="CombatRulesRoot"
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.size=CombatRulesLayout.VIEWPORT.size
	_art=MarkLayer.new()
	_art.name="Marks"
	_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_art.set("overlay_ref",weakref(self))
	root.add_child(_art)
	_art.size=root.size
	detail_panel=Panel.new()
	detail_panel.name="StatusBreakdown"
	detail_panel.add_theme_stylebox_override("panel",HudStyle.style(_color("card"),_color("border"),2,9))
	detail_panel.mouse_filter=Control.MOUSE_FILTER_STOP
	root.add_child(detail_panel)
	detail_panel.size=Vector2(float(config.layout.detail_size[0]),float(config.layout.detail_size[1]))
	_build_detail()
	detail_panel.hide()
	root.hide()

func _color(key: String) -> Color:
	return Color(str(config.palette.get(key,"#f5f7ff")))

func _font(size_px: int,height: float) -> Font:
	var key: String = "%d:%d" % [size_px,roundi(height)]
	if not _fonts.has(key):
		var face: Font = ThemeDB.fallback_font
		var variation: FontVariation = FontVariation.new()
		variation.base_font=face
		var excess: int = maxi(0,ceili(face.get_height(size_px)-height+4))
		variation.spacing_top=-ceili(excess/2.0)
		variation.spacing_bottom=-(excess-ceili(excess/2.0))
		_fonts[key]=variation
	return _fonts[key]

func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		if ResourceLoader.exists(path):
			_textures[path]=load(path)
		else:
			return null
	return _textures[path]

func _label(parent: Control,key: String,rect: Rect2,font_size: int,color: Color) -> Label:
	var l: Label = Label.new()
	l.name=key
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.clip_text=true
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color",color)
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_font_override("font",_font(font_size,rect.size.y))
	HudStyle.place(parent,l,rect)
	return l

func _button(key: String,rect: Rect2,text: String) -> Button:
	var b: Button = Button.new()
	b.name=key
	b.text=text
	b.clip_text=true
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",_font(13,rect.size.y-4))
	b.add_theme_font_size_override("font_size",13)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(state,_color("text"))
	for state in ["normal","pressed","hover","disabled","focus"]:
		var style: StyleBoxFlat = HudStyle.style(_color("selected") if state=="hover" else _color("button"),_color("border"),1,4)
		style.content_margin_left=3
		style.content_margin_right=3
		style.content_margin_top=2
		style.content_margin_bottom=2
		b.add_theme_stylebox_override(state,style)
	HudStyle.place(detail_panel,b,rect)
	controls[key]=b
	return b

func _build_detail() -> void:
	var rects: Dictionary = CombatRulesLayout.detail_controls(config)
	for key in ["Title","Stats","AP","Page","Summary"]:
		var font_size: int = 17 if key=="Title" else (13 if key=="Stats" else 12)
		var l: Label = _label(detail_panel,key,rects[key],font_size,_color("ap") if key=="AP" else _color("text"))
		if key=="Stats":
			l.add_theme_font_override("font",_font(font_size,18.0))
			l.add_theme_constant_override("line_spacing",0)
		if key=="Page":
			l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		controls[key]=l
	_button("Close",rects.Close,"×").pressed.connect(close_detail)
	_button("Prev",rects.Prev,"Prev").pressed.connect(change_page.bind(-1))
	_button("Next",rects.Next,"Next").pressed.connect(change_page.bind(1))
	var box: Control = Control.new()
	box.name="Rows"
	box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	HudStyle.place(detail_panel,box,rects.Rows)
	controls["Rows"]=box
	var height: float = float(config.layout.detail_row_height)
	for i in range(int(config.layout.detail_rows)):
		var panel: Panel = Panel.new()
		panel.name="Row%d" % (i+1)
		panel.add_theme_stylebox_override("panel",HudStyle.style(_color("row"),_color("border"),1,3))
		panel.mouse_filter=Control.MOUSE_FILTER_PASS
		HudStyle.place(box,panel,Rect2(0,i*height,box.size.x,height-2))
		var icon: TextureRect = TextureRect.new()
		icon.name="Icon"
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		HudStyle.place(panel,icon,Rect2(4,3,22,height-8))
		_row_icons.append(icon)
		var label: Label = _label(panel,"Text",Rect2(30,1,box.size.x-34,height-4),13,_color("text"))
		label.mouse_filter=Control.MOUSE_FILTER_PASS
		rows.append(label)
		panel.hide()

func bind(p_model: CombatRulesModel) -> void:
	model=p_model
	close_detail()
	marks.clear()
	refresh()

func close_detail() -> void:
	selected_id=""
	page=0
	_sync_inspection=false
	if detail_panel!=null:
		detail_panel.hide()

func show_detail(e: CombatEntity) -> void:
	if model==null or e==null or e.hp<=0 or detail_panel==null:
		close_detail()
		return
	selected_id=e.id
	page=0
	_update_detail(e)

func change_page(delta: int) -> void:
	if model==null:
		return
	var e: CombatEntity = model.entity(selected_id)
	if e==null:
		return
	var pages: int = maxi(1,ceili(model.active_statuses(e).size()/float(rows.size())))
	page=clampi(page+delta,0,pages-1)
	_update_detail(e)

func _active() -> bool:
	return model!=null and model.combat()!=null and not model.combat().finished

func handle_input(event: InputEvent) -> bool:
	if not _active() or not event is InputEventMouseButton or not event.pressed:
		return false
	var point: Vector2 = event.position
	if detail_panel.visible and detail_panel.get_global_rect().has_point(point):
		# Buttons receive their normal GUI input.
		return false
	if event.button_index==MOUSE_BUTTON_LEFT:
		close_detail()
		return false
	if event.button_index!=MOUSE_BUTTON_RIGHT:
		return false
	var h = host()
	if h==null or h.combat_view==null or h.board.item_targeting or not h.board.dragging_id.is_empty():
		return false
	var e: CombatEntity = h.combat_view.entity_at(point)
	if e==null or e.id==selected_id:
		close_detail()
	else:
		show_detail(e)
		_sync_inspection=true
	# The original unit detail panel must also see the right click.
	return false

func hud_obstacles() -> Array:
	var result: Array = [HudLayout.LEFT_RAIL,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.DEV,HudLayout.SHOP,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.ITEM_DOCK,HudLayout.ORB,TimerLayout.TIMELINE]
	for i in range(8):
		result.append(HudLayout.player_cell(i))
	var h = host()
	if h==null:
		return result
	for key in ["unit_detail","weather_badge","atlas_panel","berry_panel","egg_panel","evo_panel","additional_picks_badge","additional_picks_panel","pve_panel","unique_panel"]:
		var node: Variant = h.get(key)
		if node is Control and node.is_visible_in_tree():
			result.append(node.get_global_rect())
	var dps = h.get("dps_meter_panel")
	if dps!=null:
		if dps.panel_root!=null and dps.panel_root.is_visible_in_tree():
			result.append(dps.panel_root.get_global_rect())
		result.append(DpsMeterLayout.TOGGLE)
	# Other panels can cover parts of the fight; the overlay must not paint over them.
	for key in ["pause_menu_panel","local_save_panel","after_game_panel","team_planner_panel","special_rules_panel","bot_editor_panel","offline_menu_panel"]:
		var layer_node: Variant = h.get(key)
		if layer_node==null:
			continue
		for child in layer_node.get_children():
			if child is Control and child.is_visible_in_tree():
				var rect: Rect2 = child.get_global_rect()
				if rect.size.x<1900 or rect.size.y<1000:
					result.append(rect)
				else:
					for inner in child.get_children():
						if inner is Control and inner.is_visible_in_tree() and inner.mouse_filter!=Control.MOUSE_FILTER_IGNORE:
							result.append(inner.get_global_rect())
	return result

func _position(e: CombatEntity) -> Vector2:
	var h = host()
	if h!=null and h.combat_view!=null and h.combat_view.model==model.combat():
		var v: Dictionary = h.combat_view.visual_of(e)
		return CombatView.screen_pos(v.grid)
	return CombatView.screen_pos(Vector2(e.x,e.y))

func _unit_obstacles() -> Array:
	var result: Array = []
	var c: CombatModel = model.combat()
	for e in c.entities:
		if e.hp<=0:
			continue
		var p: Vector2 = _position(e)
		result.append_array(CombatRulesLayout.bar_rects(config,p))
		var body: Rect2 = CombatRulesLayout.to_rect(config.layout.sprite_body)
		body.position+=p
		result.append(body)
		for i in range(mini(3,e.items.size())):
			result.append(Rect2(ItemIcons.combat_origin(p)+Vector2(0,ItemIcons.PITCH*i),Vector2(ItemIcons.BADGE,ItemIcons.BADGE)))
	for i in range(c.events.size()-1,-1,-1):
		var ev: Dictionary = c.events[i]
		var age: int = c.time_ms-int(ev.t)
		if age>500:
			break
		if str(ev.type)=="damage":
			var pos: Vector2 = CombatView.screen_pos(Vector2(int(ev.x),int(ev.y)))+Vector2(15,-20-age*0.04)
			var width: float = HudStyle.font().get_string_size(str(int(ev.amount)),HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
			result.append(Rect2(pos-Vector2(4,24),Vector2(width+8,32)))
	return result

func _update_detail(e: CombatEntity) -> void:
	var rect: Rect2 = CombatRulesLayout.detail(config,hud_obstacles())
	if not rect.has_area():
		detail_panel.hide()
		return
	detail_panel.position=rect.position
	detail_panel.size=rect.size
	detail_panel.show()
	var b: Dictionary = model.breakdown(e)
	controls.Title.text="%s · Status" % e.species.capitalize()
	controls.Stats.text="HP %d/%d  ·  DEF %d / %d\nSpeed %d  ·  Crit %d%% / %d%%\nDodge %d%%  ·  Heal %d%%" % [int(b.hp),int(b.max_hp),int(b.def),int(b.spe_def),roundi(float(b.speed)),roundi(float(b.crit_percent)),roundi(float(b.crit_power_percent)),roundi(float(b.dodge_percent)),int(b.heal_percent)]
	controls.AP.text="AP %d   ·   PP %d/%d   ·   Range %d" % [int(b.ap),int(b.pp),int(b.max_pp),int(b.range)]
	var statuses: Array = b.statuses
	var pages: int = maxi(1,ceili(statuses.size()/float(rows.size())))
	page=clampi(page,0,pages-1)
	for i in range(rows.size()):
		var index: int = page*rows.size()+i
		var row: Control = rows[i].get_parent()
		row.visible=index<statuses.size()
		if not row.visible:
			continue
		var s: Dictionary = statuses[index]
		var entry: Dictionary = CombatRulesData.status(config,str(s.id))
		var suffix: String = " ×%d" % int(s.stacks) if str(s.id)=="poison" else ""
		rows[i].text="%s%s  ·  %s" % [str(entry.name),suffix,CombatRulesData.seconds(int(s.remaining_ms))]
		rows[i].tooltip_text=str(entry.description)
		row.tooltip_text=str(entry.description)
		_row_icons[i].texture=_texture(str(entry.icon))
	controls.Page.text="%d / %d" % [page+1,pages]
	controls.Prev.disabled=page==0
	controls.Next.disabled=page>=pages-1
	controls.Summary.text="Move %s   Attack %s   Cast %s" % ["✓" if bool(b.can_move) else "×","✓" if bool(b.can_act) and not model.has_status(e,"charm") else "×","✓" if bool(b.can_cast) else "×"]

func c_pending() -> Array[Dictionary]:
	return model.pending if model!=null else []

func refresh() -> void:
	if root==null:
		return
	root.visible=_active()
	marks.clear()
	if not root.visible:
		close_detail()
		_art.queue_redraw()
		return
	var h = host()
	if h!=null and h.combat_view!=null:
		h.combat_view.sync_animation()
	if _sync_inspection and h!=null and h.unit_detail!=null:
		if h.unit_detail.is_open() and h.unit_detail.target_kind=="entity" and h.unit_detail.entity_source!=null:
			var inspected: CombatEntity = h.unit_detail.entity_source
			if inspected.id!=selected_id:
				selected_id=inspected.id
				page=0
		elif not h.unit_detail.is_open():
			close_detail()
	if not selected_id.is_empty():
		var selected: CombatEntity = model.entity(selected_id)
		if selected==null or selected.hp<=0:
			close_detail()
		else:
			_update_detail(selected)
	var obstacles: Array = hud_obstacles()+_unit_obstacles()
	if detail_panel.visible:
		obstacles.append(detail_panel.get_global_rect())
	var c: CombatModel = model.combat()
	for e in c.entities:
		if e.hp<=0:
			continue
		var statuses: Array[Dictionary] = model.active_statuses(e)
		var rects: Array = CombatRulesLayout.badge_group(config,_position(e),statuses.size(),obstacles)
		for i in range(rects.size()):
			var s: Dictionary = statuses[i]
			var spec: Dictionary = CombatRulesData.status(config,str(s.id))
			var label: String = "P×%d" % int(s.stacks) if str(s.id)=="poison" else str(spec.short)
			if i==rects.size()-1 and statuses.size()>rects.size():
				label="+%d" % (statuses.size()-i)
			marks.append({"kind":"badge","rect":rects[i],"text":label,"color":Color(str(spec.color)),"id":e.id})
			obstacles.append(rects[i])
	for f in model.indicators:
		var entity: CombatEntity = model.entity(str(f.id))
		var age: int = c.time_ms-int(f.t)
		if entity==null or age>=int(config.layout.float_ms):
			continue
		var rect: Rect2 = CombatRulesLayout.floating(config,_position(entity),age,obstacles)
		if rect.has_area():
			marks.append({"kind":"float","rect":rect,"text":str(f.text),"color":_color(str(f.color)),"alpha":1.0-age/float(config.layout.float_ms),"id":entity.id})
			obstacles.append(rect)
	for p in c_pending():
		var src: CombatEntity = model.entity(str(p.src))
		var dst: CombatEntity = model.entity(str(p.dst))
		if src==null or dst==null or src.hp<=0 or dst.hp<=0 or float(p.elapsed)<float(p.windup_ms):
			continue
		var rect: Rect2 = CombatRulesLayout.projectile(config,_position(src),_position(dst),model.projectile_progress(p),obstacles)
		if rect.has_area():
			marks.append({"kind":"projectile","rect":rect,"color":_color("ally" if src.team==0 else "enemy"),"id":src.id})
			obstacles.append(rect)
	_art.queue_redraw()

func draw_marks(canvas: Control) -> void:
	var font: Font = ThemeDB.fallback_font
	for m in marks:
		var rect: Rect2 = m.rect
		var color: Color = m.color
		if str(m.kind)=="projectile":
			var center: Vector2 = rect.get_center()
			var half: Vector2 = rect.size/2.0
			canvas.draw_colored_polygon(PackedVector2Array([center-Vector2(0,half.y),center+Vector2(half.x,0),center+Vector2(0,half.y),center-Vector2(half.x,0)]),color)
			continue
		var text: String = str(m.text)
		var size: int = 11 if str(m.kind)=="badge" else 15
		if str(m.kind)=="badge":
			canvas.draw_style_box(HudStyle.style(_color("card"),color,1,5),rect)
		else:
			color.a=float(m.get("alpha",1.0))
		var baseline: float = rect.get_center().y+(font.get_ascent(size)-font.get_descent(size))/2.0
		var pos: Vector2 = Vector2(rect.position.x,baseline)
		canvas.draw_string_outline(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,size,3,Color(0.03,0.04,0.07,color.a))
		canvas.draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,size,color)
