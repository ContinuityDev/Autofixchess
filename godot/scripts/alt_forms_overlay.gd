extends CanvasLayer
class_name AltFormsOverlay
signal opened
signal closed
const TABS: Array[String] = ["Forms","Shiny","Emotions"]
var config: Dictionary = {}
var model: AltFormsModel
var hud_root: Control
var hud_button: Button
var hud_badge: Label
var overlay_root: Control
var card: Panel
var controls: Dictionary = {}
var roster_controls: Dictionary = {}
var option_controls: Dictionary = {}
var preview_controls: Dictionary = {}
var species_rows: Array = []
var option_cards: Array = []
var tab: String = "Forms"
var selected_species: String = "pikachu"
var roster_page: int = 0
var page: int = 0
var evolution_index: int = 0
var direction_index: int = 0
var preview: Dictionary = {}
var entries: Array = []

var _fonts: Dictionary = {}
var _textures: Dictionary = {}
var _hidden_layers: Array = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _suspended: bool = false
var _viewport_size: Vector2 = Vector2(1920,1080)
var _preview_time: float = 0.0

func _init(p_config: Dictionary = {}, p_model: AltFormsModel = null) -> void:
	config = p_config
	model = p_model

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
	if not AltFormsData.safe_art(path):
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
			root.size = AltFormsLayout.VIEWPORT.size
			root.scale = viewport/AltFormsLayout.VIEWPORT.size

func can_open() -> bool:
	if model == null or model.in_menu() or not bool(model.state.started):
		return false
	var g = model.host()
	if g == null:
		return true
	if g._game_over_visible() or g._lobby_ended():
		return false
	for modal in [g.pause_menu,g.local_save,g.bot_editor,g.team_planner,g.special_rules,g.town_encounters,g.side_mechanics,g.synergy_s5]:
		if modal != null and modal.menu_open:
			return false
	if g.after_game != null and g.after_game.summary_open:
		return false
	return not ((g.area != null and g.area.is_open()) or g.is_carousel_open() or g.is_additional_picks_open() or g.is_unique_pick_open() or (g.atlas_panel != null and g.atlas_panel.is_open()) or (g.pve_panel != null and g.pve_panel.is_open()) or (g.unit_detail != null and g.unit_detail.is_open()))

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
			child.process_mode = Node.PROCESS_MODE_DISABLED
	if g.stage_timer != null:
		g.stage_timer.set_paused("alt_forms",true)

func _resume() -> void:
	for entry in _hidden_layers:
		var node = entry.node.get_ref()
		if is_instance_valid(node):
			node.visible = bool(entry.visible)
			node.process_mode = int(entry.mode)
	_hidden_layers.clear()
	var g = model.host() if model!=null else null
	if _suspended and is_instance_valid(g) and not g.is_queued_for_deletion():
		g.process_mode = _host_mode
		if g.stage_timer != null:
			g.stage_timer.set_paused("alt_forms",false)
	_suspended = false

func set_menu_open(value: bool) -> void:
	if model==null or model.menu_open==value or (value and not can_open()):
		return
	model.menu_open = value
	if value:
		_suspend()
		opened.emit()
	else:
		clear_preview()
		_resume()
		closed.emit()
	var g = model.host()
	if is_instance_valid(g):
		g._sync_timer_pauses()
	refresh()

func species_list() -> Array:
	return config.get("species",{}).keys()

func roster_page_count() -> int:
	return maxi(1,ceili(species_list().size()/10.0))

func page_count() -> int:
	return maxi(1,ceili(build_entries().size()/10.0))

func show_tab(value: String) -> void:
	if value not in TABS:
		return
	tab = value
	page = 0
	preview.clear()
	refresh()

func select_species(species: String) -> void:
	if not config.species.has(species):
		return
	selected_species = species
	roster_page = int(species_list().find(species)/10)
	evolution_index = 0
	page = 0
	preview.clear()
	refresh()

func change_roster_page(delta: int) -> void:
	roster_page = posmod(roster_page+delta,roster_page_count())
	refresh()

func change_page(delta: int) -> void:
	page = posmod(page+delta,page_count())
	refresh()

func cycle_evolution(delta: int) -> void:
	var chain: Array = AltFormsData.evolutions(config,selected_species)
	if not chain.is_empty():
		evolution_index = posmod(evolution_index+delta,chain.size())
		refresh()

