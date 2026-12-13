extends RefCounted
class_name EggLayout

const PANEL = Rect2(340, 320, 270, 204)
const TITLE = Rect2(12, 4, 246, 22)
const OFFER_ART = Rect2(12, 30, 64, 64)
const OFFER_NAME = Rect2(84, 30, 174, 20)
const OFFER_PRICE = Rect2(84, 52, 74, 20)
const BUY = Rect2(166, 50, 92, 28)
const HINT = Rect2(12, 98, 246, 40)
const BABY_ICON = Rect2(12, 142, 26, 26)
const BABY_TEXT = Rect2(44, 142, 214, 26)
const EGG_ICON = Rect2(12, 172, 26, 26)
const EGG_TEXT = Rect2(44, 172, 214, 26)
const BADGE_OFFSET = Vector2(24, -26)
const BADGE_RADIUS = 12.0
const HP_OFFSET = Vector2(-30, -50)
const GOLD_FILL = Color("#e6cb49")
const DARK_FILL = Color("#1d2733")

static func rects() -> Dictionary:
	return {"TITLE": TITLE, "OFFER_ART": OFFER_ART, "OFFER_NAME": OFFER_NAME,
		"OFFER_PRICE": OFFER_PRICE, "BUY": BUY, "HINT": HINT, "BABY_ICON": BABY_ICON,
		"BABY_TEXT": BABY_TEXT, "EGG_ICON": EGG_ICON, "EGG_TEXT": EGG_TEXT}

static func to_global(local: Rect2) -> Rect2:
	return Rect2(local.position + PANEL.position, local.size)
