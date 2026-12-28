extends RefCounted
class_name AbilitiesWave10Detail

const W10Data = preload("res://scripts/abilities_wave10_data.gd")
const AP_COLOR: String = "#d172ff"

static func purple(value: int, markup: bool = true) -> String:
	return "[color=%s]%d[/color]" % [AP_COLOR,value] if markup else "%d" % value

static func seconds(ms: int) -> String:
	if ms % 1000 == 0:
		return "%d" % (ms/1000)
	return ("%.3f" % (float(ms)/1000.0)).rstrip("0").rstrip(".")

static func format_ability(c: Dictionary, e: CombatEntity, roster_cfg: Dictionary = {}) -> Dictionary:
	if e == null:
		return {}
	var a: Dictionary = W10Data.ability_for(c,e.species)
	if a.is_empty():
		return {}
	var stats: Dictionary = W10Data.entity_stats(e)
	var base: int = W10Data.base_power(a,e.stars,stats)
	var value: int = W10Data.displayed_value(a,base,e.ap)
	var secondary: int = W10Data.star_value(a.secondary,e.stars)
	if str(a.pattern) in ["rollout_def"]:
		secondary = W10Data.scaled(secondary,e.ap)
	var duration: int = int(a.duration_ms)
	var suffix: String = " Base %d; AP %d. " % [base,e.ap]
	var star_values: Array[int] = []
	var species: Dictionary = roster_cfg.get("species",{}).get(e.species,{})
	for rank in range(1,4):
		var rank_stats: Dictionary = stats.duplicate()
		if rank != e.stars and not species.is_empty() and str(a.pattern) in ["crush_claw","drain_punch","rollout_def"]:
			for key in ["atk","defense"]:
				var start: int = int(species.combat[key])
				rank_stats[key] = start if rank == 1 else roundi(float(start)*float(species.star_stats[str(rank)][key]))
		star_values.append(W10Data.displayed_value(a,W10Data.base_power(a,rank,rank_stats),e.ap))
	return {"name":str(a.name),"description":_render(a,e.stars,value,secondary,duration,false)+suffix+"Scales with AP.",
		"markup":_render(a,e.stars,value,secondary,duration,true)+suffix+"[color="+AP_COLOR+"]Scales with AP.[/color]",
		"id":str(a.id),"base":base,"value":value,"ap":e.ap,"stars":e.stars,"star_values":star_values,"c2":true}

static func _render(a: Dictionary, stars: int, current: int, secondary: int, duration: int, markup: bool) -> String:
	var value: String = str(a.description)
	if markup:
		value = value.replace("[","[lb]")
	var pattern: String = str(a.pattern)
	var secondary_text: String = "%d"%secondary
	if pattern in ["rollout_def"]:
		secondary_text = purple(secondary,markup)
	var power_text: String = purple(current,markup)
	if pattern == "protect_self":
		power_text = seconds(current)
		if markup:
			power_text = "[color=%s]%s[/color]" % [AP_COLOR,power_text]
	return value.replace("{power}",power_text).replace("{secondary}",secondary_text).replace("{count}","%d"%W10Data.star_value(a.count,stars)).replace("{duration}",seconds(duration)).replace("{radius}","%d"%int(a.radius)).replace("{base_percent}","%d"%W10Data.star_value(a.power,stars))

static func decorate(panel: UnitDetailPanel, c: Dictionary, roster_cfg: Dictionary, evo: Dictionary, syn: Dictionary) -> bool:
	if panel == null or not panel.is_open():
		return false
	var e: CombatEntity = panel.entity_source
	if panel.target_kind == "unit" and panel.unit_source != null:
		var species: String = panel.unit_source.id.split("#")[0]
		if W10Data.ability_for(c,species).is_empty():
			return false
		e = RosterData.preview(roster_cfg,panel.unit_source,evo)
	if e == null:
		return false
	var formatted: Dictionary = format_ability(c,e,roster_cfg)
	if formatted.is_empty():
		return false
	var changed: bool = not is_instance_valid(panel.ability_description_label) or not is_instance_valid(panel.ability_name_label)
	if not changed:
		changed = panel.ability_description_label.text != str(formatted.markup) or panel.ability_name_label.text != str(formatted.name)
	var next: Dictionary = panel.view.duplicate(true)
	if next.is_empty() or str(next.get("species","")) != e.species:
		next = RosterData.view_of_entity(roster_cfg,e,syn)
	if next.is_empty():
		return false
	# Preserve the parent's vanilla signature so that the live refresh does
	# not rebuild the same generic footer and then the C2 footer every tick.
	var parent_signature: Array = panel._structure.duplicate(true)
	next.ability = formatted
	panel.view = next
	if changed:
		panel._rebuild()
		panel._structure = parent_signature
		panel._update_values()
	# RichTextLabel may finish wrapping one frame later in Godot 4.3.
	# Expand without rebuilding even when the text is unchanged.
	var label: RichTextLabel = panel.ability_description_label
	if is_instance_valid(label):
		var h: float = maxf(label.size.y,float(label.get_content_height())+4.0)
		var extra: float = h-label.size.y
		if extra > 0.0:
			label.size.y = h
			panel.ability_footer.size.y += extra
			panel.size.y += extra
	panel.global_position = UnitDetailPanel.position_for(panel.anchor,panel.size)
	panel.global_position = Vector2(clampf(panel.global_position.x,0.0,maxf(0.0,1920.0-panel.size.x)),clampf(panel.global_position.y,0.0,maxf(0.0,1080.0-panel.size.y)))
	return changed

