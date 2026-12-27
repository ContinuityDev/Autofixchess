extends RefCounted
class_name PauseMenuLayout
const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const PAUSE_BUTTON: Rect2 = Rect2(232, 16, 94, 56)
const CARD: Rect2 = Rect2(440, 104, 1040, 872)
const TITLE: Rect2 = Rect2(36, 18, 968, 52)
const SUBTITLE: Rect2 = Rect2(36, 74, 968, 30)
const NAV: Rect2 = Rect2(36, 116, 968, 42)
const BODY: Rect2 = Rect2(36, 172, 968, 588)
const STATUS: Rect2 = Rect2(36, 768, 968, 28)
const ACTION_Y: int = 804
const ACTION_W: int = 296
const ACTION_H: int = 52
const ACTION_GAP: int = 20
const ACTION_START_X: int = 56
const PAUSE_INFO: Rect2 = Rect2(84, 36, 800, 112)
const PAUSE_ENEMY_TOGGLE: Rect2 = Rect2(84, 176, 800, 56)
const PAUSE_TIMERS_TOGGLE: Rect2 = Rect2(84, 248, 800, 56)
const PAUSE_SAVE_BTN: Rect2 = Rect2(174, 344, 290, 54)
const PAUSE_RESET_BTN: Rect2 = Rect2(504, 344, 290, 54)
const AUDIO_ROW_X: int = 64
const AUDIO_ROW_W: int = 840
const AUDIO_ROW_H: int = 72
const AUDIO_ROW_PITCH: int = 88
const AUDIO_START_Y: int = 32
const AUDIO_MUTE_TOGGLE: Rect2 = Rect2(64, 312, 840, 56)
const AUDIO_SAVE_BTN: Rect2 = Rect2(174, 404, 290, 54)
const AUDIO_RESET_BTN: Rect2 = Rect2(504, 404, 290, 54)
const HK_ROW_X: int = 44
const HK_ROW_W: int = 880
const HK_ROW_H: int = 62
const HK_ROW_PITCH: int = 72
const HK_START_Y: int = 20
const HK_SAVE_BTN: Rect2 = Rect2(174, 476, 290, 54)
const HK_RESET_BTN: Rect2 = Rect2(504, 476, 290, 54)


const NAV_GAP: int = 10
const AUDIO_LABEL: Rect2 = Rect2(18, 8, 180, 56)
const AUDIO_SLIDER: Rect2 = Rect2(216, 16, 500, 40)
const AUDIO_VALUE: Rect2 = Rect2(728, 8, 94, 56)
const HK_LABEL: Rect2 = Rect2(18, 7, 540, 48)
const HK_REBIND: Rect2 = Rect2(582, 7, 280, 48)
const INFO_TEXT: Rect2 = Rect2(16, 12, 768, 88)

static func nav_rect(idx: int) -> Rect2:
	var width: float = (NAV.size.x - 2 * NAV_GAP) / 3.0
	return Rect2(NAV.position.x + idx * (width + NAV_GAP), NAV.position.y, width, NAV.size.y)

static func action_btn_rect(idx: int) -> Rect2:
	return Rect2(ACTION_START_X + idx * (ACTION_W + ACTION_GAP), ACTION_Y, ACTION_W, ACTION_H)

static func audio_row_rect(idx: int) -> Rect2:
	return Rect2(AUDIO_ROW_X, AUDIO_START_Y + idx * AUDIO_ROW_PITCH, AUDIO_ROW_W, AUDIO_ROW_H)

static func hotkey_row_rect(idx: int) -> Rect2:
	return Rect2(HK_ROW_X, HK_START_Y + idx * HK_ROW_PITCH, HK_ROW_W, HK_ROW_H)
