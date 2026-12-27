extends ExplorationRoom

# STAGE 1 (START!): Kid's Messy 1990s Bedroom — San Fernando Valley, LA (True 3D Pop-Up Diorama)

var _snes_gag_index: int = 0
var _tv_flash_timer: float = 0.0

func build_room() -> void:
	room_title = "KID'S 90s BEDROOM • LOS ANGELES"
	stage_bg_key = "bedroom"
	stage_width = 1440.0
	stage_bg_height = 700.0
	actor_scale = 1.0
	floor_min_x = 125.0
	floor_max_x = 1320.0
	floor_min_y = 528.0
	floor_max_y = 715.0
	floor_surface = "wood"
	room_light_tint = Color(1.0, 0.96, 0.90)

	spawn_points = {
		"default": Vector2(560.0, 615.0),
		"from_hallway": Vector2(1230.0, 585.0)
	}

	add_loot_spot("bed_toy_chest", Vector2(215.0, 616.0), "RUMMAGE 90s TOY CHEST", "toy_chest_gizmos", "diorama_3d", "chest")
	add_loot_spot("bed_desk", Vector2(1005.0, 534.0), "GRAB DESK DUCT TAPE", "desk_duct_tape", "hotspot", "desk")
	add_loot_spot("bed_closet_boxes", Vector2(1148.0, 560.0), "RAID 2x4 FORT CRATE", "closet_fort_boxes", "diorama_3d", "boxes")

	add_event_spot(
		"bed_snes_tv",
		Vector2(620.0, 534.0),
		"PLAY 16-BIT 'STAR-FINGER'",
		Color("#9b5de5"),
		_on_play_snes,
		true
	)

	add_door(Vector2(1292.0, 566.0), "TO LIVING ROOM ->", "house_interior", "from_bedroom")

func _process(delta: float) -> void:
	super._process(delta)
	if _tv_flash_timer > 0.0:
		_tv_flash_timer = maxf(0.0, _tv_flash_timer - delta)

func _on_play_snes() -> void:
	_tv_flash_timer = 0.85
	if not GameState.completed_events.has("bedroom_snes_quarters"):
		GameState.completed_events["bedroom_snes_quarters"] = true
		AudioSynth.play_charge_ready()
		AudioSynth.play_pickup()
		GameState.collect_loot_item("piggy_quarters")
		GameState.toast_requested.emit("16-BIT 'STAR-FINGER' CLEAR! FOUND +$4 TAPED BEHIND CARTRIDGE SLOT!", Color("#9b5de5"))
		return

	AudioSynth.play_finger_pew(2)
	var gags: Array[String] = [
		"*BLOWS DUST OUT OF CARTRIDGE* ... 16-BIT MODE-7 HIGHWAY ACTION!",
		"NEW 'STAR-FINGER' HIGH SCORE: 999,400 — INITIALS 'K.N.D'!",
		"SECRET CHEAT CODE UNLOCKED: UP-UP-DOWN-DOWN-TAPE-SODA!",
		"DAD YELLS FROM DRIVEWAY: 'UNPLUG THAT NINTENDO, WE'RE BURNING DAYLIGHT!'"
	]
	var line: String = gags[_snes_gag_index % gags.size()]
	_snes_gag_index += 1
	GameState.toast_requested.emit(line, Color("#4cc9f0"))