func cycle_direction(delta: int) -> void:
	direction_index = posmod(direction_index+delta,AltFormsData.DIRECTIONS.size())
	refresh()

func _base() -> String:
	var chain: Array = AltFormsData.evolutions(config,selected_species)
	return str(chain[clampi(evolution_index,0,chain.size()-1)]) if not chain.is_empty() else ""

func _form_name(form: String) -> String:
	return str(config.forms.get(form,{}).get("name",form.capitalize()))

func _entry(kind: String, value: String, label: String, description: String, form: String, shiny: bool, emotion: String, base: String = "") -> Dictionary:
	var out: Dictionary = {"kind":kind,"value":value,"name":label,"description":description,"form":form,"shiny":shiny,"emotion":emotion}
	if kind=="form":
		out.base = base
	return out

func _owned_natural(species: String) -> bool:
	for record in model.state.units.values():
		if str(record.species)==species:
			return bool(record.natural_shiny)
	return false

func build_entries() -> Array:
	var out: Array = []
	var base: String = _base()
	if base.is_empty():
		return out
	var v: Dictionary = model.custom(selected_species)
	var shiny: bool = model.effective_shiny(str(v.shiny),_owned_natural(selected_species))
	var emotion: String = "Normal" if v.emotion=="Auto" else str(v.emotion)
	var result: String = AltFormsData.resolve_form(config,base,model.context(),str(v.forms.get(base,"")))
	match tab:
		"Forms":
			out.append(_entry("auto_form","","Automatic forms","Use match context",AltFormsData.resolve_form(config,base,model.context()),shiny,emotion))
			for fid in AltFormsData.evolutions(config,selected_species):
				var alternatives: Array = AltFormsData.alternatives(config,fid)
				if alternatives.is_empty():
					continue
				out.append(_entry("form",fid,_form_name(fid),"Original form",fid,shiny,emotion,fid))
				for alternate in alternatives:
					var label: String = str(config.forms[alternate].category).capitalize()
					out.append(_entry("form",str(alternate),_form_name(alternate),label+" form",str(alternate),shiny,emotion,fid))
		"Shiny":
			out.append(_entry("shiny","auto","Automatic","Natural roll / charm",result,_owned_natural(selected_species),emotion))
			out.append(_entry("shiny","off","Normal colors","Always normal",result,false,emotion))
			out.append(_entry("shiny","on","Shiny colors","Always shiny",result,true,emotion))
			for fid in AltFormsData.evolutions(config,selected_species):
				out.append(_entry("evolution",str(fid),_form_name(fid),"View evolution",str(fid),shiny,emotion))
		"Emotions":
			out.append(_entry("emotion","Auto","Automatic","Dynamic emotion",result,shiny,"Normal"))
			for emotion_name in config.emotions:
				var desc: Dictionary = AltFormsData.portrait(config,result,shiny,str(emotion_name))
				var actual: String = str(desc.get("emotion","Normal"))
				var cost: int = int(config.emotion_costs[config.emotions.find(emotion_name)])
				var caption: String = "PAC cost: %d"%cost
				if actual!=str(emotion_name):
					caption = "Fallback: "+actual
				out.append(_entry("emotion",str(emotion_name),str(emotion_name),caption,result,shiny,str(emotion_name)))
	return out

func choose(index: int) -> void:
	var list: Array = build_entries()
	var i: int = page*10+index
	if index<0 or index>=10 or i>=list.size():
		return
	var choice: Dictionary = list[i]
	if choice.kind=="evolution":
		evolution_index = AltFormsData.evolutions(config,selected_species).find(choice.value)
		preview.clear()
	else:
		preview = choice.duplicate(true)
		if choice.kind=="form":
			evolution_index = AltFormsData.evolutions(config,selected_species).find(choice.base)
	refresh()

func apply_preview() -> bool:
	if preview.is_empty():
		return false
	var ok: bool = false
	match str(preview.kind):
		"auto_form": ok = model.set_form(selected_species,"","")
		"form": ok = model.set_form(selected_species,str(preview.base),str(preview.value))
		"shiny": ok = model.set_shiny(selected_species,str(preview.value))
		"emotion": ok = model.set_emotion(selected_species,str(preview.value))
	if ok:
		preview.clear()
	refresh()
	update_game_visuals()
	return ok

