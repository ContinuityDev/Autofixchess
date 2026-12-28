extends CanvasLayer
class_name TownEncountersOverlay
signal opened
signal closed
const TABS: Array[String] = ["gifts","town","wanderers","supplies","guide"]
const TAB_NAMES: Array[String] = ["Gift Shop","Town","Wanderers","Supplies","Guide"]
const TAB_KEYS: Array[String] = ["TabGifts","TabTown","TabWanderers","TabSupplies","TabGuide"]

var config: Dictionary = {}
var model: TownEncountersModel
var hud_root: Control
var overlay_root: Control
var card: Panel
var hud_button: Button
var controls: Dictionary = {}
var info: Dictionary = {}
var cards: Array = []
var tab: String = "gifts"
var page: int = 0
var entries: Array = []
var _fonts: Dictionary = {}
var _textures: Dictionary = {}
var _hidden_layers: Array = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _suspended: bool = false
var _viewport_size: Vector2 = Vector2(1920,1080)
var _event_key: String = ""

func _init(p_config: Dictionary = {}, p_model: TownEncountersModel = null) -> void:
	config = TownEncountersData.load_config() if p_config.is_empty() else p_config
	model = p_model if p_model != null else TownEncountersModel.new(config)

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
	if not TownEncountersData.safe_art(path):
		return null
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

func _ready() -> void:
	name = "TownEncountersOverlay"
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud_root = Control.new()
	hud_root.name = "TownHUD"
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)
	hud_button = _button(hud_root,"TownButton",TownEncountersLayout.to_rect(config.layout.hud),20,"Town · Ctrl+T")
	hud_button.pressed.connect(set_menu_open.bind(true))
	overlay_root = Control.new()
	overlay_root.name = "TownEncountersRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	var background: TextureRect = _image(overlay_root,"Background",TownEncountersLayout.VIEWPORT)
	background.texture = _texture(TownEncountersData.BACKGROUND)
	background.stretch_mode = TextureRect.STRETCH_SCALE
	var scrim: ColorRect = ColorRect.new()
	scrim.color = Color(0.025,0.04,0.08,0.66)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(overlay_root,scrim,"Scrim",TownEncountersLayout.VIEWPORT)
	card = _panel(overlay_root,"Card",TownEncountersLayout.to_rect(config.layout.card),"card")
	var rects: Dictionary = TownEncountersLayout.group(config,"controls")
	controls.Title = _label(card,"Title",rects.Title,34)
	controls.Title.text = str(config.title)
	controls.Subtitle = _label(card,"Subtitle",rects.Subtitle,20,false,true)
	controls.Close = _button(card,"Close",rects.Close,22,"Close")
	controls.Close.pressed.connect(set_menu_open.bind(false))
	for i in range(TABS.size()):
		var key: String = TAB_KEYS[i]
		controls[key] = _button(card,key,rects[key],22,TAB_NAMES[i])
		controls[key].pressed.connect(show_tab.bind(TABS[i]))
	var p: Panel = _panel(card,"Info",rects.Info,"row")
	controls.Info = p
	var ir: Dictionary = TownEncountersLayout.group(config,"info")
	info.Image = _image(p,"Image",ir.Image)
	info.Name = _label(p,"Name",ir.Name,25,true)
	info.Description = _label(p,"Description",ir.Description,19,true)
	info.Details = _label(p,"Details",ir.Details,17,true,true)
	var offer_rects: Dictionary = TownEncountersLayout.group(config,"offer")
	for i in range(3):
		var key: String = "Card%d" % i
		var row: Panel = _panel(card,key,rects[key],"row")
		controls[key] = row
		var fields: Dictionary = {"Panel":row}
		fields.Image = _image(row,"Image",offer_rects.Image)
		fields.Name = _label(row,"Name",offer_rects.Name,25,true)
		fields.Description = _label(row,"Description",offer_rects.Description,20,true)
		fields.Action = _button(row,"Action",offer_rects.Action,20,"Choose")
		fields.Action.pressed.connect(_activate.bind(i))
		cards.append(fields)
	controls.Status = _label(card,"Status",rects.Status,18,false,true)
	controls.Page = _label(card,"Page",rects.Page,20)
	controls.Prev = _button(card,"Prev",rects.Prev,20,"Previous")
	controls.Next = _button(card,"Next",rects.Next,20,"Next")
	controls.Secondary = _button(card,"Secondary",rects.Secondary,20,"Skip")
	controls.Tertiary = _button(card,"Tertiary",rects.Tertiary,20,"Close")
	controls.Prev.pressed.connect(change_page.bind(-1))
	controls.Next.pressed.connect(change_page.bind(1))
	controls.Secondary.pressed.connect(_secondary)
	controls.Tertiary.pressed.connect(set_menu_open.bind(false))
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
			root.size = TownEncountersLayout.VIEWPORT.size
			root.scale = viewport/TownEncountersLayout.VIEWPORT.size

