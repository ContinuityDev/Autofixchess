extends Node
class_name StageAudioPlayer
var config: Dictionary = {}
var model: StageAudioModel
var music_players: Array[AudioStreamPlayer] = []
var sfx_players: Array[AudioStreamPlayer] = []
var active_music: int = 0
var music_cache: Dictionary = {}
var sfx_cache: Dictionary = {}
var cache_order: Array[String] = []
var fallback_settings: PauseMenuModel
var last_context: Dictionary = {}

var _host_ref: WeakRef
var _connections: Array[Dictionary] = []
var _button_refs: Dictionary = {}
var _tree_ref: WeakRef
var _last_inventory: Array[String] = []
var _last_level: int = -1
var _last_phase: String = ""
var _combat_id: int = 0
var _combat_cursor: int = 0
var _combat_finished: bool = false
var _baseline: bool = false
var _fraction_ms: float = 0.0
var _rendered_track: String = ""
var _rendered_transition: int = -1
var _music_ids: Array[String] = ["", ""]
var _sfx_signatures: Dictionary = {}

func _init(p_config: Dictionary = {}, p_model: StageAudioModel = null) -> void:
	config = StageAudioData.load_config() if p_config.is_empty() else p_config.duplicate(true)
	model = p_model if p_model != null else StageAudioModel.new(config)

func _ready() -> void:
	name = "StageAudioPlayer"
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parent: Node = get_parent()
	if parent != null and parent.has_method("_stage_audio_active") and parent.get("stage_audio") == model:
		_host_ref = weakref(parent)
	ensure_buses()
	for i in range(2):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "Music%d" % i
		player.bus = "Music"
		player.volume_db = -80.0
		add_child(player)
		music_players.append(player)
	for i in range(int(config.get("max_sfx_voices", 6))):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFX%d" % i
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)
	var prefs = settings()
	if prefs != null:
		prefs.apply_audio()
	model.sync_settings(prefs)
	if host() != null:
		_connect_game()
		tick(0.0)

func host() -> Node:
	return _host_ref.get_ref() as Node if _host_ref != null else null

func ensure_buses() -> void:
	for bus in ["Music", "SFX"]:
		var idx: int = AudioServer.get_bus_index(bus)
		if idx < 0:
			AudioServer.add_bus()
			idx = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus)
		AudioServer.set_bus_send(idx, "Master")

func settings() -> Object:
	var game = host()
	if game != null and game.pause_menu != null:
		return game.pause_menu
	if fallback_settings == null:
		fallback_settings = PauseMenuModel.new()
	return fallback_settings

func toggle_mute() -> void:
	var prefs = settings()
	prefs.set_muted(not bool(prefs.muted))
	prefs.save_settings()
	model.sync_settings(prefs)
	var game = host()
	if game != null and game.pause_menu_panel != null:
		game.pause_menu_panel.refresh()
	apply_output()

func _restoring() -> bool:
	var game = host()
	return game != null and game.local_save != null and bool(game.local_save.restoring)

func _sync_preferences() -> void:
	var prefs = settings()
	if prefs == null:
		return
	var changed: bool = model.master_volume != int(prefs.master_volume) or model.music_volume != int(prefs.music_volume) or model.sfx_volume != int(prefs.sfx_volume) or model.muted != bool(prefs.muted)
	if changed:
		prefs.apply_audio()
	model.sync_settings(prefs)

func emit_sfx(event: String) -> bool:
	if _restoring():
		return false
	_sync_preferences()
	return model.queue_sfx(event)

func context() -> Dictionary:
	var game = host()
	if game == null:
		return last_context.duplicate()
	var stage: int = maxi(1, int(game.economy.round_number)) if game.economy != null else 1
	var rank: int = int(game.lobby.self_rank()) if game.lobby != null else 0
	var finished: bool = game.after_game != null and bool(game.after_game.match_finished)
	if finished:
		rank = int(game.after_game.human_placement)
	var screen: String = "PICK"
	if game.offline_menu != null and bool(game.offline_menu.menu_open):
		screen = "MAIN_MENU"
	elif finished or game._game_over_visible() or game._lobby_ended():
		screen = "AFTER_GAME"
	elif game.area != null and game.area.is_open():
		screen = "TOWN"
	elif game.is_carousel_open():
		screen = "CAROUSEL"
	elif game.board != null and game.board.model != null and game.board.model.phase == BoardModel.PHASE_FIGHT:
		screen = "FIGHT"
	return {"screen":screen, "stage":stage, "area":str(game.area.current_area_id) if game.area != null else "", "pve":str(game.current_opponent.get("kind", "")) == "pve", "rank":rank}

