extends Control
class_name UnitView

static var _texture_cache: Dictionary = {}

var unit_data: UnitData
var is_dragged := false

const UNIT_CENTER := Vector2(37.5, 37.5)

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func set_unit(data: UnitData) -> void:
	unit_data = data
	queue_redraw()

static func _get_cached_texture(path: String) -> Texture2D:
	if _texture_cache.has(path):
		return _texture_cache[path] as Texture2D

	var texture: Texture2D = null

	if ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded is Texture2D:
			texture = loaded as Texture2D

	_texture_cache[path] = texture
	return texture

func _draw() -> void:
	if unit_data == null:
		return

	var sprite_path := "res://assets/pokemon/%s.png" % unit_data.id.split("#")[0]
	var shadow_path := "res://assets/pokemon/%s_shadow.png" % unit_data.id.split("#")[0]

	var sprite := _get_cached_texture(sprite_path)
	var shadow := _get_cached_texture(shadow_path)

	var sprite_modulate := Color.WHITE
	if is_dragged:
		sprite_modulate = Color(1.2, 1.2, 1.2, 1.0)

	if sprite != null:
		var sprite_size := sprite.get_size()
		var sprite_rect := Rect2(
			UNIT_CENTER - sprite_size,
			sprite_size * 2.0
		)

		# Shadows are drawn underneath the Pokémon.
		if shadow != null:
			var shadow_rect := Rect2(
				UNIT_CENTER - sprite_size + Vector2(0, 5),
				sprite_size * 2.0
			)
			draw_texture_rect(
				shadow,
				shadow_rect,
				false,
				Color.WHITE
			)

		draw_texture_rect(
			sprite,
			sprite_rect,
			false,
			sprite_modulate
		)
	else:
		_draw_fallback()

	_draw_unit_labels()

func _draw_fallback() -> void:
	var fill := Color("#D7A84B")

	match unit_data.rarity:
		"Uncommon":
			fill = Color("#63B86D")
		"Rare":
			fill = Color("#5795D0")
		"Epic":
			fill = Color("#A879D4")
		"Ultra":
			fill = Color("#E2A64D")

	if is_dragged:
		fill = fill.lightened(0.25)

	draw_circle(Vector2(37.5, 35.0), 29.0, Color("#17202B"))
	draw_circle(Vector2(37.5, 35.0), 25.0, fill)

func _draw_unit_labels() -> void:
	var stars := ""
	for i in range(unit_data.stars):
		stars += "★"

	# Stars remain at the top of the cell.
	draw_string(
		ThemeDB.fallback_font,
		Vector2(22, 17),
		stars,
		HORIZONTAL_ALIGNMENT_LEFT,
		40,
		12,
		Color("#FFD54A") if unit_data.stars == 3 else Color("#FFF2A8")
	)

	# Unit name remains at the bottom of the cell.
	draw_string(
		ThemeDB.fallback_font,
		Vector2(12, 69),
		unit_data.unit_name.left(9),
		HORIZONTAL_ALIGNMENT_LEFT,
		54,
		11,
		Color.WHITE
	)
