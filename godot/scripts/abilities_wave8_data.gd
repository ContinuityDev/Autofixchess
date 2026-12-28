extends RefCounted
class_name AbilitiesWave8Data

const PATH: String = "res://data/abilities_wave8/config.json"
const ROSTER_PATH: String = "res://data/roster_wave8/wave8.json"
const MODE_AUTO: int = -1
const MODE_OFF: int = 0
const MODE_ON: int = 1
const PATTERNS: Array[String] = ["fire_double_line","mud_heal","agility_speed","fiery_delayed","thrash_confuse","snipe_line","retaliate_hits","slash_crit","tickle_weaken","kowtow_true"]

static func is_int(v: Variant, low: int = 0, high: int = 1000000) -> bool:
	if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
		return false
	return is_finite(float(v)) and float(v) == floorf(float(v)) and float(v) >= low and float(v) <= high

static func same(a: Variant, b: Variant) -> bool:
	if a is int and b is int:
		return a == b
	if (a is int or a is float) and (b is int or b is float):
		return float(a) == float(b)
	if typeof(a) != typeof(b):
		return false
	if a is Dictionary:
		if a.size() != b.size():
			return false
		for key in a:
			if not b.has(key) or not same(a[key], b[key]):
				return false
		return true
	if a is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not same(a[i], b[i]):
				return false
		return true
	return a == b

static func parse_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return parser.data

static func normalize(v: Variant) -> Variant:
	if v is Array:
		var entries: Array = []
		for entry in v:
			entries.append(normalize(entry))
		return entries
	if v is Dictionary:
		var out: Dictionary = {}
		for key in v:
			out[key] = normalize(v[key])
		return out
	if v is float and is_finite(v) and absf(v) < 9.0e15 and v == floorf(v):
		return int(v)
	return v

static func is_text(v: Variant, allow_empty: bool = false) -> bool:
	return typeof(v) == TYPE_STRING and (allow_empty or not v.strip_edges().is_empty())

static func triple(v: Variant) -> bool:
	if not v is Array or v.size() != 3:
		return false
	for entry in v:
		if not is_int(entry):
			return false
	return true

static func _strings(v: Variant, count: int = -1, unique: bool = false) -> bool:
	if not v is Array or (count >= 0 and v.size() != count):
		return false
	var seen: Dictionary = {}
	for entry in v:
		if not is_text(entry) or (unique and seen.has(entry)):
			return false
		seen[entry] = true
	return true

static func _id(v: Variant) -> bool:
	if not is_text(v):
		return false
	for i in range(v.length()):
		var n: int = v.unicode_at(i)
		if not ((n >= 97 and n <= 122) or (n >= 48 and n <= 57) or n == 95):
			return false
	return true

# Read immutable sources, not the process-wide evolution caches (which may
# already include this wave when another Main instance starts).
static func _reserved() -> Dictionary:
	var taken: Dictionary = {}
	var base: Variant = parse_file("res://data/combat_stats.json")
	if base is Dictionary:
		for key in base:
			taken[key] = true
	var economy: Variant = parse_file("res://data/economy.json")
	if economy is Dictionary:
		for key in economy.get("unit_tiers", {}):
			taken[key] = true
	var evolution: Variant = parse_file("res://data/evolution.json")
	if evolution is Dictionary:
		for key in evolution.get("forms", {}):
			taken[key] = true
			for form in evolution.forms[key]:
				taken[form] = true
	var special: Variant = parse_file("res://data/evolutions.json")
	if special is Dictionary:
		for key in special.get("forms", {}):
			taken[key] = true
	var eggs: Variant = parse_file("res://data/eggs.json")
	if eggs is Dictionary:
		for section in ["units", "combat"]:
			for key in eggs.get(section, {}):
				taken[key] = true
	for path in ["res://data/roster/wave1.json", "res://data/roster/wave2.json", "res://data/roster_wave3/wave3.json", "res://data/roster_wave4/wave4.json", "res://data/roster_wave5/wave5.json", "res://data/roster_wave6/wave6.json", "res://data/roster_wave7/wave7.json", "res://data/unique/u1.json"]:
		var earlier: Variant = parse_file(path)
		if earlier is Dictionary:
			for key in earlier.get("species", {}):
				taken[key] = true
				for form in earlier.species[key].get("forms", []):
					taken[form] = true
	return taken

