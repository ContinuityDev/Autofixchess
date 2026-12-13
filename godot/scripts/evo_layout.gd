extends RefCounted
class_name EvoLayout

const PANEL = Rect2(1420, 150, 290, 244)
const TITLE = Rect2(12, 4, 266, 22)
const MEGA_ICON = Rect2(12, 32, 40, 40)
const MEGA_TEXT = Rect2(60, 30, 218, 20)
const MEGA_TARGET = Rect2(60, 52, 218, 20)
const MEGA_BUTTON = Rect2(12, 80, 128, 28)
const NEXT_BUTTON = Rect2(150, 80, 128, 28)
const EEVEE_ICON = Rect2(12, 116, 26, 26)
const EEVEE_TEXT = Rect2(44, 116, 234, 26)
const MAGIKARP_ICON = Rect2(12, 148, 26, 26)
const MAGIKARP_TEXT = Rect2(44, 148, 234, 26)
const HINT = Rect2(12, 180, 266, 56)
const BADGE_OFFSET = Vector2(0, -50)
const BADGE_SIZE = Vector2(36, 18)
const BADGE_FILL = Color(0.10, 0.20, 0.45, 0.92)

static func local_rects() -> Dictionary:
	return {"TITLE": TITLE, "MEGA_ICON": MEGA_ICON, "MEGA_TEXT": MEGA_TEXT,
		"MEGA_TARGET": MEGA_TARGET, "MEGA_BUTTON": MEGA_BUTTON, "NEXT_BUTTON": NEXT_BUTTON,
		"EEVEE_ICON": EEVEE_ICON, "EEVEE_TEXT": EEVEE_TEXT, "MAGIKARP_ICON": MAGIKARP_ICON,
		"MAGIKARP_TEXT": MAGIKARP_TEXT, "HINT": HINT}

static func badge_rect(center: Vector2) -> Rect2:
	return Rect2(center + BADGE_OFFSET - BADGE_SIZE * 0.5, BADGE_SIZE)
