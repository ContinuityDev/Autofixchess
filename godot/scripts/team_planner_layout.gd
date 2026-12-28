extends RefCounted
class_name TeamPlannerLayout
const OVERLAY: Rect2 = Rect2(0, 0, 1920, 1080)
const CARD: Rect2 = Rect2(40, 30, 1840, 1020)
const MENU_BUTTON: Rect2 = Rect2(1500, 748, 300, 56)
const GAME_BUTTON: Rect2 = Rect2(0, 440, 80, 70)
const TRANSFER: Rect2 = Rect2(420, 160, 1000, 680)

static func rects() -> Dictionary:
	return {
		"Title": Rect2(28, 14, 1400, 52),
		"Subtitle": Rect2(28, 68, 1400, 30),
		"Close": Rect2(1640, 24, 172, 56),
		"TabPlanner": Rect2(28, 112, 400, 50),
		"TabWheel": Rect2(440, 112, 400, 50),
		"TabTiers": Rect2(852, 112, 400, 50),
		"HeaderHint": Rect2(1264, 112, 548, 50),
		"PlannerView": Rect2(28, 176, 1784, 770),
		"WheelView": Rect2(28, 176, 1784, 770),
		"TierView": Rect2(28, 176, 1784, 770),
		"Status": Rect2(28, 958, 1784, 44),
	}

static func planner() -> Dictionary:
	return {
		"LibraryPanel": Rect2(0, 0, 330, 770),
		"BoardPanel": Rect2(346, 0, 1000, 770),
		"PickerPanel": Rect2(1362, 0, 422, 770),
	}

static func library() -> Dictionary:
	return {
		"NameLabel": Rect2(16, 12, 298, 30),
		"Name": Rect2(16, 46, 298, 46),
		"Highlight": Rect2(16, 102, 298, 44),
		"LibraryTitle": Rect2(16, 158, 298, 30),
		"Library0": Rect2(16, 194, 298, 38),
		"Library1": Rect2(16, 238, 298, 38),
		"Library2": Rect2(16, 282, 298, 38),
		"Library3": Rect2(16, 326, 298, 38),
		"Library4": Rect2(16, 370, 298, 38),
		"Library5": Rect2(16, 414, 298, 38),
		"Library6": Rect2(16, 458, 298, 38),
		"LibraryPrev": Rect2(16, 506, 88, 38),
		"LibraryPage": Rect2(112, 506, 106, 38),
		"LibraryNext": Rect2(226, 506, 88, 38),
		"New": Rect2(16, 554, 144, 44),
		"Save": Rect2(170, 554, 144, 44),
		"Load": Rect2(16, 606, 144, 44),
		"Overwrite": Rect2(170, 606, 144, 44),
		"SaveCopy": Rect2(16, 658, 144, 44),
		"Delete": Rect2(170, 658, 144, 44),
		"Export": Rect2(16, 710, 144, 44),
		"Import": Rect2(170, 710, 144, 44),
	}

