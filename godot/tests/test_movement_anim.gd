extends SceneTree

var passed := 0
var failed := 0
var evolution: Dictionary

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
		print("PASS: " + description)
	else:
		failed += 1
		push_error("FAIL: " + description)

func _run() -> void:
	await process_frame
	evolution = EvolutionData.load_config()
	_test_helpers()
	_test_art()
	_test_fallbacks()
	var normal := _test_approach("pikachu", 1)
	check(normal > 0, "Base movement observed")
	_test_approach("pikachu", 2)
	_test_approach("pikachu", 3)
	var slow := _test_approach("larvitar", 1)
	var fast := _test_approach("zubat", 1)
	check(slow > fast and fast > 0, "Slow unit glides longer than fast unit")
	_test_facing_and_events()
	_test_real_actions()
	_test_frames()
	_test_determinism()
	_test_reset()
	await _test_view()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_helpers() -> void:
	var previous_move := 100000
	var previous_attack := 100000
	for speed in [0.0, 25.0, 50.0, 100.0]:
		var raw_move := roundi(400.0 / (0.5 + float(speed) / 100.0))
		var raw_attack := roundi(1200.0 / (0.6 + float(speed) / 100.0))
		var move := SpriteAnimator.move_duration_ms(speed)
		var attack := SpriteAnimator.attack_interval_ms(speed)
		check(move == ceili(raw_move / 20.0) * 20 and move % 20 == 0 and move >= raw_move and move < previous_move, "Move formula at speed %s" % speed)
		check(attack == ceili(raw_attack / 20.0) * 20 and attack % 20 == 0 and attack >= raw_attack and attack < previous_attack, "Attack formula at speed %s" % speed)
		previous_move = move
		previous_attack = attack
	check(SpriteAnimator.frame_index([90], 500, 12345, true) == 0, "Single frame")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 0, false) == 0, "First scaled frame")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 99, false) == 0, "Before scaled boundary")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 100, false) == 1, "Exact first scaled boundary")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 300, false) == 2, "Exact second scaled boundary")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 1000, false) == 2, "One-shot clamps")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, 1000, true) == SpriteAnimator.frame_index([50, 100, 50], 400, 200, true), "Loop wraps")
	check(SpriteAnimator.frame_index([50, 100, 50], 0, 30, true) == 0, "Nonpositive target")
	check(SpriteAnimator.frame_index([50, 100, 50], 400, -1, false) == 0, "Negative one-shot time clamps")
	var negative := SpriteAnimator.frame_index([50, 100, 50], 400, -100000, true)
	check(negative >= 0 and negative < 3, "Negative loop time in range")
	check(SpriteAnimator.frame_index([], 400, 100, true) == 0, "Empty duration list safe")

