extends RefCounted
class_name CombatRulesLayout
const VIEWPORT: Rect2 = Rect2(0,0,1920,1080)

static func to_rect(v: Array) -> Rect2:
	return Rect2(float(v[0]),float(v[1]),float(v[2]),float(v[3])) if v.size() == 4 else Rect2()

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var ratio: Vector2 = viewport / VIEWPORT.size
	var start: Vector2 = rect.position*ratio
	return Rect2(start,rect.end*ratio-start)

static func _relative(v: Array, p: Vector2) -> Rect2:
	var r: Rect2 = to_rect(v)
	r.position += p
	return r

static func bar_rects(c: Dictionary, p: Vector2) -> Array:
	return [_relative(c.layout.hp_bar,p),_relative(c.layout.pp_bar,p)]

static func free_rect(r: Rect2, obstacles: Array, bounds: Rect2) -> bool:
	if not r.has_area() or not bounds.encloses(r):
		return false
	for o in obstacles:
		if o is Rect2 and o.has_area() and r.intersects(o):
			return false
	return true

static func _offsets(original: Array) -> Array:
	var result: Array = original.duplicate()
	for distance in [16,32,48,64,80,96]:
		for off in original:
			for dir in [Vector2i(-1,0),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,1)]:
				result.append([int(off[0])+dir.x*distance,int(off[1])+dir.y*distance])
	return result

static func badge_group(c: Dictionary, p: Vector2, count: int, obstacles: Array) -> Array:
	var l: Dictionary = c.layout
	var n: int = clampi(count,0,int(l.max_badges))
	if n == 0:
		return []
	var sz: Vector2 = Vector2(float(l.badge_size[0]),float(l.badge_size[1]))
	var gap: float = float(l.badge_gap)
	var bounds: Rect2 = to_rect(l.badge_area)
	for off in _offsets(l.badge_offsets):
		var pos: Vector2 = p+Vector2(float(off[0]),float(off[1]))
		var group: Rect2 = Rect2(pos,Vector2(n*sz.x+(n-1)*gap,sz.y))
		if free_rect(group,obstacles,bounds):
			var result: Array = []
			for i in range(n):
				result.append(Rect2(pos+Vector2(i*(sz.x+gap),0),sz))
			return result
	return []

static func floating(c: Dictionary, p: Vector2, age: int, obstacles: Array) -> Rect2:
	var l: Dictionary = c.layout
	var sz: Vector2 = Vector2(float(l.float_size[0]),float(l.float_size[1]))
	var rise: float = floori(maxi(0,age)/150.0)*2.0
	for off in _offsets(l.float_offsets):
		var r: Rect2 = Rect2(p+Vector2(float(off[0]),float(off[1])-rise),sz)
		if free_rect(r,obstacles,to_rect(l.badge_area)):
			return r
	return Rect2()

static func projectile(c: Dictionary, start: Vector2, finish: Vector2, progress: float, obstacles: Array) -> Rect2:
	var l: Dictionary = c.layout
	var sz: float = float(l.projectile_size)
	var center: Vector2 = start.lerp(finish,clampf(progress,0,1))-Vector2(0,float(l.projectile_lift))
	for offset in [Vector2.ZERO,Vector2(0,-20),Vector2(20,0),Vector2(-20,0),Vector2(0,20)]:
		var r: Rect2 = Rect2(center+offset-Vector2.ONE*sz/2.0,Vector2.ONE*sz)
		if free_rect(r,obstacles,to_rect(l.badge_area)):
			return r
	return Rect2()

static func detail(c: Dictionary, obstacles: Array) -> Rect2:
	var all: Array = obstacles.duplicate()
	all.append(to_rect(c.layout.board))
	for candidate in c.layout.detail_candidates:
		var r: Rect2 = to_rect(candidate)
		if free_rect(r,all,VIEWPORT):
			return r
	return Rect2()

static func detail_controls(c: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key in c.layout.detail_controls:
		result[key] = to_rect(c.layout.detail_controls[key])
	return result

static func check_group(rectangles: Array, bounds: Rect2, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var errors: int = 0
	var prev: Array = []
	for r in rectangles:
		var actual: Rect2 = scaled(r,viewport)
		if not free_rect(actual.grow(-0.001),prev,scaled(bounds,viewport).grow(0.001)):
			errors += 1
		prev.append(actual.grow(-0.001))
	return errors

static func overlap_count(c: Dictionary, viewport: Vector2 = Vector2(1920,1080)) -> int:
	var errors: int = check_group(detail_controls(c).values(),Rect2(Vector2.ZERO,Vector2(float(c.layout.detail_size[0]),float(c.layout.detail_size[1]))),viewport)
	var p: Vector2 = Vector2(960,472)
	var bars: Array = bar_rects(c,p)
	var badges: Array = badge_group(c,p,3,bars)
	var f: Rect2 = floating(c,p,0,bars+badges)
	if badges.size() != 3 or not f.has_area():
		return errors+1
	return errors+check_group(bars+badges+[f],to_rect(c.layout.badge_area),viewport)
