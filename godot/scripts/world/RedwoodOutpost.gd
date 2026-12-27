extends ExplorationRoom

# STAGE 9 (NORTHERN CALIFORNIA LANDMARK OUTPOST): Mile 560 • Avenue of the Giants & Drive-Thru Redwood!
# - Yields automatically to res://assets/side_bg/redwood_outpost.jpg if present, OR paints a towering
#   hand-inked Cartoon Network / KND 2.5D Humboldt Redwood Cathedral panorama!
# - Features: Colossal 300-foot cinnamon-bark Humboldt Redwood trunks vanishing past top of screen,
#   diagonal golden cathedral sunbeams & drifting fern spores, famous 90s Carved Drive-Thru Chandelier
#   Redwood Tree Arch, chainsaw-carved wooden Sasquatch Tourist Statue (secret hollow knot stash!),
#   rustic log "MYSTERY REDWOOD CURIO SHACK" manned by Ranger Gus ("ranger" vendor!),
#   redwood_logging_box & redwood_curio_bin stashes, Old-Growth Redwood Stump 2x4 Armory Bench,
#   return signpost to Monterey Diner Lot, hyped-up Dad, and idling Station Wagon!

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

	# Far-Left US-101 South Signpost -> Back to Monterey Chrome Star Diner Lot!
	add_door(Vector2(145.0, 706.0), "<- MONTEREY DINER LOT", "diner_lot", "from_redwoods")

	# Famous 90s Carved Drive-Thru Chandelier Redwood Tree Arch aligned to painted redwood_outpost.jpg!
	add_event_spot(
		"redwood_drivethru_arch",
		Vector2(370.0, 614.0),
		"CHECK DRIVE-THRU TREE ARCH",
		Color("#52e068"),
		_on_check_drivethru_tree,
		true
	)

	# Named 90s Humboldt Redwoods & Mystery Shack Pickups aligned to painted landmarks!
	add_loot_spot("redwood_logging_stash", Vector2(722.0, 604.0), "RAID HUMBOLDT LOGGING CRATE", "redwood_logging_box", "hotspot", "boxes")
	add_loot_spot("redwood_curio_stash", Vector2(1135.0, 602.0), "SEARCH BIGFOOT CURIO PORCH", "redwood_curio_bin", "hotspot", "gizmo")

	# Painted Chainsaw-Carved Wooden Sasquatch Tourist Statue!
	add_event_spot(
		"redwood_sasquatch_statue",
		Vector2(861.0, 614.0),
		"INSPECT SASQUATCH STATUE",
		Color("#ffd23f"),
		_on_inspect_sasquatch,
		true
	)

	# RANGER GUS manning the Rustic Log "MYSTERY REDWOOD OUTPOST" Cabin!
	add_npc("ranger", "RANGER GUS", Vector2(1012.0, 636.0), [
		"Howdy, trailblazer! Welcome to the Avenue of the Giants Mystery Outpost—stock up on warm cider & logging gears!"
	], "ranger", false)

	# Painted Giant Old-Growth Redwood Stump 2x4 Blueprint Armory Bench!
	add_workbench(Vector2(1426.0, 628.0), "REDWOOD STUMP 2x4 ARMORY", "hotspot")

	# Dad hyping up the final stretch + Idling Wood-Paneled Station Wagon on the turnout parking!
	add_npc("dad", "DAD", Vector2(1118.0, 726.0), [
		"Three-hundred-foot Humboldt Redwoods, sport! Look at that Drive-Thru Tree—the Station Wagon barely squeezed through!",
		"Grab warm Humboldt Apple Cider or Pine-Sap Bombs from Ranger Gus, and max out both 2x4 weapon slots at that Redwood Stump Armory!",
		"Hop in the WAY-BACK when you're ready for our final northern highway run!"
	], "", true)
	add_wagon(Vector2(1315.0, 748.0))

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

