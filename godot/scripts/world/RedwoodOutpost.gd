extends ExplorationRoom

# STAGE 9 (NORTHERN CALIFORNIA LANDMARK OUTPOST): Mile 560 • Avenue of the Giants & Drive-Thru Redwood (True 3D Diorama)

var _sasquatch_gag_index: int = 0

func build_room() -> void:
	room_title = "MILE 560 • DRIVE-THRU REDWOOD POST"
	stage_bg_key = "redwood_outpost"
	stage_width = 1640.0
	stage_bg_height = 750.0
	actor_scale = 0.82
	wagon_sprite_h = 192.0
	floor_min_x = 105.0
	floor_max_x = 1555.0
	floor_min_y = 582.0
	floor_max_y = 756.0
	floor_surface = "grass"
	room_light_tint = Color(0.95, 0.98, 0.90)

	spawn_points = {
		"default": Vector2(225.0, 682.0),
		"from_diner": Vector2(225.0, 682.0)
	}

	add_door(Vector2(145.0, 706.0), "<- MONTEREY DINER LOT", "diner_lot", "from_redwoods")

	add_event_spot(
		"redwood_drivethru_arch",
		Vector2(370.0, 614.0),
		"CHECK DRIVE-THRU TREE ARCH",
		Color("#52e068"),
		_on_check_drivethru_tree,
		true
	)

	add_loot_spot("redwood_logging_stash", Vector2(722.0, 618.0), "RAID HUMBOLDT 2x4 CRATE", "redwood_logging_box", "diorama_3d", "boxes")
	add_loot_spot("redwood_curio_stash", Vector2(1185.0, 618.0), "SEARCH HOLLOW REDWOOD STUMP", "redwood_curio_bin", "diorama_3d", "gizmo")

	add_event_spot(
		"redwood_sasquatch_statue",
		Vector2(861.0, 614.0),
		"INSPECT SASQUATCH STATUE",
		Color("#ffd23f"),
		_on_inspect_sasquatch,
		true
	)

	add_npc("ranger", "RANGER GUS", Vector2(1012.0, 636.0), [
		"Howdy, trailblazer! Welcome to the Avenue of the Giants Mystery Outpost—stock up on warm cider & logging gears!"
	], "ranger", false)

	add_workbench(Vector2(1426.0, 628.0), "REDWOOD STUMP 2x4 ARMORY", "hotspot")

	add_npc("dad", "DAD", Vector2(1118.0, 726.0), [
		"Three-hundred-foot Humboldt Redwoods, sport! Look at that Drive-Thru Tree—the Station Wagon barely squeezed through!",
		"Grab warm Humboldt Apple Cider from Ranger Gus, and psst—one of Goliath's Escort Logging Semis is idling over in the clearing!",
		"Hop in the WAY-BACK when you're ready for our final northern highway run!"
	], "", true)
	add_wagon(Vector2(1335.0, 748.0))

func _on_check_drivethru_tree() -> void:
	AudioSynth.play_horn(false)
	GameState.toast_requested.emit("CHANDELIER DRIVE-THRU REDWOOD: 315 FT TALL • 21 FT WIDE • DAD SCRAPED ONE WOODGRAIN MIRROR!", Color("#52e068"))

func _on_inspect_sasquatch() -> void:
	if not GameState.completed_events.has("sasquatch_hollow_knot"):
		GameState.completed_events["sasquatch_hollow_knot"] = true
		AudioSynth.play_charge_ready()
		AudioSynth.play_pickup()
		GameState.add_scrap(5, "SASQUATCH HOLLOW KNOT STASH!")
		GameState.add_cash(3, "TOURIST LUCKY QUARTERS!")
		if GameState.grenades < GameState.max_grenades:
			GameState.grenades = mini(GameState.max_grenades, GameState.grenades + 1)
			GameState.stats_changed.emit()
		return

	AudioSynth.play_rummage()
	var gags: Array[String] = [
		"CARVED PLAQUE: '100% AUTHENTIC HUMBOLDT SASQUATCH — DO NOT FEED 99c SLUSHIES!'",
		"SOMEONE CARVED 'K.N.D. SECTOR V WAS HERE '94' INTO HIS BIG CEDAR TOE!",
		"SASQUATCH'S WOODEN GOOGLY EYES SEEM VERY IMPRESSED BY YOUR 2x4 ARSENAL!"
	]
	var msg: String = gags[_sasquatch_gag_index % gags.size()]
	_sasquatch_gag_index += 1
	GameState.toast_requested.emit(msg, Color("#ffd23f"))
