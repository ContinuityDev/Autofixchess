extends SpriteAnimator
class_name SpriteAnimator8

# 8-direction facing, matching PAC.
# PAC core/board.ts orientation(x0, y0, x1, y1): sign of dx / dy, board y grows upward
# (same as our grid, where _face treats delta.y > 0 as "up").
const DIR_NAMES: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const DIR_CODES := {"down": "0", "downright": "1", "right": "2", "upright": "3", "up": "4", "upleft": "5", "left": "6", "downleft": "7"}
# PAC types/enum/Game.ts OrientationFlip (used when the board is viewed from the red side).
const ORIENTATION_FLIP := {"down": "up", "downleft": "upleft", "left": "left", "upleft": "downleft",
	"up": "down", "upright": "downright", "right": "right", "downright": "upright"}
# Our fight view always shows the player (PAC blue team) at the bottom, so PAC's `flip` is false.
const VIEW_FLIPPED := false
const ANIM8_ROOT := "res://assets/pokemon/anim8"

static var _json8_cache: Dictionary = {}
static var _clip8_cache: Dictionary = {}

# PAC simulation.ts: blue team starts UPRIGHT, red team DOWNLEFT.
static func initial_facing(team: int) -> String:
	return "upright" if team == 0 else "downleft"

static func orientation_of(delta: Vector2) -> String:
	var dx := delta.x
	var dy := delta.y
	if dx > 0.0:
		if dy == 0.0:
			return "right"
		return "downright" if dy < 0.0 else "upright"
	if dx == 0.0:
		if dy == 0.0:
			return ""  # PAC logs an error and returns DOWNRIGHT; callers keep the current facing
		return "down" if dy < 0.0 else "up"
	if dy == 0.0:
		return "left"
	return "downleft" if dy < 0.0 else "upleft"

static func view_orientation(orientation: String, flipped: bool = VIEW_FLIPPED) -> String:
	if flipped and ORIENTATION_FLIP.has(orientation):
		return str(ORIENTATION_FLIP[orientation])
	return orientation

static func anim8_dir(species: String, stars: int) -> String:
	var base := EvolutionData.anim_dir(species, stars)
	if base.is_empty():
		return ""
	var form := base.get_file()
	var d := ANIM8_ROOT + "/" + form
	return d if FileAccess.file_exists(d + "/anim8.json") else ""

static func clip_meta8(species: String, stars: int, clip: String, facing: String) -> Dictionary:
	var directory := anim8_dir(species, stars)
	var key := "%s|%s|%s" % [directory, clip, facing]
	if _clip8_cache.has(key):
		return _clip8_cache[key]
	if not _json8_cache.has(directory):
		var raw: Variant = null
		if not directory.is_empty():
			raw = JSON.parse_string(FileAccess.get_file_as_string(directory + "/anim8.json"))
		_json8_cache[directory] = raw
	var result := parse_clip_meta(_json8_cache[directory], directory, clip, facing)
	_clip8_cache[key] = result
	return result

static func _idle_frame8(species: String, stars: int) -> Dictionary:
	return _idle_frame(species, stars)

static func _legacy_facing(facing: String) -> String:
	return "up" if facing in ["up", "upright", "upleft"] else "down"

# Use the new clip lengths for walk/ability timing, with the old metadata as a fallback
# only when the requested 8-direction clip is unavailable.
static func _timing_meta8(species: String, stars: int, clip: String, facing: String) -> Dictionary:
	var meta: Dictionary = clip_meta8(species, stars, clip, facing)
	if meta.is_empty():
		return SpriteAnimator.clip_meta(species, stars, clip, _legacy_facing(facing))
	return meta

# Same rules as SpriteAnimator.sprite_frame, reading the 8-direction frames.
# Non-oriented clips already contain byte-identical DOWN frames under all eight names.
# Preserve those paths so every valid direction still resolves through anim8.
static func sprite_frame8(species: String, stars: int, state: String, facing: String, state_ms: float, state_total_ms: float) -> Dictionary:
	var clip := state
	if state == "idle":
		if facing == "down":
			return _idle_frame8(species, stars)
		clip = "walk"
	elif state not in ["walk", "attack", "ability"]:
		return _idle_frame8(species, stars)
	var meta: Dictionary = clip_meta8(species, stars, clip, facing)
	if meta.is_empty() or frame_texture(meta, clip, facing, 0) == null:
		# Fall back to the 2-direction frames: up-ish directions use up, the rest down.
		var legacy: String = _legacy_facing(facing)
		return SpriteAnimator.sprite_frame(species, stars, state, legacy, state_ms, state_total_ms)
	var index: int = 0 if state == "idle" else frame_index(meta.durations_ms, state_total_ms, state_ms, state == "walk")
	var texture := frame_texture(meta, clip, facing, index)
	if texture == null:
		return SpriteAnimator.sprite_frame(species, stars, state, _legacy_facing(facing), state_ms, state_total_ms)
	return {"texture": texture, "animated": state != "idle", "clip": clip, "frame": index, "path": _frame_path(meta, clip, facing, index)}

