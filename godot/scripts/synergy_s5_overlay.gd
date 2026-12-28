extends CanvasLayer
class_name SynergyS5Overlay
signal opened
signal closed
const TABS: Array[String] = ["LIGHT","GROUND","FLORA","FAIRY","ARTIFICIAL","GOURMET","STELLAR","NORMAL","GRASS","BABY"]
var config: Dictionary = {}
var model: SynergyS5Model
var hud_root: Control
var overlay_root: Control
var board_layer: Control
var card: Panel
var hud_button: Button
var hud_badge: Label
var controls: Dictionary = {}
var info: Dictionary = {}
var tier_cards: Array = []
var cards: Array = []
var tab: String = "LIGHT"
var selected_unit: String = ""
var page: int = 0
var entries: Array = []
var _fonts: Dictionary = {}
var _textures: Dictionary = {}
var _hidden_layers: Array = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _suspended: bool = false
var _viewport_size: Vector2 = Vector2(1920,1080)

func _init(p_config: Dictionary = {}, p_model: SynergyS5Model = null) -> void:
	config=SynergyS5Data.load_config() if p_config.is_empty() else p_config
	model=p_model if p_model!=null else SynergyS5Model.new(config)

func _color(key: String) -> Color:
	return Color(str(config.palette.get(key,"#f5f7ff")))

func _font(fs: int) -> Font:
	if not _fonts.has(fs):
		var base: Font = HudStyle.font()
		var v: FontVariation = FontVariation.new()
		v.base_font = base
		var trim: int = maxi(0,ceili(base.get_height(fs)-float(fs)*1.3))
		v.spacing_top = -ceili(float(trim)/2.0)
		v.spacing_bottom = -(trim-ceili(float(trim)/2.0))
		_fonts[fs] = v
	return _fonts[fs]

func _place(parent: Control, node: Control, id: String, rect: Rect2) -> Control:
	node.name = id
	node.set_meta("layout_size",rect.size)
	node.position = rect.position
	node.size = rect.size
	parent.add_child(node)
	node.size = rect.size
	return node

func _panel(parent: Control, id: String, rect: Rect2, color: String) -> Panel:
	var p: Panel = Panel.new()
	p.add_theme_stylebox_override("panel",HudStyle.style(_color(color),_color("border"),2,12))
	_place(parent,p,id,rect)
	return p

func _label(parent: Control, id: String, rect: Rect2, fs: int, wrap: bool = false, muted: bool = false) -> Label:
	var l: Label = Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.clip_text = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font",_font(fs))
	l.add_theme_font_size_override("font_size",fs)
	l.add_theme_color_override("font_color",_color("muted" if muted else "text"))
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_place(parent,l,id,rect)
	return l

func _button(parent: Control, id: String, rect: Rect2, fs: int, value: String) -> Button:
	var b: Button = Button.new()
	b.text = value
	b.clip_text = true
	b.add_theme_font_override("font",_font(fs))
	b.add_theme_font_size_override("font_size",fs)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
		b.add_theme_color_override(key,_color("muted" if key == "font_disabled_color" else "text"))
	_style_button(b,false)
	_place(parent,b,id,rect)
	return b

func _style_button(b: Button, selected: bool) -> void:
	for key in ["normal","hover","pressed","disabled","focus"]:
		var fill: Color = _color("selected" if selected else "button")
		if key == "hover":
			fill = fill.lightened(0.15)
		elif key == "disabled":
			fill = fill.darkened(0.22)
		var box: StyleBoxFlat = HudStyle.style(fill,_color("border"),2,8)
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		box.content_margin_left = 5
		box.content_margin_right = 5
		b.add_theme_stylebox_override(key,box)

