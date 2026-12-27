extends ExplorationRoom

# STAGE 3: LA Suburban Yard, KND Treehouse HQ & Driveway — Panoramic 2.5D Street-View!
# Left: Fenced Backyard, Interactive KND Treehouse Rope Ladder ("treehouse_cache" + 90s Kid Relic Stash Picker!),
#       Sandbox ("sandbox_treasure"), Chrome 90s BMX Bike Bell Gag, Kitchen Patio Door!
# Center: 90s California Family House Exterior, Front Porch Door, Suburban Mailbox ("suburban_mailbox")!
# Right: Open 2-Car Garage with Garage Door, Garage Toolchest ("garage_toolchest"), Garage 2x4 Armory,
#        Garage Soda Flat ("garage_soda_flat"), Pacing Dad & Idling Wood-Paneled Station Wagon!

var _bmx_gag_index: int = 0

func build_room() -> void:
	room_title = "LA YARD, TREEHOUSE HQ & DRIVEWAY"
	stage_bg_key = "home_yard"
	stage_width = 1680.0
	stage_bg_height = 760.0
	actor_scale = 0.78
	wagon_sprite_h = 186.0
	floor_min_x = 135.0
	floor_max_x = 1605.0
	floor_min_y = 602.0
	floor_max_y = 752.0
	floor_surface = "grass"
	room_light_tint = Color(1.0, 0.99, 0.95)

	spawn_points = {
		"default": Vector2(944.0, 658.0),
		"from_front_door": Vector2(944.0, 646.0),
		"from_back_door": Vector2(605.0, 636.0),
		"from_garage": Vector2(1175.0, 636.0)
	}

	# Interactive KND Treehouse Rope Ladder -> +5 SCRAP cache + 90s Kid Relic Stash Picker!
	add_event_spot(
		"yard_treehouse_hq",
		Vector2(395.0, 608.0),
		"CLIMB TO TREEHOUSE HQ!",
		Color("#52e068"),
		_on_climb_treehouse,
		true
	)

	# Backyard, Lawn & Garage Named 90s Pickups aligned to painted home_yard.jpg landmarks!
	add_loot_spot("yard_shed_boxes", Vector2(448.0, 658.0), "DIG SANDBOX TREASURE", "sandbox_treasure", "hotspot", "boxes")
	add_loot_spot("yard_mailbox", Vector2(1033.0, 662.0), "CHECK SUBURBAN MAILBOX", "suburban_mailbox", "hotspot", "mailbox")
	add_loot_spot("yard_garage_tape", Vector2(1245.0, 610.0), "SEARCH GARAGE TOOLCHEST", "garage_toolchest", "hotspot", "tape")
	add_loot_spot("yard_cooler", Vector2(1505.0, 612.0), "RAID GARAGE SODA FLAT", "garage_soda_flat", "hotspot", "cooler")

	# Playful 90s Chrome BMX Bike Bell Gag on the lawn!
	add_event_spot(
		"yard_bmx_bike",
		Vector2(720.0, 634.0),
		"RING 90s BMX BIKE BELL",
		Color("#4cc9f0"),
		_on_ring_bmx_bell,
		true
	)

	# Painted Open Garage 2x4 Armory Workbench!
	add_workbench(Vector2(1415.0, 610.0), "GARAGE 2x4 ARMORY", "hotspot")

	# All 3 Connected Doors back into the House!
	add_door(Vector2(605.0, 608.0), "KITCHEN PATIO", "house_interior", "from_back_door")
	add_door(Vector2(944.0, 616.0), "ENTER FRONT DOOR", "house_interior", "from_front_door")
	add_door(Vector2(1142.0, 608.0), "GARAGE DOOR", "house_interior", "from_garage")

	# Impatiently Pacing Dad + Idling 1990s Wood-Paneled Station Wagon on the concrete driveway!
	add_npc("dad", "DAD", Vector2(1265.0, 696.0), [
		"Almost ready to roll up the California Coast to the Humboldt Redwoods, kiddo!",
		"Climb your Treehouse HQ for your favorite 90s Relic and bolt together a 2x4 gun in the Garage!",
		"Whenever you're set, hop into the WAY-BACK tailgate and we'll hit PCH & Highway 101!"
	], "", true)
	add_wagon(Vector2(1475.0, 728.0))

