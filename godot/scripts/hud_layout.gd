extends RefCounted
class_name HudLayout

const VIEWPORT := Rect2(0, 0, 1920, 1080)
const LEFT_RAIL := Rect2(0, 0, 84, 1080)
const LOGO := Rect2(0, 0, 80, 80)
const RAIL_BUTTON := Rect2(0, 80, 80, 70)
const EXIT := Rect2(0, 1010, 80, 70)
const SYNERGIES := Rect2(94, 97, 228, 756)
const SYNERGY_ROW := Rect2(107, 221, 202, 79)
const SYNERGY_ROW_PITCH := 93
const STAGE := Rect2(635, 6, 732, 60)
const TIMER := Rect2(635, 66, 732, 17)
const PLAYER_Y := [8, 136, 271, 406, 541, 676, 811, 946]
const PLAYER_SIZE := Vector2(89, 117)
const PLAYER_X := 1829
const LIFE := Rect2(268, 828, 160, 58)
const GOLD := Rect2(454, 828, 145, 58)
const TEAM := Rect2(1563, 828, 173, 58)
const SHOP := Rect2(238, 881, 1529, 191)
const ODDS := Rect2(256, 919, 259, 39)
const LOCK := Rect2(256, 984, 60, 66)
const REFRESH := Rect2(326, 984, 191, 66)
const POOL_TOP := Rect2(536, 901, 70, 70)
const POOL_BOTTOM := Rect2(536, 984, 70, 70)
const CARD := Rect2(620, 919, 143, 115)
const CARD_PITCH := 151
const LEVEL := Rect2(1536, 921, 59, 37)
const BUY_XP := Rect2(1601, 912, 150, 52)
const XP := Rect2(1542, 992, 216, 39)
const ITEM_DOCK := Rect2(340, 96, 270, 152)
const DEV := Rect2(336, 8, 284, 44)
const BOARD_ORIGIN := Vector2(672, 760)

static func rail_button(i: int) -> Rect2:
	return Rect2(RAIL_BUTTON.position + Vector2(0, 70 * i), RAIL_BUTTON.size)

static func synergy_row(j: int) -> Rect2:
	return Rect2(SYNERGY_ROW.position + Vector2(0, SYNERGY_ROW_PITCH * j), SYNERGY_ROW.size)

static func player_cell(i: int) -> Rect2:
	return Rect2(Vector2(PLAYER_X, PLAYER_Y[i]), PLAYER_SIZE)

static func hp_pill(i: int) -> Rect2:
	return Rect2(1844, PLAYER_Y[i] + 85, 62, 30)

static func card(i: int) -> Rect2:
	return Rect2(CARD.position + Vector2(CARD_PITCH * i, 0), CARD.size)

static func relative(rect: Rect2, parent: Rect2) -> Rect2:
	return Rect2(rect.position - parent.position, rect.size)

const ORB := Rect2(1563, 756, 173, 64)
const ATLAS := Rect2(1392, 150, 424, 590)
const ATLAS_HEADER := Rect2(0, 0, 424, 40)
const ATLAS_TITLE := Rect2(12, 0, 120, 40)
const ATLAS_COUNT := Rect2(250, 0, 60, 40)
const ATLAS_COUNT_ICON := Rect2(314, 6, 28, 28)
const ATLAS_CLOSE := Rect2(388, 7, 26, 26)
const ATLAS_MAP := Rect2(8, 48, 408, 408)
const ATLAS_DETAIL := Rect2(8, 464, 408, 118)
