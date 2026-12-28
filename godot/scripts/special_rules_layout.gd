extends RefCounted
class_name SpecialRulesLayout
const OVERLAY: Rect2 = Rect2(0,0,1920,1080)
const CARD: Rect2 = Rect2(40,30,1840,1020)
const MENU_BUTTON: Rect2 = Rect2(1500,672,300,56)
const GAME_BUTTON: Rect2 = Rect2(0,520,80,160)

static func to_rect(v: Array) -> Rect2:
	return Rect2(float(v[0]),float(v[1]),float(v[2]),float(v[3])) if SpecialRulesData.valid_rect(v) else Rect2()

static func group(c: Dictionary, name: String) -> Dictionary:
	var out: Dictionary = {}
	for key in c.get("layout",{}).get(name,{}):
		out[key] = to_rect(c.layout[name][key])
	return out

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport / OVERLAY.size
	return Rect2(rect.position * factor,rect.size * factor)

static func menu_obstacles() -> Array:
	var out: Array = TeamPlannerLayout.menu_obstacles()
	out.append(TeamPlannerLayout.MENU_BUTTON)
	return out

static func game_obstacles() -> Array:
	var out: Array = TeamPlannerLayout.game_obstacles()
	out.append(TeamPlannerLayout.GAME_BUTTON)
	return out

static func check_group(rectangles: Array, bounds: Rect2, viewport: Vector2) -> int:
	var errors: int = 0
	for i in range(rectangles.size()):
		var r: Rect2 = scaled(rectangles[i],viewport)
		if not scaled(bounds,viewport).grow(0.001).encloses(r):
			errors += 1
		for j in range(i+1,rectangles.size()):
			if r.intersects(scaled(rectangles[j],viewport)):
				errors += 1
	return errors

static func overlap_count(c: Dictionary, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var main: Dictionary = group(c,"controls")
	var n: int = check_group([CARD],OVERLAY,viewport)
	n += check_group(main.values(),Rect2(Vector2.ZERO,CARD.size),viewport)
	for name in ["list","detail"]:
		var bounds: Rect2 = main[name.capitalize()]
		n += check_group(group(c,name).values(),Rect2(Vector2.ZERO,bounds.size),viewport)
	for pair in [[MENU_BUTTON,menu_obstacles()],[GAME_BUTTON,game_obstacles()]]:
		for obstacle in pair[1]:
			if scaled(pair[0],viewport).intersects(scaled(obstacle,viewport)):
				n += 1
	return n
