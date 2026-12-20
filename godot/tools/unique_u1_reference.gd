extends SceneTree
# Unique pool wave U1 reference. Run from the project root after --import:
#   godot --headless --path . --script /absolute/path/to/tools/unique_u1_reference.gd
# Output is identical on Godot 4.3-stable and 4.7.2. Goldens never print Vector2 / Rect2 / floats with str().

const DIRS: Array[String] = ["down", "downright", "right", "upright", "up", "upleft", "left", "downleft"]
const CLIPS: Array[String] = ["walk", "attack", "ability"]
var fails := 0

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

func _ints(a: Array) -> String:
	var parts: Array[String] = []
	for v in a:
		parts.append(str(int(v)))
	return "/".join(parts)

func _strs(a: Array) -> String:
	var parts: Array[String] = []
	for v in a:
		parts.append(str(v))
	return ",".join(parts)

func _new_main(mode: int, d8: int = 0):
	var main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.unique_mode = mode
	main.directions8_mode = d8
	root.add_child(main)
	main.set_process(false)
	await settle()
	return main

func _to_round10_pick(main, offer_index: int) -> void:
	if main.area.is_open():
		main.area.pick_offer(0)
	await settle(1)
	if main.area.starter_pending:
		main.area.pick_starter(0)
	await settle(1)
	main.economy.round_number = 10
	main.area.begin_selection(10)
	await settle(1)
	main.area.pick_offer(offer_index)
	await settle(1)

func _bench(main) -> String:
	var parts: Array[String] = []
	var ids: Array = main.board.model.units.keys()
	for id in ids:
		var u: UnitData = main.board.model.units[id]
		if UniqueData.has_species(main.unique_config, str(id).split("#")[0]):
			parts.append("%s:%s:%s:%d@%d,%d" % [str(id), u.unit_name, u.rarity, u.stars, u.position_x, u.position_y])
	return ",".join(parts)

