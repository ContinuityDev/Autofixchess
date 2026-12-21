extends RefCounted
class_name DpsMeterLayout

const TOGGLE: Rect2 = Rect2(1656, 16, 160, 56)
const PANEL: Rect2 = Rect2(1420, 88, 392, 652)
const HEADER: Rect2 = Rect2(12, 8, 336, 30)
const TIMER_LABEL: Rect2 = Rect2(260, 8, 86, 30)
const CLOSE: Rect2 = Rect2(354, 10, 26, 26)
const TAB_BAR: Rect2 = Rect2(12, 44, 368, 34)
const TAB_WIDTH: int = 118
const TAB_HEIGHT: int = 34
const TAB_GAP: int = 7
const SUBTITLE: Rect2 = Rect2(12, 84, 368, 22)
const ALLY_HEADER: Rect2 = Rect2(12, 110, 368, 22)
const ALLY_ROWS_Y: int = 136
const ROW_HEIGHT: int = 38
const ROW_PITCH: int = 40
const ROW_WIDTH: int = 368
const ENEMY_HEADER: Rect2 = Rect2(12, 384, 368, 22)
const ENEMY_ROWS_Y: int = 410
const LOG_BOX: Rect2 = Rect2(12, 110, 368, 530)
const ROW_PORTRAIT: Rect2 = Rect2(2, 2, 34, 34)
const ROW_NAME: Rect2 = Rect2(42, 0, 240, 22)
const ROW_VALUE: Rect2 = Rect2(284, 0, 80, 22)
const ROW_BAR: Rect2 = Rect2(42, 23, 322, 13)

static func tab_rect(idx: int) -> Rect2:
	return Rect2(TAB_BAR.position + Vector2(idx * (TAB_WIDTH + TAB_GAP), 0), Vector2(TAB_WIDTH, TAB_HEIGHT))

static func ally_row_rect(idx: int) -> Rect2:
	return Rect2(ALLY_HEADER.position.x, ALLY_ROWS_Y + idx * ROW_PITCH, ROW_WIDTH, ROW_HEIGHT)

static func enemy_row_rect(idx: int) -> Rect2:
	return Rect2(ENEMY_HEADER.position.x, ENEMY_ROWS_Y + idx * ROW_PITCH, ROW_WIDTH, ROW_HEIGHT)

static func to_global(local: Rect2) -> Rect2:
	return Rect2(PANEL.position + local.position, local.size)