func _test_art() -> void:
	SpriteAnimator.reset_cache()
	var economy := EconomyData.load_config()
	var checked_dirs: Dictionary = {}
	for id in economy.unit_tiers:
		var ranks := int(evolution.max_stars) if evolution.forms.has(id) else 1
		for stars in range(1, ranks + 1):
			var species := str(id)
			var directory := EvolutionData.anim_dir(species, stars)
			if species in ["egg", "nest"]:
				check(directory.is_empty() and SpriteAnimator.clip_meta(species, stars, "walk", "up").is_empty(), species + " no animation art")
				continue
			check(not directory.is_empty(), "%s rank %d resolves animation directory" % [species, stars])
			for clip in ["walk", "attack", "ability"]:
				var first_sizes: Array[Vector2] = []
				for facing in ["up", "down"]:
					var meta := SpriteAnimator.clip_meta(species, stars, clip, facing)
					var label := "%s rank %d %s %s" % [species, stars, clip, facing]
					check(not meta.is_empty(), label + " metadata")
					if meta.is_empty():
						continue
					var frames := int(meta.frames)
					var durations: Array = meta.durations_ms
					check(frames > 0 and frames == durations.size(), label + " frame count")
					var total := 0
					var positive := true
					for duration in durations:
						total += int(duration)
						positive = positive and duration is int and int(duration) > 0
					check(positive and total == int(meta.natural_ms), label + " natural duration")
					var first := SpriteAnimator.frame_texture(meta, clip, facing, 0)
					if first != null:
						first_sizes.append(first.get_size())
					# Repeated final forms share identical assets; validate each
					# unique directory's entire set once, all ranks' metadata above.
					var key := "%s|%s|%s" % [directory, clip, facing]
					if not checked_dirs.has(key):
						checked_dirs[key] = true
						var valid := true
						for i in range(frames):
							var texture := SpriteAnimator.frame_texture(meta, clip, facing, i)
							valid = valid and texture != null and texture.get_size().x > 0 and texture.get_size().y > 0
						check(valid, label + " every texture loads")
				check(first_sizes.size() == 2 and first_sizes[0] == first_sizes[1], "%s rank %d %s up/down canvas matches" % [species, stars, clip])
	check(str(SpriteAnimator.clip_meta("charmander", 2, "walk", "down").get("dir", "")).ends_with("/anim/charmeleon"), "Evolved Charmeleon walk")
	check(str(SpriteAnimator.clip_meta("gible", 3, "attack", "up").get("dir", "")).ends_with("/anim/garchomp"), "Evolved Garchomp attack")
	for row in [["abra", 1, 8], ["caterpie", 3, 12], ["caterpie", 1, 3]]:
		check(int(SpriteAnimator.clip_meta(str(row[0]), int(row[1]), "walk", "up").get("frames", 0)) == int(row[2]), "Native non-four-frame walk")
	var meta := SpriteAnimator.clip_meta("gible", 1, "walk", "down")
	check(SpriteAnimator.frame_texture(meta, "walk", "down", -1) == null and SpriteAnimator.frame_texture(meta, "walk", "down", int(meta.get("frames", 0))) == null, "Texture index guards")

func _test_fallbacks() -> void:
	check(SpriteAnimator.clip_meta("doesnotexist", 1, "walk", "up").is_empty(), "Missing animation directory")
	var custom := evolution.duplicate(true)
	custom.forms.charmander = ["charmander", "no_such_form", "charizard"]
	var directory := EvolutionData.anim_dir("charmander", 2, custom)
	check(directory.ends_with("/anim/charmander") and not SpriteAnimator._clip_meta_for_dir(directory, "walk", "up").is_empty(), "Missing evolved form uses base animation")
	for info in [{"frames": 0, "durations_ms": []}, {"frames": 2, "durations_ms": [20]}, {"frames": 1, "durations_ms": [0]}, {"frames": "4", "durations_ms": [20, 20, 20, 20]}]:
		check(SpriteAnimator.parse_clip_meta({"walk": {"up": info}}, directory, "walk", "up").is_empty(), "Malformed clip rejected")
	check(SpriteAnimator.parse_clip_meta({}, directory, "walk", "up").is_empty(), "Missing clip rejected")
	check(SpriteAnimator.parse_clip_meta(null, directory, "walk", "up").is_empty(), "Malformed JSON rejected")
	check(SpriteAnimator.parse_clip_meta({"walk": {"up": {"frames": 1, "durations_ms": [20]}}}, "res://missing_frames", "walk", "up").is_empty(), "Missing PNG rejected")
	var unknown := SpriteAnimator.sprite_frame("doesnotexist", 1, "attack", "up", 0, 500)
	check(unknown.texture == null and str(unknown.path).is_empty() and not bool(unknown.animated), "Unknown unit has no texture")
	var missing := SpriteAnimator.sprite_frame("charmander", 2, "attack", "missing_direction", 0, 500)
	check(missing.texture != null and not bool(missing.animated) and str(missing.path).ends_with("/charmeleon.png"), "Missing clip uses evolved idle")
	var egg := SpriteAnimator.sprite_frame("egg", 1, "walk", "up", 0, 500)
	check(egg.texture != null and not bool(egg.animated) and str(egg.path).ends_with("/egg.png"), "Egg idle fallback")
	SpriteAnimator.reset_cache()
	check(not SpriteAnimator.clip_meta("charmander", 1, "walk", "up").is_empty(), "Cache reloads")

