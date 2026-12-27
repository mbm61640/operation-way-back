extends ExplorationRoom

# STAGE 4 (PIT STOP #1 EXTERIOR): Mile 195 • Morro Bay 99c Surf-Gas & Mart (True 3D Pop-Up Diorama)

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

	add_loot_spot("gas_alley_tape", Vector2(205.0, 585.0), "RUMMAGE SURF-GAS DUMPSTER", "gas_dumpster", "hotspot", "tape")
	add_loot_spot("gas_ice_chest", Vector2(558.0, 618.0), "RAID 2x4 CONTRABAND CRATE", "gas_ice_chest", "diorama_3d", "cooler")
	add_loot_spot("gas_island_boxes", Vector2(935.0, 652.0), "SEARCH RETRO FUEL PUMP ISLAND", "gas_fuel_island", "diorama_3d", "boxes")
	add_loot_spot("gas_bay_tape", Vector2(1418.0, 582.0), "RAID MECHANIC TOOLBOX", "gas_mechanic_box", "hotspot", "tape")

	add_workbench(Vector2(1279.0, 580.0), "SERVICE BAY 2x4 ARMORY", "hotspot")
	add_door(Vector2(751.0, 584.0), "ENTER 99c SURF-MART", "mini_mart", "from_lot")
	add_door(Vector2(145.0, 685.0), "SCENIC TURNOUT: BIXBY BRIDGE ->", "bixby_overlook", "default")

	add_npc("dad", "DAD", Vector2(1095.0, 706.0), [
		"Morro Bay, Mile 195! Smell that Central Coast salt air! Grab a 99c neon slushie inside Rick's Surf-Mart!",
		"You can bolt new blueprints onto your 2x4 guns right over in the open Service Bay Armory—and watch that Patrol Cruiser parked out left!",
		"Check out that green CA-1 Highway Signpost on the far left if you want to scout Bixby Creek Bridge!"
	], "", true)
	add_wagon(Vector2(1425.0, 752.0))