func clear_preview() -> void:
	preview.clear()
	if overlay_root != null:
		refresh()

func _reset_species() -> void:
	if model.reset_species(selected_species):
		preview.clear()
	refresh()
	update_game_visuals()

func preview_appearance() -> Dictionary:
	var base: String = _base()
	if base.is_empty():
		return {}
	var v: Dictionary = model.custom(selected_species)
	var env: Dictionary = model.context()
	var overrides: Dictionary = v.forms.duplicate(true)
	var shiny_mode: String = str(v.shiny)
	var emotion_mode: String = str(v.emotion)
	if not preview.is_empty():
		match str(preview.kind):
			"auto_form": overrides.clear()
			"form": overrides[preview.base] = preview.value
			"shiny": shiny_mode = str(preview.value)
			"emotion": emotion_mode = str(preview.value)
	var natural: bool = _owned_natural(selected_species)
	var g = model.host()
	var items: Array = []
	if g != null:
		for u in g.board.model.units.values():
			if str(u.id).split("#")[0]==selected_species:
				items = model._items(u)
				env.items = items
				break
	return {"base":base,"form":AltFormsData.resolve_form(config,base,env,str(overrides.get(base,""))),"shiny":model.effective_shiny(shiny_mode,natural,items),"emotion":"Normal" if emotion_mode=="Auto" else emotion_mode}

func _set_text(node: Control, value: String, fs: int) -> void:
	# Use the configured nominal font, reducing only to the prescribed 16 px
	# floor for longer names. All text fields have fixed layout rectangles.
	node.set("text",value)
	var box: Vector2 = node.get_meta("layout_size",node.size)
	var width: float = box.x-(10.0 if node is Button else 0.0)
	var n: int = fs
	while n>16:
		var fit: bool = true
		for line in value.split("\n"):
			if _font(n).get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>width:
				fit = false
		if fit:
			break
		n -= 1
	node.add_theme_font_override("font",_font(n))
	node.add_theme_font_size_override("font_size",n)
	node.size = box