func can_open() -> bool:
	if model == null or model.in_menu():
		return false
	var g = model.host()
	if g == null:
		return true
	if g._game_over_visible() or g._lobby_ended():
		return false
	for modal in [g.pause_menu,g.local_save,g.bot_editor,g.team_planner,g.special_rules]:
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
			_hidden_layers.append({"node":weakref(child),"visible":child.visible})
			child.hide()

func _resume() -> void:
	for entry in _hidden_layers:
		var node = entry.node.get_ref()
		if is_instance_valid(node):
			node.visible = bool(entry.visible)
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

func town_sections() -> Array:
	var result: Array = []
	for k in ["encounter","portal","carousel","travel"]:
		if not model.state[k].is_empty():
			result.append(k)
	return result

func show_tab(value: String) -> void:
	if value not in TABS:
		return
	tab = value
	page = 0
	refresh()

func guide_entries() -> Array:
	var out: Array = []
	for tier in config.gift_tiers:
		for id in tier:
			out.append(TownEncountersData.offer("gift",str(id),int(config.gifts[id].price)))
	for id in config.encounter_order:
		out.append(TownEncountersData.offer("claim",str(id),int(config.encounters[id].price)))
	return out

func _supply(id: String, title: String, description: String, art: String, action: String, enabled: bool) -> Dictionary:
	return {"kind":"supply","id":id,"name":title,"description":description,"icon":config.art[art],"action":action,"enabled":enabled}

func _supplies() -> Array:
	var s: Dictionary = model.state
	var g = model.host()
	return [
		_supply("reroll","Free rerolls: %d" % int(s.free_rerolls),"Use a free shop refresh. Normal refresh costs apply when none remain.","reroll","Refresh",g != null and g.shop.can_refresh()),
		_supply("exchange","Exchange tickets: %d" % int(s.tickets.exchange),"Replace the selected item with another of the same kind.","exchange","Exchange",int(s.tickets.exchange)>0 and model.ticket_target("exchange")>=0),
		_supply("recycle","Recycle tickets: %d" % int(s.tickets.recycle),"Return a completed item to its recipe components.","recycle","Recycle",int(s.tickets.recycle)>0 and model.ticket_target("recycle")>=0),
		_supply("passport","Travel passes: %d" % int(s.tickets.passport),"Choose another region without receiving a Pokémon.","passport","Travel",int(s.tickets.passport)>0),
		_supply("shards","Unown shards: %d" % int(s.shards),"Exchange %d shards for %d gold." % [int(config.shard_exchange.cost),int(config.shard_exchange.gold)],"shards","Exchange shards",int(s.shards)>=int(config.shard_exchange.cost)),
		_supply("pending","Waiting rewards: %d" % model.pending_count(),"Rewards wait here until a bench or inventory slot becomes available.","gift","Retry delivery",model.pending_count()>0)
	]

func page_count() -> int:
	match tab:
		"town": return maxi(1,town_sections().size())
		"guide": return maxi(1,ceili(float(guide_entries().size())/3.0))
		"wanderers": return maxi(1,ceili(float(model.visible_wanderers().size())/3.0))
		"supplies": return 2
	return 1