func _image(parent: Control, id: String, rect: Rect2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_place(parent,node,id,rect)
	return node

func _texture(path: String) -> Texture2D:
	if not SynergyS5Data.safe_art(path):
		return null
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

func apply_viewport(viewport: Vector2) -> void:
	if viewport.x <= 0 or viewport.y <= 0:
		return
	_viewport_size = viewport
	for root in [hud_root,overlay_root]:
		if root != null:
			root.size = SynergyS5Layout.VIEWPORT.size
			root.scale = viewport/SynergyS5Layout.VIEWPORT.size

func can_open() -> bool:
	if model == null or model.in_menu() or not model.state.started:
		return false
	var g = model.host()
	if g == null:
		return false
	if g._game_over_visible() or g._lobby_ended():
		return false
	for modal in [g.pause_menu,g.local_save,g.bot_editor,g.team_planner,g.special_rules,g.town_encounters,g.side_mechanics]:
		if modal != null and modal.menu_open:
			return false
	if g.after_game != null and g.after_game.summary_open:
		return false
	return not ((g.area != null and g.area.is_open()) or g.is_carousel_open() or g.is_additional_picks_open() or g.is_unique_pick_open() or (g.atlas_panel != null and g.atlas_panel.is_open()) or (g.unit_detail != null and g.unit_detail.is_open()) or (g.pve_panel != null and g.pve_panel.is_open()))

func _suspend() -> void:
	var g = model.host()
	if g == null or _suspended:
		return
	_host_mode = g.process_mode
	_suspended = true
	g.process_mode = Node.PROCESS_MODE_DISABLED
	for child in g.get_children():
		if child != self and (child is CanvasLayer or child == g.dps_meter_panel):
			_hidden_layers.append({"node":weakref(child),"visible":child.visible,"mode":child.process_mode})
			child.hide()
			child.process_mode=Node.PROCESS_MODE_DISABLED

func _resume() -> void:
	for entry in _hidden_layers:
		var node = entry.node.get_ref()
		if is_instance_valid(node):
			node.visible = bool(entry.visible)
			node.process_mode=int(entry.mode)
	_hidden_layers.clear()
	var g = model.host() if model != null else null
	if _suspended and is_instance_valid(g) and not g.is_queued_for_deletion():
		g.process_mode = _host_mode
	_suspended = false

func set_menu_open(value: bool) -> void:
	if model == null or value == model.menu_open or (value and not can_open()):
		return
	model.menu_open = value
	if value:
		_suspend()
		opened.emit()
	else:
		_resume()
		closed.emit()
	var g = model.host()
	if is_instance_valid(g):
		g._sync_timer_pauses()
	refresh()


func show_tab(value: String) -> void:
	if value not in TABS:
		return
	tab=value
	page=0
	refresh()

func _ensure_selection() -> void:
	var units: Array = model.owned_units()
	if model.unit(selected_unit)==null:
		selected_unit=units[0].id if not units.is_empty() else ""

func cycle_unit(delta: int) -> void:
	var units: Array = model.owned_units()
	if units.is_empty():
		selected_unit=""
	else:
		var index: int = 0
		for i in range(units.size()):
			if units[i].id==selected_unit:
				index=i
				break
		selected_unit=units[posmod(index+delta,units.size())].id
	refresh()

func _ready() -> void:
	name="SynergyS5Overlay"
	layer=57
	process_mode=Node.PROCESS_MODE_ALWAYS
	hud_root=Control.new()
	hud_root.name="SynergyS5HUD"
	hud_root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)
	hud_button=_button(hud_root,"SynergyS5Button",SynergyS5Layout.to_rect(config.layout.hud),18,"Synergies\nCtrl+Y")
	hud_button.pressed.connect(set_menu_open.bind(true))
	hud_badge=_label(hud_root,"SynergyS5Badge",SynergyS5Layout.to_rect(config.layout.badge),17)
	hud_badge.add_theme_stylebox_override("normal",HudStyle.style(_color("card"),_color("border"),2,8))
	overlay_root=Control.new()
	overlay_root.name="SynergyS5Root"
	overlay_root.mouse_filter=Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	var bg: TextureRect=_image(overlay_root,"Background",SynergyS5Layout.VIEWPORT)
	bg.texture=_texture(SynergyS5Data.BACKGROUND)
	bg.stretch_mode=TextureRect.STRETCH_SCALE
	var scrim: ColorRect=ColorRect.new()
	scrim.color=Color(0.025,0.04,0.08,0.66)
	scrim.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_place(overlay_root,scrim,"Scrim",SynergyS5Layout.VIEWPORT)
	card=_panel(overlay_root,"Card",SynergyS5Layout.to_rect(config.layout.card),"card")
	var rects: Dictionary=SynergyS5Layout.group(config,"controls")
	controls.Title=_label(card,"Title",rects.Title,34)
	_set_label(controls.Title,str(config.title),34)
	controls.Subtitle=_label(card,"Subtitle",rects.Subtitle,20,false,true)
	controls.Close=_button(card,"Close",rects.Close,22,"Close")
	controls.Close.pressed.connect(set_menu_open.bind(false))
	for t in TABS:
		var key: String="Tab"+t
		controls[key]=_button(card,key,rects[key],21,t.capitalize())
		controls[key].pressed.connect(show_tab.bind(t))
	var p: Panel=_panel(card,"Info",rects.Info,"row")
	controls.Info=p
	var ir: Dictionary=SynergyS5Layout.group(config,"info")
	info.Image=_image(p,"Image",ir.Image)
	info.Name=_label(p,"Name",ir.Name,26)
	info.Description=_label(p,"Description",ir.Description,19,true)
	var tr: Dictionary=SynergyS5Layout.group(config,"tier")
	for i in range(4):
		var key: String="Tier%d"%i
		var row: Panel=_panel(card,key,rects[key],"row")
		controls[key]=row
		var fields: Dictionary={"Panel":row}
		fields.Heading=_label(row,"Heading",tr.Heading,21,true)
		fields.Status=_label(row,"Status",tr.Status,18)
		fields.Text=_label(row,"Text",tr.Text,18,true)
		tier_cards.append(fields)
	controls.ActionsTitle=_label(card,"ActionsTitle",rects.ActionsTitle,20)
	_set_label(controls.ActionsTitle,"Actions",20)
	var er: Dictionary=SynergyS5Layout.group(config,"entry")
	for i in range(6):
		var key: String="Card%d"%i
		var row: Panel=_panel(card,key,rects[key],"row")
		controls[key]=row
		var fields: Dictionary={"Panel":row}
		fields.Image=_image(row,"Image",er.Image)
		fields.Name=_label(row,"Name",er.Name,20)
		fields.Description=_label(row,"Description",er.Description,17)
		fields.Action=_button(row,"Action",er.Action,17,"Choose")
		fields.Action.pressed.connect(_activate.bind(i))
		cards.append(fields)
	controls.Status=_label(card,"Status",rects.Status,18,false,true)
	controls.Page=_label(card,"Page",rects.Page,20)
	controls.Prev=_button(card,"Prev",rects.Prev,19,"Previous")
	controls.Next=_button(card,"Next",rects.Next,19,"Next")
	controls.PrevUnit=_button(card,"PrevUnit",rects.PrevUnit,19,"Previous Pokémon")
	controls.NextUnit=_button(card,"NextUnit",rects.NextUnit,19,"Next Pokémon")
	controls.Memory=_button(card,"Memory",rects.Memory,19,"Buy memory")
	controls.Prev.pressed.connect(change_page.bind(-1))
	controls.Next.pressed.connect(change_page.bind(1))
	controls.PrevUnit.pressed.connect(cycle_unit.bind(-1))
	controls.NextUnit.pressed.connect(cycle_unit.bind(1))
	controls.Memory.pressed.connect(_buy_memory)
	model.changed.connect(refresh)
	_attach_board()
	apply_viewport(get_viewport().get_visible_rect().size)
	refresh()