# Arguments use combat grid coordinates; setup converts board/enemy rows.
func _fight(species: String, stars: int = 1, player_cell := Vector2i(3, 1), enemy_cell := Vector2i(3, 5)) -> CombatModel:
	var model := CombatModel.new(1)
	model.star_stats = evolution.star_stats
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), "Common", stars, player_cell.x, player_cell.y + 1)]
	model.setup(players, [{"species": "geodude", "x": enemy_cell.x, "y": 6 - enemy_cell.y, "stars": 1}])
	return model

func _test_approach(species: String, stars: int) -> int:
	var model := _fight(species, stars)
	var animator := SpriteAnimator.new()
	animator.reset(model)
	var initial: Dictionary = {}
	var last: Dictionary = {}
	for entity in model.entities:
		var v := animator.visual(entity, 0)
		initial[entity.id] = Vector2(entity.cell())
		last[entity.id] = v.grid
		check(v.state == "idle" and v.facing == ("up" if entity.team == 0 else "down") and not bool(v.flip_h), "%s starting facing" % entity.id)
	var first_moves: Dictionary = {}
	var cursor := 0
	var first_duration := 0
	var continuous := true
	var attacked := false
	var settled := false
	for tick in range(160):
		model.step(20)
		animator.sync(model)
		for i in range(cursor, model.events.size()):
			var event: Dictionary = model.events[i]
			if event.type == "attack":
				attacked = true
			if event.type != "move" or first_moves.has(event.src):
				continue
			var entity: CombatEntity = model.entities[0] if event.src == model.entities[0].id else model.entities[1]
			var duration := SpriteAnimator.move_duration_ms(entity.eff_speed())
			var old: Vector2 = initial[entity.id]
			var destination := Vector2(int(event.x), int(event.y))
			var t := int(event.t)
			var start := animator.visual(entity, t)
			var mid := animator.visual(entity, t + int(duration / 2.0))
			var end := animator.visual(entity, t + duration)
			check(Vector2(start.grid).is_equal_approx(old) and start.state == "walk" and bool(start.moving), "%s first move begins at prior cell" % entity.id)
			check(Vector2(mid.grid).is_equal_approx(old.lerp(destination, 0.5)) and mid.state == "walk", "%s midpoint interpolates" % entity.id)
			var meta := SpriteAnimator.clip_meta(entity.species, entity.stars, "walk", str(start.facing))
			check(int(start.state_total_ms) == clampi(int(meta.get("natural_ms", 450)), 450, 800) and int(mid.state_ms) == int(duration / 2.0), "Walk cycle and elapsed time")
			check(Vector2(end.grid).is_equal_approx(destination) and not bool(end.moving), "%s reaches destination" % entity.id)
			check(CombatView.screen_pos(mid.grid).is_equal_approx(CombatView.screen_pos(old).lerp(CombatView.screen_pos(destination), 0.5)), "Midpoint screen position")
			check(start.facing == ("up" if destination.y > old.y else "down" if destination.y < old.y else ("up" if entity.team == 0 else "down")), "Move facing agrees with vertical delta")
			first_moves[entity.id] = true
			if entity.team == 0:
				first_duration = duration
		cursor = model.events.size()
		settled = attacked
		for entity in model.entities:
			var v := animator.visual(entity, model.time_ms)
			var current: Vector2 = v.grid
			var prior: Vector2 = last[entity.id]
			var per_tick := 20.0 / float(SpriteAnimator.move_duration_ms(entity.eff_speed()))
			continuous = continuous and current.distance_to(prior) <= 1.5 * per_tick + 0.001
			last[entity.id] = current
			settled = settled and not bool(v.moving) and current.is_equal_approx(Vector2(entity.cell()))
		if settled or model.finished:
			break
	check(first_moves.size() == model.entities.size(), "%s rank %d both sides moved" % [species, stars])
	check(continuous and settled, "%s rank %d all approach samples continuous and settle on model cells" % [species, stars])
	return first_duration

# Synthetic events exercise precise ties and overrides independently of AI path choice.
func _event(model: CombatModel, kind: String, source: CombatEntity, target: CombatEntity, t: int) -> void:
	model.time_ms = t
	model.events.append({"t": t, "type": kind, "src": source.id, "dst": target.id, "amount": 0, "x": target.x, "y": target.y})

