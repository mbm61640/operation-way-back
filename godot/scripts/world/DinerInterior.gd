extends ExplorationRoom

# STAGE 7 (PIT STOP #2 INTERIOR): Monterey Chrome Star Diner Interior — 2.5D Side-View Cutaway
# Left: Red Tufted Vinyl Booths & Monterey Ocean-View Chrome Windows
# Center: Cherry Fizz Fountain ("diner_fizz_fountain"), Roller-Skating Flo ("flo" vendor),
#         and Takeout Cartons ("diner_takeout_stack")
# Right: Glowing 90s Wurlitzer Jukebox ("diner_jukebox_stash" + Station Wagon Mixtape Selector!)
#        & Chrome Exit Door -> "diner_lot"!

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

	# Left red booths & center bar-stools colliders so player & Flo glide cleanly in front
	add_wall(Rect2(0.0, 490.0, 385.0, 78.0))
	add_wall(Rect2(488.0, 495.0, 520.0, 82.0))

	# FLO skating in front of the gleaming chrome diner counter!
	add_npc("flo", "FLO", Vector2(755.0, 608.0), [
		"Hey sugar! Welcome to Monterey Bay! Grab a cherry malt shake, Dad's Double Espresso, or a Color-Shift Mood Ring!"
	], "flo", false)

	# Named 90s Diner Stashes aligned to painted diner_interior.jpg landmarks!
	add_loot_spot("diner_cooler", Vector2(428.0, 552.0), "TAP CHERRY FIZZ FOUNTAIN", "diner_fizz_fountain", "hotspot", "cooler")
	add_loot_spot("diner_takeout", Vector2(1218.0, 552.0), "GRAB TAKEOUT CARTONS", "diner_takeout_stack", "hotspot", "boxes")

	# Glowing 90s Wurlitzer Jukebox -> First tap pops "diner_jukebox_stash" (+4 SCRAP, +$5) AND cycles Station Wagon Mixtape!
	add_event_spot(
		"diner_jukebox_mixtape",
		Vector2(1094.0, 542.0),
		"CRANK 90s JUKEBOX & MIXTAPE",
		Color("#9b5de5"),
		_on_crank_jukebox,
		true
	)

	# Far-Right Chrome & Glass Exit Doors -> Monterey Diner Lot!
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

