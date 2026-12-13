extends Control
class_name BerryPanel

signal tree_pressed(index: int)
signal pouch_pressed(slot: int)

var config: Dictionary = {}
var tree_buttons: Array[Button] = []
var pouch_buttons: Array[Button] = []
var pouch_icons: Array[TextureRect] = []
var status_labels: Array[Label] = []
var title_label: Label
var pouch_label: Label
var hint_label: Label
var art: Control
var view: Dictionary = {}
var anim_frame: int = 0
var _elapsed_ms: float = 0.0
var _textures: Dictionary = {}

func _ready() -> void:
	position = BerryLayout.PANEL.position
	size = BerryLayout.PANEL.size
	mouse_filter = MOUSE_FILTER_STOP
	HudStyle.panel(self, Rect2(Vector2.ZERO, size)).add_theme_stylebox_override("panel", HudStyle.box_style(HudStyle.PANEL))
	title_label = HudStyle.compact_label(self, BerryLayout.TITLE, BerryLayout.TITLE_TEXT, 22)
	for i in range(3):
		var rect: Rect2 = BerryLayout.tree_rect(i)
		HudStyle.panel(self, rect, HudStyle.DARK, 3, 8)
		var button: Button = HudStyle.button(self, rect, "")
		button.flat = true
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		button.pressed.connect(_on_tree_pressed.bind(i))
		tree_buttons.append(button)
		status_labels.append(HudStyle.compact_label(self, BerryLayout.status_rect(i), "", 14, HudStyle.MUTED))
	pouch_label = HudStyle.compact_label(self, BerryLayout.POUCH_LABEL, "", 14)
	for j in range(6):
		var rect: Rect2 = BerryLayout.pouch_rect(j)
		var button: Button = HudStyle.button(self, rect, "")
		button.pressed.connect(_on_pouch_pressed.bind(j))
		pouch_buttons.append(button)
		var inset: float = BerryLayout.POUCH_ICON_INSET
		var icon_rect: Rect2 = Rect2(Vector2(inset, inset), rect.size - Vector2(inset, inset) * 2.0)
		pouch_icons.append(HudStyle.icon(button, icon_rect, ""))
	hint_label = HudStyle.compact_label(self, BerryLayout.HINT, BerryLayout.HINT_IDLE, 13)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The overlay is a last sibling, rather than the panel's own draw pass.
	art = Control.new()
	art.name = "TreeArt"
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	HudStyle.place(self, art, Rect2(Vector2.ZERO, size))
	art.draw.connect(_draw_art)

func _on_tree_pressed(i: int) -> void:
	tree_pressed.emit(i)

func _on_pouch_pressed(j: int) -> void:
	pouch_pressed.emit(j)

func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path, "Texture2D") else null
	return _textures[path] as Texture2D

func render(model: BerryModel, grass: int, selected_slot: int) -> void:
	var trees: Array[Dictionary] = []
	for i in range(tree_buttons.size()):
		var unlocked: bool = model.is_unlocked(i, grass)
		var ripe: bool = model.is_ripe(i)
		var stage: int = model.stages[i]
		var status: String = BerryLayout.STATUS_LOCKED
		if unlocked:
			status = BerryLayout.STATUS_PICKED if stage == 0 else (BerryLayout.STATUS_RIPE if ripe else BerryLayout.STATUS_GROWING)
		trees.append({"berry": model.berry_of(i, grass), "stage": stage, "unlocked": unlocked, "ripe": ripe, "golden": model.is_golden(grass), "status": status})
		status_labels[i].text = status
		status_labels[i].add_theme_color_override("font_color", HudStyle.GOLD if unlocked and ripe else HudStyle.MUTED)
		tree_buttons[i].disabled = not model.can_pick(i, grass)
	for j in range(pouch_buttons.size()):
		var occupied: bool = j < model.pouch.size()
		var button: Button = pouch_buttons[j]
		button.disabled = not occupied
		var border: Color = HudStyle.GOLD if occupied and j == selected_slot else Color.BLACK
		for state in ["normal", "hover", "pressed", "disabled"]:
			var fill: Color = HudStyle.DARK.lightened(0.12) if state == "hover" and occupied else HudStyle.DARK
			button.add_theme_stylebox_override(state, HudStyle.style(fill, border, 3, 8))
		pouch_icons[j].texture = _texture(BerryData.icon_path(config, model.pouch[j])) if occupied else null
	pouch_label.text = "Pouch %d/%d" % [model.pouch.size(), model.capacity()]
	var hint: String = BerryLayout.HINT_IDLE
	if selected_slot >= 0 and selected_slot < model.pouch.size():
		hint = BerryLayout.HINT_SELECTED % BerryData.name_of(config, model.pouch[selected_slot])
	hint_label.text = hint
	view = {"trees": trees, "pouch": model.pouch.duplicate(), "hint": hint}
	art.queue_redraw()

func _process(delta: float) -> void:
	if not visible or config.is_empty():
		return
	var frame_ms: float = float(config.trees.frame_ms)
	_elapsed_ms += delta * 1000.0
	if _elapsed_ms >= frame_ms:
		var ticks: int = floori(_elapsed_ms / frame_ms)
		_elapsed_ms -= ticks * frame_ms
		anim_frame = (anim_frame + ticks) % 2
		art.queue_redraw()

func _draw_art() -> void:
	if view.is_empty():
		return
	var trees: Array = view.trees
	for i in range(trees.size()):
		var d: Dictionary = trees[i]
		var unlocked: bool = bool(d.unlocked)
		var berry: String = str(d.berry)
		var stage: int = int(d.stage)
		var tint: Color = Color.WHITE if unlocked else Color(1, 1, 1, BerryLayout.LOCKED_ALPHA)
		var path: String = BerryData.tree_frame_path(config, berry, stage, anim_frame) if unlocked else str(config.trees.crop_frames[0])
		var tex: Texture2D = _texture(path)
		if tex != null:
			art.draw_texture_rect(tex, BerryLayout.tree_sprite_rect(i, tex.get_size()), false, tint)
		for k in range(3):
			art.draw_circle(BerryLayout.pip_center(i, k), BerryLayout.PIP_RADIUS, HudStyle.POSITIVE if unlocked and k < stage else HudStyle.DEEP)
		var preview: Texture2D = _texture(BerryData.icon_path(config, berry))
		if preview != null:
			art.draw_texture_rect(preview, BerryLayout.preview_rect(i), false, tint)
