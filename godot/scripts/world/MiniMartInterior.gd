extends ExplorationRoom

# STAGE 5 (PIT STOP #1 INTERIOR): Morro Bay 99c Surf-Mart Interior — 2.5D Side-View Cutaway
# Left: Checkout Counter & Rick ("rick" vendor — 99c Neon Slushies, Scrap Bucket & Cyber-Dino Relic!)
# Center-Right: Soda Cooler ("mart_soda_cooler") & Stockroom Boxes ("mart_stock_boxes")
# Right: Interactive 90s Arcade Cabinet ("PLAY 'GALAXY FINGER '94'" -> pops "mart_arcade_return" + Arcade Minigame!)
#        & Glass Exit Double Doors -> "gas_station_lot"!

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

	# Checkout counter footprint collider on left
	add_wall(Rect2(20.0, 500.0, 445.0, 92.0))

	# RICK standing beside the Checkout Counter & Neon Slushie Machine!
	add_npc("rick", "RICK", Vector2(505.0, 582.0), [
		"Whoa, welcome to Morro Bay 99c Surf-Mart! Coldest neon slushies & freshest duct-tape bundles on Highway 1!"
	], "rick", false)

	# Named 90s Mini-Mart Stashes aligned to painted mini_mart.jpg landmarks!
	add_loot_spot("mart_freezer", Vector2(972.0, 558.0), "RAID SODA COOLER", "mart_soda_cooler", "hotspot", "cooler")
	add_loot_spot("mart_stock", Vector2(1088.0, 560.0), "RAID STOCKROOM BOXES", "mart_stock_boxes", "hotspot", "boxes")

	# Interactive 90s Neon Arcade Cabinet ('GALAXY FINGER '94')!
	add_event_spot(
		"mart_arcade_cabinet",
		Vector2(1210.0, 580.0),
		"PLAY 'GALAXY FINGER '94'",
		Color("#ff477e"),
		_on_play_arcade,
		true
	)

	# Far-Right Glass Exit Double Doors -> Morro Bay Gas Station Lot!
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

	# Graceful fallback when HUD arcade modal isn't open: risk $1 to win $5 or +6 SCRAP!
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

