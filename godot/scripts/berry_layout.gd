extends RefCounted
class_name BerryLayout

const PANEL = Rect2(340, 532, 270, 288)
const TITLE = Rect2(12, 6, 246, 26)
const TREE_X = 12.0
const TREE_Y = 38.0
const TREE_PITCH = 86.0
const TREE_SIZE = Vector2(78, 140)
const SPRITE_SCALE = 2.0
const PIP_RADIUS = 5.0
const POUCH_LABEL = Rect2(12, 184, 246, 18)
const POUCH_X = 12.0
const POUCH_Y = 206.0
const POUCH_PITCH = 42.0
const POUCH_SIZE = 36.0
const POUCH_ICON_INSET = 3.0
const HINT = Rect2(12, 248, 246, 32)
const BADGE_OFFSET = Vector2(2, 2)
const BADGE_SIZE = 20.0
const BADGE_ICON = 16.0
const BADGE_FILL = Color(0.09, 0.125, 0.169, 0.8)
const LOCKED_ALPHA = 0.35
const TITLE_TEXT = "Berry Trees"
const STATUS_LOCKED = "LOCKED"
const STATUS_PICKED = "PICKED"
const STATUS_GROWING = "GROWING"
const STATUS_RIPE = "RIPE"
const HINT_IDLE = "Pick ripe trees. Click a berry, then a unit."
const HINT_SELECTED = "Give %s: click a unit."

static func tree_rect(i: int) -> Rect2:
	return Rect2(Vector2(TREE_X + TREE_PITCH * i, TREE_Y), TREE_SIZE)

static func tree_sprite_rect(i: int, tex_size: Vector2) -> Rect2:
	var slot: Rect2 = tree_rect(i)
	var dimensions: Vector2 = tex_size * SPRITE_SCALE
	return Rect2(Vector2(slot.position.x + TREE_SIZE.x / 2.0 - dimensions.x / 2.0, slot.position.y + 76.0 - dimensions.y), dimensions)

static func pip_center(i: int, k: int) -> Vector2:
	return tree_rect(i).position + Vector2(23 + 16 * k, 85)

static func status_rect(i: int) -> Rect2:
	return Rect2(tree_rect(i).position + Vector2(0, 94), Vector2(TREE_SIZE.x, 20))

static func preview_rect(i: int) -> Rect2:
	return Rect2(tree_rect(i).position + Vector2(27, 114), Vector2(24, 24))

static func pouch_rect(j: int) -> Rect2:
	return Rect2(POUCH_X + POUCH_PITCH * j, POUCH_Y, POUCH_SIZE, POUCH_SIZE)

static func badge_rect(unit_pos: Vector2) -> Rect2:
	return Rect2(unit_pos + BADGE_OFFSET, Vector2(BADGE_SIZE, BADGE_SIZE))

static func to_global(local: Rect2) -> Rect2:
	return Rect2(local.position + PANEL.position, local.size)
