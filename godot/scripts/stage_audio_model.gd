extends RefCounted
class_name StageAudioModel
var config: Dictionary = {}
var current_track: String = ""
var previous_track: String = ""
var automatic_track: String = ""
var override_track: String = ""
var fade_ms: int = 0
var clock_ms: int = 0
var paused: bool = false
var duck_remaining_ms: int = 0
var transitions: int = 0
var queue: Array[String] = []
var voices: Array[Dictionary] = []
var last_played: Dictionary = {}
var counts: Dictionary = {}
var dropped: int = 0
var master_volume: int = 80
var music_volume: int = 30
var sfx_volume: int = 30
var muted: bool = false

func _init(p_config: Dictionary = {}) -> void:
	config = StageAudioData.load_config() if p_config.is_empty() else p_config.duplicate(true)

func update_context(ctx: Dictionary) -> bool:
	var next: String = StageAudioData.resolve_track(config, ctx)
	if next != automatic_track:
		automatic_track = next
		override_track = ""
	return set_track(override_track if not override_track.is_empty() else automatic_track)

func set_track(track: String) -> bool:
	if not config.get("tracks", {}).has(track) or track == current_track:
		return false
	var duration: int = int(config.get("crossfade_ms", 800))
	previous_track = current_track if duration > 0 else ""
	current_track = track
	fade_ms = 0 if not previous_track.is_empty() else duration
	transitions += 1
	return true

func skip() -> String:
	var ids: Array = config.get("tracks", {}).keys()
	ids.sort()
	if ids.is_empty():
		return ""
	var i: int = ids.find(current_track)
	override_track = str(ids[(i + 1) % ids.size()])
	set_track(override_track)
	return override_track

func resume_automatic() -> void:
	override_track = ""
	if not automatic_track.is_empty():
		set_track(automatic_track)

func fade_progress() -> float:
	var duration: int = int(config.get("crossfade_ms", 800))
	if previous_track.is_empty() or duration <= 0:
		return 1.0
	return clampf(float(fade_ms) / float(duration), 0.0, 1.0)

func duck_db() -> int:
	if paused:
		return int(config.get("pause_duck_db", -8))
	if duck_remaining_ms > 0:
		return int(config.get("sfx_duck_db", -4))
	return 0

func current_gain() -> float:
	return 0.0 if current_track.is_empty() else fade_progress() * db_to_linear(float(duck_db()))

func previous_gain() -> float:
	return 0.0 if previous_track.is_empty() else (1.0 - fade_progress()) * db_to_linear(float(duck_db()))

func sync_settings(settings: Object) -> void:
	if settings == null:
		return
	master_volume = clampi(int(settings.get("master_volume")), 0, 100)
	music_volume = clampi(int(settings.get("music_volume")), 0, 100)
	sfx_volume = clampi(int(settings.get("sfx_volume")), 0, 100)
	muted = bool(settings.get("muted"))
	if sfx_silent():
		clear_sfx()

func music_silent() -> bool:
	return muted or master_volume == 0 or music_volume == 0

func sfx_silent() -> bool:
	return muted or master_volume == 0 or sfx_volume == 0

func set_paused(value: bool) -> void:
	paused = value

func advance(delta_ms: int) -> void:
	var elapsed: int = maxi(0, delta_ms)
	clock_ms += elapsed
	duck_remaining_ms = maxi(0, duck_remaining_ms - elapsed)
	if not previous_track.is_empty():
		var duration: int = int(config.get("crossfade_ms", 800))
		fade_ms = mini(duration, fade_ms + elapsed)
		if fade_ms >= duration:
			previous_track = ""
	for i in range(voices.size() - 1, -1, -1):
		if clock_ms >= int(voices[i].ends_ms):
			voices.remove_at(i)

func queue_sfx(event: String) -> bool:
	var id: String = StageAudioData.sfx_for(config, event)
	if id.is_empty() or sfx_silent():
		return false
	var cue: Dictionary = config.sfx[id]
	if queue.size() >= int(config.max_queue) or (last_played.has(id) and clock_ms - int(last_played[id]) < int(cue.cooldown_ms)):
		dropped += 1
		return false
	last_played[id] = clock_ms
	queue.append(id)
	return true

func _free_slot() -> int:
	for slot in range(int(config.max_sfx_voices)):
		var used: bool = false
		for voice in voices:
			if int(voice.slot) == slot:
				used = true
				break
		if not used:
			return slot
	return -1

func drain_sfx() -> Array[Dictionary]:
	var started: Array[Dictionary] = []
	if sfx_silent():
		clear_sfx()
		return started
	while not queue.is_empty():
		var id: String = queue.pop_front()
		var cue: Dictionary = config.sfx[id]
		var instances: int = 0
		var lowest: int = -1
		for i in range(voices.size()):
			if voices[i].cue == id:
				instances += 1
			if lowest < 0 or int(voices[i].priority) < int(voices[lowest].priority):
				lowest = i
		if instances >= int(cue.max_instances):
			dropped += 1
			continue
		var slot: int = _free_slot()
		if slot < 0:
			if lowest < 0 or int(voices[lowest].priority) >= int(cue.priority):
				dropped += 1
				continue
			slot = int(voices[lowest].slot)
			voices.remove_at(lowest)
		var voice: Dictionary = {"cue":id, "slot":slot, "priority":int(cue.priority), "started_ms":clock_ms, "duration_ms":int(cue.duration_ms), "ends_ms":clock_ms + int(cue.duration_ms)}
		voices.append(voice)
		started.append(voice.duplicate())
		counts[id] = int(counts.get(id, 0)) + 1
		if int(cue.priority) >= 2:
			duck_remaining_ms = int(config.sfx_duck_ms)
	return started

func clear_sfx() -> void:
	queue.clear()
	voices.clear()
	duck_remaining_ms = 0

func snapshot() -> Dictionary:
	return {"current_track":current_track, "previous_track":previous_track, "automatic_track":automatic_track, "override_track":override_track, "fade_ms":fade_ms, "fade_progress":fade_progress(), "clock_ms":clock_ms, "paused":paused, "duck_remaining_ms":duck_remaining_ms, "duck_db":duck_db(), "current_gain":current_gain(), "previous_gain":previous_gain(), "transitions":transitions, "queue":queue.duplicate(), "voices":voices.duplicate(true), "last_played":last_played.duplicate(), "counts":counts.duplicate(), "dropped":dropped, "master_volume":master_volume, "music_volume":music_volume, "sfx_volume":sfx_volume, "muted":muted}

func serialize() -> String:
	return StageAudioData.serialize(snapshot())
