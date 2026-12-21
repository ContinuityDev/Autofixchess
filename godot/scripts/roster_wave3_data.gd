extends RefCounted
class_name RosterWave3Data

# Wave 3 is kept outside data/roster so the older wave loader and tests retain
# their original directory listing. Main adds this config only behind its gate.
const PATH := "res://data/roster_wave3/wave3.json"
const MODE_AUTO := -1
const MODE_OFF := 0
const MODE_ON := 1
const DIRS: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const CLIPS: Array[String] = ["walk", "attack", "ability"]

static func load_raw(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	# JSON's integer tokens are floats on Godot 4.3.
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return {}
	return parser.data

static func _number_is_three(v: Variant) -> bool:
	return (v is int or v is float) and float(v) == 3.0

static func load_config(path: String = PATH) -> Dictionary:
	var raw: Dictionary = load_raw(path)
	if not _number_is_three(raw.get("wave")) or not RosterData.validate_wave(raw):
		return {}
	var out: Dictionary = {"species": {}, "order": [], "hatch": [], "waves": [3]}
	for value in raw.order:
		var sid: String = str(value)
		if out.species.has(sid):
			return {}
		var entry: Dictionary = (raw.species[sid] as Dictionary).duplicate(true)
		entry["wave"] = 3
		out.species[sid] = entry
		out.order.append(sid)
		if bool(raw.get("hatch", false)):
			out.hatch.append(sid)
	return out

static func unique_forms(c: Dictionary) -> Array[String]:
	var forms: Array[String] = []
	var seen: Dictionary = {}
	if not c.get("species") is Dictionary:
		return forms
	for entry in (c.species as Dictionary).values():
		if not entry is Dictionary or not entry.get("forms") is Array:
			continue
		for value in entry.forms:
			if value is String and not seen.has(value):
				seen[value] = true
				forms.append(str(value))
	forms.sort()
	return forms

static func _valid_form_id(value: Variant) -> bool:
	if not value is String:
		return false
	var id: String = value
	if id.is_empty() or id != id.to_lower():
		return false
	for i in range(id.length()):
		var n: int = id.unicode_at(i)
		if not ((n >= 97 and n <= 122) or (n >= 48 and n <= 57) or n == 95):
			return false
	return true

static func validate_assets(c: Dictionary) -> bool:
	if not c.get("species") is Dictionary:
		return false
	for entry in (c.species as Dictionary).values():
		if not entry is Dictionary or not entry.get("forms") is Array or entry.forms.size() != 3:
			return false
		for value in entry.forms:
			if not _valid_form_id(value):
				return false
	var forms: Array[String] = unique_forms(c)
	if forms.is_empty():
		return false
	for form in forms:
		if not _valid_form_id(form):
			return false
		for path in [
			"res://assets/portraits/%s.png" % form,
			"res://assets/pokemon/%s.png" % form,
			"res://assets/pokemon/%s_shadow.png" % form,
			"res://assets/pokemon/anim/%s/anim.json" % form,
		]:
			if not FileAccess.file_exists(path):
				return false
		var directory: String = "res://assets/pokemon/anim8/%s" % form
		var meta: Dictionary = load_raw(directory + "/anim8.json")
		for clip in CLIPS:
			var directions: Variant = meta.get(clip)
			if not directions is Dictionary:
				return false
			for facing in DIRS:
				var info: Variant = directions.get(facing)
				if not info is Dictionary:
					return false
				var frames: Variant = info.get("frames")
				if not (frames is int or frames is float) or not is_finite(float(frames)) or float(frames) < 1.0 or float(frames) != floorf(float(frames)):
					return false
				if not FileAccess.file_exists("%s/%s_%s_0.png" % [directory, clip, facing]):
					return false
	return true

static func validate(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	var config: Dictionary = c
	var waves: Variant = config.get("waves")
	if not waves is Array or waves.size() != 1 or not _number_is_three(waves[0]):
		return false
	if not config.get("order") is Array or not config.get("species") is Dictionary or not config.get("hatch") is Array:
		return false
	# First run the existing per-wave structural checks. RosterData.validate
	# expects an already well-formed merged configuration.
	var as_wave: Dictionary = {"version": 1, "wave": 3, "order": config.order, "species": config.species}
	if not RosterData.validate_wave(as_wave):
		return false
	var earlier: Dictionary = RosterData.load_config(2)
	var unique: Dictionary = UniqueData.load_config()
	if earlier.is_empty() or unique.is_empty():
		return false
	var reserved: Dictionary = {}
	for sid in earlier.species:
		reserved[str(sid)] = true
	for form in unique_forms(earlier):
		reserved[form] = true
	for sid in unique.species:
		reserved[str(sid)] = true
		var entry: Dictionary = unique.species[sid]
		for form in entry.get("forms", []):
			reserved[str(form)] = true
	var seen_ids: Dictionary = {}
	var form_owners: Dictionary = {}
	for sid in config.order:
		if not _valid_form_id(sid) or reserved.has(sid) or seen_ids.has(sid):
			return false
		seen_ids[sid] = true
		var entry: Dictionary = config.species[sid]
		for form in entry.forms:
			if not _valid_form_id(form) or reserved.has(form):
				return false
			# A two-stage family repeats its final form at 3 stars, which is
			# valid. No two different families may share a form.
			if form_owners.has(form) and str(form_owners[form]) != str(sid):
				return false
			form_owners[form] = sid
	var seen_hatch: Dictionary = {}
	for sid in config.hatch:
		if not sid is String or not seen_ids.has(sid) or seen_hatch.has(sid):
			return false
		seen_hatch[sid] = true
	return RosterData.validate(config) and validate_assets(config)

static func merge_into(w3: Dictionary, roster_cfg: Dictionary) -> void:
	if w3.is_empty():
		return
	# Add only: keep all prior families, wave ordering and hatch entries. Clone
	# the records to avoid aliasing the standalone Wave 3 config.
	if not roster_cfg.get("species") is Dictionary:
		roster_cfg["species"] = {}
	for key in ["order", "hatch", "waves"]:
		if not roster_cfg.get(key) is Array:
			roster_cfg[key] = []
	for sid in w3.get("order", []):
		if roster_cfg.species.has(sid):
			continue
		roster_cfg.species[sid] = (w3.species[sid] as Dictionary).duplicate(true)
		roster_cfg.order.append(sid)
		if sid in w3.get("hatch", []) and sid not in roster_cfg.hatch:
			roster_cfg.hatch.append(sid)
	var has_wave: bool = false
	for wave in roster_cfg.waves:
		if _number_is_three(wave):
			has_wave = true
			break
	if not has_wave:
		roster_cfg.waves.append(3)

static func portrait_path_for(species: String, stars: int = 1, evo_cfg: Dictionary = {}) -> String:
	return EvolutionData.portrait_path(species, stars, evo_cfg)

# Return the number of cards whose texture or tooltip actually changed.
# ShopView remains the owner of all card geometry, prices and interactions.
static func fix_shop_portraits(shop_view: ShopView, evo_cfg: Dictionary = {}) -> int:
	if not is_instance_valid(shop_view) or shop_view.model == null or not shop_view.is_node_ready():
		return 0
	var count: int = 0
	var limit: int = mini(shop_view.model.slots.size(), mini(shop_view.sprites.size(), shop_view.cards.size()))
	for i in range(limit):
		var species: String = str(shop_view.model.slots[i])
		if species.is_empty() or EvolutionData.form_id(species, 1, evo_cfg) == species:
			continue
		var path: String = portrait_path_for(species, 1, evo_cfg)
		var texture: Texture2D = UnitView._get_cached_texture(path)
		if texture == null:
			continue
		var sprite: TextureRect = shop_view.sprites[i]
		var card: Button = shop_view.cards[i]
		var tip: String = "%s · %s · %d gold" % [
			UnitView.display_name(species, 1), shop_view.model.tier_of(species), shop_view.model.cost_of(species)
		]
		if sprite.texture != texture or card.tooltip_text != tip:
			sprite.texture = texture
			card.tooltip_text = tip
			count += 1
	return count
