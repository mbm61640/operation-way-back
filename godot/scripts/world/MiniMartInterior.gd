extends ExplorationRoom

# STAGE 5 (PIT STOP #1 INTERIOR): Morro Bay 99c Surf-Mart Interior (True 3D Pop-Up Diorama)

var _arcade_flash_timer: float = 0.0

func build_room() -> void:
	room_title = "MORRO BAY 99c SURF-MART INTERIOR"
	stage_bg_key = "mini_mart"
	stage_width = 1440.0
	stage_bg_height = 700.0
	actor_scale = 1.0
	floor_min_x = 120.0
	floor_max_x = 1355.0
	floor_min_y = 552.0
	floor_max_y = 724.0
	floor_surface = "tile"
	room_light_tint = Color(0.95, 0.98, 1.0)

	spawn_points = {
		"default": Vector2(1275.0, 625.0),
		"from_lot": Vector2(1275.0, 625.0)
	}

	add_npc("rick", "RICK", Vector2(505.0, 582.0), [
		"Whoa, welcome to Morro Bay 99c Surf-Mart! Coldest neon slushies & freshest duct-tape bundles on Highway 1!"
	], "rick", false)

	add_loot_spot("mart_freezer", Vector2(885.0, 586.0), "SHAKE RAD-COLA VENDING MACHINE", "mart_soda_cooler", "diorama_3d", "cooler")
	add_loot_spot("mart_stock", Vector2(1075.0, 582.0), "RAID STOCKROOM 2x4 CRATE", "mart_stock_boxes", "diorama_3d", "boxes")

	add_event_spot(
		"mart_arcade_cabinet",
		Vector2(1210.0, 580.0),
		"PLAY 'GALAXY FINGER '94'",
		Color("#ff477e"),
		_on_play_arcade,
		true
	)

	add_door(Vector2(1346.0, 592.0), "EXIT TO GAS LOT ->", "gas_station_lot", "from_mart")

func _process(delta: float) -> void:
	super._process(delta)
	if _arcade_flash_timer > 0.0:
		_arcade_flash_timer = maxf(0.0, _arcade_flash_timer - delta)

func _on_play_arcade() -> void:
	_arcade_flash_timer = 0.85
	var first_pop: bool = false
	if not GameState.is_searched("mart_arcade"):
		GameState.mark_searched("mart_arcade")
		first_pop = true
		AudioSynth.play_pickup()
		GameState.collect_loot_item("mart_arcade_return")

	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_arcade_minigame"):
		hud.call("open_arcade_minigame")
		return

	if first_pop:
		AudioSynth.play_charge_ready()
		GameState.toast_requested.emit("COIN SLOT POPPED! PRESS [E] AGAIN TO INSERT $1 & PLAY GALAXY FINGER '94!", Color("#ff477e"))
		return

	if not GameState.spend_cash(1):
		AudioSynth.play_empty()
		GameState.toast_requested.emit("INSERT COIN: NEED $1 ALLOWANCE TO PLAY 'GALAXY FINGER '94'!", Color("#ff595e"))
		return

	GameState.completed_events["arcade_played"] = true
	var roll: float = randf()
	if roll < 0.36:
		AudioSynth.play_charge_ready()
		GameState.add_cash(5, "GALAXY FINGER JACKPOT!")
	elif roll < 0.72:
		AudioSynth.play_craft()
		GameState.add_scrap(6, "ARCADE TICKET PRIZE!")
	else:
		AudioSynth.play_damage_thud()
		GameState.toast_requested.emit("MOTHERSHIP ZAP ON WAVE 9! SO CLOSE — INSERT $1 TO REMATCH!", Color("#ff477e"))
