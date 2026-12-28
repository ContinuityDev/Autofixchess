extends CanvasLayer
class_name TeamPlannerPanel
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
const TIER_COLORS: Dictionary = {"S":Color("#8f3f4b"),"A":Color("#8a572e"),"B":Color("#71652b"),"C":Color("#2d684d"),"D":Color("#31547e")}
var config: Dictionary = {}
var model: TeamPlannerModel
var menu_button: Button
var game_button: Button
var overlay_root: Control
var card: Panel
var controls: Dictionary = {}
var active_tab: String = "planner"
var picker_mode: String = "pokemon"
var shop_highlights: Array = []


var _triggers: Control
var _transfer_overlay: Control
var _textures: Dictionary = {}
var _font_cache: Dictionary = {}
var _hidden_layers: Array[Dictionary] = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _host_suspended: bool = false
var _library_page: int = 0
var _picker_page: int = 0
var _synergy_page: int = 0
var _member_page: int = 0
var _tier_page: int = 0
var _selected_id: String = ""
var _filter: int = 0
var _query: String = ""
var _tier_type: String = ""
var _tier_pool: String = "All"
var _confirm: String = ""
var _moving: bool = false
var _transfer_kind: String = "plan"
var _importing: bool = false
var _inspect_stars: int = 1

func _init(p_config: Dictionary = {}, p_model: TeamPlannerModel = null) -> void:
	config = TeamPlannerData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	model = p_model if p_model != null else TeamPlannerModel.new(config)

func _ready() -> void:
	name = "TeamPlannerPanel"
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	_triggers = Control.new()
	_triggers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_triggers)
	_triggers.size = TeamPlannerLayout.OVERLAY.size
	menu_button = _action(_triggers,"MenuButton",TeamPlannerLayout.MENU_BUTTON,"Team Tools",set_menu_open.bind(true),23)
	game_button = _action(_triggers,"GameButton",TeamPlannerLayout.GAME_BUTTON,"Planner / F9",set_menu_open.bind(true),12)
	overlay_root = Control.new()
	overlay_root.name = "TeamToolsRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	overlay_root.size = TeamPlannerLayout.OVERLAY.size
	var bg: TextureRect = _image(overlay_root,"Background",TeamPlannerLayout.OVERLAY)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture = _texture(str(config.background))
	var shade: ColorRect = ColorRect.new()
	shade.name = "Scrim"
	shade.color = Color(0.015,0.025,0.055,0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root,shade,TeamPlannerLayout.OVERLAY)
	card = _panel(overlay_root,"Card",TeamPlannerLayout.CARD,CARD_COLOR)
	_build_header()
	_build_planner()
	_build_wheel()
	_build_tiers()
	_build_transfer()
	_selected_id = str(model.plan.id)
	refresh()
	sync_triggers()
	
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
	node.add_theme_stylebox_override("panel",HudStyle.style(fill,BORDER,2,12))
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
	node.add_theme_color_override("font_color",color)
	HudStyle.place(parent,node,rect)
	if register:
		controls[key] = node
	return node

func _style_button(node: Button, selected: bool = false) -> void:
	var fill: Color = SELECTED_COLOR if selected else BUTTON_COLOR
	for state in ["normal","pressed","hover","disabled","focus"]:
		var shade: Color = fill
		match state:
			"pressed": shade = fill.darkened(0.25)
			"hover": shade = fill.lightened(0.15)
			"disabled": shade = ROW_COLOR
		var box: StyleBoxFlat = HudStyle.style(shade,BORDER,2,7)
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
		node.add_theme_color_override(state,TEXT_PRIMARY)
	node.add_theme_color_override("font_disabled_color",TEXT_MUTED.darkened(0.2))
	_style_button(node)
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _edit(parent: Control,key: String,rect: Rect2,placeholder: String,limit: int = 0) -> LineEdit:
	var node: LineEdit = LineEdit.new()
	node.name = key
	node.placeholder_text = placeholder
	node.max_length = limit
	node.add_theme_font_override("font",_font(18,rect.size.y-8))
	node.add_theme_font_size_override("font_size",18)
	node.add_theme_color_override("font_color",TEXT_PRIMARY)
	node.add_theme_color_override("font_placeholder_color",TEXT_MUTED)
	var box: StyleBoxFlat = HudStyle.style(ROW_COLOR,BORDER,2,7)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	node.add_theme_stylebox_override("normal",box)
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _action(parent: Control,key: String,rect: Rect2,value: String,callback: Callable,font_size: int = 18) -> Button:
	var node: Button = _button(parent,key,rect,value,font_size)
	node.pressed.connect(callback)
	return node

func _view(parent: Control,key: String,rect: Rect2) -> Control:
	var node: Control = Control.new()
	node.name = key
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _option(parent: Control,key: String,rect: Rect2,entries: Array,callback: Callable) -> OptionButton:
	var node: OptionButton = OptionButton.new()
	node.name = key
	node.clip_text = true
	node.add_theme_font_override("font",_font(18,rect.size.y-8))
	node.add_theme_font_size_override("font_size",18)
	node.add_theme_color_override("font_color",TEXT_PRIMARY)
	node.add_theme_color_override("font_hover_color",TEXT_PRIMARY)
	_style_button(node)
	for entry in entries:
		node.add_item(str(entry))
	node.item_selected.connect(callback)
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _rich(parent: Control,key: String,rect: Rect2,font_size: int) -> RichTextLabel:
	var node: RichTextLabel = RichTextLabel.new()
	node.name = key
	node.add_theme_font_override("normal_font",_font(font_size,rect.size.y))
	node.add_theme_font_size_override("normal_font_size",font_size)
	node.add_theme_color_override("default_color",TEXT_PRIMARY)
	node.scroll_active = true
	node.clip_contents = true
	HudStyle.place(parent,node,rect)
	controls[key] = node
	return node