func _on_climb_treehouse() -> void:
	if not GameState.is_searched("yard_treehouse_stash"):
		GameState.mark_searched("yard_treehouse_stash")
		AudioSynth.play_pickup()
		GameState.collect_loot_item("treehouse_cache")

	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_relic_picker"):
		hud.call("open_relic_picker")
		return

	if not GameState.completed_events.has("treehouse_relic_picked"):
		GameState.completed_events["treehouse_relic_picked"] = true
		GameState.grant_relic("pog_slammer")
	else:
		GameState.toast_requested.emit("TREEHOUSE HQ SECURE! SECTOR LA READY FOR ROAD-TRIP LAUNCH!", Color("#52e068"))

func _on_ring_bmx_bell() -> void:
	AudioSynth.play_crit_ping()
	var gags: Array[String] = [
		"*BRRRING-BRING!* CHROME MONGOOSE PEGS & SPOKE BEADS GLEAMING IN THE LA SUN!",
		"BASEBALL CARD CLIPPED IN THE SPOKES — READY FOR MAXIMUM MOTORCYCLE SOUND!",
		"DAD SHOUTS: 'NO ROOM ON THE ROOF RACK FOR THE BMX, SPORT — PACK YOUR 2x4 GEAR!'"
	]
	var msg: String = gags[_bmx_gag_index % gags.size()]
	_bmx_gag_index += 1
	GameState.toast_requested.emit(msg, Color("#4cc9f0"))