func _move(model: CombatModel, entity: CombatEntity, cell: Vector2i, t: int) -> void:
	entity.x = cell.x
	entity.y = cell.y
	_event(model, "move", entity, entity, t)

func _test_facing_and_events() -> void:
	var model := _fight("charmander", 1, Vector2i(1, 1), Vector2i(6, 5))
	var a := model.entities[0]
	var b := model.entities[1]
	var animator := SpriteAnimator.new()
	animator.reset(model)
	_move(model, a, Vector2i(2, 2), 20)
	animator.sync(model)
	var v := animator.visual(a, 20)
	check(v.facing == "up" and bool(v.flip_h), "Diagonal up/right faces and mirrors")
	var before := animator.visual(a, 120)
	_move(model, a, Vector2i(3, 2), 120)
	animator.sync(model)
	v = animator.visual(a, 120)
	check(v.grid == before.grid and v.facing == "up" and bool(v.flip_h), "Override starts at current interpolation; horizontal keeps facing")
	var duration := SpriteAnimator.move_duration_ms(a.eff_speed())
	check(Vector2(animator.visual(a, 120 + duration).grid).is_equal_approx(Vector2(3, 2)), "Overridden glide lands")
	_move(model, a, Vector2i(3, 1), 120 + duration)
	animator.sync(model)
	v = animator.visual(a, model.time_ms)
	check(v.facing == "down" and bool(v.flip_h), "Vertical down retains horizontal mirror")
	_move(model, a, Vector2i(2, 1), model.time_ms + duration)
	animator.sync(model)
	v = animator.visual(a, model.time_ms)
	check(v.facing == "down" and not bool(v.flip_h), "Left horizontal preserves facing and clears mirror")
	var t := model.time_ms + duration
	b.x = 4
	b.y = 3
	_event(model, "attack", a, b, t)
	animator.sync(model)
	v = animator.visual(a, t)
	var attack_ms := clampi(SpriteAnimator.attack_interval_ms(a.eff_speed()), 400, 1200)
	check(v.state == "attack" and v.facing == "up" and bool(v.flip_h) and int(v.state_ms) == 0 and int(v.state_total_ms) == attack_ms, "Attack up/right starts scaled clip")
	check(animator.visual(a, t + attack_ms - 1).state == "attack" and animator.visual(a, t + attack_ms).state == "idle", "Attack one-shot ends")
	b.x = 1
	b.y = 0
	_event(model, "attack", a, b, t + 20)
	animator.sync(model)
	v = animator.visual(a, t + 20)
	check(v.facing == "down" and not bool(v.flip_h) and int(v.state_ms) == 0, "Attack restart and down/left facing")
	b.x = 4
	b.y = a.y
	_event(model, "attack", a, b, t + 40)
	animator.sync(model)
	v = animator.visual(a, t + 40)
	check(v.facing == "down" and bool(v.flip_h), "Horizontal attack retains facing")
	_event(model, "cast", a, a, t + 60)
	_move(model, a, Vector2i(3, 1), t + 60)
	animator.sync(model)
	v = animator.visual(a, t + 60)
	check(v.state == "ability" and bool(v.moving) and int(v.state_ms) == 0, "Cast beats same-tick walk")
	_move(model, a, Vector2i(7, 4), t + 80)
	animator.sync(model)
	v = animator.visual(a, t + 80)
	check(v.grid == Vector2(7, 4) and not bool(v.moving) and v.state == "ability", "Large displacement snaps without walk")

