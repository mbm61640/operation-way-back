extends ExplorationRoom

# STAGE 2: 1990s Family Living Room & Checkered Kitchen — Los Angeles (Panoramic 2.5D Cutaway)
# Left: Bedroom Door, Olive Sofa Cushions ("couch_cushions" -> Sticky Quarters +$3 & Dad's Lost Wagon Keys!), Front Porch Door
# Center: Crooked Oak Interior Archway
# Right: Family Fridge ("kitchen_fridge_fizz"), Mom (Dynamic Wagon-Keys Allowance Quest!),
#        Kitchen Cabinets ("kitchen_pantry"), Junk Drawer ("kitchen_junk_drawer"), Backyard Patio Door & Garage Door!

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

	# Sofa & coffee table footprint collider so player walks smoothly around the coffee table
	add_wall(Rect2(220.0, 525.0, 338.0, 74.0))

	# Living Room Sofa Cushions -> Sticky Quarters (+$3) & Dad's Lost Woodgrain Wagon Keys!
	var sofa_prop: InteractiveProp = add_loot_spot(
		"house_couch_cushions",
		Vector2(410.0, 608.0),
		"SEARCH SOFA CUSHIONS",
		"couch_cushions",
		"hotspot",
		"sofa"
	)
	sofa_prop.interacted.connect(_on_sofa_searched)

	# Searchable Kitchen Stashes aligned to painted house_interior.jpg landmarks!
	add_loot_spot("house_fridge", Vector2(1123.0, 566.0), "RAID THE FRIDGE", "kitchen_fridge_fizz", "hotspot", "fridge")
	add_loot_spot("house_pantry", Vector2(1245.0, 566.0), "SEARCH KITCHEN CABINETS", "kitchen_pantry", "hotspot", "pantry")
	add_loot_spot("house_junk_drawer", Vector2(1378.0, 582.0), "SEARCH JUNK DRAWER", "kitchen_junk_drawer", "hotspot", "drawer")

	# Mom in the Kitchen — offers $10 Road-Trip Allowance Quest for Dad's spare Wagon Keys!
	mom_npc = add_npc("mom", "MOM", Vector2(1045.0, 632.0), [
		"Sweetie, have you seen your father's spare Wagon Keys? Check the living room couch cushions—I'll give you $10 road-trip allowance!",
		"Don't forget to grab fizzy soda from the fridge and check your backyard Treehouse HQ before we leave Los Angeles!"
	])

	if not GameState.completed_events.has("turned_in_keys"):
		if GameState.completed_events.has("found_dad_keys"):
			mom_npc.show_speech("Ooh, you found Dad's spare keys! Talk to me for $10!", 4.8, 1)
		else:
			mom_npc.show_speech("Sweetie, check the sofa cushions for Dad's Wagon Keys!", 4.5, 1)

	# All 4 Connected Doors aligned to house_interior.jpg!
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
		var reward_lines: Array = [
			"Oh thank goodness—Dad's spare woodgrain Wagon Keys were wedged right under the sofa cushions!",
			"Here's your $10 road-trip allowance, sweetie! Spend it on 99c neon slushies, diner cherry shakes, or arcade cabinets!",
			"Before you hop in the Way-Back, climb your backyard Treehouse HQ to pick your favorite 90s Relic for the trip!"
		]
		hud.call("open_dialogue", npc_name, reward_lines)
	elif turned_in:
		var happy_lines: Array = [
			"Have the best California Coast road trip ever, sweetie! Keep your head down if Highway 1 gets wild!",
			"Climb the backyard Treehouse rope ladder for your 90s Relic stash, and use the Garage 2x4 Armory to build your first blaster!"
		]
		hud.call("open_dialogue", npc_name, happy_lines)
	else:
		if mom_npc != null:
			mom_npc.show_speech("Check the olive sofa cushions in the living room!", 4.2, 1)
		var quest_lines: Array = [
			"Sweetie, have you seen your father's spare Wagon Keys? Check the living room couch cushions—I'll give you $10 road-trip allowance!",
			"Also raid the fridge, pantry, and junk drawer for 2x4 scrap before Dad honks the horn off the Station Wagon!"
		]
		hud.call("open_dialogue", npc_name, quest_lines)