func _connect_signal(source: Object, signal_name: StringName, callback: Callable) -> void:
	if source == null or not source.has_signal(signal_name) or source.is_connected(signal_name, callback):
		return
	source.connect(signal_name, callback)
	_connections.append({"source":weakref(source), "name":signal_name, "callback":callback})

func _connect_game() -> void:
	var game = host()
	if game.shop != null:
		_connect_signal(game.shop, &"unit_bought", _bought)
		_connect_signal(game.shop, &"unit_merged", _merged)
		_connect_signal(game.shop, &"refreshed", _rerolled)
	if game.board != null and game.board.model != null:
		_connect_signal(game.board.model, &"unit_sold", _sold)
	if game.inventory != null:
		_last_inventory.assign(game.inventory.items)
		_connect_signal(game.inventory, &"changed", _inventory_changed)
	if game.local_save_panel != null:
		_connect_signal(game.local_save_panel, &"loaded", _loaded)
	_connect_buttons(game)
	var tree: SceneTree = get_tree()
	_tree_ref = weakref(tree)
	tree.node_added.connect(_node_added)
	tree.node_removed.connect(_node_removed)

func _connect_button(button: BaseButton) -> void:
	if not button.pressed.is_connected(_button_pressed):
		button.pressed.connect(_button_pressed)
		_button_refs[button.get_instance_id()] = weakref(button)

func _connect_buttons(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)
	for child in node.get_children(true):
		_connect_buttons(child)

func _node_added(node: Node) -> void:
	var game = host()
	if game != null and node is BaseButton and game.is_ancestor_of(node):
		_connect_button(node)

func _node_removed(node: Node) -> void:
	if node is BaseButton and _button_refs.has(node.get_instance_id()):
		if node.pressed.is_connected(_button_pressed):
			node.pressed.disconnect(_button_pressed)
		_button_refs.erase(node.get_instance_id())

func _button_pressed() -> void:
	emit_sfx("click")

func _bought(_id: String) -> void:
	emit_sfx("buy")

func _merged(_event: Dictionary) -> void:
	emit_sfx("merge")

func _rerolled() -> void:
	emit_sfx("reroll")

func _sold(_unit: UnitData) -> void:
	emit_sfx("sell")

func _inventory_changed() -> void:
	var game = host()
	if game == null or game.inventory == null:
		return
	var next: Array[String] = []
	next.assign(game.inventory.items)
	if not _restoring() and next.size() == _last_inventory.size() - 1:
		# Multiset difference handles duplicates (including two equal components).
		var removed: Array[String] = _last_inventory.duplicate()
		var added: Array[String] = []
		for id in next:
			var pos: int = removed.find(id)
			if pos < 0:
				added.append(id)
			else:
				removed.remove_at(pos)
		if removed.size() == 2 and added.size() == 1 and ItemData.is_component(removed[0]) and ItemData.is_component(removed[1]) and ItemData.combine(removed[0], removed[1]) == added[0]:
			emit_sfx("craft")
	_last_inventory = next

func _loaded(_slot: int) -> void:
	model.clear_sfx()
	_baseline = false
	_combat_id = 0
	_combat_cursor = 0
	_combat_finished = false
	var game = host()
	if game != null and game.inventory != null:
		_last_inventory.assign(game.inventory.items)
	# A restored run must use its actual area/stage, not a menu's manual skip.
	model.override_track = ""
	tick(0.0)

