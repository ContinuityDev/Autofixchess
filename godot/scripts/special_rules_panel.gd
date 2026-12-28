extends CanvasLayer
class_name SpecialRulesPanel
signal opened
signal closed
const TEXT_PRIMARY: Color = Color(0.96, 0.97, 1.0, 1.0)
const TEXT_MUTED: Color = Color(0.76, 0.81, 0.91, 1.0)
const CARD_COLOR: Color = Color(0.09, 0.12, 0.19, 0.98)
const ROW_COLOR: Color = Color(0.13, 0.17, 0.26, 0.98)
const BUTTON_COLOR: Color = Color(0.20, 0.26, 0.37, 1.0)
const SELECTED_COLOR: Color = Color(0.17, 0.42, 0.68, 1.0)
const ACTIVE_COLOR: Color = Color(0.12, 0.39, 0.36, 1.0)
const BORDER: Color = Color(0.31, 0.38, 0.51, 1.0)
var config: Dictionary = {}
var model: SpecialRulesModel
var menu_button: Button
var game_button: Button
var overlay_root: Control
var card: Panel
var controls: Dictionary = {}
var viewed_rule: String = "NONE"

var _textures: Dictionary = {}
var _font_cache: Dictionary = {}
var _hidden_layers: Array[Dictionary] = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _host_suspended: bool = false
var _triggers: Control
var _action_page: int = 0
var _badge_rule: String = ""

func _init(p_config: Dictionary = {}, p_model: SpecialRulesModel = null) -> void:
	config = p_config
	model = p_model

func _ready() -> void:
	name = "SpecialRulesPanel"
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_triggers = Control.new()
	_triggers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_triggers)
	_triggers.size = SpecialRulesLayout.OVERLAY.size
	menu_button = _button(_triggers,"MenuButton",SpecialRulesLayout.MENU_BUTTON,"Special Rules",23)
	menu_button.pressed.connect(set_menu_open.bind(true))
	game_button = _button(_triggers,"GameButton",SpecialRulesLayout.GAME_BUTTON,"",12)
	game_button.pressed.connect(set_menu_open.bind(true))
	var badge: Label = _label(game_button,"BadgeLabel",Rect2(4,4,72,152),"Normal",12,TEXT_PRIMARY)
	badge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	badge.size = Vector2(72,152)
	overlay_root = Control.new()
	overlay_root.name = "SpecialRulesRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	overlay_root.size = SpecialRulesLayout.OVERLAY.size
	var bg: TextureRect = _image(overlay_root,"Background",SpecialRulesLayout.OVERLAY,false)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture = _texture(str(config.background))
	var shade: ColorRect = ColorRect.new()
	shade.name = "Scrim"
	shade.color = Color(0.015,0.025,0.055,0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root,shade,SpecialRulesLayout.OVERLAY)
	card = _panel(overlay_root,"Card",SpecialRulesLayout.CARD,_palette("card",CARD_COLOR))
	_build()
	refresh()
	sync_triggers()

func _palette(key: String, fallback: Color) -> Color:
	return Color(str(config.get("palette",{}).get(key,fallback.to_html()))) if config.get("palette",{}).has(key) else fallback

func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

func _font(font_size: int, height: float) -> Font:
	var key: String = "%d:%d" % [font_size,roundi(height)]
	if not _font_cache.has(key):
		var face: Font = ThemeDB.fallback_font
		var variation: FontVariation = FontVariation.new()
		variation.base_font = face
		var excess: int = maxi(0,ceili(face.get_height(font_size)-height+6.0))
		variation.spacing_top = -ceili(float(excess)/2.0)
		variation.spacing_bottom = -(excess-ceili(float(excess)/2.0))
		_font_cache[key] = variation
	return _font_cache[key]

func _panel(parent: Control, key: String, rect: Rect2, fill: Color) -> Panel:
	var node: Panel = Panel.new()
	node.name = key
	node.mouse_filter = Control.MOUSE_FILTER_STOP
	node.add_theme_stylebox_override("panel",HudStyle.style(fill,_palette("border",BORDER),2,12))
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _image(parent: Control, key: String, rect: Rect2, register: bool = true) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.name = key
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(parent,node,rect)
	if register:
		controls[key] = node
	return node