func _attach_board() -> void:
	var g=model.host()
	if g==null or g.board==null:
		return
	if is_instance_valid(board_layer) and board_layer.get_parent()==g.board:
		return
	if is_instance_valid(board_layer):
		board_layer.queue_free()
	board_layer=Control.new()
	board_layer.name="SynergyS5Board"
	board_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	board_layer.size=SynergyS5Layout.VIEWPORT.size
	g.board.add_child(board_layer)
	g.board.move_child(board_layer,0)
	board_layer.draw.connect(_draw_board)
	board_layer.queue_redraw()

func _draw_board() -> void:
	var g=model.host()
	if g==null or g.board.model.phase!=BoardModel.PHASE_PICK or not model.state.started:
		return
	var s: SideMechanicsModel=model.side()
	if model.tier("GROUND")>0:
		for i in range(24):
			var depth: int=int(s.state.depth[i])
			if depth>0:
				var tex: Texture2D=_texture(str(s.config.art.get("hole%d"%depth,config.art.HOLE)))
				if tex!=null:
					board_layer.draw_texture_rect(tex,SynergyS5Layout.board_rect(config,i),false)
	if model.tier("LIGHT")>0:
		var index: int=int(model.state.spotlight)
		var tex: Texture2D=_texture(str(config.art.LIGHT_CELL))
		var focus: Rect2=SynergyS5Layout.board_rect(config,index)
		for i in range(24):
			if i!=index and maxi(absi(i%8-index%8),absi(int(i/8)-int(index/8)))<=1:
				board_layer.draw_rect(SynergyS5Layout.board_rect(config,i),Color(1.0,0.87,0.2,0.12))
		if tex!=null:
			board_layer.draw_texture_rect(tex,focus,false)
		board_layer.draw_rect(focus,Color("#ffde55"),false,3.0)

