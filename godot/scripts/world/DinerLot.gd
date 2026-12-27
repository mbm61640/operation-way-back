extends ExplorationRoom

# STAGE 6 (PIT STOP #2 EXTERIOR): Mile 345 • Monterey Bay Chrome Star Diner (Panoramic 2.5D Boardwalk)
# Far-Left: Northbound Scenic Signpost -> Avenue of the Giants Redwood Outpost ("redwood_outpost")!
# Left: Syrup Soda Kegs ("diner_soda_kegs"), Boardwalk Crate ("diner_patio_crate"), Gaffer Tape ("diner_patio_tape")!
# Center: Gleaming Streamlined Chrome Star Diner Entrance ("diner_interior")!
# Right: Oceanfront Boardwalk 2x4 Armory, Pacing Dad & Idling Wood-Paneled Station Wagon!

func build_room() -> void:
	room_title = "MILE 345 • MONTEREY BAY CHROME STAR DINER"
	stage_bg_key = "diner_lot"
	stage_width = 1640.0
	stage_bg_height = 760.0
	actor_scale = 0.82
	wagon_sprite_h = 194.0
	floor_min_x = 92.0
	floor_max_x = 1560.0
	floor_min_y = 598.0
	floor_max_y = 774.0
	floor_surface = "concrete"
	room_light_tint = Color(0.97, 0.99, 1.0)

	spawn_points = {
		"default": Vector2(1215.0, 735.0),
		"from_diner": Vector2(984.0, 642.0),
		"from_redwoods": Vector2(225.0, 708.0)
	}

	# Named 90s Monterey Bay / Cannery Row Boardwalk Stashes aligned to painted diner_lot.jpg landmarks!
	add_loot_spot("diner_alley_soda", Vector2(102.0, 616.0), "CHECK SYRUP SODA KEGS", "diner_soda_kegs", "hotspot", "cooler")
	add_loot_spot("diner_alley_boxes", Vector2(258.0, 620.0), "SEARCH BOARDWALK CRATE", "diner_patio_crate", "hotspot", "boxes")
	add_loot_spot("diner_patio_tape", Vector2(418.0, 608.0), "GRAB BOARDWALK GAFFER TAPE", "diner_patio_tape", "hotspot", "tape")

	# Painted Oceanfront Boardwalk Blueprint Table -> 2x4 Armory!
	add_workbench(Vector2(1418.0, 622.0), "BOARDWALK 2x4 ARMORY", "hotspot")

	# Chrome Star Diner Double Entrance Doors -> Walk-In Monterey Chrome Diner Interior!
	add_door(Vector2(984.0, 608.0), "ENTER CHROME DINER", "diner_interior", "from_lot")

	# Northbound Scenic Signpost -> Walkable Avenue of the Giants Redwood Outpost!
	add_door(Vector2(148.0, 705.0), "NORTH COAST: REDWOOD OUTPOST ->", "redwood_outpost", "default")

	# Dad + Idling Station Wagon on the coastal parking stalls!
	add_npc("dad", "DAD", Vector2(1165.0, 712.0), [
		"Monterey Bay, Mile 345! Go grab a cherry malt from Flo inside—or buy me a Double Espresso for extra weaving speed!",
		"Crank the Wurlitzer Jukebox inside to swap the Station Wagon's highway cassette mixtape!",
		"Spot that timber trailhead sign on the left? You can scout ahead to the Avenue of the Giants Redwood Outpost before our final leg!"
	], "", true)
	add_wagon(Vector2(1425.0, 760.0))

