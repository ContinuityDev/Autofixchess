extends SceneTree

# Deterministic Appendix A golden reference for ROADMAP D9 (Team planner).
var fails: int = 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		printerr("FAIL: " + msg)

func _b(v: bool) -> int:
	return 1 if v else 0

func _rect_str(r: Rect2) -> String:
	return "%d,%d,%d,%d" % [int(round(r.position.x)),int(round(r.position.y)),int(round(r.size.x)),int(round(r.size.y))]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var cfg: Dictionary = TeamPlannerData.load_config()
	_check(not cfg.is_empty(),"config valid")
	if cfg.is_empty():
		print("REFERENCE fails=%d" % fails)
		quit(1)
		return
	cfg = cfg.duplicate(true)
	var prefix: String = "user://d9_reference_%d" % OS.get_process_id()
	cfg.storage_path = prefix + "_plans.json"
	cfg.tier_path = prefix + "_tiers.json"
	cfg.plan_export_path = prefix + "_plan_export.json"
	cfg.tier_export_path = prefix + "_tier_export.json"
	var cat: Dictionary = TeamPlannerData.catalog()
	print("D9_CONFIG ver=%d units=%d active=%d items=%d plans=%d" % [int(cfg.schema_version),int(cfg.max_units),int(cfg.max_active),int(cfg.max_items),int(cfg.max_plans)])
	var icons: int = 0
	for type in TeamPlannerData.synergy_ids():
		if ResourceLoader.exists(str(TeamPlannerData.synergy_texts()[type].icon)):
			icons += 1
	print("D9_CATALOG pokemon=%d items=%d synergies=%d icons=%d portrait=%s" % [cat.species.size(),cat.item_ids.size(),TeamPlannerData.synergy_ids().size(),icons,TeamPlannerData.portrait_path("pikachu",1).get_file()])
	var m = TeamPlannerModel.new(cfg)
	_check(m.set_name("Reference Team"),"name")
	_check(m.place_unit("pikachu",0,1,1),"place pichu")
	_check(m.equip_item("magnet"),"equip magnet")
	_check(m.equip_item("heart_scale"),"equip heart scale")
	_check(m.place_unit("mareep",1,2,2),"place mareep")
	_check(m.place_unit("elekid",2,3,3),"place elekid")
	_check(m.place_unit("weedle",0,0,1),"place bench")
	_check(m.move_unit(0,1,7,1),"move")
	var syn: PackedStringArray = []
	for s in m.synergy_entries():
		syn.append("%s:%d:%d" % [str(s.type),int(s.count),int(s.tier)])
	print("D9_BOARD active=%d total=%d selected=%d,%d synergies=%s" % [m.active_count(),m.plan.board.size(),int(m.selected_x),int(m.selected_y),",".join(syn)])
	var saved: bool = m.save_plan()
	var exported: String = m.export_plan()
	m.set_name("Changed Team")
	var overwritten: bool = m.overwrite_plan("plan_1")
	var loaded: bool = m.load_plan("plan_1")
	var imported: bool = m.import_plan(exported)
	var rejected: bool = not m.import_plan("{broken")
	_check(saved and overwritten and loaded and imported and rejected,"persistence")
	print("D9_STORAGE saved=%d overwritten=%d loaded=%d imported=%d rejected=%d library=%d import_id=%s" % [_b(saved),_b(overwritten),_b(loaded),_b(imported),_b(rejected),m.library.size(),str(m.plan.id)])
	var highlighted: PackedStringArray = []
	for id in ["pikachu","squirtle","weedle",""]:
		highlighted.append(str(_b(m.highlight_shop and m.is_planned(str(id)))))
	_check(m.set_highlight(false),"disable highlight")
	print("D9_SHOP planned=%s matches=%s disabled=%d" % [",".join(PackedStringArray(m.planned_species())),"".join(highlighted),_b(not m.highlight_shop)])
	_check(m.select_synergy("ELECTRIC"),"select synergy")
	var electric: Array = TeamPlannerData.filter_species("ELECTRIC")
	var spun: String = m.spin_synergy(42)
	print("D9_WHEEL electric=%s artificial=%d spin=%s" % [",".join(PackedStringArray(electric)),TeamPlannerData.filter_species("ARTIFICIAL").size(),spun])
	var sizes: PackedStringArray = []
	for tier in TeamPlannerData.TIERS:
		sizes.append("%s:%d" % [tier,m.tiers[tier].size()])
	var before: String = m.tier_of("pikachu")
	_check(m.move_tier("pikachu",-1),"move tier up")
	var moved: String = m.tier_of("pikachu")
	_check(m.assign_tier("pikachu","S"),"assign tier")
	var tier_saved: bool = m.save_tiers()
	var tier_export: String = m.export_tiers()
	_check(m.reset_tiers(),"reset tiers")
	var reset: String = m.tier_of("pikachu")
	var tier_loaded: bool = m.load_tiers()
	var tier_imported: bool = m.import_tiers(tier_export)
	var tier_rejected: bool = not m.import_tiers("[]")
	_check(tier_saved and tier_loaded and tier_imported and tier_rejected,"tier persistence")
	print("D9_TIERS default=%s pikachu=%s>%s reset=%s saved=%d loaded=%d imported=%d rejected=%d" % [",".join(sizes),before,moved,reset,_b(tier_saved),_b(tier_loaded),_b(tier_imported),_b(tier_rejected)])
	var deleted: bool = m.delete_plan("plan_1")
	_check(deleted,"delete")
	print("D9_DELETE deleted=%d library=%d" % [_b(deleted),m.library.size()])
	var o1080: int = TeamPlannerLayout.overlap_count(Vector2(1920,1080))
	var o720: int = TeamPlannerLayout.overlap_count(Vector2(1280,720))
	_check(o1080 == 0 and o720 == 0,"layout overlaps")
	print("D9_LAYOUT menu=%s game=%s card=%s overlaps1080=%d overlaps720=%d" % [_rect_str(TeamPlannerLayout.MENU_BUTTON),_rect_str(TeamPlannerLayout.GAME_BUTTON),_rect_str(TeamPlannerLayout.CARD),o1080,o720])
	for key in ["storage_path","tier_path","plan_export_path","tier_export_path"]:
		for suffix in ["",".tmp",".corrupt"]:
			var path: String = str(cfg[key])+str(suffix)
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("REFERENCE fails=%d" % fails)
	quit(0 if fails == 0 else 1)