func _draw_hand_inked_stage() -> void:
	var horizon_y: float = 486.0
	var cam_x: float = hero.position.x if hero != null else 1240.0
	var par: float = (cam_x - 1280.0) * 0.14

	# 1. Sunny 90s California Suburban Sky + Parallax Clouds & Distant Santa Monica Hills!
	draw_rect(Rect2(0, 66, stage_width, 424), Color("#63c5f2"), true)
	draw_rect(Rect2(0, 290, stage_width, 200), Color("#8fe0ff"), true)

	for cx: float in [260.0, 780.0, 1390.0]:
		var px: float = cx - par
		DrawUtil.draw_ellipse(self, Vector2(px, 146), 74.0, 26.0, Color("#fffdf5"))
		DrawUtil.draw_ellipse(self, Vector2(px + 42.0, 152), 52.0, 21.0, Color("#fffdf5"))
		DrawUtil.draw_ellipse(self, Vector2(px - 38.0, 155), 46.0, 19.0, Color("#fffdf5"))

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, 410), Vector2(480 - par * 0.6, 336), Vector2(1120 - par * 0.6, 384),
		Vector2(stage_width, 338), Vector2(stage_width, horizon_y), Vector2(0, horizon_y)
	]), Color("#72b855"), Color("#4b8236"), 2.4)

	# 2. Continuous 2.5D Walkable Ground Plane: Lush Backyard/Front Lawn -> Concrete Driveway -> Curb!
	draw_rect(Rect2(0, horizon_y, 1130, 210), Color("#7bc24e"), true)
	for gy: float in [516.0, 558.0, 606.0]:
		draw_line(Vector2(0, gy), Vector2(1125, gy), Color(0.36, 0.65, 0.22, 0.28), 3.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(896, horizon_y), Vector2(992, horizon_y),
		Vector2(1020, 692), Vector2(870, 692)
	]), Color("#d8d1bf"), DrawUtil.INK, 2.6)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1125, horizon_y), Vector2(stage_width, horizon_y),
		Vector2(stage_width, 704), Vector2(1095, 704)
	]), Color("#cfc8b6"), DrawUtil.INK, 3.0)
	for sx: float in [1290.0, 1465.0]:
		draw_line(Vector2(sx, horizon_y), Vector2(sx + 24.0, 704), Color("#9e9684"), 2.2)

	var chalk_cols: Array[Color] = [Color("#ff8fa3"), Color("#ffd166"), Color("#72efdd"), Color("#9bf6ff")]
	for i in range(4):
		var hx: float = 1155.0 + float(i) * 32.0
		var hy: float = 598.0 + float(i % 2) * 18.0
		DrawUtil.draw_crooked_box(self, Rect2(hx, hy, 28, 19), 1.4, Color(0, 0, 0, 0), chalk_cols[i], 2.8)

	draw_rect(Rect2(0, 702, stage_width, 14), Color("#ded8c8"), true)
	draw_line(Vector2(0, 702), Vector2(stage_width, 702), DrawUtil.INK, 3.0)
	draw_rect(Rect2(0, 716, stage_width, 50), Color("#4a4c54"), true)
	draw_line(Vector2(0, 716), Vector2(stage_width, 716), DrawUtil.INK, 3.0)

	# 3. LEFT ZONE: Fenced Backyard + Towering Crooked KND 2x4 Treehouse HQ!
	for fx in range(48, 560, 30):
		var col: Color = Color("#bd8246") if ((fx / 30) % 2 == 0) else Color("#a86f38")
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(float(fx), 366), Vector2(float(fx) + 14, 352), Vector2(float(fx) + 28, 366),
			Vector2(float(fx) + 28, horizon_y), Vector2(float(fx), horizon_y)
		]), col, DrawUtil.INK, 2.2)
	DrawUtil.draw_knd_plank(self, Rect2(44, 392, 520, 11), 0.8, Color("#8f5b2c"), DrawUtil.INK, 2.2, false)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(296, horizon_y), Vector2(322, 260), Vector2(250, 198),
		Vector2(332, 218), Vector2(384, 216), Vector2(464, 190),
		Vector2(402, 262), Vector2(426, horizon_y)
	]), Color("#6e4423"), DrawUtil.INK, 3.4)
	DrawUtil.draw_ellipse(self, Vector2(240, 156), 95.0, 62.0, Color("#3f8f38"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(475, 152), 92.0, 58.0, Color("#3f8f38"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(360, 112), 110.0, 56.0, Color("#52ab46"), DrawUtil.INK, 3.0)

	DrawUtil.draw_knd_plank(self, Rect2(218, 252, 286, 16), -2.2, Color("#8f5a2d"), DrawUtil.INK, 3.0, true)
	DrawUtil.draw_crooked_quad(self,
		Vector2(246, 146), Vector2(472, 136),
		Vector2(482, 254), Vector2(238, 256),
		Color("#b87c44"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(220, 154), Vector2(360, 102), Vector2(498, 144), Vector2(230, 160)
	]), Color("#d63a3f"), DrawUtil.INK, 3.2)
	DrawUtil.draw_ellipse(self, Vector2(312, 196), 20.0, 20.0, Color("#84d4f7"), DrawUtil.INK, 2.8)
	DrawUtil.draw_knd_plank(self, Rect2(354, 178, 106, 26), 3.0, Color("#ffd23f"), DrawUtil.INK, 2.4, true)
	draw_string(ThemeDB.fallback_font, Vector2(362, 195), "NO ADULTS!", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, DrawUtil.INK)
	# Rope ladder dangling down to (395, 608)
	draw_line(Vector2(376, 256), Vector2(372, 540), Color("#d9be8c"), 3.0)
	draw_line(Vector2(412, 256), Vector2(416, 540), Color("#d9be8c"), 3.0)
	for ry in range(280, 536, 28):
		DrawUtil.draw_knd_plank(self, Rect2(370, float(ry), 48, 7), 1.2, Color("#9e6735"), DrawUtil.INK, 1.8, false)

	# Sandbox & Radical 90s Chrome BMX Bike resting on kickstand!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(418, 560), Vector2(514, 558), Vector2(526, 588), Vector2(408, 588)
	]), Color("#f5d47a"), DrawUtil.INK, 2.6)
	DrawUtil.draw_ellipse(self, Vector2(698, 596), 18.0, 18.0, Color(0, 0, 0, 0), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(746, 596), 18.0, 18.0, Color(0, 0, 0, 0), DrawUtil.INK, 3.0)
	draw_line(Vector2(698, 596), Vector2(720, 576), Color("#4cc9f0"), 3.4)
	draw_line(Vector2(720, 576), Vector2(746, 596), Color("#4cc9f0"), 3.4)
	draw_line(Vector2(740, 564), Vector2(746, 596), Color("#cfd8df"), 3.2)

	# 4. CENTER ZONE: 90s California Family House Exterior
	DrawUtil.draw_crooked_quad(self,
		Vector2(560, 194), Vector2(1118, 196),
		Vector2(1118, horizon_y), Vector2(560, horizon_y),
		Color("#f7e3af"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(544, 202), Vector2(842, 108), Vector2(1134, 202)
	]), Color("#7d4d2d"), DrawUtil.INK, 3.6)
	DrawUtil.draw_crooked_box(self, Rect2(578, 308, 72, 178), 1.2, Color("#7ec8e3"), DrawUtil.INK, 3.0)
	DrawUtil.draw_crooked_box(self, Rect2(902, 316, 86, 170), 1.2, Color("#c93b34"), DrawUtil.INK, 3.0)

	# 5. RIGHT ZONE: Open 2-Car Garage & 2x4 Armory
	DrawUtil.draw_crooked_quad(self,
		Vector2(1118, 214), Vector2(1590, 216),
		Vector2(1592, horizon_y), Vector2(1118, horizon_y),
		Color("#f2dca6"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1108, 220), Vector2(1355, 148), Vector2(1604, 220)
	]), Color("#7d4d2d"), DrawUtil.INK, 3.4)
	DrawUtil.draw_crooked_quad(self,
		Vector2(1154, 268), Vector2(1548, 268),
		Vector2(1550, horizon_y), Vector2(1152, horizon_y),
		Color("#2e2520"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_knd_plank(self, Rect2(1340, 412, 156, 14), 1.0, Color("#c78e52"), DrawUtil.INK, 2.8, true)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if using_backdrop:
		for i in range(8):
			var mx: float = 220.0 + float(i) * 185.0 + sin(room_time * 1.1 + float(i)) * 18.0
			var my: float = 300.0 + fmod(room_time * 12.0 + float(i) * 47.0, 320.0)
			draw_circle(Vector2(mx, my), 2.0, Color(1.0, 0.98, 0.80, 0.38))
		return
	var st: float = floorf(room_time * 12.0) / 12.0
	var spx: float = 615.0
	var spy: float = 548.0
	DrawUtil.draw_ellipse(self, Vector2(spx, spy), 14.0, 6.0, Color("#2d8a4e"), DrawUtil.INK, 2.2)
	for i in range(-3, 4):
		var ang: float = float(i) * 0.28 + sin(st * 8.5) * 0.16
		var reach: float = 34.0 + fmod(st * 52.0 + float(i) * 11.0, 28.0)
		var mid: Vector2 = Vector2(spx + sin(ang) * reach * 0.8, spy - 34.0 - cos(ang) * 10.0)
		var tip: Vector2 = Vector2(spx + sin(ang) * reach * 1.65, spy - 8.0 + absf(float(i)) * 3.0)
		draw_line(Vector2(spx, spy - 3.0), mid, Color(0.62, 0.94, 1.0, 0.82), 2.6)
		draw_circle(tip, 2.8, Color(0.80, 0.97, 1.0, 0.88))