func change_page(delta: int) -> void:
	page = clampi(page+delta,0,page_count()-1)
	refresh()

func _wanderer_entry(w: Dictionary) -> Dictionary:
	var title: String = TownEncountersData.unit_name(config,str(w.species))
	if not config.units.has(w.species):
		title = str(w.species).capitalize()
	var icon: String = str(config.wanderers.art.get(w.species,TownEncountersData.unit_icon(config,str(w.species))))
	var description: String = ""
	var action: String = "Interact"
	match str(w.type):
		"CATCHABLE":
			description = "Catch this Pokémon for your team."
			action = "Catch"
		"UNOWN":
			description = "Collect %d shards." % int(config.wanderers.shiny_unown_shards if w.shiny else config.wanderers.unown_shards)
			if w.shiny:
				title = "Shiny "+title
			action = "Collect"
		"UNOWN_SPELL": description = "Grant your team 30 shield in the next fight."
		"OUTLAW": description = "Catch Drowzee for 10 gold."
		"DIALOG": description = str(w.data)
	return {"kind":"wanderer","id":w.id,"name":title,"description":description,"icon":icon,"action":action}

func _set_label(l: Label, value: String, rect: Rect2) -> void:
	l.text = value
	l.size = rect.size

func refresh() -> void:
	if not is_instance_valid(card):
		return
	var s: Dictionary = model.state
	var count: int = model.visible_wanderers().size()
	for k in TownEncountersData.EVENTS:
		if not s[k].is_empty() and not bool(s[k].resolved):
			count += 1
	hud_button.visible = not model.menu_open and can_open()
	hud_button.text = "Town (%d) · Ctrl+T" % count
	overlay_root.visible = model.menu_open
	if not model.menu_open:
		return
	page = clampi(page,0,page_count()-1)
	entries = []
	_event_key = ""
	var title: String = TAB_NAMES[TABS.find(tab)]
	var desc: String = ""
	var image: String = str(config.art.gift)
	var details: String = "Stage %d\n%d waiting rewards" % [int(s.stage),model.pending_count()]
	match tab:
		"gifts":
			_event_key = "gift"
			desc = "Choose one gift from the three offers, or skip. Gift shops appear at stages 16, 18, 21 and 23."
		"town":
			var sections: Array = town_sections()
			if not sections.is_empty():
				_event_key = str(sections[page])
			desc = "Choose an encounter reward, a destination, or an item."
		"wanderers":
			desc = "Wanderers arrive during preparation. Collect rewards before the next round."
			image = str(config.art.shards)
			for w in model.visible_wanderers().slice(page*3,page*3+3):
				entries.append(_wanderer_entry(w))
		"supplies":
			desc = "Use tickets, exchange shards, refresh the shop, or retry waiting rewards."
			image = str(config.art.passport)
			entries = _supplies().slice(page*3,page*3+3)
		"guide":
			desc = "Browse the 26 gifts and 31 encounters. This guide does not grant rewards."
			entries = guide_entries().slice(page*3,page*3+3)
	var resolved: bool = false
	if not _event_key.is_empty():
		var event: Dictionary = s[_event_key]
		if not event.is_empty():
			entries = event.offers.duplicate(true)
			resolved = bool(event.resolved)
			if _event_key == "encounter":
				var d: Dictionary = config.encounters[event.id]
				title = str(d.name)
				desc = str(d.description)
				image = str(d.icon)
			elif _event_key == "portal":
				title = "Region portals"
				desc = "Travel to a new region and receive a Pokémon matching its types."
			elif _event_key == "travel":
				title = "Travel pass"
				desc = "Choose a new region with your passport."
			elif _event_key == "carousel":
				title = "Item carousel"
				desc = "Choose a free component."
			if resolved:
				details += "\nOffer resolved"
		else:
			details += "\nNo offer at this stage"
	var ir: Dictionary = TownEncountersLayout.group(config,"info")
	info.Image.texture = _texture(image)
	_set_label(info.Name,title,ir.Name)
	_set_label(info.Description,desc,ir.Description)
	_set_label(info.Details,details,ir.Details)
	var offer_rects: Dictionary = TownEncountersLayout.group(config,"offer")
	var g = model.host()
	for i in range(3):
		var fields: Dictionary = cards[i]
		fields.Panel.visible = i < entries.size()
		if i >= entries.size():
			continue
		var o: Dictionary = entries[i]
		var d: Dictionary = o if o.kind in ["supply","wanderer"] else TownEncountersData.describe(config,o)
		fields.Image.texture = _texture(str(d.get("icon","")))
		_set_label(fields.Name,str(d.get("name","")),offer_rects.Name)
		_set_label(fields.Description,str(d.get("description","")),offer_rects.Description)
		var price: int = int(o.get("price",0))
		fields.Action.text = str(o.get("action","Choose" if price == 0 else "Buy · %d gold" % price))
		fields.Action.disabled = tab == "guide" or resolved or not model.can_act() or not bool(o.get("enabled",true)) or (g != null and int(g.board.model.gold)<price)
		if tab == "guide":
			fields.Action.text = "%d gold" % price if price>0 else "Free"
		elif resolved:
			fields.Action.text = "Resolved"
	for i in range(TABS.size()):
		_style_button(controls[TAB_KEYS[i]],TABS[i] == tab)
	controls.Subtitle.text = "Stage %d · %s" % [int(s.stage),"Preparation" if model.can_act() else "Combat — view only"]
	controls.Status.text = model.status_message if not model.status_message.is_empty() else "Ctrl+T / Esc: close · Left / Right: page · Tab: switch · 1–3: choose"
	controls.Page.text = "%d / %d" % [page+1,page_count()]
	controls.Prev.disabled = page<=0
	controls.Next.disabled = page+1>=page_count()
	controls.Secondary.text = "Decline offer" if not _event_key.is_empty() else "Retry waiting rewards"
	controls.Secondary.disabled = not model.can_act() or (not _event_key.is_empty() and (s[_event_key].is_empty() or resolved))
	controls.Tertiary.text = "Close"