static func validate_roster(w: Variant) -> bool:
	if not w is Dictionary or not is_int(w.get("version"),1,1) or not is_int(w.get("wave"),8,8):
		return false
	if not is_text(w.get("title")) or not is_text(w.get("source")) or not _strings(w.get("order"),10,true) or not w.get("species") is Dictionary or w.species.size() != 10:
		return false
	if typeof(w.get("hatch")) != TYPE_BOOL or not w.get("why") is Dictionary or not w.get("dropped_types") is Dictionary or not w.get("stage_types") is Dictionary:
		return false
	if not _strings(w.get("star_clamps")) or not _strings(w.get("not_ported")):
		return false
	if w.why.size() != w.order.size():
		return false
	for key in w.why:
		if key not in w.order or not is_text(w.why[key]):
			return false
	for key in w.stage_types:
		if key not in w.order or not w.stage_types[key] is Dictionary:
			return false
		for form in w.stage_types[key]:
			if not is_text(form) or not _strings(w.stage_types[key][form]):
				return false
	var taken: Dictionary = _reserved()
	for sid in w.order:
		if not _id(sid) or not w.species.get(sid) is Dictionary:
			return false
		var s: Dictionary = w.species[sid]
		for key in ["name","tier","pac_ability","ability_note","source"]:
			if not is_text(s.get(key)):
				return false
		if s.tier not in ["Common","Uncommon","Rare","Epic","Ultra"]:
			return false
		for key in ["names","forms"]:
			if not _strings(s.get(key),3):
				return false
		if s.forms[0] != sid or not _strings(s.get("types"),-1,true) or s.types.is_empty():
			return false
		# Two-stage lines deliberately reuse their final form at star 3.
		# Reserve each distinct form once; no collision across families.
		if s.forms[0] == s.forms[1] or s.forms[0] == s.forms[2]:
			return false
		var stages: int = 2 if s.forms[1] == s.forms[2] else 3
		if not _strings(s.get("pac"),stages,true) or not _strings(s.get("dex"),stages):
			return false
		for index in range(stages):
			var form: String = s.forms[index]
			if not _id(form) or taken.has(form):
				return false
			taken[form] = true
		if not s.get("combat") is Dictionary or not s.get("star_stats") is Dictionary:
			return false
		var cb: Dictionary = s.combat
		for key in ["hp","atk","defense","special_defense","range","speed","max_pp"]:
			if not is_int(cb.get(key)):
				return false
		if int(cb.hp) < 1 or not is_int(cb.range,1,8) or not cb.get("ability") is Dictionary:
			return false
		var a: Dictionary = cb.ability
		if not is_text(a.get("name")) or a.name != s.pac_ability or not is_text(a.get("type")) or a.type not in ["single","area","line","heal","buff","teleport","noop"]:
			return false
		if not is_int(a.get("power")) or typeof(a.get("requires_target")) != TYPE_BOOL or typeof(a.get("c2")) != TYPE_BOOL or not a.c2:
			return false
		if s.star_stats.size() != 2:
			return false
		for rank in ["2","3"]:
			if not s.star_stats.get(rank) is Dictionary:
				return false
			for key in ["hp","atk","defense","special_defense"]:
				var multiplier: Variant = s.star_stats[rank].get(key)
				if not (multiplier is int or multiplier is float) or not is_finite(float(multiplier)) or float(multiplier) <= 0:
					return false
		if not s.get("pac_stats") is Array or s.pac_stats.size() != stages:
			return false
		for st in s.pac_stats:
			if not st is Dictionary:
				return false
			for key in ["hp","atk","def","speDef","speed","maxPP","range"]:
				if not is_int(st.get(key)):
					return false
	return true

static func validate_config(c: Variant, w: Variant = null) -> bool:
	if not c is Dictionary or not is_int(c.get("schema_version"),1,1):
		return false
	for key in ["roster_path","ap_color","background"]:
		if not is_text(c.get(key)):
			return false
	if c.roster_path != ROSTER_PATH or c.ap_color != "#d172ff" or c.background != "res://assets/backgrounds/crystal_cave1.png":
		return false
	if not _strings(c.get("order"),10,true) or not c.get("abilities") is Dictionary or c.abilities.size() != 10 or not c.get("combat") is Dictionary:
		return false
	if not is_int(c.combat.get("crit_chance_percent"),0,100):
		return false
	for key in ["crit_power_percent","fallback_burn_percent","fallback_tick_ms"]:
		if not is_int(c.combat.get(key),1):
			return false
	if w == null:
		w = parse_file(ROSTER_PATH)
	# Attach also accepts the normalized, merged-loader shape.
	if not w is Dictionary or not w.get("species") is Dictionary:
		return false
	if w.has("version"):
		if not validate_roster(w):
			return false
	elif not _strings(w.get("order"),10,true) or w.species.size() != 10 or not same(w.get("waves"),[8]) or not w.get("hatch") is Array:
		return false
	var patterns: Dictionary = {}
	var owners: Dictionary = {}
	for id in c.order:
		if not c.abilities.get(id) is Dictionary:
			return false
		var a: Dictionary = c.abilities[id]
		for key in ["species","name","source","pattern","description"]:
			if not is_text(a.get(key)):
				return false
		if a.pattern not in PATTERNS or patterns.has(a.pattern) or owners.has(a.species):
			return false
		patterns[a.pattern] = true
		owners[a.species] = true
		if not w.species.get(a.species) is Dictionary:
			return false
		var s: Dictionary = w.species[a.species]
		if not is_text(s.get("pac_ability")) or s.pac_ability != id or not s.get("combat") is Dictionary or not s.combat.get("ability") is Dictionary:
			return false
		if not is_text(s.combat.ability.get("name")) or s.combat.ability.name != id:
			return false
		if typeof(a.get("requires_target")) != TYPE_BOOL or not is_text(a.get("status"),true) or typeof(s.combat.ability.get("requires_target")) != TYPE_BOOL or a.requires_target != s.combat.ability.requires_target:
			return false
		for key in ["power","secondary","count"]:
			if not triple(a.get(key)):
				return false
		for key in ["radius","interval_ms","duration_ms"]:
			if not is_int(a.get(key)):
				return false
	return true

