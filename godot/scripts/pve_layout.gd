extends RefCounted
class_name PveLayout

const PANEL = Rect2(648, 140, 720, 280)
const TOAST = Rect2(648, 140, 720, 100)
const TITLE = Rect2(16, 8, 688, 40)
const SUBTITLE = Rect2(16, 48, 688, 28)
const CARD_SIZE = Vector2(216, 176)
const CARD_FIRST = Vector2(24, 84)
const CARD_PITCH = 232.0
const CARD_KEY = Rect2(6, 6, 28, 28)
const CARD_ICON = Rect2(84, 8, 48, 48)
const CARD_NAME = Rect2(6, 60, 204, 30)
const CARD_STATS = Rect2(6, 92, 204, 44)
const CARD_RECIPE = Rect2(6, 140, 204, 28)
const TOAST_TITLE = Rect2(16, 6, 688, 36)
const TOAST_SLOT_FIRST = Vector2(16, 48)
const TOAST_SLOT_SIZE = Vector2(164, 44)
const TOAST_SLOT_PITCH = 172.0
const TOAST_ICON = Rect2(0, 2, 40, 40)
const TOAST_NAME = Rect2(46, 0, 118, 44)
const TOAST_SLOTS = 4
const CARD_COUNT = 3
const TOAST_SECONDS = 6.0

static func card(i: int) -> Rect2:
	return Rect2(CARD_FIRST + Vector2(CARD_PITCH * i, 0), CARD_SIZE)

static func toast_slot(i: int) -> Rect2:
	return Rect2(TOAST_SLOT_FIRST + Vector2(TOAST_SLOT_PITCH * i, 0), TOAST_SLOT_SIZE)

static func to_global(rect: Rect2, origin: Rect2) -> Rect2:
	return Rect2(rect.position + origin.position, rect.size)
