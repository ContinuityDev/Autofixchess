extends RefCounted
class_name CombatRulesData
const PATH: String = "res://data/combat_rules/config.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const IDS: Array[String] = ["burn","poison","paralysis","fatigue","freeze","sleep","silence","wound","charm","confusion","flinch","armor_reduction","curse","curse_vulnerability","curse_weakness","curse_torment","curse_fate","locked","blinded","rune_protect","protect","rage"]

static func is_number(v: Variant) -> bool:
	return v is int or v is float

static func parse_json(text: String) -> Variant:
	var j: JSON = JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data

static func load_config(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = parse_json(FileAccess.get_file_as_string(path))
	return parsed if validate_config(parsed) else {}

static func valid_rect(v: Variant, signed_position: bool = false) -> bool:
	if not v is Array or v.size() != 4:
		return false
	for item in v:
		if not is_number(item):
			return false
	return (signed_position or (v[0] >= 0 and v[1] >= 0)) and v[2] > 0 and v[3] > 0

static func validate_config(c: Variant) -> bool:
	if not c is Dictionary:
		return false
	for pair in [["schema_version",1],["tick_ms",20],["cc_cooldown_ms",1500]]:
		if not is_number(c.get(pair[0])) or int(c[pair[0]])!=int(pair[1]):
			return false
	for key in ["statuses","aliases","pac_status_configs","interactions","crit","dodge","attack","triggers","weather","palette","layout"]:
		if not c.get(key) is Dictionary:
			return false
	if not c.get("order") is Array or c.order.size() != IDS.size() or c.statuses.size() != IDS.size():
		return false
	for i in range(IDS.size()):
		var id: String = IDS[i]
		if c.order[i] != id or not c.statuses.get(id) is Dictionary:
			return false
		var d: Dictionary = c.statuses[id]
		for key in ["name","short","color","icon","description"]:
			if not d.get(key) is String or str(d[key]).is_empty():
				return false
		if not Color.html_is_valid(str(d.color)) or not ResourceLoader.exists(str(d.icon)):
			return false
		if not d.get("kind") in ["negative","positive"] or not d.get("refresh") in ["max","none","stack","curse"] or not is_number(d.get("duration_ms")) or int(d.duration_ms) <= 0:
			return false
	for value in c.aliases.values():
		if not value in IDS:
			return false
	var l: Dictionary = c.layout
	for key in ["viewport","board","badge_area","hp_bar","pp_bar","sprite_body"]:
		if not valid_rect(l.get(key), key in ["hp_bar","pp_bar","sprite_body"]):
			return false
	for key in ["badge_size","float_size","detail_size"]:
		if not l.get(key) is Array or l[key].size() != 2:
			return false
		for n in l[key]:
			if not is_number(n) or float(n) <= 0:
				return false
	for key in ["badge_offsets","float_offsets"]:
		if not l.get(key) is Array or l[key].is_empty():
			return false
		for offset in l[key]:
			if not offset is Array or offset.size() != 2 or not is_number(offset[0]) or not is_number(offset[1]):
				return false
	if not l.get("detail_candidates") is Array or l.detail_candidates.is_empty() or not l.get("detail_controls") is Dictionary:
		return false
	for rect in l.detail_candidates:
		if not valid_rect(rect):
			return false
	for key in ["Title","Close","Stats","AP","Rows","Prev","Page","Next","Summary"]:
		if not valid_rect(l.detail_controls.get(key)):
			return false
	for key in ["badge_gap","max_badges","float_ms","projectile_size","projectile_lift","detail_rows","detail_row_height"]:
		if not is_number(l.get(key)) or float(l[key]) <= 0:
			return false
	for key in ["base_projectile_speed","duration_base_ms","speed_base","speed_factor","default_hit_frame","default_total_frames","max_windup_ratio","ranged_min_range","armor_factor"]:
		if not is_number(c.attack.get(key)) or float(c.attack[key]) <= 0:
			return false
	for key in ["chance_percent","power"]:
		if not is_number(c.crit.get(key)):
			return false
	for key in ["cap_percent","blinded_bonus_percent"]:
		if not is_number(c.dodge.get(key)):
			return false
	for key in ["hard_cc","action_blockers","move_blockers","rage_shortens","skydiving_blocks"]:
		if not c.interactions.get(key) is Array:
			return false
		for id in c.interactions[key]:
			if not id in IDS:
				return false
	for key in ["by_type","cast_overrides","species_overrides"]:
		if not c.triggers.get(key) is Dictionary:
			return false
		for value in c.triggers[key].values():
			if not value in IDS:
				return false
	for key in ["burn_freeze_factor","fire_burn_multiplier","flinch_halt_ms","curse_damage","curse_fate_ms","curse_substatus_ms"]:
		if not is_number(c.interactions.get(key)) or float(c.interactions[key])<=0:
			return false
	if not c.interactions.get("curse_links") is Dictionary:
		return false
	for source in c.interactions.curse_links:
		if not source in IDS or not c.interactions.curse_links[source] in IDS:
			return false
	for key in ["negate_items"]:
		if not c.crit.get(key) is Array:
			return false
	for key in ["ignore_items","disabled_by"]:
		if not c.dodge.get(key) is Array:
			return false
	if not c.triggers.get("enabled") is bool or not c.triggers.get("on_cast") is bool:
		return false
	for key in ["basic_every","basic_chance_percent"]:
		if not is_number(c.triggers.get(key)) or int(c.triggers[key])<=0:
			return false
	if not c.triggers.get("type_order") is Array:
		return false
	for key in c.weather:
		if not c.weather[key] is Dictionary:
			return false
		for id in c.weather[key]:
			if not id in IDS or not is_number(c.weather[key][id]) or float(c.weather[key][id])<=0:
				return false
	for key in ["text","muted","card","row","button","selected","active","border","ap","crit","dodge","ally","enemy"]:
		if not c.palette.get(key) is String or not Color.html_is_valid(str(c.palette[key])):
			return false
	return true

static func normalize(c: Dictionary, id: String) -> String:
	var key: String = id.strip_edges().to_lower()
	if key in IDS:
		return key
	var aliases: Dictionary = c.get("aliases", {})
	for alias in aliases:
		if str(alias).to_lower() == key:
			return str(aliases[alias])
	return ""

static func status(c: Dictionary, id: String) -> Dictionary:
	return c.get("statuses", {}).get(normalize(c,id), {})

static func pac(c: Dictionary, group: String, key: String) -> float:
	return float(c.get("pac_status_configs", {}).get(group, {}).get(key,0))

static func crit_chance(c: Dictionary, bonus: float = 0.0) -> float:
	return clampf(float(c.get("crit", {}).get("chance_percent", 10))/100.0 + bonus,0.0,1.0)

static func crit_multiplier(c: Dictionary, bonus: float = 0.0, reduction: float = 0.0) -> float:
	return 1.0 + (maxf(1.0,float(c.get("crit", {}).get("power",2))+bonus)-1.0)*(1.0-clampf(reduction,0.0,1.0))

static func dodge_chance(c: Dictionary, base: float, blinded: bool = false, luck: float = 0.0) -> float:
	var d: Dictionary = c.get("dodge", {})
	var chance: float = base + (float(d.get("blinded_bonus_percent",50))/100.0 if blinded else 0.0)
	if chance <= 0.0:
		return 0.0
	return clampf(pow(chance,1.0-luck/100.0),0.0,float(d.get("cap_percent",90))/100.0)

static func attack_timing(c: Dictionary, speed: float, distance: int, paralyzed: bool = false, hit_frame: int = -1, total_frames: int = -1) -> Dictionary:
	var a: Dictionary = c.get("attack", {})
	var s: float = maxf(0.0,speed)*(0.5 if paralyzed else 1.0)
	var frames: int = maxi(1,total_frames if total_frames > 0 else int(a.get("default_total_frames",36)))
	var hit: int = maxi(0,hit_frame if hit_frame >= 0 else int(a.get("default_hit_frame",18)))
	var attack_ms: float = float(a.get("duration_base_ms",1000))/(float(a.get("speed_base",0.4))+s*float(a.get("speed_factor",0.007)))
	var windup: float = minf(attack_ms*float(a.get("max_windup_ratio",0.5)),attack_ms*hit/frames)
	var travel: float = maxi(0,distance)*1000.0/(float(a.get("base_projectile_speed",4))*(1.0+s/100.0))
	return {"windup_ms":windup,"travel_ms":travel,"total_ms":windup+travel,"attack_ms":attack_ms}

static func impact_delay(c: Dictionary, total_ms: float) -> int:
	var tick: int = int(c.get("tick_ms",20))
	return (floori(maxf(0.0,total_ms)/tick + 0.00000001)+1)*tick

static func seconds(ms: int) -> String:
	return "%.1fs" % (maxi(0,ms)/1000.0)

static func types_of(c: CombatModel, e: CombatEntity) -> Array:
	if e == null:
		return []
	if not e.types.is_empty():
		return e.types
	if c != null:
		return c.synergy_config.get("species_types", {}).get(e.species, [])
	return []
