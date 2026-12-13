extends RefCounted
class_name WeatherLayout

const OVERLAY = Rect2(624,136,768,576)
const FEATHER = 10
const BADGE = Rect2(1384,8,260,72)
const BADGE_ICON_FRAME = Rect2(8,8,56,56)
const BADGE_ICON = Rect2(12,12,48,48)
const BADGE_NAME = Rect2(72,6,180,30)
const BADGE_SUMMARY = Rect2(72,38,180,26)
const NAME_FONT = 24
const SUMMARY_FONT = 16
const BOLT_WIDTH = 4.0
const FLASH_RADIUS = 30.0
const BOLT_COLOR = Color("#fff8c0")

static func to_global(rect: Rect2, origin: Rect2) -> Rect2:
	return Rect2(rect.position+origin.position,rect.size)

static func cell_center(x: int, y: int) -> Vector2:
	return CombatView.screen_pos(Vector2(x,y))-OVERLAY.position
