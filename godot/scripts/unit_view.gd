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
	if path.is_empty():
		return null
	if _texture_cache.has(path):
		return _texture_cache[path] as Texture2D

	var texture: Texture2D = null

	if ResourceLoader.exists(path):
		var loaded := load(path)
		if loaded is Texture2D:
			texture = loaded as Texture2D

	_texture_cache[path] = texture
	return texture

func form_id() -> String:
	if unit_data == null:
		return ""
	return EvolutionData.form_id(unit_data.id.split("#")[0], unit_data.stars)

func _draw() -> void:
	if unit_data == null:
		return

	var species: String = unit_data.id.split("#")[0]
	var sprite_path := EvolutionData.sprite_path(species, unit_data.stars)
	var shadow_path := EvolutionData.shadow_path(species, unit_data.stars)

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
	ItemIcons.draw(self, unit_data.items, Vector2(1, 17))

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

static var _evolution_config: Dictionary = {}
static var _evolution_loaded := false

static func display_name(species: String, stars: int) -> String:
	if not _evolution_loaded:
		_evolution_config = EvolutionData.load_config()
		_evolution_loaded = true
	var names: Array = _evolution_config.get("names", {}).get(species, [])
	if stars >= 1 and stars <= names.size():
		return str(names[stars - 1])
	return "Bug Nest" if species == "nest" else species.capitalize()

static func name_font_size(value: String) -> int:
	return HudStyle.fit_font_size(HudStyle.font(), value, 72.0, 13, 9)

func label_text() -> String:
	return unit_data.unit_name if unit_data != null else ""

func _draw_unit_labels() -> void:
	StarBadge.draw(self, unit_data.stars, Vector2(37.5, 3))
	var face := HudStyle.font()
	var value := label_text()
	var font_size := name_font_size(value)
	var pos := Vector2(0, 69)
	draw_string_outline(face, pos, value, HORIZONTAL_ALIGNMENT_CENTER, 75, font_size, 4, StarBadge.EDGE)
	draw_string(face, pos, value, HORIZONTAL_ALIGNMENT_CENTER, 75, font_size, Color.WHITE)
