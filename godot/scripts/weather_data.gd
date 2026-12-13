extends RefCounted
class_name WeatherData

const PATH = "res://data/weather.json"
const OPS = ["speed_flat","crit_chance","dodge","luck","pp_per_sec","ap_flat","atk_ratio","heal_ratio","status_duration_ratio","damage_per_second","lightning"]

static func _number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _integer(value: Variant) -> bool:
	return _number(value) and floorf(float(value)) == float(value)

static func _between(value: Variant, low: float, high: float) -> bool:
	return _number(value) and float(value) >= low and float(value) <= high

static func _nonempty(value: Variant) -> bool:
	return value is String and not value.is_empty()

static func _color(value: Variant) -> bool:
	return value is String and Color.html_is_valid(value)

static func validate(config: Variant) -> bool:
	if not config is Dictionary or not _integer(config.get("version")) or int(config.version) != 1:
		return false
	var order: Variant = config.get("order")
	var entries: Variant = config.get("weathers")
	if not order is Array or order.size() != 13 or not "NEUTRAL" in order or not entries is Dictionary or entries.size() != order.size():
		return false
	var seen: Dictionary = {}
	for id in order:
		if not _nonempty(id) or seen.has(id) or not entries.has(id):
			return false
		seen[id] = true
		var w: Variant = entries[id]
		if not w is Dictionary:
			return false
		for key in ["name","summary","description"]:
			if not _nonempty(w.get(key)):
				return false
		if not w.get("effects") is Array or not w.get("not_ported") is Array:
			return false
		for op in w.effects:
			if not op is Dictionary or not op.get("op") in OPS:
				return false
		for note in w.not_ported:
			if not note is String:
				return false
		if not _color(w.get("tint")) or not _color(w.get("badge_color")) or not _between(w.get("tint_alpha"),0,1):
			return false
		var p: Variant = w.get("particles")
		if not p is Dictionary or not p.get("shape") in ["streak","dot"] or not _integer(p.get("count")) or not _between(p.count,0,300):
			return false
		var v: Variant = p.get("velocity")
		if not v is Array or v.size() != 2 or not _number(v[0]) or not _number(v[1]):
			return false
		if not _number(p.get("size")) or float(p.get("size")) < 0 or not _number(p.get("length")) or float(p.length) < 0 or not _between(p.get("alpha"),0,1) or not _color(p.get("color")):
			return false
		if not w.get("icon") is String or not w.icon.begins_with("res://"):
			return false
	var mapping: Variant = config.get("synergy_weather")
	if not mapping is Dictionary:
		return false
	for t in mapping:
		if not mapping[t] in order:
			return false
	var sel: Variant = config.get("selection")
	if not sel is Dictionary or not sel.get("modes") is Array or not sel.get("mode") in sel.modes:
		return false
	var seen_modes: Dictionary = {}
	for mode in sel.modes:
		if not mode in ["derived","random","off"] or seen_modes.has(mode):
			return false
		seen_modes[mode] = true
	var thresholds: Variant = sel.get("thresholds",{})
	if not thresholds is Dictionary:
		return false
	for id in order:
		var n: Variant = thresholds.get(id,sel.get("default_threshold"))
		if not _integer(n) or int(n) < 1:
			return false
	var pool: Variant = sel.get("random_pool")
	if not pool is Array or pool.is_empty():
		return false
	var seen_pool: Dictionary = {}
	for id in pool:
		if not id in order or id == "NEUTRAL" or seen_pool.has(id):
			return false
		seen_pool[id] = true
	var r: Variant = config.get("rng")
	var overlay: Variant = config.get("overlay")
	if not r is Dictionary or not _integer(r.get("seed_offset")) or not _integer(r.get("stage_stride")) or int(r.stage_stride) < 1:
		return false
	if not overlay is Dictionary or not _between(overlay.get("max_tint_alpha"),0,1) or not _integer(overlay.get("seed")) or not _integer(overlay.get("flash_ms")) or int(overlay.flash_ms) < 1 or not _integer(overlay.get("feather_px")) or int(overlay.feather_px) < 0:
		return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if validate(raw):
			return raw
	return {}

static func ids(config: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.assign(config.get("order",[]))
	return out

static func is_weather(config: Dictionary, id: String) -> bool:
	return id in ids(config)

static func entry(config: Dictionary, id: String) -> Dictionary:
	var w: Dictionary = config.get("weathers",{}).get(id,{})
	return w.duplicate(true)

static func name_of(config: Dictionary, id: String) -> String:
	return str(entry(config,id).get("name",""))

static func summary_of(config: Dictionary, id: String) -> String:
	return str(entry(config,id).get("summary",""))

static func description_of(config: Dictionary, id: String) -> String:
	return str(entry(config,id).get("description",""))

static func synergy_of(config: Dictionary, id: String) -> String:
	return str(entry(config,id).get("synergy",""))

static func effects(config: Dictionary, id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(entry(config,id).get("effects",[]))
	return out

static func not_ported(config: Dictionary, id: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(entry(config,id).get("not_ported",[]))
	return out

static func weather_for_type(config: Dictionary, synergy_type: String) -> String:
	return str(config.get("synergy_weather",{}).get(synergy_type,""))

static func threshold(config: Dictionary, id: String) -> int:
	var selection: Dictionary = config.get("selection",{})
	return int(selection.get("thresholds",{}).get(id,selection.get("default_threshold",8)))

static func selection_mode(config: Dictionary) -> String:
	return str(config.get("selection",{}).get("mode","derived"))

static func random_pool(config: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.assign(config.get("selection",{}).get("random_pool",[]))
	return out

static func tint(config: Dictionary, id: String) -> Color:
	var w: Dictionary = entry(config,id)
	var color: Color = Color(str(w.get("tint","#ffffff")))
	color.a = minf(float(w.get("tint_alpha",0)),float(config.get("overlay",{}).get("max_tint_alpha",0.35)))
	return color

static func badge_color(config: Dictionary, id: String) -> Color:
	return Color(str(entry(config,id).get("badge_color","#4a5568")))

static func particles(config: Dictionary, id: String) -> Dictionary:
	return entry(config,id).get("particles",{})

static func icon_path(config: Dictionary, id: String) -> String:
	return str(entry(config,id).get("icon",""))
