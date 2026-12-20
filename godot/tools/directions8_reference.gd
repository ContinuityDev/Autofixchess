extends SceneTree
# 8-direction sprites reference. Run from the project root:
#   godot --headless --path . --script /absolute/path/to/tools/directions8_reference.gd
# (Godot 4.3 rejects res://../ script paths.) Output is identical on 4.3-stable and 4.7.2.
# Goldens never print Vector2 / Rect2 / floats with str(): every number is formatted explicitly.

const DIRS: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const CLIPS: Array[String] = ["walk", "attack", "ability"]
var fails := 0
var evolution: Dictionary

func check(c: bool, m: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", m)

func settle(n: int = 3) -> void:
	for i in range(n):
		await process_frame

func _initialize() -> void:
	call_deferred("_run")

func _folder_digest(folder: String) -> Array:
	var names: Array[String] = []
	for f in DirAccess.get_files_at(folder):
		if str(f).ends_with(".png"):
			names.append(str(f))
	names.sort()
	var content := ""
	for f in names:
		content += "%s %s\n" % [f, FileAccess.get_sha256(folder + "/" + f)]
	return [names.size(), content.sha256_text()]

func _fight(species: String, enemy: String, player_cell: Vector2i, enemy_cell: Vector2i) -> CombatModel:
	var model := CombatModel.new(1)
	model.star_stats = evolution.star_stats
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), "Common", 1, player_cell.x, player_cell.y + 1)]
	model.setup(players, [{"species": enemy, "x": enemy_cell.x, "y": 6 - enemy_cell.y, "stars": 1}])
	return model

func _event(model: CombatModel, kind: String, source: CombatEntity, target: CombatEntity, t: int) -> void:
	model.time_ms = t
	model.events.append({"t": t, "type": kind, "src": source.id, "dst": target.id, "amount": 0, "x": target.x, "y": target.y})

func _move(model: CombatModel, entity: CombatEntity, cell: Vector2i, t: int) -> void:
	entity.x = cell.x
	entity.y = cell.y
	_event(model, "move", entity, entity, t)

func _v(tag: String, v: Dictionary) -> void:
	var g: Vector2 = v.grid
	print("%s grid=(%d,%d)/100 state=%s facing=%s flip_h=%s ms=%d total=%d" % [tag, roundi(g.x * 100.0), roundi(g.y * 100.0),
		str(v.state), str(v.facing), str(bool(v.flip_h)), int(v.state_ms), int(v.state_total_ms)])