func _run() -> void:
	await process_frame
	var c: Dictionary = UniqueData.load_config()
	check(not c.is_empty(), "data/unique/u1.json loads and validates")
	if c.is_empty():
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	var order: Array[String] = UniqueData.order(c)
	print("DATA order=%s stage=%d count=%d sell=%d stars=%d" % [_strs(order), int(c.pick.stage), int(c.pick.count), int(c.pick.sell_price), int(c.pick.unit_stars)])
	for sid in order:
		var s: Dictionary = c.species[sid]
		var st: Dictionary = s.combat
		var ab: Dictionary = st.ability
		print("SPECIES %s name=%s dex=%s pac_stars=%d types=%s pac_types=%s hp=%d atk=%d def=%d spdef=%d speed=%d pp=%d range=%d ability=%s/%s/%d" % [
			sid, str(s.name), str(s.dex), int(s.pac_stars), _strs(s.types), _strs(s.pac_types), int(st.hp), int(st.atk), int(st.defense),
			int(st.special_defense), int(st.speed), int(st.max_pp), int(st.range), str(ab.name), str(ab.type), int(ab.power)])

	# ---- art: up/down folders and 8-direction folders of the U1 forms
	var total8 := 0
	var same := 0
	var differ: Array[String] = []
	for sid in order:
		var dold := "res://assets/pokemon/anim/" + sid
		var d8 := "res://assets/pokemon/anim8/" + sid
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(d8 + "/anim8.json"))
		check(meta is Dictionary, sid + " anim8.json parses")
		check(FileAccess.file_exists(dold + "/anim.json"), sid + " anim.json exists")
		check(ResourceLoader.exists("res://assets/pokemon/%s.png" % sid), sid + " sprite exists")
		check(ResourceLoader.exists("res://assets/pokemon/%s_shadow.png" % sid), sid + " shadow exists")
		check(ResourceLoader.exists("res://assets/portraits/%s.png" % sid), sid + " portrait exists")
		var parts: Array[String] = []
		var old_count := 0
		for f in DirAccess.get_files_at(dold):
			if str(f).ends_with(".png"):
				old_count += 1
		if meta is Dictionary:
			for clip in CLIPS:
				var dirs: Dictionary = meta.get(clip, {})
				var counts: Array[String] = []
				var first: Dictionary = dirs.get("down", {})
				for dn in DIRS:
					var info: Dictionary = dirs.get(dn, {})
					var n := int(info.get("frames", 0))
					counts.append(str(n))
					for i in range(n):
						var p := "%s/%s_%s_%d.png" % [d8, clip, dn, i]
						if FileAccess.file_exists(p):
							total8 += 1
						else:
							check(false, "missing " + p)
						if dn in ["down", "up"]:
							var po := "%s/%s_%s_%d.png" % [dold, clip, dn, i]
							if FileAccess.file_exists(po) and FileAccess.get_sha256(p) == FileAccess.get_sha256(po):
								same += 1
							else:
								differ.append("%s/%s_%s_%d" % [sid, clip, dn, i])
				parts.append("%s=%s:%s:%s" % [clip, str(first.get("source_anim", "")), "oriented" if bool(first.get("oriented", true)) else "down_only", "/".join(counts)])
		var dg := _folder_digest(d8)
		var dgo := _folder_digest(dold)
		print("ART %s %s anim_files=%d anim_digest=%s anim8_files=%d anim8_digest=%s" % [sid, " ".join(parts), old_count, str(dgo[1]).substr(0, 12), int(dg[0]), str(dg[1]).substr(0, 12)])
	print("ART_TOTAL forms=%d anim8_frames=%d updown_same=%d updown_differ=%d" % [order.size(), total8, same, differ.size()])
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/pokemon/anim8/directions8.json"))
	var all8: Array = DirAccess.get_directories_at("res://assets/pokemon/anim8")
	check(manifest is Dictionary and (manifest as Dictionary).get("forms", {}).size() == all8.size(), "manifest lists every anim8 form")
	var listed := 0
	if manifest is Dictionary:
		for sid in order:
			if (manifest as Dictionary).get("forms", {}).has(sid):
				listed += 1
	print("MANIFEST forms=%d anim8_dirs=%d u1_listed=%d" % [(manifest as Dictionary).get("forms", {}).size() if manifest is Dictionary else -1, all8.size(), listed])

	# ---- 8-direction frames of the new forms through SpriteAnimator8
	var loaded := 0
	var other := 0
	for sid in order:
		for dn in DIRS:
			var parts: Array[String] = []
			for st in [["idle", 0.0], ["walk", 300.0], ["attack", 150.0], ["ability", 150.0]]:
				var fr: Dictionary = SpriteAnimator8.sprite_frame8(sid, 1, str(st[0]), dn, float(st[1]), 800.0)
				parts.append("%s=%s#%d" % [str(st[0]), str(fr.path).replace("res://assets/pokemon/", ""), int(fr.frame)])
			for clip in CLIPS:
				var fr2: Dictionary = SpriteAnimator8.sprite_frame8(sid, 1, clip, dn, 0.0, 800.0)
				if str(fr2.path).begins_with("res://assets/pokemon/anim8/%s/%s_%s_" % [sid, clip, dn]):
					loaded += 1
				else:
					other += 1
			print("FRAME %s %s %s" % [sid, dn, " ".join(parts)])
	print("FRAME_TOTAL from_anim8=%d other=%d" % [loaded, other])
	var legacy := 0
	for sid in order:
		for dn in ["down", "up"]:
			var fr: Dictionary = SpriteAnimator.sprite_frame(sid, 1, "walk", dn, 0.0, 800.0)
			if str(fr.path) == "res://assets/pokemon/anim/%s/walk_%s_0.png" % [sid, dn]:
				legacy += 1
	print("LEGACY walk frames from anim/=%d" % legacy)

	# ---- propositions (PAC assignUniquePropositions on the U1 set)
	var symbol_sets: Array = [[], ["BUG", "FLYING"], ["FIGHTING", "HUMAN", "FOSSIL"], ["WILD", "ELECTRIC", "BABY"], ["WATER", "PSYCHIC", "FAIRY"], ["ROCK", "GHOST", "NORMAL", "DARK", "BUG", "FIRE", "GRASS"]]
	for seed in [1, 2, 7]:
		for syms in symbol_sets:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed
			var props: Array[String] = UniqueModel.propositions(c, syms, rng)
			var uniq := {}
			for p in props:
				uniq[p] = true
			check(props.size() == 6 and uniq.size() == 6, "6 distinct propositions")
			print("PROPS seed=%d symbols=[%s] -> [%s]" % [seed, _strs(syms), _strs(props)])
	var m := UniqueModel.new(3, c)
	check(not m.begin(9, []), "no unique pick at stage 9")
	check(m.begin(10, ["BUG"]), "unique pick at stage 10")
	check(not m.begin(10, ["BUG"]), "no second begin while open")
	var r1: Dictionary = m.pick(1)
	check(not r1.is_empty() and not m.is_open(), "pick closes")
	check(m.pick(0).is_empty(), "no pick when closed")
	check(not m.begin(10, []), "stage 10 pick only once")
	check(m.pick(7).is_empty(), "bad index rejected")
	print("MODEL picks=%d history=%d done=[%s]" % [1 if not r1.is_empty() else 0, m.history.size(), _ints(m.done_stages)])

	# ---- gate
	for mode in [-1, 0, 1]:
		var main = await _new_main(mode)
		print("GATE mode=%d on=%s model=%s panel=%s detail_unique=%s" % [mode, str(bool(main.unique_on)), str(main.unique != null), str(main.unique_panel != null), str(main.unit_detail is UniqueDetailPanel)])
		if mode != 1:
			check(not bool(main.unique_on), "AUTO/off stays off headless")
		main.queue_free()
		await settle()

	# ---- stage 10 flow in Main
	for d8 in [0, 1]:
		var main = await _new_main(1, d8)
		check(not main.unique.is_open(), "closed at start")
		await _to_round10_pick(main, 1)
		var syms: Array[String] = main.unique_area_symbols()
		print("FLOW d8=%d area=%s symbols=[%s] open=%s offers=[%s] panel=%s" % [d8, main.area.current_area_id, _strs(syms), str(main.unique.is_open()), _strs(main.unique.offers), str(main.unique_panel.visible)])
		check(main.unique.is_open(), "unique pick opens after the round 10 area choice")
		var want: String = main.unique.offers[2]
		var got: String = main.unique_pick(2)
		check(got == want, "pick returns the chosen species")
		print("FLOW d8=%d picked=%s bench=[%s] open=%s" % [d8, got, _bench(main), str(main.unique.is_open())])
		var u: UnitData = main.board.model.units.get(got)
		if u != null:
			u.position_x = 3
			u.position_y = 2
		main.board.refresh()
		main.start_fight()
		await settle(1)
		var found := false
		if main.combat != null:
			for e in main.combat.entities:
				if e.species == got and e.team == 0:
					found = true
					var types: Array = main.synergy_config.get("species_types", {}).get(got, [])
					print("COMBAT d8=%d %s stars=%d hp=%d atk=%d def=%d spdef=%d speed=%d range=%d pp=%d ability=%s/%d types=%s" % [d8, e.species, e.stars, e.max_hp, e.atk, e.def, e.spe_def, e.speed, e.range, e.max_pp, str(e.ability.get("name", "")), int(e.ability.get("power", 0)), _strs(types)])
		check(found, "unique unit fights with its stats")
		print("VIEW d8=%d view8=%s" % [d8, str(main.combat_view is CombatView8)])
		if d8 == 1 and main.combat != null and main.combat_view is CombatView8:
			var an = main.combat_view.animator
			for e in main.combat.entities:
				if e.species == got and e.team == 0:
					an.sync(main.combat)
					var v: Dictionary = an.visual(e, main.combat.time_ms)
					print("FACING d8=%d %s facing=%s state=%s" % [d8, e.species, str(v.facing), str(v.state)])
		main.end_fight()
		await settle(1)
		var g0: int = main.board.model.gold
		main.board.model.sell(got)
		print("SELL d8=%d %s gold %d -> %d" % [d8, got, g0, main.board.model.gold])
		main.queue_free()
		await settle()

	# ---- forced random pick when the fight starts with the panel open, and a second run is not re-offered
	var main2 = await _new_main(1)
	await _to_round10_pick(main2, 0)
	check(main2.unique.is_open(), "open before forced fight")
	var offers_before: Array = main2.unique.offers.duplicate()
	main2.start_fight()
	await settle(1)
	var res: Dictionary = main2.last_unique_summary
	check(offers_before.has(str(res.get("species", ""))), "forced pick is one of the offers")
	print("FORCED offers=[%s] picked=%s reason=%s bench=[%s]" % [_strs(offers_before), str(res.get("species", "")), str(res.get("reason", "")), _bench(main2)])
	main2.queue_free()
	await settle()

	# ---- full bench: the pick waits for bench space
	var main3 = await _new_main(1)
	await _to_round10_pick(main3, 2)
	var bench_w: int = BoardModel.BOARD_WIDTH
	for x in range(bench_w):
		if main3.board.model.get_unit_at(x, 0) == null:
			main3.board.model.add_unit(UnitData.new("filler_%d" % x, "Filler", "Common", 1, x, 0))
	var pick3: String = main3.unique_pick(0)
	print("PENDING picked=%s pending=[%s]" % [pick3, _strs(main3.unique_pending)])
	main3.board.model.units.erase("filler_7")
	main3.board.board_changed.emit()
	await settle(1)
	print("PENDING after_free bench=[%s] pending=[%s]" % [_bench(main3), _strs(main3.unique_pending)])
	main3.queue_free()
	await settle()

	# ---- detail view
	for sid in order:
		var unit := UnitData.new(sid, str(c.species[sid].name), "Unique", 1, 0, 0)
		var view: Dictionary = UniqueData.view_of_unit(c, unit, EvolutionData.load_config(), SynergyModel.load_config())
		print("DETAIL %s name=%s rarity=%s hp=%d types=%s ability=%s" % [sid, str(view.get("name", "")), str(view.get("rarity", "")), int(view.get("hp", 0)), _strs(view.get("types", [])), str(view.get("ability", {}).get("name", ""))])

	print("REFERENCE fails=%d" % fails)
	quit(1 if fails > 0 else 0)