func _test_real_actions() -> void:
	var model := _fight("charmander", 1, Vector2i(3, 2), Vector2i(3, 3))
	var animator := SpriteAnimator.new()
	animator.reset(model)
	var entity := model.entities[0]
	model.step(300)
	animator.sync(model)
	var v := animator.visual(entity, model.time_ms)
	check(v.state == "attack" and int(v.state_ms) == 0 and v.facing == "up", "Real basic attack event")
	model = _fight("charmander", 1, Vector2i(3, 2), Vector2i(3, 3))
	entity = model.entities[0]
	entity.pp = entity.max_pp
	animator.reset(model)
	model.step(300)
	animator.sync(model)
	v = animator.visual(entity, model.time_ms)
	var elapsed := int(v.state_total_ms)
	var ability_meta := SpriteAnimator.clip_meta(entity.species, entity.stars, "ability", str(v.facing))
	check(v.state == "ability" and int(v.state_ms) == 0 and elapsed == clampi(int(ability_meta.get("natural_ms", 500)), 500, 1100), "Real cast starts ability")
	check(animator.visual(entity, model.time_ms + elapsed).state == "idle", "Real ability expires")
	model = _fight("abra", 1, Vector2i(0, 0), Vector2i(7, 5))
	entity = model.entities[0]
	entity.pp = entity.max_pp
	var old := Vector2(entity.cell())
	animator.reset(model)
	model.step(300)
	animator.sync(model)
	v = animator.visual(entity, model.time_ms)
	check(old.distance_to(Vector2(entity.cell())) > 1.5 and v.grid == Vector2(entity.cell()) and not bool(v.moving) and v.state == "ability", "Real TELEPORT snaps and plays ability")
	# A real player above its enemy moves down (grid y decreases).
	model = _fight("charmander", 1, Vector2i(3, 2), Vector2i(3, 0))
	animator.reset(model)
	model.step(300)
	animator.sync(model)
	v = animator.visual(model.entities[0], model.time_ms)
	check(v.state == "walk" and v.facing == "down", "Real downward movement")

func _test_frames() -> void:
	for species in ["abra", "caterpie", "gible"]:
		for rank in [1, 3]:
			for clip in ["walk", "attack", "ability"]:
				for facing in ["up", "down"]:
					var meta := SpriteAnimator.clip_meta(species, rank, clip, facing)
					var total := clampi(int(meta.natural_ms), 450, 800) if clip == "walk" else (900 if clip == "attack" else clampi(int(meta.natural_ms), 500, 1100))
					var valid := true
					for t in range(0, total + 51, 10):
						var frame := SpriteAnimator.sprite_frame(species, rank, clip, facing, t, total)
						valid = valid and bool(frame.animated) and frame.texture != null and int(frame.frame) >= 0 and int(frame.frame) < int(meta.frames)
						if clip == "walk":
							var looped := SpriteAnimator.sprite_frame(species, rank, clip, facing, t + total, total)
							valid = valid and int(looped.frame) == int(frame.frame)
					check(valid, "%s rank %d %s %s sampled frames" % [species, rank, clip, facing])
					if clip != "walk":
						var end := SpriteAnimator.sprite_frame(species, rank, clip, facing, total + 50, total)
						check(int(end.frame) == int(meta.frames) - 1, "One-shot stays on last frame")
	var up := SpriteAnimator.sprite_frame("gible", 3, "idle", "up", 0, 0)
	var down := SpriteAnimator.sprite_frame("gible", 3, "idle", "down", 0, 0)
	check(not bool(up.animated) and int(up.frame) == 0 and str(up.path).ends_with("/anim/garchomp/walk_up_0.png"), "Idle up uses back frame zero")
	check(not bool(down.animated) and str(down.path).ends_with("/garchomp.png"), "Idle down uses still sprite")
	var base := SpriteAnimator.sprite_frame("gible", 1, "attack", "up", 0, 900)
	var evolved := SpriteAnimator.sprite_frame("gible", 3, "attack", "up", 0, 900)
	check(str(base.path).contains("/anim/gible/") and str(evolved.path).contains("/anim/garchomp/"), "Resolves base and evolved clips")