func _ready() -> void:
	name = "AltFormsOverlay"
	layer = 58
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud_root = Control.new()
	hud_root.name = "AltFormsHUD"
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_root)
	hud_button = _button(hud_root,"CollectionButton",AltFormsLayout.to_rect(config.layout.hud),16,"Collection\nCtrl+E")
	hud_button.pressed.connect(set_menu_open.bind(true))
	hud_badge = _label(hud_root,"ShinyBadge",AltFormsLayout.to_rect(config.layout.badge),16)
	hud_badge.add_theme_stylebox_override("normal",HudStyle.style(_color("card"),_color("border"),2,8))
	overlay_root = Control.new()
	overlay_root.name = "AltFormsRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	var bg: TextureRect = _image(overlay_root,"Background",AltFormsLayout.VIEWPORT)
	bg.texture = _texture(AltFormsData.BACKGROUND)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.self_modulate = Color(0.35,0.4,0.5,1)
	card = _panel(bg,"Card",AltFormsLayout.to_rect(config.layout.card),"card")
	var rects: Dictionary = AltFormsLayout.group(config,"controls")
	controls.Title = _label(card,"Title",rects.Title,34)
	_set_text(controls.Title,str(config.title),34)
	controls.Close = _button(card,"Close",rects.Close,22,"Close")
	controls.Close.pressed.connect(set_menu_open.bind(false))
	for t in TABS:
		var key: String = "Tab"+t
		controls[key] = _button(card,key,rects[key],22,t)
		controls[key].pressed.connect(show_tab.bind(t))
	controls.Context = _label(card,"Context",rects.Context,18,false,true)
	controls.Status = _label(card,"Status",rects.Status,18,false,true)
	controls.Roster = _panel(card,"Roster",rects.Roster,"row")
	controls.Options = _panel(card,"Options",rects.Options,"row")
	controls.Preview = _panel(card,"Preview",rects.Preview,"row")
	var rr: Dictionary = AltFormsLayout.group(config,"roster")
	var rp: Panel = controls.Roster
	roster_controls.Title = _label(rp,"Title",rr.Title,23)
	_set_text(roster_controls.Title,"Pokémon",23)
	roster_controls.Prev = _button(rp,"Prev",rr.Prev,18,"Previous")
	roster_controls.Page = _label(rp,"Page",rr.Page,18)
	roster_controls.Next = _button(rp,"Next",rr.Next,18,"Next")
	roster_controls.Prev.pressed.connect(change_roster_page.bind(-1))
	roster_controls.Next.pressed.connect(change_roster_page.bind(1))
	var sr: Dictionary = AltFormsLayout.group(config,"species_entry")
	for i in range(10):
		var key: String = "Species%d"%i
		var row: Button = _button(rp,key,rr[key],18,"")
		row.pressed.connect(_choose_species_row.bind(i))
		species_rows.append({"Button":row,"Image":_image(row,"Image",sr.Image),"Name":_label(row,"Name",sr.Name,19)})
	var op: Panel = controls.Options
	var orr: Dictionary = AltFormsLayout.group(config,"options")
	option_controls.Title = _label(op,"Title",orr.Title,23)
	option_controls.Prev = _button(op,"Prev",orr.Prev,18,"Previous")
	option_controls.Page = _label(op,"Page",orr.Page,18)
	option_controls.Next = _button(op,"Next",orr.Next,18,"Next")
	option_controls.Help = _label(op,"Help",orr.Help,18,false,true)
	option_controls.Prev.pressed.connect(change_page.bind(-1))
	option_controls.Next.pressed.connect(change_page.bind(1))
	var er: Dictionary = AltFormsLayout.group(config,"option_entry")
	for i in range(10):
		var key: String = "Option%d"%i
		var row: Button = _button(op,key,orr[key],18,"")
		row.pressed.connect(choose.bind(i))
		option_cards.append({"Button":row,"Image":_image(row,"Image",er.Image),"Name":_label(row,"Name",er.Name,20),"Description":_label(row,"Description",er.Description,17,false,true)})
	var pp: Panel = controls.Preview
	var pr: Dictionary = AltFormsLayout.group(config,"preview")
	for key in ["Name","Form","PortraitInfo","SpriteInfo","Evolution","Info","Direction"]:
		preview_controls[key] = _label(pp,key,pr[key],24 if key=="Name" else 18,key=="Info",key!="Name")
	for key in ["Sparkle","Portrait","Sprite"]:
		preview_controls[key] = _image(pp,key,pr[key])
	var button_text: Dictionary = {"PrevEvolution":"Previous","NextEvolution":"Next","PrevDirection":"Previous","NextDirection":"Next","Apply":"Apply preview","Clear":"Clear preview","Reset":"Reset species"}
	for key in button_text:
		preview_controls[key] = _button(pp,key,pr[key],18,str(button_text[key]))
	preview_controls.PrevEvolution.pressed.connect(cycle_evolution.bind(-1))
	preview_controls.NextEvolution.pressed.connect(cycle_evolution.bind(1))
	preview_controls.PrevDirection.pressed.connect(cycle_direction.bind(-1))
	preview_controls.NextDirection.pressed.connect(cycle_direction.bind(1))
	preview_controls.Apply.pressed.connect(apply_preview)
	preview_controls.Clear.pressed.connect(clear_preview)
	preview_controls.Reset.pressed.connect(_reset_species)
	preview_controls.Sparkle.texture = _texture(str(config.art.sparkle))
	model.changed.connect(refresh)
	apply_viewport(get_viewport().get_visible_rect().size)
	_replace_combat_view()
	refresh()

func _choose_species_row(i: int) -> void:
	var list: Array = species_list()
	var index: int = roster_page*10+i
	if index<list.size():
		select_species(str(list[index]))

func _portrait_texture(form: String, shiny: bool, emotion: String) -> Texture2D:
	return AltFormsData.texture(AltFormsData.portrait(config,form,shiny,emotion))