func sync_combat() -> void:
	var game = host()
	if game == null or game.combat == null:
		_combat_id = 0
		_combat_cursor = 0
		_combat_finished = false
		return
	var combat = game.combat
	var id: int = combat.get_instance_id()
	if id != _combat_id:
		_combat_id = id
		_combat_cursor = 0
		_combat_finished = false
	# Consume (rather than replay) all events even during a muted restore.
	for i in range(_combat_cursor, combat.events.size()):
		var event: Dictionary = combat.events[i]
		var kind: String = str(event.get("type", ""))
		if kind == "damage" or kind == "death":
			emit_sfx(kind)
	_combat_cursor = combat.events.size()
	if combat.finished and not _combat_finished:
		_combat_finished = true
		if combat.result == "WIN" or combat.result == "LOSS":
			emit_sfx(str(combat.result))

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	_sync_preferences()
	_fraction_ms += maxf(0.0, delta) * 1000.0
	var ms: int = floori(_fraction_ms)
	_fraction_ms -= float(ms)
	model.advance(ms)
	var game = host()
	if game != null:
		model.set_paused((game.pause_menu != null and bool(game.pause_menu.menu_open)) or (game.local_save != null and bool(game.local_save.menu_open)))
		if _restoring():
			model.clear_sfx()
			_baseline = false
			apply_output()
			return
		var ctx: Dictionary = context()
		var screen: String = str(ctx.screen)
		var phase: String = str(game.board.model.phase) if game.board != null and game.board.model != null else ""
		var level: int = int(game.board.model.level) if game.board != null and game.board.model != null else -1
		if _baseline:
			if screen not in ["MAIN_MENU", "AFTER_GAME"]:
				if level > _last_level:
					emit_sfx("level_up")
				if phase != _last_phase:
					if phase == BoardModel.PHASE_FIGHT:
						emit_sfx("fight_start")
					elif phase == BoardModel.PHASE_PICK:
						emit_sfx("pick_start")
			if screen == "CAROUSEL" and last_context.get("screen") != screen:
				emit_sfx("carousel")
			if screen == "AFTER_GAME" and last_context.get("screen") != screen:
				emit_sfx("victory" if int(ctx.rank) == 1 else "defeat")
		_last_level = level
		_last_phase = phase
		_baseline = true
		last_context = ctx
		model.update_context(ctx)
		sync_combat()
	model.drain_sfx()
	apply_output()

static func frequency(note: int) -> float:
	return 440.0 * pow(2.0, float(note - 69) / 12.0)

static func _envelope(index: int, length: int) -> float:
	if length <= 1:
		return 0.0
	var progress: float = float(index) / float(length - 1)
	# Short, gentle attack and release to avoid a discontinuity at each note.
	return minf(1.0, minf(progress * 12.0, (1.0 - progress) * 5.0))

static func _stream(bytes: PackedByteArray, rate: int, looped: bool) -> AudioStreamWAV:
	var out: AudioStreamWAV = AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = rate
	out.stereo = false
	out.data = bytes
	if looped:
		out.loop_mode = AudioStreamWAV.LOOP_FORWARD
		out.loop_begin = 0
		out.loop_end = floori(float(bytes.size()) / 2.0)
	return out

func _touch_music(track: String) -> void:
	cache_order.erase(track)
	cache_order.append(track)
	var limit: int = int(config.get("music_cache_limit", 3))
	while cache_order.size() > limit:
		var evict: String = ""
		for id in cache_order:
			if id != model.current_track and id != model.previous_track:
				evict = id
				break
		if evict.is_empty():
			evict = cache_order[0]
		cache_order.erase(evict)
		music_cache.erase(evict)

func music_stream(track: String) -> AudioStreamWAV:
	if not config.get("tracks", {}).has(track):
		return null
	if music_cache.has(track):
		_touch_music(track)
		return music_cache[track]
	var data: Dictionary = config.tracks[track]
	var rate: int = int(config.sample_rate)
	var steps: int = int(config.music_steps)
	var step_samples: int = floori(float(rate) * 0.25)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(step_samples * steps * 2)
	for step in range(steps):
		var degree: int = int(data.pattern[step % data.pattern.size()])
		var note: int = int(data.root) + int(data.scale[degree])
		if step >= 8 and step % 4 == 2:
			note += 12
		var melody: float = frequency(note)
		var bass: float = frequency(int(data.root) + (7 if floori(float(step) / 4.0) % 2 == 1 else 0))
		var harmonic: bool = track in ["battle", "boss", "pve"]
		for i in range(step_samples):
			var t: float = float(i) / float(rate)
			var sample: float = 0.30 * sin(TAU * melody * t) + 0.18 * sin(TAU * bass * t)
			if harmonic:
				sample += 0.11 * sin(TAU * melody * 2.0 * t)
			sample *= _envelope(i, step_samples)
			bytes.encode_s16((step * step_samples + i) * 2, roundi(clampf(sample, -1.0, 1.0) * 32767.0))
	var result: AudioStreamWAV = _stream(bytes, rate, true)
	music_cache[track] = result
	_touch_music(track)
	return result

