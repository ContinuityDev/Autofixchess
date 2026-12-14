extends SceneTree

var passed := 0
var failed := 0
var evolution: Dictionary
var economy: Dictionary
var stats: Dictionary
var synergies: Dictionary

const STAT_FIELDS := ["hp", "atk", "defense", "special_defense", "range", "speed", "max_pp"]
# Stats, ability name/type/power, types, tier/cost from the roster specification.
const NEW_SPECIES := {
	"caterpie": [[60, 5, 2, 2, 2, 47, 100], "STRING_SHOT", "single", 10, ["BUG", "AMORPHOUS"], "Common", 1],
	"azurill": [[50, 5, 2, 2, 2, 41, 100], "PLAY_ROUGH", "single", 30, ["WATER", "FAIRY", "BABY"], "Common", 1],
	"zubat": [[50, 4, 2, 2, 2, 67, 100], "LEECH_LIFE", "single", 20, ["POISON", "FLYING", "SOUND"], "Common", 1],
	"litwick": [[50, 4, 2, 2, 3, 51, 100], "HEX", "single", 20, ["GHOST", "FIRE", "LIGHT"], "Common", 1],
	"horsea": [[70, 6, 2, 2, 2, 52, 100], "WHIRLPOOL", "single", 24, ["DRAGON", "WATER"], "Uncommon", 2],
	"treecko": [[70, 4, 6, 6, 1, 63, 100], "LEAF_BLADE", "single", 8, ["GRASS", "MONSTER"], "Uncommon", 2],
	"omanyte": [[70, 6, 4, 6, 2, 43, 90], "ROCK_TOMB", "single", 30, ["FOSSIL", "WATER", "AMORPHOUS"], "Uncommon", 2],
	"larvitar": [[75, 7, 5, 4, 1, 39, 90], "PURSUIT", "single", 35, ["DARK", "MONSTER", "ROCK"], "Rare", 3],
	"gible": [[100, 5, 8, 8, 1, 58, 100], "DRAGON_BREATH", "line", 25, ["DRAGON", "GROUND", "MONSTER"], "Epic", 4],
	"timburr": [[140, 15, 8, 4, 1, 39, 100], "COLUMN_CRUSH", "single", 50, ["FIGHTING", "HUMAN"], "Ultra", 5]
}

