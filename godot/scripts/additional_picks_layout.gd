extends RefCounted
class_name AdditionalPicksLayout

const PANEL = Rect2(648,140,720,280)
const TITLE = Rect2(16,6,688,34)
const SUBTITLE = Rect2(16,40,688,26)
const CARD_COUNT = 3
const CARD_SIZE = Vector2(216,200)
const CARD_FIRST = Vector2(24,72)
const CARD_PITCH = 232.0
const CARD_PORTRAIT = Rect2(6,6,96,96)
const CARD_NAME = Rect2(108,6,102,30)
const CARD_COIN = Rect2(108,40,24,24)
const CARD_COST = Rect2(136,38,74,28)
const CARD_TYPE_FIRST = Vector2(108,70)
const CARD_TYPE_PITCH = 34.0
const CARD_TYPE_SIZE = Vector2(30,30)
const CARD_TIER = Rect2(6,106,204,20)
const CARD_STATS = Rect2(6,128,204,22)
const CARD_ABILITY = Rect2(6,150,204,22)
const CARD_ITEM_ICON = Rect2(6,174,24,24)
const CARD_ITEM_NAME = Rect2(34,174,176,24)
const TOAST = Rect2(648,140,720,96)
const TOAST_PORTRAIT = Rect2(10,10,76,76)
const TOAST_TITLE = Rect2(98,8,610,36)
const TOAST_DETAIL = Rect2(98,46,610,40)
const BADGE = Rect2(340,256,270,56)
const BADGE_TITLE = Rect2(8,2,254,18)
const BADGE_CHIP_FIRST = Vector2(8,22)
const BADGE_CHIP_PITCH = 42.0
const BADGE_CHIP_SIZE = Vector2(38,32)
const BADGE_CHIPS = 6
const RESULT_SECONDS = 3.0

static func card(i: int) -> Rect2:
	return Rect2(CARD_FIRST+Vector2(CARD_PITCH*i,0),CARD_SIZE)

static func type_icon(j: int) -> Rect2:
	return Rect2(CARD_TYPE_FIRST+Vector2(CARD_TYPE_PITCH*j,0),CARD_TYPE_SIZE)

static func badge_chip(k: int) -> Rect2:
	return Rect2(BADGE_CHIP_FIRST+Vector2(BADGE_CHIP_PITCH*k,0),BADGE_CHIP_SIZE)

static func to_global(rect: Rect2, origin: Rect2) -> Rect2:
	return Rect2(rect.position+origin.position,rect.size)
