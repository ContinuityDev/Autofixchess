extends RefCounted
class_name CarouselLayout

const PANEL = Rect2(648,140,720,600)
const TITLE = Rect2(16,8,500,40)
const COUNTDOWN_LABEL = Rect2(530,8,174,40)
const COUNTDOWN_BAR = Rect2(16,50,688,14)
const STATUS = Rect2(16,68,688,28)
const RING_CENTER = Vector2(360,321)
const RING_RADIUS = Vector2(290,170)
const ITEM_SIZE = Vector2(90,90)
const ROTATION_SPEED = 0.4
const INFO = Rect2(190,261,340,120)
const INFO_NAME = Rect2(8,6,324,34)
const INFO_STATS = Rect2(8,44,324,44)
const INFO_RECIPE = Rect2(8,90,324,26)
const FEED_FIRST = Vector2(16,542)
const FEED_CELL = Vector2(84,50)
const FEED_PITCH = 86.0
const FEED_SLOTS = 8
const FEED_PORTRAIT = Rect2(4,9,32,32)
const FEED_ICON = Rect2(42,5,40,40)
const MAX_ITEMS = 10
const RESULT_SECONDS = 3.0

static func item_center(index: int, count: int, elapsed: float) -> Vector2:
	if count <= 0:
		return RING_CENTER
	var a: float = ROTATION_SPEED * elapsed + TAU * index / count
	return RING_CENTER + Vector2(cos(a)*RING_RADIUS.x,sin(a)*RING_RADIUS.y)

static func item_rect(index: int, count: int, elapsed: float) -> Rect2:
	return Rect2(item_center(index,count,elapsed)-ITEM_SIZE/2,ITEM_SIZE)

static func feed_cell(k: int) -> Rect2:
	return Rect2(FEED_FIRST+Vector2(FEED_PITCH*k,0),FEED_CELL)

static func to_global(rect: Rect2) -> Rect2:
	return Rect2(rect.position+PANEL.position,rect.size)