func refresh() -> void:
	if overlay_root==null:
		return
	hud_root.visible = not model.menu_open and can_open()
	overlay_root.visible = model.menu_open
	_set_text(hud_badge,"%d shiny"%model.shiny_count(),16)
	if not model.menu_open:
		return
	var ctx: Dictionary = model.context()
	_set_text(controls.Context,"Stage %d · %s · %s"%[int(ctx.stage),AltFormsData.season(config,int(ctx.stage)),str(ctx.weather).capitalize()],18)
	for t in TABS:
		_style_button(controls["Tab"+t],t==tab)
	var all_species: Array = species_list()
	roster_page = clampi(roster_page,0,roster_page_count()-1)
	_set_text(roster_controls.Page,"%d/%d"%[roster_page+1,roster_page_count()],18)
	for i in range(10):
		var row: Dictionary = species_rows[i]
		var index: int = roster_page*10+i
		row.Button.visible = index<all_species.size()
		if index>=all_species.size():
			continue
		var species: String = str(all_species[index])
		var base: String = AltFormsData.base_form(config,species)
		var v: Dictionary = model.custom(species)
		row.Image.texture = _portrait_texture(base,model.effective_shiny(str(v.shiny),_owned_natural(species)),"Normal")
		_set_text(row.Name,str(config.species[species].name),19)
		_style_button(row.Button,species==selected_species)
	entries = build_entries()
	var pages: int = maxi(1,ceili(entries.size()/10.0))
	page = clampi(page,0,pages-1)
	_set_text(option_controls.Title,tab,23)
	_set_text(option_controls.Page,"%d/%d"%[page+1,pages],18)
	_set_text(option_controls.Help,"Select to preview. Apply to save locally.",18)
	for i in range(10):
		var row: Dictionary = option_cards[i]
		var index: int = page*10+i
		row.Button.visible = index<entries.size()
		if index>=entries.size():
			continue
		var d: Dictionary = entries[index]
		row.Image.texture = _portrait_texture(str(d.form),bool(d.shiny),str(d.emotion))
		_set_text(row.Name,str(d.name),20)
		_set_text(row.Description,str(d.description),17)
		_style_button(row.Button,not preview.is_empty() and AltFormsData.same(d,preview))
	_render_preview()
	_set_text(controls.Status,model.status_message if not model.status_message.is_empty() else "Ctrl+E / Esc: close · Tab: tabs · arrows: options · PgUp/PgDn: roster · Enter: apply",18)

func _render_preview() -> void:
	var a: Dictionary = preview_appearance()
	if a.is_empty():
		return
	var form: String = str(a.form)
	var base: String = str(a.base)
	var direction: String = AltFormsData.DIRECTIONS[direction_index]
	var portrait: Dictionary = AltFormsData.portrait(config,form,bool(a.shiny),str(a.emotion))
	preview_controls.Portrait.texture = AltFormsData.texture(portrait)
	preview_controls.Sparkle.visible = bool(a.shiny)
	_set_text(preview_controls.Name,_form_name(form),24)
	_set_text(preview_controls.Form,("Shiny" if bool(a.shiny) else "Normal colors")+" · "+str(config.forms[form].category).capitalize(),18)
	_set_text(preview_controls.PortraitInfo,"Portrait: "+str(portrait.get("emotion","Normal")),17)
	_set_text(preview_controls.SpriteInfo,"Sprite preview",18)
	_set_text(preview_controls.Evolution,_form_name(base),19)
	_set_text(preview_controls.Direction,direction.capitalize(),18)
	_set_text(preview_controls.Info,"Appearance only.\n"+("Unsaved preview" if not preview.is_empty() else "Saved or automatic"),18)
	preview_controls.Apply.disabled = preview.is_empty()
	preview_controls.Clear.disabled = preview.is_empty()
	_animate_preview(form,bool(a.shiny),direction)

func _animate_preview(form: String, shiny: bool, direction: String) -> void:
	var sprite_desc: Dictionary = AltFormsData.sprite(config,form,shiny,"walk",direction,_preview_time,1000.0)
	var tex: Texture2D = AltFormsData.texture(sprite_desc)
	preview_controls.Sprite.texture = tex

func _process(delta: float) -> void:
	if model==null or not is_instance_valid(hud_root):
		return
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	if viewport!=_viewport_size:
		apply_viewport(viewport)
	if model.menu_open:
		_preview_time = fposmod(_preview_time+delta*1000.0,1000.0)
		var a: Dictionary = preview_appearance()
		if not a.is_empty():
			_animate_preview(str(a.form),bool(a.shiny),AltFormsData.DIRECTIONS[direction_index])
	else:
		model.sync()
		hud_root.visible = can_open()
		_set_text(hud_badge,"%d shiny"%model.shiny_count(),16)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or model==null:
		return
	if event.ctrl_pressed and event.keycode==KEY_E and (model.menu_open or can_open()):
		set_menu_open(not model.menu_open)
		get_viewport().set_input_as_handled()
	elif model.menu_open:
		match event.keycode:
			KEY_ESCAPE: set_menu_open(false)
			KEY_LEFT: change_page(-1)
			KEY_RIGHT: change_page(1)
			KEY_PAGEUP: change_roster_page(-1)
			KEY_PAGEDOWN: change_roster_page(1)
			KEY_TAB: show_tab(TABS[(TABS.find(tab)+1)%TABS.size()])
			KEY_ENTER,KEY_KP_ENTER: apply_preview()
			_: return
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	if model!=null and is_instance_valid(model.host()):
		_restore_visuals()
	if model!=null:
		model.menu_open = false
	_resume()

