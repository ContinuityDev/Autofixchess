extends CanvasLayer
class_name BotEditorPanel
signal opened
signal closed
const TEXT_PRIMARY: Color = Color(0.96, 0.97, 1.0, 1.0)
const TEXT_MUTED: Color = Color(0.76, 0.81, 0.91, 1.0)
const CARD_COLOR: Color = Color(0.09, 0.12, 0.19, 0.98)
const ROW_COLOR: Color = Color(0.13, 0.17, 0.26, 0.98)
const BUTTON_COLOR: Color = Color(0.20, 0.26, 0.37, 1.0)
const SELECTED_COLOR: Color = Color(0.17, 0.42, 0.68, 1.0)
const BORDER: Color = Color(0.31, 0.38, 0.51, 1.0)
var config: Dictionary = {}
var model: BotEditorModel
var menu_button: Button
var menu_toggle: Button
var overlay_root: Control
var card: Panel
var controls: Dictionary = {}
var picker_mode: String = "pokemon"
var library_mode: String = "saved"
var chosen_species: String = "pikachu"
var moving: bool = false
const FILTERS: Array[String] = ["All", "Base", "Wave 1", "Wave 2", "Wave 3", "Unique"]

var _triggers: Control
var _library_page: int = 0
var _picker_page: int = 0
var _filter: int = 0
var _query: String = ""
var _selected_id: String = ""
var _confirm_delete: String = ""
var _confirm_close: bool = false
var _transfer_overlay: Control
var _importing: bool = false
var _drag_cell: Vector2i = Vector2i(-1,-1)
var _textures: Dictionary = {}
var _font_cache: Dictionary = {}
var _hidden_layers: Array[Dictionary] = []
var _host_mode: int = Node.PROCESS_MODE_INHERIT
var _host_suspended: bool = false
var _refreshing: bool = false

func _init(p_config: Dictionary = {}, p_model: BotEditorModel = null) -> void:
	config = BotEditorData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	model = p_model if p_model != null else BotEditorModel.new(config)