func _draw_hand_inked_stage() -> void:
	var wall_y: float = 482.0

	# 1. Retro Turquoise & Neon-Pink Streamlined Chrome Diner Back Wall!
	DrawUtil.draw_crooked_quad(self,
		Vector2(24, 72), Vector2(1496, 70),
		Vector2(1498, wall_y), Vector2(22, wall_y),
		Color("#3ec9bd"), DrawUtil.INK, 3.6
	)
	draw_rect(Rect2(24, 108, 1472, 18), Color("#dce5ec"), true)
	draw_line(Vector2(24, 108), Vector2(1496, 108), DrawUtil.INK, 2.8)
	draw_line(Vector2(24, 126), Vector2(1496, 126), Color("#ff477e"), 6.0)

	# 2. Classic Black & Cream 2.5D Perspective Checkered Diner Tile Floor!
	DrawUtil.draw_side_checkered_floor(self, 24.0, 1496.0, wall_y, 712.0, Color("#f7f2e4"), Color("#292b36"), Color("#5c6070"), 68.0)

	# 3. LEFT: Monterey Ocean-View Panoramic Windows + Twin Red Tufted Vinyl Diner Booths!
	for bx: float in [96.0, 304.0]:
		DrawUtil.draw_crooked_box(self, Rect2(bx + 12, 168, 166, 142), 1.0, Color("#7ad7f7"), Color("#dce5ec"), 5.0)
		DrawUtil.draw_crooked_box(self, Rect2(bx + 12, 168, 166, 142), 1.0, Color(0, 0, 0, 0), DrawUtil.INK, 2.8)
		draw_rect(Rect2(bx + 15, 268, 160, 40), Color("#1b9aaa"), true)
		DrawUtil.draw_crooked_box(self, Rect2(bx, 358, 52, 124), 1.2, Color("#e63946"), DrawUtil.INK, 2.8)
		DrawUtil.draw_crooked_box(self, Rect2(bx + 138, 358, 52, 124), 1.2, Color("#e63946"), DrawUtil.INK, 2.8)
		DrawUtil.draw_knd_plank(self, Rect2(bx + 42, 406, 106, 11), 0.3, Color("#eef3f7"), DrawUtil.INK, 2.5, false)
		draw_line(Vector2(bx + 95, 417), Vector2(bx + 95, wall_y), Color("#b8c4cc"), 6.0)

	# 4. CENTER: Menu Board, Soda Fountain, Gleaming Chrome Counter & Red Bar Stools!
	DrawUtil.draw_crooked_box(self, Rect2(564, 156, 420, 72), 1.2, Color("#1f222e"), Color("#dce5ec"), 4.0)
	DrawUtil.draw_crooked_box(self, Rect2(564, 156, 420, 72), 1.2, Color(0, 0, 0, 0), DrawUtil.INK, 2.6)
	draw_string(ThemeDB.fallback_font, Vector2(582, 198), "MONTEREY BURGERS • CHERRY FLOATS • SHAKES", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd23f"))

	DrawUtil.draw_crooked_box(self, Rect2(404, 294, 68, 82), 1.0, Color("#dce5ec"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(412, 304, 52, 26), 0.8, Color("#e63946"), DrawUtil.INK, 2.0)

	DrawUtil.draw_crooked_quad(self,
		Vector2(492, 376), Vector2(1014, 376),
		Vector2(1016, wall_y), Vector2(490, wall_y),
		Color("#cfd9e0"), DrawUtil.INK, 3.0
	)
	for rx in range(508, 1006, 22):
		draw_line(Vector2(float(rx), 384.0), Vector2(float(rx), wall_y - 4.0), Color("#9eabb5"), 2.0)
	DrawUtil.draw_knd_plank(self, Rect2(484, 366, 538, 14), 0.3, Color("#ff477e"), DrawUtil.INK, 2.8, false)

	for sx: float in [556.0, 642.0, 728.0, 814.0, 900.0]:
		draw_line(Vector2(sx, 434), Vector2(sx, wall_y + 4), Color("#dce5ec"), 6.0)
		DrawUtil.draw_ellipse(self, Vector2(sx, wall_y + 4), 14.0, 5.0, Color("#b8c4cc"), DrawUtil.INK, 2.0)
		DrawUtil.draw_ellipse(self, Vector2(sx, 430), 20.0, 9.5, Color("#e63946"), DrawUtil.INK, 2.6)

	# 5. RIGHT: Glowing 1990s Wurlitzer Rainbow Bubble Jukebox
	var jb_glow: Color = Color("#ffd23f") if int(room_time * 5.0) % 2 == 0 else Color("#ff66b3")
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1036, wall_y), Vector2(1036, 276),
		Vector2(1054, 226), Vector2(1098, 206),
		Vector2(1142, 226), Vector2(1160, 276), Vector2(1160, wall_y)
	]), Color("#6b321c"), jb_glow, 4.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1036, wall_y), Vector2(1036, 276),
		Vector2(1054, 226), Vector2(1098, 206),
		Vector2(1142, 226), Vector2(1160, 276), Vector2(1160, wall_y)
	]), Color(0, 0, 0, 0), DrawUtil.INK, 3.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1056, 332), Vector2(1058, 272), Vector2(1098, 236),
		Vector2(1138, 272), Vector2(1140, 332)
	]), Color("#fff1a8"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(1058, 354, 80, 102), 1.0, Color("#dce5ec"), DrawUtil.INK, 2.6)

	# 6. FAR RIGHT: Chrome & Glass Exit Door
	DrawUtil.draw_crooked_quad(self,
		Vector2(1296, 178), Vector2(1404, 176),
		Vector2(1406, wall_y), Vector2(1294, wall_y),
		Color("#7ad7f7"), Color("#dce5ec"), 6.0
	)
	DrawUtil.draw_crooked_quad(self,
		Vector2(1296, 178), Vector2(1404, 176),
		Vector2(1406, wall_y), Vector2(1294, wall_y),
		Color(0, 0, 0, 0), DrawUtil.INK, 3.2
	)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		DrawUtil.draw_radial_glow(self, Vector2(1094, 520), 150.0, 62.0, Color(1.0, 0.58, 0.82, 0.18))
		DrawUtil.draw_radial_glow(self, Vector2(755, 520), 240.0, 66.0, Color(1.0, 0.94, 0.72, 0.14))

	# Floating neon musical notes rising from the 90s Wurlitzer Jukebox!
	var fallback_info: Dictionary = {"color": Color("#4cc9f0")}
	var cur_radio: Dictionary = GameState.CAR_RADIOS.get(GameState.car_radio_id, fallback_info)
	var note_col: Color = cur_radio.get("color", Color("#4cc9f0"))
	for i in range(3):
		var u: float = fmod(room_time * 0.65 + float(i) * 0.33, 1.0)
		var nx: float = 1082.0 + float(i - 1) * 20.0 + sin(room_time * 3.2 + float(i) * 1.7) * 10.0
		var ny: float = 425.0 - u * 85.0
		var na: float = sin(u * PI) * (0.90 if _jukebox_pulse_timer > 0.0 else 0.58)
		var glyph: String = "♫" if (i % 2 == 0) else "♪"
		draw_string(ThemeDB.fallback_font, Vector2(nx, ny), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(note_col.r, note_col.g, note_col.b, na))
