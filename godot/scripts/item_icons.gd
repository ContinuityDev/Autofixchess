class_name ItemIcons
extends RefCounted

static var _textures: Dictionary = {}
static var _backing: StyleBoxFlat

static func draw(canvas: CanvasItem, items: Array, origin: Vector2) -> void:
	for i in range(mini(3, items.size())):
		var id := str(items[i])
		var texture := _small_texture(id)
		if texture == null:
			continue
		var pos := origin + Vector2(0, 18 * i)
		if _backing == null:
			_backing = HudStyle.style(HudStyle.DARK, Color.BLACK, 1, 3)
		canvas.draw_style_box(_backing, Rect2(pos, Vector2(18, 18)))
		canvas.draw_texture(texture, pos + Vector2.ONE)

static func _small_texture(id: String) -> Texture2D:
	if not _textures.has(id):
		var original := ItemData.icon_texture(id)
		if original == null:
			return null
		var image := original.get_image()
		if image == null or image.is_empty():
			return null
		# Pre-filter to native icon size while leaving sprite filtering unchanged.
		image.resize(16, 16, Image.INTERPOLATE_LANCZOS)
		_textures[id] = ImageTexture.create_from_image(image)
	return _textures[id] as Texture2D

static func item_at(items: Array, origin: Vector2, point: Vector2) -> String:
	for i in range(mini(3, items.size())):
		if Rect2(origin + Vector2(0, i * 18), Vector2(18, 18)).has_point(point):
			var id := str(items[i])
			return id if ItemData.has_item(id) else ""
	return ""
