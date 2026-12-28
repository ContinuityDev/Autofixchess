extends CanvasLayer
class_name SideMechanicsOverlay
signal opened
signal closed
const TABS: Array[String] = ["dojo","flowers","digging","treasure","cooking","fairy"]
const TAB_NAMES: Array[String] = ["Dojo","Flower Pots","Digging","Treasure Box","Cooking","Fairy Wands"]
const TAB_KEYS: Array[String] = ["TabDojo","TabFlowers","TabDigging","TabTreasure","TabCooking","TabFairy"]

var config: Dictionary = {}
var model: SideMechanicsModel
var hud_root: Control
var overlay_root: Control
var card: Panel
var hud_button: Button
var controls: Dictionary = {}
var info: Dictionary = {}
var cards: Array = []
var tab: String = "dojo"
var selected_unit: String = ""
var page: int = 0
var entries: Array = []
var _fonts: Dictionary = {}
var _textures: Dictionary = {}
var _hidden_layers: Array = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _suspended: bool = false
var _viewport_size: Vector2 = Vector2(1920,1080)
var _event_key: String = ""

func _init(p_config: Dictionary = {}, p_model: SideMechanicsModel = null) -> void:
	config = SideMechanicsData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else SideMechanicsModel.new(config)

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
	if not SideMechanicsData.safe_art(path):
		return null
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

func _ready() -> void:
	name = "SideMechanicsOverlay"
	layer = 56
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud_root = Control.new()
	hud_root.name = "SideMechanicsHUD"
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)
	hud_button = _button(hud_root,"SideMechanicsButton",SideMechanicsLayout.to_rect(config.layout.hud),18,"Extras\nCtrl+G")
	hud_button.pressed.connect(set_menu_open.bind(true))
	overlay_root = Control.new()
	overlay_root.name = "SideMechanicsRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	var background: TextureRect = _image(overlay_root,"Background",SideMechanicsLayout.VIEWPORT)
	background.texture = _texture(SideMechanicsData.BACKGROUND)
	background.stretch_mode = TextureRect.STRETCH_SCALE
	var scrim: ColorRect = ColorRect.new()
	scrim.color = Color(0.025,0.04,0.08,0.66)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(overlay_root,scrim,"Scrim",SideMechanicsLayout.VIEWPORT)
	card = _panel(overlay_root,"Card",SideMechanicsLayout.to_rect(config.layout.card),"card")
	var rects: Dictionary = SideMechanicsLayout.group(config,"controls")
	controls.Title = _label(card,"Title",rects.Title,34)
	_set_label(controls.Title,str(config.title),34)
	controls.Subtitle = _label(card,"Subtitle",rects.Subtitle,20,false,true)
	controls.Close = _button(card,"Close",rects.Close,22,"Close")
	controls.Close.pressed.connect(set_menu_open.bind(false))
	for i in range(TABS.size()):
		var key: String = TAB_KEYS[i]
		controls[key] = _button(card,key,rects[key],22,TAB_NAMES[i])
		controls[key].pressed.connect(show_tab.bind(TABS[i]))
	var p: Panel = _panel(card,"Info",rects.Info,"row")
	controls.Info = p
	var ir: Dictionary = SideMechanicsLayout.group(config,"info")
	info.Image = _image(p,"Image",ir.Image)
	info.Name = _label(p,"Name",ir.Name,25,true)
	info.Description = _label(p,"Description",ir.Description,19,true)
	info.Details = _label(p,"Details",ir.Details,18,true,true)
	var offer_rects: Dictionary = SideMechanicsLayout.group(config,"entry")
	for i in range(6):
		var key: String = "Card%d" % i
		var row: Panel = _panel(card,key,rects[key],"row")
		controls[key] = row
		var fields: Dictionary = {"Panel":row}
		fields.Image = _image(row,"Image",offer_rects.Image)
		fields.Name = _label(row,"Name",offer_rects.Name,22,true)
		fields.Description = _label(row,"Description",offer_rects.Description,18,true)
		fields.Action = _button(row,"Action",offer_rects.Action,19,"Choose")
		fields.Action.pressed.connect(_activate.bind(i))
		cards.append(fields)
	controls.Status = _label(card,"Status",rects.Status,18,false,true)
	controls.Page = _label(card,"Page",rects.Page,20)
	controls.Prev = _button(card,"Prev",rects.Prev,20,"Previous")
	controls.Next = _button(card,"Next",rects.Next,20,"Next")
	controls.PrevUnit = _button(card,"PrevUnit",rects.PrevUnit,20,"Previous Pokémon")
	controls.NextUnit = _button(card,"NextUnit",rects.NextUnit,20,"Next Pokémon")
	controls.Claim = _button(card,"Claim",rects.Claim,20,"Claim rewards")
	controls.Prev.pressed.connect(change_page.bind(-1))
	controls.Next.pressed.connect(change_page.bind(1))
	controls.PrevUnit.pressed.connect(cycle_unit.bind(-1))
	controls.NextUnit.pressed.connect(cycle_unit.bind(1))
	controls.Claim.pressed.connect(_claim)
	model.changed.connect(refresh)
	apply_viewport(get_viewport().get_visible_rect().size)
	overlay_root.visible = model.menu_open
	refresh()

