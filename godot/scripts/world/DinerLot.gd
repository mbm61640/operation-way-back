extends ExplorationRoom

# STAGE 6 (PIT STOP #2 EXTERIOR): Mile 345 • Monterey Bay Chrome Star Diner (True 3D Pop-Up Diorama)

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

	add_loot_spot("diner_alley_soda", Vector2(145.0, 626.0), "SHAKE BOARDWALK SODA MACHINE", "diner_soda_kegs", "diorama_3d", "cooler")
	add_loot_spot("diner_alley_boxes", Vector2(335.0, 632.0), "CHECK PATIO DINER BOOTH", "diner_patio_crate", "diorama_3d", "boxes")
	add_loot_spot("diner_patio_tape", Vector2(465.0, 608.0), "GRAB BOARDWALK GAFFER TAPE", "diner_patio_tape", "hotspot", "tape")

	add_workbench(Vector2(1418.0, 622.0), "BOARDWALK 2x4 ARMORY", "hotspot")
	add_door(Vector2(984.0, 608.0), "ENTER CHROME DINER", "diner_interior", "from_lot")
	add_door(Vector2(148.0, 720.0), "NORTH COAST: REDWOOD OUTPOST ->", "redwood_outpost", "default")

	add_npc("dad", "DAD", Vector2(1165.0, 712.0), [
		"Monterey Bay, Mile 345! Go grab a cherry malt from Flo inside—or buy me a Double Espresso for extra weaving speed!",
		"Crank the Wurlitzer Jukebox inside to swap the Station Wagon's highway cassette mixtape!",
		"Spot that timber trailhead sign on the left? You can scout ahead to the Avenue of the Giants Redwood Outpost before our final leg!"
	], "", true)
	add_wagon(Vector2(1425.0, 760.0))