func _draw_hand_inked_stage() -> void:
	var floor_y: float = 544.0
	var cam_x: float = hero.position.x if hero != null else 820.0
	var par: float = (cam_x - 820.0) * 0.10

	# 1. Misty Emerald-Gold Cathedral Redwood Forest Backdrop
	draw_rect(Rect2(0, 66, stage_width, 482), Color("#233d30"), true)
	draw_rect(Rect2(0, 210, stage_width, 338), Color("#345944"), true)
	draw_rect(Rect2(0, 365, stage_width, 183), Color("#4e7a57"), true)

	# Distant parallax vertical redwood silhouettes disappearing into golden canopy mist
	for bg_x: float in [90.0, 245.0, 520.0, 685.0, 960.0, 1140.0, 1380.0, 1560.0]:
		var sx: float = bg_x - par * 0.45
		draw_rect(Rect2(sx - 34.0, 66.0, 68.0, 478.0), Color(0.14, 0.24, 0.18, 0.65), true)

	for mid_x: float in [45.0, 610.0, 1065.0, 1315.0]:
		var mx: float = mid_x - par * 0.75
		DrawUtil.draw_crooked_quad(self,
			Vector2(mx - 48.0, 66.0), Vector2(mx + 46.0, 66.0),
			Vector2(mx + 58.0, floor_y), Vector2(mx - 60.0, floor_y),
			Color("#4d2518"), DrawUtil.INK, 2.6
		)

	# 2. Redwood Needle & Packed Forest Turnout Ground Plane (y: 544..816)
	draw_rect(Rect2(0, floor_y, stage_width, 274), Color("#6e4730"), true)
	# Dappled moss & packed dirt turnout lane
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0, 588), Vector2(stage_width, 584),
		Vector2(stage_width, 770), Vector2(0, 776)
	]), Color("#855b3c"), Color(0, 0, 0, 0), 0.0)
	for gy: float in [560.0, 636.0, 720.0]:
		draw_line(Vector2(0, gy), Vector2(stage_width, gy), Color(0.28, 0.17, 0.10, 0.26), 3.0)

	# 3. FAMOUS 90s CARVED DRIVE-THRU CHANDELIER REDWOOD TREE ARCH (x: 205..510)!
	# Colossal 300-ft cinnamon-bark trunk disappearing past top of screen!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(182, floor_y + 14.0),
		Vector2(218, 360),
		Vector2(224, 66),
		Vector2(492, 66),
		Vector2(498, 360),
		Vector2(534, floor_y + 14.0)
	]), Color("#783621"), DrawUtil.INK, 3.6)

	# Hand-inked deep vertical redwood bark furrows
	for bx: float in [246.0, 274.0, 444.0, 474.0]:
		draw_line(Vector2(bx, 68), Vector2(bx - 6.0, floor_y), Color("#4a1f12"), 3.0)
	draw_line(Vector2(332, 68), Vector2(330, 272), Color("#4a1f12"), 3.0)
	draw_line(Vector2(388, 68), Vector2(390, 272), Color("#4a1f12"), 3.0)

	# Carved Drive-Thru Tunnel Archway through the living tree base!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(298, floor_y + 14.0),
		Vector2(304, 362),
		Vector2(332, 314),
		Vector2(362, 298),
		Vector2(392, 314),
		Vector2(418, 362),
		Vector2(424, floor_y + 14.0)
	]), Color("#b87b4b"), DrawUtil.INK, 3.2)
	# Misty forest road visible straight through the tunnel arch!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(314, floor_y + 14.0),
		Vector2(318, 370),
		Vector2(362, 320),
		Vector2(404, 370),
		Vector2(408, floor_y + 14.0)
	]), Color("#3d664c"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(316, floor_y + 14.0),
		Vector2(348, 456),
		Vector2(376, 456),
		Vector2(406, floor_y + 14.0)
	]), Color("#6e533c"), DrawUtil.INK, 2.0)

	# Crooked 90s Tourist Banner nailed above the Drive-Thru Arch!
	DrawUtil.draw_knd_plank(self, Rect2(262, 260, 200, 32), -1.8, Color("#ffd23f"), DrawUtil.INK, 2.8, true)
	draw_string(ThemeDB.fallback_font, Vector2(274, 281), "DRIVE-THRU REDWOOD!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, DrawUtil.INK)

	# Logging Gear Crate tucked against left root buttress (x = 278)
	DrawUtil.draw_crooked_box(self, Rect2(246, 504, 58, 48), 1.6, Color("#b87d46"), DrawUtil.INK, 2.8)
	draw_line(Vector2(248, 528), Vector2(302, 526), Color("#cfd8df"), 3.4)

	# 4. CHAINSAW-CARVED WOODEN SASQUATCH / BIGFOOT TOURIST STATUE (x = 565)!
	# Log pedestal
	DrawUtil.draw_knd_plank(self, Rect2(534, 526, 64, 28), 0.6, Color("#9e683a"), DrawUtil.INK, 2.8, false)
	# Carved cedar Sasquatch legs, furry torso, waving arm, plaid scarf & goofy wooden grin!
	DrawUtil.draw_crooked_box(self, Rect2(544, 484, 18, 44), 1.0, Color("#6e3d21"), DrawUtil.INK, 2.6)
	DrawUtil.draw_crooked_box(self, Rect2(568, 484, 18, 44), -1.0, Color("#6e3d21"), DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(536, 488), Vector2(540, 418), Vector2(590, 418), Vector2(594, 488)
	]), Color("#7d4627"), DrawUtil.INK, 3.0)
	# Secret hollow knothole in Sasquatch's chest!
	DrawUtil.draw_ellipse(self, Vector2(566, 458), 8.5, 10.5, Color("#29150c"), DrawUtil.INK, 2.2)
	# Waving oversized wooden paw!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(588, 434), Vector2(614, 396), Vector2(624, 404), Vector2(594, 448)
	]), Color("#8c512e"), DrawUtil.INK, 2.6)
	# Red lumberjack bandana + blocky chainsaw-carved head
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(542, 422), Vector2(590, 422), Vector2(572, 436)
	]), Color("#e63946"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(546, 420), Vector2(548, 376), Vector2(584, 376), Vector2(586, 420)
	]), Color("#8c512e"), DrawUtil.INK, 2.8)
	draw_circle(Vector2(558, 394), 4.2, Color("#fffdf5"))
	draw_circle(Vector2(574, 394), 4.2, Color("#fffdf5"))
	draw_circle(Vector2(559, 394), 1.8, DrawUtil.INK)
	draw_circle(Vector2(575, 394), 1.8, DrawUtil.INK)
	draw_line(Vector2(555, 408), Vector2(577, 408), Color("#fffdf5"), 3.2)

	# 5. RUSTIC LOG "MYSTERY REDWOOD CURIO SHACK" (x: 682..1012)!
	# Stacked horizontal redwood log cabin walls
	for ly in range(312, int(floor_y) + 4, 26):
		var log_col: Color = Color("#7c4324") if ((ly / 26) % 2 == 0) else Color("#6b381d")
		DrawUtil.draw_knd_plank(self, Rect2(686.0, float(ly), 316.0, 26.0), 0.4, log_col, DrawUtil.INK, 2.6, false)
		DrawUtil.draw_ellipse(self, Vector2(686.0, float(ly) + 13.0), 11.0, 11.0, Color("#b88252"), DrawUtil.INK, 2.2)
		DrawUtil.draw_ellipse(self, Vector2(1002.0, float(ly) + 13.0), 11.0, 11.0, Color("#b88252"), DrawUtil.INK, 2.2)

	# Mossy pitched cedar-shake roof + glowing crooked "MYSTERY SHACK" roadside sign!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(656, 318), Vector2(844, 224), Vector2(1034, 318)
	]), Color("#3d5a35"), DrawUtil.INK, 3.4)
	DrawUtil.draw_crooked_box(self, Rect2(716, 262, 256, 48), -1.6, Color("#241b15"), Color("#52e068"), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(730, 292), "MYSTERY REDWOOD SHACK", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#ffd23f"))

	# Warm amber trading-post counter window & doorway behind Ranger Gus (x = 825) + Bigfoot Curio Bin (x = 972)
	DrawUtil.draw_crooked_box(self, Rect2(724, 366, 94, 96), 1.2, Color("#ffe28a"), DrawUtil.INK, 2.8)
	DrawUtil.draw_crooked_box(self, Rect2(842, 356, 82, 188), 1.0, Color("#3b2314"), DrawUtil.INK, 3.0)
	DrawUtil.draw_crooked_box(self, Rect2(948, 492, 54, 58), 1.4, Color("#d99b38"), DrawUtil.INK, 2.6)

	# 6. RIGHT: Another Colossal 300-Foot Redwood Giant + Old-Growth Redwood Stump 2x4 Armory (x = 1175)!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1430, floor_y + 16.0),
		Vector2(1465, 340),
		Vector2(1472, 66),
		Vector2(1636, 66),
		Vector2(1640, floor_y + 16.0)
	]), Color("#6e311e"), DrawUtil.INK, 3.6)

	# Massive Crosscut Old-Growth Redwood Stump 2x4 Armory Bench (x = 1175)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1092, 558),
		Vector2(1114, 496),
		Vector2(1236, 496),
		Vector2(1258, 558)
	]), Color("#783621"), DrawUtil.INK, 3.0)
	DrawUtil.draw_ellipse(self, Vector2(1175, 496), 62.0, 14.0, Color("#cfa06b"), DrawUtil.INK, 2.8)
	DrawUtil.draw_ellipse(self, Vector2(1175, 496), 40.0, 9.0, Color(0, 0, 0, 0), Color("#8c5830"), 1.8)
	# Blueprint board nailed to upright timber post behind stump + red vice clamp!
	DrawUtil.draw_knd_plank(self, Rect2(1169, 416, 12, 80), 0.6, Color("#6e4423"), DrawUtil.INK, 2.4, false)
	DrawUtil.draw_crooked_box(self, Rect2(1124, 418, 102, 54), -1.5, Color("#246eb0"), Color("#fffdf5"), 2.2)
	DrawUtil.draw_crooked_box(self, Rect2(1124, 482, 20, 15), 0.8, Color("#e63946"), DrawUtil.INK, 2.0)

	# Far-Left Return Signpost to Monterey Diner Lot (x = 145)
	DrawUtil.draw_knd_plank(self, Rect2(139, 482, 11, 86), 0.5, Color("#5c3216"), DrawUtil.INK, 2.5, false)
	DrawUtil.draw_knd_plank(self, Rect2(96, 464, 102, 28), -1.6, Color("#7a4624"), DrawUtil.INK, 2.5, true)
	draw_string(ThemeDB.fallback_font, Vector2(104, 483), "<- US-101 SOUTH", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#ffd23f"))

	# Lush California Sword-Fern Clumps around the giant redwood bases!
	for fx: float in [175.0, 515.0, 665.0, 1045.0, 1425.0]:
		for leaf in range(-2, 3):
			var lx: float = fx + float(leaf) * 14.0
			DrawUtil.draw_poly(self, PackedVector2Array([
				Vector2(fx, 554),
				Vector2(lx - 6.0, 518),
				Vector2(lx + 6.0, 522)
			]), Color("#3da34d"), DrawUtil.INK, 2.0)

func _draw_live_stage_fx(using_backdrop: bool) -> void:
	if not using_backdrop:
		# Diagonal golden cathedral forest sunbeams slanting between the 300-foot redwoods!
		DrawUtil.draw_sun_shaft(self, 495.0, 615.0, 66.0, 610.0, 825.0, 675.0, Color(1.0, 0.95, 0.62, 0.13))
		DrawUtil.draw_sun_shaft(self, 1015.0, 1145.0, 66.0, 1130.0, 1345.0, 685.0, Color(1.0, 0.95, 0.62, 0.12))
		DrawUtil.draw_radial_glow(self, Vector2(770, 440), 130.0, 84.0, Color(1.0, 0.86, 0.42, 0.16))

	# Drifting golden Humboldt fern spores & cathedral pollen motes!
	for i in range(12):
		var sx: float = 140.0 + float(i) * 122.0 + sin(room_time * 0.95 + float(i) * 1.4) * 24.0
		var sy: float = 160.0 + fmod(room_time * 11.0 + float(i) * 53.0, 480.0)
		var sa: float = 0.30 + 0.22 * sin(room_time * 2.1 + float(i))
		draw_circle(Vector2(sx, sy), 2.4, Color(0.96, 1.0, 0.68, sa))