# The supplied native walk cycles are not uniformly four frames. Preserve
# the authored counts for these forms; all other current cycles have four.
# The Pikachu family keeps its stable id "pikachu"; its first form is Pichu (PAC: Pichu -> Pikachu -> Raichu).
const BASE_FORM_EXCEPTIONS := {"pikachu": "pichu"}
const WALK_FRAME_EXCEPTIONS := {
	"abra": 8, "azurill": 7, "bulbasaur": 6, "butterfree": 12,
	"caterpie": 3, "chandelure": 8, "crobat": 8, "eevee": 7,
	"gastly": 12, "golbat": 8, "grovyle": 5, "haunter": 10,
	"lampent": 8, "magikarp": 7, "metapod": 10, "pupitar": 5,
	"seadra": 5, "zubat": 8, "pichu": 8
}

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
	economy = EconomyData.load_config()
	stats = CombatData.load_stats()
	synergies = SynergyModel.load_config()
	check(not evolution.is_empty() and not economy.is_empty() and not stats.is_empty() and not synergies.is_empty(), "Roster configs load")
	if not failed:
		var ids := _test_coverage_and_forms()
		_test_animation_metadata(ids)
		_test_species_table()
		_test_pool()
		_test_paths()
		_test_validation()
		_test_scaling()
		_test_merges()
		_test_fights()
		_test_views()
		_test_credits()
	print("RESULT: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _check_art(id: String) -> void:
	check(ResourceLoader.exists("res://assets/pokemon/%s.png" % id, "Texture2D"), id + " sprite")
	check(ResourceLoader.exists("res://assets/portraits/%s.png" % id, "Texture2D"), id + " portrait")
	if id != "nest":
		check(ResourceLoader.exists("res://assets/pokemon/%s_shadow.png" % id, "Texture2D"), id + " shadow")
	if id not in ["egg", "nest"]:
		check(FileAccess.file_exists("res://assets/pokemon/anim/%s/anim.json" % id), id + " animation metadata")

func _test_coverage_and_forms() -> Array[String]:
	var ids: Array[String] = []
	for species in economy.unit_tiers:
		var id := str(species)
		check(stats.has(id), id + " combat stats")
		check(synergies.species_types.has(id), id + " synergy types")
		ids.append(id)
	var forms: Dictionary = evolution.get("forms", {})
	var names: Dictionary = evolution.names
	var form_keys := forms.keys()
	var name_keys := names.keys()
	form_keys.sort()
	name_keys.sort()
	check(form_keys == name_keys and form_keys.size() == 18, "Eighteen form and name chains match")
	var scaling_keys: Array = evolution.star_stats.keys()
	scaling_keys.erase("default")
	scaling_keys.sort()
	check(scaling_keys == form_keys, "Scaling keys match form chains")
	for species in evolution.no_merge:
		check(not forms.has(species), str(species) + " is excluded from forms")
	for species in forms:
		var chain: Array = forms[species]
		check(chain.size() == 3, str(species) + " three form ids")
		if chain.size() != 3 or not names.has(species):
			continue
		check(chain[0] == BASE_FORM_EXCEPTIONS.get(species, species), str(species) + " base form")
		for i in range(chain.size()):
			var id := str(chain[i])
			check(chain[i] is String and id == str(names[species][i]).to_lower(), "%s rank %d matches evolved name" % [species, i + 1])
			if id not in ids:
				ids.append(id)
			check(EvolutionData.form_id(str(species), i + 1) == id, "%s rank %d resolves to art" % [species, i + 1])
	for id in ids:
		_check_art(id)
	return ids

func _test_animation_metadata(ids: Array[String]) -> void:
	for id in ids:
		if id in ["egg", "nest"]:
			continue
		var directory := "res://assets/pokemon/anim/%s" % id
		var file := directory + "/anim.json"
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
		check(parsed is Dictionary, id + " animation JSON parses")
		if not parsed is Dictionary:
			continue
		for kind in ["walk", "attack", "ability"]:
			for direction in ["down", "up"]:
				var label := "%s %s %s" % [id, kind, direction]
				var block: Variant = parsed.get(kind, {})
				var clip: Variant = block.get(direction) if block is Dictionary else null
				check(clip is Dictionary, label + " clip exists")
				if not clip is Dictionary:
					continue
				var frames := int(clip.get("frames", 0))
				var durations: Variant = clip.get("durations_ms", [])
				check(frames >= 1 and durations is Array and durations.size() == frames, label + " frame count and durations")
				if kind == "walk":
					check(frames == int(WALK_FRAME_EXCEPTIONS.get(id, 4)), label + " native walk frame count")
				if durations is Array:
					var positive := true
					for duration in durations:
						positive = positive and int(duration) > 0
					check(positive, label + " positive durations")
				var all_frames := true
				for i in range(frames):
					var path := "%s/%s_%s_%d.png" % [directory, kind, direction, i]
					all_frames = all_frames and FileAccess.file_exists(path)
				check(all_frames, label + " all frame PNGs exist")

func _test_species_table() -> void:
	for species in NEW_SPECIES:
		var row: Array = NEW_SPECIES[species]
		var base: Dictionary = stats.get(species, {})
		for i in range(STAT_FIELDS.size()):
			var key: String = STAT_FIELDS[i]
			check(int(base.get(key, -1)) == int(row[0][i]), "%s %s" % [species, key])
		var ability: Dictionary = base.get("ability", {})
		check(ability.get("name") == row[1] and ability.get("type") == row[2] and int(ability.get("power", -1)) == int(row[3]) and ability.get("requires_target") == true, str(species) + " ability")
		check(synergies.species_types.get(species) == row[4], str(species) + " specified types")
		check(economy.unit_tiers.get(species) == row[5] and int(economy.buy_cost_by_tier.get(row[5], -1)) == int(row[6]), str(species) + " tier and cost")
	check(stats.caterpie.ability.get("status") == "paralysis" and int(stats.caterpie.ability.get("status_ms", 0)) == 5000, "String Shot paralysis")
	check(is_equal_approx(float(stats.zubat.ability.get("heal_ratio", 0)), 1.0), "Leech Life heal ratio")
	var counts := {"Common": 27, "Uncommon": 22, "Rare": 18, "Epic": 14, "Ultra": 10}
	for tier in counts:
		check(int(economy.pool_copies_by_tier.get(tier, -1)) == int(counts[tier]), str(tier) + " pool copies")

func _pool_total(pool: Dictionary) -> int:
	var total := 0
	for count in pool.values():
		total += int(count)
	return total

func _test_pool() -> void:
	var board := BoardModel.new()
	var shop := ShopModel.new(board, 1, economy)
	var expected := 0
	var eligible := 0
	for species in economy.unit_tiers:
		var tier: String = economy.unit_tiers[species]
		if tier in economy.tiers:
			expected += int(economy.pool_copies_by_tier[tier])
			eligible += 1
			check(shop.pool.has(species), str(species) + " stocked")
		else:
			check(not shop.pool.has(species), str(species) + " special species excluded")
	check(shop.pool.size() == eligible and _pool_total(shop.pool) == expected, "Pool matches roster and configured copies")
	shop.roll_all()
	check(shop.slots.size() == 6 and not shop.slots.has("") and _pool_total(shop.pool) == expected - 6, "Six reserved offers")
	board.set_level(9)
	var valid := true
	for i in range(1000):
		shop.roll_all()
		for species in shop.slots:
			valid = valid and economy.unit_tiers.has(species) and shop.pool.has(species)
	check(valid, "1,000 seeded level-nine rolls contain only stocked species")
	check(_pool_total(shop.pool) == expected - 6, "Repeated rolls conserve pool")

func _test_paths() -> void:
	EvolutionData.reset_cache()
	var cases := [
		["charmander", 1, "charmander"], ["charmander", 2, "charmeleon"], ["charmander", 3, "charizard"],
		["charmander#7", 2, "charmeleon"], ["charmander", 0, "charmander"], ["charmander", 9, "charizard"],
		["omanyte", 3, "omastar"], ["eevee", 3, "eevee"], ["egg", 1, "egg"],
		["doesnotexist", 2, "doesnotexist"]
	]
	for row in cases:
		var species := str(row[0])
		var stars := int(row[1])
		var expected := str(row[2])
		check(EvolutionData.form_id(species, stars) == expected, "%s rank %d form lookup" % [species, stars])
		check(EvolutionData.sprite_path(species, stars) == "res://assets/pokemon/%s.png" % expected, "%s rank %d sprite path" % [species, stars])
	var custom := evolution.duplicate(true)
	custom.forms.charmander = ["charmander", "no_such_form", "charizard"]
	EvolutionData.reset_cache()
	check(EvolutionData.form_id("charmander", 2, custom) == "charmander", "Missing evolved sprite falls back")
	check(EvolutionData.sprite_path("charmander#4", 2, custom) == "res://assets/pokemon/charmander.png", "Missing sprite path fallback")
	check(EvolutionData.shadow_path("charmander", 2, custom) == "res://assets/pokemon/charmander_shadow.png", "Missing form shadow falls back")
	check(EvolutionData.form_id("charmander", 2) == "charmeleon", "Custom config does not replace default cache")
	custom.forms.charmander = ["charmander", "nest", "charizard"]
	check(EvolutionData.shadow_path("charmander", 2, custom) == "res://assets/pokemon/charmander_shadow.png", "Existing form without shadow uses base shadow")
	check(EvolutionData.anim_dir("charmander", 2, custom) == "res://assets/pokemon/anim/charmander", "Existing form without animation uses base animation")
	custom.erase("forms")
	EvolutionData.reset_cache()
	check(EvolutionData.form_id("charmander#7", 3, custom) == "charmander", "Legacy form-less config")
	check(EvolutionData.portrait_path("gible", 3).ends_with("/garchomp.png"), "Evolved portrait")
	check(EvolutionData.shadow_path("nest", 1) == "", "Nest has no shadow")
	check(EvolutionData.anim_dir("gible", 2).ends_with("/anim/gabite"), "Evolved animation directory")
	check(EvolutionData.anim_dir("egg", 1) == "" and EvolutionData.anim_dir("nest", 1) == "", "Egg and nest have no animations")
	check(EvolutionData.portrait_path("doesnotexist", 2) == "" and EvolutionData.shadow_path("doesnotexist", 2) == "" and EvolutionData.anim_dir("doesnotexist", 2) == "", "Missing optional assets return empty paths")
	for species in evolution.forms:
		var chain: Array = evolution.forms[species]
		for i in range(chain.size()):
			var id := str(chain[i])
			check(EvolutionData.shadow_path(str(species), i + 1) == "res://assets/pokemon/%s_shadow.png" % id, id + " evolved shadow path")
			check(EvolutionData.portrait_path(str(species), i + 1) == "res://assets/portraits/%s.png" % id, id + " evolved portrait path")
			check(EvolutionData.anim_dir(str(species), i + 1) == "res://assets/pokemon/anim/%s" % id, id + " evolved animation directory")

func _test_validation() -> void:
	check(EvolutionData.validate(evolution), "Shipped evolution validates")
	var malformed := [
		["charmander", "charmeleon"], ["charmander", "", "charizard"],
		["charmander", "charmeleon#2", "charizard"], "not an array",
		["charmander", 12, "charizard"], ["charmander", "   ", "charizard"]
	]
	for value in malformed:
		var custom := evolution.duplicate(true)
		custom.forms.charmander = value
		check(not EvolutionData.validate(custom), "Reject invalid form entry: " + str(value))
		check(EvolutionData.form_id("charmander", 2, custom) == "charmander", "Malformed chain returns base species")
	var custom := evolution.duplicate(true)
	custom.forms = []
	check(not EvolutionData.validate(custom), "Reject non-dictionary forms")
	custom = evolution.duplicate(true)
	custom.forms["bad#id"] = ["charmander", "charmeleon", "charizard"]
	check(not EvolutionData.validate(custom), "Reject suffixed form key")
	custom.erase("forms")
	check(EvolutionData.validate(custom), "Legacy evolution config validates")
	# Existing configurable-rank merge fixture only changes rule metadata.
	var rules := evolution.duplicate(true)
	rules.max_stars = 2
	for species in rules.names:
		rules.names[species].resize(2)
	check(not EvolutionData.validate(rules) and EvolutionData.validate_merge_config(rules), "Strict art validation and independent merge-rule validation")
	EvolutionData.reset_cache()

func _combat(species: String, stars: int) -> CombatModel:
	var model := CombatModel.new(1)
	model.star_stats = evolution.star_stats
	var players: Array[UnitData] = [UnitData.new(species, species.capitalize(), str(economy.unit_tiers[species]), stars, 3, 3)]
	model.setup(players, [{"species": "geodude", "x": 3, "y": 3, "stars": 1}])
	return model

func _test_scaling() -> void:
	var species_ids: Array = NEW_SPECIES.keys()
	species_ids.append_array(["charmander", "squirtle"])
	for species in species_ids:
		var base: Dictionary = stats[species]
		for rank in [2, 3]:
			var model := _combat(str(species), int(rank))
			check(model.entities.size() == 2, "%s rank %d setup" % [species, rank])
			if model.entities.size() != 2:
				continue
			var entity := model.entities[0]
			var mult: Dictionary = evolution.star_stats[species][str(rank)]
			var label := "%s rank %d" % [species, rank]
			check(entity.stars == int(rank) and entity.species == species, label + " keeps base species and rank")
			check(entity.max_hp == maxi(1, roundi(float(base.hp) * float(mult.hp))) and entity.hp == entity.max_hp, label + " HP scales")
			check(entity.atk == maxi(1, roundi(float(base.atk) * float(mult.atk))), label + " attack scales")
			check(entity.def == roundi(float(base.defense) * float(mult.defense)), label + " defense scales")
			check(entity.spe_def == roundi(float(base.special_defense) * float(mult.special_defense)), label + " special defense scales")
			check(entity.range == int(base.range) and entity.speed == int(base.speed) and entity.max_pp == int(base.max_pp) and entity.ability == base.ability, label + " non-scaled stats unchanged")

func _test_merges() -> void:
	var expected := {"caterpie": ["Metapod", "Butterfree"], "gible": ["Gabite", "Garchomp"], "omanyte": ["Omastar", "Omastar"]}
	for species in expected:
		var board := BoardModel.new()
		board.gold = 100
		var shop := ShopModel.new(board, 1, economy)
		var copies := int(shop.pool[species])
		var cost := shop.cost_of(str(species))
		var events: Array[Dictionary] = []
		shop.unit_merged.connect(func(event: Dictionary): events.append(event))
		# Buy nine real one-star copies; the third two-star merge cascades
		# from the ninth purchase, exercising the production shop path.
		for i in range(9):
			shop.slots[0] = str(species)
			shop.pool[species] = int(shop.pool[species]) - 1
			check(shop.buy(0), "%s purchase %d" % [species, i + 1])
			if i == 2 or i == 8:
				var rank := 2 if i == 2 else 3
				var unit := board.get_unit(str(species))
				check(board.units.size() == 1 and unit != null and unit.stars == rank and unit.unit_name == expected[species][rank - 2], "%s merges to %s" % [species, expected[species][rank - 2]])
				check(UnitView.display_name(str(species), rank) == expected[species][rank - 2], "%s evolved display name" % species)
		check(board.gold == 100 - 9 * cost and int(shop.pool[species]) == copies - 9, str(species) + " purchases conserve gold and copies")
		check(events.size() == 4 and int(events[3].stars) == 3, str(species) + " three rank-two merges and final rank-three merge")

func _has_event(model: CombatModel, kind: String) -> bool:
	for event in model.events:
		if event.get("type") == kind:
			return true
	return false

func _test_fights() -> void:
	for species in NEW_SPECIES:
		for rank in range(1, 4):
			var first := _combat(str(species), rank)
			var second := _combat(str(species), rank)
			var result := first.run_until_finished(20000)
			var other_result := second.run_until_finished(20000)
			var label := "%s rank %d" % [species, rank]
			check(first.finished and result in ["WIN", "LOSS", "DRAW"], label + " fight finishes")
			check(_has_event(first, "damage"), label + " emits damage")
			check(second.finished and result == other_result and first.events == second.events, label + " same-seed fight is deterministic")
			if species == "zubat" and rank == 1:
				check(_has_event(first, "heal"), "One-star Zubat emits heal")

func _test_views() -> void:
	var unit := UnitView.new()
	check(unit.form_id() == "", "Empty board view has no form")
	var charmander_forms := ["charmander", "charmeleon", "charizard"]
	for stars in range(1, 4):
		unit.set_unit(UnitData.new("charmander", UnitView.display_name("charmander", stars), "Common", stars))
		check(unit.form_id() == charmander_forms[stars - 1], "Board view rank %d" % stars)
	unit.set_unit(UnitData.new("gible#3", "Garchomp", "Epic", 3))
	check(unit.form_id() == "garchomp", "Suffixed owned Gible resolves Garchomp")
	var texture := UnitView._get_cached_texture(EvolutionData.sprite_path("garchomp", 3))
	check(texture != null and texture.get_size() != Vector2.ZERO, "Garchomp texture loads")
	var base := UnitView._get_cached_texture(EvolutionData.sprite_path("charmander", 1))
	var final_form := UnitView._get_cached_texture(EvolutionData.sprite_path("charmander", 3))
	check(base != null and final_form != null and base != final_form, "Base and final form textures differ")
	check(UnitView._get_cached_texture("") == null, "Empty texture path is safe")
	unit.free()
	var combat_view := CombatView.new()
	var gastly_forms := ["gastly", "haunter", "gengar"]
	for rank in range(1, 4):
		var model := _combat("gastly", rank)
		check(model.entities.size() == 2 and combat_view.form_id_of(model.entities[0]) == gastly_forms[rank - 1], "Combat view rank %d" % rank)
	combat_view.free()

func _test_credits() -> void:
	var file := "res://assets/pokemon/CREDITS.md"
	check(FileAccess.file_exists(file), "Sprite credit file exists")
	var contents := FileAccess.get_file_as_string(file)
	for species in economy.unit_tiers:
		check(contents.contains(str(species)), str(species) + " credited")