func apply_viewport(viewport: Vector2) -> void:
	if viewport.x <= 0 or viewport.y <= 0:
		return
	_viewport_size = viewport
	for root in [hud_root,overlay_root]:
		if root != null:
			root.size = SideMechanicsLayout.VIEWPORT.size
			root.scale = viewport/SideMechanicsLayout.VIEWPORT.size

func can_open() -> bool:
	if model == null or model.in_menu() or not model.state.started:
		return false
	var g = model.host()
	if g == null:
		return true
	if g._game_over_visible() or g._lobby_ended():
		return false
	for modal in [g.pause_menu,g.local_save,g.bot_editor,g.team_planner,g.special_rules,g.town_encounters]:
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

func _entry(title: String, description: String, icon: String, action: String, kind: String, arg: Variant = null, enabled: bool = true) -> Dictionary:
	return {"name":title,"description":description,"icon":icon,"action":action,"kind":kind,"arg":arg,"enabled":enabled}

func _price(cost: int) -> String:
	return "Free" if cost==0 else "%d gold"%cost

func _item_entry(id: String, action: String, kind: String, arg: Variant = null, enabled: bool = true, suffix: String = "") -> Dictionary:
	var d: Dictionary = config.catalog[id]
	return _entry(str(d.name)+suffix,str(d.description),str(d.icon),action,kind,id if arg==null else arg,enabled)

