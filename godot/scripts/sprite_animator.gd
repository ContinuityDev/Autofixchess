extends RefCounted
class_name SpriteAnimator

const TICK_MS := 20
const MOVE_BASE_MS := 400.0
const ATTACK_BASE_MS := 1200.0
const WALK_CYCLE_MIN_MS := 450
const WALK_CYCLE_MAX_MS := 800
const ATTACK_MIN_MS := 400
const ATTACK_MAX_MS := 1200
const ABILITY_MIN_MS := 500
const ABILITY_MAX_MS := 1100
const TELEPORT_DISTANCE := 1.5
const FLIP_WHEN_FACING_RIGHT := true

static var _json_cache: Dictionary = {}
static var _clip_cache: Dictionary = {}

# All state belongs to the view, never to CombatEntity or CombatModel.
var records: Dictionary = {}
var _model: CombatModel
var _cursor := 0
var _last_synced_time := 0

static func move_duration_ms(eff_speed: float) -> int:
	return ceili(roundi(MOVE_BASE_MS / (0.5 + eff_speed / 100.0)) / float(TICK_MS)) * TICK_MS

static func attack_interval_ms(eff_speed: float) -> int:
	return ceili(roundi(ATTACK_BASE_MS / (0.6 + eff_speed / 100.0)) / float(TICK_MS)) * TICK_MS

static func reset_cache() -> void:
	_json_cache.clear()
	_clip_cache.clear()

static func _positive_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) >= 1.0 and floorf(float(value)) == float(value)

# Also accepts explicit parsed metadata for headless validation without writing files.
static func parse_clip_meta(raw: Variant, directory: String, clip: String, facing: String) -> Dictionary:
	if directory.is_empty() or not raw is Dictionary:
		return {}
	var directions: Variant = raw.get(clip)
	if not directions is Dictionary:
		return {}
	var info: Variant = directions.get(facing)
	if not info is Dictionary or not _positive_integer(info.get("frames")):
		return {}
	var frames := int(info.frames)
	var raw_durations: Variant = info.get("durations_ms")
	if not raw_durations is Array or raw_durations.size() != frames:
		return {}
	var durations: Array[int] = []
	var natural := 0
	for i in range(frames):
		var value: Variant = raw_durations[i]
		if not _positive_integer(value):
			return {}
		var duration := int(value)
		durations.append(duration)
		natural += duration
		if not ResourceLoader.exists("%s/%s_%s_%d.png" % [directory, clip, facing, i]):
			return {}
	return {"dir": directory, "frames": frames, "durations_ms": durations, "natural_ms": natural}

static func _clip_meta_for_dir(directory: String, clip: String, facing: String) -> Dictionary:
	var key := "%s|%s|%s" % [directory, clip, facing]
	if _clip_cache.has(key):
		return _clip_cache[key]
	if not _json_cache.has(directory):
		var raw: Variant = null
		if not directory.is_empty() and FileAccess.file_exists(directory + "/anim.json"):
			raw = JSON.parse_string(FileAccess.get_file_as_string(directory + "/anim.json"))
		_json_cache[directory] = raw
	var result := parse_clip_meta(_json_cache[directory], directory, clip, facing)
	_clip_cache[key] = result
	return result

static func clip_meta(species: String, stars: int, clip: String, facing: String) -> Dictionary:
	return _clip_meta_for_dir(EvolutionData.anim_dir(species, stars), clip, facing)

static func _frame_path(meta: Dictionary, clip: String, facing: String, index: int) -> String:
	return "%s/%s_%s_%d.png" % [str(meta.dir), clip, facing, index]

static func frame_texture(meta: Dictionary, clip: String, facing: String, index: int) -> Texture2D:
	if meta.is_empty() or not meta.has("dir") or index < 0 or index >= int(meta.get("frames", 0)):
		return null
	return UnitView._get_cached_texture(_frame_path(meta, clip, facing, index))

static func frame_index(durations_ms: Array, target_ms: float, elapsed_ms: float, loop: bool) -> int:
	if durations_ms.size() <= 1 or target_ms <= 0.0 or not is_finite(target_ms) or not is_finite(elapsed_ms):
		return 0
	var natural := 0.0
	for duration in durations_ms:
		if not _positive_integer(duration):
			return 0
		natural += float(duration)
	var elapsed := fposmod(elapsed_ms, target_ms) if loop else clampf(elapsed_ms, 0.0, target_ms)
	var cumulative := 0.0
	for i in range(durations_ms.size()):
		cumulative += float(durations_ms[i])
		if elapsed < target_ms * cumulative / natural:
			return i
	return durations_ms.size() - 1

