class_name EmeraData
extends RefCounted

const PATH := "res://data/emeras.json"
const NODE_TYPES := ["start","step","keystone","legendary","encounter","condition","item","buff"]
const STATUSES := ["implemented","pathway","locked_in_port"]
static var active_params: Dictionary = {}
static var _config: Dictionary = {}
static var _loaded := false

static func reset_cache() -> void:
	_config = {}
	_loaded = false

static func cache_loaded() -> bool:
	return _loaded

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v))

static func _positive_int(v: Variant) -> bool:
	return _number(v) and float(v) >= 1 and floorf(float(v)) == float(v)

static func validate(c: Dictionary) -> bool:
	for key in ["emera_rules","view","icons","sounds","looplet","items","nodes"]:
		if not c.get(key) is Dictionary:
			return false
	for key in ["version","unlock_stage","spoink_rerolls_per_emera"]:
		if not _positive_int(c.get(key)):
			return false
	if not c.get("connections") is Array or c.nodes.is_empty():
		return false
	for key in ["first_grant_round","grant_per_completed_round_when_next_round_above","amount"]:
		if not _positive_int(c.emera_rules.get(key)):
			return false
	if not c.emera_rules.get("pvp_only") is bool:
		return false
	for key in ["viewbox","initial_scale","min_scale","max_scale"]:
		if not _positive_int(c.view.get(key)):
			return false
	if not c.view.get("node_radius") is Dictionary:
		return false
	for kind in NODE_TYPES:
		if not _positive_int(c.view.node_radius.get(kind)):
			return false
	if not c.looplet.get("buffs") is Dictionary or not c.looplet.get("buff_order") is Array or not c.looplet.get("buff_text") is Dictionary:
		return false
	if not _positive_int(c.looplet.get("base_shield")) or not _positive_int(c.looplet.get("full_set_safeguard_ms")) or not c.looplet.get("item_id") is String:
		return false
	var used := {}
	for buff in c.looplet.buff_order:
		if not buff is String or used.has(buff) or not c.looplet.buffs.get(buff) is Dictionary:
			return false
		used[buff] = true
	if used.size() != c.looplet.buffs.size():
		return false
	var item: Variant = c.items.get("looplet")
	if not item is Dictionary:
		return false
	for key in ["id","name","kind","icon","effect_status","description"]:
		if not item.get(key) is String or str(item[key]).is_empty():
			return false
	if not item.get("stats") is Dictionary:
		return false
	var adj := {}
	var starts := 0
	for id in c.nodes:
		var n: Variant = c.nodes[id]
		if not id is String or not n is Dictionary or n.get("id") != id:
			return false
		if n.get("type") not in NODE_TYPES or n.get("status") not in STATUSES:
			return false
		if not _number(n.get("x")) or not _number(n.get("y")):
			return false
		for key in ["title","description","icon"]:
			if not n.get(key) is String or str(n[key]).strip_edges().is_empty():
				return false
		if not n.get("effect") is Dictionary:
			return false
		if n.type == "start":
			starts += 1
			if id != "root":
				return false
		if n.type == "buff":
			var buff: Variant = n.get("buff")
			if not buff is String or not used.has(buff) or c.looplet.buffs[buff].get("node") != id:
				return false
		adj[id] = []
	if starts != 1:
		return false
	for buff in used:
		var id: Variant = c.looplet.buffs[buff].get("node")
		if not id is String or not c.nodes.has(id) or c.nodes[id].get("buff") != buff:
			return false
	for link in c.connections:
		if not link is Array or link.size() != 2:
			return false
		var a: Variant = link[0]
		var b: Variant = link[1]
		if not a is String or not b is String or a == b or not adj.has(a) or not adj.has(b) or b in adj[a]:
			return false
		adj[a].append(b)
		adj[b].append(a)
	var seen := {"root":true}
	var queue: Array[String] = ["root"]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		for other in adj[id]:
			if not seen.has(other):
				seen[other] = true
				queue.append(other)
	return seen.size() == c.nodes.size()

static func load_config() -> Dictionary:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(PATH):
			var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
			if raw is Dictionary and validate(raw):
				_config = raw
		if _config.is_empty():
			push_warning("Missing or invalid Emera configuration: " + PATH)
	return _config

static func node(id: String) -> Dictionary:
	return load_config().get("nodes", {}).get(id, {})

static func node_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(load_config().get("nodes", {}).keys())
	return ids

static func nodes_of_type(kind: String) -> Array[String]:
	var ids: Array[String] = []
	for id in node_ids():
		if node(id).type == kind:
			ids.append(id)
	return ids

static func neighbors(id: String) -> Array[String]:
	var ids: Array[String] = []
	for link in connections():
		if link[0] == id:
			ids.append(link[1])
		elif link[1] == id:
			ids.append(link[0])
	return ids

static func connections() -> Array:
	return load_config().get("connections", [])

static func view() -> Dictionary:
	return load_config().get("view", {})

static func looplet() -> Dictionary:
	return load_config().get("looplet", {})

static func buff_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(looplet().get("buff_order", []))
	return ids

static func buff_node(buff: String) -> String:
	return str(buff_spec(buff).get("node", ""))

static func buff_spec(buff: String) -> Dictionary:
	return looplet().get("buffs", {}).get(buff, {})

static func extra_item(id: String) -> Dictionary:
	return load_config().get("items", {}).get(id, {})

static func icon(key: String) -> Texture2D:
	return UnitView._get_cached_texture(str(load_config().get("icons", {}).get(key, "")))

static func node_icon(id: String) -> Texture2D:
	return UnitView._get_cached_texture(str(node(id).get("icon", "")))

static func distance_from_root(id: String) -> int:
	if node(id).is_empty():
		return -1
	var dist := {"root":0}
	var queue: Array[String] = ["root"]
	while not queue.is_empty():
		var next: String = queue.pop_front()
		if next == id:
			return int(dist[next])
		for other in neighbors(next):
			if not dist.has(other):
				dist[other] = int(dist[next]) + 1
				queue.append(other)
	return -1

static func tooltip_suffix(id: String) -> String:
	if id != "looplet":
		return ""
	var sealed: Array = active_params.get("sealed", [])
	var text := ""
	var full := true
	for buff in buff_ids():
		var is_sealed := sealed.has(buff)
		full = full and is_sealed
		text += "\n%s (%s): %s" % [buff.capitalize(), "sealed" if is_sealed else "not sealed", looplet().get("buff_text", {}).get(buff, "")]
	if full and not buff_ids().is_empty():
		text += "\nFull set: Safeguard for 5 s at the start of combat."
	return text