func _draw_hand_inked_stage() -> void:
	var horizon_y: float = 486.0
	var cam_x: float = hero.position.x if hero != null else 1100.0
	var par: float = (cam_x - 950.0) * 0.12

	# 1. Crisp Monterey Bay Sky + Sparkling Pacific Ocean + Cannery Row Pier Silhouette & Swaying Palms!
	draw_rect(Rect2(0, 66, stage_width, 285), Color("#58c4f5"), true)
	draw_rect(Rect2(0, 240, stage_width, 120), Color("#9be8ff"), true)
	draw_rect(Rect2(0, 345, stage_width, 102), Color("#1b9aaa"), true)
	for wx in range(60, 1620, 180):
		var sx: float = float(wx) - par * 0.5 + sin(room_time * 2.0 + float(wx)) * 10.0
		draw_line(Vector2(sx, 376), Vector2(sx + 74.0, 376), Color(1, 1, 1, 0.55), 3.0)
		draw_line(Vector2(sx + 40.0, 412), Vector2(sx + 102.0, 412), Color(1, 1, 1, 0.45), 2.5)
	draw_rect(Rect2(0, 442, stage_width, 46), Color("#f2d594"), true)

	var sway: float = sin(room_time * 1.8) * 6.0
	for px: float in [345.0, 662.0, 1292.0, 1545.0]:
		var top: Vector2 = Vector2(px + sway, 178)
		draw_line(Vector2(px - 10, horizon_y), Vector2(px + sway * 0.5, 310), Color("#8c5e38"), 12.0)
		draw_line(Vector2(px + sway * 0.5, 310), top, Color("#8c5e38"), 9.0)
		for fa: float in [-2.3, -1.5, -0.6, 0.5, 1.4, 2.2]:
			var tip: Vector2 = top + Vector2(cos(fa) * 66.0, sin(fa) * 28.0 + 18.0)
			DrawUtil.draw_poly(self, PackedVector2Array([
				top, (top + tip) * 0.5 + Vector2(0, -14), tip
			]), Color("#44a842"), DrawUtil.INK, 2.2)

	# 2. 2.5D Walkable Monterey Boardwalk Forecourt
	draw_rect(Rect2(0, horizon_y, stage_width, 290), Color("#626670"), true)
	DrawUtil.draw_side_checkered_floor(self, 355.0, 1270.0, horizon_y, 540.0, Color("#fff8e8"), Color("#f28482"), Color("#b56576"), 54.0)
	DrawUtil.draw_side_wood_floor(self, 1270.0, 1580.0, horizon_y, 544.0, Color("#bd854b"), Color("#a67038"), Color("#5e3b1b"))
	for lx: float in [1180.0, 1345.0, 1510.0]:
		draw_line(Vector2(lx, 548), Vector2(lx + 42.0, 750), Color("#f5f1e6"), 7.0)

	# 3. LEFT: Delivery Alley + Striped Beach Umbrella Patio
	DrawUtil.draw_crooked_quad(self,
		Vector2(68, 286), Vector2(314, 284),
		Vector2(316, horizon_y), Vector2(66, horizon_y),
		Color("#e6dfd0"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_knd_plank(self, Rect2(62, 274, 258, 16), 0.6, Color("#2ec4b6"), DrawUtil.INK, 2.6, false)

	for i in range(2):
		var ux: float = 420.0 if i == 0 else 586.0
		var uc: Color = Color("#e63946") if i == 0 else Color("#2ec4b6")
		draw_line(Vector2(ux, 332), Vector2(ux, horizon_y), Color("#dfe7ed"), 5.0)
		DrawUtil.draw_knd_plank(self, Rect2(ux - 42, 444, 84, 10), 0.4, Color("#fffdf5"), DrawUtil.INK, 2.4, false)
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(ux - 76, 344), Vector2(ux, 294), Vector2(ux + 76, 344)
		]), uc, DrawUtil.INK, 2.8)
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(ux - 28, 344), Vector2(ux, 294), Vector2(ux + 28, 344)
		]), Color("#fffdf5"), DrawUtil.INK, 2.2)

	# 4. CENTER: Streamlined Stainless-Steel Chrome Star Diner + Rooftop Neon Burger & Shake Sign!
	DrawUtil.draw_crooked_quad(self,
		Vector2(806, 98), Vector2(1154, 94),
		Vector2(1146, 176), Vector2(814, 180),
		Color("#ff477e"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(820, 108), Vector2(1140, 105),
		Vector2(1134, 166), Vector2(826, 169),
		Color("#1f2233"), Color("#4cc9f0"), 2.8
	)
	draw_string(ThemeDB.fallback_font, Vector2(856, 146), "CHROME STAR DINER", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#ffd23f"))

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(690, horizon_y), Vector2(692, 256), Vector2(728, 222),
		Vector2(1240, 222), Vector2(1276, 256), Vector2(1278, horizon_y)
	]), Color("#dce5ec"), DrawUtil.INK, 3.4)
	draw_line(Vector2(696, 254), Vector2(1272, 254), Color("#ff477e"), 7.0)
	draw_line(Vector2(694, 266), Vector2(1274, 266), Color("#2ec4b6"), 5.0)
	for wx: float in [724.0, 832.0, 1060.0, 1168.0]:
		DrawUtil.draw_crooked_box(self, Rect2(wx, 294, 86, 104), 1.0, Color("#84d8f7"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(940, 278, 88, 208), 1.0, Color("#ff477e"), DrawUtil.INK, 3.2)

	# 5. RIGHT: Oceanfront Boardwalk 2x4 Armory Bench
	DrawUtil.draw_knd_plank(self, Rect2(1332, 418, 172, 14), -1.0, Color("#c78e52"), DrawUtil.INK, 2.8, true)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	# Rustic Northbound Redwood Outpost Trailhead Signpost on far-left edge!
	var post_x: float = 114.0
	var post_y: float = 696.0
	DrawUtil.draw_shadow(self, Vector2(post_x, post_y + 3.0), 22.0, 7.0)
	DrawUtil.draw_knd_plank(self, Rect2(post_x - 5.0, post_y - 78.0, 10.0, 80.0), -0.5, Color("#6e3d1c"), DrawUtil.INK, 2.4, false)
	DrawUtil.draw_knd_plank(self, Rect2(post_x - 40.0, post_y - 98.0, 84.0, 28.0), 1.6, Color("#5c3216"), DrawUtil.INK, 2.5, true)
	draw_string(ThemeDB.fallback_font, Vector2(post_x - 33.0, post_y - 80.0), "US-101 GIANTS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffd23f"))

	if not using_backdrop:
		DrawUtil.draw_radial_glow(self, Vector2(1418, 422), 108.0, 74.0, Color(0.30, 0.94, 0.88, 0.22))
