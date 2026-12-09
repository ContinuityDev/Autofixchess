extends RefCounted
class_name ItemData

const PATH := "res://data/items.json"
const STAT_ORDER := ["hp", "atk", "defense", "special_defense", "ap", "speed", "pp", "shield", "crit_chance", "crit_power", "range", "luck"]
const STAT_NAMES := {"hp":"HP", "atk":"ATK", "defense":"DEF", "special_defense":"SPE DEF", "ap":"AP", "speed":"SPEED", "pp":"PP", "shield":"SHIELD", "crit_chance":"CRIT", "crit_power":"CRIT POWER", "range":"RANGE", "luck":"LUCK"}
const STATUSES := ["implemented", "stats_only", "type_grant", "not_modelled"]
static var _config: Dictionary = {}
static var _loaded := false
static var _recipes: Dictionary = {}
static var _icons: Dictionary = {}

static func reset_cache() -> void:
	_config = {}
	_loaded = false
	_recipes.clear()
	_icons.clear()

static func cache_loaded() -> bool:
	return _loaded

static func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floorf(float(value)) == float(value)

static func _pair(a: String, b: String) -> String:
	return a + "|" + b if a <= b else b + "|" + a

static func validate(config: Dictionary) -> bool:
	for key in ["inventory_slots", "max_items_per_unit"]:
		if not _integer(config.get(key)) or int(config[key]) < 1:
			return false
	var components: Variant = config.get("components")
	var items: Variant = config.get("items")
	if not components is Array or not items is Dictionary:
		return false
	var listed := {}
	for id in components:
		if not id is String or id.is_empty() or listed.has(id) or not items.has(id):
			return false
		listed[id] = true
	var recipes := {}
	for id in items:
		var item: Variant = items[id]
		if not id is String or id.is_empty() or not item is Dictionary or item.get("id") != id:
			return false
		var label: Variant = item.get("name")
		if not label is String or label.strip_edges().is_empty():
			return false
		var kind: Variant = item.get("kind")
		if kind not in ["component", "crafted"] or (kind == "component") != listed.has(id):
			return false
		var stats: Variant = item.get("stats")
		if not stats is Dictionary or item.get("effect_status") not in STATUSES:
			return false
		for stat in stats:
			if stat not in STAT_ORDER or not _integer(stats[stat]):
				return false
		if kind == "crafted":
			var recipe: Variant = item.get("recipe")
			if not recipe is Array or recipe.size() != 2 or not listed.has(recipe[0]) or not listed.has(recipe[1]):
				return false
			var pair := _pair(str(recipe[0]), str(recipe[1]))
			if recipes.has(pair):
				return false
			recipes[pair] = id
	return true

static func load_config() -> Dictionary:
	if _loaded:
		return _config
	_loaded = true
	if FileAccess.file_exists(PATH):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if raw is Dictionary and validate(raw):
			_config = raw
			for id in _config.items:
				var item: Dictionary = _config.items[id]
				if item.kind == "crafted":
					_recipes[_pair(str(item.recipe[0]), str(item.recipe[1]))] = id
			return _config
	push_warning("Missing or invalid item configuration: " + PATH)
	return {}

static func get_item(id: String, config: Dictionary = {}) -> Dictionary:
	var source := load_config() if config.is_empty() else config
	var value: Variant = source.get("items", {}).get(id, {})
	return value if value is Dictionary and not value.is_empty() else EmeraData.extra_item(id)

static func has_item(id: String) -> bool:
	return not get_item(id).is_empty()

static func all_ids() -> Array[String]:
	var config := load_config()
	var ids: Array[String] = []
	ids.assign(config.get("components", []))
	for id in config.get("items", {}):
		if not ids.has(id):
			ids.append(str(id))
	return ids

static func is_component(id: String) -> bool:
	return get_item(id).get("kind") == "component"

static func is_crafted(id: String) -> bool:
	return get_item(id).get("kind") == "crafted"

static func name_of(id: String) -> String:
	return str(get_item(id).get("name", id.capitalize()))

static func icon_path(id: String) -> String:
	return str(get_item(id).get("icon", ""))

static func recipe_of(id: String) -> Array:
	return get_item(id).get("recipe", []).duplicate()

static func stats_of(id: String) -> Dictionary:
	return get_item(id).get("stats", {}).duplicate(true)

static func description_of(id: String) -> String:
	return str(get_item(id).get("description", ""))

static func combine(a: String, b: String) -> String:
	load_config()
	if not is_component(a) or not is_component(b):
		return ""
	return str(_recipes.get(_pair(a, b), ""))

static func roll_component(rng: RandomNumberGenerator) -> String:
	var components: Array = load_config().get("components", [])
	if components.is_empty() or rng == null:
		return ""
	return str(components[rng.randi_range(0, components.size() - 1)])

static func describe_stats(id: String) -> String:
	var stats := stats_of(id)
	var order: Array = STAT_ORDER
	# The specification explicitly pins this item's speed-first caption.
	if id == "punching_glove":
		order = ["speed", "atk"]
	var parts := PackedStringArray()
	for stat in order:
		if stats.has(stat):
			var value := int(stats[stat])
			var suffix := "%" if stat in ["crit_chance", "crit_power"] else ""
			parts.append("%s%d%s %s" % ["+" if value >= 0 else "", value, suffix, STAT_NAMES[stat]])
	return ", ".join(parts) if not parts.is_empty() else "No stat bonus"

static func icon_texture(id: String) -> Texture2D:
	if _icons.has(id):
		return _icons[id] as Texture2D
	var path := icon_path(id)
	var texture: Texture2D = null
	if not path.is_empty() and ResourceLoader.exists(path, "Texture2D"):
		texture = load(path) as Texture2D
	_icons[id] = texture
	return texture