func _build_header() -> void:
	var r: Dictionary = TeamPlannerLayout.rects()
	var title: Label = _label(card,"Title",r.Title,str(config.title),34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var subtitle: Label = _label(card,"Subtitle",r.Subtitle,str(config.subtitle),18,TEXT_MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_action(card,"Close",r.Close,"Close · Esc",set_menu_open.bind(false),22)
	_action(card,"TabPlanner",r.TabPlanner,"Team Planner",set_tab.bind("planner"),23)
	_action(card,"TabWheel",r.TabWheel,"Synergy Wheel",set_tab.bind("wheel"),23)
	_action(card,"TabTiers",r.TabTiers,"Tier List",set_tab.bind("tiers"),23)
	_label(card,"HeaderHint",r.HeaderHint,"Local tools · F9 to reopen",18,TEXT_MUTED)
	_view(card,"PlannerView",r.PlannerView)
	_view(card,"WheelView",r.WheelView)
	_view(card,"TierView",r.TierView)
	_label(card,"Status",r.Status,"",18,TEXT_MUTED)

func _build_planner() -> void:
	var r: Dictionary = TeamPlannerLayout.planner()
	var lib: Panel = _panel(controls.PlannerView,"LibraryPanel",r.LibraryPanel,ROW_COLOR)
	var board: Panel = _panel(controls.PlannerView,"BoardPanel",r.BoardPanel,ROW_COLOR)
	var picker: Panel = _panel(controls.PlannerView,"PickerPanel",r.PickerPanel,ROW_COLOR)
	r = TeamPlannerLayout.library()
	_label(lib,"NameLabel",r.NameLabel,"Team name",19)
	var edit: LineEdit = _edit(lib,"Name",r.Name,"New Team",32)
	edit.text_changed.connect(_name_changed)
	var highlight: Button = _action(lib,"Highlight",r.Highlight,"Highlight in Shop",_toggle_highlight)
	highlight.toggle_mode = true
	_label(lib,"LibraryTitle",r.LibraryTitle,"Saved teams",20)
	for i in range(7):
		_action(lib,"Library%d"%i,r["Library%d"%i],"",_choose_plan.bind(i))
	_action(lib,"LibraryPrev",r.LibraryPrev,"Prev",_page.bind("library",-1))
	_label(lib,"LibraryPage",r.LibraryPage,"",17)
	_action(lib,"LibraryNext",r.LibraryNext,"Next",_page.bind("library",1))
	for pair in [["New","New"],["Save","Save"],["Load","Load"],["Overwrite","Overwrite"],["SaveCopy","Save as Copy"],["Delete","Delete"],["Export","Export"],["Import","Import"]]:
		_action(lib,str(pair[0]),r[pair[0]],str(pair[1]),_plan_action.bind(str(pair[0])),17)
	r = TeamPlannerLayout.board()
	_label(board,"BoardHint",r.BoardHint,"Choose a cell · Right-click removes",20)
	_action(board,"Move",r.Move,"Move Selected",_toggle_move)
	for y in range(4):
		for x in range(8):
			var key: String = "Cell%d_%d"%[x,y]
			var b: Button = _action(board,key,r[key],"",_cell.bind(x,y),14)
			b.gui_input.connect(_cell_input.bind(x,y))
			_tile(b,Rect2(31,4,52,52),Rect2(4,58,106,20),13)
			_label(b,"Details",Rect2(4,79,106,17),"",11,TEXT_MUTED,false)
	_label(board,"TeamCount",r.TeamCount,"",19)
	_action(board,"CopyTeam",r.CopyTeam,"Copy Current Team",_plan_action.bind("CopyTeam"),16)
	_label(board,"SynergyTitle",r.SynergyTitle,"Team synergies",20)
	_action(board,"SynergyPrev",r.SynergyPrev,"Prev",_page.bind("synergy",-1))
	_label(board,"SynergyPage",r.SynergyPage,"",17)
	_action(board,"SynergyNext",r.SynergyNext,"Next",_page.bind("synergy",1))
	for i in range(8):
		_action(board,"Synergy%d"%i,r["Synergy%d"%i],"",_choose_team_synergy.bind(i))
	r = TeamPlannerLayout.picker()
	_action(picker,"PokemonTab",r.PokemonTab,"Pokémon",_picker_tab.bind("pokemon"))
	_action(picker,"ItemsTab",r.ItemsTab,"Items",_picker_tab.bind("items"))
	_edit(picker,"Search",r.Search,"Search Pokémon",64).text_changed.connect(_search)
	var filters: Array = ["All Pokémon","Base","Wave 1","Wave 2","Wave 3","Unique"]
	for type in TeamPlannerData.synergy_ids():
		filters.append(TeamPlannerData.synergy_name(str(type)))
	_option(picker,"Filter",r.Filter,filters,_filter_changed)
	for i in range(8):
		var b: Button = _action(picker,"Pick%d"%i,r["Pick%d"%i],"",_pick.bind(i),16)
		_tile(b,Rect2(5,5,44,44),Rect2(53,4,134,46),14)
	_action(picker,"PickerPrev",r.PickerPrev,"Prev",_page.bind("picker",-1))
	_label(picker,"PickerPage",r.PickerPage,"",17)
	_action(picker,"PickerNext",r.PickerNext,"Next",_page.bind("picker",1))
	_label(picker,"Selected",r.Selected,"",18)
	for i in range(1,4):
		var key: String = "Star%d"%i
		_action(picker,key,r[key],"%d ★"%i,_stars.bind(i))
	for i in range(3):
		_action(picker,"Item%d"%i,r["Item%d"%i],"",_unequip.bind(i),16)
	_action(picker,"Remove",r.Remove,"Remove",_remove)
	_action(picker,"InspectSelected",r.InspectSelected,"Inspect",_inspect_selected)

func _build_wheel() -> void:
	var r: Dictionary = TeamPlannerLayout.wheel()
	var wheel: Panel = _panel(controls.WheelView,"WheelPanel",r.WheelPanel,ROW_COLOR)
	var detail: Panel = _panel(controls.WheelView,"DetailPanel",r.DetailPanel,ROW_COLOR)
	r = TeamPlannerLayout.wheel_panel()
	var ids: Array = TeamPlannerData.synergy_ids()
	for i in range(ids.size()):
		var key: String = "Wheel%d"%i
		var b: Button = _action(wheel,key,r[key],"",show_synergy.bind(str(ids[i])),13)
		_tile(b,Rect2(31,3,42,42),Rect2(3,47,98,25),13)
		_icon_button(key,TeamPlannerData.synergy_name(str(ids[i])),str(TeamPlannerData.synergy_texts()[ids[i]].icon),true)
	_image(wheel,"WheelIcon",r.WheelIcon)
	_label(wheel,"WheelCenter",r.WheelCenter,"",24)
	_label(wheel,"WheelInfo",r.WheelInfo,"",17)
	_action(wheel,"Spin",r.Spin,"Spin for a Synergy",_spin)
	_action(wheel,"WheelPrev",r.WheelPrev,"Previous",_wheel_step.bind(-1))
	_action(wheel,"WheelNext",r.WheelNext,"Next",_wheel_step.bind(1))
	r = TeamPlannerLayout.detail()
	_image(detail,"DetailIcon",r.DetailIcon)
	_label(detail,"DetailTitle",r.DetailTitle,"",27)
	_rich(detail,"DetailDescription",r.DetailDescription,16)
	for i in range(4):
		var key: String = "Break%d"%i
		_rich(detail,key,r[key],14)
	_label(detail,"MembersTitle",r.MembersTitle,"",18)
	_action(detail,"MembersPrev",r.MembersPrev,"Prev",_page.bind("members",-1))
	_label(detail,"MembersPage",r.MembersPage,"",17)
	_action(detail,"MembersNext",r.MembersNext,"Next",_page.bind("members",1))
	for i in range(6):
		var key: String = "Member%d"%i
		var b: Button = _action(detail,key,r[key],"",_member.bind(i),14)
		_tile(b,Rect2(25,5,67,67),Rect2(4,76,109,30),14)
	_image(detail,"InspectPortrait",r.InspectPortrait)
	_label(detail,"InspectName",r.InspectName,"",20)
	_label(detail,"InspectTypes",r.InspectTypes,"",16)
	_label(detail,"InspectStats",r.InspectStats,"",16)
	_action(detail,"AddInspected",r.AddInspected,"Add to Team Planner",_add_inspected)
	_action(detail,"RankInspected",r.RankInspected,"Show in Tier List",_rank_inspected)

func _build_tiers() -> void:
	var r: Dictionary = TeamPlannerLayout.tiers()
	var panel: Panel = _panel(controls.TierView,"TierPanel",Rect2(0,0,1784,770),ROW_COLOR)
	var types: Array = ["All synergies"]
	for type in TeamPlannerData.synergy_ids():
		types.append(TeamPlannerData.synergy_name(str(type)))
	var pools: Array = ["All pools","Base","Wave 1","Wave 2","Wave 3","Unique"]
	_option(panel,"TierSynergyFilter",r.TierSynergyFilter,types,_tier_filter.bind("type"))
	_option(panel,"TierPoolFilter",r.TierPoolFilter,pools,_tier_filter.bind("pool"))
	_label(panel,"TierCount",r.TierCount,"",18)
	_action(panel,"TierPrev",r.TierPrev,"Prev",_page.bind("tier",-1))
	_label(panel,"TierPage",r.TierPage,"",18)
	_action(panel,"TierNext",r.TierNext,"Next",_page.bind("tier",1))
	var row: Dictionary = TeamPlannerLayout.tier_row()
	for rank in TeamPlannerData.TIERS:
		var key: String = "TierRow"+rank
		var p: Panel = _panel(panel,key,r[key],TIER_COLORS[rank])
		_label(p,"TierLabel"+rank,row.TierLabel,rank,36)
		for i in range(10):
			var b: Button = _action(p,"Tier%s%d"%[rank,i],row["Slot%d"%i],"",_choose_rank.bind(rank,i),14)
			_tile(b,Rect2(52,4,51,51),Rect2(4,58,147,25),14)
	_label(panel,"TierSelected",r.TierSelected,"",19)
	for rank in TeamPlannerData.TIERS:
		_action(panel,"Assign"+rank,r["Assign"+rank],rank,_assign_rank.bind(rank),21)
	for pair in [["TierUp","Move Up"],["TierDown","Move Down"],["TierAdd","Add to Team Planner"],["TierSave","Save Tier List"],["TierLoad","Load Saved Tier List"],["TierReset","Reset to Default"],["TierExport","Export"],["TierImport","Import"],["TierInspect","Inspect Pokémon"]]:
		_action(panel,str(pair[0]),r[pair[0]],str(pair[1]),_tier_action.bind(str(pair[0])))

func _build_transfer() -> void:
	_transfer_overlay = _view(overlay_root,"TransferOverlay",TeamPlannerLayout.OVERLAY)
	_transfer_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0,0,0,0.65)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(_transfer_overlay,shade,TeamPlannerLayout.OVERLAY)
	var p: Panel = _panel(_transfer_overlay,"TransferCard",TeamPlannerLayout.TRANSFER,CARD_COLOR)
	var r: Dictionary = TeamPlannerLayout.transfer()
	_label(p,"TransferTitle",r.TransferTitle,"JSON exchange",34)
	var box: TextEdit = TextEdit.new()
	box.name = "TransferText"
	box.add_theme_font_override("font",ThemeDB.fallback_font)
	box.add_theme_font_size_override("font_size",17)
	box.add_theme_color_override("font_color",TEXT_PRIMARY)
	box.add_theme_stylebox_override("normal",HudStyle.style(ROW_COLOR,BORDER,2,7))
	HudStyle.place(p,box,r.TransferText)
	controls.TransferText = box
	_label(p,"TransferStatus",r.TransferStatus,"",17,TEXT_MUTED)
	_action(p,"TransferCopy",r.TransferCopy,"Copy to Clipboard",_copy_transfer)
	_action(p,"TransferFile",r.TransferFile,"Save to File",_transfer_file)
	_action(p,"TransferApply",r.TransferApply,"Import",_apply_transfer)
	_action(p,"TransferClose",r.TransferClose,"Close",close_transfer)
	_transfer_overlay.hide()

func _in_menu() -> bool:
	var game = model.host()
	return game != null and game.offline_menu != null and game.offline_menu.menu_open

func can_open() -> bool:
	var game = model.host()
	if game == null:
		return true
	if not _in_menu() and (game._game_over_visible() or game._lobby_ended()):
		return false
	if (game.pause_menu != null and game.pause_menu.menu_open) or (game.local_save != null and game.local_save.menu_open) or (game.bot_editor != null and game.bot_editor.menu_open) or (game.after_game != null and game.after_game.summary_open):
		return false
	if _in_menu():
		return int(game.offline_menu.active_view) in [OfflineMenuData.VIEW_MAIN,OfflineMenuData.VIEW_NEW_GAME]
	return not ((game.area != null and game.area.is_open()) or game.is_carousel_open() or game.is_additional_picks_open() or game.is_unique_pick_open() or (game.atlas_panel != null and game.atlas_panel.is_open()) or (game.unit_detail != null and game.unit_detail.is_open()) or (game.pve_panel != null and game.pve_panel.is_open()))

func _suspend_host() -> void:
	var game = model.host()
	if game == null or _host_suspended:
		return
	_host_mode = game.process_mode
	_host_suspended = true
	game.process_mode = Node.PROCESS_MODE_DISABLED
	for child in game.get_children():
		if child != self and (child is CanvasLayer or child == game.offline_menu_panel or child == game.dps_meter_panel):
			_hidden_layers.append({"node":weakref(child),"visible":child.visible})
			child.hide()

func _resume_host() -> void:
	for entry in _hidden_layers:
		var node = entry.node.get_ref()
		if is_instance_valid(node):
			node.visible = bool(entry.visible)
	_hidden_layers.clear()
	var game = model.host()
	if _host_suspended and is_instance_valid(game) and not game.is_queued_for_deletion():
		game.process_mode = _host_mode
	_host_suspended = false

func set_menu_open(value: bool) -> void:
	if model.menu_open == value or (value and not can_open()):
		return
	model.menu_open = value
	_confirm = ""
	if value:
		_suspend_host()
		opened.emit()
	else:
		close_transfer()
		_moving = false
		_resume_host()
		closed.emit()
	var game = model.host()
	if game != null:
		game._sync_timer_pauses()
	refresh()
	sync_triggers()

func set_tab(tab: String) -> void:
	if tab == "tier":
		tab = "tiers"
	if tab not in ["planner","wheel","tiers"]:
		return
	active_tab = tab
	_confirm = ""
	refresh()

func show_synergy(type: String) -> void:
	if model.select_synergy(type):
		if not type in TeamPlannerData.species_types(model.inspected_species):
			model.inspected_species = ""
		_member_page = 0
		_inspect_stars = 1
		set_tab("wheel")

func sync_triggers() -> void:
	if not is_instance_valid(menu_button):
		return
	var allowed: bool = can_open() and not model.menu_open
	menu_button.visible = allowed and _in_menu()
	game_button.visible = allowed and not _in_menu() and model.host() != null
	overlay_root.visible = model.menu_open
	_sync_highlights()

func _process(_delta: float) -> void:
	sync_triggers()

func _exit_tree() -> void:
	_clear_highlights()
	_resume_host()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE and model.menu_open:
		if _transfer_overlay.visible:
			close_transfer()
		else:
			set_menu_open(false)
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F9:
		var game = model.host()
		if not model.menu_open and game != null and game.pause_menu != null and not game.pause_menu.action_for_keycode(KEY_F9).is_empty():
			return
		if model.menu_open or can_open():
			set_menu_open(not model.menu_open)
			get_viewport().set_input_as_handled()

func _clear_highlights() -> void:
	for node in shop_highlights:
		if is_instance_valid(node):
			node.hide()
			node.queue_free()
	shop_highlights.clear()

func _sync_highlights() -> void:
	var game = model.host()
	if game == null or game.shop_view == null or game.shop == null:
		_clear_highlights()
		return
	var allowed: bool = model.highlight_shop and not _in_menu() and not model.menu_open and can_open()
	shop_highlights.clear()
	for i in range(game.shop_view.cards.size()):
		var shop_card: Button = game.shop_view.cards[i]
		var badge: Panel = shop_card.get_node_or_null("TeamPlannerHighlight") as Panel
		var planned: bool = allowed and i < game.shop.slots.size() and model.is_planned(str(game.shop.slots[i]))
		if planned and badge == null:
			badge = Panel.new()
			badge.name = "TeamPlannerHighlight"
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge.add_theme_stylebox_override("panel",HudStyle.style(Color.TRANSPARENT,Color("#44e0fa"),3,8))
			HudStyle.place(shop_card,badge,Rect2(Vector2.ZERO,shop_card.size))
			var label: Label = _label(badge,"PlanBadge",Rect2(4,3,58,25),"PLAN",14,Color("#ffffff"),false)
			label.add_theme_stylebox_override("normal",HudStyle.style(Color("#126078"),Color("#44e0fa"),1,4))
		if badge != null:
			badge.visible = planned
			shop_highlights.append(badge)

func _name_changed(value: String) -> void:
	_confirm = ""
	model.set_name(value)
	controls.Status.text = model.status_message

func _toggle_highlight() -> void:
	model.set_highlight(not model.highlight_shop)
	refresh()

func _confirm_action(key: String, message: String) -> bool:
	if _confirm == key:
		_confirm = ""
		return true
	_confirm = key
	model.status_message = message
	refresh()
	return false

func _plan_action(action: String) -> void:
	if action in ["New","Load","CopyTeam"] and model.dirty:
		if not _confirm_action(action+_selected_id,"Unsaved edits. Click again to discard."):
			return
	if action in ["Overwrite","Delete"]:
		if not _confirm_action(action+_selected_id,"Click again to confirm " + action.to_lower() + "."):
			return
	_confirm = ""
	match action:
		"New": model.new_plan()
		"Save": model.save_plan()
		"SaveCopy": model.save_copy()
		"Load": model.load_plan(_selected_id)
		"Overwrite": model.overwrite_plan(_selected_id)
		"Delete": model.delete_plan(_selected_id)
		"CopyTeam": model.copy_current_team()
		"Export": 
			open_transfer("plan",false)
			return
		"Import":
			open_transfer("plan",true)
			return
	_selected_id = str(model.plan.id)
	refresh()

func _choose_plan(i: int) -> void:
	var index: int = _library_page*7+i
	if index < model.library.size():
		_selected_id = str(model.library[index].id)
		_confirm = ""
		refresh()

func _toggle_move() -> void:
	_moving = not _moving and not model.selected_unit().is_empty()
	refresh()

func _cell(x: int,y: int) -> void:
	_confirm = ""
	if _moving:
		model.move_unit(model.selected_x,model.selected_y,x,y)
		_moving = false
	else:
		model.select_cell(x,y)
	refresh()

func _cell_input(event: InputEvent,x: int,y: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		model.remove_unit(x,y)
		_moving = false
		_confirm = ""
		refresh()
		get_viewport().set_input_as_handled()

func _picker_tab(mode: String) -> void:
	picker_mode = mode
	_picker_page = 0
	_query = ""
	controls.Search.text = ""
	refresh()

func _search(value: String) -> void:
	_query = value
	_picker_page = 0
	_refresh_picker()

func _filter_changed(index: int) -> void:
	_filter = index
	_picker_page = 0
	_refresh_picker()

func picker_entries() -> Array:
	if picker_mode == "items":
		var out: Array = []
		for id in TeamPlannerData.catalog().item_ids:
			if str(id).contains(_query.to_lower()) or ItemData.name_of(str(id)).to_lower().contains(_query.to_lower()):
				out.append(id)
		return out
	var pool: String = TeamPlannerData.POOLS[_filter] if _filter <= 5 else "All"
	var type: String = str(TeamPlannerData.synergy_ids()[_filter-6]) if _filter >= 6 else ""
	return TeamPlannerData.filter_species(type,pool,_query)

func _pick(i: int) -> void:
	var entries: Array = picker_entries()
	var index: int = _picker_page*8+i
	if index >= entries.size():
		return
	if picker_mode == "pokemon":
		model.add_species(str(entries[index]))
	else:
		model.equip_item(str(entries[index]))
	_confirm = ""
	refresh()

func _stars(n: int) -> void:
	model.set_stars(n)
	_confirm = ""
	refresh()

func _unequip(index: int) -> void:
	model.remove_item(index)
	_confirm = ""
	refresh()

func _remove() -> void:
	model.remove_unit(model.selected_x,model.selected_y)
	_confirm = ""
	refresh()

func _inspect_selected() -> void:
	var unit: Dictionary = model.selected_unit()
	if unit.is_empty():
		return
	model.inspect_species(str(unit.name))
	_inspect_stars = int(unit.stars)
	var types: Array = TeamPlannerData.species_types(str(unit.name))
	if not types.is_empty():
		model.select_synergy(str(types[0]))
	_member_page = 0
	set_tab("wheel")

func _choose_team_synergy(i: int) -> void:
	var entries: Array = model.synergy_entries()
	var index: int = _synergy_page*8+i
	if index < entries.size():
		show_synergy(str(entries[index].type))

func _spin() -> void:
	show_synergy(model.spin_synergy())

func _wheel_step(delta: int) -> void:
	var ids: Array = TeamPlannerData.synergy_ids()
	show_synergy(str(ids[posmod(ids.find(model.selected_synergy)+delta,ids.size())]))

func _member(i: int) -> void:
	var entries: Array = TeamPlannerData.filter_species(model.selected_synergy)
	var index: int = _member_page*6+i
	if index < entries.size():
		model.inspect_species(str(entries[index]))
		_inspect_stars = 1
		refresh()

func _add_inspected() -> void:
	if not model.inspected_species.is_empty() and model.add_species(model.inspected_species):
		set_tab("planner")
	else:
		refresh()

func _rank_inspected() -> void:
	if model.inspected_species.is_empty():
		return
	model.tier_species = model.inspected_species
	_tier_type = ""
	_tier_pool = "All"
	controls.TierSynergyFilter.select(0)
	controls.TierPoolFilter.select(0)
	var index: int = tiers_index(model.tier_of(model.tier_species),model.tier_species)
	_tier_page = maxi(0,floori(float(index)/10.0))
	set_tab("tiers")

func tiers_index(tier: String,species: String) -> int:
	return tier_entries(tier).find(species)

func tier_entries(tier: String) -> Array:
	var allowed: Array = TeamPlannerData.filter_species(_tier_type,_tier_pool)
	var out: Array = []
	for id in model.tiers.get(tier,[]):
		if id in allowed:
			out.append(id)
	return out

func _tier_filter(index: int,kind: String) -> void:
	if kind == "type":
		_tier_type = "" if index == 0 else str(TeamPlannerData.synergy_ids()[index-1])
	else:
		_tier_pool = TeamPlannerData.POOLS[index]
	_tier_page = 0
	refresh()

func _choose_rank(rank: String,i: int) -> void:
	var entries: Array = tier_entries(rank)
	var index: int = _tier_page*10+i
	if index < entries.size():
		model.tier_species = str(entries[index])
		_confirm = ""
		refresh()

func _assign_rank(rank: String) -> void:
	model.assign_tier(model.tier_species,rank)
	_confirm = ""
	refresh()

func _tier_action(action: String) -> void:
	if action in ["TierLoad","TierReset"] and model.tier_dirty and not _confirm_action(action,"Unsaved tier edits. Click again to discard."):
		return
	_confirm = ""
	match action:
		"TierUp": model.move_tier(model.tier_species,-1)
		"TierDown": model.move_tier(model.tier_species,1)
		"TierSave": model.save_tiers()
		"TierLoad": model.load_tiers()
		"TierReset": model.reset_tiers()
		"TierExport":
			open_transfer("tiers",false)
			return
		"TierImport":
			open_transfer("tiers",true)
			return
		"TierAdd":
			if model.add_species(model.tier_species):
				set_tab("planner")
				return
		"TierInspect":
			if model.inspect_species(model.tier_species):
				_inspect_stars = 1
				var types: Array = TeamPlannerData.species_types(model.tier_species)
				if not types.is_empty():
					model.select_synergy(str(types[0]))
				set_tab("wheel")
				return
	refresh()

func _page_count(n: int,per_page: int) -> int:
	return maxi(1,ceili(float(n)/float(per_page)))

func _page(kind: String,delta: int) -> void:
	match kind:
		"library": _library_page += delta
		"picker": _picker_page += delta
		"synergy": _synergy_page += delta
		"members": _member_page += delta
		"tier": _tier_page += delta
	refresh()

func _update_page(prefix: String,page: int,count: int) -> void:
	controls[prefix+"Page"].text = "%d / %d" % [page+1,count]
	controls[prefix+"Prev"].disabled = page <= 0
	controls[prefix+"Next"].disabled = page >= count-1

func open_transfer(kind: String, importing: bool) -> void:
	_transfer_kind = "plan" if kind == "plan" else "tiers"
	_importing = importing
	_transfer_overlay.show()
	card.hide()
	controls.TransferTitle.text = ("Import " if importing else "Export ") + ("team plan" if kind == "plan" else "tier list")
	controls.TransferText.text = "" if importing else (model.export_plan() if kind == "plan" else model.export_tiers())
	controls.TransferText.editable = importing
	controls.TransferStatus.text = "Paste JSON or load the exported file." if importing else "Copy JSON or save it to a local file."
	controls.TransferCopy.visible = not importing
	controls.TransferApply.visible = importing
	controls.TransferFile.text = "Load Exported File" if importing else "Save to File"

func close_transfer() -> void:
	if is_instance_valid(_transfer_overlay):
		_transfer_overlay.hide()
		card.show()

func _copy_transfer() -> void:
	DisplayServer.clipboard_set(str(controls.TransferText.text))
	controls.TransferStatus.text = "Copied to clipboard."

func _transfer_file() -> void:
	var ok: bool = model.import_file(_transfer_kind) if _importing else model.export_file(_transfer_kind)
	controls.TransferStatus.text = model.status_message
	if ok and _importing:
		_selected_id = str(model.plan.id)
		close_transfer()
		refresh()

func _apply_transfer() -> void:
	var raw: String = str(controls.TransferText.text)
	var ok: bool = model.import_plan(raw) if _transfer_kind == "plan" else model.import_tiers(raw)
	controls.TransferStatus.text = model.status_message
	if ok:
		_selected_id = str(model.plan.id)
		close_transfer()
		refresh()

func _tile(button: Button,icon_rect: Rect2,label_rect: Rect2,font_size: int) -> void:
	_image(button,"Portrait",icon_rect,false)
	_label(button,"Caption",label_rect,"",font_size,TEXT_PRIMARY,false)

func _fit_caption(label: Label,value: String,initial: int) -> void:
	label.text = value
	var font_size: int = initial
	while font_size > 9 and ThemeDB.fallback_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > label.size.x:
		font_size -= 1
	label.add_theme_font_override("font",_font(font_size,label.size.y))
	label.add_theme_font_size_override("font_size",font_size)

func _icon_button(key: String,text: String,path: String,enabled: bool,selected: bool = false) -> void:
	var b: Button = controls[key]
	var portrait: TextureRect = b.get_node_or_null("Portrait") as TextureRect
	if portrait != null:
		b.text = ""
		portrait.texture = _texture(path)
		var caption: Label = b.get_node("Caption")
		_fit_caption(caption,text,13 if key.begins_with("Wheel") or key.begins_with("Cell") else 14)
	else:
		b.text = text
		b.icon = _texture(path)
		b.expand_icon = true
	if key.begins_with("Item") or key.begins_with("Synergy"):
		b.add_theme_constant_override("icon_max_width",32)
	b.disabled = not enabled
	_style_button(b,selected)
	b.tooltip_text = text

func _refresh_library() -> void:
	if not controls.Name.has_focus():
		controls.Name.text = str(model.plan.name)
	controls.Highlight.set_pressed_no_signal(model.highlight_shop)
	controls.Highlight.text = ("✓ " if model.highlight_shop else "☐ ")+"Highlight in Shop"
	var pages: int = _page_count(model.library.size(),7)
	_library_page = clampi(_library_page,0,pages-1)
	_update_page("Library",_library_page,pages)
	for i in range(7):
		var index: int = _library_page*7+i
		var exists: bool = index < model.library.size()
		var p: Dictionary = model.library[index] if exists else {}
		_icon_button("Library%d"%i,str(p.get("name","")),"",exists,exists and p.id == _selected_id)
	var selected: bool = model.saved_index(_selected_id) >= 0
	for key in ["Load","Overwrite","Delete"]:
		controls[key].disabled = not selected
	controls.SaveCopy.disabled = model.library.size() >= 50
	var game = model.host()
	controls.CopyTeam.disabled = game == null or _in_menu()

func _refresh_board() -> void:
	for y in range(4):
		for x in range(8):
			var key: String = "Cell%d_%d"%[x,y]
			var u: Dictionary = model.unit_at(x,y)
			var selected: bool = x == model.selected_x and y == model.selected_y
			if u.is_empty():
				_icon_button(key,"Bench" if y == 0 else "＋","",true,selected)
				controls[key].get_node("Details").text = ""
			else:
				var name_text: String = TeamPlannerData.display_name(str(u.name),int(u.stars))
				_icon_button(key,name_text,TeamPlannerData.portrait_path(str(u.name),int(u.stars)),true,selected)
				controls[key].get_node("Details").text = "%d ★ · %d/3 items"%[int(u.stars),u.items.size()]
				controls[key].tooltip_text = name_text + " · " + ", ".join(PackedStringArray(u.items))
	controls.Move.text = "Choose destination" if _moving else "Move Selected"
	controls.Move.disabled = model.selected_unit().is_empty()
	var owned: int = 0
	for entry in model.checklist():
		owned += mini(int(entry.owned),int(entry.planned))
	controls.TeamCount.text = "%d / 9 active   ·   %d / 10 total   ·   %d owned"%[model.active_count(),model.plan.board.size(),owned]
	var entries: Array = model.synergy_entries()
	var pages: int = _page_count(entries.size(),8)
	_synergy_page = clampi(_synergy_page,0,pages-1)
	_update_page("Synergy",_synergy_page,pages)
	for i in range(8):
		var index: int = _synergy_page*8+i
		var key: String = "Synergy%d"%i
		if index >= entries.size():
			_icon_button(key,"","",false)
		else:
			var entry: Dictionary = entries[index]
			var type: String = str(entry.type)
			_icon_button(key,"%s · %d · Tier %d"%[TeamPlannerData.synergy_name(type),int(entry.count),int(entry.tier)],str(TeamPlannerData.synergy_texts().get(type,{}).get("icon","")),true)
			if int(entry.tier) > 0:
				controls[key].add_theme_stylebox_override("normal",HudStyle.style(ACTIVE_COLOR,BORDER,2,7))

func _refresh_picker() -> void:
	_style_button(controls.PokemonTab,picker_mode == "pokemon")
	_style_button(controls.ItemsTab,picker_mode == "items")
	controls.Filter.disabled = picker_mode == "items"
	controls.Search.placeholder_text = "Search Pokémon" if picker_mode == "pokemon" else "Search items"
	var entries: Array = picker_entries()
	var pages: int = _page_count(entries.size(),8)
	_picker_page = clampi(_picker_page,0,pages-1)
	_update_page("Picker",_picker_page,pages)
	for i in range(8):
		var index: int = _picker_page*8+i
		var key: String = "Pick%d"%i
		var id: String = str(entries[index]) if index < entries.size() else ""
		var title: String = ""
		var path: String = ""
		if not id.is_empty():
			title = TeamPlannerData.display_name(id) if picker_mode == "pokemon" else ItemData.name_of(id)
			path = TeamPlannerData.portrait_path(id) if picker_mode == "pokemon" else ItemData.icon_path(id)
		_icon_button(key,title,path,not id.is_empty())
		controls[key].add_theme_constant_override("icon_max_width",40)
	var u: Dictionary = model.selected_unit()
	controls.Selected.text = "Select a Pokémon" if u.is_empty() else TeamPlannerData.display_name(str(u.name),int(u.stars))
	for i in range(1,4):
		controls["Star%d"%i].disabled = u.is_empty() or i > TeamPlannerData.max_stars(str(u.get("name","")))
		_style_button(controls["Star%d"%i],not u.is_empty() and int(u.stars)==i)
	for i in range(3):
		var item: String = str(u.items[i]) if not u.is_empty() and i < u.items.size() else ""
		_icon_button("Item%d"%i,"Empty item slot" if item.is_empty() else ItemData.name_of(item)+" · remove",ItemData.icon_path(item) if not item.is_empty() else "",not item.is_empty())
	controls.Remove.disabled = u.is_empty()
	controls.InspectSelected.disabled = u.is_empty()

func _refresh_wheel() -> void:
	var type: String = model.selected_synergy
	var info: Dictionary = TeamPlannerData.synergy_texts().get(type,{})
	var ids: Array = TeamPlannerData.synergy_ids()
	for i in range(ids.size()):
		_style_button(controls["Wheel%d"%i],str(ids[i]) == type)
	var count: int = model.synergy_count(type)
	var icon: Texture2D = _texture(str(info.get("icon","")))
	controls.WheelIcon.texture = icon
	controls.DetailIcon.texture = icon
	controls.WheelCenter.text = TeamPlannerData.synergy_name(type)
	controls.WheelInfo.text = "%d in your team"%count
	controls.DetailTitle.text = "%s · %d in team"%[TeamPlannerData.synergy_name(type),count]
	controls.DetailDescription.text = str(info.get("description",""))
	var reached: int = -1
	var breaks: Array = info.get("tiers",[])
	for i in range(breaks.size()):
		if count >= int(breaks[i].threshold):
			reached = i
	for i in range(4):
		var label: RichTextLabel = controls["Break%d"%i]
		label.visible = i < breaks.size()
		if i < breaks.size():
			var b: Dictionary = breaks[i]
			var note: String = " · Partly active" if b.status == "D" else (" · Not yet active" if b.status == "M" else "")
			label.text = "(%d) %s%s\n%s"%[int(b.threshold),str(b.name),note,str(b.text)]
			label.add_theme_stylebox_override("normal",HudStyle.style(ACTIVE_COLOR if i == reached else CARD_COLOR,BORDER,1,5))
	var members: Array = TeamPlannerData.filter_species(type)
	var pages: int = _page_count(members.size(),6)
	_member_page = clampi(_member_page,0,pages-1)
	_update_page("Members",_member_page,pages)
	controls.MembersTitle.text = "%d Pokémon"%members.size() if not members.is_empty() else "No shipped Pokémon"
	for i in range(6):
		var index: int = _member_page*6+i
		var id: String = str(members[index]) if index < members.size() else ""
		_icon_button("Member%d"%i,TeamPlannerData.display_name(id) if not id.is_empty() else "",TeamPlannerData.portrait_path(id),not id.is_empty(),id == model.inspected_species and not id.is_empty())
	var species: String = model.inspected_species
	var cat: Dictionary = TeamPlannerData.catalog()
	var exists: bool = cat.species.has(species)
	controls.InspectPortrait.texture = _texture(TeamPlannerData.portrait_path(species,_inspect_stars))
	controls.InspectName.text = "Select a Pokémon" if not exists else "%s · %d★ · %s · %s"%[TeamPlannerData.display_name(species,_inspect_stars),_inspect_stars,str(cat.groups[species]),TeamPlannerData.rarity_of(species)]
	controls.InspectTypes.text = ", ".join(PackedStringArray(TeamPlannerData.species_types(species)))
	controls.InspectStats.text = ""
	if exists:
		var s: Dictionary = cat.species[species]
		controls.InspectStats.text = "HP %d  ATK %d  DEF %d  SPE DEF %d  Speed %d  PP %d  Range %d"%[int(s.get("hp",0)),int(s.get("atk",0)),int(s.get("defense",0)),int(s.get("special_defense",0)),int(s.get("speed",0)),int(s.get("max_pp",0)),int(s.get("range",1))]
	_fit_caption(controls.InspectName,str(controls.InspectName.text),20)
	_fit_caption(controls.InspectTypes,str(controls.InspectTypes.text),16)
	_fit_caption(controls.InspectStats,str(controls.InspectStats.text),16)
	controls.AddInspected.disabled = not exists
	controls.RankInspected.disabled = not exists

func _refresh_tiers() -> void:
	var total: int = 0
	var largest: int = 0
	for rank in TeamPlannerData.TIERS:
		var n: int = tier_entries(rank).size()
		total += n
		largest = maxi(largest,n)
	var pages: int = _page_count(largest,10)
	_tier_page = clampi(_tier_page,0,pages-1)
	_update_page("Tier",_tier_page,pages)
	controls.TierCount.text = "%d Pokémon · Local ranking"%total
	for rank in TeamPlannerData.TIERS:
		var entries: Array = tier_entries(rank)
		controls["TierLabel"+rank].text = rank
		controls["TierLabel"+rank].tooltip_text = "%d Pokémon"%entries.size()
		for i in range(10):
			var index: int = _tier_page*10+i
			var id: String = str(entries[index]) if index < entries.size() else ""
			_icon_button("Tier%s%d"%[rank,i],TeamPlannerData.display_name(id) if not id.is_empty() else "",TeamPlannerData.portrait_path(id),not id.is_empty(),id == model.tier_species and not id.is_empty())
	var selected: bool = not model.tier_species.is_empty()
	controls.TierSelected.text = "Select a Pokémon" if not selected else TeamPlannerData.display_name(model.tier_species)+" · "+model.tier_of(model.tier_species)
	for rank in TeamPlannerData.TIERS:
		controls["Assign"+rank].disabled = not selected
		_style_button(controls["Assign"+rank],selected and model.tier_of(model.tier_species) == rank)
	for key in ["TierUp","TierDown","TierAdd","TierInspect"]:
		controls[key].disabled = not selected

func refresh() -> void:
	if not is_instance_valid(card):
		return
	controls.PlannerView.visible = active_tab == "planner"
	controls.WheelView.visible = active_tab == "wheel"
	controls.TierView.visible = active_tab == "tiers"
	_style_button(controls.TabPlanner,active_tab == "planner")
	_style_button(controls.TabWheel,active_tab == "wheel")
	_style_button(controls.TabTiers,active_tab == "tiers")
	_refresh_library()
	_refresh_board()
	_refresh_picker()
	_refresh_wheel()
	_refresh_tiers()
	controls.Status.text = model.status_message
