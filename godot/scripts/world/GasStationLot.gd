extends ExplorationRoom

# STAGE 4 (PIT STOP #1 EXTERIOR): Mile 195 • Morro Bay 99c Surf-Gas & Mart (Panoramic 2.5D Forecourt)
# Far-Left: CA-1 Scenic Detour Signpost -> Big Sur & Bixby Creek Bridge Vista ("bixby_overlook")!
# Left/Center: Surf-Gas Dumpster ("gas_dumpster"), Morro Ice Chest ("gas_ice_chest"),
#              99c Surf-Mart Storefront Door ("mini_mart"), Fuel Island ("gas_fuel_island")!
# Right: Open Service Bay 2x4 Armory, Mechanic Toolbox ("gas_mechanic_box"), Pacing Dad & Station Wagon!

func build_room() -> void:
	room_title = "MILE 195 • MORRO BAY 99c SURF-GAS & MART"
	stage_bg_key = "gas_lot"
	stage_width = 1640.0
	stage_bg_height = 760.0
	actor_scale = 0.82
	wagon_sprite_h = 194.0
	floor_min_x = 115.0
	floor_max_x = 1560.0
	floor_min_y = 576.0
	floor_max_y = 768.0
	floor_surface = "concrete"
	room_light_tint = Color(1.0, 0.95, 0.87)

	spawn_points = {
		"default": Vector2(1215.0, 725.0),
		"from_mart": Vector2(751.0, 625.0),
		"from_bixby": Vector2(225.0, 692.0)
	}

	# Named 90s Central Coast Pit-Stop Stashes aligned to painted gas_lot.jpg landmarks!
	add_loot_spot("gas_alley_tape", Vector2(205.0, 585.0), "RUMMAGE SURF-GAS DUMPSTER", "gas_dumpster", "hotspot", "tape")
	add_loot_spot("gas_ice_chest", Vector2(558.0, 592.0), "CHECK MORRO ICE CHEST", "gas_ice_chest", "hotspot", "cooler")
	add_loot_spot("gas_island_boxes", Vector2(968.0, 652.0), "SEARCH FUEL ISLAND", "gas_fuel_island", "hotspot", "boxes")
	add_loot_spot("gas_bay_tape", Vector2(1418.0, 582.0), "RAID MECHANIC TOOLBOX", "gas_mechanic_box", "hotspot", "tape")

	# Painted Open Service Bay Modular 2x4 Armory!
	add_workbench(Vector2(1279.0, 580.0), "SERVICE BAY 2x4 ARMORY", "hotspot")

	# Storefront Double Doors -> Walk-In Morro Bay 99c Surf-Mart!
	add_door(Vector2(751.0, 584.0), "ENTER 99c SURF-MART", "mini_mart", "from_lot")

	# CA-1 Scenic Detour Signpost -> Walkable Big Sur & Bixby Creek Bridge Vista!
	add_door(Vector2(145.0, 685.0), "SCENIC TURNOUT: BIXBY BRIDGE ->", "bixby_overlook", "default")

	# Dad + Idling Station Wagon parked in the yellow-striped forecourt stall!
	add_npc("dad", "DAD", Vector2(1095.0, 706.0), [
		"Morro Bay, Mile 195! Smell that Central Coast salt air! Grab a 99c neon slushie inside Rick's Surf-Mart!",
		"You can bolt new blueprints onto your 2x4 guns right over in the open Service Bay Armory.",
		"Hey—check out that green CA-1 Highway Signpost on the far left if you want to scout Bixby Creek Bridge!"
	], "", true)
	add_wagon(Vector2(1425.0, 752.0))

