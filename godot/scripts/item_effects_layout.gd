extends RefCounted
class_name ItemEffectsLayout

const OVERLAY = Rect2(624, 136, 768, 576)
const LINE_WIDTH = 3.0
const RING_WIDTH = 3.0
const OUTLINE_SIZE = 4
const ICON_GAP = 2.0

static func to_global(rect: Rect2, origin: Rect2) -> Rect2:
	return Rect2(rect.position + origin.position, rect.size)

static func cell_center(x: int, y: int) -> Vector2:
	return CombatView.screen_pos(Vector2(x, y)) - OVERLAY.position