static func board() -> Dictionary:
	return {
		"BoardHint": Rect2(16, 12, 708, 38),
		"Move": Rect2(736, 12, 248, 38),
		"Cell0_0": Rect2(16, 378, 114, 100),
		"Cell1_0": Rect2(137, 378, 114, 100),
		"Cell2_0": Rect2(258, 378, 114, 100),
		"Cell3_0": Rect2(379, 378, 114, 100),
		"Cell4_0": Rect2(500, 378, 114, 100),
		"Cell5_0": Rect2(621, 378, 114, 100),
		"Cell6_0": Rect2(742, 378, 114, 100),
		"Cell7_0": Rect2(863, 378, 114, 100),
		"Cell0_1": Rect2(16, 272, 114, 100),
		"Cell1_1": Rect2(137, 272, 114, 100),
		"Cell2_1": Rect2(258, 272, 114, 100),
		"Cell3_1": Rect2(379, 272, 114, 100),
		"Cell4_1": Rect2(500, 272, 114, 100),
		"Cell5_1": Rect2(621, 272, 114, 100),
		"Cell6_1": Rect2(742, 272, 114, 100),
		"Cell7_1": Rect2(863, 272, 114, 100),
		"Cell0_2": Rect2(16, 166, 114, 100),
		"Cell1_2": Rect2(137, 166, 114, 100),
		"Cell2_2": Rect2(258, 166, 114, 100),
		"Cell3_2": Rect2(379, 166, 114, 100),
		"Cell4_2": Rect2(500, 166, 114, 100),
		"Cell5_2": Rect2(621, 166, 114, 100),
		"Cell6_2": Rect2(742, 166, 114, 100),
		"Cell7_2": Rect2(863, 166, 114, 100),
		"Cell0_3": Rect2(16, 60, 114, 100),
		"Cell1_3": Rect2(137, 60, 114, 100),
		"Cell2_3": Rect2(258, 60, 114, 100),
		"Cell3_3": Rect2(379, 60, 114, 100),
		"Cell4_3": Rect2(500, 60, 114, 100),
		"Cell5_3": Rect2(621, 60, 114, 100),
		"Cell6_3": Rect2(742, 60, 114, 100),
		"Cell7_3": Rect2(863, 60, 114, 100),
		"TeamCount": Rect2(16, 488, 708, 36),
		"CopyTeam": Rect2(736, 488, 248, 36),
		"SynergyTitle": Rect2(16, 532, 560, 36),
		"SynergyPrev": Rect2(588, 532, 100, 36),
		"SynergyPage": Rect2(696, 532, 100, 36),
		"SynergyNext": Rect2(804, 532, 180, 36),
		"Synergy0": Rect2(16, 576, 480, 41),
		"Synergy1": Rect2(504, 576, 480, 41),
		"Synergy2": Rect2(16, 623, 480, 41),
		"Synergy3": Rect2(504, 623, 480, 41),
		"Synergy4": Rect2(16, 670, 480, 41),
		"Synergy5": Rect2(504, 670, 480, 41),
		"Synergy6": Rect2(16, 717, 480, 41),
		"Synergy7": Rect2(504, 717, 480, 41),
	}

static func picker() -> Dictionary:
	return {
		"PokemonTab": Rect2(16, 14, 190, 44),
		"ItemsTab": Rect2(216, 14, 190, 44),
		"Search": Rect2(16, 68, 390, 44),
		"Filter": Rect2(16, 120, 390, 42),
		"Pick0": Rect2(16, 172, 191, 54),
		"Pick1": Rect2(215, 172, 191, 54),
		"Pick2": Rect2(16, 232, 191, 54),
		"Pick3": Rect2(215, 232, 191, 54),
		"Pick4": Rect2(16, 292, 191, 54),
		"Pick5": Rect2(215, 292, 191, 54),
		"Pick6": Rect2(16, 352, 191, 54),
		"Pick7": Rect2(215, 352, 191, 54),
		"PickerPrev": Rect2(16, 414, 100, 40),
		"PickerPage": Rect2(124, 414, 174, 40),
		"PickerNext": Rect2(306, 414, 100, 40),
		"Selected": Rect2(16, 466, 390, 38),
		"Star1": Rect2(16, 512, 124, 44),
		"Star2": Rect2(149, 512, 124, 44),
		"Star3": Rect2(282, 512, 124, 44),
		"Item0": Rect2(16, 566, 390, 40),
		"Item1": Rect2(16, 612, 390, 40),
		"Item2": Rect2(16, 658, 390, 40),
		"Remove": Rect2(16, 710, 190, 44),
		"InspectSelected": Rect2(216, 710, 190, 44),
	}

static func wheel() -> Dictionary:
	return {
		"WheelPanel": Rect2(0, 0, 1000, 770),
		"DetailPanel": Rect2(1016, 0, 768, 770),
	}