func _draw_hand_inked_stage() -> void:
	var wall_y: float = 482.0

	# 1. Cream Convenience-Store Back Wall with Bold Red/Gold 99c Surf-Mart Racing Stripe!
	DrawUtil.draw_crooked_quad(self,
		Vector2(24, 72), Vector2(1496, 70),
		Vector2(1498, wall_y), Vector2(22, wall_y),
		Color("#f4e8cd"), DrawUtil.INK, 3.6
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(24, 88), Vector2(1496, 86),
		Vector2(1496, 132), Vector2(24, 134),
		Color("#d93b34"), DrawUtil.INK, 2.8
	)
	draw_line(Vector2(24, 136), Vector2(1496, 134), Color("#ffd23f"), 8.0)

	for bx: float in [180.0, 495.0, 880.0]:
		DrawUtil.draw_crooked_box(self, Rect2(bx, 98, 138, 44), -1.8, Color("#ffd23f"), DrawUtil.INK, 2.4)
		draw_string(ThemeDB.fallback_font, Vector2(bx + 14, 126), "SURF SLUSH 99c!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, DrawUtil.INK)

	# 2. 2.5D Perspective Checkered Convenience Store Linoleum Floor!
	DrawUtil.draw_side_checkered_floor(self, 24.0, 1496.0, wall_y, 712.0, Color("#f2ece0"), Color("#d6ccb8"), Color("#9e9482"), 70.0)

	# 3. LEFT: Checkout Counter + Cash Register
	DrawUtil.draw_crooked_box(self, Rect2(104, 184, 246, 126), 1.6, Color("#784d2a"), DrawUtil.INK, 2.8)
	for sy: float in [224.0, 266.0]:
		draw_line(Vector2(108, sy), Vector2(346, sy), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_quad(self,
		Vector2(96, 384), Vector2(388, 382),
		Vector2(392, wall_y), Vector2(92, wall_y),
		Color("#d9483b"), DrawUtil.INK, 3.0
	)
	DrawUtil.draw_knd_plank(self, Rect2(88, 372, 308, 15), 0.6, Color("#f7f1e1"), DrawUtil.INK, 2.8, false)
	DrawUtil.draw_crooked_box(self, Rect2(132, 326, 62, 46), 1.2, Color("#d8d2c2"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(142, 310, 42, 18), 0.8, Color("#2b2d42"), DrawUtil.INK, 2.0)

	# 4. CENTER-LEFT: 3-Flavor Bubbling Neon Slushie Machine & Snack Shelves
	DrawUtil.draw_crooked_box(self, Rect2(418, 378, 168, 104), 1.4, Color("#4a5568"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(428, 344, 148, 36), 1.2, Color("#cfd8df"), DrawUtil.INK, 2.6)
	var slush_cols: Array[Color] = [Color("#ff3b56"), Color("#52e068"), Color("#38c6ff")]
	for i in range(3):
		var tx: float = 436.0 + float(i) * 46.0
		DrawUtil.draw_crooked_box(self, Rect2(tx, 276, 38, 68), 1.0, slush_cols[i], DrawUtil.INK, 2.5)
		DrawUtil.draw_knd_plank(self, Rect2(tx - 2, 266, 42, 12), 0.5, Color("#2b2d42"), DrawUtil.INK, 2.0, false)

	DrawUtil.draw_crooked_box(self, Rect2(604, 214, 162, 268), 1.6, Color("#3d405b"), DrawUtil.INK, 3.0)
	var bag_cols: Array[Color] = [Color("#ff595e"), Color("#ffca3a"), Color("#8ac926"), Color("#1982c4"), Color("#ff9f1c")]
	for row in range(3):
		var sy: float = 292.0 + float(row) * 62.0
		DrawUtil.draw_knd_plank(self, Rect2(606, sy, 158, 9), 0.4, Color("#e5e5e5"), DrawUtil.INK, 2.0, false)
		for c in range(4):
			var bx: float = 616.0 + float(c) * 36.0
			DrawUtil.draw_crooked_box(self, Rect2(bx, sy - 38, 28, 38), 1.4, bag_cols[(row + c) % bag_cols.size()], DrawUtil.INK, 2.0)

	# 5. CENTER-RIGHT: Walk-In Glass Soda Cooler Doors
	DrawUtil.draw_crooked_box(self, Rect2(796, 186, 240, 296), 1.4, Color("#b8c4cc"), DrawUtil.INK, 3.2)
	for d in range(3):
		var dx: float = 806.0 + float(d) * 76.0
		DrawUtil.draw_crooked_box(self, Rect2(dx, 200, 68, 266), 1.0, Color("#a8ebff"), DrawUtil.INK, 2.6)
		for sy: float in [268.0, 336.0, 404.0]:
			draw_line(Vector2(dx + 4, sy), Vector2(dx + 64, sy), Color("#5c6b73"), 2.4)
			DrawUtil.draw_crooked_box(self, Rect2(dx + 12, sy - 32, 18, 32), 0.8, Color("#52e068"), DrawUtil.INK, 1.8)
			DrawUtil.draw_crooked_box(self, Rect2(dx + 38, sy - 34, 18, 34), -0.8, Color("#e63946"), DrawUtil.INK, 1.8)

	# 6. RIGHT: Upright 90s Neon Arcade Cabinet ('GALAXY FINGER '94')
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1152, wall_y), Vector2(1152, 330), Vector2(1164, 274),
		Vector2(1150, 224), Vector2(1258, 222), Vector2(1262, wall_y)
	]), Color("#5a189a"), DrawUtil.INK, 3.2)
	DrawUtil.draw_crooked_box(self, Rect2(1158, 230, 94, 26), 0.8, Color("#ffd23f"), DrawUtil.INK, 2.2)
	var arc_col: Color = Color("#ffd23f") if _arcade_flash_timer > 0.0 else (Color("#4cc9f0") if int(room_time * 8.0) % 2 == 0 else Color("#ff477e"))
	DrawUtil.draw_crooked_box(self, Rect2(1166, 272, 78, 62), 1.0, arc_col, DrawUtil.INK, 2.4)
	DrawUtil.draw_knd_plank(self, Rect2(1150, 342, 110, 14), 0.6, Color("#ff9f1c"), DrawUtil.INK, 2.2, false)
	DrawUtil.draw_crooked_box(self, Rect2(1186, 396, 38, 52), 1.0, Color("#242423"), DrawUtil.INK, 2.2)
	DrawUtil.draw_crooked_box(self, Rect2(1196, 412, 16, 18), 0.6, Color("#ff595e"), DrawUtil.INK, 1.6)

	# 7. FAR RIGHT: Glass Exit Door
	DrawUtil.draw_crooked_quad(self,
		Vector2(1306, 178), Vector2(1414, 176),
		Vector2(1416, wall_y), Vector2(1304, wall_y),
		Color("#f5b971"), DrawUtil.INK, 3.2
	)
	draw_line(Vector2(1305, 330), Vector2(1415, 330), Color("#cfd8df"), 6.0)
	DrawUtil.draw_crooked_quad(self,
		Vector2(1306, 178), Vector2(1414, 176),
		Vector2(1416, wall_y), Vector2(1304, wall_y),
		Color(0, 0, 0, 0), DrawUtil.INK, 3.2
	)

	DrawUtil.draw_knd_plank(self, Rect2(14, 68, 1492, 18), -0.6, Color("#3d2b1f"), DrawUtil.INK, 3.0, true)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		DrawUtil.draw_radial_glow(self, Vector2(972, 515), 145.0, 58.0, Color(0.55, 0.94, 1.0, 0.16))
		DrawUtil.draw_radial_glow(self, Vector2(1210, 518), 105.0, 52.0, Color(0.88, 0.38, 1.0, 0.18))
	if _arcade_flash_timer > 0.0:
		var glow_a: float = 0.24 * (_arcade_flash_timer / 0.85)
		DrawUtil.draw_radial_glow(self, Vector2(1210, 505), 120.0, 74.0, Color(1.0, 0.28, 0.50, glow_a))
