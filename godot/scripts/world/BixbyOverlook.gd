extends ExplorationRoom

# STAGE 8 (CALIFORNIA LANDMARK DETOUR): Mile 260 • Big Sur & Bixby Creek Bridge Scenic Vista (True 3D Diorama)

var _telescope_gag_index: int = 0
var _telescope_flash: float = 0.0

func build_room() -> void:
	room_title = "MILE 260 • BIXBY CREEK BRIDGE VISTA"
	stage_bg_key = "bixby_overlook"
	stage_width = 1600.0
	stage_bg_height = 740.0
	actor_scale = 0.82
	wagon_sprite_h = 192.0
	floor_min_x = 105.0
	floor_max_x = 1525.0
	floor_min_y = 576.0
	floor_max_y = 748.0
	floor_surface = "concrete"
	room_light_tint = Color(0.99, 0.96, 0.90)

	spawn_points = {
		"default": Vector2(225.0, 668.0),
		"from_gas": Vector2(225.0, 668.0)
	}

	add_door(Vector2(148.0, 696.0), "<- MORRO BAY GAS LOT", "gas_station_lot", "from_bixby")
	add_loot_spot("bixby_driftwood_stash", Vector2(245.0, 628.0), "SCAVENGE HOLLOW CYPRESS LOG", "bixby_driftwood", "diorama_3d", "boxes")
	add_loot_spot("bixby_tourist_stash", Vector2(395.0, 634.0), "RAID VISTA 2x4 SUPPLY CRATE", "bixby_tourist_bin", "diorama_3d", "gizmo")

	add_event_spot(
		"bixby_plaque",
		Vector2(685.0, 598.0),
		"READ BIXBY BRIDGE PLAQUE",
		Color("#ffd23f"),
		_on_read_plaque,
		true
	)

	add_event_spot(
		"bixby_telescope",
		Vector2(1034.0, 606.0),
		"PEER THROUGH BIXBY TELESCOPE",
		Color("#4cc9f0"),
		_on_peer_telescope,
		true
	)

	add_workbench(Vector2(1336.0, 622.0), "BIXBY 2x4 ARMORY BENCH", "hotspot")

	add_npc("dad", "DAD", Vector2(1178.0, 708.0), [
		"Get a load of that view, sport! Bixby Creek Bridge—260 feet above the Pacific surf, built back in 1932!",
		"Take a peek through that brass coin-op telescope by the guardrail—and keep an eye on that shady Rocket Minivan parked at the turnout!",
		"Tinker at the picnic-table 2x4 Armory or hop straight into the WAY-BACK whenever you're ready to roll!"
	], "", true)
	add_wagon(Vector2(1395.0, 742.0))

func _process(delta: float) -> void:
	super._process(delta)
	if _telescope_flash > 0.0:
		_telescope_flash = maxf(0.0, _telescope_flash - delta)

func _on_read_plaque() -> void:
	AudioSynth.play_crit_ping()
	GameState.toast_requested.emit("PLAQUE: 'BIXBY CREEK BRIDGE (1932) — 320-FT CONCRETE OPEN-SPANDREL ARCH ON CA HWY 1'", Color("#ffd23f"))

func _on_peer_telescope() -> void:
	_telescope_flash = 0.9
	if not GameState.completed_events.has("bixby_telescope_convoy"):
		GameState.completed_events["bixby_telescope_convoy"] = true
		AudioSynth.play_charge_ready()
		AudioSynth.play_pickup()
		GameState.add_scrap(4, "SPOTTED CA-1 SCRAP CONVOY!")
		return

	AudioSynth.play_intercept()
	var views: Array[String] = [
		"TELESCOPE VIEW: SEA OTTERS FLOATING IN EMERALD KELP COVES 260 FEET BELOW!",
		"TELESCOPE VIEW: SUNLIGHT GLEAMING OFF BIXBY BRIDGE'S SOARING WHITE CONCRETE ARCH!",
		"TELESCOPE VIEW: PACIFIC GRAY WHALE SPOUTING OFF POINT SUR LIGHTHOUSE!"
	]
	var msg: String = views[_telescope_gag_index % views.size()]
	_telescope_gag_index += 1
	GameState.toast_requested.emit(msg, Color("#4cc9f0"))
