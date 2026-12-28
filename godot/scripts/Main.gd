extends Node2D

# Root Scene for OPERATION: WAY-BACK! (Godot 4.8 Native Exploration Vertical Slice)
# Boots directly into your messy 1990s Kid's Bedroom with full walkable interiors,
# zoomed-in Camera2D, modular 4-way animated puppet rigs, and pit-stop travel!

func _ready() -> void:
	PropSpriteLoader.prewarm_animation_frames()
	var world_root := Node.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	var hud := ExplorationHUD.new()
	hud.name = "ExplorationHUD"
	add_child(hud)

	SceneManager.setup(world_root)
	SceneManager.goto_room("kid_bedroom", "default", true)

	var uargs := OS.get_cmdline_user_args()
	if "--smoke-capture" in uargs:
		_run_smoke_capture()
	elif "--action-test" in uargs:
		_run_action_test()
	elif "--movie-explore" in uargs:
		_run_movie_explore()
	elif "--movie-combat" in uargs:
		_run_movie_combat()

func _sim_action(action_name: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action_name)
	else:
		Input.action_release(action_name)

func _run_movie_explore() -> void:
	# 1. 3D Bedroom Diorama: Walk left toward 3D Toy Chest, rummage & collect bouncing RigidBody3D loot!
	await get_tree().process_frame
	await get_tree().process_frame
	_sim_action("move_left", true)
	for _i in range(42):
		await get_tree().physics_frame
	_sim_action("move_left", false)
	for _i in range(4):
		await get_tree().physics_frame
	var h1 = SceneManager._current_room.get("hero") if SceneManager._current_room != null else null
	if h1 != null and h1.get("nearest_interactable") != null:
		h1.rig.trigger_pickup_bounce()
		h1.nearest_interactable.trigger_interact(h1)
	else:
		for node in get_tree().get_nodes_in_group("interactables"):
			if node.get("prop_id") == "bed_toy_chest" and node.has_method("trigger_interact"):
				node.trigger_interact(h1)
				break
	# Walk slightly right & forward in 3D Z-depth as physics tokens bounce and magnetize into backpack!
	_sim_action("move_right", true)
	_sim_action("move_down", true)
	for _i in range(40):
		await get_tree().physics_frame
	_sim_action("move_right", false)
	_sim_action("move_down", false)
	for _i in range(18):
		await get_tree().physics_frame

	# 2. 3D Suburban Yard & Driveway Diorama: Walk right behind foreground Picket Fence & Tire Swing up to Rival Sedan, sabotage its tire center-screen, then walk to Dad & Wagon!
	SceneManager.goto_room("home_yard", "from_back_door", true)
	for _i in range(4):
		await get_tree().physics_frame
	_sim_action("move_right", true)
	_sim_action("move_down", true)
	for _i in range(42):
		await get_tree().physics_frame
	_sim_action("move_right", false)
	_sim_action("move_down", false)
	var h2 = SceneManager._current_room.get("hero") if SceneManager._current_room != null else null
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.get("prop_kind") == "sabotage_vehicle" and node.has_method("trigger_interact"):
			if h2 != null and h2.get("rig") != null:
				h2.rig.trigger_pickup_bounce()
			node.trigger_interact(h2)
			break
	for _i in range(30):
		await get_tree().physics_frame
	_sim_action("move_right", true)
	for _i in range(72):
		await get_tree().physics_frame
	_sim_action("move_right", false)

func _run_movie_combat() -> void:
	GameState.unlock_leg_rewards(0)
	GameState.unlock_leg_rewards(1)
	GameState.finger_level = 2
	GameState.grant_relic("pog_slammer")
	GameState.crafted_weapon = GameState.assemble_weapon("tube_cannon", "mentos_fizz", "scope_tube")
	GameState.secondary_weapon = GameState.assemble_weapon("tp_sniper", "jawbreaker_slug", "walkman_amp")
	GameState.next_leg_sabotage = {"blown_tire": true, "jammed_turret": true, "target_label": "BIG SUR RIVAL"}
	GameState.current_leg_index = 1
	GameState.selected_route_branch = "A"
	SceneManager.goto_room("highway_leg", "default", true)
	await get_tree().process_frame
	await get_tree().process_frame
	if SceneManager._current_room != null:
		SceneManager._current_room.set("active_slot", 1)
		SceneManager._current_room.set("autopilot_demo", true)