static func wheel_panel() -> Dictionary:
	return {
		"Wheel0": Rect2(448, 10, 104, 76),
		"Wheel1": Rect2(582, 26, 104, 76),
		"Wheel2": Rect2(709, 76, 104, 76),
		"Wheel3": Rect2(813, 161, 104, 76),
		"Wheel4": Rect2(877, 280, 104, 76),
		"Wheel5": Rect2(877, 414, 104, 76),
		"Wheel6": Rect2(813, 533, 104, 76),
		"Wheel7": Rect2(709, 618, 104, 76),
		"Wheel8": Rect2(582, 668, 104, 76),
		"Wheel9": Rect2(448, 684, 104, 76),
		"Wheel10": Rect2(314, 668, 104, 76),
		"Wheel11": Rect2(187, 618, 104, 76),
		"Wheel12": Rect2(83, 533, 104, 76),
		"Wheel13": Rect2(19, 414, 104, 76),
		"Wheel14": Rect2(19, 280, 104, 76),
		"Wheel15": Rect2(83, 161, 104, 76),
		"Wheel16": Rect2(187, 76, 104, 76),
		"Wheel17": Rect2(314, 26, 104, 76),
		"Wheel18": Rect2(505, 115, 104, 76),
		"Wheel19": Rect2(613, 156, 104, 76),
		"Wheel20": Rect2(694, 237, 104, 76),
		"Wheel21": Rect2(726, 347, 104, 76),
		"Wheel22": Rect2(694, 457, 104, 76),
		"Wheel23": Rect2(613, 538, 104, 76),
		"Wheel24": Rect2(505, 579, 104, 76),
		"Wheel25": Rect2(391, 579, 104, 76),
		"Wheel26": Rect2(283, 538, 104, 76),
		"Wheel27": Rect2(202, 457, 104, 76),
		"Wheel28": Rect2(170, 347, 104, 76),
		"Wheel29": Rect2(202, 237, 104, 76),
		"Wheel30": Rect2(283, 156, 104, 76),
		"Wheel31": Rect2(391, 115, 104, 76),
		"WheelIcon": Rect2(468, 255, 64, 64),
		"WheelCenter": Rect2(350, 323, 300, 42),
		"WheelInfo": Rect2(350, 369, 300, 32),
		"Spin": Rect2(370, 411, 260, 46),
		"WheelPrev": Rect2(350, 467, 145, 44),
		"WheelNext": Rect2(505, 467, 145, 44),
	}

static func detail() -> Dictionary:
	return {
		"DetailIcon": Rect2(18, 16, 64, 64),
		"DetailTitle": Rect2(94, 16, 656, 64),
		"DetailDescription": Rect2(18, 90, 732, 62),
		"Break0": Rect2(18, 162, 732, 56),
		"Break1": Rect2(18, 224, 732, 56),
		"Break2": Rect2(18, 286, 732, 56),
		"Break3": Rect2(18, 348, 732, 56),
		"MembersTitle": Rect2(18, 416, 400, 38),
		"MembersPrev": Rect2(430, 416, 90, 38),
		"MembersPage": Rect2(528, 416, 124, 38),
		"MembersNext": Rect2(660, 416, 90, 38),
		"Member0": Rect2(18, 462, 117, 112),
		"Member1": Rect2(141, 462, 117, 112),
		"Member2": Rect2(264, 462, 117, 112),
		"Member3": Rect2(387, 462, 117, 112),
		"Member4": Rect2(510, 462, 117, 112),
		"Member5": Rect2(633, 462, 117, 112),
		"InspectPortrait": Rect2(18, 590, 100, 100),
		"InspectName": Rect2(132, 588, 618, 36),
		"InspectTypes": Rect2(132, 628, 618, 32),
		"InspectStats": Rect2(132, 664, 618, 32),
		"AddInspected": Rect2(18, 708, 360, 46),
		"RankInspected": Rect2(390, 708, 360, 46),
	}

static func tiers() -> Dictionary:
	return {
		"TierSynergyFilter": Rect2(18, 16, 400, 46),
		"TierPoolFilter": Rect2(430, 16, 300, 46),
		"TierCount": Rect2(742, 16, 400, 46),
		"TierPrev": Rect2(1154, 16, 150, 46),
		"TierPage": Rect2(1316, 16, 150, 46),
		"TierNext": Rect2(1478, 16, 288, 46),
		"TierRowS": Rect2(18, 76, 1748, 104),
		"TierRowA": Rect2(18, 188, 1748, 104),
		"TierRowB": Rect2(18, 300, 1748, 104),
		"TierRowC": Rect2(18, 412, 1748, 104),
		"TierRowD": Rect2(18, 524, 1748, 104),
		"TierSelected": Rect2(18, 642, 360, 46),
		"AssignS": Rect2(390, 642, 90, 46),
		"AssignA": Rect2(490, 642, 90, 46),
		"AssignB": Rect2(590, 642, 90, 46),
		"AssignC": Rect2(690, 642, 90, 46),
		"AssignD": Rect2(790, 642, 90, 46),
		"TierUp": Rect2(900, 642, 180, 46),
		"TierDown": Rect2(1090, 642, 180, 46),
		"TierAdd": Rect2(1280, 642, 486, 46),
		"TierSave": Rect2(18, 704, 280, 48),
		"TierLoad": Rect2(310, 704, 280, 48),
		"TierReset": Rect2(602, 704, 280, 48),
		"TierExport": Rect2(894, 704, 280, 48),
		"TierImport": Rect2(1186, 704, 280, 48),
		"TierInspect": Rect2(1478, 704, 288, 48),
	}

