extends RefCounted
class_name SynergyS5Layout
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
	var out: Array=SideMechanicsLayout.game_obstacles()
	out.append_array([Rect2(90,978,140,76),Rect2(1460,380,280,88),Rect2(340,532,270,288)])
	return out

static func board_rect(c: Dictionary,index: int) -> Rect2:
	if index<0 or index>=24:
		return Rect2()
	var b: Dictionary=c.layout.board
	var center: Vector2=Vector2(int(b.origin_x)+(index%8)*int(b.pitch),int(b.origin_y)-int(index/8)*int(b.pitch))
	var size: Vector2=Vector2.ONE*int(b.size)
	return Rect2(center-size/2,size)

static func overlap_count(c: Dictionary, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var l: Dictionary=c.layout
	var card_rect: Rect2=to_rect(l.card)
	var hud: Rect2=to_rect(l.hud)
	var badge: Rect2=to_rect(l.badge)
	var n: int=check_group([card_rect],VIEWPORT,viewport)+check_group([hud,badge],VIEWPORT,viewport)
	n+=check_group(group(c,"controls").values(),Rect2(Vector2.ZERO,card_rect.size),viewport)
	for pair in [["info","Info"],["tier","Tier0"],["entry","Card0"]]:
		n+=check_group(group(c,pair[0]).values(),Rect2(Vector2.ZERO,to_rect(l.controls[pair[1]]).size),viewport)
	for other in game_obstacles():
		for r in [hud,badge]:
			if scaled(r,viewport).intersects(scaled(other,viewport)):
				n+=1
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

static func _scan(node: Control, bounds: Rect2, errors: Array, clipped: bool = false) -> void:
	if not node.is_visible_in_tree():
		return
	var actual: Rect2 = _actual(node)
	if not clipped and not bounds.grow(0.5).encloses(actual):
		errors.append("%s outside parent" % node.name)
	var visible_rect: Rect2=actual.intersection(bounds) if clipped else actual
	if not visible_rect.has_area():
		return
	if not _text_fits(node):
		errors.append("%s text overflow" % node.name)
	var children: Array = []
	for child in node.get_children():
		if child is Control and child.is_visible_in_tree():
			children.append(child)
	var clips_children: bool=clipped or node.clip_contents or node is ScrollContainer
	for i in range(children.size()):
		var child: Control = children[i]
		var r: Rect2 = _actual(child)
		if clips_children:
			r=r.intersection(visible_rect)
		if not r.has_area():
			continue
		for j in range(i):
			var other: Control = children[j]
			var other_rect: Rect2 = _actual(other)
			if clips_children:
				other_rect=other_rect.intersection(visible_rect)
			if not other_rect.has_area():
				continue
			if r.intersects(other_rect):
				# ScrollContainer scrollbars can intentionally overlay content.
				if not (node is ScrollContainer and (child is ScrollBar or other is ScrollBar)):
					errors.append("%s overlaps %s" % [child.name,other.name])
			elif not clips_children and r.position.x < other_rect.end.x and other_rect.position.x < r.end.x:
				var gap: float = maxf(r.position.y-other_rect.end.y,other_rect.position.y-r.end.y)
				var scale_y: float = node.get_global_transform_with_canvas().y.length()
				if gap < 4.0*scale_y-0.1:
					errors.append("%s insufficient vertical space from %s" % [child.name,other.name])
		_scan(child,visible_rect,errors,clips_children)

static func tree_errors(node: Control, viewport: Vector2 = Vector2(1920,1080)) -> Array:
	var errors: Array = []
	if is_instance_valid(node):
		_scan(node,Rect2(Vector2.ZERO,viewport),errors)
	return errors

static func headroom_errors(node: Control) -> Array:
	var errors: Array=[]
	if not is_instance_valid(node) or not node.is_visible_in_tree():
		return errors
	if node is Label or node is Button:
		var fs: int=node.get_theme_font_size("font_size")
		var font: Font=node.get_theme_font("font")
		if fs<16 or node.size.y+0.1<font.get_height(fs):
			errors.append("%s insufficient font headroom"%node.name)
	for child in node.get_children():
		if child is Control:
			errors.append_array(headroom_errors(child))
	return errors
