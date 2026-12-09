class_name ItemIcons
extends RefCounted

const BADGE := 18
const PITCH := 17
static var _textures: Dictionary = {}

static func unit_origin() -> Vector2:
	return Vector2(57, 14)

static func combat_origin(p: Vector2) -> Vector2:
	# Sits in the 21px gap between combat cells so long names are never covered.
	return p + Vector2(38, -26)

static func draw(canvas: CanvasItem, items: Array, origin: Vector2) -> void:
	for i in range(mini(3, items.size())):
		var texture := _small_texture(str(items[i]))
		if texture == null:
			continue
		var center := origin + Vector2(9, 9 + PITCH * i)
		canvas.draw_circle(center, BADGE * 0.5, HudStyle.DARK, true, -1, true)
		canvas.draw_arc(center, BADGE * 0.5 - 0.5, 0, TAU, 32, Color.BLACK, 1, true)
		canvas.draw_texture(texture, center - Vector2(7, 7))

static func _small_texture(id: String) -> Texture2D:
	if not _textures.has(id):
		var original := ItemData.icon_texture(id)
		if original == null:
			return null
		var image := original.get_image()
		if image == null or image.is_empty():
			return null
		image.resize(14, 14, Image.INTERPOLATE_LANCZOS)
		_textures[id] = ImageTexture.create_from_image(image)
	return _textures[id] as Texture2D

static func item_at(items: Array, origin: Vector2, point: Vector2) -> String:
	for i in range(mini(3, items.size()) - 1, -1, -1):
		var center := origin + Vector2(9, 9 + PITCH * i)
		if center.distance_to(point) <= BADGE * 0.5:
			var id := str(items[i])
			if ItemData.has_item(id):
				return id
	return ""
