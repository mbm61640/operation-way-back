extends ExplorationRoom

# STAGE 1 (START!): Kid's Messy 1990s Bedroom — San Fernando Valley, LA (2.5D Side-View Cutaway)
# Left: Unmade Rocket Bed & Toy Chest ("toy_chest_gizmos")
# Center-Left: Sunny Valley Window, Star Rug, CRT TV & Interactive 16-Bit SNES ("piggy_quarters" + Star-Finger!)
# Center-Right: Homework Desk with Lava Lamp & Drawer ("desk_duct_tape")
# Right: Open Closet Fort Boxes ("closet_fort_boxes") & Bedroom Door -> HouseInterior ("from_bedroom")

var _snes_gag_index: int = 0
var _tv_flash_timer: float = 0.0

func build_room() -> void:
	room_title = "KID'S 90s BEDROOM • LOS ANGELES"
	stage_bg_key = "bedroom"
	stage_width = 1440.0
	stage_bg_height = 700.0
	actor_scale = 1.0
	floor_min_x = 125.0
	floor_max_x = 1320.0
	floor_min_y = 528.0
	floor_max_y = 715.0
	floor_surface = "wood"
	room_light_tint = Color(1.0, 0.96, 0.90)

	spawn_points = {
		"default": Vector2(560.0, 615.0),
		"from_hallway": Vector2(1230.0, 585.0)
	}

	# Keep player walking cleanly in front of the left bed & orange toy chest footprint
	add_wall(Rect2(0.0, 495.0, 320.0, 95.0))

	# Named 90s Bedroom Stashes aligned to painted bedroom.jpg landmarks!
	add_loot_spot("bed_toy_chest", Vector2(175.0, 616.0), "SEARCH TOY CHEST", "toy_chest_gizmos", "hotspot", "chest")
	add_loot_spot("bed_desk", Vector2(1005.0, 534.0), "GRAB DESK DUCT TAPE", "desk_duct_tape", "hotspot", "desk")
	add_loot_spot("bed_closet_boxes", Vector2(1148.0, 540.0), "RAID FORT BOXES", "closet_fort_boxes", "hotspot", "boxes")

	# Interactive 16-Bit SNES & CRT Television!
	add_event_spot(
		"bed_snes_tv",
		Vector2(620.0, 534.0),
		"PLAY 16-BIT 'STAR-FINGER'",
		Color("#9b5de5"),
		_on_play_snes,
		true
	)

	# Far-Right Wooden Bedroom Door -> Family Living Room & Kitchen!
	add_door(Vector2(1292.0, 566.0), "TO LIVING ROOM ->", "house_interior", "from_bedroom")

func _process(delta: float) -> void:
	super._process(delta)
	if _tv_flash_timer > 0.0:
		_tv_flash_timer = maxf(0.0, _tv_flash_timer - delta)

func _on_play_snes() -> void:
	_tv_flash_timer = 0.85
	if not GameState.completed_events.has("bedroom_snes_quarters"):
		GameState.completed_events["bedroom_snes_quarters"] = true
		AudioSynth.play_charge_ready()
		AudioSynth.play_pickup()
		GameState.collect_loot_item("piggy_quarters")
		GameState.toast_requested.emit("16-BIT 'STAR-FINGER' VICTORY! FOUND +$4 TAPED BEHIND CARTRIDGE SLOT!", Color("#9b5de5"))
		return

	AudioSynth.play_finger_pew(2)
	var gags: Array[String] = [
		"*BLOWS DUST OUT OF CARTRIDGE* ... 16-BIT MODE-7 HIGHWAY ACTION!",
		"NEW 'STAR-FINGER' HIGH SCORE: 999,400 — INITIALS 'K.N.D'!",
		"SECRET CHEAT CODE UNLOCKED: UP-UP-DOWN-DOWN-TAPE-SODA!",
		"DAD YELLS FROM DRIVEWAY: 'UNPLUG THAT NINTENDO, WE'RE BURNING DAYLIGHT!'"
	]
	var line: String = gags[_snes_gag_index % gags.size()]
	_snes_gag_index += 1
	GameState.toast_requested.emit(line, Color("#4cc9f0"))