func _entry(title: String, description: String, icon: String, action: String, kind: String, arg: Variant=null, enabled: bool=true) -> Dictionary:
	return {"name":title,"description":description,"icon":icon,"action":action,"kind":kind,"arg":arg,"enabled":enabled}

func _unit_name(id: String) -> String:
	var u: UnitData=model.unit(id)
	return u.unit_name if u!=null else "Unassigned"

func _unit_icon(u: UnitData) -> String:
	if u==null:
		return str(config.art.MEMORY_DISCS)
	var g=model.host()
	return RosterWave3Data.portrait_path_for(u.id.split("#")[0],u.stars,g.evolution_config if g!=null else {})

func _catalog_entry(s: SideMechanicsModel,id: String,desc: String,action: String,kind: String,arg: Variant,enabled: bool) -> Dictionary:
	var d: Dictionary=s.config.catalog.get(id,{})
	return _entry(str(d.get("name",id.capitalize())),desc,str(d.get("icon",config.art.MEMORY_DISCS)),action,kind,arg,enabled)

func build_entries() -> Array:
	var out: Array=[]
	var s: SideMechanicsModel=model.side()
	var ss: Dictionary=s.state
	var st: Dictionary=model.state
	var g=model.host()
	var active: bool=model.can_act()
	var u: UnitData=model.unit(selected_unit)
	var selected: bool=u!=null
	var t: int=model.tier(tab)
	if not bool(st.started):
		return []
	match tab:
		"LIGHT":
			var index: int=int(st.spotlight)
			var occupant: UnitData=g.board.model.get_unit_at(index%8,1+int(index/8)) if g!=null else null
			out.append(_entry("Spotlight · %d,%d"%[index%8+1,1+int(index/8)],occupant.unit_name if occupant!=null else "Empty cell",str(config.art.LIGHT_CELL),"Current spotlight","none",null,false))
			out.append(_entry("Move spotlight",_unit_name(selected_unit),str(config.art.LIGHT_CELL),"Move · %d gold"%int(config.light.move_cost),"spotlight",null,active and selected and u.position_y>0 and not st.spotlight_moved and (u.position_y-1)*8+u.position_x!=index and s._gold()>=int(config.light.move_cost)))
			for ally in model.owned_units(true):
				var d: int=maxi(absi(ally.position_x-index%8),absi(ally.position_y-1-int(index/8)))
				if d<=1:
					out.append(_entry(ally.unit_name,"Spotlight" if d==0 else "Adjacent ally",_unit_icon(ally),"Select","select",ally.id,true))
		"GROUND":
			var revealed: int=ss.revealed.count(true)
			out.append(_entry("Buried rewards","%d revealed · %d claimed"%[revealed,int(st.buried_claimed)],str(config.art.HOLE),"Claim all","claim",null,active and t>0 and revealed>0))
			var indices: Array=range(24)
			if selected and u.position_y>0:
				var first: int=(u.position_y-1)*8+u.position_x
				indices.erase(first)
				indices.push_front(first)
			for i in indices:
				var depth: int=int(ss.depth[i])
				var icon: String=str(s.config.art.get("hole%d"%depth,config.art.HOLE))
				var desc: String="Depth %d/5"%depth
				if ss.revealed[i]:
					var loot: Dictionary=s.config.catalog[ss.buried[i]]
					desc=str(loot.name)
					icon=str(loot.icon)
				out.append(_entry("Cell %d,%d"%[int(i)%8+1,1+int(int(i)/8)],desc,icon,"Claim" if ss.revealed[i] else ("Excavated" if depth==5 else "Dig"),"dig",int(i),active and t>0 and (bool(ss.revealed[i]) or (depth<5 and int(ss.manual_digs)<2 and s._gold()>=s.dig_cost()))))
		"FLORA":
			var unlocked: Array=s.unlocked_pots()
			for i in range(5):
				var pot: Dictionary=s.config.flowers.pots[i]
				var p: Dictionary=ss.pots[i]
				var f: Dictionary=pot.forms[int(p.stage)]
				var full: bool=int(p.stage)==pot.forms.size()-1
				var action: String="Grow" if not full else ("Harvest" if not p.harvested else "Amaze Mulch")
				out.append(_entry(str(f.name),"%s · growth %d/%d"%["Unlocked" if i in unlocked else "Locked",int(p.growth),int(s.config.flowers.growth_per_stage)],str(f.icon),action,"flower",i,active and i in unlocked and (int(ss.rich_mulch)>0 if not full else (not p.harvested or int(ss.amaze_mulch)>0))))
			out.append(_entry("Mulch","%d mulch · %d rich · %d amaze"%[int(ss.mulch),int(ss.rich_mulch),int(ss.amaze_mulch)],str(s.config.catalog.RICH_MULCH.icon),"Stock","none",null,false))
		"FAIRY":
			out.append(_catalog_entry(s,"SHINY_CHARM","%d in stock"%int(ss.charm_stock),"Equip charm","charm",null,active and selected and selected_unit not in ss.charms and (int(ss.charm_stock)>0 or s._gold()>=int(s.config.fairy.charm_cost))))
			for i in range(4):
				var choices: Array=[ss.wands[i]] if ss.wands[i]!="" else ss.wand_options[i]
				for wand in choices:
					out.append(_catalog_entry(s,str(wand),"Tier %d · %s"%[i+1,"Owned" if ss.wands[i]!="" else ("Available" if i<t else "Locked")],"Choose wand" if ss.wands[i]=="" else "Owned","wand",[i,wand],active and i<t and ss.wands[i]==""))
		"ARTIFICIAL":
			var all: Array=ss.tools.duplicate()
			for tool in ss.artificial:
				if tool not in all:
					all.append(tool)
			for tool in all:
				var owned: bool=tool in ss.tools
				out.append(_catalog_entry(s,str(tool),_unit_name(str(ss.tool_holders.get(tool,""))) if owned else "Locked","Equip" if owned else "Buy & equip","tool",tool,active and selected and (owned or s._gold()>=int(s.config.fairy.tool_cost))))
		"GOURMET":
			for id in st.chefs:
				out.append(_entry(_unit_name(id),str(s.config.catalog.get(s.chef_dish(id),{}).get("name","Dish")),str(config.art.CHEF_HAT),"Chef","none",null,false))
			out.append(_entry("Chef Hat",_unit_name(selected_unit),str(config.art.CHEF_HAT),"Assign chef","chef",null,active and selected and u.position_y>0 and model.has_type(u,"GOURMET") and t>0))
			var keys: Array=ss.pantry.keys()
			keys.sort()
			for dish in keys:
				out.append(_catalog_entry(s,str(dish),"Stock: %d"%int(ss.pantry[dish]),"Feed","dish",dish,active and selected))
		"STELLAR":
			out.append(_entry("Stellar tier %d"%t,"Strengthens other synergies",str(config.art.STELLAR_SHARD),"Tier","none",null,false))
			var c: Dictionary=model.counts()
			var tt: Dictionary=model.tiers()
			var keys: Array=c.keys()
			keys.sort()
			for key in keys:
				if key!="STELLAR" and int(tt.get(key,0))>0:
					out.append(_entry(str(key).capitalize(),"%d units · tier %d"%[int(c[key]),int(tt[key])],"res://assets/types/%s.png"%key,"Open tab" if key in TABS else "Active","tab",key,key in TABS))
		"NORMAL":
			var silk: int=-1
			for i in range(st.scarves.size()):
				var scarf: Dictionary=st.scarves[i]
				if scarf.item=="SILK_SCARF" and silk<0:
					silk=i
				out.append(_entry(str(config.normal.scarves[scarf.item].name),_unit_name(str(scarf.holder)),str(config.art[scarf.item]),"Equip scarf","scarf",i,active and selected))
			if silk>=0:
				for key in config.normal.scarves:
					if key!="SILK_SCARF":
						var d: Dictionary=config.normal.scarves[key]
						out.append(_entry(str(d.name),str(d.description),str(config.art[key]),"Craft · %d gold"%int(config.normal.craft_cost),"craft",[silk,key],active and s._gold()>=int(config.normal.craft_cost)))
			else:
				out.append(_entry("Silk Scarf","Reach another Normal tier",str(config.art.SILK_SCARF),"Locked","none",null,false))
		"GRASS":
			if g==null or not g.berries_on:
				out.append(_entry("Berry trees","Berries are disabled.",str(config.art.BERRY),"Disabled","none",null,false))
			else:
				var grass: int=g.berry_grass_count()
				for i in range(g.berries.tree_types.size()):
					var berry: String=g.berries.berry_of(i,grass)
					var unlock: bool=g.berries.is_unlocked(i,grass)
					out.append(_entry(berry.replace("_"," ").capitalize(),"%s · stage %d"%["Unlocked" if unlock else "Locked",int(g.berries.stages[i])],"res://assets/berries/%s.png"%berry,"Pick berry","pick_berry",i,active and g.berries.can_pick(i,grass)))
				for i in range(g.berries.pouch.size()):
					var berry: String=str(g.berries.pouch[i])
					out.append(_entry(berry.replace("_"," ").capitalize(),"Pouch · slot %d"%(i+1),"res://assets/berries/%s.png"%berry,"Feed berry","feed_berry",i,active and selected))
		"BABY":
			if g==null or not g.eggs_on:
				out.append(_entry("Eggs","Eggs are disabled.",str(config.art.EGG),"Disabled","none",null,false))
			else:
				var keys: Array=g.eggs.eggs.keys()
				keys.sort()
				for id in keys:
					var egg: Dictionary=g.eggs.eggs[id]
					out.append(_entry("Golden egg" if egg.golden else "Egg","%d rounds remaining"%g.eggs.rounds_left(id,t),str(config.art.EGG),"Incubating","none",null,false))
				out.append(_entry("Baby synergy","%d babies · tier %d"%[model.type_count("BABY"),t],str(config.art.EGG),"After defeats","none",null,false))
	return out

