extends RefCounted
class_name TimerLayout

const TIMELINE = Rect2(635, 87, 732, 40)
const PHASE_CHIP = Rect2(0, 0, 104, 40)
const COUNTDOWN = Rect2(110, 0, 84, 40)
const BADGE_FIRST_X = 202.0
const BADGE_PITCH = 60.0
const BADGE_SIZE = Vector2(54, 40)
const READY = Rect2(592, 0, 140, 40)
const BADGE_COUNT = 6
const BADGE_TAG = Rect2(0, 2, 54, 16)
const BADGE_NUMBER = Rect2(0, 18, 54, 22)

static func badge(i: int) -> Rect2:
	return Rect2(Vector2(BADGE_FIRST_X + BADGE_PITCH * i, 0), BADGE_SIZE)

static func global(rect: Rect2) -> Rect2:
	return Rect2(rect.position + TIMELINE.position, rect.size)