func _run_smoke_capture() -> void:
	var out_dir := "C:/Users/mattb/.gemini/antigravity/brain/317a7a6a-79fc-4016-a153-37ad298cf501/scratch"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var hud := get_node_or_null("ExplorationHUD")
	var rooms := [
		["kid_bedroom", "default"],
		["house_interior", "from_bedroom"],
		["home_yard", "from_front_door"],
		["gas_station_lot", "default"],
		["mini_mart", "from_lot"],
		["bixby_overlook", "default"],
		["diner_lot", "default"],
		["diner_interior", "from_lot"],
		["redwood_outpost", "default"]
	]
	for idx in range(rooms.size()):
		var r: Array = rooms[idx]
		SceneManager.goto_room(r[0], r[1], true)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		if img:
			img.save_png("%s/godot_%s.png" % [out_dir, r[0]])
		print("SMOKE_OK: ", r[0])

		if r[0] == "kid_bedroom" and SceneManager._current_room != null:
			var hero_node = SceneManager._current_room.get("hero")
			if hero_node != null and hero_node.get("rig") != null:
				hero_node.set_physics_process(false)
				for _step in range(7):
					hero_node.rig.set_motion(Vector2(295.0, 0.0), 0.055)
				await get_tree().process_frame
				await get_tree().process_frame
				var w_img := get_viewport().get_texture().get_image()
				if w_img:
					w_img.save_png("%s/godot_kid_walking.png" % out_dir)
				hero_node.set_physics_process(true)
				print("SMOKE_OK: kid_walking")

	# Capture V2 Overhauled Menus (2x4 Armory Wizard Steps 1..4 + Road Bombs, California Atlas, Treehouse Relic Picker)
	if hud != null:
		GameState.scrap = 18
		GameState.cash = 14
		if hud.has_method("open_forge"):
			hud.open_forge(false)
			for _i in range(3):
				await get_tree().process_frame
			var a_img := get_viewport().get_texture().get_image()
			if a_img:
				a_img.save_png("%s/godot_armory_wizard.png" % out_dir)
			var wiz_node: Node = null
			var mc = hud.get("modal_content")
			if mc is Node and (mc as Node).get_child_count() > 0:
				wiz_node = (mc as Node).get_child(0)
			if wiz_node != null and wiz_node.has_method("set_wizard_step"):
				wiz_node.call("set_wizard_step", 2)
				for _i in range(3):
					await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/godot_armory_step2_ammo.png" % out_dir)

				wiz_node.set("_sel_gadget", "scope_tube")
				wiz_node.call("set_wizard_step", 3)
				for _i in range(3):
					await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/godot_armory_step3_mod.png" % out_dir)

				wiz_node.call("set_wizard_step", 4)
				for _i in range(3):
					await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/godot_armory_step4_review.png" % out_dir)

				wiz_node.call("set_armory_mode", "bombs")
				for _i in range(3):
					await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png("%s/godot_armory_bombs.png" % out_dir)
			print("SMOKE_OK: armory_wizard")
			hud.close_modal()

		if hud.has_method("open_roadtrip_map"):
			hud.open_roadtrip_map()
			await get_tree().process_frame
			await get_tree().process_frame
			await get_tree().process_frame
			var m_img := get_viewport().get_texture().get_image()
			if m_img:
				m_img.save_png("%s/godot_california_map.png" % out_dir)
			print("SMOKE_OK: california_map")
			hud.close_modal()

		if hud.has_method("open_relic_picker"):
			hud.open_relic_picker()
			await get_tree().process_frame
			await get_tree().process_frame
			var r_img := get_viewport().get_texture().get_image()
			if r_img:
				r_img.save_png("%s/godot_relic_picker.png" % out_dir)
			print("SMOKE_OK: relic_picker")
			hud.close_modal()

	# Capture Curved California Highway Landmarks (Bixby Bridge, Golden Gate, Goliath Final Boss)
	GameState.crafted_weapon = GameState.assemble_weapon("tube_cannon", "mentos_fizz", "scope_tube")
	GameState.secondary_weapon = GameState.assemble_weapon("band_gatling", "static_zapper", "walkman_amp")
	GameState.current_leg_index = 1
	GameState.selected_route_branch = "A"
	SceneManager.goto_room("highway_leg", "default", true)
	await get_tree().process_frame
	if SceneManager._current_room != null:
		SceneManager._current_room.set("leg_time", 24.0)
		SceneManager._current_room.set("road_curve", 0.88)
		SceneManager._current_room.set("intro_banner", {})
	for _i in range(4):
		await get_tree().process_frame
	var bix_img := get_viewport().get_texture().get_image()
	if bix_img:
		bix_img.save_png("%s/godot_highway_bixby.png" % out_dir)
	print("SMOKE_OK: highway_bixby")

	GameState.current_leg_index = 2
	GameState.selected_route_branch = "A"
	SceneManager.goto_room("highway_leg", "default", true)
	await get_tree().process_frame
	if SceneManager._current_room != null:
		SceneManager._current_room.set("leg_time", 10.0)
		SceneManager._current_room.set("road_curve", -0.82)
		SceneManager._current_room.set("intro_banner", {})
	for _i in range(4):
		await get_tree().process_frame
	var gg_img := get_viewport().get_texture().get_image()
	if gg_img:
		gg_img.save_png("%s/godot_highway_goldengate.png" % out_dir)
	print("SMOKE_OK: highway_goldengate")

	if SceneManager._current_room != null:
		SceneManager._current_room.set("leg_time", 36.0)
		SceneManager._current_room.set("road_curve", 0.52)
	for _i in range(6):
		await get_tree().process_frame
	if SceneManager._current_room != null:
		SceneManager._current_room.set("intro_banner", {})
	await get_tree().process_frame
	await get_tree().process_frame
	var boss_img := get_viewport().get_texture().get_image()
	if boss_img:
		boss_img.save_png("%s/godot_highway_goliath_boss.png" % out_dir)
	print("SMOKE_OK: highway_goliath_boss")

	get_tree().quit(0)