func _run() -> void:
	await process_frame
	evolution = EvolutionData.load_config()

	# ---- art
	var forms: Array[String] = []
	for f in DirAccess.get_directories_at("res://assets/pokemon/anim8"):
		forms.append(str(f))
	forms.sort()
	var old_forms: Array[String] = []
	for f in DirAccess.get_directories_at("res://assets/pokemon/anim"):
		old_forms.append(str(f))
	old_forms.sort()
	check(forms == old_forms, "anim8 folders match anim folders")
	var total := 0
	var same_old := 0
	var differ_old: Array[String] = []
	var nonoriented: Array[String] = []
	var missing: Array[String] = []
	for form in forms:
		var d8 := "res://assets/pokemon/anim8/" + form
		var dold := "res://assets/pokemon/anim/" + form
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(d8 + "/anim8.json"))
		check(meta is Dictionary, form + " anim8.json parses")
		if not meta is Dictionary:
			continue
		var parts: Array[String] = []
		var count := 0
		for clip in CLIPS:
			var dirs: Dictionary = meta.get(clip, {})
			var counts: Array[String] = []
			for dn in DIRS:
				var info: Dictionary = dirs.get(dn, {})
				var n := int(info.get("frames", 0))
				counts.append(str(n))
				for i in range(n):
					var p := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
					if FileAccess.file_exists(p):
						count += 1
					else:
						missing.append(p)
				if dn in ["down", "up"]:
					for i in range(n):
						var p8 := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
						var po := "%s/%s_%s_%d.png" % [dold, clip, dn, i]
						if FileAccess.file_exists(po) and FileAccess.get_sha256(p8) == FileAccess.get_sha256(po):
							same_old += 1
						else:
							differ_old.append("%s/%s_%s_%d" % [form, clip, dn, i])
				if not bool(info.get("oriented", true)) and not nonoriented.has("%s/%s:%s" % [form, clip, str(info.get("source_anim", ""))]):
					nonoriented.append("%s/%s:%s" % [form, clip, str(info.get("source_anim", ""))])
			var first: Dictionary = dirs.get("down", {})
			parts.append("%s=%s:%s:%s" % [clip, str(first.get("source_anim", "")), "oriented" if bool(first.get("oriented", true)) else "down_only", "/".join(counts)])
		var dg := _folder_digest(d8)
		total += count
		check(int(dg[0]) == count, form + " png count equals metadata")
		print("ART %s %s files=%d digest=%s" % [form, " ".join(parts), count, str(dg[1]).substr(0, 12)])
	nonoriented.sort()
	print("ART_TOTAL forms=%d frames=%d missing=%d updown_same_as_existing=%d updown_differ=%d" % [forms.size(), total, missing.size(), same_old, differ_old.size()])
	print("ART_UPDOWN_DIFFER [%s]" % ",".join(differ_old))
	print("ART_DOWN_ONLY [%s]" % ",".join(nonoriented))
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pokemon/anim8/directions8.json"))
	check(manifest is Dictionary and (manifest as Dictionary).get("forms", {}).size() == forms.size(), "manifest lists every form")

	# ---- orientation mapping (PAC core/board.ts orientation on grid deltas, grid y up)
	for dy in [1, 0, -1]:
		var row: Array[String] = []
		for dx in [-1, 0, 1]:
			var o := SpriteAnimator8.orientation_of(Vector2(dx, dy))
			row.append("(%d,%d)=%s" % [dx, dy, o if not o.is_empty() else "keep"])
		print("ORIENT dy=%d %s" % [dy, " ".join(row)])
	var far: Array[String] = []
	for d in [Vector2(3, 1), Vector2(-2, -5), Vector2(0, 4), Vector2(-7, 0), Vector2(2, -2)]:
		far.append("(%d,%d)=%s" % [int(d.x), int(d.y), SpriteAnimator8.orientation_of(d)])
	print("ORIENT far %s" % " ".join(far))
	var flips: Array[String] = []
	for dn in DIRS:
		flips.append("%s>%s" % [dn, SpriteAnimator8.view_orientation(dn, true)])
	print("FLIP %s" % " ".join(flips))
	print("INITIAL team0=%s team1=%s" % [SpriteAnimator8.initial_facing(0), SpriteAnimator8.initial_facing(1)])

	# ---- events
	var model := _fight("pikachu", "geodude", Vector2i(3, 2), Vector2i(4, 4))
	var a := model.entities[0]
	var b := model.entities[1]
	var an := SpriteAnimator8.new()
	an.reset(model)
	for e in model.entities:
		_v("START team%d" % e.team, an.visual(e, 0))
	var seq := [Vector2i(4, 2), Vector2i(5, 3), Vector2i(5, 4), Vector2i(4, 5), Vector2i(3, 5), Vector2i(2, 4), Vector2i(1, 4), Vector2i(0, 3), Vector2i(0, 3)]
	var t := 0
	for i in range(seq.size()):
		t += 2000
		_move(model, a, seq[i], t)
		an.sync(model)
		_v("MOVE to=(%d,%d)" % [seq[i].x, seq[i].y], an.visual(a, t))
	var here := Vector2i(a.x, a.y)
	var targets := [Vector2i(1, 3), Vector2i(1, 4), Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 2)]
	for i in range(targets.size()):
		t += 2000
		b.x = targets[i].x
		b.y = targets[i].y
		_event(model, "attack" if i % 2 == 0 else "cast", a, b, t)
		an.sync(model)
		_v("%s target=(%d,%d) from=(%d,%d)" % ["ATTACK" if i % 2 == 0 else "CAST", targets[i].x, targets[i].y, here.x, here.y], an.visual(a, t))
	t += 2000
	_event(model, "cast", a, a, t)
	an.sync(model)
	_v("SELFCAST", an.visual(a, t + 100))
	t += 3000
	_v("IDLE later", an.visual(a, t))
	var vb := an.visual(b, t)
	_v("ENEMY later", vb)

	# ---- frames
	for form in ["pikachu", "charmander", "glaceon", "litwick", "aggron", "mega_charizard_x", "melmetal"]:
		for dn in DIRS:
			var parts: Array[String] = []
			for st in [["idle", 0.0], ["walk", 300.0], ["attack", 150.0], ["ability", 150.0]]:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(form, 1, str(st[0]), dn, float(st[1]), 800.0)
				parts.append("%s=%s#%d" % [str(st[0]), str(fr.path).replace("res://assets/pokemon/", ""), int(fr.frame)])
			print("FRAME %s %s %s" % [form, dn, " ".join(parts)])
	# every form: each direction's walk/attack/ability frame loads and comes from anim8
	var loaded := 0
	var fallback := 0
	for form in forms:
		for dn in DIRS:
			for clip in CLIPS:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(form, 1, clip, dn, 0.0, 800.0)
				var want := "res://assets/pokemon/anim8/%s/%s_%s_" % [EvolutionData.anim_dir(form, 1).get_file(), clip, dn]
				if str(fr.path).begins_with(want):
					loaded += 1
				else:
					fallback += 1
					print("FRAME_OTHER %s stars1 %s %s -> %s" % [form, clip, dn, str(fr.path)])
	print("FRAME_TOTAL from_anim8=%d other=%d" % [loaded, fallback])
	# legacy 2-direction frames unchanged through SpriteAnimator
	var legacy_same := 0
	for form in forms:
		for dn in ["down", "up"]:
			var fr: Dictionary = SpriteAnimator.sprite_frame(form, 1, "walk", dn, 0.0, 800.0)
			if str(fr.path) == "%s/walk_%s_0.png" % [EvolutionData.anim_dir(form, 1), dn]:
				legacy_same += 1
	print("LEGACY walk frames from anim/=%d" % legacy_same)

	# ---- gate
	for mode in [-1, 0, 1]:
		var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
		main.directions8_mode = mode
		root.add_child(main)
		main.set_process(false)
		await settle()
		var cv = main.combat_view
		var is8: bool = cv is CombatView8
		var anim8: bool = cv.animator is SpriteAnimator8
		print("GATE mode=%d on=%s view8=%s animator8=%s parent_is_main=%s" % [mode, str(bool(main.directions8_on)), str(is8), str(anim8), str(cv.get_parent() == main)])
		main.queue_free()
		await settle()

	print("REFERENCE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