static func _idle_frame(species: String, stars: int) -> Dictionary:
	var path := EvolutionData.sprite_path(species, stars)
	var texture := UnitView._get_cached_texture(path)
	return {"texture": texture, "animated": false, "clip": "idle", "frame": 0, "path": path if texture != null else ""}

static func sprite_frame(species: String, stars: int, state: String, facing: String, state_ms: float, state_total_ms: float) -> Dictionary:
	var clip := state
	if state == "idle":
		if facing != "up":
			return _idle_frame(species, stars)
		clip = "walk"
	elif state not in ["walk", "attack", "ability"]:
		return _idle_frame(species, stars)
	var meta := clip_meta(species, stars, clip, facing)
	if meta.is_empty() or frame_texture(meta, clip, facing, 0) == null:
		return _idle_frame(species, stars)
	var index := 0 if state == "idle" else frame_index(meta.durations_ms, state_total_ms, state_ms, state == "walk")
	var texture := frame_texture(meta, clip, facing, index)
	if texture == null:
		return _idle_frame(species, stars)
	return {"texture": texture, "animated": state != "idle", "clip": clip, "frame": index, "path": _frame_path(meta, clip, facing, index)}

func _new_record(e: CombatEntity) -> Dictionary:
	var cell := Vector2(e.cell())
	return {
		"entity_id": e.get_instance_id(), "from": cell, "to": cell,
		"move_start": 0, "move_ms": 0,
		"facing": "up" if e.team == 0 else "down", "flip_h": false,
		"clip": "", "clip_start": 0, "clip_ms": 0, "dead": e.hp <= 0
	}

func reset(model: CombatModel) -> void:
	_model = model
	records.clear()
	_cursor = 0
	_last_synced_time = 0
	if model == null:
		return
	for e in model.entities:
		records[e.id] = _new_record(e)

func _grid_at(record: Dictionary, now_ms: int) -> Vector2:
	var start: Vector2 = record["from"]
	var destination: Vector2 = record["to"]
	var duration := int(record.move_ms)
	if duration <= 0:
		return destination
	var progress := clampf(float(now_ms - int(record.move_start)) / float(duration), 0.0, 1.0)
	return start.lerp(destination, progress)

func _face(record: Dictionary, delta: Vector2) -> void:
	if delta.y > 0.0:
		record.facing = "up"
	elif delta.y < 0.0:
		record.facing = "down"
	if delta.x > 0.0:
		record.flip_h = FLIP_WHEN_FACING_RIGHT
	elif delta.x < 0.0:
		record.flip_h = not FLIP_WHEN_FACING_RIGHT

func sync(model: CombatModel) -> void:
	if model == null:
		reset(null)
		return
	var stale := model != _model or model.events.size() < _cursor or model.time_ms < _last_synced_time
	# Detect setup() even when it happens twice at time zero with reused ids.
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
			# Preserve event-time target liveness when consuming a batch.
			if records.has(dst):
				records[dst].dead = true
			continue
		if kind not in ["move", "attack", "cast"] or not entities.has(id):
			continue
		var e: CombatEntity = entities[id]
		var record: Dictionary = records[id]
		var previous: Vector2 = record["to"]
		if kind == "move":
			var destination := Vector2(int(event.x), int(event.y))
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
			# Attack/cast events include the target's cell at the instant of
			# emission. Use it rather than a later destination after a jump.
			if dst != id and entities.has(dst) and not bool(records[dst].dead):
				_face(record, Vector2(int(event.x), int(event.y)) - previous)
			record.clip = "attack" if kind == "attack" else "ability"
			record.clip_start = time
			if kind == "attack":
				record.clip_ms = clampi(attack_interval_ms(e.eff_speed()), ATTACK_MIN_MS, ATTACK_MAX_MS)
			else:
				var meta := clip_meta(e.species, e.stars, "ability", str(record.facing))
				record.clip_ms = clampi(int(meta.get("natural_ms", ABILITY_MIN_MS)), ABILITY_MIN_MS, ABILITY_MAX_MS)
	_cursor = model.events.size()
	_last_synced_time = model.time_ms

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
		var meta := clip_meta(e.species, e.stars, "walk", str(record.facing))
		total = clampi(int(meta.get("natural_ms", WALK_CYCLE_MIN_MS)), WALK_CYCLE_MIN_MS, WALK_CYCLE_MAX_MS)
	return {
		"grid": _grid_at(record, now_ms), "facing": str(record.facing),
		"flip_h": bool(record.flip_h), "state": state, "state_ms": elapsed,
		"state_total_ms": total, "moving": moving
	}