func _draw_hand_inked_stage() -> void:
	var wall_y: float = 482.0
	var arch_x: float = 955.0

	# 1. Dual Cutaway Back Walls: Warm Tan Living Room (left) + Retro Mint 90s Kitchen (right)!
	DrawUtil.draw_crooked_quad(self,
		Vector2(24, 72), Vector2(arch_x, 70),
		Vector2(arch_x, wall_y), Vector2(22, wall_y),
		Color("#dec290"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(arch_x, 70), Vector2(1896, 72),
		Vector2(1898, wall_y), Vector2(arch_x, wall_y),
		Color("#98ccb9"), DrawUtil.INK, 3.4
	)
	DrawUtil.draw_knd_plank(self, Rect2(24, wall_y - 16, 1872, 16), 0.4, Color("#f7eed7"), DrawUtil.INK, 2.5, false)

	# 2. Dual 2.5D Floors: Living Room Hardwood Planks -> Kitchen Checkered Linoleum!
	DrawUtil.draw_side_wood_floor(self, 24.0, arch_x, wall_y, 712.0, Color("#bf8952"), Color("#aa7541"), Color("#613d1e"))
	DrawUtil.draw_side_checkered_floor(self, arch_x, 1896.0, wall_y, 712.0, Color("#f4eedc"), Color("#56998a"), Color("#3e6b61"), 68.0)

	# 3. FAR-LEFT: Hallway Door to Kid's Bedroom
	DrawUtil.draw_crooked_quad(self,
		Vector2(92, 178), Vector2(204, 175),
		Vector2(206, wall_y), Vector2(90, wall_y),
		Color("#7a4d28"), DrawUtil.INK, 3.0
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(102, 188), Vector2(194, 186),
		Vector2(196, wall_y), Vector2(100, wall_y),
		Color("#b87d46"), DrawUtil.INK, 2.6
	)
	DrawUtil.draw_ellipse(self, Vector2(180, 336), 6.0, 6.0, Color("#ffd23f"), DrawUtil.INK, 2.0)

	# 4. LIVING ROOM: Framed Redwood Vacation Photos, Floor Lamp, Olive Sofa & Coffee Table
	DrawUtil.draw_crooked_box(self, Rect2(315, 146, 86, 66), 2.2, Color("#f5ebd4"), Color("#6b4423"), 3.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(334, 198), Vector2(358, 158), Vector2(382, 198)
	]), Color("#2d6a4f"), DrawUtil.INK, 2.0)
	DrawUtil.draw_crooked_box(self, Rect2(432, 134, 96, 74), -2.4, Color("#f5ebd4"), Color("#6b4423"), 3.2)
	DrawUtil.draw_ellipse(self, Vector2(480, 172), 24.0, 16.0, Color("#e07a5f"), DrawUtil.INK, 1.8)

	draw_line(Vector2(268, 286), Vector2(272, 480), Color("#5c3d24"), 5.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(246, 288), Vector2(256, 244), Vector2(284, 244), Vector2(294, 288)
	]), Color("#ffe484"), DrawUtil.INK, 2.6)

	DrawUtil.draw_ellipse(self, Vector2(465, 560), 190.0, 42.0, Color("#b55239"), DrawUtil.INK, 2.6)
	DrawUtil.draw_ellipse(self, Vector2(465, 560), 140.0, 29.0, Color("#e6b86a"), DrawUtil.INK, 2.0)

	DrawUtil.draw_crooked_quad(self,
		Vector2(304, 344), Vector2(616, 342),
		Vector2(620, 430), Vector2(300, 430),
		Color("#5f7a46"), DrawUtil.INK, 3.0
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(286, 386), Vector2(634, 386),
		Vector2(630, 482), Vector2(290, 482),
		Color("#749456"), DrawUtil.INK, 3.0
	)
	draw_line(Vector2(404, 350), Vector2(404, 476), DrawUtil.INK, 2.2)
	draw_line(Vector2(516, 350), Vector2(516, 476), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(316, 378), Vector2(354, 366), Vector2(362, 404), Vector2(322, 410)
	]), Color("#ff9f1c"), DrawUtil.INK, 2.2)
	DrawUtil.draw_knd_plank(self, Rect2(382, 452, 156, 12), 0.8, Color("#8c562b"), DrawUtil.INK, 2.5, false)
	draw_line(Vector2(398, 464), Vector2(396, 488), DrawUtil.INK, 4.0)
	draw_line(Vector2(522, 464), Vector2(524, 488), DrawUtil.INK, 4.0)

	# 5. Front Porch Door with Half-Moon Fanlight Glass
	DrawUtil.draw_crooked_quad(self,
		Vector2(704, 174), Vector2(826, 174),
		Vector2(828, wall_y), Vector2(702, wall_y),
		Color("#f5ebd4"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(716, 186), Vector2(814, 186),
		Vector2(816, wall_y), Vector2(714, wall_y),
		Color("#c94038"), DrawUtil.INK, 2.8
	)
	DrawUtil.draw_ellipse(self, Vector2(765, 232), 32.0, 20.0, Color("#8ad6f7"), DrawUtil.INK, 2.4)
	DrawUtil.draw_ellipse(self, Vector2(800, 342), 6.0, 6.0, Color("#ffd23f"), DrawUtil.INK, 2.0)

	# 6. KITCHEN: Family Fridge Covered in Kid Crayon Art
	DrawUtil.draw_crooked_quad(self,
		Vector2(1018, 208), Vector2(1132, 206),
		Vector2(1136, wall_y), Vector2(1016, wall_y),
		Color("#f7f3e6"), DrawUtil.INK, 3.2
	)
	draw_line(Vector2(1018, 304), Vector2(1134, 304), DrawUtil.INK, 2.8)
	draw_line(Vector2(1116, 232), Vector2(1116, 290), Color("#b0bcc4"), 4.0)
	draw_line(Vector2(1116, 322), Vector2(1116, 404), Color("#b0bcc4"), 4.0)
	DrawUtil.draw_crooked_box(self, Rect2(1042, 334, 48, 56), -2.2, Color("#fffdf5"), DrawUtil.INK, 1.8)
	draw_circle(Vector2(1066, 356), 8.0, Color("#ff595e"))
	draw_circle(Vector2(1046, 254), 5.0, Color("#4cc9f0"))
	draw_circle(Vector2(1082, 266), 5.0, Color("#ffd23f"))

	# 7. 90s Kitchen Counter, Sink Window, Stove & Pulled-Out Junk Drawer
	DrawUtil.draw_crooked_box(self, Rect2(1170, 152, 92, 96), 1.6, Color("#c98f55"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(1280, 162, 140, 122), 1.4, Color("#84d4f7"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(1340, 262), 54.0, 24.0, Color("#60ad49"), DrawUtil.INK, 2.0)
	draw_line(Vector2(1350, 162), Vector2(1350, 284), Color("#fffdf5"), 4.0)
	DrawUtil.draw_crooked_box(self, Rect2(1168, 368, 276, 114), 1.4, Color("#c98f55"), DrawUtil.INK, 2.8)
	DrawUtil.draw_knd_plank(self, Rect2(1160, 356, 292, 15), 0.6, Color("#fff9eb"), DrawUtil.INK, 2.8, false)
	DrawUtil.draw_crooked_box(self, Rect2(1306, 376, 68, 26), -1.4, Color("#e0a669"), DrawUtil.INK, 2.6)
	draw_line(Vector2(1350, 356), Vector2(1350, 334), Color("#cfd8df"), 4.0)
	DrawUtil.draw_ellipse(self, Vector2(1218, 344), 16.0, 13.0, Color("#e63946"), DrawUtil.INK, 2.4)

	# 8. Backyard Sliding Glass Patio Door
	DrawUtil.draw_crooked_quad(self,
		Vector2(1472, 174), Vector2(1618, 174),
		Vector2(1620, wall_y), Vector2(1470, wall_y),
		Color("#84d4f7"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1474, 380), Vector2(1616, 380), Vector2(1618, wall_y), Vector2(1472, wall_y)
	]), Color("#6cb84b"), DrawUtil.INK, 2.0)
	DrawUtil.draw_crooked_box(self, Rect2(1504, 240, 56, 48), 1.5, Color("#a86e3b"), DrawUtil.INK, 2.0)
	draw_line(Vector2(1545, 174), Vector2(1545, wall_y), Color("#f5ebd4"), 6.0)
	draw_line(Vector2(1545, 174), Vector2(1545, wall_y), DrawUtil.INK, 2.5)

	# 9. Pantry Alcove Shelving + Far-Right Garage Side Door
	DrawUtil.draw_crooked_quad(self,
		Vector2(1644, 198), Vector2(1728, 196),
		Vector2(1730, wall_y), Vector2(1642, wall_y),
		Color("#4a311d"), DrawUtil.INK, 3.0
	)
	for sy: float in [268.0, 338.0, 408.0]:
		DrawUtil.draw_knd_plank(self, Rect2(1644, sy, 84, 10), 0.8, Color("#b87d46"), DrawUtil.INK, 2.2, false)
		DrawUtil.draw_crooked_box(self, Rect2(1654, sy - 38, 28, 38), 1.2, Color("#ffd23f"), DrawUtil.INK, 2.0)
		DrawUtil.draw_crooked_box(self, Rect2(1688, sy - 34, 30, 34), -1.2, Color("#c89256"), DrawUtil.INK, 2.0)

	DrawUtil.draw_crooked_quad(self,
		Vector2(1756, 182), Vector2(1856, 180),
		Vector2(1858, wall_y), Vector2(1754, wall_y),
		Color("#8d99ae"), DrawUtil.INK, 3.2
	)
	DrawUtil.draw_knd_plank(self, Rect2(1768, 248, 76, 22), 1.8, Color("#ffd23f"), DrawUtil.INK, 2.0, true)
	draw_string(ThemeDB.fallback_font, Vector2(1778, 264), "GARAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, DrawUtil.INK)
	DrawUtil.draw_ellipse(self, Vector2(1772, 342), 6.0, 6.0, Color("#ffd23f"), DrawUtil.INK, 2.0)

	# 10. Crooked Timber Center Archway Column & Ceiling Frame
	DrawUtil.draw_knd_plank(self, Rect2(932, 70, 46, 416), 0.6, Color("#734725"), DrawUtil.INK, 3.2, true)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(860, 70), Vector2(1050, 70), Vector2(978, 152), Vector2(932, 152)
	]), Color("#8c5830"), DrawUtil.INK, 3.0)
	DrawUtil.draw_knd_plank(self, Rect2(14, 68, 1892, 18), -0.6, Color("#5e3a1e"), DrawUtil.INK, 3.0, true)
	DrawUtil.draw_crooked_box(self, Rect2(8, 68, 22, 646), 1.4, Color("#4a301b"), DrawUtil.INK, 3.0)
	DrawUtil.draw_crooked_box(self, Rect2(1890, 68, 22, 646), 1.4, Color("#4a301b"), DrawUtil.INK, 3.0)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		DrawUtil.draw_radial_glow(self, Vector2(270, 320), 140.0, 110.0, Color(1.0, 0.90, 0.50, 0.17))
		DrawUtil.draw_sun_shaft(self, 1474.0, 1616.0, 320.0, 1380.0, 1585.0, 648.0, Color(1.0, 0.96, 0.72, 0.14))