func _test_determinism() -> void:
	# No speed-changing status in this matchup, so batched events have the
	# same effective speed as individually consumed events.
	var first := _fight("charmander")
	var second := _fight("charmander")
	var animator := SpriteAnimator.new()
	var batched := SpriteAnimator.new()
	animator.reset(first)
	batched.reset(second)
	for i in range(250):
		first.step(20)
		animator.sync(first)
	second.step(5000)
	batched.sync(second)
	check(first.time_ms == second.time_ms and first.events == second.events and first.result == second.result, "Five-second stepped and batched model events match")
	for i in range(first.entities.size()):
		var a := first.entities[i]
		var b := second.entities[i]
		var before := animator.visual(a, first.time_ms)
		animator.sync(first)
		check(animator.visual(a, first.time_ms) == before, "Sync idempotent")
		check(before == batched.visual(b, second.time_ms), "Jumped and individually synced visuals match")
	while not first.finished:
		first.step(20)
		animator.sync(first)
	second.run_until_finished()
	check(first.finished and second.finished and first.result == second.result and first.time_ms == second.time_ms and first.events == second.events, "Full fight results and events unchanged by animator")
	for i in range(first.entities.size()):
		var a := first.entities[i]
		var b := second.entities[i]
		check(a.hp == b.hp and a.pp == b.pp and a.cell() == b.cell(), "Entity values unchanged by view")

func _test_reset() -> void:
	var model := _fight("pikachu")
	var animator := SpriteAnimator.new()
	animator.reset(model)
	model.step(1000)
	animator.sync(model)
	var players: Array[UnitData] = [UnitData.new("gible", "Gible", "Common", 3, 6, 2)]
	model.setup(players, [{"species": "geodude", "x": 0, "y": 2, "stars": 1}])
	animator.sync(model)
	check(not animator.records.has("pikachu") and animator.records.size() == model.entities.size(), "Same-object setup discards stale records")
	for entity in model.entities:
		var v := animator.visual(entity, 0)
		check(v.grid == Vector2(entity.cell()) and v.state == "idle" and v.facing == ("up" if entity.team == 0 else "down"), "Reset cell and facing")
	model.setup(players, [{"species": "geodude", "x": 1, "y": 2, "stars": 1}])
	animator.sync(model)
	check(animator.visual(model.entities[1], 0).grid == Vector2(model.entities[1].cell()), "Same-time setup detected")
	var fresh := SpriteAnimator.new()
	check(fresh.visual(model.entities[0], 0).grid == Vector2(model.entities[0].cell()), "Visual safe before sync")

func _test_view() -> void:
	var view := CombatView.new()
	root.add_child(view)
	check(view.center(3, 2) == Vector2(960, 472) and CombatView.screen_pos(Vector2(3, 2)) == view.center(3, 2) and CombatView.screen_pos(Vector2(3.5, 2)) == Vector2(1008, 472), "Screen mapping preserves old cells")
	var sprite := SpriteAnimator.sprite_frame("gible", 1, "attack", "down", 0, 900)
	var tex: Texture2D = sprite.texture
	if tex != null:
		var dimensions := tex.get_size()
		var p := Vector2(1008, 472)
		var normal := view._frame_rect(p, dimensions, false)
		var mirrored := view._frame_rect(p, dimensions, true)
		check(normal.get_center() == p and normal.size == dimensions * 2.0 and mirrored.abs().get_center() == p and mirrored.size.x == -2.0 * dimensions.x, "Each clip is centered at native 2x, including mirrored frames")
	else:
		check(false, "Attack texture for drawing geometry")
	var fight := _fight("gible", 3)
	view.model = fight
	check(view.animator.records.size() == fight.entities.size(), "Model setter records starting cells")
	fight.step(300)
	view.sync_animation()
	check(view.visual_of(fight.entities[0]) == view.animator.visual(fight.entities[0], fight.time_ms), "View delegates visual")
	view.refresh()
	await process_frame
	view.model = null
	check(view.animator.records.is_empty(), "Null clears animation state")
	view.model = fight
	check(view.animator.records.size() == fight.entities.size(), "Reassignment recreates records")
	view.free()

	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.area_selection_enabled = false
	root.add_child(main)
	await process_frame
	check(main.board.place_unit("pikachu", 3, 1), "Place player for integration fight")
	main.start_fight()
	# The test owns the simulation clock; draw frames between batches.
	main.set_process(false)
	for i in range(200):
		main.advance_fight(20)
		main.combat_view.sync_animation()
		if i % 20 == 0:
			await process_frame
	var combat: CombatModel = main.combat
	var combat_view: CombatView = main.combat_view
	check(combat != null and combat.time_ms >= 1000 and combat_view.animator.records.size() == combat.entities.size(), "Main scene runs and all entities have animation records")
	main.free()
