extends RefCounted
class_name LocalSaveLayout

const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const SAVE_BUTTON: Rect2 = Rect2(1376, 16, 94, 56)
const MENU_SAVE_BUTTON: Rect2 = Rect2(1500, 900, 300, 56)
const CARD: Rect2 = Rect2(180, 70, 1560, 940)
const TITLE: Rect2 = Rect2(36, 18, 1488, 52)
const SUBTITLE: Rect2 = Rect2(36, 74, 1488, 30)
const AUTOSAVE_CARD: Rect2 = Rect2(36, 124, 1488, 164)
const SLOT_TITLE: Rect2 = Rect2(22, 14, 440, 38)
const SLOT_INFO: Rect2 = Rect2(22, 58, 440, 34)
const SLOT_DETAIL: Rect2 = Rect2(22, 98, 440, 34)
const SAVE: Rect2 = Rect2(1100, 58, 112, 52)
const LOAD: Rect2 = Rect2(1222, 58, 112, 52)
const DELETE: Rect2 = Rect2(1344, 58, 122, 52)
const STATUS: Rect2 = Rect2(36, 824, 1488, 32)
const CLOSE: Rect2 = Rect2(630, 868, 300, 52)
const PORTRAIT_COUNT: int = 9

static func slot_rect(slot: int) -> Rect2:
	if slot == 0:
		return AUTOSAVE_CARD
	return Rect2(36, 304 + (slot - 1) * 172, 1488, 164)

static func portrait_rect(index: int) -> Rect2:
	return Rect2(478 + index * 68, 24, 62, 76)

static func portrait_label_rect(index: int) -> Rect2:
	return Rect2(478 + index * 68, 104, 62, 34)

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport / OVERLAY.size
	return Rect2(rect.position * factor, rect.size * factor)

static func overlap_count(viewport: Vector2 = Vector2(1920, 1080)) -> int:
	var count: int = 0
	var top: Array = [TITLE, SUBTITLE, STATUS, CLOSE]
	for i in range(4):
		top.append(slot_rect(i))
		var inner: Array = [SLOT_TITLE, SLOT_INFO, SLOT_DETAIL, SAVE, LOAD, DELETE]
		for j in range(PORTRAIT_COUNT):
			inner.append(portrait_rect(j))
			inner.append(portrait_label_rect(j))
		count += _check(inner, Rect2(Vector2.ZERO, slot_rect(i).size), viewport)
	count += _check(top, Rect2(Vector2.ZERO, CARD.size), viewport)
	if not OVERLAY.encloses(CARD):
		count += 1
	var save: Rect2 = scaled(SAVE_BUTTON, viewport)
	for other in [OfflineMenuLayout.MENU_BUTTON, PauseMenuLayout.PAUSE_BUTTON, AfterGameLayout.REOPEN_BUTTON, DpsMeterLayout.TOGGLE]:
		if save.intersects(scaled(other, viewport)):
			count += 1
	return count

static func _check(rects: Array, bounds: Rect2, viewport: Vector2) -> int:
	var count: int = 0
	for i in range(rects.size()):
		var a: Rect2 = scaled(rects[i], viewport)
		if not scaled(bounds, viewport).encloses(a):
			count += 1
		for j in range(i + 1, rects.size()):
			if a.intersects(scaled(rects[j], viewport)):
				count += 1
	return count
