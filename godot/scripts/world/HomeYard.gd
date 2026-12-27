extends ExplorationRoom

# STAGE 3: LA Suburban Yard, KND Treehouse HQ & Driveway (True 3D Pop-Up Diorama + Rival Curb Sabotage!)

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

	add_event_spot(
		"yard_treehouse_hq",
		Vector2(395.0, 608.0),
		"CLIMB TO TREEHOUSE HQ!",
		Color("#52e068"),
		_on_climb_treehouse,
		true
	)

	add_loot_spot("yard_shed_boxes", Vector2(468.0, 658.0), "RAID 2x4 TREEHOUSE CRATE", "sandbox_treasure", "diorama_3d", "boxes")
	add_loot_spot("yard_mailbox", Vector2(1033.0, 662.0), "CHECK SUBURBAN MAILBOX", "suburban_mailbox", "hotspot", "mailbox")
	add_loot_spot("yard_garage_tape", Vector2(1245.0, 610.0), "SEARCH GARAGE TOOLCHEST", "garage_toolchest", "hotspot", "tape")
	add_loot_spot("yard_cooler", Vector2(1545.0, 616.0), "SHAKE RAD-COLA MACHINE", "garage_soda_flat", "diorama_3d", "cooler")

	add_event_spot(
		"yard_bmx_bike",
		Vector2(720.0, 634.0),
		"RING 90s BMX BIKE BELL",
		Color("#4cc9f0"),
		_on_ring_bmx_bell,
		true
	)

	add_workbench(Vector2(1415.0, 610.0), "GARAGE 2x4 ARMORY", "hotspot")

	add_door(Vector2(605.0, 608.0), "KITCHEN PATIO", "house_interior", "from_back_door")
	add_door(Vector2(944.0, 616.0), "ENTER FRONT DOOR", "house_interior", "from_front_door")
	add_door(Vector2(1142.0, 608.0), "GARAGE DOOR", "house_interior", "from_garage")

	add_npc("dad", "DAD", Vector2(1265.0, 696.0), [
		"Almost ready to roll up the California Coast to the Humboldt Redwoods, kiddo!",
		"Climb your Treehouse HQ for your favorite 90s Relic, and psst—some teenage punk sedan is idling out by our curb on the left!",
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
