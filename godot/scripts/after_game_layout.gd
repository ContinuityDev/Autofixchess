extends RefCounted
class_name AfterGameLayout

const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const REOPEN_BUTTON: Rect2 = Rect2(1480, 16, 160, 56)
const CARD: Rect2 = Rect2(380, 76, 1160, 928)
const TITLE: Rect2 = Rect2(36, 18, 1088, 50)
const SUBTITLE: Rect2 = Rect2(36, 72, 1088, 30)
const NAV: Rect2 = Rect2(36, 114, 1088, 42)
const BODY: Rect2 = Rect2(36, 168, 1088, 632)
const STATUS: Rect2 = Rect2(36, 808, 1088, 28)
const STANDINGS_HEADER: Rect2 = Rect2(0, 0, 1088, 36)
const RANK: Rect2 = Rect2(8, 7, 58, 54)
const AVATAR: Rect2 = Rect2(74, 8, 52, 52)
const PLAYER_NAME: Rect2 = Rect2(134, 7, 218, 54)
const LIFE: Rect2 = Rect2(358, 7, 132, 54)
const RECORD: Rect2 = Rect2(498, 7, 92, 54)
const LEVEL: Rect2 = Rect2(598, 7, 66, 54)
const RECAP_HEADER: Rect2 = Rect2(0, 0, 1088, 36)
const RECAP_SCROLL: Rect2 = Rect2(0, 44, 1088, 588)
const RECAP_STAGE: Rect2 = Rect2(8, 8, 62, 50)
const RECAP_OPPONENT: Rect2 = Rect2(78, 8, 224, 50)
const RECAP_RESULT: Rect2 = Rect2(310, 8, 94, 50)
const RECAP_HP: Rect2 = Rect2(412, 8, 132, 50)
const RECAP_PORTRAIT: Rect2 = Rect2(552, 10, 46, 46)
const RECAP_NAME: Rect2 = Rect2(606, 8, 176, 50)
const RECAP_DAMAGE: Rect2 = Rect2(790, 8, 122, 50)
const RECAP_SYNERGIES: Rect2 = Rect2(920, 8, 138, 50)
const KPI_TITLE: Rect2 = Rect2(6, 8, 196, 26)
const KPI_VALUE: Rect2 = Rect2(6, 40, 196, 50)
const HISTORY_HEADING: Rect2 = Rect2(0, 112, 1088, 30)
const HISTORY_SCROLL: Rect2 = Rect2(0, 148, 1088, 484)
const HISTORY_RANK: Rect2 = Rect2(8, 8, 58, 66)
const HISTORY_INFO: Rect2 = Rect2(76, 8, 396, 32)
const HISTORY_TIME: Rect2 = Rect2(76, 45, 396, 28)
const HISTORY_RECORD: Rect2 = Rect2(480, 8, 154, 66)
const SCROLL_ROW_WIDTH: int = 1066
const RECAP_ROW_HEIGHT: int = 66
const HISTORY_ROW_HEIGHT: int = 82
const ROW_GAP: int = 6

static func nav_rect(idx: int) -> Rect2:
	return Rect2(NAV.position + Vector2(366 * idx, 0), Vector2(356, NAV.size.y))

static func standings_row_rect(idx: int) -> Rect2:
	return Rect2(0, 44 + idx * 73, BODY.size.x, 67)

static func team_portrait_rect(idx: int) -> Rect2:
	return Rect2(672 + idx * 50, 11, 46, 46)

static func kpi_card_rect(idx: int) -> Rect2:
	return Rect2(idx * 220, 0, 208, 102)

static func action_btn_rect(idx: int) -> Rect2:
	return Rect2(36 + idx * 366, 850, 356, 56)

static func history_portrait_rect(idx: int) -> Rect2:
	return Rect2(642 + idx * 52, 18, 46, 46)