func _ready() -> void:
	name = "BotEditorPanel"
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_triggers = Control.new()
	_triggers.name = "MenuTriggers"
	_triggers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_triggers)
	_triggers.size = BotEditorLayout.OVERLAY.size
	menu_button = _button(_triggers,"MenuButton",BotEditorLayout.MENU_BUTTON,"Bot Editor",23)
	menu_button.pressed.connect(set_menu_open.bind(true))
	menu_toggle = _button(_triggers,"MenuToggle",BotEditorLayout.MENU_TOGGLE,"Include Custom Bots",20)
	menu_toggle.toggle_mode = true
	menu_toggle.toggled.connect(_include)
	overlay_root = Control.new()
	overlay_root.name = "BotEditorRoot"
	overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_root)
	overlay_root.size = BotEditorLayout.OVERLAY.size
	var bg: TextureRect = _image(overlay_root,"Background",BotEditorLayout.OVERLAY)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.texture = _texture(str(config.get("background","res://assets/backgrounds/crystal_cave1.png")))
	var shade: ColorRect = ColorRect.new()
	shade.name = "Scrim"
	shade.color = Color(0.015,0.025,0.055,0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(overlay_root,shade,BotEditorLayout.OVERLAY)
	card = _panel(overlay_root,"Card",BotEditorLayout.CARD,CARD_COLOR)
	_build_header()
	_build_left()
	_build_center()
	_build_right()
	_build_transfer()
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

func _image(parent: Control, key: String, rect: Rect2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.name = key
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudStyle.place(parent,node,rect)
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

func _build_header() -> void:
	var r: Dictionary = BotEditorLayout.rects()
	_label(card,"Title",r.Title,str(config.get("title","Bot Editor")),34)
	_label(card,"Subtitle",r.Subtitle,str(config.get("subtitle","Create offline bots")),18,TEXT_MUTED)
	_action(card,"Close",r.Close,"Close",_request_close,22)
	_action(card,"AvatarPrev",r.AvatarPrev,"‹",_avatar.bind(-1),26)
	controls["Avatar"] = _image(card,"Avatar",r.Avatar)
	_action(card,"AvatarNext",r.AvatarNext,"›",_avatar.bind(1),26)
	_label(card,"NameLabel",r.NameLabel,"Name",17)
	_edit(card,"Name",r.Name,"Bot name",32).text_changed.connect(_metadata.bind("name"))
	_label(card,"AuthorLabel",r.AuthorLabel,"Author",17)
	_edit(card,"Author",r.Author,"Author",32).text_changed.connect(_metadata.bind("author"))
	_action(card,"EloMinus",r.EloMinus,"−",_elo.bind(-25))
	_label(card,"Elo",r.Elo,"",20)
	_action(card,"EloPlus",r.EloPlus,"+",_elo.bind(25))
	_action(card,"IncludeCustom",r.IncludeCustom,"",_toggle_include,20)
	_action(card,"SelectionMode",r.SelectionMode,"",_toggle_prefer,20)
	_panel(card,"Left",r.Left,ROW_COLOR)
	_panel(card,"Center",r.Center,ROW_COLOR)
	_panel(card,"Right",r.Right,ROW_COLOR)
	_label(card,"Status",r.Status,"",18,TEXT_MUTED)

func _build_left() -> void:
	var p: Control = controls.Left
	var r: Dictionary = BotEditorLayout.left()
	_action(p,"SavedTab",r.SavedTab,"Saved Bots",_library_tab.bind("saved"))
	_action(p,"BuiltinTab",r.BuiltinTab,"Templates",_library_tab.bind("builtin"))
	for i in range(8):
		_action(p,"Library%d"%i,r["Library%d"%i],"",_select_library.bind(i),17)
	_action(p,"LibraryPrev",r.LibraryPrev,"Prev",_page_library.bind(-1))
	_label(p,"LibraryPage",r.LibraryPage,"",17)
	_action(p,"LibraryNext",r.LibraryNext,"Next",_page_library.bind(1))
	_action(p,"Load",r.Load,"Load",_load_selected)
	_action(p,"Enable",r.Enable,"Disable",_enable_selected)
	_action(p,"New",r.New,"New",_draft_action.bind("new_bot"))
	_action(p,"Save",r.Save,"Save",_draft_action.bind("save_bot"))
	_action(p,"Overwrite",r.Overwrite,"Overwrite",_overwrite,16)
	_action(p,"SaveCopy",r.SaveCopy,"Save as Copy",_draft_action.bind("save_copy"),16)
	_action(p,"Delete",r.Delete,"Delete Saved",_delete_selected,16)
	_action(p,"Export",r.Export,"Export JSON",_open_transfer.bind(false),16)
	_action(p,"Import",r.Import,"Import JSON",_open_transfer.bind(true),16)

func _build_center() -> void:
	var p: Control = controls.Center
	var r: Dictionary = BotEditorLayout.center()
	_action(p,"StepPrev",r.StepPrev,"Prev",_step.bind(-1))
	_label(p,"StepLabel",r.StepLabel,"",21)
	_action(p,"StepNext",r.StepNext,"Next",_step.bind(1))
	_action(p,"RoundsMinus",r.RoundsMinus,"−",_rounds.bind(-1))
	_label(p,"RoundsLabel",r.RoundsLabel,"",20)
	_action(p,"RoundsPlus",r.RoundsPlus,"+",_rounds.bind(1))
	_action(p,"AddStep",r.AddStep,"Add Step",_draft_action.bind("add_step"))
	_action(p,"DuplicateStep",r.DuplicateStep,"Duplicate",_draft_action.bind("duplicate_step"))
	_action(p,"DeleteStep",r.DeleteStep,"Delete Step",_draft_action.bind("delete_step"))
	_action(p,"StepUp",r.StepUp,"Move Earlier",_move_step.bind(-1))
	_action(p,"StepDown",r.StepDown,"Move Later",_move_step.bind(1))
	_label(p,"BoardHint",r.BoardHint,"",17,TEXT_MUTED)
	_action(p,"Move",r.Move,"Move Selected",_toggle_move,17)
	for y in range(4):
		for x in range(8):
			var key: String = "Cell%d_%d" % [x,y]
			var cell_button: Button = _action(p,key,r[key],"",_cell_clicked.bind(x,y),16)
			cell_button.gui_input.connect(_cell_input.bind(x,y))
			_image(cell_button,"Portrait",Rect2(30,3,49,49))
			_label(cell_button,"UnitName",Rect2(3,53,103,20),"",13,TEXT_PRIMARY,false)
			_label(cell_button,"Details",Rect2(3,74,103,17),"",11,TEXT_MUTED,false)
	_label(p,"TeamCount",r.TeamCount,"",20)
	_label(p,"SynergyTitle",r.SynergyTitle,"Active Synergies",19,TEXT_MUTED)
	for i in range(6):
		_label(p,"Synergy%d"%i,r["Synergy%d"%i],"",17)

func _build_right() -> void:
	var p: Control = controls.Right
	var r: Dictionary = BotEditorLayout.right()
	_action(p,"PokemonTab",r.PokemonTab,"Pokémon",_picker_tab.bind("pokemon"))
	_action(p,"ItemsTab",r.ItemsTab,"Items",_picker_tab.bind("items"))
	_edit(p,"Search",r.Search,"Search Pokémon…").text_changed.connect(_search)
	_action(p,"Filter",r.Filter,"All",_next_filter)
	for i in range(8):
		var node: Button = _action(p,"Pick%d"%i,r["Pick%d"%i],"",_pick.bind(i))
		_image(node,"Icon",Rect2(5,5,44,44))
		_label(node,"Caption",Rect2(53,4,119,46),"",14,TEXT_PRIMARY,false)
	_action(p,"PickerPrev",r.PickerPrev,"Prev",_page_picker.bind(-1))
	_label(p,"PickerPage",r.PickerPage,"",17)
	_action(p,"PickerNext",r.PickerNext,"Next",_page_picker.bind(1))
	_label(p,"Selected",r.Selected,"",18)
	for i in range(1,4):
		_action(p,"Star%d"%i,r["Star%d"%i],"%d ★"%i,_stars.bind(i),20)
	for i in range(3):
		_action(p,"Item%d"%i,r["Item%d"%i],"",_remove_item.bind(i),17)
	_action(p,"Remove",r.Remove,"Remove Unit",_remove_selected)
	_action(p,"SetAvatar",r.SetAvatar,"Use as Avatar",_use_avatar,17)

func _build_transfer() -> void:
	_transfer_overlay = Control.new()
	_transfer_overlay.name = "TransferOverlay"
	_transfer_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	HudStyle.place(overlay_root,_transfer_overlay,BotEditorLayout.OVERLAY)
	var p: Panel = _panel(_transfer_overlay,"TransferCard",BotEditorLayout.TRANSFER,CARD_COLOR)
	var r: Dictionary = BotEditorLayout.transfer()
	_label(p,"TransferTitle",r.TransferTitle,"Bot JSON",34)
	var box: TextEdit = TextEdit.new()
	box.name = "TransferText"
	box.add_theme_font_override("font",ThemeDB.fallback_font)
	box.add_theme_font_size_override("font_size",17)
	box.add_theme_color_override("font_color",TEXT_PRIMARY)
	box.add_theme_stylebox_override("normal",HudStyle.style(ROW_COLOR,BORDER,2,7))
	HudStyle.place(p,box,r.TransferText)
	controls["TransferText"] = box
	_action(p,"TransferCopy",r.TransferCopy,"Copy to Clipboard",_copy_transfer)
	_action(p,"TransferApply",r.TransferApply,"Import",_apply_transfer)
	_action(p,"TransferClose",r.TransferClose,"Close",_close_transfer)
	_transfer_overlay.hide()

func can_open() -> bool:
	var game = model.host()
	return game != null and game.offline_menu != null and game.offline_menu.menu_open and int(game.offline_menu.active_view) in [OfflineMenuData.VIEW_MAIN,OfflineMenuData.VIEW_NEW_GAME] and (game.local_save == null or not game.local_save.menu_open)

func _suspend_host() -> void:
	var game = model.host()
	if game == null or _host_suspended:
		return
	_host_mode = game.process_mode
	_host_suspended = true
	game.process_mode = Node.PROCESS_MODE_DISABLED
	for layer_node in [game.offline_menu_panel,game.local_save_panel,game.stage_audio_panel]:
		if is_instance_valid(layer_node):
			_hidden_layers.append({"node":weakref(layer_node),"visible":layer_node.visible})
			layer_node.hide()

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
	if model.menu_open == value:
		return
	if value and not can_open():
		return
	if value:
		model.menu_open = true
		_confirm_close = false
		_suspend_host()
		opened.emit()
	else:
		if model.dirty and not _confirm_close:
			_confirm_close = true
			model.status_message = "Unsaved changes. Close again to discard them."
			refresh()
			return
		if model.dirty:
			if not model.load_bot(str(model.bot.id)):
				model.new_bot()
		_confirm_close = false
		model.menu_open = false
		_transfer_overlay.hide()
		moving = false
		_resume_host()
		closed.emit()
	var game = model.host()
	if game != null:
		game._sync_timer_pauses()
	model.sync_menu(true)
	refresh()
	sync_triggers()

func _request_close() -> void:
	set_menu_open(false)

func sync_triggers() -> void:
	if not is_instance_valid(menu_button):
		return
	var show_buttons: bool = can_open() and not model.menu_open
	menu_button.visible = show_buttons
	menu_toggle.visible = show_buttons
	menu_toggle.set_pressed_no_signal(model.include_custom)
	menu_toggle.text = ("✓ " if model.include_custom else "☐ ") + "Include Custom Bots"
	overlay_root.visible = model.menu_open

func _process(_delta: float) -> void:
	model.sync_menu()
	sync_triggers()

func _exit_tree() -> void:
	if _host_suspended:
		_resume_host()

func _metadata(value: String,key: String) -> void:
	if _refreshing:
		return
	model.set_metadata(key,value)
	_confirm_close = false
	controls.Status.text = model.status_message

func _avatar(delta: int) -> void:
	var ids: Array = BotEditorData.catalog().species_ids
	var i: int = ids.find(model.bot.avatar)
	model.set_metadata("avatar",str(ids[posmod(i+delta,ids.size())]))
	_changed()

func _elo(delta: int) -> void:
	model.set_metadata("elo",clampi(int(model.bot.elo)+delta,500,1600))
	_changed()

func _include(value: bool) -> void:
	model.set_include_custom(value)
	refresh()
	sync_triggers()

func _toggle_include() -> void:
	_include(not model.include_custom)

func _toggle_prefer() -> void:
	model.set_prefer_custom(not model.prefer_custom)
	refresh()

func _changed() -> void:
	_confirm_close = false
	_confirm_delete = ""
	refresh()

func _draft_action(method: String) -> void:
	if method in ["save_bot","save_copy"] and (not BotEditorData.valid_text(controls.Name.text) or not BotEditorData.valid_text(controls.Author.text)):
		model.status_message = "Name and author must have 1–32 characters."
		refresh()
		return
	controls.Name.release_focus()
	controls.Author.release_focus()
	var ok: bool = bool(model.call(method))
	if ok and method in ["save_bot","save_copy"]:
		library_mode = "saved"
		_selected_id = str(model.bot.id)
		_library_page = maxi(0,floori(float(model.library.size()-1)/8.0))
	moving = false
	_changed()

func _library_entries() -> Array:
	return model.library if library_mode == "saved" else model.builtins

func _library_tab(mode: String) -> void:
	library_mode = mode
	_library_page = 0
	_selected_id = ""
	_changed()

func _page_library(delta: int) -> void:
	_library_page += delta
	_changed()

func _select_library(i: int) -> void:
	var entries: Array = _library_entries()
	var index: int = _library_page * 8 + i
	if index < entries.size():
		_selected_id = str(entries[index].id)
	_changed()

func _load_selected() -> void:
	controls.Name.release_focus()
	controls.Author.release_focus()
	if library_mode == "saved":
		model.load_bot(_selected_id)
	else:
		model.clone_builtin(_selected_id)
	moving = false
	_changed()

func _enable_selected() -> void:
	if library_mode == "saved" and not _selected_id.is_empty():
		model.set_bot_enabled(_selected_id,_selected_id in model.disabled_ids)
	_changed()

func _overwrite() -> void:
	var id: String = _selected_id if library_mode == "saved" else ""
	if model.overwrite_bot(id):
		_selected_id = str(model.bot.id)
	_changed()

func _delete_selected() -> void:
	if library_mode != "saved" or _selected_id.is_empty():
		return
	if _confirm_delete != _selected_id:
		_confirm_delete = _selected_id
		model.status_message = "Click Delete Saved again to confirm."
		refresh()
		return
	model.delete_bot(_selected_id)
	_selected_id = ""
	_changed()

func _step(delta: int) -> void:
	model.switch_step(model.active_step+delta)
	moving = false
	_changed()

func _rounds(delta: int) -> void:
	model.set_rounds(int(model.bot.steps[model.active_step].roundsRequired)+delta)
	_changed()

func _move_step(delta: int) -> void:
	model.move_step(delta)
	moving = false
	_changed()

func _toggle_move() -> void:
	moving = not moving and not model.selected_unit().is_empty()
	_changed()

func _cell_clicked(x: int,y: int) -> void:
	if moving and not model.selected_unit().is_empty():
		model.move_unit(model.selected_x,model.selected_y,x,y)
		moving = false
	elif not model.unit_at(x,y).is_empty():
		model.select_cell(x,y)
	elif picker_mode == "pokemon" and not chosen_species.is_empty():
		model.place_unit(chosen_species,x,y,1)
	else:
		model.select_cell(x,y)
	_changed()

func _cell_input(event: InputEvent,x: int,y: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			model.remove_unit(x,y)
			moving = false
			_changed()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_LEFT and not model.unit_at(x,y).is_empty():
			_drag_cell = Vector2i(x,y)

func _input(event: InputEvent) -> void:
	if not model.menu_open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _transfer_overlay.visible:
			_close_transfer()
		else:
			_request_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and _drag_cell.x >= 0:
		var origin_cell: Vector2i = _drag_cell
		_drag_cell = Vector2i(-1,-1)
		var point: Vector2 = event.position
		for y in range(4):
			for x in range(8):
				if controls["Cell%d_%d"%[x,y]].get_global_rect().has_point(point) and Vector2i(x,y) != origin_cell:
					model.move_unit(origin_cell.x,origin_cell.y,x,y)
					moving = false
					_changed()
					# Let the source button receive release so its press state resets.
					return

func _picker_tab(mode: String) -> void:
	picker_mode = mode
	_query = ""
	controls.Search.text = ""
	_picker_page = 0
	moving = false
	_changed()

func _search(value: String) -> void:
	_query = value.strip_edges().to_lower()
	_picker_page = 0
	refresh()

func _next_filter() -> void:
	_filter = (_filter+1)%FILTERS.size()
	_picker_page = 0
	refresh()

func _picker_entries() -> Array:
	var cat: Dictionary = BotEditorData.catalog()
	var source: Array = cat.species_ids if picker_mode == "pokemon" else cat.item_ids
	var out: Array = []
	for id in source:
		if picker_mode == "pokemon" and _filter != 0 and cat.groups[id] != FILTERS[_filter]:
			continue
		var label: String = BotEditorData.display_name(id) if picker_mode == "pokemon" else ItemData.name_of(id)
		if _query.is_empty() or str(id).contains(_query) or label.to_lower().contains(_query):
			out.append(id)
	return out

func _page_picker(delta: int) -> void:
	_picker_page += delta
	refresh()

func _pick(i: int) -> void:
	var entries: Array = _picker_entries()
	var index: int = _picker_page*8+i
	if index >= entries.size():
		return
	if picker_mode == "pokemon":
		chosen_species = str(entries[index])
		moving = false
	else:
		model.equip_item(str(entries[index]))
	_changed()

func _stars(star: int) -> void:
	model.set_stars(star)
	_changed()

func _remove_item(index: int) -> void:
	model.remove_item(index)
	_changed()

func _remove_selected() -> void:
	model.remove_unit(model.selected_x,model.selected_y)
	moving = false
	_changed()

func _use_avatar() -> void:
	var u: Dictionary = model.selected_unit()
	if not u.is_empty():
		model.set_metadata("avatar",str(u.name))
	_changed()

func _open_transfer(importing: bool) -> void:
	var value: String = "" if importing else model.export_json()
	if not importing and value.is_empty():
		refresh()
		return
	_importing = importing
	controls.TransferTitle.text = "Import Bot JSON" if importing else "Export Bot JSON"
	controls.TransferText.text = value
	controls.TransferText.editable = importing
	controls.TransferApply.visible = importing
	controls.TransferCopy.disabled = importing
	_transfer_overlay.show()
	card.hide()

func _copy_transfer() -> void:
	DisplayServer.clipboard_set(str(controls.TransferText.text))

func _apply_transfer() -> void:
	if _importing and model.import_json(str(controls.TransferText.text)):
		_close_transfer()
		_changed()
	else:
		controls.TransferTitle.text = "Invalid JSON — check the bot and try again"
		controls.TransferTitle.tooltip_text = model.status_message

func _close_transfer() -> void:
	_transfer_overlay.hide()
	card.show()
	refresh()

func _refresh_library() -> void:
	var entries: Array = _library_entries()
	var pages: int = maxi(1,ceili(float(entries.size())/8.0))
	_library_page = clampi(_library_page,0,pages-1)
	controls.LibraryPage.text = "%d / %d" % [_library_page+1,pages]
	controls.LibraryPrev.disabled = _library_page == 0
	controls.LibraryNext.disabled = _library_page+1 >= pages
	_style_button(controls.SavedTab,library_mode == "saved")
	_style_button(controls.BuiltinTab,library_mode == "builtin")
	var has_selected: bool = false
	for i in range(8):
		var row: Button = controls["Library%d"%i]
		var index: int = _library_page*8+i
		row.visible = index < entries.size()
		if index >= entries.size():
			continue
		var entry: Dictionary = entries[index]
		var enabled: bool = entry.id not in model.disabled_ids
		row.text = "%s  ·  %d%s" % [str(entry.name),int(entry.elo),"" if enabled else "  (off)"]
		row.tooltip_text = "%s — %s" % [str(entry.name),str(entry.author)]
		_style_button(row,entry.id == _selected_id)
		has_selected = has_selected or entry.id == _selected_id
	for entry in entries:
		has_selected = has_selected or entry.id == _selected_id
	controls.Load.text = "Load" if library_mode == "saved" else "Clone Template"
	controls.Load.disabled = not has_selected
	controls.Enable.disabled = library_mode != "saved" or not has_selected
	controls.Enable.text = "Enable" if _selected_id in model.disabled_ids else "Disable"
	controls.Delete.disabled = library_mode != "saved" or not has_selected
	controls.Delete.text = "Confirm Delete" if not _confirm_delete.is_empty() else "Delete Saved"

func _refresh_board() -> void:
	var step: int = model.active_step
	var count: int = model.bot.steps.size()
	var rounds: int = int(model.bot.steps[step].roundsRequired)
	controls.StepLabel.text = "Step %d / %d" % [step+1,count]
	controls.StepPrev.disabled = step == 0
	controls.StepNext.disabled = step+1 == count
	controls.AddStep.disabled = count >= 31
	controls.DuplicateStep.disabled = count >= 31
	controls.DeleteStep.disabled = count <= 1
	controls.StepUp.disabled = step == 0
	controls.StepDown.disabled = step+1 == count
	controls.RoundsLabel.text = "Rounds required: %d" % rounds
	controls.RoundsMinus.disabled = step == 0 or rounds <= 1
	controls.RoundsPlus.disabled = step == 0 or rounds >= 30
	controls.Move.disabled = model.selected_unit().is_empty()
	controls.Move.text = "Choose destination" if moving else "Move Selected"
	controls.BoardHint.text = "Placing %s · bottom row is bench · right-click removes" % BotEditorData.display_name(chosen_species)
	for y in range(4):
		for x in range(8):
			var cell_button: Button = controls["Cell%d_%d"%[x,y]]
			var u: Dictionary = model.unit_at(x,y)
			_style_button(cell_button,x == model.selected_x and y == model.selected_y)
			var portrait: TextureRect = cell_button.get_node("Portrait")
			var unit_name: Label = cell_button.get_node("UnitName")
			var details: Label = cell_button.get_node("Details")
			if u.is_empty():
				portrait.texture = null
				unit_name.text = "Bench" if y == 0 else "·"
				details.text = ""
				cell_button.tooltip_text = "%d,%d" % [x,y]
			else:
				portrait.texture = _texture(BotEditorData.portrait_path(str(u.name),int(u.stars)))
				unit_name.text = BotEditorData.display_name(str(u.name),int(u.stars))
				var font_size: int = 13
				while font_size > 10 and ThemeDB.fallback_font.get_string_size(unit_name.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > 103:
					font_size -= 1
				unit_name.add_theme_font_override("font",_font(font_size,20))
				unit_name.add_theme_font_size_override("font_size",font_size)
				details.text = "%d ★  ·  %d/3 items" % [int(u.stars),u.items.size()]
				cell_button.tooltip_text = "%s — %s" % [unit_name.text,", ".join(PackedStringArray(u.items))]
	var team: int = model.team_count()
	controls.TeamCount.text = "Active team %d / 9     ·     Bench %d / 8" % [team,model.current_board().size()-team]
	var synergies: Array = model.active_synergies()
	controls.SynergyTitle.text = "Active Synergies" if not synergies.is_empty() else "Active Synergies — none"
	controls.SynergyTitle.tooltip_text = ""
	var lines: PackedStringArray = []
	for entry in synergies:
		lines.append("%s %d · tier %d" % [str(entry.type).capitalize(),int(entry.count),int(entry.tier)])
	controls.SynergyTitle.tooltip_text = "\n".join(lines)
	for i in range(6):
		controls["Synergy%d"%i].text = lines[i] if i < lines.size() else ""

func _refresh_picker() -> void:
	var entries: Array = _picker_entries()
	var pages: int = maxi(1,ceili(float(entries.size())/8.0))
	_picker_page = clampi(_picker_page,0,pages-1)
	controls.PickerPage.text = "%d / %d" % [_picker_page+1,pages]
	controls.PickerPrev.disabled = _picker_page == 0
	controls.PickerNext.disabled = _picker_page+1 >= pages
	controls.Search.placeholder_text = "Search Pokémon…" if picker_mode == "pokemon" else "Search items…"
	controls.Filter.text = "Filter: " + (FILTERS[_filter] if picker_mode == "pokemon" else "All items")
	controls.Filter.disabled = picker_mode == "items"
	_style_button(controls.PokemonTab,picker_mode == "pokemon")
	_style_button(controls.ItemsTab,picker_mode == "items")
	for i in range(8):
		var node: Button = controls["Pick%d"%i]
		var idx: int = _picker_page*8+i
		node.visible = idx < entries.size()
		if idx >= entries.size():
			continue
		var id: String = str(entries[idx])
		var label: String = BotEditorData.display_name(id) if picker_mode == "pokemon" else ItemData.name_of(id)
		var caption: Label = node.get_node("Caption")
		caption.text = label
		var font_size: int = 14
		while font_size > 10 and ThemeDB.fallback_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > 119:
			font_size -= 1
		caption.add_theme_font_override("font",_font(font_size,46))
		caption.add_theme_font_size_override("font_size",font_size)
		node.get_node("Icon").texture = _texture(BotEditorData.portrait_path(id) if picker_mode == "pokemon" else ItemData.icon_path(id))
		node.tooltip_text = label
		_style_button(node,picker_mode == "pokemon" and id == chosen_species)
	var u: Dictionary = model.selected_unit()
	controls.Selected.text = "Select a unit" if u.is_empty() else BotEditorData.display_name(str(u.name),int(u.stars))
	for i in range(1,4):
		var b: Button = controls["Star%d"%i]
		b.disabled = u.is_empty() or i > BotEditorData.max_stars(str(u.get("name","")))
		_style_button(b,not u.is_empty() and int(u.stars) == i)
	for i in range(3):
		var item: Button = controls["Item%d"%i]
		var exists: bool = not u.is_empty() and i < u.items.size()
		item.disabled = not exists
		item.text = ("Remove " + ItemData.name_of(str(u.items[i]))) if exists else "Empty item slot %d" % (i+1)
	controls.Remove.disabled = u.is_empty()
	controls.SetAvatar.disabled = u.is_empty()

func refresh() -> void:
	if not is_node_ready() or _refreshing or controls.is_empty():
		return
	_refreshing = true
	overlay_root.visible = model.menu_open
	card.visible = not _transfer_overlay.visible
	controls.Avatar.texture = _texture(BotEditorData.portrait_path(str(model.bot.avatar)))
	if not controls.Name.has_focus():
		controls.Name.text = str(model.bot.name)
	if not controls.Author.has_focus():
		controls.Author.text = str(model.bot.author)
	controls.Elo.text = "Elo %d" % int(model.bot.elo)
	controls.IncludeCustom.text = "Custom bots: " + ("On" if model.include_custom else "Off")
	controls.SelectionMode.text = "Prefer custom" if model.prefer_custom else "Mix by difficulty"
	controls.Close.text = "Discard & Close" if _confirm_close else "Close"
	_refresh_library()
	_refresh_board()
	_refresh_picker()
	controls.Status.text = model.status_message
	_refreshing = false