func sfx_stream(cue: String) -> AudioStreamWAV:
	if not config.get("sfx", {}).has(cue):
		return null
	if sfx_cache.has(cue):
		return sfx_cache[cue]
	var data: Dictionary = config.sfx[cue]
	var rate: int = int(config.sample_rate)
	var length: int = maxi(1, floori(float(rate) * float(data.duration_ms) / 1000.0))
	var notes: Array = data.notes
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(length * 2)
	for n in range(notes.size()):
		var begin: int = floori(float(n * length) / float(notes.size()))
		var end: int = floori(float((n + 1) * length) / float(notes.size()))
		var hz: float = frequency(int(notes[n]))
		for i in range(begin, end):
			var t: float = float(i - begin) / float(rate)
			var sample: float = 0.50 * sin(TAU * hz * t) * _envelope(i - begin, end - begin)
			bytes.encode_s16(i * 2, roundi(sample * 32767.0))
	var result: AudioStreamWAV = _stream(bytes, rate, false)
	sfx_cache[cue] = result
	return result

func _stop_music(slot: int) -> void:
	if is_instance_valid(music_players[slot]):
		music_players[slot].stop()
		music_players[slot].stream = null
	_music_ids[slot] = ""

func _start_music(slot: int, track: String) -> void:
	_stop_music(slot)
	if track.is_empty():
		return
	var stream: AudioStreamWAV = music_stream(track)
	if stream != null:
		_music_ids[slot] = track
		music_players[slot].stream = stream
		music_players[slot].volume_db = -80.0
		music_players[slot].play()

func apply_output() -> void:
	if music_players.size() != 2:
		return
	if _rendered_track != model.current_track or _rendered_transition != model.transitions:
		var old_slot: int = active_music
		var new_slot: int = 1 - old_slot
		if model.previous_track.is_empty():
			_stop_music(old_slot)
		elif _music_ids[old_slot] != model.previous_track:
			_start_music(old_slot, model.previous_track)
		_start_music(new_slot, model.current_track)
		active_music = new_slot
		_rendered_track = model.current_track
		_rendered_transition = model.transitions
	var outgoing: int = 1 - active_music
	if model.previous_track.is_empty() and not _music_ids[outgoing].is_empty():
		_stop_music(outgoing)
	music_players[active_music].volume_db = StageAudioData.gain_db(model.current_gain())
	music_players[outgoing].volume_db = StageAudioData.gain_db(model.previous_gain())
	# Reconcile final voice slots, so a voice replaced within one drain never
	# starts on the real audio server. The director owns duration and priority.
	var active: Dictionary = {}
	for voice in model.voices:
		active[int(voice.slot)] = voice
	for slot in range(sfx_players.size()):
		var player: AudioStreamPlayer = sfx_players[slot]
		if not active.has(slot):
			if _sfx_signatures.has(slot):
				player.stop()
				player.stream = null
				_sfx_signatures.erase(slot)
			continue
		var voice: Dictionary = active[slot]
		var signature: String = "%s:%d" % [str(voice.cue), int(voice.started_ms)]
		if _sfx_signatures.get(slot, "") != signature:
			player.stop()
			player.stream = sfx_stream(str(voice.cue))
			_sfx_signatures[slot] = signature
			if player.stream != null:
				player.play()

func stop_all() -> void:
	for i in range(music_players.size()):
		_stop_music(i)
	for player in sfx_players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	_sfx_signatures.clear()
	_rendered_track = ""
	_rendered_transition = -1
	music_cache.clear()
	cache_order.clear()
	sfx_cache.clear()
	if model != null:
		model.clear_sfx()

func _exit_tree() -> void:
	for entry in _connections:
		var source: Object = entry.source.get_ref()
		if is_instance_valid(source) and source.is_connected(entry.name, entry.callback):
			source.disconnect(entry.name, entry.callback)
	_connections.clear()
	for button_ref in _button_refs.values():
		var b = button_ref.get_ref()
		if is_instance_valid(b) and b.pressed.is_connected(_button_pressed):
			b.pressed.disconnect(_button_pressed)
	_button_refs.clear()
	var tree = _tree_ref.get_ref() if _tree_ref != null else null
	if is_instance_valid(tree):
		if tree.node_added.is_connected(_node_added):
			tree.node_added.disconnect(_node_added)
		if tree.node_removed.is_connected(_node_removed):
			tree.node_removed.disconnect(_node_removed)
	stop_all()
