extends ExplorationRoom

# STAGE 2: 1990s Family Living Room & Checkered Kitchen — Los Angeles (True 3D Pop-Up Diorama)

var mom_npc: NpcCharacter = null

func build_room() -> void:
	room_title = "FAMILY LIVING ROOM & KITCHEN — LOS ANGELES"
	stage_bg_key = "house_interior"
	stage_width = 1640.0
	stage_bg_height = 760.0
	actor_scale = 0.96
	floor_min_x = 95.0
	floor_max_x = 1545.0
	floor_min_y = 554.0
	floor_max_y = 770.0
	floor_surface = "wood"
	room_light_tint = Color(1.0, 0.97, 0.92)

	spawn_points = {
		"default": Vector2(165.0, 620.0),
		"from_bedroom": Vector2(165.0, 620.0),
		"from_front_door": Vector2(672.0, 608.0),
		"from_back_door": Vector2(943.0, 608.0),
		"from_garage": Vector2(1475.0, 640.0)
	}

	var sofa_prop: InteractiveProp = add_loot_spot(
		"house_couch_cushions",
		Vector2(410.0, 618.0),
		"SEARCH COFFEE TABLE & CUSHIONS",
		"couch_cushions",
		"diorama_3d",
		"sofa"
	)
	sofa_prop.interacted.connect(_on_sofa_searched)

	add_loot_spot("house_fridge", Vector2(1123.0, 566.0), "RAID THE FRIDGE", "kitchen_fridge_fizz", "hotspot", "fridge")
	add_loot_spot("house_pantry", Vector2(1245.0, 566.0), "SEARCH KITCHEN CABINETS", "kitchen_pantry", "hotspot", "pantry")
	add_loot_spot("house_junk_drawer", Vector2(1378.0, 582.0), "SEARCH JUNK DRAWER", "kitchen_junk_drawer", "hotspot", "drawer")

	mom_npc = add_npc("mom", "MOM", Vector2(1045.0, 632.0), [
		"Sweetie, have you seen your father's spare Wagon Keys? Check the living room table & cushions—I'll give you $10 road-trip allowance!",
		"Don't forget to grab fizzy soda from the fridge and check your backyard Treehouse HQ before we leave Los Angeles!"
	])

	if not GameState.completed_events.has("turned_in_keys"):
		if GameState.completed_events.has("found_dad_keys"):
			mom_npc.show_speech("Ooh, you found Dad's spare keys! Talk to me for $10!", 4.8, 1)
		else:
			mom_npc.show_speech("Sweetie, check the sofa & table for Dad's Wagon Keys!", 4.5, 1)

	add_door(Vector2(126.0, 560.0), "<- KID'S BEDROOM", "kid_bedroom", "from_hallway")
	add_door(Vector2(672.0, 560.0), "FRONT PORCH (YARD)", "home_yard", "from_front_door")
	add_door(Vector2(943.0, 560.0), "BACKYARD PATIO", "home_yard", "from_back_door")
	add_door(Vector2(1536.0, 612.0), "TO GARAGE ->", "home_yard", "from_garage")

func _on_sofa_searched(_prop: InteractiveProp, _player: Node) -> void:
	if mom_npc != null and not GameState.completed_events.has("turned_in_keys"):
		mom_npc.show_speech("You found Dad's Wagon Keys!! Come get your $10 allowance!", 5.2, 1)

func _on_npc_talked(npc_id: String, npc_name: String, lines: Array) -> void:
	if npc_id != "mom":
		super._on_npc_talked(npc_id, npc_name, lines)
		return

	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud == null or not hud.has_method("open_dialogue"):
		return

	var found_keys: bool = GameState.completed_events.has("found_dad_keys")
	var turned_in: bool = GameState.completed_events.has("turned_in_keys")

	if found_keys and not turned_in:
		GameState.completed_events["turned_in_keys"] = true
		GameState.add_cash(10, "MOM'S KEY REWARD!")
		if GameState.hearts < GameState.max_hearts:
			GameState.hearts = mini(GameState.max_hearts, GameState.hearts + 1)
			GameState.stats_changed.emit()
		AudioSynth.play_pickup()
		if mom_npc != null:
			mom_npc.show_speech("My little lifesaver! Spend that $10 wisely on the coast!", 4.8, 1)
		hud.call("open_dialogue", npc_name, [
			"Oh thank goodness—Dad's spare woodgrain Wagon Keys were right by the sofa!",
			"Here's your $10 road-trip allowance, sweetie! Spend it on 99c neon slushies, diner shakes, or arcade cabinets!",
			"Before you hop in the Way-Back, climb your backyard Treehouse HQ for your 90s Relic—and watch out for that punk car idling by our curb!"
		])
	elif turned_in:
		hud.call("open_dialogue", npc_name, [
			"Have the best California Coast road trip ever, sweetie! Keep your head down if Highway 1 gets wild!",
			"Climb the backyard Treehouse rope ladder for your 90s Relic stash, and use the Garage 2x4 Armory to build your first blaster!"
		])
	else:
		if mom_npc != null:
			mom_npc.show_speech("Check the living room table & cushions!", 4.2, 1)
		hud.call("open_dialogue", npc_name, [
			"Sweetie, have you seen your father's spare Wagon Keys? Check the living room table & cushions—I'll give you $10 road-trip allowance!",
			"Also raid the fridge, pantry, and junk drawer for 2x4 scrap before Dad honks the horn off the Station Wagon!"
		])
