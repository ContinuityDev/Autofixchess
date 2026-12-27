extends RefCounted
class_name BotEditorLayout
const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const MENU_BUTTON: Rect2 = Rect2(1500, 824, 300, 56)
const MENU_TOGGLE: Rect2 = Rect2(1500, 976, 300, 56)
const CARD: Rect2 = Rect2(40, 30, 1840, 1020)
const TITLE: Rect2 = Rect2(28, 14, 1400, 52)
const SUBTITLE: Rect2 = Rect2(28, 68, 1400, 30)
const CLOSE: Rect2 = Rect2(1640, 24, 172, 56)

const TRANSFER: Rect2 = Rect2(420, 160, 1000, 680)

static func rects() -> Dictionary:
	var out: Dictionary = {
		"AvatarPrev": Rect2(28, 116, 44, 56),
		"Avatar": Rect2(78, 116, 56, 56),
		"AvatarNext": Rect2(140, 116, 44, 56),
		"NameLabel": Rect2(198, 116, 60, 56),
		"Name": Rect2(260, 120, 300, 48),
		"AuthorLabel": Rect2(572, 116, 72, 56),
		"Author": Rect2(646, 120, 250, 48),
		"EloMinus": Rect2(910, 120, 44, 48),
		"Elo": Rect2(960, 120, 120, 48),
		"EloPlus": Rect2(1086, 120, 44, 48),
		"IncludeCustom": Rect2(1150, 120, 320, 48),
		"SelectionMode": Rect2(1482, 120, 330, 48),
		"Left": Rect2(28, 190, 400, 756),
		"Center": Rect2(448, 190, 950, 756),
		"Right": Rect2(1418, 190, 394, 756),
		"Status": Rect2(28, 958, 1784, 44),
		"Title": Rect2(28, 14, 1400, 52),
		"Subtitle": Rect2(28, 68, 1400, 30),
		"Close": Rect2(1640, 24, 172, 56),
	}
	return out

static func left() -> Dictionary:
	var out: Dictionary = {
		"SavedTab": Rect2(16, 16, 178, 46),
		"BuiltinTab": Rect2(206, 16, 178, 46),
		"LibraryPrev": Rect2(16, 510, 110, 42),
		"LibraryPage": Rect2(134, 510, 132, 42),
		"LibraryNext": Rect2(274, 510, 110, 42),
		"Load": Rect2(16, 562, 178, 44),
		"Enable": Rect2(206, 562, 178, 44),
		"New": Rect2(16, 616, 116, 44),
		"Save": Rect2(142, 616, 116, 44),
		"Overwrite": Rect2(268, 616, 116, 44),
		"SaveCopy": Rect2(16, 670, 178, 36),
		"Delete": Rect2(206, 670, 178, 36),
		"Export": Rect2(16, 714, 178, 32),
		"Import": Rect2(206, 714, 178, 32),
	}
	for i in range(8):
		out["Library%d" % i] = Rect2(16, 74 + i * 54, 368, 48)
	return out

static func center() -> Dictionary:
	var out: Dictionary = {
		"StepPrev": Rect2(18, 16, 90, 46),
		"StepLabel": Rect2(116, 16, 250, 46),
		"StepNext": Rect2(374, 16, 90, 46),
		"RoundsMinus": Rect2(484, 16, 56, 46),
		"RoundsLabel": Rect2(548, 16, 310, 46),
		"RoundsPlus": Rect2(866, 16, 66, 46),
		"AddStep": Rect2(18, 72, 174, 44),
		"DuplicateStep": Rect2(202, 72, 174, 44),
		"DeleteStep": Rect2(386, 72, 174, 44),
		"StepUp": Rect2(570, 72, 174, 44),
		"StepDown": Rect2(754, 72, 178, 44),
		"BoardHint": Rect2(18, 126, 650, 34),
		"Move": Rect2(678, 126, 254, 34),
		"TeamCount": Rect2(18, 574, 914, 36),
		"SynergyTitle": Rect2(18, 614, 914, 32),
	}
	for y in range(4):
		for x in range(8):
			out["Cell%d_%d" % [x,y]] = cell(x,y)
	for i in range(6):
		out["Synergy%d" % i] = Rect2(18 + (i % 3) * 308, 652 + floori(float(i) / 3.0) * 46, 298, 40)
	return out

static func right() -> Dictionary:
	var out: Dictionary = {
		"PokemonTab": Rect2(16, 16, 176, 44),
		"ItemsTab": Rect2(202, 16, 176, 44),
		"Search": Rect2(16, 70, 362, 44),
		"Filter": Rect2(16, 122, 362, 40),
		"PickerPrev": Rect2(16, 416, 100, 40),
		"PickerPage": Rect2(124, 416, 146, 40),
		"PickerNext": Rect2(278, 416, 100, 40),
		"Selected": Rect2(16, 468, 362, 38),
		"Star1": Rect2(16, 514, 116, 42),
		"Star2": Rect2(139, 514, 116, 42),
		"Star3": Rect2(262, 514, 116, 42),
		"Item0": Rect2(16, 566, 362, 36),
		"Item1": Rect2(16, 606, 362, 36),
		"Item2": Rect2(16, 646, 362, 36),
		"Remove": Rect2(16, 694, 176, 46),
		"SetAvatar": Rect2(202, 694, 176, 46),
	}
	for i in range(8):
		out["Pick%d" % i] = Rect2(16 + (i % 2) * 186, 172 + floori(float(i) / 2.0) * 60, 176, 54)
	return out

static func transfer() -> Dictionary:
	var out: Dictionary = {
		"TransferTitle": Rect2(28, 20, 944, 52),
		"TransferText": Rect2(28, 88, 944, 500),
		"TransferCopy": Rect2(28, 608, 220, 50),
		"TransferApply": Rect2(260, 608, 220, 50),
		"TransferClose": Rect2(752, 608, 220, 50),
	}
	return out

static func cell(x: int, y: int) -> Rect2:
	return Rect2(18 + x * 115, 166 + (3 - y) * 100, 109, 94)

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport / OVERLAY.size
	return Rect2(rect.position * factor, rect.size * factor)

static func _check(rectangles: Array, bounds: Rect2, viewport: Vector2) -> int:
	var count: int = 0
	for i in range(rectangles.size()):
		var a: Rect2 = scaled(rectangles[i],viewport)
		if not scaled(bounds,viewport).grow(0.001).encloses(a):
			count += 1
		for j in range(i+1,rectangles.size()):
			if a.intersects(scaled(rectangles[j],viewport)):
				count += 1
	return count

static func overlap_count(viewport: Vector2 = Vector2(1920,1080)) -> int:
	var r: Dictionary = rects()
	var result: int = _check(r.values(), Rect2(Vector2.ZERO,CARD.size),viewport)
	result += _check(left().values(),Rect2(Vector2.ZERO,r.Left.size),viewport)
	result += _check(center().values(),Rect2(Vector2.ZERO,r.Center.size),viewport)
	result += _check(right().values(),Rect2(Vector2.ZERO,r.Right.size),viewport)
	result += _check(transfer().values(),Rect2(Vector2.ZERO,TRANSFER.size),viewport)
	result += _check([CARD],OVERLAY,viewport)
	result += _check([TRANSFER],OVERLAY,viewport)
	result += _check([MENU_BUTTON,MENU_TOGGLE,OfflineMenuLayout.CARD,LocalSaveLayout.MENU_SAVE_BUTTON,StageAudioData.MENU_CARD],OVERLAY,viewport)
	return result