func build_entries() -> Array:
	var s: Dictionary = model.state
	var out: Array = []
	var active: bool = model.can_act()
	var selected: bool = model.unit(selected_unit)!=null
	var g = model.host()
	if tab=="dojo":
		for i in range(3):
			var t: Dictionary = config.dojo.tiers[i]
			var ticket: Dictionary = config.catalog[t.ticket]
			var cost: String = "Use ticket" if int(s.tickets[i])>0 else _price(int(t.cost))
			out.append(_entry(str(ticket.name),"%s\n%d rounds · stage %d+\nTickets: %d" % [SideMechanicsData.bonus_text(t.bonus),model.training_duration(),int(t.stage),int(s.tickets[i])],str(ticket.icon),"Train · "+cost,"train",i,active and selected and s.training.is_empty() and int(s.stage)>=int(t.stage) and (int(s.tickets[i])>0 or model._gold()>=int(t.cost))))
		var tr: Dictionary = s.training
		out.append(_entry("Training slot","Available" if tr.is_empty() else "%s · %d rounds remaining" % [str(tr.unit),int(tr.remaining)],str(config.art.dojo),"Training","none",null,false))
	elif tab=="flowers":
		var unlocked: Array = model.unlocked_pots()
		for i in range(5):
			var p: Dictionary = s.pots[i]
			var pot: Dictionary = config.flowers.pots[i]
			var f: Dictionary = pot.forms[int(p.stage)]
			var full: bool = int(p.stage)==pot.forms.size()-1
			var action: String = "Grow · Rich Mulch" if not full else ("Harvest" if not p.harvested else "Apply Amaze Mulch")
			var enabled: bool = active and i in unlocked and (int(s.rich_mulch)>0 if not full else (not p.harvested or int(s.amaze_mulch)>0))
			out.append(_entry("%s · %s" % [str(pot.color).capitalize(),str(f.name)],"%s · form %d/%d\nGrowth: %d/%d · Amaze: %d" % ["Unlocked" if i in unlocked else "Locked",int(p.stage)+1,pot.forms.size(),int(p.growth),int(config.flowers.growth_per_stage),int(p.amaze)],str(f.icon),action,"flower",i,enabled))
		out.append(_entry("Mulch stock","Mulch: %d/%d\nRich: %d · Amaze: %d" % [int(s.mulch),int(config.flowers.mulch_caps[int(s.mulch_level)]),int(s.rich_mulch),int(s.amaze_mulch)],str(config.catalog.RICH_MULCH.icon),"Collected after fights","none",null,false))
	elif tab=="digging":
		for i in range(24):
			var u: UnitData = g.board.model.get_unit_at(i%8,1+int(i/8)) if g!=null else null
			var name_text: String = "Cell %d · %d" % [i%8+1,1+int(i/8)]
			var desc: String = "Depth %d/%d\n%s" % [int(s.depth[i]),int(config.buried.max_depth),u.unit_name if u!=null else "Empty cell"]
			var icon: String = str(config.art.get("hole%d"%int(s.depth[i]),config.art.ground))
			if bool(s.revealed[i]):
				var loot: Dictionary = config.catalog[s.buried[i]]
				desc += "\n"+str(loot.name)
				icon=str(loot.icon)
			var done: bool = int(s.depth[i])>=int(config.buried.max_depth)
			out.append(_entry(name_text,desc,icon,"Claim" if s.revealed[i] else ("Excavated" if done else "Dig · "+_price(model.dig_cost())),"dig",i,active and (s.revealed[i] or (not done and int(s.manual_digs)<2 and model._gold()>=model.dig_cost()))))
	elif tab=="treasure":
		var icon: String = str(config.art.treasure)
		out.append(_entry("Treasure boxes: %d"%int(s.boxes),"Open a box to receive a seeded reward.",icon,"Open","open_box",null,active and int(s.boxes)>0))
		out.append(_entry("Buy a treasure box","A box is also awarded every %d rounds."%int(config.treasure.interval),icon,"Buy · "+_price(int(config.treasure.cost)),"buy_box",null,active and model._gold()>=int(config.treasure.cost)))
		out.append(_entry("Last reward",model.treasure_text(s.last_treasure),icon,"Reward history","none",null,false))
		var total: int = 0
		for w in config.treasure.weights:
			total+=int(w.weight)
		var categories: Dictionary = {"gold":"10 gold","mushrooms":"Three mushrooms","sweets":"Five sweets","itemComponents":"Four components","componentsAndTickets":"Two components + two tickets","craftableItems":"Two crafted items","goldBow":"Gold Bow"}
		for w in config.treasure.weights:
			out.append(_entry(str(categories[w.id]),"Chance: %.1f%%" % (100.0*int(w.weight)/maxi(1,total)),icon,"Possible reward","none",null,false))
	elif tab=="cooking":
		var dish: String = model.chef_dish(selected_unit)
		var cost: int = model.cooking_cost(selected_unit)
		out.append(_entry("Cook",str(config.catalog.get(dish,{}).get("name","Choose a Pokémon"))+"\n%d dish(es) per round"%model.dish_count(),str(config.art.cooking),"Cook · "+_price(cost),"cook",null,active and selected and dish!="" and not s.cooked and model._gold()>=cost))
		var keys: Array = s.pantry.keys()
		keys.sort()
		for id in keys:
			out.append(_item_entry(id,"Feed","feed",id,active and selected," ×%d"%int(s.pantry[id])))
		for id in config.cooking.menu:
			out.append(_item_entry(id,"Buy · "+_price(int(config.cooking.buy_cost)),"buy_dish",id,active and model._gold()>=int(config.cooking.buy_cost)))
	elif tab=="fairy":
		for i in range(s.wand_options.size()):
			var chosen: String = str(s.wands[i])
			for id in s.wand_options[i]:
				if chosen!="" and id!=chosen:
					continue
				out.append(_item_entry(id,"Chosen" if chosen!="" else "Choose · "+_price(model.wand_cost(i)),"wand",[i,id],active and chosen=="" and model._gold()>=model.wand_cost(i)," · T%d"%(i+1)))
		out.append(_item_entry("SHINY_CHARM","Equip · "+("Use stock" if int(s.charm_stock)>0 else _price(int(config.fairy.charm_cost))),"charm",null,active and selected and selected_unit not in s.charms and (int(s.charm_stock)>0 or model._gold()>=int(config.fairy.charm_cost))))
		var tools: Array = s.tools.duplicate()
		for id in s.artificial:
			if id not in tools:
				tools.append(id)
		for id in tools:
			var holder: String = str(s.tool_holders.get(id,""))
			var action: String = "Equip" if id in s.tools else "Buy · "+_price(int(config.fairy.tool_cost))
			out.append(_item_entry(id,action,"tool",id,active and selected and (id in s.tools or model._gold()>=int(config.fairy.tool_cost))," · "+holder if holder!="" else ""))
	return out

func page_count() -> int:
	return maxi(1,ceili(entries.size()/6.0))

func change_page(delta: int) -> void:
	page=clampi(page+delta,0,page_count()-1)
	refresh()

func _set_label(l: Label, value: String, base_size: int) -> void:
	var target_size: Vector2 = l.get_meta("layout_size",l.size)
	l.text=value
	for fs in range(base_size,14,-1):
		l.add_theme_font_override("font",_font(fs))
		l.add_theme_font_size_override("font_size",fs)
		l.size=Vector2(target_size.x,0)
		l.size=target_size
		if SideMechanicsLayout._text_fits(l) and l.size.y<=target_size.y+0.1:
			break
	l.size=target_size

