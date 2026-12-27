extends ExplorationRoom

# STAGE 7 (PIT STOP #2 INTERIOR): Monterey Chrome Star Diner Interior (True 3D Pop-Up Diorama)

var _jukebox_pulse_timer: float = 0.0

func build_room() -> void:
	room_title = "MONTEREY CHROME STAR DINER"
	stage_bg_key = "diner_interior"
	stage_width = 1440.0
	stage_bg_height = 700.0
	actor_scale = 1.0
	floor_min_x = 110.0
	floor_max_x = 1350.0
	floor_min_y = 540.0
	floor_max_y = 724.0
	floor_surface = "tile"
	room_light_tint = Color(1.0, 0.96, 0.93)

	spawn_points = {
		"default": Vector2(1270.0, 625.0),
		"from_lot": Vector2(1270.0, 625.0)
	}

	add_npc("flo", "FLO", Vector2(755.0, 608.0), [
		"Hey sugar! Welcome to Monterey Bay! Grab a cherry malt shake, Dad's Double Espresso, or a Color-Shift Mood Ring!"
	], "flo", false)

	add_loot_spot("diner_cooler", Vector2(428.0, 552.0), "TAP CHERRY FIZZ FOUNTAIN", "diner_fizz_fountain", "hotspot", "cooler")
	add_loot_spot("diner_takeout", Vector2(965.0, 622.0), "CHECK RED VINYL DINER BOOTH", "diner_takeout_stack", "diorama_3d", "boxes")

	add_event_spot(
		"diner_jukebox_mixtape",
		Vector2(1094.0, 542.0),
		"CRANK 90s JUKEBOX & MIXTAPE",
		Color("#9b5de5"),
		_on_crank_jukebox,
		true
	)

	add_door(Vector2(1344.0, 582.0), "EXIT TO DINER LOT ->", "diner_lot", "from_diner")

func _process(delta: float) -> void:
	super._process(delta)
	if _jukebox_pulse_timer > 0.0:
		_jukebox_pulse_timer = maxf(0.0, _jukebox_pulse_timer - delta)

func _on_crank_jukebox() -> void:
	_jukebox_pulse_timer = 1.0
	if not GameState.is_searched("diner_jukebox"):
		GameState.mark_searched("diner_jukebox")
		AudioSynth.play_pickup()
		GameState.collect_loot_item("diner_jukebox_stash")

	var radio_order: Array[String] = ["surf_spy", "skate_punk", "synth_cruise"]
	var cur_idx: int = radio_order.find(GameState.car_radio_id)
	var next_id: String = radio_order[(cur_idx + 1) % radio_order.size()]
	GameState.car_radio_id = next_id
	GameState.stats_changed.emit()

	var fallback_info: Dictionary = {"name": "99.1 SURF-SPY FM", "desc": "+15% Weak-Spot Crit Damage", "color": Color("#4cc9f0")}
	var info: Dictionary = GameState.CAR_RADIOS.get(next_id, fallback_info)
	var track_name: String = str(info.get("name", "99.1 SURF-SPY FM"))
	var track_buff: String = str(info.get("desc", "+15% Weak-Spot Crit Damage"))
	var track_col: Color = info.get("color", Color("#4cc9f0"))

	AudioSynth.play_craft()
	GameState.toast_requested.emit("♫ WAGON CASSETTE DECK: %s — %s!" % [track_name, track_buff], track_col)