# Visual-only adapters. They never change the source UnitData, entities or
# animation events; uncustomized art stays on the original rendering path.
class BoardArt extends Control:
	var unit_view: WeakRef
	var sprite: Texture2D
	var shadow: Texture2D
	var sparkle: Texture2D
	func _draw() -> void:
		var v = unit_view.get_ref() if unit_view!=null else null
		if not is_instance_valid(v) or v.unit_data==null or sprite==null:
			return
		var p: Vector2 = UnitView.UNIT_CENTER
		var dimensions: Vector2 = sprite.get_size()
		if shadow!=null:
			draw_texture_rect(shadow,Rect2(p-dimensions+Vector2(0,5),dimensions*2),false)
		draw_texture_rect(sprite,Rect2(p-dimensions,dimensions*2),false,Color(1.2,1.2,1.2) if v.is_dragged else Color.WHITE)
		ItemIcons.draw(self,v.unit_data.items,ItemIcons.unit_origin())
		if sparkle!=null:
			draw_texture_rect(sparkle,Rect2(p+Vector2(14,-25),Vector2(22,22)),false)

func _replace_combat_view() -> void:
	var g = model.host()
	if g==null or not g.combat_view is CombatView8 or g.combat_view is CollectionCombatView:
		return
	var old: CombatView = g.combat_view
	var parent: Node = old.get_parent()
	var index: int = old.get_index()
	var former_name: String = str(old.name)
	var former_visibility: bool = old.visible
	var replacement: CollectionCombatView = CollectionCombatView.new()
	replacement.collection_model = model
	replacement.position = old.position
	replacement.size = old.size
	replacement.scale = old.scale
	replacement.rotation = old.rotation
	replacement.pivot_offset = old.pivot_offset
	replacement.z_index = old.z_index
	replacement.mouse_filter = old.mouse_filter
	replacement.process_mode = old.process_mode
	replacement.model = old.model
	replacement.animator = old.animator
	var signals: Array = old.return_requested.get_connections()
	parent.remove_child(old)
	replacement.name = former_name
	parent.add_child(replacement)
	parent.move_child(replacement,index)
	# Retain the actual Return control and any other children; replace only
	# its original forwarding closure, which otherwise points to old.
	var generated: Button = replacement.return_button
	if is_instance_valid(old.return_button):
		replacement.remove_child(generated)
		generated.queue_free()
		replacement.return_button = old.return_button
		for link in old.return_button.pressed.get_connections():
			var cb: Callable = link.callable
			if cb.get_object()==old:
				old.return_button.pressed.disconnect(cb)
		replacement.return_button.pressed.connect(replacement._forward_return)
	for child in old.get_children():
		old.remove_child(child)
		replacement.add_child(child)
	for connection in signals:
		replacement.return_requested.connect(connection.callable,int(connection.flags))
	replacement.visible = former_visibility
	g.combat_view = replacement
	old.queue_free()

func _portrait_layer(parent: TextureRect, a: Dictionary, active: bool) -> void:
	if not is_instance_valid(parent):
		return
	var layer_node: TextureRect = parent.get_node_or_null("AltFormsPortrait") as TextureRect
	if not active or a.is_empty():
		if layer_node!=null:
			layer_node.hide()
		return
	var tex: Texture2D = _portrait_texture(str(a.form),bool(a.shiny),str(a.emotion))
	if tex==null:
		if layer_node!=null:
			layer_node.hide()
		return
	if layer_node==null:
		layer_node = TextureRect.new()
		layer_node.name = "AltFormsPortrait"
		layer_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer_node.stretch_mode = TextureRect.STRETCH_SCALE
		layer_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		parent.add_child(layer_node)
		var star: TextureRect = _image(layer_node,"Sparkle",Rect2(2,2,22,22))
		star.texture = _texture(str(config.art.sparkle))
	layer_node.position = Vector2.ZERO
	layer_node.size = parent.size
	layer_node.texture = tex
	layer_node.get_node("Sparkle").visible = bool(a.shiny)
	layer_node.show()