static func showcase(c: Dictionary, roster_cfg: Dictionary, ap: int = 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in c.get("order",[]):
		var a: Dictionary = c.abilities[id]
		var sid: String = str(a.species)
		var s: Dictionary = roster_cfg.get("species",{}).get(sid,{})
		if s.is_empty():
			continue
		var e: CombatEntity = CombatEntity.new(sid,sid,0,Vector2i.ZERO,s.combat)
		e.ap = ap
		var formatted: Dictionary = format_ability(c,e,roster_cfg)
		formatted.species = sid
		formatted.portrait = "res://assets/portraits/%s.png" % str(s.forms[0])
		out.append(formatted)
	return out

static func build_showcase(c: Dictionary, roster_cfg: Dictionary, ap: int = 0) -> VBoxContainer:
	var container: VBoxContainer = VBoxContainer.new()
	for entry in showcase(c,roster_cfg,ap):
		var label: RichTextLabel = RichTextLabel.new()
		label.bbcode_enabled = true
		label.fit_content = true
		label.scroll_active = false
		label.custom_minimum_size.x = 300
		label.add_theme_color_override("default_color",Color.WHITE)
		label.text = "[b]"+str(entry.name)+"[/b]\n"+str(entry.markup)
		container.add_child(label)
	return container

static func make_watcher(host_node: Node) -> Node:
	var watcher: Watcher = Watcher.new()
	watcher.host_ref = weakref(host_node)
	watcher.name = "AbilitiesWave10Watcher"
	return watcher

class Watcher extends Node:
	var host_ref: WeakRef
	var panel_ref: WeakRef
	var layer: CastNames

	func _ready() -> void:
		layer = CastNames.new()
		layer.name = "AbilityCastNames"
		layer.host_ref = host_ref
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.position = Vector2.ZERO
		layer.size = Vector2(1920,1080)
		layer.z_index = 3
		add_child(layer)

	func bind(panel: UnitDetailPanel) -> void:
		panel_ref = weakref(panel) if is_instance_valid(panel) else null

	func _process(_delta: float) -> void:
		var host = host_ref.get_ref() if host_ref != null else null
		if not is_instance_valid(host):
			return
		var panel = panel_ref.get_ref() if panel_ref != null else host.unit_detail
		if is_instance_valid(panel) and panel.is_open():
			host._abilities_wave10_sync()
		if is_instance_valid(layer):
			layer.queue_redraw()

class CastNames extends Control:
	var host_ref: WeakRef

	func _draw() -> void:
		var host = host_ref.get_ref() if host_ref != null else null
		if not is_instance_valid(host) or host.combat == null or not is_instance_valid(host.combat_view) or not host.combat_view.is_visible_in_tree():
			return
		var c: CombatModel = host.combat
		if c.finished or c.abilities_wave10 == null:
			return
		var engine = c.abilities_wave10
		var seen: Dictionary = {}
		for i in range(engine.history.size()-1,-1,-1):
			var event: Dictionary = engine.history[i]
			var age: int = c.time_ms-int(event.t)
			if age >= 1200:
				break
			if str(event.type) != "cast" or seen.has(event.src):
				continue
			seen[event.src] = true
			var e: CombatEntity = c._entity_by_id(str(event.src))
			if e == null or e.hp <= 0:
				continue
			var ability: Dictionary = engine.definition(e)
			if ability.is_empty():
				continue
			var visual: Dictionary = host.combat_view.visual_of(e)
			var p: Vector2 = CombatView.screen_pos(visual.grid)
			var label: String = str(ability.name)
			var font: Font = HudStyle.font()
			var width: float = font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
			var pos: Vector2 = p+Vector2(-width*0.5,-36.0-float(age)*0.01)
			var alpha: float = 1.0-clampf(float(age)/1200.0,0.0,1.0)
			draw_string_outline(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,17,4,Color(0,0,0,alpha))
			draw_string(font,pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(0.95,0.85,1.0,alpha))