func _label(parent: Control,key: String,rect: Rect2,value: String,font_size: int, color: Color = TEXT_PRIMARY, register: bool = true) -> Label:
	var node: Label = Label.new()
	node.name = key
	node.text = value
	node.clip_text = true
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font",_font(font_size,rect.size.y))
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",_palette("muted",TEXT_MUTED) if color==TEXT_MUTED else _palette("text",TEXT_PRIMARY))
	HudStyle.place(parent,node,rect)
	if register:
		controls[key] = node
	return node

func _style_button(node: Button, selected: bool = false) -> void:
	var fill: Color = _palette("selected",SELECTED_COLOR) if selected else _palette("button",BUTTON_COLOR)
	for state in ["normal","pressed","hover","disabled","focus"]:
		var shade: Color = fill
		match state:
			"pressed": shade = fill.darkened(0.25)
			"hover": shade = fill.lightened(0.15)
			"disabled": shade = _palette("row",ROW_COLOR)
		var box: StyleBoxFlat = HudStyle.style(shade,_palette("border",BORDER),2,7)
		box.content_margin_left = 4
		box.content_margin_right = 4
		box.content_margin_top = 2
		box.content_margin_bottom = 2
		node.add_theme_stylebox_override(state,box)

func _button(parent: Control,key: String,rect: Rect2,value: String,font_size: int = 18) -> Button:
	var node: Button = Button.new()
	node.name = key
	node.text = value
	node.clip_text = true
	node.focus_mode = Control.FOCUS_NONE
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_override("font",_font(font_size,rect.size.y-4))
	node.add_theme_font_size_override("font_size",font_size)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		node.add_theme_color_override(state,_palette("text",TEXT_PRIMARY))
	node.add_theme_color_override("font_disabled_color",TEXT_MUTED.darkened(0.2))
	_style_button(node)
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _rich(parent: Control,key: String,rect: Rect2,font_size: int) -> RichTextLabel:
	var node: RichTextLabel = RichTextLabel.new()
	node.name = key
	node.add_theme_font_override("normal_font",_font(font_size,rect.size.y))
	node.add_theme_font_size_override("normal_font_size",font_size)
	node.add_theme_color_override("default_color",_palette("text",TEXT_PRIMARY))
	node.scroll_active = true
	node.clip_contents = true
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node


func _action(parent: Control,key: String,rect: Rect2,value: String,callback: Callable,font_size: int = 18) -> Button:
	var button: Button = _button(parent,key,rect,value,font_size)
	button.pressed.connect(callback)
	return button