func _activate(index: int) -> void:
	if index < 0 or index >= entries.size() or cards[index].Action.disabled:
		return
	var e: Dictionary = entries[index]
	if tab == "wanderers":
		model.interact(str(e.id))
	elif tab == "supplies":
		match str(e.id):
			"reroll": model.reroll()
			"shards": model.exchange_shards()
			"pending": model.retry_pending()
			_:
				if model.use_ticket(str(e.id)) and e.id == "passport":
					show_tab("town")
					page = maxi(0,town_sections().size()-1)
	elif not _event_key.is_empty():
		model.choose(_event_key,index)
	refresh()

func _secondary() -> void:
	if not _event_key.is_empty():
		model.decline(_event_key)
	else:
		model.retry_pending()
	refresh()

func _process(_delta: float) -> void:
	if not is_instance_valid(hud_root):
		return
	var v: Vector2 = get_viewport().get_visible_rect().size
	if v != _viewport_size:
		apply_viewport(v)
	hud_button.visible = not model.menu_open and can_open()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed and event.keycode == KEY_T and (model.menu_open or can_open()):
		set_menu_open(not model.menu_open)
		get_viewport().set_input_as_handled()
		return
	if not model.menu_open:
		return
	match event.keycode:
		KEY_ESCAPE: set_menu_open(false)
		KEY_LEFT: change_page(-1)
		KEY_RIGHT: change_page(1)
		KEY_TAB: show_tab(TABS[(TABS.find(tab)+1)%TABS.size()])
		KEY_1,KEY_2,KEY_3: _activate(event.keycode-KEY_1)
	get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if model != null:
		model.menu_open = false
	_resume()
	var g = model.host() if model != null else null
	if is_instance_valid(g) and not g.is_queued_for_deletion() and g.stage_timer != null:
		g.stage_timer.set_paused("town_encounters",false)
