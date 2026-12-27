extends ExplorationRoom

# STAGE 8 (CALIFORNIA LANDMARK DETOUR): Mile 260 • Big Sur & Bixby Creek Bridge Scenic Vista!
# - Yields automatically to res://assets/side_bg/bixby_overlook.jpg if present, OR paints a lush
#   hand-inked Cartoon Network / KND 2.5D Big Sur panorama!
# - Features: Iconic soaring white concrete open-spandrel arch of Bixby Creek Bridge (1932),
#   emerald/golden Santa Lucia cliffs plunging into animated turquoise Pacific whitecaps,
#   twisted Monterey cypress trees, Coin-Op Brass Scenic Telescope (+4 SCRAP convoy spotter!),
#   bixby_driftwood & bixby_tourist_bin stashes, 1932 Bridge Plaque, Tailgate 2x4 Armory Bench,
#   return signpost to Morro Bay Gas Lot, vacation-photo Dad, and idling Station Wagon!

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

	# Far-Left CA-1 South Signpost -> Back to Morro Bay 99c Surf-Gas & Mart!
	add_door(Vector2(148.0, 696.0), "<- MORRO BAY GAS LOT", "gas_station_lot", "from_bixby")

	# Named 90s Big Sur Scenic Turnout Pickups aligned to painted bixby_overlook.jpg landmarks!
	add_loot_spot("bixby_driftwood_stash", Vector2(185.0, 628.0), "SCAVENGE BIG SUR DRIFTWOOD", "bixby_driftwood", "hotspot", "boxes")
	add_loot_spot("bixby_tourist_stash", Vector2(372.0, 634.0), "CHECK VISTA FILM & LENS BIN", "bixby_tourist_bin", "hotspot", "gizmo")

	# 1932 Bixby Creek Bridge Guardrail Overlook Plaque
	add_event_spot(
		"bixby_plaque",
		Vector2(685.0, 598.0),
		"READ BIXBY BRIDGE PLAQUE",
		Color("#ffd23f"),
		_on_read_plaque,
		true
	)

	# Painted Shiny Brass Coin-Op Scenic Telescope overlooking Bixby Creek Bridge & Highway 1!
	add_event_spot(
		"bixby_telescope",
		Vector2(1034.0, 606.0),
		"PEER THROUGH BIXBY TELESCOPE",
		Color("#4cc9f0"),
		_on_peer_telescope,
		true
	)

	# Painted Picnic Table 2x4 Blueprint Workbench under the Monterey Cypress!
	add_workbench(Vector2(1336.0, 622.0), "BIXBY 2x4 ARMORY BENCH", "hotspot")

	# Dad snapping 35mm vacation photos + Idling Wood-Paneled Station Wagon!
	add_npc("dad", "DAD", Vector2(1178.0, 708.0), [
		"Get a load of that view, sport! Bixby Creek Bridge—260 feet above the Pacific surf, built back in 1932!",
		"Take a peek through that brass coin-op telescope by the guardrail—you can see miles up Highway 1!",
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

func _draw_hand_inked_stage() -> void:
	var guardrail_y: float = 528.0
	var cam_x: float = hero.position.x if hero != null else 720.0
	var par: float = (cam_x - 800.0) * 0.11

	# 1. Big Sur Coastal Sky Gradient + Distant Golden Sea Mist & Clouds
	draw_rect(Rect2(0, 66, stage_width, 240), Color("#3b9ed6"), true)
	draw_rect(Rect2(0, 178, stage_width, 128), Color("#7dd3f7"), true)
	draw_rect(Rect2(0, 266, stage_width, 46), Color("#ffe9b3"), true)

	for cx: float in [240.0, 680.0, 1180.0]:
		var px: float = cx - par * 0.55
		DrawUtil.draw_ellipse(self, Vector2(px, 126), 86.0, 22.0, Color(1.0, 0.99, 0.95, 0.88))
		DrawUtil.draw_ellipse(self, Vector2(px + 48.0, 132), 56.0, 17.0, Color(1.0, 0.99, 0.95, 0.82))

	# Distant misty Point Sur headland on horizon
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, 304),
		Vector2(180 - par * 0.4, 272),
		Vector2(375 - par * 0.4, 286),
		Vector2(520 - par * 0.4, 304)
	]), Color("#5f7f94"), Color(0, 0, 0, 0), 0.0)

	# 2. Deep Ultramarine & Glowing Turquoise Big Sur Pacific Ocean (y: 302..528)
	draw_rect(Rect2(0, 302, stage_width, 228), Color("#126782"), true)
	draw_rect(Rect2(0, 368, stage_width, 162), Color("#1b9aaa"), true)
	draw_rect(Rect2(430, 424, 590, 106), Color("#2ec4b6"), true)

	# Jagged offshore Big Sur sea-stacks & crashing foam rings
	for sx: float in [385.0, 675.0, 1015.0]:
		var rx: float = sx - par * 0.65
		DrawUtil.draw_ellipse(self, Vector2(rx, 466), 44.0, 12.0, Color(1.0, 1.0, 1.0, 0.65))
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(rx - 30.0, 466),
			Vector2(rx - 12.0, 424),
			Vector2(rx + 10.0, 418),
			Vector2(rx + 28.0, 466)
		]), Color("#4a3b32"), DrawUtil.INK, 2.4)

	# 3. ICONIC BIXBY CREEK BRIDGE (1932) — Soaring White Open-Spandrel Concrete Arch!
	var bx_off: float = -par * 0.72
	var arch_l: float = 492.0 + bx_off
	var arch_r: float = 968.0 + bx_off
	var deck_y: float = 228.0

	# Left & Right Far Canyon Slopes behind bridge approach viaducts
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, 528),
		Vector2(0, 212),
		Vector2(290 + bx_off, 216),
		Vector2(548 + bx_off, 456),
		Vector2(585 + bx_off, 528)
	]), Color("#4c7c44"), DrawUtil.INK, 3.0)
	# Golden coastal chaparral ridge highlight on left cliff
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(140 + bx_off, 216),
		Vector2(290 + bx_off, 216),
		Vector2(525 + bx_off, 440),
		Vector2(430 + bx_off, 448)
	]), Color("#c89d4c"), DrawUtil.INK, 2.2)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(875 + bx_off, 528),
		Vector2(918 + bx_off, 452),
		Vector2(1175 + bx_off, 214),
		Vector2(stage_width, 198),
		Vector2(stage_width, 528)
	]), Color("#3f6e3a"), DrawUtil.INK, 3.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(936 + bx_off, 444),
		Vector2(1175 + bx_off, 214),
		Vector2(1290 + bx_off, 210),
		Vector2(1045 + bx_off, 462)
	]), Color("#b88b3e"), DrawUtil.INK, 2.2)

	# Approach Viaduct Columns (Left & Right of main pier towers)
	var concrete_main: Color = Color("#f7f4eb")
	var concrete_shad: Color = Color("#d5cfc0")
	for vx: float in [335.0, 382.0, 430.0]:
		var cx_pos: float = vx + bx_off
		DrawUtil.draw_crooked_box(self, Rect2(cx_pos - 5.0, deck_y + 8.0, 10.0, 96.0 + (vx - 335.0) * 0.65), 0.5, concrete_shad, DrawUtil.INK, 2.0)
	for vx: float in [1030.0, 1078.0, 1126.0]:
		var cx_pos: float = vx + bx_off
		DrawUtil.draw_crooked_box(self, Rect2(cx_pos - 5.0, deck_y + 8.0, 10.0, 156.0 - (vx - 1030.0) * 0.65), 0.5, concrete_shad, DrawUtil.INK, 2.0)

	# Parabolic Open-Spandrel Arch Rib + Vertical Spandrel Columns!
	var arch_segs: int = 20
	var outer_pts: PackedVector2Array = PackedVector2Array()
	var inner_pts: PackedVector2Array = PackedVector2Array()
	for i in range(arch_segs + 1):
		var u: float = float(i) / float(arch_segs)
		var ax: float = lerpf(arch_l, arch_r, u)
		var norm: float = (u - 0.5) * 2.0
		var ay_top: float = 246.0 + norm * norm * 194.0
		var thick: float = lerpf(13.0, 24.0, norm * norm)
		outer_pts.append(Vector2(ax, ay_top))
		inner_pts.append(Vector2(ax, ay_top + thick))

		# Open-spandrel vertical support columns rising from arch rib to bridge roadway!
		if i > 0 and i < arch_segs and (i % 2 == 1):
			draw_rect(Rect2(ax - 3.5, deck_y + 8.0, 7.0, maxf(4.0, ay_top - (deck_y + 8.0))), concrete_main, true)
			draw_line(Vector2(ax - 3.5, deck_y + 8.0), Vector2(ax - 3.5, ay_top), DrawUtil.INK, 1.6)
			draw_line(Vector2(ax + 3.5, deck_y + 8.0), Vector2(ax + 3.5, ay_top), DrawUtil.INK, 1.6)

	var arch_poly: PackedVector2Array = PackedVector2Array()
	for p in outer_pts:
		arch_poly.append(p)
	for i in range(inner_pts.size() - 1, -1, -1):
		arch_poly.append(inner_pts[i])
	DrawUtil.draw_poly(self, arch_poly, concrete_main, DrawUtil.INK, 2.8)

	# Twin Art-Deco Concrete Pier Towers framing the main arch span!
	for px_tower: float in [arch_l - 12.0, arch_r - 12.0]:
		DrawUtil.draw_crooked_box(self, Rect2(px_tower, deck_y - 6.0, 24.0, 224.0), 0.8, concrete_main, DrawUtil.INK, 2.8)
		draw_line(Vector2(px_tower + 12.0, deck_y + 4.0), Vector2(px_tower + 12.0, deck_y + 205.0), concrete_shad, 3.0)

	# Continuous Highway 1 Bridge Roadway Deck across Bixby Canyon!
	DrawUtil.draw_knd_plank(self, Rect2(275.0 + bx_off, deck_y, 910.0, 12.0), 0.0, concrete_main, DrawUtil.INK, 2.6, false)
	draw_line(Vector2(278.0 + bx_off, deck_y - 3.0), Vector2(1182.0 + bx_off, deck_y - 3.0), Color("#cfd8df"), 2.2)

	# Tiny animated distant car cruising across Bixby Bridge!
	var car_u: float = fmod(room_time * 0.055, 1.0)
	var tiny_car_x: float = lerpf(320.0 + bx_off, 1130.0 + bx_off, car_u)
	DrawUtil.draw_crooked_box(self, Rect2(tiny_car_x, deck_y - 9.0, 18.0, 8.0), 0.4, Color("#e63946"), DrawUtil.INK, 1.6)

	# 4. Windswept Twisted Monterey Cypress Trees on Left & Right Bluff Promontories!
	# Left Cypress
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(62, guardrail_y), Vector2(88, 345), Vector2(142, 265),
		Vector2(158, 274), Vector2(116, 355), Vector2(104, guardrail_y)
	]), Color("#5c3d28"), DrawUtil.INK, 3.2)
	DrawUtil.draw_ellipse(self, Vector2(138, 256), 96.0, 34.0, Color("#1f5c3a"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(186, 282), 74.0, 26.0, Color("#2d7a4c"), DrawUtil.INK, 2.8)
	DrawUtil.draw_ellipse(self, Vector2(88, 288), 68.0, 25.0, Color("#18472d"), DrawUtil.INK, 2.8)

	# Right Cypress
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1495, guardrail_y), Vector2(1476, 352), Vector2(1428, 272),
		Vector2(1446, 262), Vector2(1504, 346), Vector2(1536, guardrail_y)
	]), Color("#5c3d28"), DrawUtil.INK, 3.2)
	DrawUtil.draw_ellipse(self, Vector2(1445, 254), 92.0, 34.0, Color("#1f5c3a"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(1392, 282), 68.0, 24.0, Color("#2d7a4c"), DrawUtil.INK, 2.8)

	# 5. Walkable Scenic Turnout Gravel Lot & Highway 1 Shoulder (y: 528..806)
	draw_rect(Rect2(0, guardrail_y, stage_width, 284), Color("#c4a77d"), true)
	# Crushed gravel texture bands & asphalt Highway 1 foreground lane
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, 686), Vector2(stage_width, 676),
		Vector2(stage_width, 812), Vector2(0, 812)
	]), Color("#52545e"), DrawUtil.INK, 3.0)
	draw_line(Vector2(0, 762), Vector2(stage_width, 754), Color("#ffd23f"), 4.5)
	draw_line(Vector2(0, 770), Vector2(stage_width, 762), Color("#ffd23f"), 4.5)

	# Weathered Timber & Whitewashed Highway Cliff Guardrail!
	for gx in range(36, int(stage_width), 72):
		DrawUtil.draw_knd_plank(self, Rect2(float(gx), 482.0, 12.0, 52.0), 0.5, Color("#6e4726"), DrawUtil.INK, 2.4, false)
	DrawUtil.draw_knd_plank(self, Rect2(0, 494, stage_width, 15), 0.3, Color("#ebe4d3"), DrawUtil.INK, 2.8, true)

	# 6. Hand-Inked Overlook Landmark Setpieces!
	# Far-Left CA-1 Return Signpost (x = 148)
	DrawUtil.draw_knd_plank(self, Rect2(142, 470, 11, 88), -0.6, Color("#7a4d28"), DrawUtil.INK, 2.5, false)
	DrawUtil.draw_crooked_box(self, Rect2(102, 448, 94, 32), 1.4, Color("#1f7a4c"), DrawUtil.INK, 2.6)
	draw_string(ThemeDB.fallback_font, Vector2(110, 469), "<- CA-1 SOUTH", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#fffdf5"))

	# Big Sur Driftwood & Bridge Rivet Crate (x = 345)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(304, 548), Vector2(368, 522), Vector2(394, 534), Vector2(322, 558)
	]), Color("#a88b6c"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(332, 514, 46, 36), -1.8, Color("#b87d46"), DrawUtil.INK, 2.5)

	# Stone Monument & 1932 Bronze Plaque (x = 495)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(468, 552), Vector2(476, 498), Vector2(516, 496), Vector2(524, 552)
	]), Color("#8d8b84"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(478, 506, 36, 24), 0.8, Color("#b07d3c"), DrawUtil.INK, 2.2)

	# Gleaming Coin-Op Brass Scenic Telescope on Cast-Iron Pedestal (x = 650)!
	DrawUtil.draw_ellipse(self, Vector2(650, 556), 22.0, 7.5, Color("#3a3d45"), DrawUtil.INK, 2.4)
	DrawUtil.draw_knd_plank(self, Rect2(644, 494, 12, 62), 0.0, Color("#4a4e59"), DrawUtil.INK, 2.6, false)
	DrawUtil.draw_crooked_box(self, Rect2(638, 492, 24, 18), 0.8, Color("#6c727f"), DrawUtil.INK, 2.2)
	# Brass twin-barrel scenic viewer angled toward Bixby Bridge!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(632, 482), Vector2(674, 466), Vector2(678, 478), Vector2(636, 492)
	]), Color("#ffd23f"), DrawUtil.INK, 2.6)
	draw_circle(Vector2(676, 472), 6.5, Color("#8fe0ff"))

	# Scenic Vista Redwood Bin & Film Canisters (x = 878)
	DrawUtil.draw_crooked_box(self, Rect2(852, 498, 52, 58), 1.4, Color("#6e4423"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(862, 488, 18, 12), -2.0, Color("#ffd23f"), DrawUtil.INK, 2.0)

	# Portable KND Sawhorse Tailgate 2x4 Armory Bench (x = 1125)
	DrawUtil.draw_crooked_box(self, Rect2(1072, 456, 106, 54), 1.6, Color("#246eb0"), Color("#fffdf5"), 2.2)
	DrawUtil.draw_knd_plank(self, Rect2(1058, 510, 136, 13), -1.0, Color("#c78e52"), DrawUtil.INK, 2.8, true)
	draw_line(Vector2(1074, 523), Vector2(1066, 566), Color("#8f5c30"), 6.0)
	draw_line(Vector2(1176, 523), Vector2(1184, 566), Color("#8f5c30"), 6.0)
	DrawUtil.draw_crooked_box(self, Rect2(1074, 496, 20, 14), 0.8, Color("#e63946"), DrawUtil.INK, 2.0)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		# Animated foaming whitecap Pacific waves rolling into Bixby Cove!
		for i in range(6):
			var wx: float = 110.0 + float(i) * 245.0 + sin(room_time * 1.5 + float(i) * 1.3) * 22.0
			var wy: float = 492.0 + float(i % 2) * 16.0
			var wa: float = 0.45 + 0.25 * sin(room_time * 2.4 + float(i))
			draw_line(Vector2(wx, wy), Vector2(wx + 88.0, wy - 3.0), Color(1.0, 1.0, 1.0, wa), 3.4)

	# Soaring Big Sur coastal seagulls gliding across the canyon!
	for g in range(3):
		var gx: float = fmod(180.0 + room_time * (28.0 + float(g) * 9.0) + float(g) * 430.0, stage_width - 120.0) + 60.0
		var gy: float = 148.0 + float(g) * 34.0 + sin(room_time * 2.2 + float(g) * 1.9) * 10.0
		var wing: float = sin(room_time * 6.5 + float(g) * 2.1) * 6.0
		draw_line(Vector2(gx - 11.0, gy - wing), Vector2(gx, gy), DrawUtil.INK, 2.2)
		draw_line(Vector2(gx, gy), Vector2(gx + 11.0, gy - wing), DrawUtil.INK, 2.2)

	if _telescope_flash > 0.0:
		var ga: float = 0.26 * (_telescope_flash / 0.9)
		DrawUtil.draw_radial_glow(self, Vector2(650, 500), 95.0, 62.0, Color(0.30, 0.85, 1.0, ga))