func page_count() -> int:
	return maxi(1,ceili(entries.size()/6.0))

func change_page(delta: int) -> void:
	page=clampi(page+delta,0,page_count()-1)
	refresh()

func _set_label(l: Label,value: String,base_size: int) -> void:
	var target: Vector2=l.get_meta("layout_size",l.size)
	l.text=value
	for fs in range(base_size,15,-1):
		l.add_theme_font_override("font",_font(fs))
		l.add_theme_font_size_override("font_size",fs)
		l.size=Vector2(target.x,0)
		l.size=target
		if SynergyS5Layout._text_fits(l) and l.size.y<=target.y+0.1:
			break
	l.size=target

func _set_button(b: Button,value: String,base_size: int) -> void:
	var target: Vector2=b.get_meta("layout_size",b.size)
	b.text=value
	for fs in range(base_size,15,-1):
		b.add_theme_font_override("font",_font(fs))
		b.add_theme_font_size_override("font_size",fs)
		b.size=target
		if SynergyS5Layout._text_fits(b):
			break

func refresh() -> void:
	if overlay_root==null:
		return
	_ensure_selection()
	_attach_board()
	var g=model.host()
	if is_instance_valid(board_layer):
		board_layer.visible=g!=null and not model.menu_open and not model.in_menu() and g.board.model.phase==BoardModel.PHASE_PICK
		board_layer.queue_redraw()
	overlay_root.visible=model.menu_open
	hud_root.visible=not model.menu_open and can_open()
	var tt: Dictionary=model.tiers()
	var count_active: int=0
	for t in TABS:
		if int(tt.get(t,0))>0:
			count_active+=1
	_set_label(hud_badge,"%d active"%count_active,17)
	entries=build_entries()
	page=clampi(page,0,page_count()-1)
	if not model.menu_open:
		return
	for t in TABS:
		var b: Button=controls["Tab"+t]
		_style_button(b,t==tab)
		_set_button(b,"%s · Tier %d"%[str(config.synergies[t].name),int(tt[t])],21)
	var d: Dictionary=config.synergies[tab]
	var t: int=int(tt[tab])
	_set_label(controls.Subtitle,"Stage %d   ·   %d gold   ·   %s"%[int(model.state.stage),model.side()._gold(),_unit_name(selected_unit)],20)
	_set_label(info.Name,"%s · %d Pokémon"%[str(d.name),model.type_count(tab)],26)
	info.Image.texture=_texture(str(d.icon))
	_set_label(info.Description,str(d.description),19)
	for i in range(4):
		var fields: Dictionary=tier_cards[i]
		fields.Panel.visible=i<d.tiers.size()
		if not fields.Panel.visible:
			continue
		var entry: Dictionary=d.tiers[i]
		var current: bool=t==i+1
		fields.Panel.add_theme_stylebox_override("panel",HudStyle.style(_color("active" if current else "row"),_color("border"),2,12))
		_set_label(fields.Heading,"(%d) %s"%[int(entry.threshold),str(entry.name)],21)
		_set_label(fields.Status,"Active" if current else ("Reached" if t>i+1 else "Locked"),18)
		_set_label(fields.Text,str(entry.text),18)
	for i in range(6):
		var fields: Dictionary=cards[i]
		var n: int=page*6+i
		fields.Panel.visible=n<entries.size()
		if n>=entries.size():
			continue
		var entry: Dictionary=entries[n]
		fields.Image.texture=_texture(str(entry.icon))
		_set_label(fields.Name,str(entry.name),20)
		_set_label(fields.Description,str(entry.description),17)
		_set_button(fields.Action,str(entry.action),17)
		fields.Action.disabled=not bool(entry.enabled)
	_set_label(controls.Page,"%d / %d"%[page+1,page_count()],20)
	controls.Prev.disabled=page<=0
	controls.Next.disabled=page>=page_count()-1
	controls.PrevUnit.disabled=model.owned_units().size()<2
	controls.NextUnit.disabled=controls.PrevUnit.disabled
	_set_button(controls.Memory,"Buy %s memory · %d gold"%[str(d.name),int(config.memory.cost)],19)
	var u: UnitData=model.unit(selected_unit)
	controls.Memory.disabled=not model.can_act() or u==null or model.has_type(u,tab) or model.side()._gold()<int(config.memory.cost)
	_set_label(controls.Status,model.status_message,18)