static func load_config(path: String = PATH) -> Dictionary:
	var raw: Variant = parse_file(path)
	return normalize(raw) if validate_config(raw) else {}

static func load_roster(path: String = ROSTER_PATH) -> Dictionary:
	var raw: Variant = parse_file(path)
	if not validate_roster(raw):
		return {}
	var out: Dictionary = {"species": {}, "order": [], "hatch": [], "waves": [8]}
	for sid in raw.order:
		var entry: Dictionary = normalize(raw.species[sid])
		entry.wave = 8
		out.species[sid] = entry
		out.order.append(sid)
		if raw.hatch:
			out.hatch.append(sid)
	return out

static func merge_into(w8: Dictionary, roster_cfg: Dictionary) -> void:
	if w8.is_empty():
		return
	if not roster_cfg.get("species") is Dictionary:
		roster_cfg.species = {}
	for key in ["order","hatch","waves"]:
		if not roster_cfg.get(key) is Array:
			roster_cfg[key] = []
	for sid in w8.get("order",[]):
		if roster_cfg.species.has(sid):
			continue
		roster_cfg.species[sid] = w8.species[sid].duplicate(true)
		roster_cfg.order.append(sid)
		if sid in w8.get("hatch",[]) and sid not in roster_cfg.hatch:
			roster_cfg.hatch.append(sid)
	for wave in roster_cfg.waves:
		if is_int(wave,8,8):
			return
	roster_cfg.waves.append(8)

static func ability_for(c: Dictionary, species: String) -> Dictionary:
	for id in c.get("order",[]):
		var a: Dictionary = c.abilities[id]
		if a.species == species:
			var out: Dictionary = a.duplicate(true)
			out.id = id
			return out
	return {}

static func star_value(values: Array, stars: int) -> int:
	return int(values[clampi(stars,1,3)-1]) if values.size() == 3 else 0

static func scaled(value: int, ap: int) -> int:
	return maxi(0,roundi(value * maxf(0.0,1.0+float(ap)/100.0)))

static func base_power(a: Dictionary, stars: int, stats: Dictionary) -> int:
	var p: int = star_value(a.power,stars)
	match str(a.pattern):
		"thrash_confuse":
			return floori(float(stats.get("base_atk",stats.get("atk",0)))*p/100.0)
		"retaliate_hits","kowtow_true":
			return roundi(float(stats.get("atk",0))*p/100.0)
	return p

static func displayed_value(a: Dictionary, base: int, ap: int) -> int:
	return base if str(a.pattern) == "kowtow_true" else scaled(base,ap)

static func cleave_bonus(a: Dictionary, stars: int, stats: Dictionary, ap: int) -> int:
	return scaled(roundi(float(stats.get("atk",0))*star_value(a.secondary,stars)/100.0),ap)

static func roster_attack(r: Dictionary, species: String, stars: int, fallback_attack: int) -> int:
	var s: Dictionary = r.get("species",{}).get(species,{})
	if s.is_empty():
		return fallback_attack
	var attack: int = int(s.combat.atk)
	var rank: int = clampi(stars,1,3)
	if rank == 1:
		return attack
	return roundi(float(attack)*float(s.star_stats[str(rank)].atk))

static func entity_stats(e: CombatEntity) -> Dictionary:
	return {"hp":e.max_hp,"atk":e.atk,"defense":e.def,"special_defense":e.spe_def,"range":e.range,"speed":e.speed,"max_pp":e.max_pp,"ap":e.ap}
