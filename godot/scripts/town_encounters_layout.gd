extends RefCounted
class_name TownEncountersLayout
const VIEWPORT: Rect2 = Rect2(0,0,1920,1080)

static func to_rect(v: Array) -> Rect2:
	if v.size() != 4:
		return Rect2()
	return Rect2(float(v[0]),float(v[1]),float(v[2]),float(v[3]))

static func group(c: Dictionary, name: String) -> Dictionary:
	var out: Dictionary = {}
	for k in c.get("layout",{}).get(name,{}):
		out[k] = to_rect(c.layout[name][k])
	return out

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport/VIEWPORT.size
	return Rect2(rect.position*factor,rect.size*factor)

static func check_group(rectangles: Array, bounds: Rect2, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var n: int = 0
	var b: Rect2 = scaled(bounds,viewport)
	for i in range(rectangles.size()):
		var raw: Rect2 = rectangles[i] if rectangles[i] is Rect2 else to_rect(rectangles[i])
		var r: Rect2 = scaled(raw,viewport)
		if not r.has_area() or not b.encloses(r):
			n += 1
		for j in range(i):
			var other: Rect2 = rectangles[j] if rectangles[j] is Rect2 else to_rect(rectangles[j])
			if r.intersects(scaled(other,viewport)):
				n += 1
	return n

static func game_obstacles() -> Array:
	var out: Array = [HudLayout.LOGO,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.SHOP,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,HudLayout.ATLAS,TimerLayout.TIMELINE,WeatherLayout.BADGE,DpsMeterLayout.TOGGLE,DpsMeterLayout.PANEL,OfflineMenuLayout.MENU_BUTTON,PauseMenuLayout.PAUSE_BUTTON,LocalSaveLayout.SAVE_BUTTON,AfterGameLayout.REOPEN_BUTTON,TeamPlannerLayout.GAME_BUTTON,SpecialRulesLayout.GAME_BUTTON,Rect2(624,136,768,714),Rect2(340,256,270,564)]
	for i in range(5):
		out.append(Rect2(0,80+70*i,80,70))
	for y in HudLayout.PLAYER_Y:
		out.append(Rect2(Vector2(HudLayout.PLAYER_X,y),HudLayout.PLAYER_SIZE))
	return out

static func overlap_count(c: Dictionary, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var l: Dictionary = c.layout
	var card: Rect2 = to_rect(l.card)
	var hud: Rect2 = to_rect(l.hud)
	var n: int = check_group([card],VIEWPORT,viewport)+check_group([hud],VIEWPORT,viewport)
	n += check_group(group(c,"controls").values(),Rect2(Vector2.ZERO,card.size),viewport)
	n += check_group(group(c,"info").values(),Rect2(Vector2.ZERO,to_rect(l.controls.Info).size),viewport)
	n += check_group(group(c,"offer").values(),Rect2(Vector2.ZERO,to_rect(l.controls.Card0).size),viewport)
	for other in game_obstacles():
		if scaled(hud,viewport).intersects(scaled(other,viewport)):
			n += 1
	return n

static func _actual(c: Control) -> Rect2:
	var t: Transform2D = c.get_global_transform_with_canvas()
	return Rect2(t*Vector2.ZERO,c.size*Vector2(t.x.length(),t.y.length()))

static func _text_fits(c: Control) -> bool:
	if not c is Label and not c is Button:
		return true
	var font: Font = c.get_theme_font("font")
	var fs: int = c.get_theme_font_size("font_size")
	var width: float = c.size.x
	var height: float = c.size.y
	if c is Button:
		var box: StyleBox = c.get_theme_stylebox("normal")
		width -= box.get_minimum_size().x
		height -= box.get_minimum_size().y
	var text: String = str(c.get("text"))
	if text.is_empty():
		return true
	if c is Label and int(c.get("autowrap_mode")) != TextServer.AUTOWRAP_OFF:
		var paragraph: TextParagraph = TextParagraph.new()
		paragraph.width = width
		paragraph.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		paragraph.add_string(text,font,fs)
		return paragraph.get_size().y <= height+1.0
	for line in text.split("\n"):
		if font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x > width+1.0:
			return false
	return font.get_height(fs)*text.split("\n").size() <= height+1.0

static func _scan(node: Control, bounds: Rect2, errors: Array) -> void:
	if not node.is_visible_in_tree():
		return
	var actual: Rect2 = _actual(node)
	if not bounds.grow(0.5).encloses(actual):
		errors.append("%s outside parent" % node.name)
	if not _text_fits(node):
		errors.append("%s text overflow" % node.name)
	var children: Array = []
	for child in node.get_children():
		if child is Control and child.is_visible_in_tree():
			children.append(child)
	for i in range(children.size()):
		var child: Control = children[i]
		var r: Rect2 = _actual(child)
		if not node.clip_contents and not node is ScrollContainer:
			for j in range(i):
				var other: Control = children[j]
				if r.intersects(_actual(other)):
					errors.append("%s overlaps %s" % [child.name,other.name])
		var next_bounds: Rect2 = actual
		if node.clip_contents or node is ScrollContainer:
			next_bounds = bounds.merge(r)
		_scan(child,next_bounds,errors)

static func tree_errors(node: Control, viewport: Vector2 = Vector2(1920,1080)) -> Array:
	var errors: Array = []
	if is_instance_valid(node):
		_scan(node,Rect2(Vector2.ZERO,viewport),errors)
	return errors