static func tier_row() -> Dictionary:
	return {
		"TierLabel": Rect2(8, 8, 88, 88),
		"Slot0": Rect2(108, 8, 155, 88),
		"Slot1": Rect2(271, 8, 155, 88),
		"Slot2": Rect2(434, 8, 155, 88),
		"Slot3": Rect2(597, 8, 155, 88),
		"Slot4": Rect2(760, 8, 155, 88),
		"Slot5": Rect2(923, 8, 155, 88),
		"Slot6": Rect2(1086, 8, 155, 88),
		"Slot7": Rect2(1249, 8, 155, 88),
		"Slot8": Rect2(1412, 8, 155, 88),
		"Slot9": Rect2(1575, 8, 155, 88),
	}

static func transfer() -> Dictionary:
	return {
		"TransferTitle": Rect2(28, 20, 944, 52),
		"TransferText": Rect2(28, 88, 944, 456),
		"TransferStatus": Rect2(28, 552, 944, 44),
		"TransferCopy": Rect2(28, 608, 220, 50),
		"TransferFile": Rect2(260, 608, 240, 50),
		"TransferApply": Rect2(512, 608, 220, 50),
		"TransferClose": Rect2(752, 608, 220, 50),
	}

static func scaled(rect: Rect2, viewport: Vector2) -> Rect2:
	var factor: Vector2 = viewport / OVERLAY.size
	return Rect2(rect.position * factor, rect.size * factor)

static func menu_obstacles() -> Array:
	return [OfflineMenuLayout.CARD, BotEditorLayout.MENU_BUTTON, BotEditorLayout.MENU_TOGGLE, LocalSaveLayout.MENU_SAVE_BUTTON, StageAudioData.MENU_CARD]

static func game_obstacles() -> Array:
	var out: Array = [HudLayout.LOGO,HudLayout.EXIT,HudLayout.SYNERGIES,HudLayout.STAGE,HudLayout.TIMER,HudLayout.SHOP,HudLayout.LIFE,HudLayout.GOLD,HudLayout.TEAM,HudLayout.ITEM_DOCK,HudLayout.DEV,HudLayout.ORB,Rect2(624,136,768,576),Rect2(624,760,768,96),OfflineMenuLayout.MENU_BUTTON,PauseMenuLayout.PAUSE_BUTTON,LocalSaveLayout.SAVE_BUTTON,AfterGameLayout.REOPEN_BUTTON,DpsMeterLayout.TOGGLE]
	for i in range(5):
		out.append(HudLayout.rail_button(i))
	for i in range(8):
		out.append(HudLayout.player_cell(i))
	return out

static func _check(rectangles: Array, bounds: Rect2, viewport: Vector2) -> int:
	var errors: int = 0
	for i in range(rectangles.size()):
		var rect: Rect2 = scaled(rectangles[i],viewport)
		if not scaled(bounds,viewport).grow(0.001).encloses(rect):
			errors += 1
		for j in range(i+1,rectangles.size()):
			if rect.intersects(scaled(rectangles[j],viewport)):
				errors += 1
	return errors

static func overlap_count(viewport: Vector2 = Vector2(1920,1080)) -> int:
	var r: Dictionary = rects()
	r.erase("WheelView")
	r.erase("TierView")
	var result: int = _check(r.values(),Rect2(Vector2.ZERO,CARD.size),viewport)
	for group in [planner(),wheel(),tiers()]:
		result += _check(group.values(),Rect2(0,0,1784,770),viewport)
	for pair in [[library(),planner().LibraryPanel],[board(),planner().BoardPanel],[picker(),planner().PickerPanel],[wheel_panel(),wheel().WheelPanel],[detail(),wheel().DetailPanel],[tier_row(),tiers().TierRowS],[transfer(),TRANSFER]]:
		var parent: Rect2 = pair[1]
		result += _check(pair[0].values(),Rect2(Vector2.ZERO,parent.size),viewport)
	result += _check([CARD],OVERLAY,viewport) + _check([TRANSFER],OVERLAY,viewport)
	for pair in [[MENU_BUTTON,menu_obstacles()],[GAME_BUTTON,game_obstacles()]]:
		for obstacle in pair[1]:
			if scaled(pair[0],viewport).intersects(scaled(obstacle,viewport)):
				result += 1
	return result