func _draw_hand_inked_stage() -> void:
	var horizon_y: float = 486.0
	var cam_x: float = hero.position.x if hero != null else 1100.0
	var par: float = (cam_x - 900.0) * 0.12

	# 1. Golden Central Coast / Morro Bay Sky + Iconic Volcanic Morro Rock Silhouette!
	draw_rect(Rect2(0, 66, stage_width, 424), Color("#f5b971"), true)
	draw_rect(Rect2(0, 66, stage_width, 185), Color("#52b2e3"), true)
	draw_rect(Rect2(0, 215, stage_width, 115), Color("#9fd8eb"), true)

	# Sparkling Morro Bay water strip & Iconic 576-ft Morro Rock dome on the left horizon!
	draw_rect(Rect2(0, 388, stage_width, 42), Color("#2685a3"), true)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(38 - par, 405),
		Vector2(88 - par, 266),
		Vector2(158 - par, 238),
		Vector2(236 - par, 274),
		Vector2(288 - par, 405)
	]), Color("#6c6f7d"), DrawUtil.INK, 2.8)
	# Coastal golden bluffs
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(260 - par * 0.7, 412),
		Vector2(540 - par * 0.7, 336),
		Vector2(980 - par * 0.7, 368),
		Vector2(1420 - par * 0.7, 322),
		Vector2(stage_width, 372),
		Vector2(stage_width, horizon_y),
		Vector2(0, horizon_y)
	]), Color("#d9a15b"), Color("#7d4f2a"), 2.5)

	# Towering Roadside "99c SURF-GAS!" Pylon Sign
	draw_line(Vector2(348, 118), Vector2(348, horizon_y), Color("#cfd8df"), 8.0)
	DrawUtil.draw_crooked_box(self, Rect2(264, 92, 168, 74), -2.0, Color("#e63946"), DrawUtil.INK, 3.2)
	DrawUtil.draw_crooked_box(self, Rect2(274, 102, 148, 54), -1.6, Color("#ffd23f"), DrawUtil.INK, 2.2)
	draw_string(ThemeDB.fallback_font, Vector2(286, 136), "99c SURF-GAS!", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, DrawUtil.INK)

	# 2. Sun-Baked 2.5D Asphalt Forecourt + Concrete Sidewalk Apron + Yellow Parking Stripes!
	draw_rect(Rect2(0, horizon_y, stage_width, 286), Color("#54535c"), true)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(70, horizon_y), Vector2(1540, horizon_y),
		Vector2(1560, 520), Vector2(58, 520)
	]), Color("#d9d0bc"), DrawUtil.INK, 2.8)
	for px: float in [1180.0, 1345.0, 1510.0]:
		draw_line(Vector2(px, 535), Vector2(px + 38.0, 745), Color("#f2c14e"), 7.0)
	draw_line(Vector2(0, 748), Vector2(stage_width, 748), Color("#f2c14e"), 4.0)

	# 3. LEFT: Dumpster Alley
	DrawUtil.draw_crooked_quad(self,
		Vector2(132, 372), Vector2(288, 370),
		Vector2(292, horizon_y), Vector2(128, horizon_y),
		Color("#2d6a4f"), DrawUtil.INK, 3.0
	)
	DrawUtil.draw_knd_plank(self, Rect2(124, 356, 172, 18), -2.2, Color("#1f2421"), DrawUtil.INK, 2.8, false)

	# 4. Fuel Island & 99c Surf-Mart Storefront + Open Service Bay!
	DrawUtil.draw_crooked_quad(self,
		Vector2(610, 206), Vector2(1525, 204),
		Vector2(1528, horizon_y), Vector2(606, horizon_y),
		Color("#f2e2c4"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(600, 188), Vector2(1536, 186),
		Vector2(1534, 236), Vector2(602, 238),
		Color("#d93b34"), DrawUtil.INK, 3.2
	)
	draw_line(Vector2(604, 226), Vector2(1532, 224), Color("#ffd23f"), 6.0)
	draw_string(ThemeDB.fallback_font, Vector2(636, 218), "MORRO BAY 99c SURF-MART & SLUSH", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#fffdf5"))
	draw_string(ThemeDB.fallback_font, Vector2(1185, 218), "SERVICE BAY • 2x4 ARMORY", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd23f"))

	# Storefront door at x = 751 & Ice Chest at x = 558
	DrawUtil.draw_crooked_box(self, Rect2(520, 412, 76, 74), 1.2, Color("#e63946"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(712, 278, 78, 208), 1.2, Color("#9fe3fa"), DrawUtil.INK, 3.0)
	DrawUtil.draw_crooked_box(self, Rect2(812, 286, 196, 146), 1.4, Color("#7ec8e3"), DrawUtil.INK, 2.8)

	# Retro Fuel Pump Island around x = 968
	DrawUtil.draw_knd_plank(self, Rect2(888, 520, 164, 14), 0.4, Color("#cfc6b2"), DrawUtil.INK, 2.6, false)
	DrawUtil.draw_crooked_box(self, Rect2(940, 416, 56, 104), 1.4, Color("#e63946"), DrawUtil.INK, 2.8)

	# Open Mechanic Service Bay (x: 1135..1495) -> Armory at 1279 & Mechanic Box at 1418
	DrawUtil.draw_crooked_quad(self,
		Vector2(1135, 268), Vector2(1495, 268),
		Vector2(1498, horizon_y), Vector2(1132, horizon_y),
		Color("#2b231e"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_knd_plank(self, Rect2(1204, 412, 152, 14), 1.0, Color("#c78e52"), DrawUtil.INK, 2.8, true)
	DrawUtil.draw_crooked_box(self, Rect2(1386, 408, 68, 76), 1.2, Color("#d93b34"), DrawUtil.INK, 2.6)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	# Authentic California Highway 1 Green Spade Detour Signpost on far-left edge!
	var post_x: float = 112.0
	var post_y: float = 676.0
	DrawUtil.draw_shadow(self, Vector2(post_x, post_y + 3.0), 22.0, 7.0)
	DrawUtil.draw_knd_plank(self, Rect2(post_x - 5.0, post_y - 76.0, 10.0, 78.0), 0.6, Color("#8f5d32"), DrawUtil.INK, 2.4, false)
	# Green CA-1 Highway Shield + arrow board
	DrawUtil.draw_crooked_box(self, Rect2(post_x - 36.0, post_y - 98.0, 74.0, 32.0), -1.6, Color("#1f7a4c"), DrawUtil.INK, 2.5)
	draw_string(ThemeDB.fallback_font, Vector2(post_x - 29.0, post_y - 78.0), "CA-1 BIXBY", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fffdf5"))

	if not using_backdrop:
		DrawUtil.draw_radial_glow(self, Vector2(1279, 412), 110.0, 76.0, Color(0.35, 0.90, 1.0, 0.22))