func _buy_memory() -> void:
	model.give_memory(selected_unit,tab)
	refresh()

func _activate(index: int) -> void:
	var n: int=page*6+index
	if n<0 or n>=entries.size() or not bool(entries[n].enabled):
		return
	var d: Dictionary=entries[n]
	match d.kind:
		"spotlight": model.spotlight_unit(selected_unit)
		"select": selected_unit=str(d.arg)
		"claim": model.claim_buried()
		"dig": model.dig(int(d.arg))
		"flower": model.flower(int(d.arg))
		"wand": model.choose_wand(int(d.arg[0]),str(d.arg[1]))
		"charm": model.give_charm(selected_unit)
		"tool": model.equip_tool(selected_unit,str(d.arg))
		"chef": model.assign_chef(selected_unit)
		"dish": model.side().feed(selected_unit,str(d.arg))
		"tab": show_tab(str(d.arg))
		"scarf": model.equip_scarf(int(d.arg),selected_unit)
		"craft": model.craft_scarf(int(d.arg[0]),str(d.arg[1]))
		"pick_berry": model.pick_berry(int(d.arg))
		"feed_berry":
			var g=model.host()
			if g!=null:
				g.berry_selected=int(d.arg)
				model.feed_berry(selected_unit)
	refresh()

func _process(_delta: float) -> void:
	var viewport: Vector2=get_viewport().get_visible_rect().size
	if viewport!=_viewport_size:
		apply_viewport(viewport)
	if not model.menu_open:
		hud_root.visible=can_open()
		var count_active: int=0
		var tt: Dictionary=model.tiers()
		for t in TABS:
			if int(tt.get(t,0))>0:
				count_active+=1
		_set_label(hud_badge,"%d active"%count_active,17)
		_attach_board()
		if is_instance_valid(board_layer):
			var g=model.host()
			board_layer.visible=g!=null and not model.in_menu() and g.board.model.phase==BoardModel.PHASE_PICK
			board_layer.queue_redraw()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed and event.keycode==KEY_Y and (model.menu_open or can_open()):
		set_menu_open(not model.menu_open)
		get_viewport().set_input_as_handled()
	elif model.menu_open:
		match event.keycode:
			KEY_ESCAPE: set_menu_open(false)
			KEY_LEFT: change_page(-1)
			KEY_RIGHT: change_page(1)
			KEY_TAB: show_tab(TABS[(TABS.find(tab)+1)%TABS.size()])
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6: _activate(int(event.keycode)-KEY_1)
			_: return
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if model!=null:
		model.menu_open=false
	_resume()
	if is_instance_valid(board_layer) and not board_layer.is_queued_for_deletion():
		board_layer.queue_free()
	var g=model.host() if model!=null else null
	if is_instance_valid(g) and not g.is_queued_for_deletion() and g.stage_timer!=null:
		g.stage_timer.set_paused("synergy_s5",false)