func _draw_hand_inked_stage() -> void:
	var wall_y: float = 482.0
	var cam_x: float = hero.position.x if hero != null else 640.0
	var par: float = (cam_x - 760.0) * 0.08

	# 1. Crooked KND Bedroom Wallpaper & Wainscoting Back Wall
	DrawUtil.draw_crooked_quad(self,
		Vector2(26, 72), Vector2(1494, 70),
		Vector2(1498, wall_y), Vector2(22, wall_y),
		Color("#5e90a3"), DrawUtil.INK, 3.6
	)
	for sx in range(70, 1480, 68):
		draw_line(Vector2(float(sx), 74.0), Vector2(float(sx) - 2.0, 365.0), Color(1.0, 1.0, 1.0, 0.07), 3.0)

	# Crooked 2x4 Timber Wainscoting Lower Wall + Baseboard
	DrawUtil.draw_crooked_quad(self,
		Vector2(24, 366), Vector2(1496, 362),
		Vector2(1498, wall_y), Vector2(22, wall_y),
		Color("#8d623b"), DrawUtil.INK, 3.2
	)
	for wx in range(56, 1485, 44):
		draw_line(Vector2(float(wx), 365.0), Vector2(float(wx) + 2.0, wall_y), Color("#593a1e"), 2.0)
	DrawUtil.draw_knd_plank(self, Rect2(24, 358, 1472, 11), 1.4, Color("#a87849"), DrawUtil.INK, 2.6, false)

	# Ceiling & Side Cutaway Beams (authentic KND 2x4 room cutaway frame!)
	DrawUtil.draw_knd_plank(self, Rect2(14, 68, 1492, 18), -0.8, Color("#6b4628"), DrawUtil.INK, 3.0, true)
	DrawUtil.draw_crooked_box(self, Rect2(8, 68, 24, 646), 1.5, Color("#4a301b"), DrawUtil.INK, 3.0)
	DrawUtil.draw_crooked_box(self, Rect2(1488, 68, 24, 646), 1.5, Color("#4a301b"), DrawUtil.INK, 3.0)

	# 2. 2.5D Perspective Hardwood Plank Floor + Round 90s Space-Star Rug!
	DrawUtil.draw_side_wood_floor(self, 24.0, 1496.0, wall_y, 712.0, Color("#bf8a54"), Color("#ab7744"), Color("#633f1f"))

	DrawUtil.draw_ellipse(self, Vector2(655, 576), 215.0, 52.0, Color("#264c7d"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(655, 576), 176.0, 41.0, Color("#3568a6"), Color("#ffd23f"), 2.4)
	var star_pts: PackedVector2Array = PackedVector2Array()
	for i in range(10):
		var a: float = -PI * 0.5 + TAU * float(i) / 10.0
		var r: float = 1.0 if (i % 2 == 0) else 0.42
		star_pts.append(Vector2(655.0 + cos(a) * 68.0 * r, 576.0 + sin(a) * 20.0 * r))
	DrawUtil.draw_poly(self, star_pts, Color("#ffd23f"), DrawUtil.INK, 2.2)

	# 3. Wall Posters & Crooked KND 2x4 Blueprints
	DrawUtil.draw_crooked_quad(self,
		Vector2(118, 128), Vector2(276, 120),
		Vector2(282, 224), Vector2(124, 230),
		Color("#246eb0"), DrawUtil.INK, 2.6
	)
	draw_line(Vector2(142, 178), Vector2(254, 168), Color("#b8ecff"), 2.4)
	DrawUtil.draw_ellipse(self, Vector2(215, 172), 26.0, 16.0, Color(0, 0, 0, 0), Color("#b8ecff"), 2.0)
	DrawUtil.draw_knd_plank(self, Rect2(112, 122, 22, 8), -2.5, Color("#dfd6be"), DrawUtil.INK, 1.5, false)
	DrawUtil.draw_knd_plank(self, Rect2(264, 115, 22, 8), 2.5, Color("#dfd6be"), DrawUtil.INK, 1.5, false)

	# California Coast Skate / Surf Poster
	DrawUtil.draw_crooked_quad(self,
		Vector2(334, 146), Vector2(438, 152),
		Vector2(432, 276), Vector2(328, 270),
		Color("#e63946"), DrawUtil.INK, 2.6
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(354, 242), Vector2(386, 172), Vector2(414, 246)
	]), Color("#ffd23f"), DrawUtil.INK, 2.2)

	# 4. Tilted Double-Hung Bedroom Window + San Fernando Valley Morning Sky & Palms!
	DrawUtil.draw_crooked_quad(self,
		Vector2(548, 134), Vector2(752, 128),
		Vector2(756, 322), Vector2(544, 326),
		Color("#7fd0f5"), DrawUtil.INK, 3.0
	)
	DrawUtil.draw_ellipse(self, Vector2(630 - par, 176), 44.0, 18.0, Color("#fffdf5"))
	DrawUtil.draw_ellipse(self, Vector2(662 - par, 180), 32.0, 15.0, Color("#fffdf5"))
	DrawUtil.draw_ellipse(self, Vector2(585 - par * 1.4, 296), 62.0, 38.0, Color("#5aa846"), DrawUtil.INK, 2.2)
	DrawUtil.draw_ellipse(self, Vector2(710 - par * 1.4, 302), 58.0, 34.0, Color("#499138"), DrawUtil.INK, 2.2)
	DrawUtil.draw_crooked_quad(self,
		Vector2(540, 126), Vector2(760, 120),
		Vector2(764, 330), Vector2(536, 334),
		Color(0, 0, 0, 0), Color("#f5ebd6"), 7.0
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(540, 126), Vector2(760, 120),
		Vector2(764, 330), Vector2(536, 334),
		Color(0, 0, 0, 0), DrawUtil.INK, 3.2
	)
	draw_line(Vector2(650, 126), Vector2(650, 330), Color("#f5ebd6"), 5.0)
	draw_line(Vector2(650, 126), Vector2(650, 330), DrawUtil.INK, 2.4)
	draw_line(Vector2(544, 228), Vector2(758, 224), Color("#f5ebd6"), 5.0)
	draw_line(Vector2(544, 228), Vector2(758, 224), DrawUtil.INK, 2.4)
	DrawUtil.draw_knd_plank(self, Rect2(528, 326, 246, 13), 1.0, Color("#e8dcc2"), DrawUtil.INK, 2.8, false)

	# 5. LEFT: Unmade 90s Kid's Bed
	DrawUtil.draw_knd_plank(self, Rect2(84, 322, 22, 164), 1.2, Color("#784a25"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_knd_plank(self, Rect2(326, 366, 20, 120), -1.0, Color("#784a25"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_crooked_quad(self,
		Vector2(102, 396), Vector2(330, 398),
		Vector2(332, 456), Vector2(100, 456),
		Color("#fffdf5"), DrawUtil.INK, 2.6
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(106, 398), Vector2(168, 376), Vector2(176, 404), Vector2(106, 412)
	]), Color("#f5eedc"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(150, 395), Vector2(332, 396), Vector2(334, 468),
		Vector2(236, 476), Vector2(146, 456)
	]), Color("#d93843"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(198, 396), Vector2(276, 396), Vector2(272, 471), Vector2(192, 464)
	]), Color("#2f66a8"), DrawUtil.INK, 2.3)
	DrawUtil.draw_knd_plank(self, Rect2(98, 452, 234, 22), 0.8, Color("#8f5a2f"), DrawUtil.INK, 2.6, true)

	# 6. Toy Chest Artwork
	DrawUtil.draw_crooked_quad(self,
		Vector2(368, 414), Vector2(468, 412),
		Vector2(472, 484), Vector2(366, 484),
		Color("#c98842"), DrawUtil.INK, 2.8
	)
	draw_line(Vector2(436, 412), Vector2(452, 386), Color("#4cc9f0"), 3.2)
	draw_circle(Vector2(452, 386), 4.2, Color("#ff595e"))
	DrawUtil.draw_knd_plank(self, Rect2(362, 398, 112, 16), -2.5, Color("#a36729"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_crooked_box(self, Rect2(408, 424, 20, 18), 1.0, Color("#ffd23f"), DrawUtil.INK, 2.2)

	# 7. CENTER-LEFT: Chunky 90s CRT TV & 16-Bit SNES Console on Milk-Crate Stand
	DrawUtil.draw_crooked_box(self, Rect2(588, 428, 128, 56), 1.8, Color("#9e6b3b"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(604, 446, 56, 20), 1.0, Color("#b8c0c8"), DrawUtil.INK, 2.3)
	DrawUtil.draw_crooked_box(self, Rect2(616, 442, 22, 8), 0.6, Color("#9b5de5"), DrawUtil.INK, 1.8)
	draw_line(Vector2(648, 350), Vector2(624, 318), DrawUtil.INK, 2.6)
	draw_line(Vector2(656, 350), Vector2(684, 316), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_quad(self,
		Vector2(602, 350), Vector2(702, 348),
		Vector2(700, 428), Vector2(604, 428),
		Color("#363940"), DrawUtil.INK, 3.0
	)
	var tv_col: Color = Color("#ffd23f") if _tv_flash_timer > 0.0 else (Color("#4ce0ff") if int(room_time * 6.0) % 2 == 0 else Color("#3bc2eb"))
	DrawUtil.draw_crooked_quad(self,
		Vector2(612, 359), Vector2(682, 358),
		Vector2(680, 416), Vector2(614, 416),
		tv_col, DrawUtil.INK, 2.4
	)
	draw_line(Vector2(620, 372), Vector2(642, 396), Color(1, 1, 1, 0.55), 3.0)

	# 8. CENTER-RIGHT: Homework Desk, Lava Lamp, Globe & Ajar Drawer
	DrawUtil.draw_knd_plank(self, Rect2(862, 392, 16, 92), 0.6, Color("#8a582d"), DrawUtil.INK, 2.6, false)
	DrawUtil.draw_crooked_box(self, Rect2(964, 392, 74, 92), 1.6, Color("#9e6838"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(954, 402, 76, 24), 1.4, Color("#bd824b"), DrawUtil.INK, 2.5)
	DrawUtil.draw_knd_plank(self, Rect2(852, 380, 196, 15), 1.2, Color("#b87c44"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(878, 380), Vector2(886, 336), Vector2(898, 336), Vector2(906, 380)
	]), Color("#52e068"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(884, 336), Vector2(889, 322), Vector2(895, 322), Vector2(900, 336)
	]), Color("#ffd23f"), DrawUtil.INK, 2.2)
	DrawUtil.draw_ellipse(self, Vector2(1004, 352), 18.0, 18.0, Color("#48cae4"), DrawUtil.INK, 2.4)
	DrawUtil.draw_ellipse(self, Vector2(1000, 350), 8.0, 6.0, Color("#52b788"))
	draw_line(Vector2(1004, 370), Vector2(1004, 380), DrawUtil.INK, 3.0)

	# 9. RIGHT: Open Bedroom Closet Stuffed with Cardboard Fort Boxes
	DrawUtil.draw_crooked_quad(self,
		Vector2(1106, 178), Vector2(1268, 174),
		Vector2(1272, wall_y), Vector2(1104, wall_y),
		Color("#2b1e16"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_knd_plank(self, Rect2(1098, 168, 180, 14), 1.0, Color("#8f5d32"), DrawUtil.INK, 2.8, true)
	draw_line(Vector2(1110, 212), Vector2(1264, 210), Color("#bfc9d1"), 3.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1126, 224), Vector2(1164, 224), Vector2(1174, 304), Vector2(1118, 302)
	]), Color("#ff9f1c"), DrawUtil.INK, 2.4)
	DrawUtil.draw_crooked_box(self, Rect2(1124, 412, 74, 70), 2.0, Color("#c89256"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(1196, 424, 62, 58), 1.8, Color("#b57e45"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(1152, 362, 68, 52), 2.2, Color("#dba568"), DrawUtil.INK, 2.6)
	draw_line(Vector2(1126, 446), Vector2(1196, 446), Color("#c2ccd4"), 3.5)

	# 10. FAR RIGHT: Crooked Bedroom Exit Door
	DrawUtil.draw_crooked_quad(self,
		Vector2(1324, 176), Vector2(1446, 172),
		Vector2(1450, wall_y), Vector2(1320, wall_y),
		Color("#7a4d28"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(1336, 188), Vector2(1434, 185),
		Vector2(1438, wall_y), Vector2(1332, wall_y),
		Color("#b87d46"), DrawUtil.INK, 2.8
	)
	DrawUtil.draw_crooked_box(self, Rect2(1352, 212, 68, 92), 1.4, Color("#9e6735"), DrawUtil.INK, 2.2)
	DrawUtil.draw_crooked_box(self, Rect2(1352, 344, 68, 108), 1.4, Color("#9e6735"), DrawUtil.INK, 2.2)
	DrawUtil.draw_ellipse(self, Vector2(1350, 336), 6.5, 6.5, Color("#ffd23f"), DrawUtil.INK, 2.2)
	DrawUtil.draw_knd_plank(self, Rect2(1344, 246, 84, 24), -3.2, Color("#ffd23f"), DrawUtil.INK, 2.2, true)
	draw_string(ThemeDB.fallback_font, Vector2(1353, 263), "KEEP OUT!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DrawUtil.INK)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		DrawUtil.draw_sun_shaft(self, 548.0, 752.0, 326.0, 640.0, 960.0, 645.0, Color(1.0, 0.94, 0.65, 0.14))
		DrawUtil.draw_radial_glow(self, Vector2(892, 360), 115.0, 82.0, Color(0.45, 1.0, 0.58, 0.16))
		DrawUtil.draw_radial_glow(self, Vector2(650, 392), 95.0, 68.0, Color(0.35, 0.88, 1.0, 0.16))

	# Pulsing 16-Bit CRT scanline glow when playing Star-Finger!
	if _tv_flash_timer > 0.0:
		var pulse_a: float = 0.22 * (_tv_flash_timer / 0.85)
		DrawUtil.draw_radial_glow(self, Vector2(620, 455), 115.0, 76.0, Color(0.60, 0.36, 0.95, pulse_a))

	# Floating morning dust motes in the San Fernando Valley sunbeam!
	for i in range(7):
		var mx: float = 620.0 + float(i) * 44.0 + sin(room_time * 1.3 + float(i)) * 12.0
		var my: float = 340.0 + fmod(room_time * 14.0 + float(i) * 39.0, 240.0)
		draw_circle(Vector2(mx, my), 2.2, Color(1.0, 0.96, 0.76, 0.45))
