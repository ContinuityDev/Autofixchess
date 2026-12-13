extends Node2D
class_name BerryBadgeLayer

var board: BoardView
var config: Dictionary = {}
var held: Dictionary = {}
var _textures: Dictionary = {}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func render(p_held: Dictionary) -> void:
	held = p_held.duplicate()
	queue_redraw()

func badge_entries() -> Array:
	var out: Array = []
	if board == null:
		return out
	var keys: Array = held.keys()
	keys.sort()
	for id in keys:
		var node: UnitView = board.unit_nodes.get(id) as UnitView
		if is_instance_valid(node):
			out.append({"unit": str(id), "berry": str(held[id]), "rect": BerryLayout.badge_rect(node.global_position)})
	return out

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path, "Texture2D") else null
	return _textures[path] as Texture2D

func _draw() -> void:
	for e in badge_entries():
		var rect: Rect2 = e.rect
		var center: Vector2 = to_local(rect.get_center())
		draw_circle(center, BerryLayout.BADGE_SIZE / 2.0, BerryLayout.BADGE_FILL)
		var tex: Texture2D = _texture(BerryData.icon_path(config, str(e.berry)))
		if tex != null:
			var dimensions: Vector2 = Vector2(BerryLayout.BADGE_ICON, BerryLayout.BADGE_ICON)
			draw_texture_rect(tex, Rect2(center - dimensions / 2.0, dimensions), false)
