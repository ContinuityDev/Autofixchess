extends RefCounted
class_name OfflineMenuLayout

# All coordinates are logical pixels on the pinned 1920 x 1080 canvas.
const MENU_BUTTON: Rect2 = Rect2(94, 16, 130, 56)
const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const CARD: Rect2 = Rect2(460, 110, 1000, 860)
const TITLE: Rect2 = Rect2(40, 20, 920, 58)
const SUBTITLE: Rect2 = Rect2(40, 82, 920, 32)
const NAV: Rect2 = Rect2(40, 126, 920, 42)
const BODY: Rect2 = Rect2(40, 178, 920, 608)
const STATUS: Rect2 = Rect2(40, 798, 920, 42)

# The following rectangles are local to BODY (not CARD).
const MAIN_BUTTON_SIZE: Vector2 = Vector2(540, 70)
const DIFF_HEADING: Rect2 = Rect2(0, 0, 920, 30)
const DIFF_DESCRIPTION: Rect2 = Rect2(0, 90, 920, 32)
const SEED_LABEL: Rect2 = Rect2(0, 136, 104, 44)
const SEED_INPUT: Rect2 = Rect2(112, 136, 592, 44)
const RANDOMIZE: Rect2 = Rect2(720, 136, 200, 44)
const RESOLVED_SEED: Rect2 = Rect2(112, 184, 808, 26)
const ENEMY_SYNERGIES: Rect2 = Rect2(0, 220, 448, 46)
const PHASE_TIMERS: Rect2 = Rect2(472, 220, 448, 46)
const PREVIEW_HEADING: Rect2 = Rect2(0, 284, 920, 30)
const PREVIEW_PORTRAIT: Rect2 = Rect2(28, 10, 72, 72)
const PREVIEW_NAME: Rect2 = Rect2(4, 87, 120, 44)
const PREVIEW_ELO: Rect2 = Rect2(4, 136, 120, 24)
const START: Rect2 = Rect2(260, 526, 400, 62)
const SETTINGS_ENEMY: Rect2 = Rect2(80, 150, 760, 50)
const SETTINGS_DPS: Rect2 = Rect2(80, 214, 760, 50)
const SETTINGS_TIMERS: Rect2 = Rect2(80, 278, 760, 50)
const SAVE: Rect2 = Rect2(150, 416, 300, 60)
const RESET: Rect2 = Rect2(470, 416, 300, 60)

static func nav_rect(idx: int) -> Rect2:
	return Rect2(NAV.position + Vector2(idx * 312, 0), Vector2(296, NAV.size.y))

static func main_btn_rect(idx: int) -> Rect2:
	return Rect2(Vector2(190, 95 + idx * 94), MAIN_BUTTON_SIZE)

static func diff_btn_rect(idx: int) -> Rect2:
	return Rect2(232 * idx, 38, 224, 46)

static func preview_card_rect(idx: int) -> Rect2:
	return Rect2(132 * idx, 326, 128, 168)