func refresh() -> void:
	if overlay_root==null:
		return
	_ensure_selection()
	overlay_root.visible=model.menu_open
	hud_root.visible=not model.menu_open and can_open()
	if not model.menu_open:
		return
	entries=build_entries()
	page=clampi(page,0,page_count()-1)
	var index: int = TABS.find(tab)
	for i in range(TABS.size()):
		_style_button(controls[TAB_KEYS[i]],i==index)
	var descriptions: Dictionary = {
		"dojo":"Train one Pokémon over completed fights for permanent HP, attack and ability power.",
		"flowers":"Deploy Flora or Grass to grow pots and collect mulch. Harvest mature flowers or strengthen them with Amaze Mulch.",
		"digging":"Two manual digs per round. Ground Pokémon excavate their own cells after a fight.",
		"treasure":"Collect treasure boxes every five rounds. Open one for gold, dishes, tickets or items.",
		"cooking":"Cook once per round. Buy dishes and feed Pokémon for permanent or next-fight bonuses.",
		"fairy":"Choose a wand per tier for Fairy Pokémon. Equip charms and assign Artificial tools."
	}
	_set_label(controls.Subtitle,"Stage %d   ·   %s   ·   %d gold"%[int(model.state.stage),TAB_NAMES[index],model._gold()],20)
	_set_label(info.Name,TAB_NAMES[index],25)
	info.Image.texture=_texture(str(config.art.get("ground" if tab=="digging" else tab,config.art.dojo)))
	_set_label(info.Description,str(descriptions[tab]),19)
	var u: UnitData = model.unit(selected_unit)
	var details: String = "No Pokémon selected."
	if u!=null:
		var rec: Dictionary = model.state.units.get(u.id,SideMechanicsData.unit_record())
		details="%s · %d★\n%s\nTraining XP: %d · Meals: %d"%[u.unit_name,u.stars,SideMechanicsData.bonus_text(rec.bonus),int(rec.xp),rec.meals.size()]
	_set_label(info.Details,details,18)
	for i in range(6):
		var fields: Dictionary = cards[i]
		var at: int = page*6+i
		fields.Panel.visible=at<entries.size()
		if at>=entries.size():
			continue
		var d: Dictionary = entries[at]
		fields.Image.texture=_texture(str(d.icon))
		_set_label(fields.Name,str(d.name),22)
		_set_label(fields.Description,str(d.description),18)
		fields.Action.text=str(d.action)
		fields.Action.disabled=not bool(d.enabled)
		# Keep buttons single-line and inside their fixed rectangles.
		for fs in range(19,14,-1):
			fields.Action.add_theme_font_override("font",_font(fs))
			fields.Action.add_theme_font_size_override("font_size",fs)
			fields.Action.size=SideMechanicsLayout.to_rect(config.layout.entry.Action).size
			if SideMechanicsLayout._text_fits(fields.Action):
				break
	_set_label(controls.Page,"%d / %d"%[page+1,page_count()],20)
	controls.Prev.disabled=page<=0
	controls.Next.disabled=page>=page_count()-1
	controls.PrevUnit.disabled=model.owned_units().size()<2
	controls.NextUnit.disabled=controls.PrevUnit.disabled
	controls.Claim.disabled=not model.can_act()
	_set_label(controls.Status,"%s   ·   Pending: %d"%[model.status_message,model.state.pending.size()],18)

func _activate(index: int) -> void:
	var n: int = page*6+index
	if n<0 or n>=entries.size() or not bool(entries[n].enabled):
		return
	var d: Dictionary = entries[n]
	match d.kind:
		"train": model.train(selected_unit,int(d.arg))
		"flower": model.flower_action(int(d.arg))
		"dig": model.dig(int(d.arg))
		"open_box": model.open_treasure()
		"buy_box": model.buy_treasure()
		"cook": model.cook(selected_unit)
		"feed": model.feed(selected_unit,str(d.arg))
		"buy_dish": model.buy_dish(str(d.arg))
		"wand": model.choose_wand(int(d.arg[0]),str(d.arg[1]))
		"charm": model.give_charm(selected_unit)
		"tool": model.use_tool(selected_unit,str(d.arg))
	refresh()

func _claim() -> void:
	model.claim_all()
	refresh()

func _process(_delta: float) -> void:
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	if viewport!=_viewport_size:
		apply_viewport(viewport)
	if not model.menu_open:
		hud_root.visible=can_open()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed and event.keycode==KEY_G and (model.menu_open or can_open()):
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
	var g = model.host() if model!=null else null
	if is_instance_valid(g) and not g.is_queued_for_deletion() and g.stage_timer!=null:
		g.stage_timer.set_paused("side_mechanics",false)