func _restore_visuals() -> void:
	var g = model.host()
	if g==null or g.is_queued_for_deletion():
		return
	if is_instance_valid(g.board):
		for v in g.board.unit_nodes.values():
			if is_instance_valid(v):
				var art: Node = v.get_node_or_null("AltFormsArt")
				if art!=null:
					v.self_modulate = v.get_meta("c8_modulate",Color.WHITE)
					art.queue_free()
	if is_instance_valid(g.shop_view):
		for sprite in g.shop_view.sprites:
			if is_instance_valid(sprite):
				var child: Node = sprite.get_node_or_null("AltFormsPortrait")
				if child!=null:
					child.queue_free()
	if is_instance_valid(g.unit_detail) and is_instance_valid(g.unit_detail.portrait_icon):
		var child: Node = g.unit_detail.portrait_icon.get_node_or_null("AltFormsPortrait")
		if child!=null:
			child.queue_free()

func update_game_visuals() -> void:
	var g = model.host()
	if g==null or not bool(model.state.started):
		return
	_replace_combat_view()
	for id in g.board.unit_nodes:
		var v: UnitView = g.board.unit_nodes[id] as UnitView
		if not is_instance_valid(v) or v.unit_data==null:
			continue
		var a: Dictionary = model.unit_appearance(v.unit_data)
		var art: BoardArt = v.get_node_or_null("AltFormsArt") as BoardArt
		var customized: bool = not a.is_empty() and (bool(a.shiny) or str(a.form)!=str(a.base))
		var sprite_tex: Texture2D = null
		if customized:
			sprite_tex = AltFormsData.texture(AltFormsData.sprite(config,str(a.form),bool(a.shiny)))
		if sprite_tex==null:
			if art!=null:
				art.hide()
				v.self_modulate = v.get_meta("c8_modulate",Color.WHITE)
			continue
		if art==null:
			art = BoardArt.new()
			art.name = "AltFormsArt"
			art.unit_view = weakref(v)
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			v.add_child(art)
			art.position = Vector2.ZERO
			art.size = v.size
			v.set_meta("c8_modulate",v.self_modulate)
		art.sprite = sprite_tex
		art.shadow = UnitView._get_cached_texture(EvolutionData.shadow_path(v.unit_data.id.split("#")[0],v.unit_data.stars))
		art.sparkle = _texture(str(config.art.sparkle)) if bool(a.shiny) else null
		v.self_modulate = Color(1,1,1,0)
		art.show()
		art.queue_redraw()
	if g.shop_view!=null:
		for i in range(g.shop_view.sprites.size()):
			var hovered: bool = bool(g.shop_view._hovered.get(i,false))
			var a: Dictionary = model.shop_appearance(i,hovered)
			var custom_form: bool = not a.is_empty() and model.custom(str(a.species)).forms.has(str(a.base))
			_portrait_layer(g.shop_view.sprites[i],a,not a.is_empty() and (bool(a.shiny) or custom_form or str(a.emotion)!="Normal"))
	if g.unit_detail!=null and g.unit_detail.is_open():
		var detail = g.unit_detail
		var a: Dictionary = model.entity_appearance(detail.entity_source) if detail.entity_source!=null else model.unit_appearance(detail.unit_source)
		_portrait_layer(detail.portrait_icon,a,not a.is_empty() and (bool(a.shiny) or str(a.form)!=str(a.base) or str(a.emotion)!="Normal"))
	if g.combat_view is CollectionCombatView and g.combat_view.visible:
		g.combat_view.queue_redraw()