func _new_record(e: CombatEntity) -> Dictionary:
	var record: Dictionary = super._new_record(e)
	record.facing = initial_facing(e.team)
	record.flip_h = false
	return record

func _face(record: Dictionary, delta: Vector2) -> void:
	var o := orientation_of(delta)
	if o.is_empty():
		return
	record.facing = view_orientation(o)
	# PAC draws each direction from its own frames; nothing is mirrored.
	record.flip_h = false

# Copy of SpriteAnimator.sync; the only change is that the ability clip length is read from the
# 8-direction metadata (durations are the same for every direction).
func sync(model: CombatModel) -> void:
	if model == null:
		reset(null)
		return
	var stale := model != _model or model.events.size() < _cursor or model.time_ms < _last_synced_time
	var entities: Dictionary = {}
	for e in model.entities:
		entities[e.id] = e
		if records.has(e.id) and int(records[e.id].entity_id) != e.get_instance_id():
			stale = true
	if model.time_ms == 0 and model.events.is_empty():
		for id in records:
			if not entities.has(id):
				stale = true
				break
	if stale:
		reset(model)
	var new_ids: Dictionary = {}
	for e in model.entities:
		if not records.has(e.id):
			records[e.id] = _new_record(e)
			new_ids[e.id] = true
	for i in range(_cursor, model.events.size()):
		var event: Dictionary = model.events[i]
		var kind := str(event.type)
		var id := str(event.src)
		var dst := str(event.dst)
		var time := int(event.t)
		if kind == "death":
			if records.has(dst):
				records[dst].dead = true
			continue
		if kind not in ["move", "attack", "cast"] or not entities.has(id):
			continue
		var e: CombatEntity = entities[id]
		var record: Dictionary = records[id]
		var previous: Vector2 = record["to"]
		if kind == "move":
			var destination: Vector2 = Vector2(int(event.x), int(event.y))
			var delta := destination - previous
			_face(record, delta)
			var cur := _grid_at(record, time)
			if new_ids.has(id) or delta.length() > TELEPORT_DISTANCE or delta == Vector2.ZERO:
				record["from"] = destination
				record.move_ms = 0
			else:
				record["from"] = cur
				record.move_ms = move_duration_ms(e.eff_speed())
			record["to"] = destination
			record.move_start = time
			new_ids.erase(id)
		else:
			if dst != id and entities.has(dst) and not bool(records[dst].dead):
				_face(record, Vector2(int(event.x), int(event.y)) - previous)
			record.clip = "attack" if kind == "attack" else "ability"
			record.clip_start = time
			if kind == "attack":
				record.clip_ms = clampi(attack_interval_ms(e.eff_speed()), ATTACK_MIN_MS, ATTACK_MAX_MS)
			else:
				var meta: Dictionary = _timing_meta8(e.species, e.stars, "ability", str(record.facing))
				record.clip_ms = clampi(int(meta.get("natural_ms", ABILITY_MIN_MS)), ABILITY_MIN_MS, ABILITY_MAX_MS)
	_cursor = model.events.size()
	_last_synced_time = model.time_ms

# Walk cycle length from the 8-direction metadata.
func visual(e: CombatEntity, now_ms: int) -> Dictionary:
	var record: Dictionary = records[e.id] if records.has(e.id) else _new_record(e)
	var move_elapsed := now_ms - int(record.move_start)
	var moving := int(record.move_ms) > 0 and move_elapsed >= 0 and move_elapsed < int(record.move_ms)
	var clip_elapsed := now_ms - int(record.clip_start)
	var one_shot := not str(record.clip).is_empty() and clip_elapsed >= 0 and clip_elapsed < int(record.clip_ms)
	var state := "idle"
	var elapsed := 0
	var total := 0
	if one_shot and (not moving or int(record.clip_start) >= int(record.move_start)):
		state = str(record.clip)
		elapsed = clip_elapsed
		total = int(record.clip_ms)
	elif moving:
		state = "walk"
		elapsed = move_elapsed
		var meta: Dictionary = _timing_meta8(e.species, e.stars, "walk", str(record.facing))
		total = clampi(int(meta.get("natural_ms", WALK_CYCLE_MIN_MS)), WALK_CYCLE_MIN_MS, WALK_CYCLE_MAX_MS)
	return {
		"grid": _grid_at(record, now_ms), "facing": str(record.facing),
		"flip_h": bool(record.flip_h), "state": state, "state_ms": elapsed,
		"state_total_ms": total, "moving": moving
	}