func _build() -> void:
	var r: Dictionary = SpecialRulesLayout.group(config,"controls")
	var title: Label = _label(card,"Title",r.Title,str(config.title),34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var subtitle: Label = _label(card,"Subtitle",r.Subtitle,str(config.subtitle),18,TEXT_MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_action(card,"Close",r.Close,"Close",set_menu_open.bind(false),22)
	_action(card,"Normal",r.Normal,"Normal / None",_pick_mode.bind("NONE"),22)
	_action(card,"Random",r.Random,"Random Rule",_pick_mode.bind("RANDOM"),22)
	_label(card,"ModeInfo",r.ModeInfo,"",22)
	var list_panel: Panel = _panel(card,"List",r.List,_palette("row",ROW_COLOR))
	var detail_panel: Panel = _panel(card,"Detail",r.Detail,_palette("row",ROW_COLOR))
	_label(card,"Status",r.Status,"",18,TEXT_MUTED)
	var lr: Dictionary = SpecialRulesLayout.group(config,"list")
	for i in range(config.order.size()):
		var id: String = str(config.order[i])
		var key: String = "Rule%d" % i
		var d: Dictionary = SpecialRulesData.rule(config,id)
		var b: Button = _action(list_panel,key,lr[key],str(d.name),view_rule.bind(id),22)
		b.icon = _texture(str(d.icon))
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",48)
		b.tooltip_text = str(d.description)
	var dr: Dictionary = SpecialRulesLayout.group(config,"detail")
	_image(detail_panel,"Icon",dr.Icon)
	_label(detail_panel,"Name",dr.Name,"",30)
	_label(detail_panel,"Category",dr.Category,"",20,TEXT_MUTED)
	var description: RichTextLabel = _rich(detail_panel,"Description",dr.Description,23)
	description.scroll_active = false
	_action(detail_panel,"Select",dr.Select,"Select for next match",_confirm_rule,22)
	_label(detail_panel,"BreakdownTitle",dr.BreakdownTitle,"Rule modifiers",23)
	_rich(detail_panel,"Breakdown",dr.Breakdown,20)
	_label(detail_panel,"ActionTitle",dr.ActionTitle,"",22,TEXT_MUTED)
	for i in range(3):
		var key: String = "Action%d" % i
		var button: Button = _action(detail_panel,key,dr[key],"",_action_pressed.bind(i),20)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width",58)
	_action(detail_panel,"ActionPrev",dr.ActionPrev,"Previous",_page.bind(-1),18)
	_label(detail_panel,"ActionPage",dr.ActionPage,"",18)
	_action(detail_panel,"ActionNext",dr.ActionNext,"Next",_page.bind(1),18)
	_label(detail_panel,"ActionInfo",dr.ActionInfo,"",17,TEXT_MUTED)

func _pick_mode(id: String) -> void:
	view_rule(id)
	if model.can_select():
		model.select_rule(id)
	refresh()

func _confirm_rule() -> void:
	if model.select_rule(viewed_rule):
		refresh()

func view_rule(id: String) -> void:
	if not SpecialRulesData.valid_selection(config,id):
		return
	viewed_rule = id
	_action_page = 0
	refresh()

func can_open() -> bool:
	var g = model.host() if model != null else null
	if g == null:
		return true
	if not model.in_menu() and (g._game_over_visible() or g._lobby_ended()):
		return false
	if (g.pause_menu != null and g.pause_menu.menu_open) or (g.local_save != null and g.local_save.menu_open) or (g.bot_editor != null and g.bot_editor.menu_open) or (g.team_planner != null and g.team_planner.menu_open) or (g.after_game != null and g.after_game.summary_open):
		return false
	if model.in_menu():
		return int(g.offline_menu.active_view) in [OfflineMenuData.VIEW_MAIN,OfflineMenuData.VIEW_NEW_GAME]
	return not ((g.area != null and g.area.is_open()) or g.is_carousel_open() or g.is_additional_picks_open() or g.is_unique_pick_open() or (g.atlas_panel != null and g.atlas_panel.is_open()) or (g.unit_detail != null and g.unit_detail.is_open()) or (g.pve_panel != null and g.pve_panel.is_open()))

func _suspend_host() -> void:
	var g = model.host()
	if g == null or _host_suspended:
		return
	_host_mode = g.process_mode
	_host_suspended = true
	g.process_mode = Node.PROCESS_MODE_DISABLED
	for child in g.get_children():
		if child != self and (child is CanvasLayer or child == g.offline_menu_panel or child == g.dps_meter_panel):
			_hidden_layers.append({"node":weakref(child),"visible":child.visible})
			child.hide()

func _resume_host() -> void:
	for entry in _hidden_layers:
		var node = entry.node.get_ref()
		if is_instance_valid(node):
			node.visible = bool(entry.visible)
	_hidden_layers.clear()
	var g = model.host()
	if _host_suspended and is_instance_valid(g) and not g.is_queued_for_deletion():
		g.process_mode = _host_mode
	_host_suspended = false

func set_menu_open(value: bool) -> void:
	if model == null or model.menu_open == value or (value and not can_open()):
		return
	model.menu_open = value
	if value:
		viewed_rule = model.selection if model.in_menu() else str(model.state.active)
		_action_page = 0
		_suspend_host()
		opened.emit()
	else:
		_resume_host()
		closed.emit()
	var g = model.host()
	if g != null:
		g._sync_timer_pauses()
	refresh()
	sync_triggers()

func _rule_name(id: String) -> String:
	if id == "NONE":
		return "Normal / None"
	if id == "RANDOM":
		return "Random Rule"
	return str(SpecialRulesData.rule(config,id).get("name",id))

func sync_triggers() -> void:
	if model == null or not is_instance_valid(menu_button):
		return
	var allowed: bool = can_open() and not model.menu_open
	menu_button.visible = allowed and model.in_menu()
	game_button.visible = allowed and not model.in_menu() and model.host() != null
	overlay_root.visible = model.menu_open
	var badge: Label = controls.BadgeLabel
	var name_text: String = _rule_name(str(model.state.active))
	badge.text = "RULE
"+name_text+"
F10"
	game_button.tooltip_text = name_text+" · F10"
	_style_button(game_button,str(model.state.active) != "NONE")

func refresh() -> void:
	if model == null or not is_instance_valid(card):
		return
	var id: String = viewed_rule
	var entry: Dictionary = SpecialRulesData.rule(config,id)
	var name_text: String = _rule_name(id)
	var current: String = model.selection if model.in_menu() else str(model.state.active)
	controls.Name.text = name_text
	controls.Category.text = str(entry.get("category","Offline match"))
	controls.Icon.texture = _texture(str(entry.get("icon","res://assets/hud/pokeball.png")))
	controls.Description.text = str(entry.get("description","Standard game rules." if id == "NONE" else "Select a seeded random rule when the next match begins."))
	controls.ModeInfo.text = ("Next match: " if model.in_menu() else "Active rule: ")+_rule_name(current)
	controls.Select.disabled = not model.can_select()
	controls.Select.text = "Selected" if current == id else ("Select for next match" if model.can_select() else "Rule locked for this match")
	_style_button(controls.Select,current == id)
	_style_button(controls.Normal,current == "NONE")
	_style_button(controls.Random,current == "RANDOM")
	for i in range(config.order.size()):
		var key: String = "Rule%d" % i
		_style_button(controls[key],str(config.order[i]) == id)
	var lines: PackedStringArray = []
	for item in model.breakdown(id):
		lines.append("• "+str(item))
	controls.Breakdown.text = "
".join(lines)
	controls.Status.text = model.status_message
	_refresh_actions()

func _refresh_actions() -> void:
	var candidates: Array = []
	var title: String = "No additional action"
	var hint: String = ""
	var g = model.host()
	if viewed_rule == "FIRST_PARTNER":
		title = "Choose your partner"
		if model.in_menu():
			candidates = model.partner_candidates(model.lobby_seed())
			hint = "Chosen: "+SpecialRulesData.display_name(model.preferred_partner) if not model.preferred_partner.is_empty() else "Choose before starting"
		elif model.is_rule("FIRST_PARTNER"):
			candidates = model.state.partner_choices
			hint = "Chosen: "+SpecialRulesData.display_name(str(model.state.partner)) if not str(model.state.partner).is_empty() else "Choose before the first fight"
	elif viewed_rule == "HIGH_ROLLER":
		title = "Special offer"
		if model.is_rule("HIGH_ROLLER") and not model.state.high_offer.is_empty():
			candidates = [model.state.high_offer.species]
			hint = "%s · %d gold" % [str(model.state.high_offer.tier),int(model.state.high_offer.price)]
		else:
			hint = "No special offer available"
	controls.ActionTitle.text = title
	controls.ActionInfo.text = hint
	var pages: int = maxi(1,ceili(float(candidates.size())/3.0))
	_action_page = clampi(_action_page,0,pages-1)
	controls.ActionPage.text = "%d / %d" % [_action_page+1,pages]
	controls.ActionPrev.disabled = _action_page == 0
	controls.ActionNext.disabled = _action_page+1 >= pages
	for i in range(3):
		var button: Button = controls["Action%d" % i]
		var at: int = _action_page*3+i
		button.visible = at < candidates.size()
		if not button.visible:
			continue
		var id: String = str(candidates[at])
		button.text = SpecialRulesData.display_name(id)
		button.icon = _texture(SpecialRulesData.portrait_path(id))
		button.set_meta("species",id)
		if viewed_rule == "FIRST_PARTNER":
			button.disabled = not model.in_menu() and not str(model.state.partner).is_empty()
			_style_button(button,id == model.preferred_partner or id == str(model.state.partner))
		else:
			button.disabled = g == null or g.board.model.phase != BoardModel.PHASE_PICK or g.board.model.gold < int(model.state.high_offer.price)
			button.text += "
Buy · %d gold" % int(model.state.high_offer.price)

func _action_pressed(i: int) -> void:
	if viewed_rule == "FIRST_PARTNER":
		if model.in_menu() and model.selection != "FIRST_PARTNER":
			model.select_rule("FIRST_PARTNER")
		model.choose_partner(str(controls["Action%d" % i].get_meta("species","")))
	elif viewed_rule == "HIGH_ROLLER":
		model.buy_high_offer()
	refresh()

func _page(delta: int) -> void:
	_action_page += delta
	_refresh_actions()

func _process(_delta: float) -> void:
	sync_triggers()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or model == null:
		return
	if event.keycode == KEY_F10 and (model.menu_open or can_open()):
		set_menu_open(not model.menu_open)
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_ESCAPE and model.menu_open:
		set_menu_open(false)
		get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	_resume_host()