func _run_action_test() -> void:
	var art_dir := "C:/Users/mattb/.gemini/antigravity/brain/317a7a6a-79fc-4016-a153-37ad298cf501"
	var hud := get_node_or_null("ExplorationHUD")

	# 1. Test Scavenging Consolidation + Comic Found-Item Card + Mom Quest Flag in HouseInterior
	SceneManager.goto_room("house_interior", "from_front_door", true)
	for _i in range(3):
		await get_tree().process_frame
	var s_before: int = GameState.scrap
	var c_before: int = GameState.cash
	for node in get_tree().get_nodes_in_group("interactables"):
		if node.get("loot_id") == "couch_cushions" and node.has_method("trigger_interact"):
			node.trigger_interact(SceneManager._current_room.get("hero"))
			break
	for _i in range(4):
		await get_tree().process_frame
	print("TEST_ASSERT loot_consolidation: scrap ", s_before, "->", GameState.scrap, " cash ", c_before, "->", GameState.cash, " keys=", GameState.completed_events.has("found_dad_keys"))
	get_viewport().get_texture().get_image().save_png("%s/v2_live_03_house_loot_card.png" % art_dir)

	# 2. Test Flo's Illustrated Diner Counter Shop
	SceneManager.goto_room("diner_interior", "from_lot", true)
	for _i in range(3):
		await get_tree().process_frame
	GameState.cash = 16
	GameState.scrap = 24
	if hud != null and hud.has_method("open_vendor"):
		hud.open_vendor("flo", "FLO", "Hey sugar! Grab a stool—best milkshakes & cherry floats on the Monterey coast!")
		for _i in range(3):
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/v2_live_07_flo_diner_shop.png" % art_dir)
		hud.close_modal()

	# 3. Test Unlocking Blueprints & Forging Dual 2x4 Weapons
	GameState.unlock_leg_rewards(0)
	GameState.unlock_leg_rewards(1)
	GameState.grant_relic("pog_slammer")
	var primary_gun: Dictionary = GameState.assemble_weapon("tube_cannon", "mentos_fizz", "scope_tube")
	var firework_gun: Dictionary = GameState.assemble_weapon("roman_launcher", "pop_rocks", "walkman_amp")
	GameState.equip_crafted_weapon(primary_gun, 0)
	GameState.equip_crafted_weapon(firework_gun, 1)
	print("TEST_ASSERT dual_loadout: slot2=", GameState.crafted_weapon.get("name"), " slot3=", GameState.secondary_weapon.get("name"))

	# 4. Test Live Curved Bixby Creek Bridge Combat
	GameState.current_leg_index = 1
	GameState.selected_route_branch = "A"
	SceneManager.goto_room("highway_leg", "default", true)
	await get_tree().process_frame
	var hwy = SceneManager._current_room
	if hwy != null:
		hwy.set("leg_time", 23.5)
		hwy.set("road_curve", 0.92)
		hwy.set("active_slot", 2)
		hwy.set("intro_banner", {})
		for _i in range(6):
			await get_tree().process_frame
		var ens: Array = hwy.get("enemies")
		if not ens.is_empty():
			var e0: Dictionary = ens[0]
			hwy.set("mouse_pos", Vector2(float(e0["weak_x"]), float(e0["weak_y"])))
		hwy.set("lmb_held", true)
		await get_tree().process_frame
		hwy.set("lmb_held", false)
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/v2_live_10_bixby_combat.png" % art_dir)
		print("TEST_ASSERT bixby_combat: enemies=", ens.size(), " mile=", hwy.get("current_mile"))

	# 5. Test Live Golden Gate Bridge Combat with Roman-Candle Firework Pod (Slot 3!)
	GameState.current_leg_index = 2
	GameState.selected_route_branch = "A"
	SceneManager.goto_room("highway_leg", "default", true)
	await get_tree().process_frame
	hwy = SceneManager._current_room
	if hwy != null:
		hwy.set("leg_time", 10.5)
		hwy.set("road_curve", -0.85)
		hwy.set("active_slot", 3)
		hwy.set("intro_banner", {})
		for _i in range(6):
			await get_tree().process_frame
		var ens2: Array = hwy.get("enemies")
		if not ens2.is_empty():
			var e1: Dictionary = ens2[0]
			hwy.set("mouse_pos", Vector2(float(e1["weak_x"]), float(e1["weak_y"])))
		hwy.set("lmb_held", true)
		await get_tree().process_frame
		hwy.set("lmb_held", false)
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/v2_live_11_goldengate_combat.png" % art_dir)
		print("TEST_ASSERT goldengate_combat: slot=3 mile=", hwy.get("current_mile"))

	# 6. Test Live GOLIATH MK-IV Phase 2 (Left Buzzsaw Arm Shattered + Sky-Crane Reactor Extended + Rolling Log!)
	if hwy != null:
		hwy.set("leg_time", 36.5)
		hwy.set("road_curve", 0.62)
		for _i in range(8):
			await get_tree().process_frame
		var b_dict: Dictionary = hwy.get("boss")
		if not b_dict.is_empty():
			b_dict["left_arm_hp"] = 0.0
			b_dict["left_arm_alive"] = false
			b_dict["hp"] = 890.0
			b_dict["phase"] = 2
			b_dict["crane_ext"] = 1.0
			b_dict["depth"] = 0.54
			b_dict["log_timer"] = 0.02
			hwy.set("boss", b_dict)
		hwy.set("intro_banner", {})
		for _i in range(5):
			await get_tree().process_frame
		b_dict = hwy.get("boss")
		if not b_dict.is_empty():
			hwy.set("mouse_pos", b_dict.get("core_pos", Vector2(640.0, 260.0)))
		hwy.set("lmb_held", true)
		await get_tree().process_frame
		hwy.set("lmb_held", false)
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/v2_live_12_goliath_phase2.png" % art_dir)
		print("TEST_ASSERT goliath_phase2: hp=", b_dict.get("hp"), " phase=", b_dict.get("phase"), " left_arm_alive=", b_dict.get("left_arm_alive"))

	get_tree().quit(0)