class CollectionCombatView extends CombatView8:
	var collection_model: AltFormsModel

	func _forward_return() -> void:
		return_requested.emit()

	func _draw() -> void:
		sync_animation()
		if model == null:
			return
		# No cell grid here: during a fight nobody is dragging, so no grid is drawn (BoardView draws it
		# only while a unit is dragged, including a bench drag during a fight).
		for e in model.entities:
			if e.hp <= 0:
				continue
			var v: Dictionary = visual_of(e)
			var p: Vector2 = screen_pos(v.grid)
			var frame: Dictionary = SpriteAnimator8.sprite_frame8(e.species, e.stars, str(v.state), str(v.facing), float(v.state_ms), float(v.state_total_ms))
			var sprite: Texture2D = frame.texture
			var appearance: Dictionary = collection_model.entity_appearance(e) if collection_model!=null else {}
			if not appearance.is_empty() and (bool(appearance.shiny) or str(appearance.form)!=str(appearance.base)):
				var desc: Dictionary = AltFormsData.sprite(collection_model.config,str(appearance.form),bool(appearance.shiny),str(v.state),str(v.facing),float(v.state_ms),float(v.state_total_ms))
				var replacement: Texture2D = AltFormsData.texture(desc)
				if replacement!=null:
					sprite = replacement
			var flip_h: bool = false
			var shadow: Texture2D = UnitView._get_cached_texture(EvolutionData.shadow_path(e.species, e.stars))
			if shadow != null:
				_draw_frame(shadow, p + Vector2(0, 5), flip_h)
			if sprite != null:
				_draw_frame(sprite, p, flip_h)
			else:
				draw_circle(p,20,Color.SLATE_GRAY)
			var hp_pos: Vector2 = p + Vector2(-35, 28)
			_bar(hp_pos, float(e.hp) / maxi(1, e.max_hp), ALLY_HP_COLOR if e.team == 0 else ENEMY_HP_COLOR, HP_BAR_HEIGHT, Color("#303030"))
			_bar(p + Vector2(-35, 36), float(e.pp) / maxi(1, e.max_pp), PP_COLOR, PP_BAR_HEIGHT, Color("#282828"))
			var interval: int = hp_tick_interval(e.max_hp)
			for tick in range(1, hp_tick_count(e.max_hp) + 1):
				var x: float = hp_pos.x + clampf(roundf(BAR_WIDTH * tick * interval / float(e.max_hp)), 1.0, BAR_WIDTH - 2)
				draw_rect(Rect2(x, hp_pos.y + 1, 1, HP_BAR_HEIGHT - 2), Color("#202020"))
			ItemIcons.draw(self, e.items, ItemIcons.combat_origin(p))
			if not appearance.is_empty():
				if bool(appearance.shiny):
					var sparkle: Texture2D = AltFormsData.texture({"path":str(collection_model.config.art.sparkle),"frame":[]})
					if sparkle!=null:
						draw_texture_rect(sparkle,Rect2(p+Vector2(12,-30),Vector2(22,22)),false)
				if e.team==0:
					var portrait: Texture2D = AltFormsData.texture(AltFormsData.portrait(collection_model.config,str(appearance.form),bool(appearance.shiny),str(appearance.emotion)))
					if portrait!=null:
						draw_texture_rect(portrait,Rect2(p+Vector2(-35,-29),Vector2(26,26)),false)
		for i in range(model.events.size()-1,-1,-1):
			var ev: Dictionary = model.events[i]
			var age: int = model.time_ms-int(ev.t)
			if age > 500:
				break
			if ev.type == "damage":
				var pos: Vector2 = center(int(ev.x), int(ev.y)) + Vector2(15, -20 - age * 0.04)
				var value: String = str(ev.amount)
				draw_string_outline(HudStyle.font(), pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 4, StarBadge.EDGE)
				draw_string(HudStyle.font(), pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#ffb4a8"))
		if model.finished:
			var label: String = {"WIN":"VICTORY","LOSS":"DEFEAT","DRAW":"DRAW"}[model.result]
			var color: Color = {"WIN":HudStyle.POSITIVE,"LOSS":HudStyle.NEGATIVE,"DRAW":HudStyle.MUTED}[model.result]
			var banner: Rect2 = _result_banner_rect()
			var face: Font = HudStyle.font()
			var baseline: float = banner.get_center().y + (face.get_ascent(44) - face.get_descent(44)) * 0.5
			var pos: Vector2 = Vector2(banner.position.x, baseline)
			draw_style_box(HudStyle.box_style(HudStyle.PANEL), banner)
			draw_string_outline(face, pos, label, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, 44, 5, Color.BLACK)
			draw_string(face, pos, label, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, 44, color)
