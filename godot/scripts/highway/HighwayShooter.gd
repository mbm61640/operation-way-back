extends Node2D

# OPERATION: WAY-BACK! — Native Godot 4.8 Backseat California Highway Odyssey (V2 Complete Journey)
# - 40-Strip Perspective-Projected Winding & Hilly Pseudo-3D Highway (OutRun / Cruis'n California feel)
# - Authentic 615-Mile California Coast Landmark Odyssey:
#     Leg 1: LA -> Santa Monica Pier / Malibu Surf OR Vasquez Rocks Canyon -> Morro Rock (Miles 0-195)
#     Leg 2: Morro Bay -> Big Sur Cliffs & Bixby Creek Bridge OR Salinas Stands & Santa Cruz Dipper -> Monterey (Miles 195-345)
#     Leg 3: Golden Gate Bridge (SF Bay Fog & Orange Towers) -> 300-ft Humboldt Redwoods -> GOLIATH MK-IV Final Boss! (Miles 345-615)
# - Simplified 2-Currency Economy (🔧 SCRAP & 💵 CASH) + 11 Destructible California Roadside Props
# - 3 Weapon Slots ([1] Finger Guns + RMB Charged AOE | [2] Primary 2x4 | [3] Backup 2x4) + Custom Modular Attachments
# - All 3 Homemade Throwables (Fizz Bomb, 3x Water-Balloon Cluster, Sap Stink-Pinecone) + Relics, Car Radio & Dad's Coffee
# - Multi-Phase Final Boss: GOLIATH MK-IV LOGGING-MECH HAULER (Buzzsaw Arms, Rolling Logs, Grapple-Crane Core & Redwood Slalom!)

const W: float = 1280.0
const H: float = 720.0
const HORIZON_Y: float = 396.0
const ROAD_BOTTOM_Y: float = 576.0
const CENTER_X: float = 640.0
const ROAD_STRIPS: int = 40

const INK: Color = Color("#18120e")
const GROUND_LANES: Array[float] = [-0.70, -0.24, 0.24, 0.70]
const AIR_LANES: Array[float] = [-0.66, 0.0, 0.66]

const FINGER_TIERS: Array[Dictionary] = [
	{
		"level": 1, "name": "FINGER GUN (LV 1)", "sprite_key": "wep_finger1",
		"sfx": ["PEW!", "PEW-PEW!", "PFFW!"],
		"damage": 15.0, "fire_rate": 0.20, "clip_size": 6, "reload_time": 0.65,
		"spread": 6.0, "splash": 0.0, "splash_dmg": 0.0, "armor_pierce": 0.65,
		"auto": true, "color": Color("#ffe047"), "beam_color": Color("#5cf2ff")
	},
	{
		"level": 2, "name": "TWO-FINGER GUN (LV 2)", "sprite_key": "wep_finger2",
		"sfx": ["BLAM!", "KRA-PEW!", "BANG!"],
		"damage": 22.0, "fire_rate": 0.18, "clip_size": 8, "reload_time": 0.58,
		"spread": 5.0, "splash": 24.0, "splash_dmg": 10.0, "armor_pierce": 0.82,
		"auto": true, "color": Color("#ff9f1c"), "beam_color": Color("#ffea5c")
	},
	{
		"level": 3, "name": "DUAL FINGER GUNS (LV 3)", "sprite_key": "wep_finger3",
		"sfx": ["PEW-BLAM!", "RAWR-PEW!", "ZAP-PEW!"],
		"damage": 21.0, "fire_rate": 0.13, "clip_size": 12, "reload_time": 0.55,
		"spread": 7.5, "splash": 28.0, "splash_dmg": 12.0, "armor_pierce": 0.92,
		"auto": true, "color": Color("#ff595e"), "beam_color": Color("#72efdd")
	}
]

const WEAPON_DRAW: Dictionary = {
	"wep_finger1": {"w": 355.0, "ax": 1015.0, "ay": 668.0, "mx": -148.0, "my": -86.0},
	"wep_finger2": {"w": 365.0, "ax": 1015.0, "ay": 668.0, "mx": -154.0, "my": -84.0},
	"wep_finger3": {"w": 375.0, "ax": 1020.0, "ay": 662.0, "mx": -158.0, "my": -66.0},
	"wep_soda":    {"w": 410.0, "ax": 995.0,  "ay": 648.0, "mx": -182.0, "my": -110.0},
	"wep_sniper":  {"w": 430.0, "ax": 990.0,  "ay": 650.0, "mx": -200.0, "my": -96.0},
	"wep_gatling": {"w": 410.0, "ax": 990.0,  "ay": 652.0, "mx": -182.0, "my": -88.0},
	"wep_shield":  {"w": 380.0, "ax": 980.0,  "ay": 638.0, "mx": -152.0, "my": -24.0},
	"wep_soaker":  {"w": 395.0, "ax": 995.0,  "ay": 655.0, "mx": -185.0, "my": -115.0},
	"wep_roman":   {"w": 405.0, "ax": 995.0,  "ay": 655.0, "mx": -190.0, "my": -115.0}
}

const ENEMY_SPRITES: Dictionary = {
	"sedan":         {"key": "enemy_sedan",        "h": 174.0, "shadow_w": 74.0,  "turret_frac": 0.78},
	"minivan":       {"key": "enemy_minivan",      "h": 188.0, "shadow_w": 80.0,  "turret_frac": 0.80},
	"police":        {"key": "enemy_police",       "h": 170.0, "shadow_w": 76.0,  "turret_frac": 0.78},
	"semi":          {"key": "enemy_semi",         "h": 256.0, "shadow_w": 108.0, "turret_frac": 0.74},
	"chopper":       {"key": "enemy_chopper",      "h": 152.0, "shadow_w": 0.0,   "turret_frac": 0.50},
	"taco_turret":   {"key": "enemy_taco",         "h": 222.0, "shadow_w": 92.0,  "turret_frac": 0.78},
	"pelican_perch": {"key": "hwy_pelican_turret", "h": 224.0, "shadow_w": 84.0,  "turret_frac": 0.76},
	"logging_tower": {"key": "enemy_taco",         "h": 222.0, "shadow_w": 92.0,  "turret_frac": 0.78}
}

const LEG_TRACKS: Array[Dictionary] = [
	{
		"duration": 46.0,
		"beats": [
			{
				"at": 0.0, "label": "SANTA MONICA -> MALIBU",
				"max_enemies": 2, "spawn_rate": 1.85, "attack_tokens": 1, "max_proj": 2, "stagger": 0.90,
				"pool": ["sedan"],
				"guaranteed": [{"type": "sedan", "lane_idx": 1, "depth": 0.30}],
				"banner": {"tag": "LEG 1 • MILE 0!", "title": "LA DEPARTURE — TURRET SEDANS", "tip": "Aim at roof turrets (CRIT!) • Hold [RMB] Charged Blast • [SPACE] Duck + Instant Reload!", "accent": Color("#ff7b29")}
			},
			{
				"at": 11.5, "label": "COASTAL & CANYON AMBUSH",
				"max_enemies": 3, "spawn_rate": 1.72, "attack_tokens": 2, "max_proj": 3, "stagger": 0.85,
				"pool": ["sedan", "roadside_turret"],
				"guaranteed": [{"type": "roadside_turret", "side": 1}, {"type": "sedan", "lane_idx": 0, "depth": 0.24}],
				"banner": {"tag": "SCENIC LOOT!", "title": "CALIFORNIA ROADSIDE STANDS", "tip": "Blast roadside surf racks, billboards & perches for 🔧 SCRAP & 💵 CASH!", "accent": Color("#2ec4b6")}
			},
			{
				"at": 23.0, "label": "SANTA BARBARA EXPRESS",
				"max_enemies": 3, "spawn_rate": 1.62, "attack_tokens": 2, "max_proj": 3, "stagger": 0.80,
				"pool": ["sedan", "minivan", "roadside_turret"],
				"guaranteed": [{"type": "minivan", "lane_idx": 2, "depth": 0.24}],
				"banner": {"tag": "NEW THREAT!", "title": "ROCKET MINIVAN", "tip": "Twin rockets! Wipe volleys with Charged [RMB] or toss your Throwable [G]!", "accent": Color("#2a9d5c")}
			},
			{
				"at": 34.0, "label": "MORRO ROCK APPROACH",
				"max_enemies": 2, "spawn_rate": 1.85, "attack_tokens": 2, "max_proj": 3, "stagger": 0.85,
				"pool": ["sedan", "semi"],
				"guaranteed": [{"type": "semi", "lane_idx": 1, "depth": 0.22}],
				"banner": {"tag": "MORRO BAY AHEAD!", "title": "ARMORED CONVOY SEMI", "tip": "Morro Rock on the horizon! Aim high for cab CRIT or [SPACE] DUCK its red BIG HIT!", "accent": Color("#e63946")}
			}
		]
	},
	{
		"duration": 48.0,
		"beats": [
			{
				"at": 0.0, "label": "RAGGED POINT -> BIG SUR",
				"max_enemies": 3, "spawn_rate": 1.55, "attack_tokens": 2, "max_proj": 4, "stagger": 0.72,
				"pool": ["police", "sedan", "minivan"],
				"guaranteed": [{"type": "police", "lane_idx": 0, "depth": 0.28}, {"type": "sedan", "lane_idx": 3, "depth": 0.22}],
				"banner": {"tag": "LEG 2 • MILE 195!", "title": "CENTRAL COAST HIGHWAY PATROL", "tip": "Tight cliff S-curves! Swap to your Modular 2x4 Guns with [2] / [3] or Scroll!", "accent": Color("#1d4e89")}
			},
			{
				"at": 17.5, "label": "BIXBY BRIDGE / FRUIT STANDS",
				"max_enemies": 4, "spawn_rate": 1.48, "attack_tokens": 2, "max_proj": 4, "stagger": 0.68,
				"pool": ["chopper", "police", "roadside_turret"],
				"guaranteed": [{"type": "chopper", "lane_idx": 1, "depth": 0.24}],
				"banner": {"tag": "EYES UP!", "title": "COASTAL CHOPPER OVERHEAD", "tip": "BIG BEAM deals -2 HEARTS! [SPACE] DUCK it — or INTERRUPT with Charged [RMB] / [G]!", "accent": Color("#f4a226")}
			},
			{
				"at": 33.0, "label": "MONTEREY BAY PUSH",
				"max_enemies": 4, "spawn_rate": 1.38, "attack_tokens": 3, "max_proj": 4, "stagger": 0.62,
				"pool": ["police", "minivan", "roadside_turret", "semi", "chopper"],
				"guaranteed": [{"type": "semi", "lane_idx": 2, "depth": 0.20}, {"type": "police", "lane_idx": 0, "depth": 0.24}],
				"banner": {"tag": "MONTEREY AHEAD!", "title": "COASTAL CONVOY GAUNTLET", "tip": "Push around the final coastal bends to reach Monterey's Chrome Star Diner!", "accent": Color("#e63946")}
			}
		]
	},
	{
		"duration": 52.0,
		"beats": [
			{
				"at": 0.0, "label": "GOLDEN GATE BRIDGE CROSSING",
				"max_enemies": 4, "spawn_rate": 1.38, "attack_tokens": 3, "max_proj": 5, "stagger": 0.60,
				"pool": ["police", "minivan", "chopper"],
				"guaranteed": [{"type": "police", "lane_idx": 1, "depth": 0.26}, {"type": "minivan", "lane_idx": 2, "depth": 0.20}],
				"banner": {"tag": "LANDMARK • MILE 345!", "title": "CROSSING THE GOLDEN GATE BRIDGE!", "tip": "Race through the orange towers & SF Bay fog toward Northern California!", "accent": Color("#e04f26")}
			},
			{
				"at": 19.8, "label": "HUMBOLDT REDWOOD GROVE",
				"max_enemies": 4, "spawn_rate": 1.28, "attack_tokens": 3, "max_proj": 5, "stagger": 0.55,
				"pool": ["semi", "chopper", "police", "minivan", "roadside_turret"],
				"guaranteed": [{"type": "semi", "lane_idx": 1, "depth": 0.20}, {"type": "chopper", "lane_idx": 2, "depth": 0.24}],
				"banner": {"tag": "LANDMARK • MILE 495!", "title": "300-FT HUMBOLDT REDWOODS!", "tip": "Towering giant sequoias & Drive-Thru Trees! Stock up before Avenue of the Giants!", "accent": Color("#2a9d5c")}
			},
			{
				"at": 35.4, "label": "FINAL BOSS: GOLIATH MK-IV",
				"max_enemies": 1, "spawn_rate": 5.20, "attack_tokens": 2, "max_proj": 6, "stagger": 0.52,
				"pool": ["police"],
				"guaranteed": [],
				"banner": {"tag": "FINAL BOSS • MILE 605!", "title": "GOLIATH MK-IV LOGGING-MECH HAULER!", "tip": "Shatter both BUZZSAW ARMS, dodge or stun the GRAPPLE CRANE, & blast the REACTOR CORE!", "accent": Color("#ff3b3b")}
			}
		]
	}
]

# SceneManager properties
var entry_spawn_name: String = "default"
var room_title: String = "CALIFORNIA COAST HIGHWAY — BACKSEAT SHOOTER"

# Loaded textures & font
var _tex: Dictionary = {}
var _font: Font = null
var _cam: Camera2D = null
var _overlay_layer: CanvasLayer = null
var _overlay_root: ColorRect = null

# Mode: "PLAYING" | "PAUSED" | "MILESTONE" | "VICTORY" | "GAMEOVER" | "TRANSITIONING"
var mode: String = "PLAYING"
var leg_index: int = 0
var route_branch: String = "A"
var route_theme: String = "malibu_coast"
var route_code: String = "CA-1 NORTH"
var curve_mult: float = 1.15
var leg_miles_start: int = 0
var leg_miles_end: int = 195
var current_mile: int = 0
var current_landmark_text: String = "LOS ANGELES"

var leg_time: float = 0.0
var leg_duration: float = 46.0
var beat_index: int = -1
var current_beat_label: String = ""
var beat_markers: Array[float] = []
var intro_banner: Dictionary = {}
var triggered_landmarks: Dictionary = {}

#Milestone arrival auto-advance timer
var milestone_timer: float = 0.0
var milestone_target_room: String = ""

# Winding & Hilly 40-Strip Highway Physics
var elapsed: float = 0.0
var road_scroll: float = 0.0
var road_curve: float = 0.0
var road_curve_vel: float = 0.0
var target_curve: float = 0.45
var curve_timer: float = 2.2
var last_curve_sign: float = 1.0
var road_hill: float = 0.0
var target_hill: float = 4.0
var hill_timer: float = 2.8

# Station-wagon cabin motion & centrifugal air-freshener pendulum
var bump_y: float = 0.0
var bump_vel: float = 0.0
var bump_timer: float = 1.4
var tree_angle: float = 0.0
var tree_vel: float = 0.0
var wiper_angle: float = 0.78
var wiper_timer: float = 0.0
var shake: float = 0.0
var hitstop: float = 0.0

# Combat, Hype & Relic Timers
var hype: float = 20.0
var time_since_kill: float = 0.0
var streak: int = 0
var best_streak: int = 0
var streak_pop: float = 0.0
var scrap_pop: float = 0.0
var cash_pop: float = 0.0
var leg_scrap_earned: int = 0
var leg_cash_earned: int = 0
var tamagotchi_timer: float = 18.0

var total_kills: int = 0
var total_intercepts: int = 0
var total_dodges: int = 0
var total_grenades_thrown: int = 0
var total_charged_blasts: int = 0

# 3 Weapon Slots, Clips & Heat
var active_slot: int = 1
var ammo_by_slot: Dictionary = {1: 6, 2: 6, 3: 6}
var reload_timer: float = 0.0
var reload_max: float = 0.65
var gatling_heat: float = 0.0
var overheat_timer: float = 0.0
var fire_cooldown: float = 0.0
var recoil: float = 0.0
var muzzle_flash: float = 0.0
var stun_timer: float = 0.0
var hit_invuln: float = 0.0

# Right-Click Charged Finger-Gun AOE State
var finger_charging: bool = false
var finger_charge_timer: float = 0.0
var finger_charge_pct: float = 0.0
var finger_charge_ready: bool = false
var finger_charge_count: int = 0
var finger_charge_radius: float = 0.0
var rmb_locked: bool = false

# Ducking & Throwables
var duck_held: bool = false
var duck_amount: float = 0.0
var duck_hold_time: float = 0.0
var dodge_flash: float = 0.0
var grenade_cooldown: float = 0.0

# Input state
var mouse_pos: Vector2 = Vector2(CENTER_X, 360.0)
var lmb_held: bool = false

# Entities
var enemies: Array = []
var scenery: Array = []
var projectiles: Array = []
var player_grenades: Array = []
var stink_clouds: Array = []
var rolling_logs: Array = []
var tracers: Array = []
var particles: Array = []
var popups: Array = []
var delayed_shots: Array = []

# Final Boss State (GOLIATH MK-IV LOGGING-MECH HAULER)
var boss_active: bool = false
var boss_spawned: bool = false
var boss_defeated_anim: float = 0.0
var boss_firework_timer: float = 0.0
var boss: Dictionary = {}

var enemy_spawn_timer: float = 1.25
var scenery_spawn_timer: float = 0.22
var milepost_timer: float = 0.12
var redwood_pillar_timer: float = 0.15
var global_shot_cooldown: float = 0.55
var next_id: int = 1

func _ready() -> void:
	_font = ThemeDB.fallback_font
	GameState.patience_paused = true

	_cam = Camera2D.new()
	_cam.position = Vector2(CENTER_X, H * 0.5)
	_cam.enabled = true
	add_child(_cam)
	_cam.make_current()

	_load_textures()
	_build_overlay_layer()
	_start_leg(clampi(GameState.current_leg_index, 0, LEG_TRACKS.size() - 1))

func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	GameState.patience_paused = false
	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_vehicle_driving(false)

func _load_textures() -> void:
	var manifest: Dictionary = {
		"cockpit":              "cockpit_frame.png",
		"bg_desert":            "bg_desert.jpg",
		"bg_coast":             "bg_coast.jpg",
		"bg_redwoods":          "bg_redwoods.jpg",
		"enemy_sedan":          "enemy_sedan.png",
		"enemy_minivan":        "enemy_minivan.png",
		"enemy_police":         "enemy_police.png",
		"enemy_semi":           "enemy_semi.png",
		"enemy_chopper":        "enemy_chopper.png",
		"enemy_taco":           "enemy_taco.png",
		"enemy_goliath_boss":   "enemy_goliath_boss.png",
		"prop_rocket":          "prop_rocket.png",
		"prop_billboard":       "prop_billboard.png",
		"prop_tree":            "prop_tree.png",
		"wep_finger1":          "wep_finger1.png",
		"wep_finger2":          "wep_finger2.png",
		"wep_finger3":          "wep_finger3.png",
		"wep_soda":             "wep_soda.png",
		"wep_sniper":           "wep_sniper.png",
		"wep_gatling":          "wep_gatling.png",
		"wep_shield":           "wep_shield.png",
		"wep_soaker":           "wep_soaker.png",
		"wep_roman":            "wep_roman.png",
		"throw_fizz_bomb":      "throw_fizz_bomb.png",
		"throw_water_cluster":  "throw_water_cluster.png",
		"throw_stink_pinecone": "throw_stink_pinecone.png",
		"hwy_goldengate_tower": "hwy_goldengate_tower.png",
		"hwy_redwood_trunk":    "hwy_redwood_trunk.png",
		"hwy_lifeguard_surf":   "hwy_lifeguard_surf.png",
		"hwy_fruit_stand":      "hwy_fruit_stand.png",
		"hwy_sasquatch_sign":   "hwy_sasquatch_sign.png",
		"hwy_rolling_log":      "hwy_rolling_log.png",
		"hwy_boss_crane":       "hwy_boss_crane.png",
		"hwy_pelican_turret":   "hwy_pelican_turret.png"
	}
	for key in manifest.keys():
		var k_str: String = str(key)
		var res_path: String = "res://assets/highway/" + str(manifest[key])
		if not OS.has_feature("editor") and ResourceLoader.exists(res_path):
			var packed_tex: Variant = load(res_path)
			if packed_tex is Texture2D:
				_tex[k_str] = packed_tex
				continue
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if not OS.has_feature("web") and FileAccess.file_exists(abs_path):
			var img: Image = Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				if k_str.begins_with("hwy_"):
					_clean_highway_chroma(img, k_str == "hwy_goldengate_tower")
				_tex[k_str] = ImageTexture.create_from_image(img)
				continue
		if ResourceLoader.exists(res_path):
			var loaded: Variant = load(res_path)
			if loaded is Texture2D:
				_tex[k_str] = loaded

func _clean_highway_chroma(img: Image, is_orange_tower: bool = false) -> void:
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var iw: int = img.get_width()
	var ih: int = img.get_height()
	for y in range(ih):
		for x in range(iw):
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.01:
				if c.r > 0.72 and c.b > 0.68 and c.g < 0.34 and (c.r - c.g) > 0.44 and (c.b - c.g) > 0.40:
					img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
				elif is_orange_tower and c.r > 0.48 and c.b > c.g + 0.08:
					if c.b > c.g + 0.24:
						img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
					else:
						img.set_pixel(x, y, Color(c.r * 0.85, c.g, c.g * 0.72, c.a * 0.75))
				elif c.r > 0.64 and c.b > 0.60 and c.g < 0.40 and (c.r - c.g) > 0.33 and (c.b - c.g) > 0.31:
					var lum: float = (c.r + c.b) * 0.32
					img.set_pixel(x, y, Color(lum, lum, lum, minf(c.a, c.g * 2.1)))

func _build_overlay_layer() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 40
	add_child(_overlay_layer)

	_overlay_root = ColorRect.new()
	_overlay_root.visible = false
	_overlay_root.color = Color(0.06, 0.04, 0.03, 0.76)
	_overlay_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.add_child(_overlay_root)

func _get_leg_config() -> Dictionary:
	var idx: int = clampi(leg_index, 0, GameState.CALIFORNIA_LEGS.size() - 1)
	return GameState.CALIFORNIA_LEGS[idx]

func _start_leg(idx: int) -> void:
	leg_index = clampi(idx, 0, LEG_TRACKS.size() - 1)
	GameState.current_leg_index = leg_index
	route_branch = "B" if GameState.selected_route_branch == "B" else "A"

	var leg_cfg: Dictionary = _get_leg_config()
	var br_key: String = "branch_B" if route_branch == "B" else "branch_A"
	var br_cfg: Dictionary = leg_cfg.get(br_key, leg_cfg["branch_A"])

	route_theme = str(br_cfg.get("theme", "malibu_coast"))
	route_code = str(br_cfg.get("code", "CA-1 NORTH"))
	curve_mult = float(br_cfg.get("curve_mult", 1.15))
	leg_miles_start = int(leg_cfg.get("miles_start", 0))
	leg_miles_end = int(leg_cfg.get("miles_end", 195))
	current_mile = leg_miles_start
	GameState.total_miles_driven = maxi(GameState.total_miles_driven, current_mile)
	room_title = "%s — %s" % [route_code, str(br_cfg.get("name", "CALIFORNIA COAST"))]

	# Leg 3 Branch B route bonus: +2 Bonus Gun-Tape Armor on All Equipped Guns!
	if leg_index == 2 and route_branch == "B":
		if not GameState.crafted_weapon.is_empty():
			var d2: int = mini(9, int(GameState.crafted_weapon.get("durability", 4)) + 2)
			GameState.crafted_weapon["durability"] = d2
			GameState.crafted_weapon["max_durability"] = maxi(int(GameState.crafted_weapon.get("max_durability", d2)), d2)
		if not GameState.secondary_weapon.is_empty():
			var d3: int = mini(9, int(GameState.secondary_weapon.get("durability", 4)) + 2)
			GameState.secondary_weapon["durability"] = d3
			GameState.secondary_weapon["max_durability"] = maxi(int(GameState.secondary_weapon.get("max_durability", d3)), d3)

	var leg: Dictionary = LEG_TRACKS[leg_index]
	mode = "PLAYING"
	_overlay_root.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

	leg_time = 0.0
	leg_duration = float(leg["duration"])
	beat_index = -1
	beat_markers.clear()
	var beats_arr: Array = leg["beats"]
	for b in beats_arr:
		var b_dict: Dictionary = b
		beat_markers.append(float(b_dict["at"]) / leg_duration)

	triggered_landmarks.clear()
	leg_scrap_earned = 0
	leg_cash_earned = 0
	tamagotchi_timer = 18.0
	milestone_timer = 0.0
	milestone_target_room = ""

	if leg_index > 0 and GameState.hearts < GameState.max_hearts:
		GameState.hearts = mini(GameState.max_hearts, GameState.hearts + 1)
		GameState.stats_changed.emit()

	# Foam-Ear Walkman relic starts every leg HYPED!
	if GameState.has_relic("walkman_headphones"):
		hype = 58.0
	elif GameState.has_wrist_charm or GameState.has_relic("wrist_slingshot"):
		hype = 30.0
	else:
		hype = 20.0

	time_since_kill = 0.0
	reload_timer = 0.0
	gatling_heat = 0.0
	overheat_timer = 0.0
	fire_cooldown = 0.0
	grenade_cooldown = 0.0
	stun_timer = 0.0
	hit_invuln = 0.0
	duck_held = false
	duck_amount = 0.0
	duck_hold_time = 0.0
	lmb_held = false
	_cancel_finger_charge(true)

	# Start with Primary 2x4 if crafted, else Backup 2x4, else Finger Guns
	if not GameState.crafted_weapon.is_empty():
		active_slot = 2
	elif not GameState.secondary_weapon.is_empty():
		active_slot = 3
	else:
		active_slot = 1

	var f_tier: Dictionary = _get_finger_tier()
	ammo_by_slot[1] = int(f_tier["clip_size"])
	if not GameState.crafted_weapon.is_empty():
		var c2: Dictionary = _get_weapon_stats_for_slot(2)
		ammo_by_slot[2] = int(c2["clip_size"])
	else:
		ammo_by_slot[2] = 0
	if not GameState.secondary_weapon.is_empty():
		var c3: Dictionary = _get_weapon_stats_for_slot(3)
		ammo_by_slot[3] = int(c3["clip_size"])
	else:
		ammo_by_slot[3] = 0

	road_curve = 0.18 * curve_mult
	road_curve_vel = 0.0
	target_curve = 0.65 * curve_mult
	last_curve_sign = 1.0
	curve_timer = 2.2
	road_hill = 0.0
	target_hill = 5.0
	hill_timer = 2.6

	enemies.clear()
	scenery.clear()
	projectiles.clear()
	player_grenades.clear()
	stink_clouds.clear()
	rolling_logs.clear()
	tracers.clear()
	particles.clear()
	popups.clear()
	delayed_shots.clear()

	boss_active = false
	boss_spawned = false
	boss_defeated_anim = 0.0
	boss_firework_timer = 0.0
	boss.clear()

	enemy_spawn_timer = 1.15
	scenery_spawn_timer = 0.18
	milepost_timer = 0.12
	redwood_pillar_timer = 0.12
	global_shot_cooldown = 0.55

	# Pre-seed distant roadside props so the highway feels alive from frame 1!
	for pre_i in range(4):
		_spawn_scenery(0.28 + float(pre_i) * 0.18)

	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, hype >= 85.0)
	MusicEngine.set_vehicle_driving(true)

	_advance_beat(0)
	_update_landmark_odometer()

# ---- WINDING & UNDULATING 40-STRIP HIGHWAY PROJECTION ----

func get_road_center_x(depth: float) -> float:
	var d: float = clampf(depth, 0.0, 1.05)
	return CENTER_X + road_curve * pow(maxf(0.0, 1.0 - d), 2.1) * 295.0

func get_road_ground_y(depth: float) -> float:
	var d: float = maxf(0.015, depth)
	var p: float = pow(d, 1.46)
	var base_gy: float = HORIZON_Y + (ROAD_BOTTOM_Y - HORIZON_Y) * p
	var clamped_d: float = clampf(d, 0.0, 1.0)
	var hill_off: float = road_hill * (sin(clamped_d * PI) * 0.85 + (1.0 - clamped_d) * 0.55)
	return base_gy + hill_off

func _project(lane_x: float, depth: float, height_world: float = 0.0) -> Dictionary:
	var d: float = maxf(0.015, depth)
	var p: float = pow(d, 1.46)
	var gy: float = get_road_ground_y(d)
	var road_hw: float = 46.0 + 452.0 * p
	var sx: float = get_road_center_x(d) + lane_x * road_hw
	var sc: float = 0.13 + 1.09 * p
	var sy: float = gy - height_world * sc
	return {"x": sx, "y": sy, "ground_y": gy, "scale": sc, "road_hw": road_hw}

func _get_leg_progress() -> float:
	return clampf(leg_time / maxf(1.0, leg_duration), 0.0, 1.0)

func _is_bixby_crossing() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 1 and route_theme == "big_sur_bixby" and p >= 0.38 and p <= 0.68

func _is_golden_gate_crossing() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 2 and p < 0.38

func _is_redwood_forest() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 2 and p >= 0.38

func _update_landmark_odometer() -> void:
	var p: float = _get_leg_progress()
	if boss_active and not boss.is_empty():
		var boss_pct: float = 1.0 - clampf(float(boss.get("hp", 0.0)) / maxf(1.0, float(boss.get("max_hp", 1.0))), 0.0, 1.0)
		current_mile = roundi(lerpf(605.0, 615.0, boss_pct))
	elif leg_index == 2:
		var mapped_p: float = clampf(p / 0.68, 0.0, 1.0)
		current_mile = roundi(lerpf(float(leg_miles_start), 605.0, mapped_p))
	else:
		current_mile = roundi(lerpf(float(leg_miles_start), float(leg_miles_end), p))
	GameState.total_miles_driven = maxi(GameState.total_miles_driven, current_mile)

	# Determine authentic active landmark callout text
	if leg_index == 0:
		if route_theme == "malibu_coast":
			if p < 0.24:
				current_landmark_text = "PASSING: SANTA MONICA PIER"
			elif p < 0.52:
				current_landmark_text = "CRUISING: MALIBU SURF BLUFFS"
			elif p < 0.76:
				current_landmark_text = "PASSING: SANTA BARBARA COAST"
			else:
				current_landmark_text = "APPROACHING: MORRO ROCK!"
				_trigger_landmark_postcard("morro_rock", "LANDMARK AHEAD!", "MORRO ROCK MONOLITH — MILE 180", "576-ft ancient volcanic sea stack rising ahead at Morro Bay!", Color("#4cc9f0"))
		else:
			if p < 0.28:
				current_landmark_text = "ENTERING: SAN FERNANDO PASS"
			elif p < 0.68:
				current_landmark_text = "CROSSING: VASQUEZ ROCKS CANYON!"
				_trigger_landmark_postcard("vasquez", "LANDMARK!", "VASQUEZ ROCKS — CANYON EXPRESS", "Famous tilted red-sandstone slabs! Heavy convoys drop +35% Bonus Scrap!", Color("#ff9f1c"))
			else:
				current_landmark_text = "DESCENDING TO: MORRO BAY!"
	elif leg_index == 1:
		if route_theme == "big_sur_bixby":
			if p < 0.38:
				current_landmark_text = "CLIMBING: RAGGED POINT & BIG SUR"
			elif p <= 0.68:
				current_landmark_text = "CROSSING: BIXBY CREEK BRIDGE!"
				_trigger_landmark_postcard("bixby", "ICONIC LANDMARK!", "CROSSING: BIXBY CREEK BRIDGE!", "260-ft high Art-Deco white concrete arch soaring above the Big Sur surf!", Color("#4cc9f0"))
			else:
				current_landmark_text = "APPROACHING: MONTEREY BAY!"
		else:
			if p < 0.38:
				current_landmark_text = "SALINAS VALLEY ARTICHOKE TRAIL"
			elif p < 0.65:
				current_landmark_text = "CASTROVILLE ROADSIDE STANDS!"
			else:
				current_landmark_text = "PASSING: SANTA CRUZ GIANT DIPPER!"
				_trigger_landmark_postcard("dipper", "BOARDWALK LANDMARK!", "SANTA CRUZ GIANT DIPPER COASTER!", "1924 wooden seaside roller-coaster silhouette on the way into Monterey!", Color("#ff477e"))
	else:
		if boss_active:
			current_landmark_text = "AVENUE OF THE GIANTS • FINAL BOSS!"
		elif p < 0.38:
			current_landmark_text = "CROSSING: GOLDEN GATE BRIDGE!"
		else:
			current_landmark_text = "ENTERING: HUMBOLDT DRIVE-THRU REDWOODS!"

func _trigger_landmark_postcard(key: String, tag: String, title: String, tip: String, accent: Color) -> void:
	if triggered_landmarks.has(key):
		return
	triggered_landmarks[key] = true
	if intro_banner.is_empty() or float(intro_banner.get("timer", 0.0)) <= 0.6:
		intro_banner = {"tag": tag, "title": title, "tip": tip, "accent": accent, "timer": 3.8}
		AudioSynth.play_relic_chime()

# ---- WEAPON STATS & PASSIVE BUFFS (SLOTS 1, 2, 3 + RELICS + RADIO) ----

func _get_finger_tier() -> Dictionary:
	var idx: int = clampi(GameState.finger_level - 1, 0, FINGER_TIERS.size() - 1)
	return FINGER_TIERS[idx]

func _get_slot_weapon_dict(slot: int) -> Dictionary:
	if slot == 2:
		return GameState.crafted_weapon
	elif slot == 3:
		return GameState.secondary_weapon
	return {}

func _get_crit_passive_mult() -> float:
	var mult: float = 1.0
	if GameState.has_relic("pog_slammer"):
		mult += 0.25
	if GameState.car_radio_id == "surf_spy":
		mult += 0.15
	return mult

func _get_hype_gain_mult() -> float:
	return 1.30 if GameState.car_radio_id == "synth_cruise" else 1.0

func _get_weapon_stats_for_slot(slot: int) -> Dictionary:
	var cw: Dictionary = _get_slot_weapon_dict(slot)
	var c_id: String = str(cw.get("chassis_id", "tube_cannon"))
	var p_id: String = str(cw.get("payload_id", "mentos_fizz"))
	var g_id: String = str(cw.get("gadget_id", "none"))

	var sprite_key: String = str(cw.get("sprite_key", "wep_soda"))
	var clip_size: int = maxi(3, int(cw.get("clip_size", 6)))
	var reload_t: float = 0.88
	var spread: float = 10.0
	var splash: float = float(cw.get("splash", 48.0))
	var armor_pierce: float = float(cw.get("armor_pierce", 0.85))
	var crit_bonus: float = float(cw.get("crit_bonus", 1.75))
	var pellets: int = maxi(1, int(cw.get("pellets", 1)))
	var intercept_bonus: float = 12.0
	var interrupts_big: bool = false
	var preserves_streak: bool = false
	var uses_heat: bool = false
	var auto_fire: bool = true
	var proj_col: Color = cw.get("proj_color", Color("#52e068"))
	var accent_col: Color = cw.get("accent_color", Color("#52e068"))
	var sfx: Array = ["FZZZ-BOOM!", "KA-FIZZ!", "SPLA-BOOM!"]

	match c_id:
		"tube_cannon":
			sprite_key = "wep_soda"
			reload_t = 0.88
			spread = 10.0
			splash = maxf(splash, 78.0)
			sfx = ["FZZZ-BOOM!", "KA-FIZZ!", "SPLA-BOOM!"]
		"tp_sniper":
			sprite_key = "wep_sniper"
			reload_t = 0.84
			spread = 0.0
			interrupts_big = true
			sfx = ["THWIP!", "CRACK-ZAP!", "BULLSEYE!"]
		"band_gatling":
			sprite_key = "wep_gatling"
			reload_t = 0.92
			spread = 24.0
			intercept_bonus = 24.0
			sfx = ["TWANG!", "SNAP!", "ZIP!"]
		"box_shotgun":
			sprite_key = "wep_shield"
			reload_t = 0.82
			spread = 24.0
			pellets = maxi(4, pellets)
			intercept_bonus = 22.0
			preserves_streak = true
			sfx = ["KRUNCH!", "FLAK-POW!", "THOOM!"]
		"soaker_lance":
			sprite_key = "wep_soaker"
			reload_t = 0.76
			spread = 3.5
			intercept_bonus = 16.0
			sfx = ["SPLSHH!", "HYDRO-JET!", "SOAKED!"]
		"roman_launcher":
			sprite_key = "wep_roman"
			reload_t = 0.88
			spread = 18.0
			pellets = maxi(3, pellets)
			splash = maxf(splash, 74.0)
			interrupts_big = true
			sfx = ["FWOOSH-POP!", "STAR-BOOM!", "KRA-POW!"]

	match p_id:
		"mentos_fizz":
			splash += 18.0
		"jawbreaker_slug":
			armor_pierce = maxf(1.05, armor_pierce)
			crit_bonus += 0.15
		"rubber_swarm":
			intercept_bonus += 20.0
		"static_zapper":
			interrupts_big = true
		"hot_sauce":
			splash += 14.0
		"pop_rocks":
			splash += 22.0

	match g_id:
		"tape_wrap":
			reload_t *= 0.82
		"scope_tube":
			spread *= 0.48
			crit_bonus += 0.25
			interrupts_big = true
		"fizz_tank":
			splash += 18.0
		"walkman_amp":
			reload_t *= 0.90
		"alarm_bell":
			reload_t *= 0.76

	var dmg: float = float(cw.get("damage", 36))
	var rate: float = float(cw.get("fire_rate", 0.40))
	var max_d: int = int(cw.get("max_durability", cw.get("durability", 4)))
	if not cw.has("max_durability"):
		cw["max_durability"] = max_d

	return {
		"is_finger": false,
		"slot": slot,
		"chassis_id": c_id,
		"payload_id": p_id,
		"gadget_id": g_id,
		"name": str(cw.get("name", "2x4 GUN")),
		"sprite_key": sprite_key,
		"damage": dmg,
		"fire_rate": rate,
		"clip_size": clip_size,
		"reload_time": reload_t,
		"spread": spread,
		"splash": splash,
		"splash_dmg": roundf(dmg * 0.52),
		"pellets": pellets,
		"armor_pierce": armor_pierce,
		"crit_bonus": crit_bonus,
		"intercept_bonus": intercept_bonus,
		"interrupts_big": interrupts_big,
		"preserves_streak": preserves_streak,
		"uses_heat": uses_heat,
		"auto": auto_fire,
		"color": accent_col,
		"beam_color": proj_col,
		"sfx": sfx
	}

func _get_active_weapon() -> Dictionary:
	var st: Dictionary
	if active_slot in [2, 3] and not _get_slot_weapon_dict(active_slot).is_empty():
		st = _get_weapon_stats_for_slot(active_slot)
	else:
		active_slot = 1
		var t: Dictionary = _get_finger_tier().duplicate()
		t["is_finger"] = true
		t["slot"] = 1
		t["chassis_id"] = "finger"
		t["payload_id"] = "finger"
		t["gadget_id"] = "none"
		t["pellets"] = 1
		t["crit_bonus"] = 1.50
		t["intercept_bonus"] = 4.0
		t["interrupts_big"] = false
		t["preserves_streak"] = false
		t["uses_heat"] = false
		if GameState.has_wrist_charm or GameState.has_relic("wrist_slingshot"):
			t["fire_rate"] = maxf(0.08, float(t["fire_rate"]) * 0.86)
		st = t

	# Car Radio Skate Punk buff: +15% Fire Rate
	if GameState.car_radio_id == "skate_punk":
		st["fire_rate"] = maxf(0.055, float(st["fire_rate"]) * 0.87)

	# Relic + Surf Radio Weak-Spot Crit Damage passives
	st["crit_bonus"] = float(st["crit_bonus"]) * _get_crit_passive_mult()

	if hype >= 85.0:
		st["damage"] = roundf(float(st["damage"]) * 1.25)
		st["fire_rate"] = maxf(0.055, float(st["fire_rate"]) * 0.80)
	elif hype >= 50.0:
		st["fire_rate"] = maxf(0.06, float(st["fire_rate"]) * 0.84)
	return st

func _get_current_beat() -> Dictionary:
	var leg: Dictionary = LEG_TRACKS[leg_index % LEG_TRACKS.size()]
	var beats: Array = leg["beats"]
	var bi: int = clampi(beat_index, 0, beats.size() - 1)
	return beats[bi]

# ---- INPUT HANDLING ----

func _unhandled_input(event: InputEvent) -> void:
	if mode == "TRANSITIONING":
		return

	if mode == "MILESTONE":
		if event is InputEventKey:
			var mke: InputEventKey = event as InputEventKey
			if mke.pressed and not mke.echo and mke.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
				_proceed_from_milestone()
				get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion:
		mouse_pos = get_local_mouse_position()
		mouse_pos.x = clampf(mouse_pos.x, 0.0, W)
		mouse_pos.y = clampf(mouse_pos.y, 0.0, H)
		return

	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.keycode == KEY_ESCAPE and ke.pressed and not ke.echo:
			if mode == "PLAYING":
				_open_pause_menu()
			elif mode == "PAUSED":
				_resume_from_pause()
			get_viewport().set_input_as_handled()
			return

		if mode != "PLAYING":
			return

		if ke.keycode in [KEY_SPACE, KEY_S, KEY_DOWN, KEY_SHIFT]:
			if ke.pressed and not ke.echo:
				_begin_duck()
			elif not ke.pressed:
				_release_duck()
			get_viewport().set_input_as_handled()
		elif ke.pressed and not ke.echo:
			if ke.keycode == KEY_G or ke.keycode == KEY_E:
				_throw_grenade()
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_R:
				_start_reload(false)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_1:
				_swap_slot(1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_2:
				_swap_slot(2)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_3:
				_swap_slot(3)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_Q:
				_cycle_weapon_slot(1)
				get_viewport().set_input_as_handled()

	elif event is InputEventMouseButton and mode == "PLAYING":
		var mb: InputEventMouseButton = event as InputEventMouseButton
		mouse_pos = get_local_mouse_position()
		mouse_pos.x = clampf(mouse_pos.x, 0.0, W)
		mouse_pos.y = clampf(mouse_pos.y, 0.0, H)

		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if mb.pressed:
				_cycle_weapon_slot(-1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed:
				_cycle_weapon_slot(1)
		elif mb.button_index == MOUSE_BUTTON_MIDDLE and mb.pressed:
			_throw_grenade()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_begin_finger_charge()
			else:
				_release_finger_charge()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _check_bottom_hud_clicks(mouse_pos):
					return
				lmb_held = true
				_handle_fire()
			else:
				lmb_held = false

func _check_bottom_hud_clicks(pt: Vector2) -> bool:
	if pt.y <= 564.0:
		return false
	var has_slot3: bool = not GameState.secondary_weapon.is_empty()
	if has_slot3:
		if pt.x >= 26.0 and pt.x <= 126.0:
			_swap_slot(1)
			return true
		elif pt.x >= 134.0 and pt.x <= 234.0:
			_swap_slot(2)
			return true
		elif pt.x >= 242.0 and pt.x <= 342.0:
			_swap_slot(3)
			return true
		elif pt.x >= 350.0 and pt.x <= 440.0:
			_throw_grenade()
			return true
	else:
		if pt.x >= 36.0 and pt.x <= 148.0:
			_swap_slot(1)
			return true
		elif pt.x >= 160.0 and pt.x <= 272.0:
			_swap_slot(2)
			return true
		elif pt.x >= 284.0 and pt.x <= 376.0:
			_throw_grenade()
			return true
	return false

func _cycle_weapon_slot(dir: int) -> void:
	var avail: Array[int] = [1]
	if not GameState.crafted_weapon.is_empty():
		avail.append(2)
	if not GameState.secondary_weapon.is_empty():
		avail.append(3)
	if avail.size() <= 1:
		return
	var cur_idx: int = avail.find(active_slot)
	if cur_idx < 0:
		cur_idx = 0
	var next_idx: int = posmod(cur_idx + dir, avail.size())
	_swap_slot(avail[next_idx])

# ---- COMBAT ACTIONS (SLOTS, DUCK-RELOAD, RMB CHARGE, 3 THROWABLES, MODULAR FIRE) ----

func _swap_slot(slot: int) -> void:
	if slot == 2 and GameState.crafted_weapon.is_empty():
		var msg: String = "SLOT [2] 2x4 BROKE! FORGE AT PIT STOP" if GameState.has_ever_crafted else "FORGE PRIMARY 2x4 GUN AT PIT STOP!"
		_add_popup(msg, 220.0, 540.0, 19, Color("#ff595e"), false, INK, 0.85)
		AudioSynth.play_empty()
		return
	if slot == 3 and GameState.secondary_weapon.is_empty():
		_add_popup("NO BACKUP 2x4 IN SLOT [3]!", 280.0, 540.0, 19, Color("#ffd23f"), false, INK, 0.80)
		AudioSynth.play_empty()
		return
	if finger_charging:
		_cancel_finger_charge(false)
	active_slot = slot
	reload_timer = 0.0
	var wep: Dictionary = _get_active_weapon()
	var max_c: int = int(wep["clip_size"])
	if int(ammo_by_slot.get(slot, 0)) <= 0:
		ammo_by_slot[slot] = max_c
	AudioSynth.play_duck(false)

func _begin_duck() -> void:
	if not duck_held:
		if finger_charging:
			_cancel_finger_charge(true)
			rmb_locked = true
		AudioSynth.play_duck(true)
		_start_reload(true)
	duck_held = true

func _release_duck() -> void:
	if duck_held:
		AudioSynth.play_duck(false)
	duck_held = false

func _start_reload(instant: bool) -> void:
	var wep: Dictionary = _get_active_weapon()
	var max_clip: int = int(wep["clip_size"])
	var cur: int = int(ammo_by_slot.get(active_slot, max_clip))
	if cur >= max_clip and reload_timer <= 0.0:
		return
	if instant:
		ammo_by_slot[active_slot] = max_clip
		reload_timer = 0.0
		AudioSynth.play_reload(true)
		_add_popup("DUCK RELOAD!", 640.0, 345.0, 32, Color("#5cf2ff"), false, INK, 0.65)
	elif reload_timer <= 0.0:
		reload_max = float(wep["reload_time"])
		reload_timer = reload_max
		AudioSynth.play_reload(false)

func _cancel_finger_charge(silent: bool) -> void:
	if finger_charging and not silent:
		AudioSynth.play_empty()
	finger_charging = false
	finger_charge_timer = 0.0
	finger_charge_pct = 0.0
	finger_charge_ready = false
	finger_charge_count = 0
	finger_charge_radius = 0.0

func _begin_finger_charge() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or rmb_locked:
		return
	if active_slot != 1:
		# Conveniently auto-swap to Finger Guns [1] or notify if player presses RMB!
		_swap_slot(1)
	if reload_timer > 0.0:
		return
	var avail: int = int(ammo_by_slot.get(1, 0))
	if avail < 2:
		AudioSynth.play_empty()
		_start_reload(false)
		_add_popup("NEED 2+ CLIPS! [SPACE] RELOAD", 640.0, 340.0, 26, Color("#ff595e"), false, INK, 0.75)
		return
	finger_charging = true
	finger_charge_timer = 0.0
	finger_charge_pct = 0.0
	finger_charge_ready = false
	finger_charge_count = avail
	finger_charge_radius = minf(220.0, 72.0 + float(avail) * 16.0)

func _release_finger_charge() -> void:
	rmb_locked = false
	if not finger_charging:
		return
	var was_ready: bool = finger_charge_ready
	var avail: int = int(ammo_by_slot.get(1, 0))
	if not was_ready or avail < 2 or duck_amount > 0.35 or stun_timer > 0.0:
		_cancel_finger_charge(false)
		return

	var n: int = clampi(avail, 2, 12)
	var wep: Dictionary = _get_active_weapon()
	var brace_mult: float = 1.20 if (GameState.has_relic("wrist_slingshot") or GameState.has_wrist_charm) else 1.0
	var blast_r: float = minf(220.0, 72.0 + float(n) * 16.0)
	var core_dmg: float = roundf(float(wep["damage"]) * (1.25 + float(n) * 0.68) * brace_mult)
	var outer_dmg: float = roundf(core_dmg * 0.72)
	var hit_pos: Vector2 = mouse_pos

	_cancel_finger_charge(true)
	ammo_by_slot[1] = 0
	reload_max = float(wep["reload_time"])
	reload_timer = reload_max
	recoil = 1.35
	muzzle_flash = 0.14
	shake = maxf(shake, 11.0 + float(n) * 1.4)
	total_charged_blasts += 1

	AudioSynth.play_charged_boom(n)

	var aim_ox: float = (mouse_pos.x - CENTER_X) * 0.22
	var aim_oy: float = (mouse_pos.y - 380.0) * 0.14
	tracers.append({
		"p1": Vector2(835.0 + aim_ox, 550.0 + aim_oy),
		"p2": hit_pos,
		"color": Color("#ffd23f"),
		"width": 16.0 + float(n) * 1.5,
		"life": 0.18, "max_life": 0.18
	})
	_spawn_explosion(hit_pos, 18 + n * 2, [Color("#ffd23f"), Color("#5cf2ff"), Color("#ff7b29"), Color.WHITE])
	_add_popup("MEGA-PEW x%d!!" % n, hit_pos.x, hit_pos.y - 26.0, 38 + mini(12, n), Color("#ffd23f"), true, INK, 0.85)

	_apply_aoe_blast(hit_pos, blast_r, core_dmg, outer_dmg, Color("#ffd23f"), true, false)

# ---- ALL 3 HOMEMADE THROWABLES (FIZZ BOMB, 3x WATER CLUSTER, SAP STINK-PINECONE) ----

func _throw_grenade() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or grenade_cooldown > 0.0:
		return
	if GameState.grenades <= 0:
		AudioSynth.play_empty()
		_add_popup("NO THROWABLES! CRAFT/BUY AT PIT STOP", 380.0, 560.0, 20, Color("#ff595e"), false, INK, 0.8)
		return
	GameState.grenades = maxi(0, GameState.grenades - 1)
	GameState.stats_changed.emit()
	grenade_cooldown = 0.48
	total_grenades_thrown += 1

	var t_type: String = GameState.throwable_type
	if not GameState.THROWABLES.has(t_type):
		t_type = "fizz_bomb"

	var start: Vector2 = Vector2(CENTER_X + (mouse_pos.x - CENTER_X) * 0.25, 680.0)
	AudioSynth.play_grenade_throw()

	if t_type == "water_cluster":
		# Toss 3 colorful hydro balloons simultaneously across Left, Center & Right lanes!
		var offsets: Array[Vector2] = [Vector2(-132.0, 10.0), Vector2(0.0, -6.0), Vector2(132.0, 10.0)]
		var b_cols: Array[Color] = [Color("#4cc9f0"), Color("#ff477e"), Color("#ffd23f")]
		for bi in range(3):
			var tgt: Vector2 = Vector2(clampf(mouse_pos.x + offsets[bi].x, 150.0, 1130.0), clampf(mouse_pos.y + offsets[bi].y, 210.0, 545.0))
			player_grenades.append({
				"kind": "water_cluster",
				"tint": b_cols[bi],
				"is_primary": (bi == 1),
				"start": start,
				"target": tgt,
				"pos": start,
				"progress": 0.0,
				"flight_time": 0.44 + float(bi) * 0.03,
				"arc_h": 165.0 + float(bi % 2) * 22.0,
				"rot": 0.0,
				"scale": 1.35
			})
	else:
		player_grenades.append({
			"kind": t_type,
			"tint": Color("#c9e265") if t_type == "stink_pinecone" else Color("#52e068"),
			"is_primary": true,
			"start": start,
			"target": mouse_pos,
			"pos": start,
			"progress": 0.0,
			"flight_time": 0.48,
			"arc_h": 175.0,
			"rot": 0.0,
			"scale": 1.45
		})

func _detonate_grenade(g: Dictionary) -> void:
	var gp: Vector2 = g["target"]
	var kind: String = str(g.get("kind", "fizz_bomb"))
	var t_info: Dictionary = GameState.THROWABLES.get(kind, GameState.THROWABLES["fizz_bomb"])
	var base_dmg: float = float(t_info.get("dmg", 145.0))
	var radius: float = float(t_info.get("radius", 230.0))

	hitstop = maxf(hitstop, 0.035)
	shake = maxf(shake, 14.0 if kind == "water_cluster" else 21.0)
	tree_vel += randf_range(-9.0, 9.0)

	if kind == "water_cluster":
		AudioSynth.play_water_splash()
		var bcol: Color = g.get("tint", Color("#4cc9f0"))
		_spawn_explosion(gp, 18, [Color("#4cc9f0"), bcol, Color("#a8f9ff"), Color.WHITE])
		if bool(g.get("is_primary", false)):
			_add_popup("HYDRO CARPET SPLASH!!", gp.x, gp.y - 34.0, 38, Color("#4cc9f0"), true, Color("#1d4e89"), 0.90)
		_apply_aoe_blast(gp, 155.0, base_dmg, roundf(base_dmg * 0.75), Color("#4cc9f0"), true, false)
	elif kind == "stink_pinecone":
		AudioSynth.play_stink_cloud()
		AudioSynth.play_grenade_boom()
		_spawn_explosion(gp, 24, [Color("#c9e265"), Color("#8ac926"), Color("#ffd23f"), Color.WHITE])
		_add_popup("PINE-SAP STINK CLOUD!!", gp.x, gp.y - 34.0, 40, Color("#c9e265"), true, Color("#3a5a40"), 0.95)
		_apply_aoe_blast(gp, radius * 0.85, base_dmg, roundf(base_dmg * 0.72), Color("#c9e265"), true, true)
		stink_clouds.append({
			"pos": gp,
			"radius": 185.0,
			"timer": 4.5,
			"max_timer": 4.5,
			"tick_accum": 0.0
		})
	else:
		AudioSynth.play_grenade_boom()
		_spawn_explosion(gp, 26, [Color("#69c956"), Color("#ffd23f"), Color("#ff7b29"), Color.WHITE])
		_add_popup("FIZZ-KABOOM!!", gp.x, gp.y - 32.0, 44, Color("#ffd23f"), true, Color("#2a9d5c"), 0.95)
		_apply_aoe_blast(gp, radius * 0.88, base_dmg, roundf(base_dmg * 0.68), Color("#69c956"), true, false)

func _apply_aoe_blast(center: Vector2, blast_r: float, core_dmg: float, outer_dmg: float, pop_col: Color, interrupts: bool, applies_sap_jam: bool) -> void:
	# 1. Wipe incoming projectiles
	for i in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		if center.distance_to(Vector2(float(pr["sx"]), float(pr["sy"]))) <= blast_r * 1.12 + float(pr["sr"]):
			projectiles.remove_at(i)
			_award_intercept(pr)

	# 2. Shatter Rolling Redwood Logs
	for i in range(rolling_logs.size() - 1, -1, -1):
		var rl: Dictionary = rolling_logs[i]
		if center.distance_to(Vector2(float(rl["sx"]), float(rl["sy"]))) <= blast_r + float(rl["sr"]):
			_destroy_rolling_log(rl)

	# 3. Damage & Interrupt regular enemies
	var snap: Array = enemies.duplicate()
	for e_var in snap:
		var e: Dictionary = e_var
		if not enemies.has(e):
			continue
		var ep: Vector2 = Vector2(float(e["sx"]), float(e["sy"]))
		var d: float = center.distance_to(ep)
		if d <= blast_r + float(e["sr"]) * 0.65:
			var dmg: float = core_dmg if d <= blast_r * 0.60 else outer_dmg
			if float(e.get("sap_timer", 0.0)) > 0.0:
				dmg = roundf(dmg * 1.30)
			e["hp"] = float(e["hp"]) - dmg
			e["hit_flash"] = 0.16
			if applies_sap_jam:
				e["jam_timer"] = 4.5
				e["sap_timer"] = 4.5
			if not bool(e["is_roadside"]):
				e["depth"] = maxf(0.18, float(e["depth"]) - 0.045)
				e["recoil_bounce"] = -9.0
			if interrupts and float(e["big_charge"]) > 0.0:
				e["big_charge"] = 0.0
				e["fire_timer"] = 2.5
				AudioSynth.play_crit_ping()
				_add_popup("INTERRUPTED!", ep.x, ep.y - 54.0, 32, Color("#5cf2ff"), true, INK, 0.8)
			if float(e["hp"]) <= 0.0:
				_destroy_enemy(e)
			else:
				AudioSynth.play_hit_confirm()
				_add_popup("-%d!" % int(dmg), ep.x, ep.y - 28.0, 28, pop_col, false, INK, 0.55)

	# 4. Damage & Interrupt GOLIATH MK-IV Final Boss + Subsystems!
	if boss_active and not boss.is_empty() and float(boss.get("hp", 0.0)) > 0.0:
		_apply_boss_aoe(center, blast_r, core_dmg, outer_dmg, interrupts, applies_sap_jam)

	# 5. Smash destructible California roadside props
	for i in range(scenery.size() - 1, -1, -1):
		var sc: Dictionary = scenery[i]
		if bool(sc.get("ambient", false)):
			continue
		var pos: Dictionary = _project(float(sc["lane_x"]), float(sc["depth"]))
		var hit_h: float = float(sc.get("hit_h", 95.0))
		var sc_pt: Vector2 = Vector2(float(pos["x"]), float(pos["ground_y"]) - hit_h * float(pos["scale"]))
		if center.distance_to(sc_pt) <= blast_r * 0.90:
			_destroy_scenery(sc, pos, hit_h)

# ---- PRIMARY & BACKUP 2x4 MODULAR FIRING (MULTI-PELLET, PAYLOAD DO-TS & BOSS SUBSYSTEMS) ----

func _handle_fire() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or finger_charging:
		return
	if fire_cooldown > 0.0 or reload_timer > 0.0 or overheat_timer > 0.0:
		return

	var wep: Dictionary = _get_active_weapon()
	var clip_max: int = int(wep["clip_size"])
	var cur: int = int(ammo_by_slot.get(active_slot, clip_max))
	if cur <= 0:
		_start_reload(false)
		return
	cur -= 1
	ammo_by_slot[active_slot] = cur
	if cur == 0:
		reload_max = float(wep["reload_time"])
		reload_timer = reload_max
		AudioSynth.play_reload(false)

	fire_cooldown = float(wep["fire_rate"])
	var c_id: String = str(wep["chassis_id"])
	var p_id: String = str(wep["payload_id"])
	recoil = 0.25 if c_id == "soaker_lance" else 1.0
	muzzle_flash = 0.085
	if bool(wep["is_finger"]):
		AudioSynth.play_finger_pew(GameState.finger_level)
	else:
		AudioSynth.play_weapon_shot(c_id)

	var pellets: int = maxi(1, int(wep["pellets"]))
	var base_dmg: float = float(wep["damage"])
	# Multi-pellet weapons distribute boosted total damage across pellets (landing all pellets rewards huge punch!)
	var pellet_dmg: float = base_dmg
	if pellets >= 4:
		pellet_dmg = roundf(base_dmg * 0.36)
	elif pellets == 3:
		pellet_dmg = roundf(base_dmg * 0.46)
	elif pellets == 2:
		pellet_dmg = roundf(base_dmg * 0.62)

	var aim_ox: float = (mouse_pos.x - CENTER_X) * 0.22
	var aim_oy: float = (mouse_pos.y - 380.0) * 0.14
	var muzzle: Vector2 = Vector2(835.0 + aim_ox, 550.0 + aim_oy)

	var sfx_list: Array = wep["sfx"]
	if c_id != "band_gatling" or randf() < 0.35:
		var word: String = str(sfx_list[randi() % sfx_list.size()])
		_add_popup(word, muzzle.x - 30.0 + randf_range(-22.0, 22.0), muzzle.y - 46.0, 22 if c_id == "band_gatling" else 28, Color("#ffd23f"), false, INK, 0.32, -70.0)

	var roman_colors: Array[Color] = [Color("#ff477e"), Color("#ffd23f"), Color("#4cc9f0")]

	for pi in range(pellets):
		var spread: float = float(wep["spread"])
		var hit_pos: Vector2 = mouse_pos
		if pellets > 1:
			var fan_ang: float = (float(pi) / float(pellets)) * TAU + elapsed * 3.1
			var fan_r: float = spread * (0.45 + 0.55 * randf())
			hit_pos = mouse_pos + Vector2(cos(fan_ang), sin(fan_ang) * 0.72) * fan_r
		else:
			var ang: float = randf() * TAU
			var rad: float = sqrt(randf()) * spread
			hit_pos = mouse_pos + Vector2(cos(ang), sin(ang)) * rad

		# Subtle weak-spot magnetic snap for precision shots
		if spread <= 14.0 and pellets == 1:
			hit_pos = _snap_to_weak_spots(mouse_pos, hit_pos, 14.0 if str(wep["gadget_id"]) == "scope_tube" else 10.0)

		var tr_col: Color = roman_colors[pi % roman_colors.size()] if c_id == "roman_launcher" else Color(wep["beam_color"])
		var tr_w: float = 13.0 if float(wep["splash"]) >= 65.0 else (5.0 if c_id == "band_gatling" else (10.0 if c_id == "soaker_lance" else 7.5))
		tracers.append({
			"p1": muzzle, "p2": hit_pos,
			"color": tr_col,
			"width": tr_w,
			"life": 0.11, "max_life": 0.11
		})

		if bool(wep["is_finger"]) and GameState.finger_level >= 3 and pi == 0:
			tracers.append({
				"p1": Vector2(430.0 + aim_ox * 0.8, 555.0 + aim_oy),
				"p2": hit_pos + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)),
				"color": Color("#ffe047"), "width": 7.0, "life": 0.11, "max_life": 0.11
			})

		if c_id == "roman_launcher":
			_spawn_explosion(hit_pos, 8, [tr_col, Color("#ffd23f"), Color.WHITE])
			shake = maxf(shake, 5.5)
		elif float(wep["splash"]) >= 60.0 and pi == 0:
			_spawn_explosion(hit_pos, 10, [tr_col, Color("#ffd23f"), Color.WHITE])
			shake = maxf(shake, 5.5)

		_resolve_pellet_impact(hit_pos, wep, pellet_dmg, tr_col, p_id)

func _snap_to_weak_spots(cursor: Vector2, raw_hit: Vector2, pad: float) -> Vector2:
	if boss_active and not boss.is_empty() and float(boss.get("hp", 0.0)) > 0.0:
		if int(boss.get("phase", 1)) >= 2:
			var cp: Vector2 = boss.get("core_pos", Vector2.ZERO)
			if cursor.distance_to(cp) <= float(boss.get("core_r", 34.0)) + pad:
				return cp.lerp(raw_hit, 0.20)
		if bool(boss.get("left_arm_alive", false)):
			var lp: Vector2 = boss.get("left_arm_pos", Vector2.ZERO)
			if cursor.distance_to(lp) <= float(boss.get("left_arm_r", 38.0)) + pad:
				return lp.lerp(raw_hit, 0.22)
		if bool(boss.get("right_arm_alive", false)):
			var rp: Vector2 = boss.get("right_arm_pos", Vector2.ZERO)
			if cursor.distance_to(rp) <= float(boss.get("right_arm_r", 38.0)) + pad:
				return rp.lerp(raw_hit, 0.22)
	for e_var in enemies:
		var e: Dictionary = e_var
		var wp: Vector2 = Vector2(float(e["weak_x"]), float(e["weak_y"]))
		if cursor.distance_to(wp) <= float(e["weak_r"]) + pad:
			return wp.lerp(raw_hit, 0.25)
	return raw_hit

func _resolve_pellet_impact(hit_pos: Vector2, wep: Dictionary, pellet_dmg: float, fx_col: Color, p_id: String) -> void:
	var splash_r: float = float(wep["splash"])
	var splash_dmg: float = roundf(pellet_dmg * 0.52)
	var intercept_pad: float = 18.0 + float(wep["intercept_bonus"])
	var landed: bool = false

	# 1. Incoming enemy rockets / sirens / boss saw-discs
	for i in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		if hit_pos.distance_to(Vector2(float(pr["sx"]), float(pr["sy"]))) <= float(pr["sr"]) + intercept_pad + splash_r * 0.55:
			projectiles.remove_at(i)
			landed = true
			_award_intercept(pr)
			if splash_r <= 14.0:
				break

	# 2. Rolling Redwood Logs (Boss hazard -> shatters for Scrap & Ammo!)
	for i in range(rolling_logs.size() - 1, -1, -1):
		var rl: Dictionary = rolling_logs[i]
		if hit_pos.distance_to(Vector2(float(rl["sx"]), float(rl["sy"]))) <= float(rl["sr"]) + 14.0 + splash_r * 0.50:
			rl["hp"] = float(rl["hp"]) - pellet_dmg
			rl["hit_flash"] = 0.12
			landed = true
			if float(rl["hp"]) <= 0.0:
				_destroy_rolling_log(rl)
			else:
				AudioSynth.play_hit_confirm()
				_spawn_explosion(hit_pos, 4, [Color("#c98a4b"), Color("#ffd23f")])
			if splash_r <= 14.0:
				return

	# 3. GOLIATH MK-IV Final Boss & Destructible Subsystems!
	if boss_active and not boss.is_empty() and float(boss.get("hp", 0.0)) > 0.0:
		if _check_boss_pellet_hit(hit_pos, wep, pellet_dmg, splash_r, fx_col, p_id):
			landed = true
			if splash_r <= 14.0:
				return

	# 4. Regular Enemies (closest first)
	var sorted_e: Array = enemies.duplicate()
	sorted_e.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["depth"]) > float(b["depth"]))
	var direct_used: bool = false
	for e_var in sorted_e:
		var e: Dictionary = e_var
		if not enemies.has(e):
			continue
		var wp: Vector2 = Vector2(float(e["weak_x"]), float(e["weak_y"]))
		var bp: Vector2 = Vector2(float(e["sx"]), float(e["sy"]))
		var hit_weak: bool = (not direct_used) and hit_pos.distance_to(wp) <= float(e["weak_r"]) + 10.0
		var is_direct: bool = hit_weak or ((not direct_used) and hit_pos.distance_to(bp) <= float(e["sr"]) + 8.0)
		var is_splash: bool = splash_r > 12.0 and hit_pos.distance_to(bp) <= float(e["sr"]) + 10.0 + splash_r * 0.65

		if is_direct or is_splash:
			var dmg: float = pellet_dmg if is_direct else splash_dmg
			if is_direct:
				direct_used = true
			var is_crit: bool = false
			var is_armored: bool = false
			var sapped: bool = float(e.get("sap_timer", 0.0)) > 0.0

			if hit_weak:
				dmg = roundf(dmg * maxf(1.45, float(wep["crit_bonus"])))
				is_crit = true
			elif bool(e["is_armored"]) and not sapped and is_direct and float(wep["armor_pierce"]) < 0.98:
				dmg = maxf(2.0, roundf(dmg * float(wep["armor_pierce"])))
				is_armored = true
			elif bool(e["is_crit_target"]) and is_direct and float(wep["crit_bonus"]) > 1.55:
				dmg = roundf(dmg * float(wep["crit_bonus"]) * 0.90)
				is_crit = true

			if sapped:
				dmg = roundf(dmg * 1.30)

			# Payload special effects!
			if p_id == "static_zapper":
				e["jam_timer"] = maxf(float(e.get("jam_timer", 0.0)), 1.15)
			elif p_id == "hot_sauce":
				e["burn_timer"] = maxf(float(e.get("burn_timer", 0.0)), 2.5)
			elif p_id == "pop_rocks" and is_direct:
				var pop_bonus: float = roundf(pellet_dmg * 0.28)
				dmg += pop_bonus
				_spawn_explosion(bp + Vector2(randf_range(-24.0, 24.0), randf_range(-24.0, 14.0)), 6, [Color("#ff66d8"), Color("#ffd23f"), Color.WHITE])

			e["hp"] = float(e["hp"]) - dmg
			e["hit_flash"] = 0.11
			if not bool(e["is_roadside"]):
				e["depth"] = maxf(0.18, float(e["depth"]) - (0.012 if bool(e["is_big"]) else 0.026))
				e["body_roll"] = float(e["body_roll"]) + (0.12 if hit_pos.x < bp.x else -0.12)
				e["recoil_bounce"] = -6.0
				_spawn_tire_dust(Vector2(bp.x, bp.y + 48.0), 3)
			landed = true

			if float(e["big_charge"]) > 0.0 and (bool(wep["interrupts_big"]) or p_id == "static_zapper") and is_direct:
				e["big_charge"] = 0.0
				e["fire_timer"] = 2.2
				AudioSynth.play_crit_ping()
				_add_popup("INTERRUPTED!", bp.x, bp.y - 54.0, 34, Color("#5cf2ff"), true, INK, 0.8)

			if float(e["hp"]) <= 0.0:
				_destroy_enemy(e)
			elif is_armored:
				AudioSynth.play_armor_clang()
				_spawn_explosion(hit_pos, 4, [Color("#cbd5e1"), Color.WHITE])
				if randf() < 0.45:
					_add_popup("ARMOR! AIM HIGH!", hit_pos.x, hit_pos.y - 22.0, 21, Color("#cbd5e1"), false, INK, 0.45)
			elif is_crit:
				AudioSynth.play_crit_ping()
				_spawn_explosion(hit_pos, 6, [Color("#ffd23f"), fx_col, Color.WHITE])
				if randf() < 0.65:
					_add_popup("CRIT! -%d" % int(dmg), wp.x, wp.y - 22.0, 26, Color("#ffea5c"), false, INK, 0.5)
			else:
				AudioSynth.play_hit_confirm()
				_spawn_explosion(hit_pos, 5, [fx_col, Color.WHITE])

			if splash_r <= 14.0:
				break

	# 5. Destructible California Roadside Props
	for i in range(scenery.size() - 1, -1, -1):
		var sc: Dictionary = scenery[i]
		if bool(sc.get("ambient", false)):
			continue
		var pos: Dictionary = _project(float(sc["lane_x"]), float(sc["depth"]))
		var hit_h: float = float(sc.get("hit_h", 95.0))
		var hit_r: float = float(sc.get("hit_r", 52.0)) * float(pos["scale"])
		var sc_pt: Vector2 = Vector2(float(pos["x"]), float(pos["ground_y"]) - hit_h * float(pos["scale"]))
		if hit_pos.distance_to(sc_pt) <= hit_r + 12.0 + splash_r * 0.45:
			sc["hp"] = float(sc["hp"]) - pellet_dmg
			sc["hit_flash"] = 0.12
			landed = true
			if float(sc["hp"]) <= 0.0:
				_destroy_scenery(sc, pos, hit_h)
			else:
				AudioSynth.play_hit_confirm()
				_spawn_explosion(hit_pos, 4, [Color.WHITE, Color("#ffd23f")])
			if splash_r <= 14.0:
				break

	if not landed:
		_spawn_explosion(hit_pos, 3, [fx_col, Color("#fff3b0")])

# ---- CONSOLIDATED 2-CURRENCY LOOT REWARDS (🔧 SCRAP & 💵 CASH) ----

func _award_currency(scrap_amt: int, cash_amt: int) -> String:
	var s: int = scrap_amt
	var c: int = cash_amt
	if GameState.has_relic("spy_periscope"):
		if s > 0:
			s = maxi(s + 1, roundi(float(s) * 1.40))
		if c > 0:
			c = maxi(c + 1, roundi(float(c) * 1.40))
	var parts: PackedStringArray = []
	if s > 0:
		GameState.add_scrap(s, "", true)
		leg_scrap_earned += s
		scrap_pop = 1.0
		parts.append("+%d 🔧" % s)
	if c > 0:
		GameState.add_cash(c, "", true)
		leg_cash_earned += c
		cash_pop = 1.0
		parts.append("+$%d" % c)
	return " ".join(parts)

func _roll_enemy_loot(etype: String) -> String:
	var hyper_bonus: float = 0.30 if hype >= 85.0 else 0.0
	var s_gain: int = 1
	var c_gain: int = 0
	match etype:
		"sedan":
			s_gain = 1 + (1 if randf() < 0.45 + hyper_bonus else 0)
			if randf() < 0.35:
				c_gain = 1
		"minivan":
			s_gain = 2
			if randf() < 0.45 + hyper_bonus:
				c_gain = 1
		"taco_turret", "pelican_perch", "logging_tower":
			s_gain = 2
			c_gain = 1
		"police":
			s_gain = 2
			c_gain = 1 if randf() < 0.65 else 0
		"semi":
			s_gain = 4
			c_gain = 2
			# Leg 1 Branch B route bonus: +35% Bonus Scrap from Heavy Convoys!
			if leg_index == 0 and route_theme == "mojave_canyon":
				s_gain += 2
		"chopper":
			s_gain = 3
			c_gain = 2
	return _award_currency(s_gain, c_gain)

func _award_intercept(pr: Dictionary) -> void:
	total_intercepts += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	streak_pop = 1.0
	time_since_kill = 0.0
	hype = minf(100.0, hype + 14.0 * _get_hype_gain_mult())
	var got: String = ""
	if randf() < (0.42 + (0.28 if hype >= 85.0 else 0.0)):
		got = _award_currency(1, 0)
	AudioSynth.play_intercept()
	_spawn_explosion(Vector2(float(pr["sx"]), float(pr["sy"])), 10, [Color("#ffd23f"), Color("#ff595e"), Color.WHITE])
	var txt: String = ("INTERCEPT! " + got) if not got.is_empty() else "INTERCEPT!"
	_add_popup(txt, float(pr["sx"]), float(pr["sy"]) - 16.0, 26, Color("#69c956"), true, Color("#fff3b0"), 0.7)

func _destroy_scenery(sc: Dictionary, pos: Dictionary, hit_h: float) -> void:
	scenery.erase(sc)
	var stype: String = str(sc.get("type", "ca_highway_sign"))
	var s_gain: int = int(sc.get("scrap", 1))
	var c_gain: int = int(sc.get("cash", 0))

	# Route Branch bonuses!
	if leg_index == 0 and route_theme == "malibu_coast" and stype in ["postcard_billboard", "slush_billboard", "surf_rack"]:
		c_gain += 1
	if leg_index == 1 and route_theme == "santa_cruz" and stype == "fruit_stand":
		c_gain += 2

	var loot_lbl: String = _award_currency(s_gain, c_gain)
	hype = minf(100.0, hype + (10.0 if (s_gain + c_gain) >= 3 else 6.0) * _get_hype_gain_mult())
	time_since_kill = minf(time_since_kill, 0.5)
	AudioSynth.play_enemy_explode(false)
	var pt: Vector2 = Vector2(float(pos["x"]), float(pos["ground_y"]) - hit_h * float(pos["scale"]))
	_spawn_explosion(pt, 12, [Color("#ffd23f"), Color("#52e068"), Color("#4cc9f0"), Color.WHITE])
	if not loot_lbl.is_empty():
		_add_popup(loot_lbl, pt.x, pt.y, 28, Color("#ffd23f"), (s_gain + c_gain) >= 3, Color("#2a9d5c"), 0.75)

func _destroy_enemy(e: Dictionary) -> void:
	enemies.erase(e)
	total_kills += 1
	GameState.run_kills += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	streak_pop = 1.0
	time_since_kill = 0.0

	var prev_hyper: bool = hype >= 85.0
	var loot_lbl: String = _roll_enemy_loot(str(e["type"]))
	var base_hype: float = 28.0 if bool(e["is_big"]) else 17.0
	hype = minf(100.0, hype + base_hype * _get_hype_gain_mult())
	if not prev_hyper and hype >= 85.0:
		MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, true)
		_add_popup("HYPER IMAGINATION!", 640.0, 255.0, 42, Color("#ffd23f"), true, Color("#ff595e"), 1.1)

	shake = maxf(shake, 18.0 if bool(e["is_big"]) else 10.0)
	hitstop = 0.045 if bool(e["is_big"]) else 0.02
	tree_vel += randf_range(-8.0, 8.0)

	AudioSynth.play_enemy_explode(bool(e["is_big"]))
	_spawn_explosion(Vector2(float(e["sx"]), float(e["sy"])), 24 if bool(e["is_big"]) else 15, [Color("#ffd23f"), Color("#ff7b29"), Color("#e63946"), Color.WHITE])
	var prefix: String = "KA-BOOM!" if bool(e["is_big"]) else "SMASH!"
	var txt: String = (prefix + " " + loot_lbl) if not loot_lbl.is_empty() else prefix
	_add_popup(txt, float(e["sx"]), float(e["sy"]) - 20.0, 34 if bool(e["is_big"]) else 27, Color.WHITE, true, Color("#ff7b29"), 0.85)

# ---- 1-HIT = 1-EFFECT HEALTH, DAD'S COFFEE EVASION & DUAL-SLOT GUN TAPE ----

func _resolve_incoming_hit(is_big: bool) -> void:
	if mode != "PLAYING" or boss_defeated_anim > 0.0:
		return

	if duck_amount > 0.55:
		total_dodges += 1
		dodge_flash = 1.0
		shake = maxf(shake, 16.0 if is_big else 8.0)
		tree_vel += (14.0 if randf() > 0.5 else -14.0)
		AudioSynth.play_duck(false)
		_add_popup("MEGA-HIT DODGED!!" if is_big else "DODGED!", 640.0, 295.0, 42 if is_big else 34, Color("#69c956"), true, INK, 0.85)
		return

	# Dad's Double Espresso passive: -20% enemy accuracy (20% evasion swerve on normal hits!)
	if not is_big and GameState.dad_coffee_boost and randf() < 0.22:
		total_dodges += 1
		tree_vel += (11.0 if randf() > 0.5 else -11.0)
		AudioSynth.play_duck(false)
		_add_popup("DAD SWERVED! MISS!", 640.0, 305.0, 32, Color("#ffd23f"), true, Color("#2ec4b6"), 0.75)
		return

	if hit_invuln > 0.0 and not is_big:
		return
	hit_invuln = 0.55
	_cancel_finger_charge(true)
	shake = maxf(shake, 26.0 if is_big else 14.0)
	tree_vel += (18.0 if randf() > 0.5 else -18.0)
	wiper_timer = 0.7

	if is_big:
		GameState.hearts = maxi(0, GameState.hearts - 2)
		GameState.stats_changed.emit()
		hype = maxf(0.0, hype - 40.0)
		streak = 0
		stun_timer = maxf(stun_timer, 0.55)
		AudioSynth.play_damage_thud()
		_add_popup("BIG HIT! -2 HEARTS! DUCK!", 640.0, 290.0, 38, Color("#ffd23f"), true, Color("#e63946"), 1.0)
		if GameState.hearts <= 0:
			_trigger_end_screen(false)
		return

	# Normal Hit while holding Slot 2 or Slot 3 Crafted 2x4 Gun -> Silver Gun-Tape blocks hit!
	var wep: Dictionary = _get_active_weapon()
	var slot_cw: Dictionary = _get_slot_weapon_dict(active_slot)
	if not bool(wep["is_finger"]) and not slot_cw.is_empty():
		var cur_d: int = maxi(0, int(slot_cw.get("durability", 1)) - 1)
		slot_cw["durability"] = cur_d
		_spawn_tape_shreds(Vector2(900.0, 560.0), 7)

		if bool(wep["preserves_streak"]):
			AudioSynth.play_armor_clang()
			_add_popup("SHIELDED! -1 TAPE", 870.0, 485.0, 32, Color("#ffd23f"), true, Color("#1982c4"), 0.75)
		else:
			hype = maxf(0.0, hype - 15.0)
			stun_timer = maxf(stun_timer, 0.28)
			AudioSynth.play_tape_break()
			_add_popup("TAPE BLOCKED! -1 TAPE", 870.0, 485.0, 32, Color.WHITE, true, Color("#475569"), 0.75)

		if cur_d <= 0:
			var broken_name: String = str(slot_cw.get("name", "2x4 GUN"))
			if active_slot == 2:
				GameState.crafted_weapon = {}
				active_slot = 3 if not GameState.secondary_weapon.is_empty() else 1
			elif active_slot == 3:
				GameState.secondary_weapon = {}
				active_slot = 2 if not GameState.crafted_weapon.is_empty() else 1
			reload_timer = 0.0
			overheat_timer = 0.0
			gatling_heat = 0.0
			GameState.stats_changed.emit()
			_spawn_tape_shreds(Vector2(880.0, 540.0), 14)
			AudioSynth.play_tape_break()
			_add_popup("%s BROKE!" % broken_name, 640.0, 345.0, 40, Color("#ffd23f"), true, Color("#e63946"), 1.1)
		return

	# Normal Hit on Finger Guns -> -1 Heart
	GameState.hearts = maxi(0, GameState.hearts - 1)
	GameState.stats_changed.emit()
	hype = maxf(0.0, hype - 25.0)
	streak = 0
	stun_timer = maxf(stun_timer, 0.42)
	AudioSynth.play_damage_thud()
	_add_popup("-1 HEART! HIT!", 640.0, 290.0, 38, Color("#ffd23f"), true, Color("#e63946"), 0.9)
	if GameState.hearts <= 0:
		_trigger_end_screen(false)

# ---- CALIFORNIA LANDMARK PROPS & THEMED ENEMY SPAWNING ----

func _find_free_lane(is_air: bool, exclude_id: int = -1) -> int:
	var lanes: Array[float] = AIR_LANES if is_air else GROUND_LANES
	var occ: Dictionary = {}
	for other_var in enemies:
		var other: Dictionary = other_var
		if int(other["id"]) == exclude_id or bool(other["is_roadside"]):
			continue
		if (str(other["type"]) == "chopper") == is_air:
			occ[int(other["lane_idx"])] = true
	var free: Array[int] = []
	for i in range(lanes.size()):
		if not occ.has(i):
			free.append(i)
	if free.is_empty():
		return randi() % lanes.size()
	return free[randi() % free.size()]

func _spawn_scenery(start_depth: float = 1.0) -> void:
	# Keep open-water bridges clear of loose roadside stands so bridge decks & towers shine cleanly!
	if _is_bixby_crossing() or _is_golden_gate_crossing():
		return

	var side: float = -1.0 if randf() < 0.5 else 1.0
	if route_theme == "big_sur_bixby" and side < 0.0 and randf() < 0.75:
		side = 1.0

	var stype: String = "postcard_billboard"
	var hp: float = 20.0
	var hit_h: float = 98.0
	var hit_r: float = 64.0
	var s_drop: int = 2
	var c_drop: int = 1
	var lbl: String = "CA-1"
	var ambient: bool = false
	var lane_off: float = 1.36 + randf() * 0.20
	var roll: float = randf()

	if leg_index == 0:
		if route_theme == "malibu_coast":
			if roll < 0.30:
				stype = "surf_rack"; hp = 16.0; hit_h = 84.0; hit_r = 58.0; s_drop = 2; c_drop = 1
			elif roll < 0.62:
				stype = "lifeguard_tower"; side = -1.0; lane_off = 1.44; hp = 24.0; hit_h = 102.0; hit_r = 68.0; s_drop = 2; c_drop = 1
			elif roll < 0.86:
				stype = "postcard_billboard"; side = 1.0; lane_off = 1.48; hp = 22.0; hit_h = 104.0; hit_r = 78.0; s_drop = 2; c_drop = 2; lbl = "MALIBU SURF!"
			else:
				stype = "fruit_stand"; side = 1.0; lane_off = 1.42; hp = 20.0; hit_h = 92.0; hit_r = 68.0; s_drop = 2; c_drop = 1
		else:
			if roll < 0.45:
				stype = "postcard_billboard"; lane_off = 1.48; hp = 22.0; hit_h = 104.0; hit_r = 78.0; s_drop = 3; c_drop = 1; lbl = "VASQUEZ ROCKS"
			elif roll < 0.78:
				stype = "fruit_stand"; lane_off = 1.42; hp = 20.0; hit_h = 92.0; hit_r = 68.0; s_drop = 2; c_drop = 1
			else:
				stype = "sasquatch_cutout"; lane_off = 1.38; hp = 20.0; hit_h = 96.0; hit_r = 58.0; s_drop = 3; c_drop = 1
	elif leg_index == 1:
		if route_theme == "big_sur_bixby":
			if roll < 0.34:
				stype = "postcard_billboard"; side = 1.0; lane_off = 1.46; hp = 24.0; hit_h = 104.0; hit_r = 78.0; s_drop = 2; c_drop = 2; lbl = "BIG SUR VISTA"
			elif roll < 0.64:
				stype = "fruit_stand"; side = 1.0; lane_off = 1.42; hp = 22.0; hit_h = 92.0; hit_r = 68.0; s_drop = 2; c_drop = 2
			elif roll < 0.84:
				stype = "lifeguard_tower"; lane_off = 1.44; hp = 22.0; hit_h = 100.0; hit_r = 66.0; s_drop = 2; c_drop = 1
			else:
				stype = "redwood_giant"; side = 1.0; lane_off = 1.56; ambient = true
		else:
			if roll < 0.44:
				stype = "fruit_stand"; lane_off = 1.42; hp = 22.0; hit_h = 92.0; hit_r = 68.0; s_drop = 1; c_drop = 3
			elif roll < 0.74:
				stype = "surf_rack"; lane_off = 1.36; hp = 18.0; hit_h = 84.0; hit_r = 58.0; s_drop = 2; c_drop = 1
			else:
				stype = "postcard_billboard"; lane_off = 1.46; hp = 22.0; hit_h = 104.0; hit_r = 78.0; s_drop = 2; c_drop = 2
	else:
		# Humboldt Redwoods & Avenue of the Giants!
		if roll < 0.46:
			stype = "sasquatch_cutout"; lane_off = 1.34; hp = 20.0; hit_h = 96.0; hit_r = 58.0; s_drop = 2; c_drop = 2
		elif roll < 0.78:
			stype = "postcard_billboard"; lane_off = 1.46; hp = 24.0; hit_h = 104.0; hit_r = 78.0; s_drop = 3; c_drop = 2
		else:
			stype = "fruit_stand"; lane_off = 1.42; hp = 22.0; hit_h = 92.0; hit_r = 68.0; s_drop = 2; c_drop = 2

	scenery.append({
		"id": next_id, "type": stype,
		"lane_x": side * lane_off,
		"depth": start_depth, "speed": 0.58,
		"hp": hp, "max_hp": hp, "hit_h": hit_h, "hit_r": hit_r,
		"scrap": s_drop, "cash": c_drop,
		"hit_flash": 0.0, "label": lbl, "ambient": ambient
	})
	next_id += 1

func _spawn_redwood_pillars() -> void:
	for side_v in [-1.0, 1.0]:
		var s_dir: float = float(side_v)
		scenery.append({
			"id": next_id, "type": "redwood_giant",
			"lane_x": s_dir * (1.58 + randf() * 0.34),
			"depth": 1.02, "speed": 0.66,
			"hp": 999.0, "max_hp": 999.0, "hit_h": 220.0, "hit_r": 64.0,
			"scrap": 0, "cash": 0, "hit_flash": 0.0, "label": "", "ambient": true
		})
		next_id += 1

func _spawn_mileposts() -> void:
	return

func _resolve_themed_turret_type() -> String:
	if leg_index == 0 and route_theme == "mojave_canyon":
		return "taco_turret"
	elif leg_index == 2:
		return "logging_tower"
	return "pelican_perch"

func _spawn_enemy(forced_type: String = "", opts: Dictionary = {}) -> void:
	if boss_active and forced_type.is_empty():
		# During Final Boss, keep lanes mostly clear for Boss & Rolling Redwood Logs!
		if enemies.size() >= 1 or int(boss.get("phase", 1)) == 1:
			return

	var beat: Dictionary = _get_current_beat()
	if forced_type.is_empty() and enemies.size() >= int(beat["max_enemies"]):
		return

	var etype: String = forced_type
	if etype.is_empty():
		var pool: Array = beat["pool"]
		etype = str(pool[randi() % pool.size()])

	if etype == "roadside_turret":
		if _is_bixby_crossing() or _is_golden_gate_crossing():
			etype = "sedan" if leg_index == 0 else "police"
		else:
			etype = _resolve_themed_turret_type()

	if forced_type.is_empty():
		var heavy_cnt: int = 0
		var has_turret: bool = false
		for e_var in enemies:
			var e_chk: Dictionary = e_var
			var et_chk: String = str(e_chk["type"])
			if et_chk == "semi" or et_chk == "chopper":
				heavy_cnt += 1
			if bool(e_chk["is_roadside"]):
				has_turret = true
		if (etype == "semi" or etype == "chopper") and heavy_cnt >= 1:
			etype = "police" if leg_index >= 1 else "sedan"
		if etype in ["taco_turret", "pelican_perch", "logging_tower"] and has_turret:
			etype = "police" if leg_index >= 1 else "sedan"

	var is_air: bool = (etype == "chopper")
	var is_roadside: bool = etype in ["taco_turret", "pelican_perch", "logging_tower"]
	var lane_idx: int = int(opts["lane_idx"]) if opts.has("lane_idx") else _find_free_lane(is_air)
	var lanes: Array[float] = AIR_LANES if is_air else GROUND_LANES
	var side: float = float(opts.get("side", 1.0 if (route_theme == "big_sur_bixby" or randf() >= 0.5) else -1.0))
	var lane_x: float = side * 1.40 if is_roadside else lanes[clampi(lane_idx, 0, lanes.size() - 1)]
	var leg_scale: float = 1.0 + float(leg_index) * 0.16

	var hp: float = 60.0
	var min_d: float = 0.48
	var max_d: float = 0.70
	var alt: float = 0.0
	var hit_oy: float = 74.0
	var hit_r: float = 68.0
	var weak_r: float = 36.0
	var aim_t: float = 0.78
	var big_t: float = 1.65
	var fire_i: float = 1.90
	var is_big: bool = false
	var is_armored: bool = false
	var is_crit: bool = false

	match etype:
		"sedan":
			hp = 58.0 * leg_scale
		"minivan":
			hp = 88.0 * leg_scale; min_d = 0.46; max_d = 0.66; hit_oy = 82.0; hit_r = 76.0; weak_r = 38.0; aim_t = 0.82; fire_i = 2.35
		"police":
			hp = 84.0 * leg_scale; min_d = 0.54; max_d = 0.78; hit_oy = 72.0; hit_r = 70.0; weak_r = 36.0; aim_t = 0.68; fire_i = 1.68
			AudioSynth.play_siren()
		"semi":
			hp = 165.0 * leg_scale; min_d = 0.56; max_d = 0.74; hit_oy = 112.0; hit_r = 98.0; weak_r = 46.0; aim_t = 0.82; big_t = 1.75 if leg_index == 0 else 1.60; fire_i = 2.55; is_big = true; is_armored = true
			AudioSynth.play_semi_horn()
		"chopper":
			hp = 145.0 * leg_scale; min_d = 0.52; max_d = 0.64; alt = 198.0; hit_oy = 4.0; hit_r = 76.0; weak_r = 40.0; aim_t = 0.76; big_t = 1.55; fire_i = 2.25; is_big = true; is_crit = true
		"taco_turret", "pelican_perch", "logging_tower":
			hp = 74.0 * leg_scale; min_d = 0.52; max_d = 0.60; hit_oy = 98.0; hit_r = 84.0; weak_r = 40.0; aim_t = 0.82; fire_i = 2.05; is_crit = true

	if GameState.dad_coffee_boost:
		aim_t *= 1.15

	var target_d: float = randf_range(min_d, max_d)
	var start_d: float = float(opts["depth"]) if opts.has("depth") else (0.92 if is_roadside else 0.12)
	enemies.append({
		"id": next_id, "type": etype, "lane_idx": lane_idx,
		"lane_x": lane_x, "target_lane_x": lane_x, "vx": 0.0,
		"body_roll": 0.0, "recoil_bounce": 0.0, "dust_timer": 0.1,
		"depth": start_d, "target_depth": target_d, "min_depth": min_d, "max_depth": max_d,
		"altitude": alt, "hp": roundf(hp), "max_hp": roundf(hp),
		"hit_oy": hit_oy, "hit_r": hit_r, "weak_r_base": weak_r,
		"fire_timer": randf_range(0.65, 1.10), "fire_interval": fire_i,
		"aim_lock": 0.0, "aim_lock_max": aim_t,
		"big_charge": 0.0, "big_charge_max": big_t,
		"jam_timer": 0.0, "sap_timer": 0.0, "burn_timer": 0.0, "burn_accum": 0.0,
		"reposition_timer": randf_range(1.8, 3.6),
		"life_timer": 11.5 if is_roadside else 99.0,
		"hit_flash": 0.0, "shoot_flash": 0.0,
		"is_big": is_big, "is_armored": is_armored, "is_roadside": is_roadside, "is_crit_target": is_crit,
		"seed": randf() * 100.0,
		"sx": CENTER_X, "sy": 390.0, "sr": 55.0,
		"weak_x": CENTER_X, "weak_y": 340.0, "weak_r": weak_r
	})
	next_id += 1

func _advance_beat(new_idx: int) -> void:
	var leg: Dictionary = LEG_TRACKS[leg_index % LEG_TRACKS.size()]
	var beats: Array = leg["beats"]
	if new_idx < 0 or new_idx >= beats.size():
		return
	beat_index = new_idx
	var beat: Dictionary = beats[new_idx]
	current_beat_label = str(beat["label"])
	if beat.has("banner"):
		var b: Dictionary = (beat["banner"] as Dictionary).duplicate()
		b["timer"] = 4.0
		intro_banner = b
		AudioSynth.play_craft()
	var guar: Array = beat.get("guaranteed", [])
	for g_var in guar:
		var g: Dictionary = g_var
		_spawn_enemy(str(g["type"]), g)

func _fire_enemy_projectile(e: Dictionary, spread_off: float = 0.0) -> void:
	var sx: float = float(e["weak_x"]) + spread_off * 28.0
	var sy: float = float(e["weak_y"])
	var etype: String = str(e["type"])
	var spread_w: float = 115.0 if (etype == "minivan" and leg_index == 0) else 140.0
	var tx: float = clampf(float(e["sx"]) + spread_off * spread_w + randf_range(-38.0, 38.0), 240.0, 1040.0)
	var ty: float = randf_range(305.0, 495.0)
	var kind: String = "rocket"
	if etype == "taco_turret":
		kind = "cheese"
	elif etype == "pelican_perch":
		kind = "water_orb"
	elif etype == "logging_tower":
		kind = "saw_disc"
	elif etype == "police":
		kind = "siren"
	e["shoot_flash"] = 0.22
	if kind == "siren":
		AudioSynth.play_siren()
	elif kind == "saw_disc":
		AudioSynth.play_buzzsaw()
	else:
		AudioSynth.play_grenade_throw()
	projectiles.append({
		"id": next_id, "kind": kind,
		"start_x": sx, "start_y": sy, "target_x": tx, "target_y": ty,
		"arc_h": 115.0 if kind in ["cheese", "water_orb"] else 38.0,
		"progress": 0.0,
		"speed": 0.65 if kind == "siren" else (0.56 if kind == "saw_disc" else 0.52),
		"sx": sx, "sy": sy, "sr": 34.0
	})
	next_id += 1

# ---- FINAL BOSS: GOLIATH MK-IV LOGGING-MECH HAULER ----

func _spawn_goliath_boss() -> void:
	if boss_spawned:
		return
	boss_spawned = true
	boss_active = true

	# Clear lingering minor enemies to spotlight GOLIATH's dramatic entrance!
	enemies.clear()
	projectiles.clear()

	# Leg 3 Branch A route bonus: +1 Free Throwable Refill Entering Boss Fight!
	if route_branch == "A":
		GameState.grenades = mini(GameState.max_grenades, GameState.grenades + 1)
		GameState.stats_changed.emit()

	boss = {
		"hp": 1650.0,
		"max_hp": 1650.0,
		"phase": 1,
		"lane_x": 0.0,
		"target_lane_x": 0.0,
		"vx": 0.0,
		"depth": 0.14,
		"target_depth": 0.58,
		"hit_flash": 0.0,
		"left_arm_hp": 230.0, "left_arm_max": 230.0, "left_arm_alive": true, "left_arm_flash": 0.0,
		"left_arm_pos": Vector2(CENTER_X - 110.0, 390.0), "left_arm_r": 42.0,
		"right_arm_hp": 230.0, "right_arm_max": 230.0, "right_arm_alive": true, "right_arm_flash": 0.0,
		"right_arm_pos": Vector2(CENTER_X + 110.0, 390.0), "right_arm_r": 42.0,
		"crane_ext": 0.0,
		"core_pos": Vector2(CENTER_X, 290.0), "core_r": 36.0, "core_flash": 0.0,
		"cab_pos": Vector2(CENTER_X, 390.0), "cab_r": 84.0,
		"saw_timer": 1.35,
		"log_timer": 2.15,
		"grapple_timer": 3.4,
		"big_charge": 0.0,
		"big_charge_max": 2.10,
		"big_dmg_taken": 0.0,
		"jam_timer": 0.0,
		"sap_timer": 0.0,
		"slalom_phase": 0.0
	}
	shake = maxf(shake, 22.0)
	AudioSynth.play_boss_roar()
	AudioSynth.play_semi_horn()
	intro_banner = {
		"tag": "FINAL BOSS!",
		"title": "GOLIATH MK-IV LOGGING-MECH HAULER",
		"tip": "PHASE 1: Shatter both BUZZSAW ARMS (+6 🔧 SCRAP each) & blast ROLLING REDWOOD LOGS for Ammo!",
		"accent": Color("#ff3b3b"),
		"timer": 4.6
	}
	_update_boss_screen_coords()

func _update_boss_screen_coords() -> void:
	if boss.is_empty():
		return
	var pos: Dictionary = _project(float(boss["lane_x"]), float(boss["depth"]))
	var s: float = float(pos["scale"])
	var bx: float = float(pos["x"])
	var by: float = float(pos["ground_y"]) + sin(elapsed * 22.0) * 3.0
	var bh: float = 430.0
	var bw: float = bh * (732.0 / 648.0)
	var top_y: float = -bh + 12.0
	boss["scale"] = s
	boss["ground_pt"] = Vector2(bx, by)
	boss["cab_pos"] = Vector2(bx, by + (top_y + 0.54 * bh) * s)
	boss["cab_r"] = 96.0 * s
	var arm_x_off: float = 0.415 * bw * s
	var arm_y: float = by + (top_y + 0.675 * bh) * s
	boss["left_arm_pos"] = Vector2(bx - arm_x_off, arm_y)
	boss["left_arm_r"] = 50.0 * s
	boss["right_arm_pos"] = Vector2(bx + arm_x_off, arm_y)
	boss["right_arm_r"] = 50.0 * s
	var c_ext: float = float(boss["crane_ext"])
	var crane_h: float = 205.0
	var crane_w: float = crane_h * (306.0 / 310.0)
	var core_sway: float = (sin(elapsed * 4.2) * 18.0 * c_ext) if int(boss["phase"]) >= 2 else 0.0
	var crane_x: float = -82.0 + core_sway
	var crane_y: float = lerpf(-255.0, -472.0, c_ext)
	var core_local: Vector2 = Vector2(crane_x + crane_w * 0.265, crane_y + crane_h * 0.805)
	boss["core_pos"] = Vector2(bx, by) + core_local * s
	boss["core_r"] = 40.0 * s

func _tick_goliath_boss(dt: float) -> void:
	if not boss_active or boss.is_empty():
		return

	if boss_defeated_anim > 0.0:
		boss_defeated_anim -= dt
		boss_firework_timer -= dt
		if boss_firework_timer <= 0.0:
			boss_firework_timer = 0.24
			var cp: Vector2 = boss.get("cab_pos", Vector2(CENTER_X, 360.0))
			var fp: Vector2 = cp + Vector2(randf_range(-135.0, 135.0), randf_range(-115.0, 65.0))
			_spawn_explosion(fp, 24, [Color("#ffd23f"), Color("#ff477e"), Color("#52e068"), Color("#4cc9f0"), Color.WHITE])
			AudioSynth.play_enemy_explode(true)
			shake = maxf(shake, 16.0)
			var cheers: Array[String] = ["KA-BLAM!!", "TIMBERRRR!!", "615 MILES!!", "GOLIATH DOWN!!", "WAY-BACK WIN!!"]
			_add_popup(cheers[randi() % cheers.size()], fp.x, fp.y - 14.0, 36, Color("#ffd23f"), true, Color("#e63946"), 0.85)
		if boss_defeated_anim <= 0.0:
			boss_active = false
			_trigger_end_screen(true)
		return

	boss["hit_flash"] = maxf(0.0, float(boss["hit_flash"]) - dt)
	boss["left_arm_flash"] = maxf(0.0, float(boss["left_arm_flash"]) - dt)
	boss["right_arm_flash"] = maxf(0.0, float(boss["right_arm_flash"]) - dt)
	boss["core_flash"] = maxf(0.0, float(boss["core_flash"]) - dt)
	boss["jam_timer"] = maxf(0.0, float(boss["jam_timer"]) - dt)
	boss["sap_timer"] = maxf(0.0, float(boss["sap_timer"]) - dt)

	var hp_pct: float = float(boss["hp"]) / maxf(1.0, float(boss["max_hp"]))
	var cur_phase: int = int(boss["phase"])
	if cur_phase == 1 and hp_pct <= 0.60:
		boss["phase"] = 2
		cur_phase = 2
		shake = maxf(shake, 20.0)
		AudioSynth.play_boss_roar()
		_add_popup("PHASE 2: SKY-CRANE EXTENDED!", CENTER_X, 240.0, 38, Color("#4cc9f0"), true, INK, 1.15)
		intro_banner = {
			"tag": "BOSS PHASE 2!",
			"title": "HYDRAULIC SKY-CRANE & GRAPPLE BEAM",
			"tip": "Aim for the glowing CRANE REACTOR (2.5x CRIT!) • [SPACE] DUCK or STUN its red Grapple-Beam!",
			"accent": Color("#4cc9f0"),
			"timer": 4.2
		}
	elif cur_phase < 3 and hp_pct <= 0.28:
		boss["phase"] = 3
		cur_phase = 3
		boss["big_charge"] = 0.0
		shake = maxf(shake, 24.0)
		AudioSynth.play_boss_roar()
		_add_popup("FINAL PHASE: FLAMING REACTOR SLALOM!!", CENTER_X, 240.0, 40, Color("#ffd23f"), true, Color("#e63946"), 1.25)
		intro_banner = {
			"tag": "PHASE 3 CLIMAX!",
			"title": "OVERDRIVE REDWOOD S-CURVE SLALOM!",
			"tip": "GOLIATH's Reactor Core is EXPOSED! Blast the glowing chest core to finish the 615-mile journey!",
			"accent": Color("#ffd23f"),
			"timer": 4.0
		}

	var target_ext: float = 1.0 if cur_phase == 2 else (0.88 if cur_phase == 3 else 0.0)
	boss["crane_ext"] = lerpf(float(boss["crane_ext"]), target_ext, minf(1.0, dt * 3.5))

	# Boss Depth & Lane Weaving (wild slalom in Phase 3!)
	boss["depth"] = lerpf(float(boss["depth"]), float(boss["target_depth"]), minf(1.0, dt * 1.9))
	boss["slalom_phase"] = float(boss["slalom_phase"]) + dt * (2.35 if cur_phase == 3 else 1.05)
	var weave_amp: float = 0.56 if cur_phase == 3 else (0.32 if cur_phase == 2 else 0.20)
	boss["target_lane_x"] = sin(float(boss["slalom_phase"])) * weave_amp
	boss["lane_x"] = lerpf(float(boss["lane_x"]), float(boss["target_lane_x"]), minf(1.0, dt * (3.8 if cur_phase == 3 else 2.2)))

	_update_boss_screen_coords()

	# Smoke & flames in Phase 3
	if cur_phase == 3 and randf() < 0.45:
		var cp3: Vector2 = boss["cab_pos"]
		_spawn_explosion(cp3 + Vector2(randf_range(-48.0, 48.0), randf_range(-40.0, 10.0)), 2, [Color("#ff7b00"), Color("#ffd23f"), Color("#4a4038")])

	if float(boss["depth"]) < 0.42:
		return

	# Jammed by Pinecone Stink-Bomb sap cloud!
	if float(boss["jam_timer"]) > 0.0:
		boss["big_charge"] = 0.0
		return

	# Grapple-Beam Big Hit Telegraph (Phase 2 & Phase 3)
	if float(boss["big_charge"]) > 0.0:
		boss["big_charge"] = float(boss["big_charge"]) - dt
		if float(boss["big_charge"]) <= 0.0:
			boss["big_charge"] = 0.0
			boss["grapple_timer"] = 4.2 if cur_phase == 2 else 3.5
			_resolve_incoming_hit(true)
		return

	# Spinning Saw-Disc attacks
	boss["saw_timer"] = float(boss["saw_timer"]) - dt
	if float(boss["saw_timer"]) <= 0.0 and projectiles.size() < 5:
		boss["saw_timer"] = 1.45 if cur_phase == 3 else (1.75 if cur_phase == 2 else 1.85)
		_fire_boss_saw_disc()

	# Rolling Redwood Log drops
	boss["log_timer"] = float(boss["log_timer"]) - dt
	if float(boss["log_timer"]) <= 0.0 and rolling_logs.size() < 2:
		boss["log_timer"] = 2.65 if cur_phase == 1 else 3.10
		_spawn_rolling_redwood_log()

	# Hydraulic Sky-Crane Grapple-Beam Charge (Phase 2 & Phase 3)
	if cur_phase >= 2:
		boss["grapple_timer"] = float(boss["grapple_timer"]) - dt
		if float(boss["grapple_timer"]) <= 0.0:
			boss["big_charge"] = float(boss["big_charge_max"])
			boss["big_dmg_taken"] = 0.0
			AudioSynth.play_big_warning()
			AudioSynth.play_boss_roar()

func _fire_boss_saw_disc() -> void:
	var origins: Array[Vector2] = []
	if bool(boss.get("left_arm_alive", false)):
		origins.append(boss["left_arm_pos"])
	if bool(boss.get("right_arm_alive", false)):
		origins.append(boss["right_arm_pos"])
	if origins.is_empty():
		origins.append(boss["core_pos"])
	var orig: Vector2 = origins[randi() % origins.size()]
	var tx: float = clampf(orig.x + randf_range(-165.0, 165.0), 235.0, 1045.0)
	var ty: float = randf_range(310.0, 495.0)
	AudioSynth.play_buzzsaw()
	projectiles.append({
		"id": next_id, "kind": "saw_disc",
		"start_x": orig.x, "start_y": orig.y,
		"target_x": tx, "target_y": ty,
		"arc_h": 34.0, "progress": 0.0,
		"speed": 0.56, "sx": orig.x, "sy": orig.y, "sr": 36.0
	})
	next_id += 1

func _spawn_rolling_redwood_log() -> void:
	var lane_idx: int = randi() % GROUND_LANES.size()
	var lx: float = GROUND_LANES[lane_idx]
	var start_d: float = float(boss.get("depth", 0.56)) + 0.03
	var pos: Dictionary = _project(lx, start_d)
	rolling_logs.append({
		"id": next_id,
		"lane_x": lx,
		"depth": start_d,
		"hp": 42.0,
		"max_hp": 42.0,
		"rot": 0.0,
		"hit_flash": 0.0,
		"sx": float(pos["x"]),
		"sy": float(pos["ground_y"]) - 28.0 * float(pos["scale"]),
		"sr": 56.0 * float(pos["scale"])
	})
	next_id += 1

func _destroy_rolling_log(rl: Dictionary) -> void:
	rolling_logs.erase(rl)
	var loot: String = _award_currency(2, 0)
	# Bonus clip ammo refill for blasting rolling logs!
	var wep: Dictionary = _get_active_weapon()
	var max_c: int = int(wep["clip_size"])
	ammo_by_slot[active_slot] = mini(max_c, int(ammo_by_slot.get(active_slot, 0)) + 3)
	hype = minf(100.0, hype + 12.0 * _get_hype_gain_mult())
	AudioSynth.play_enemy_explode(false)
	var lp: Vector2 = Vector2(float(rl["sx"]), float(rl["sy"]))
	_spawn_explosion(lp, 14, [Color("#a45a2a"), Color("#d99b52"), Color("#ffd23f"), Color.WHITE])
	_add_popup("LOG SHATTERED! %s +3 AMMO" % loot, lp.x, lp.y - 18.0, 25, Color("#ffd23f"), true, Color("#6b4528"), 0.78)

func _damage_goliath_core(dmg: float, is_crit: bool, hit_pt: Vector2, can_interrupt: bool) -> void:
	if boss.is_empty() or float(boss["hp"]) <= 0.0:
		return
	var final_dmg: float = dmg
	if float(boss.get("sap_timer", 0.0)) > 0.0:
		final_dmg = roundf(final_dmg * 1.25)
	boss["hp"] = maxf(0.0, float(boss["hp"]) - final_dmg)
	boss["hit_flash"] = 0.10
	if is_crit:
		boss["core_flash"] = 0.15

	if float(boss["big_charge"]) > 0.0:
		boss["big_dmg_taken"] = float(boss.get("big_dmg_taken", 0.0)) + final_dmg
		if can_interrupt or float(boss["big_dmg_taken"]) >= 125.0:
			boss["big_charge"] = 0.0
			boss["grapple_timer"] = 4.4
			AudioSynth.play_crit_ping()
			var core_v: Vector2 = boss["core_pos"]
			_add_popup("CRANE BEAM INTERRUPTED!!", core_v.x, core_v.y - 44.0, 36, Color("#5cf2ff"), true, INK, 0.95)

	if float(boss["hp"]) <= 0.0:
		_begin_goliath_defeat_finale()
	elif is_crit:
		AudioSynth.play_crit_ping()
		_spawn_explosion(hit_pt, 7, [Color("#5cf2ff"), Color("#ffd23f"), Color.WHITE])
		if randf() < 0.75:
			_add_popup("REACTOR CRIT! -%d" % int(final_dmg), hit_pt.x, hit_pt.y - 22.0, 28, Color("#5cf2ff"), false, INK, 0.52)
	else:
		AudioSynth.play_hit_confirm()
		_spawn_explosion(hit_pt, 5, [Color("#ffd23f"), Color.WHITE])

func _destroy_boss_arm(is_left: bool) -> void:
	var key_alive: String = "left_arm_alive" if is_left else "right_arm_alive"
	var arm_pt: Vector2 = boss["left_arm_pos"] if is_left else boss["right_arm_pos"]
	boss[key_alive] = false
	var loot: String = _award_currency(6, 3)
	shake = maxf(shake, 22.0)
	hitstop = maxf(hitstop, 0.05)
	hype = minf(100.0, hype + 30.0)
	AudioSynth.play_enemy_explode(true)
	_spawn_explosion(arm_pt, 28, [Color("#ffd23f"), Color("#ff7b29"), Color("#e63946"), Color.WHITE])
	var side_lbl: String = "LEFT BUZZSAW" if is_left else "RIGHT BUZZSAW"
	_add_popup("%s SHATTERED! %s" % [side_lbl, loot], arm_pt.x, arm_pt.y - 28.0, 34, Color("#ffd23f"), true, Color("#e63946"), 1.05)
	_damage_goliath_core(115.0, true, arm_pt, true)

func _check_boss_pellet_hit(hit_pos: Vector2, wep: Dictionary, pellet_dmg: float, splash_r: float, _fx_col: Color, p_id: String) -> bool:
	var cur_phase: int = int(boss.get("phase", 1))
	var crit_mult: float = maxf(2.25, float(wep["crit_bonus"]) * 1.15)

	# 1. Exposed Hydraulic Sky-Crane / Reactor Core (2.5x CRIT WEAK SPOT in Phase 2 & 3!)
	if cur_phase >= 2:
		var core_pt: Vector2 = boss["core_pos"]
		var core_r: float = float(boss["core_r"])
		if hit_pos.distance_to(core_pt) <= core_r + 12.0:
			var c_dmg: float = roundf(pellet_dmg * 2.5 * _get_crit_passive_mult())
			var intr: bool = bool(wep["interrupts_big"]) or p_id == "static_zapper"
			_damage_goliath_core(c_dmg, true, hit_pos, intr)
			return true

	# 2. Left & Right Articulated Buzzsaw Arms (Destructible Crit Subsystems!)
	if bool(boss.get("left_arm_alive", false)):
		var lp: Vector2 = boss["left_arm_pos"]
		if hit_pos.distance_to(lp) <= float(boss["left_arm_r"]) + 10.0 + splash_r * 0.25:
			var l_dmg: float = roundf(pellet_dmg * crit_mult)
			boss["left_arm_hp"] = float(boss["left_arm_hp"]) - l_dmg
			boss["left_arm_flash"] = 0.14
			_damage_goliath_core(roundf(pellet_dmg * 0.55), true, hit_pos, false)
			if float(boss["left_arm_hp"]) <= 0.0 and bool(boss["left_arm_alive"]):
				_destroy_boss_arm(true)
			return true

	if bool(boss.get("right_arm_alive", false)):
		var rp: Vector2 = boss["right_arm_pos"]
		if hit_pos.distance_to(rp) <= float(boss["right_arm_r"]) + 10.0 + splash_r * 0.25:
			var r_dmg: float = roundf(pellet_dmg * crit_mult)
			boss["right_arm_hp"] = float(boss["right_arm_hp"]) - r_dmg
			boss["right_arm_flash"] = 0.14
			_damage_goliath_core(roundf(pellet_dmg * 0.55), true, hit_pos, false)
			if float(boss["right_arm_hp"]) <= 0.0 and bool(boss["right_arm_alive"]):
				_destroy_boss_arm(false)
			return true

	# 3. Central Armored Diesel Cab Hull
	var cab_pt: Vector2 = boss["cab_pos"]
	var cab_r: float = float(boss["cab_r"])
	if hit_pos.distance_to(cab_pt) <= cab_r + 12.0 + splash_r * 0.45:
		var arms_up: int = (1 if bool(boss.get("left_arm_alive", false)) else 0) + (1 if bool(boss.get("right_arm_alive", false)) else 0)
		var armor_factor: float = 1.0
		if arms_up > 0 and float(wep["armor_pierce"]) < 0.98 and float(boss.get("sap_timer", 0.0)) <= 0.0:
			armor_factor = 0.58 if arms_up == 2 else 0.80
			AudioSynth.play_armor_clang()
			if randf() < 0.30:
				_add_popup("ARMORED CAB! BLAST SAW ARMS!", hit_pos.x, hit_pos.y - 24.0, 20, Color("#cbd5e1"), false, INK, 0.45)
		var h_dmg: float = maxf(3.0, roundf(pellet_dmg * armor_factor))
		_damage_goliath_core(h_dmg, false, hit_pos, false)
		return true

	return false

func _apply_boss_aoe(center: Vector2, blast_r: float, core_dmg: float, outer_dmg: float, interrupts: bool, applies_sap: bool) -> void:
	var touched: bool = false
	if bool(boss.get("left_arm_alive", false)):
		var lp: Vector2 = boss["left_arm_pos"]
		if center.distance_to(lp) <= blast_r + float(boss["left_arm_r"]):
			boss["left_arm_hp"] = float(boss["left_arm_hp"]) - core_dmg
			boss["left_arm_flash"] = 0.16
			touched = true
			if float(boss["left_arm_hp"]) <= 0.0:
				_destroy_boss_arm(true)
	if bool(boss.get("right_arm_alive", false)):
		var rp: Vector2 = boss["right_arm_pos"]
		if center.distance_to(rp) <= blast_r + float(boss["right_arm_r"]):
			boss["right_arm_hp"] = float(boss["right_arm_hp"]) - core_dmg
			boss["right_arm_flash"] = 0.16
			touched = true
			if float(boss["right_arm_hp"]) <= 0.0:
				_destroy_boss_arm(false)

	var cab_pt: Vector2 = boss["cab_pos"]
	var core_pt: Vector2 = boss["core_pos"]
	var d_core: float = center.distance_to(core_pt)
	var d_cab: float = center.distance_to(cab_pt)
	if d_core <= blast_r + float(boss["core_r"]) or d_cab <= blast_r + float(boss["cab_r"]):
		var hit_core: bool = int(boss.get("phase", 1)) >= 2 and d_core <= blast_r * 0.85
		var b_dmg: float = roundf(core_dmg * 1.45) if hit_core else outer_dmg
		if applies_sap:
			boss["jam_timer"] = 3.2
			boss["sap_timer"] = 4.5
		_damage_goliath_core(b_dmg, hit_core, core_pt if hit_core else cab_pt, interrupts)
		touched = true

	if touched and applies_sap:
		_add_popup("GOLIATH SAP-JAMMED!", cab_pt.x, cab_pt.y - 68.0, 32, Color("#c9e265"), true, INK, 0.85)

func _begin_goliath_defeat_finale() -> void:
	if boss_defeated_anim > 0.0:
		return
	boss["hp"] = 0.0
	boss["big_charge"] = 0.0
	projectiles.clear()
	rolling_logs.clear()
	enemies.clear()
	total_kills += 1
	GameState.run_kills += 1
	GameState.run_boss_defeated = true
	GameState.total_miles_driven = 615
	current_mile = 615
	_award_currency(15, 12)
	boss_defeated_anim = 2.45
	boss_firework_timer = 0.05
	shake = 26.0
	AudioSynth.play_enemy_explode(true)
	AudioSynth.play_victory_fanfare()
	_add_popup("GOLIATH MK-IV DESTROYED!! +15 🔧 +$12!", CENTER_X, 250.0, 42, Color("#ffd23f"), true, Color("#2a9d5c"), 2.1)

# ---- PARTICLES & POPUPS ----

func _add_popup(text: String, x: float, y: float, size: int = 30, col: Color = Color.WHITE, burst: bool = false, bg: Color = Color("#ffd23f"), life: float = 0.65, vy: float = -56.0) -> void:
	popups.append({
		"text": text, "pos": Vector2(x, y), "vel": Vector2(randf_range(-14.0, 14.0), vy),
		"size": size, "color": col, "burst": burst, "bg": bg,
		"rot": randf_range(-0.10, 0.10), "life": life, "max_life": life
	})

func _spawn_explosion(pos: Vector2, count: int, colors: Array) -> void:
	for i in range(count):
		var a: float = randf() * TAU
		var spd: float = randf_range(85.0, 340.0)
		particles.append({
			"pos": pos, "vel": Vector2(cos(a) * spd, sin(a) * spd - 40.0),
			"size": randf_range(8.0, 22.0), "color": colors[i % colors.size()],
			"shape": "burst" if i == 0 else "circle",
			"rot": randf() * PI, "vrot": randf_range(-4.5, 4.5),
			"life": randf_range(0.28, 0.54), "max_life": 0.54
		})

func _spawn_tire_dust(pos: Vector2, count: int) -> void:
	for _i in range(count):
		particles.append({
			"pos": pos + Vector2(randf_range(-19.0, 19.0), randf_range(-3.0, 3.0)),
			"vel": Vector2(randf_range(-38.0, 38.0), randf_range(-70.0, -25.0)),
			"size": randf_range(8.0, 17.0), "color": Color(0.91, 0.84, 0.70, 0.72),
			"shape": "dust", "rot": 0.0, "vrot": 0.0,
			"life": randf_range(0.26, 0.44), "max_life": 0.44
		})

func _spawn_tape_shreds(pos: Vector2, count: int) -> void:
	for _i in range(count):
		var a: float = randf_range(-PI * 0.9, -PI * 0.1)
		var spd: float = randf_range(140.0, 350.0)
		particles.append({
			"pos": pos, "vel": Vector2(cos(a) * spd, sin(a) * spd - 60.0),
			"size": 16.0, "color": Color("#c5cdd4"), "shape": "tape",
			"rot": randf() * PI, "vrot": randf_range(-7.0, 7.0),
			"life": randf_range(0.55, 0.82), "max_life": 0.82
		})

# ---- MAIN TICK ----

func _process(delta: float) -> void:
	var dt: float = minf(0.05, delta)
	elapsed += dt

	if mode == "MILESTONE":
		_cam.offset = Vector2.ZERO
		milestone_timer -= dt
		if milestone_timer <= 0.0:
			_proceed_from_milestone()
		queue_redraw()
		return

	if mode != "PLAYING":
		_cam.offset = Vector2.ZERO
		queue_redraw()
		return

	if hitstop > 0.0:
		hitstop -= dt
		queue_redraw()
		return

	# 1. Winding S-Curves & Undulating Coastal Hills!
	road_scroll += dt * 7.2
	curve_timer -= dt
	var slalom_overdrive: bool = boss_active and int(boss.get("phase", 1)) == 3
	if curve_timer <= 0.0:
		curve_timer = randf_range(1.6, 2.8) if slalom_overdrive else randf_range(2.6, 4.8)
		# Alternate turn directions ~75% of the time so the road sweeps through authentic S-bends!
		if randf() < 0.78:
			last_curve_sign = -last_curve_sign
		var mag: float = randf_range(0.75, 1.15) if slalom_overdrive else randf_range(0.38, 0.94)
		if _is_golden_gate_crossing():
			mag *= 0.45 # Golden Gate straighter suspension deck with gentle approach sweep!
		target_curve = clampf(last_curve_sign * mag * curve_mult, -1.25, 1.25)

	var curve_spring: float = (target_curve - road_curve) * (2.6 if slalom_overdrive else 1.65)
	road_curve_vel += (curve_spring - road_curve_vel * 2.4) * dt
	road_curve = clampf(road_curve + road_curve_vel * dt * 2.2, -1.25, 1.25)

	hill_timer -= dt
	if hill_timer <= 0.0:
		hill_timer = randf_range(2.4, 4.6)
		var hill_amp: float = 5.0 if _is_golden_gate_crossing() else 13.5
		target_hill = clampf(randf_range(-hill_amp, hill_amp) * minf(1.2, curve_mult), -14.0, 14.0)
	road_hill = lerpf(road_hill, target_hill, minf(1.0, dt * 1.25))

	# 2. Station-Wagon Suspension Bumps & Centrifugal Pine-Tree Pendulum!
	bump_timer -= dt
	if bump_timer <= 0.0:
		bump_timer = randf_range(1.50, 1.90)
		bump_vel -= 62.0
		tree_vel += randf_range(-1.2, 1.2)
		MusicEngine.trigger_expansion_joint()
	var bump_accel: float = -140.0 * bump_y - 14.0 * bump_vel
	bump_vel += bump_accel * dt
	bump_y += bump_vel * dt

	var centrifugal: float = road_curve * 7.8 + road_curve_vel * 3.4
	var tree_accel: float = -21.0 * tree_angle - 3.5 * tree_vel + centrifugal
	tree_vel += tree_accel * dt
	tree_angle = clampf(tree_angle + tree_vel * dt, -0.68, 0.68)

	if wiper_timer > 0.0:
		wiper_timer -= dt
		wiper_angle = 0.78 + sin(wiper_timer * 18.0) * 0.78
	else:
		wiper_angle += (0.78 - wiper_angle) * dt * 6.0

	# 3. Cyber-Dino Tamagotchi Relic: Auto-repairs +1 Gun-Tape Shield every 18s!
	if GameState.has_relic("dino_tamagotchi"):
		tamagotchi_timer -= dt
		if tamagotchi_timer <= 0.0:
			tamagotchi_timer = 18.0
			_trigger_tamagotchi_repair()

	# 4. Ducking, Timers & Camera Shake
	var duck_target: float = 1.0 if duck_held else 0.0
	duck_amount += (duck_target - duck_amount) * minf(1.0, dt * 16.0)
	MusicEngine.set_duck_muffle(duck_amount)
	if duck_held:
		duck_hold_time += dt
	else:
		duck_hold_time = 0.0

	dodge_flash = maxf(0.0, dodge_flash - dt * 2.8)
	fire_cooldown = maxf(0.0, fire_cooldown - dt)
	grenade_cooldown = maxf(0.0, grenade_cooldown - dt)
	recoil = maxf(0.0, recoil - dt * 7.5)
	muzzle_flash = maxf(0.0, muzzle_flash - dt)
	stun_timer = maxf(0.0, stun_timer - dt)
	hit_invuln = maxf(0.0, hit_invuln - dt)
	streak_pop = maxf(0.0, streak_pop - dt * 3.5)
	scrap_pop = maxf(0.0, scrap_pop - dt * 3.8)
	cash_pop = maxf(0.0, cash_pop - dt * 3.8)
	shake = maxf(0.0, shake - dt * 38.0)
	global_shot_cooldown = maxf(0.0, global_shot_cooldown - dt)
	if not intro_banner.is_empty() and float(intro_banner.get("timer", 0.0)) > 0.0:
		intro_banner["timer"] = float(intro_banner["timer"]) - dt

	if shake > 0.2:
		_cam.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) * 0.5
	else:
		_cam.offset = Vector2.ZERO

	# 5. RMB Finger-Gun Charge (respects Velcro Wrist-Brace 35% faster charge!)
	if finger_charging:
		var has_brace: bool = GameState.has_relic("wrist_slingshot") or GameState.has_wrist_charm
		var arm_time: float = 0.56
		if has_brace:
			arm_time *= 0.65
		if hype >= 85.0:
			arm_time *= 0.82
		finger_charge_timer += dt
		finger_charge_pct = minf(1.0, finger_charge_timer / maxf(0.22, arm_time))
		var avail: int = int(ammo_by_slot.get(1, 0))
		finger_charge_count = avail
		finger_charge_radius = minf(220.0, 72.0 + float(avail) * 16.0)
		if not finger_charge_ready and finger_charge_timer >= arm_time:
			finger_charge_ready = true
			AudioSynth.play_charge_ready()

	# 6. Reload & Auto-fire
	if reload_timer > 0.0:
		reload_timer -= dt
		if reload_timer <= 0.0:
			reload_timer = 0.0
			var wep_r: Dictionary = _get_active_weapon()
			ammo_by_slot[active_slot] = int(wep_r["clip_size"])

	if lmb_held and not finger_charging:
		var wep_f: Dictionary = _get_active_weapon()
		if bool(wep_f["auto"]):
			_handle_fire()

	# 7. Hype Decay (Foam-Ear Walkman relic slows decay by 40%!)
	time_since_kill += dt
	var hype_drain: float = 3.0
	if time_since_kill > 2.6:
		hype_drain += 4.2
	if duck_amount > 0.4 and duck_hold_time > 0.45:
		hype_drain += 10.0
	if GameState.has_relic("walkman_headphones"):
		hype_drain *= 0.60
	hype = maxf(0.0, hype - hype_drain * dt)
	MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, hype >= 85.0)

	# 8. Delayed Enemy Burst Shots
	for i in range(delayed_shots.size() - 1, -1, -1):
		var ds: Dictionary = delayed_shots[i]
		ds["t"] = float(ds["t"]) - dt
		if float(ds["t"]) <= 0.0:
			delayed_shots.remove_at(i)
			for e_var in enemies:
				var e_ds: Dictionary = e_var
				if int(e_ds["id"]) == int(ds["eid"]) and float(e_ds.get("jam_timer", 0.0)) <= 0.0:
					_fire_enemy_projectile(e_ds, float(ds["spread"]))
					break

	# 9. Thrown Player Throwables & Lingering Sap Stink-Clouds
	for i in range(player_grenades.size() - 1, -1, -1):
		var g: Dictionary = player_grenades[i]
		g["progress"] = float(g["progress"]) + dt / float(g["flight_time"])
		var t: float = minf(1.0, float(g["progress"]))
		var s_pt: Vector2 = g["start"]
		var t_pt: Vector2 = g["target"]
		g["pos"] = s_pt.lerp(t_pt, t) - Vector2(0.0, sin(t * PI) * float(g["arc_h"]))
		g["scale"] = 1.45 - 0.85 * pow(t, 0.85)
		g["rot"] = float(g["rot"]) + 14.0 * dt
		if t >= 0.50:
			for j in range(projectiles.size() - 1, -1, -1):
				var pr_g: Dictionary = projectiles[j]
				if Vector2(g["pos"]).distance_to(Vector2(float(pr_g["sx"]), float(pr_g["sy"]))) <= 55.0:
					projectiles.remove_at(j)
					_award_intercept(pr_g)
		if float(g["progress"]) >= 1.0:
			player_grenades.remove_at(i)
			_detonate_grenade(g)

	_tick_stink_clouds(dt)

	# 10. Leg Progression, Landmark Odometer & Final Boss Trigger!
	if not boss_active:
		leg_time += dt
		var leg: Dictionary = LEG_TRACKS[leg_index % LEG_TRACKS.size()]
		var beats: Array = leg["beats"]
		for b in range(beats.size() - 1, -1, -1):
			var b_dict: Dictionary = beats[b]
			if leg_time >= float(b_dict["at"]):
				if b > beat_index:
					_advance_beat(b)
				break

		if leg_index == 2 and _get_leg_progress() >= 0.68 and not boss_spawned:
			_spawn_goliath_boss()
		elif leg_index < 2 and leg_time >= leg_duration:
			_complete_leg()
			return

	_update_landmark_odometer()
	_tick_goliath_boss(dt)

	# 11. Scenery, Redwood Pillars & Enemy Director
	var beat_cur: Dictionary = _get_current_beat()
	milepost_timer -= dt
	if milepost_timer <= 0.0:
		milepost_timer = 0.28
		_spawn_mileposts()

	if _is_redwood_forest():
		redwood_pillar_timer -= dt
		if redwood_pillar_timer <= 0.0:
			redwood_pillar_timer = 0.34
			_spawn_redwood_pillars()

	scenery_spawn_timer -= dt
	if scenery_spawn_timer <= 0.0:
		scenery_spawn_timer = randf_range(0.45, 0.85)
		_spawn_scenery()

	if boss_defeated_anim <= 0.0:
		enemy_spawn_timer -= dt
		if enemy_spawn_timer <= 0.0:
			enemy_spawn_timer = float(beat_cur["spawn_rate"]) * randf_range(0.78, 1.18)
			_spawn_enemy()

	for i in range(scenery.size() - 1, -1, -1):
		var sc: Dictionary = scenery[i]
		sc["depth"] = float(sc["depth"]) - float(sc["speed"]) * dt
		sc["hit_flash"] = maxf(0.0, float(sc["hit_flash"]) - dt)
		if float(sc["depth"]) < 0.03:
			scenery.remove_at(i)

	# Rolling Redwood Logs advancing along the curved road!
	for i in range(rolling_logs.size() - 1, -1, -1):
		var rl: Dictionary = rolling_logs[i]
		rl["depth"] = float(rl["depth"]) + 0.27 * dt
		rl["rot"] = float(rl["rot"]) + 11.0 * dt
		rl["hit_flash"] = maxf(0.0, float(rl["hit_flash"]) - dt)
		var lpos: Dictionary = _project(float(rl["lane_x"]), float(rl["depth"]))
		var ls: float = float(lpos["scale"])
		var hop: float = absf(sin(float(rl["rot"]) * 1.2)) * 12.0 * ls
		rl["sx"] = float(lpos["x"])
		rl["sy"] = float(lpos["ground_y"]) - 28.0 * ls - hop
		rl["sr"] = 58.0 * ls
		if float(rl["depth"]) >= 0.99:
			rolling_logs.remove_at(i)
			_resolve_incoming_hit(false)

	# 12. Enemy Movement, DoT & Attack Token Director
	var active_lockers: int = 0
	var any_big_charging: bool = boss_active and float(boss.get("big_charge", 0.0)) > 0.0
	for e_var in enemies:
		var e_c: Dictionary = e_var
		if float(e_c["aim_lock"]) > 0.0 or float(e_c["big_charge"]) > 0.0:
			active_lockers += 1
		if float(e_c["big_charge"]) > 0.0:
			any_big_charging = true
	var claimed: int = 0

	for i in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[i]
		e["hit_flash"] = maxf(0.0, float(e["hit_flash"]) - dt)
		e["shoot_flash"] = maxf(0.0, float(e["shoot_flash"]) - dt)
		e["jam_timer"] = maxf(0.0, float(e.get("jam_timer", 0.0)) - dt)
		e["sap_timer"] = maxf(0.0, float(e.get("sap_timer", 0.0)) - dt)
		e["recoil_bounce"] = float(e["recoil_bounce"]) * maxf(0.0, 1.0 - dt * 14.0)

		# Chili Hot-Sauce Burn DoT
		if float(e.get("burn_timer", 0.0)) > 0.0:
			e["burn_timer"] = float(e["burn_timer"]) - dt
			e["burn_accum"] = float(e.get("burn_accum", 0.0)) + dt
			if float(e["burn_accum"]) >= 0.45:
				e["burn_accum"] = 0.0
				e["hp"] = float(e["hp"]) - 6.0
				_spawn_explosion(Vector2(float(e["sx"]), float(e["sy"])), 2, [Color("#ff7b00"), Color("#ffd23f")])
				if float(e["hp"]) <= 0.0:
					_destroy_enemy(e)
					continue

		if bool(e["is_roadside"]):
			e["life_timer"] = float(e["life_timer"]) - dt
			e["depth"] = float(e["depth"]) + (float(e["target_depth"]) - float(e["depth"])) * dt * 1.6
			if float(e["life_timer"]) < 2.2:
				e["depth"] = float(e["depth"]) - 0.32 * dt
			if float(e["depth"]) < 0.05:
				enemies.remove_at(i)
				continue
		else:
			var desired_d: float = minf(0.82, float(e["target_depth"]) + 0.08) if (float(e["aim_lock"]) > 0.0 or float(e["big_charge"]) > 0.0) else float(e["target_depth"])
			e["depth"] = float(e["depth"]) + (desired_d - float(e["depth"])) * dt * 2.1

			e["reposition_timer"] = float(e["reposition_timer"]) - dt
			var et_str: String = str(e["type"])
			if float(e["reposition_timer"]) <= 0.0 and float(e["aim_lock"]) <= 0.0 and float(e["big_charge"]) <= 0.0:
				e["reposition_timer"] = (1.6 if et_str == "police" else 2.5) + randf() * 1.5
				var is_air: bool = (et_str == "chopper")
				var new_idx: int = _find_free_lane(is_air, int(e["id"]))
				if new_idx != int(e["lane_idx"]) and not is_air:
					_spawn_tire_dust(Vector2(float(e["sx"]), float(e["sy"]) + 52.0), 5)
				e["lane_idx"] = new_idx
				var lanes_e: Array[float] = AIR_LANES if is_air else GROUND_LANES
				e["target_lane_x"] = lanes_e[new_idx]
				e["target_depth"] = randf_range(float(e["min_depth"]), float(e["max_depth"]))

			var steer: float = (float(e["target_lane_x"]) - float(e["lane_x"])) * (14.0 if (et_str == "police" or et_str == "chopper") else 9.5)
			e["vx"] = float(e["vx"]) + (steer - float(e["vx"]) * 4.5) * dt
			e["lane_x"] = float(e["lane_x"]) + float(e["vx"]) * dt
			var target_roll: float = clampf(float(e["vx"]) * 0.16 - road_curve * 0.05, -0.22, 0.22)
			e["body_roll"] = float(e["body_roll"]) + (target_roll - float(e["body_roll"])) * dt * 10.0

			if et_str != "chopper" and (absf(float(e["vx"])) > 0.35 or float(e["depth"]) > 0.68):
				e["dust_timer"] = float(e["dust_timer"]) - dt
				if float(e["dust_timer"]) <= 0.0:
					e["dust_timer"] = 0.12
					_spawn_tire_dust(Vector2(float(e["sx"]), float(e["sy"]) + 52.0), 2)

		_update_enemy_screen_coords(e)

		if float(e.get("jam_timer", 0.0)) > 0.0:
			e["aim_lock"] = 0.0
			e["big_charge"] = 0.0
			continue

		if float(e["depth"]) > 0.28:
			if float(e["big_charge"]) > 0.0:
				e["big_charge"] = float(e["big_charge"]) - dt
				if float(e["big_charge"]) <= 0.0:
					e["big_charge"] = 0.0
					e["fire_timer"] = float(e["fire_interval"]) * 1.05
					global_shot_cooldown = maxf(global_shot_cooldown, float(beat_cur["stagger"]))
					_resolve_incoming_hit(true)
			elif float(e["aim_lock"]) > 0.0:
				e["aim_lock"] = float(e["aim_lock"]) - dt
				if float(e["aim_lock"]) <= 0.0:
					e["aim_lock"] = 0.0
					global_shot_cooldown = maxf(global_shot_cooldown, float(beat_cur["stagger"]))
					_fire_enemy_projectile(e, 0.0)
					if str(e["type"]) == "minivan":
						delayed_shots.append({"eid": e["id"], "t": 0.32 if leg_index == 0 else 0.24, "spread": 1.0})
						if leg_index >= 2:
							delayed_shots.append({"eid": e["id"], "t": 0.48, "spread": -1.0})
					elif str(e["type"]) == "police":
						delayed_shots.append({"eid": e["id"], "t": 0.26, "spread": 0.75})
					e["fire_timer"] = float(e["fire_interval"]) * randf_range(0.82, 1.15)
					e["reposition_timer"] = minf(float(e["reposition_timer"]), 0.5)
			else:
				e["fire_timer"] = float(e["fire_timer"]) - dt
				var tokens_ok: bool = (active_lockers + claimed) < int(beat_cur["attack_tokens"])
				var proj_ok: bool = projectiles.size() < int(beat_cur["max_proj"])
				if float(e["fire_timer"]) <= 0.0 and global_shot_cooldown <= 0.0 and tokens_ok and proj_ok:
					if bool(e["is_big"]) and not any_big_charging and randf() < 0.75:
						e["big_charge"] = float(e["big_charge_max"])
						claimed += 1
						any_big_charging = true
						AudioSynth.play_big_warning()
						if str(e["type"]) == "semi":
							AudioSynth.play_semi_horn()
					else:
						e["aim_lock"] = float(e["aim_lock_max"])
						claimed += 1

	for i in range(projectiles.size() - 1, -1, -1):
		var pr: Dictionary = projectiles[i]
		pr["progress"] = float(pr["progress"]) + float(pr["speed"]) * dt
		if float(pr["progress"]) >= 1.0:
			projectiles.remove_at(i)
			_resolve_incoming_hit(false)

	for i in range(tracers.size() - 1, -1, -1):
		var tr_d: Dictionary = tracers[i]
		tr_d["life"] = float(tr_d["life"]) - dt
		if float(tr_d["life"]) <= 0.0:
			tracers.remove_at(i)

	for i in range(particles.size() - 1, -1, -1):
		var pt: Dictionary = particles[i]
		pt["pos"] = Vector2(pt["pos"]) + Vector2(pt["vel"]) * dt
		if str(pt["shape"]) != "dust":
			pt["vel"] = Vector2(pt["vel"]) + Vector2(0.0, 420.0 * dt)
		pt["rot"] = float(pt["rot"]) + float(pt["vrot"]) * dt
		pt["life"] = float(pt["life"]) - dt
		if float(pt["life"]) <= 0.0:
			particles.remove_at(i)

	for i in range(popups.size() - 1, -1, -1):
		var pop: Dictionary = popups[i]
		pop["pos"] = Vector2(pop["pos"]) + Vector2(pop["vel"]) * dt
		pop["life"] = float(pop["life"]) - dt
		if float(pop["life"]) <= 0.0:
			popups.remove_at(i)

	queue_redraw()

func _tick_stink_clouds(dt: float) -> void:
	for i in range(stink_clouds.size() - 1, -1, -1):
		var sc: Dictionary = stink_clouds[i]
		sc["timer"] = float(sc["timer"]) - dt
		sc["tick_accum"] = float(sc["tick_accum"]) + dt
		var cp: Vector2 = sc["pos"]
		var cr: float = float(sc["radius"])
		var do_tick: bool = false
		if float(sc["tick_accum"]) >= 0.50:
			sc["tick_accum"] = 0.0
			do_tick = true

		for j in range(enemies.size() - 1, -1, -1):
			var e: Dictionary = enemies[j]
			var ep: Vector2 = Vector2(float(e["sx"]), float(e["sy"]))
			if cp.distance_to(ep) <= cr + float(e["sr"]) * 0.5:
				e["jam_timer"] = maxf(float(e.get("jam_timer", 0.0)), 0.75)
				e["sap_timer"] = maxf(float(e.get("sap_timer", 0.0)), 1.5)
				if float(e["big_charge"]) > 0.0:
					e["big_charge"] = 0.0
				if do_tick:
					e["hp"] = float(e["hp"]) - 10.0
					if float(e["hp"]) <= 0.0:
						_destroy_enemy(e)

		if do_tick and boss_active and not boss.is_empty() and float(boss.get("hp", 0.0)) > 0.0:
			if cp.distance_to(Vector2(boss["cab_pos"])) <= cr + float(boss["cab_r"]):
				boss["sap_timer"] = maxf(float(boss.get("sap_timer", 0.0)), 1.5)
				_damage_goliath_core(14.0, false, cp, false)

		if float(sc["timer"]) <= 0.0:
			stink_clouds.remove_at(i)

func _trigger_tamagotchi_repair() -> void:
	var target_cw: Dictionary = {}
	if not GameState.crafted_weapon.is_empty():
		var d2: int = int(GameState.crafted_weapon.get("durability", 0))
		var m2: int = int(GameState.crafted_weapon.get("max_durability", d2))
		if d2 < m2:
			target_cw = GameState.crafted_weapon
	if target_cw.is_empty() and not GameState.secondary_weapon.is_empty():
		var d3: int = int(GameState.secondary_weapon.get("durability", 0))
		var m3: int = int(GameState.secondary_weapon.get("max_durability", d3))
		if d3 < m3:
			target_cw = GameState.secondary_weapon
	if not target_cw.is_empty():
		target_cw["durability"] = int(target_cw["durability"]) + 1
		GameState.stats_changed.emit()
		AudioSynth.play_relic_chime()
		_add_popup("CYBER-DINO BEEP! +1 GUN TAPE!", 365.0, 96.0, 22, Color("#52e068"), true, INK, 0.9)

func _update_enemy_screen_coords(e: Dictionary) -> void:
	var is_air: bool = (str(e["type"]) == "chopper")
	var pos: Dictionary = _project(float(e["lane_x"]), float(e["depth"]), float(e["altitude"]) if is_air else 0.0)
	var s: float = float(pos["scale"])
	var bounce: float = sin(elapsed * 7.2 + float(e["seed"])) * 7.0 if is_air else (sin(elapsed * 26.0 + float(e["seed"])) * 2.8 + float(e["recoil_bounce"]))
	var spec: Dictionary = ENEMY_SPRITES.get(str(e["type"]), ENEMY_SPRITES["sedan"])
	e["sx"] = float(pos["x"])
	e["sy"] = float(pos["y"]) + bounce - float(e["hit_oy"]) * s
	e["sr"] = float(e["hit_r"]) * s
	e["weak_x"] = float(pos["x"])
	e["weak_y"] = (float(pos["y"]) + bounce + 24.0 * s) if is_air else (float(pos["y"]) + bounce - float(spec["h"]) * float(spec["turret_frac"]) * s)
	e["weak_r"] = float(e["weak_r_base"]) * s

# ---- LEG MILESTONE ARRIVAL CARDS & VICTORY POSTCARD ----

func _complete_leg() -> void:
	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_vehicle_driving(false)
	lmb_held = false
	duck_held = false
	_cancel_finger_charge(true)

	if leg_index == 0:
		GameState.unlock_leg_rewards(0)
		GameState.current_leg_index = 1
		GameState.total_miles_driven = maxi(GameState.total_miles_driven, 195)
		GameState.finger_level = maxi(GameState.finger_level, 2)
		GameState.reset_hub_timer("gas_station")
		AudioSynth.play_victory_fanfare()
		_show_milestone_arrival_card(
			"MILE 195 • LEG 1 COMPLETE!",
			"ARRIVED: MORRO BAY — NEW 2x4 BLUEPRINTS UNLOCKED!",
			"UNLOCKED: HYDRO-SOAKER LANCE • CHILI HOT-SAUCE • ALARM-CLOCK AUTOLOADER!\nFINGER GUNS UPGRADED TO LV 2!   |   LEG HAUL: +%d 🔧 SCRAP & +$%d CASH" % [leg_scrap_earned, leg_cash_earned],
			"PULL INTO MORRO BAY 99c GAS & FORGE ▶",
			"gas_station_lot",
			Color("#ffd23f")
		)
	elif leg_index == 1:
		GameState.unlock_leg_rewards(1)
		GameState.current_leg_index = 2
		GameState.total_miles_driven = maxi(GameState.total_miles_driven, 345)
		GameState.finger_level = maxi(GameState.finger_level, 3)
		# Leg 2 Branch A route bonus: Bonus Relic Roll on clearing Big Sur & Bixby Bridge!
		var relic_bonus_line: String = ""
		if route_branch == "A":
			var unowned: Array[String] = []
			for rid in GameState.RELICS.keys():
				var r_str: String = str(rid)
				if not GameState.has_relic(r_str):
					unowned.append(r_str)
			if not unowned.is_empty():
				var picked_r: String = unowned[randi() % unowned.size()]
				GameState.grant_relic(picked_r)
				var r_info: Dictionary = GameState.RELICS[picked_r]
				relic_bonus_line = "\nBIXBY BRIDGE BONUS RELIC: %s!" % str(r_info["name"])
		GameState.reset_hub_timer("diner")
		AudioSynth.play_victory_fanfare()
		_show_milestone_arrival_card(
			"MILE 345 • LEG 2 COMPLETE!",
			"ARRIVED: MONTEREY BAY — ROMAN-CANDLE & POP-ROCKS BLUEPRINTS UNLOCKED!",
			"UNLOCKED: PVC ROMAN-CANDLE POD • POP-ROCKS CLUSTER!   |   DUAL FINGER GUNS LV 3!\nLEG HAUL: +%d 🔧 SCRAP & +$%d CASH%s" % [leg_scrap_earned, leg_cash_earned, relic_bonus_line],
			"PULL INTO MONTEREY CHROME STAR DINER ▶",
			"diner_lot",
			Color("#4cc9f0")
		)
	else:
		_trigger_end_screen(true)

func _show_milestone_arrival_card(tag_txt: String, title_txt: String, body_txt: String, btn_txt: String, target_room: String, accent: Color) -> void:
	mode = "MILESTONE"
	milestone_timer = 3.6
	milestone_target_room = target_room
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_clear_overlay()
	_overlay_root.visible = true

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 5, 16))
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var tag: Label = Label.new()
	tag.text = tag_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#2a9d5c"))
	tag.add_theme_font_size_override("font_size", 17)
	vb.add_child(tag)

	var title: Label = Label.new()
	title.text = title_txt
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 24)
	vb.add_child(title)

	var desc: Label = Label.new()
	desc.text = body_txt
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_color_override("font_color", Color("#4a3726"))
	desc.add_theme_font_size_override("font_size", 16)
	vb.add_child(desc)

	var go_btn: Button = _make_btn(btn_txt, accent)
	go_btn.pressed.connect(_proceed_from_milestone)
	vb.add_child(go_btn)

func _proceed_from_milestone() -> void:
	if mode != "MILESTONE" or milestone_target_room.is_empty():
		return
	var dest: String = milestone_target_room
	mode = "TRANSITIONING"
	_overlay_root.visible = false
	GameState.patience_paused = false
	SceneManager.goto_room(dest, "default")
	if dest == "gas_station_lot":
		GameState.toast_requested.emit("ARRIVED: MORRO BAY — NEW 2x4 BLUEPRINTS UNLOCKED!", Color("#ffd23f"))
	elif dest == "diner_lot":
		GameState.toast_requested.emit("ARRIVED: MONTEREY BAY — ROMAN-CANDLE & POP-ROCKS UNLOCKED!", Color("#4cc9f0"))

func _make_style(bg: Color, border: Color = INK, bw: int = 4, rad: int = 12) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

func _make_btn(txt: String, bg: Color, fg: Color = INK) -> Button:
	var b: Button = Button.new()
	b.text = txt
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_stylebox_override("normal", _make_style(bg, INK, 3, 10))
	b.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.12), INK, 3, 10))
	b.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.10), INK, 3, 10))
	return b

func _clear_overlay() -> void:
	for c in _overlay_root.get_children():
		c.queue_free()

func _open_pause_menu() -> void:
	mode = "PAUSED"
	lmb_held = false
	duck_held = false
	_cancel_finger_charge(true)
	MusicEngine.set_duck_muffle(0.75)
	MusicEngine.set_vehicle_driving(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_clear_overlay()
	_overlay_root.visible = true

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8")))
	center.add_child(panel)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var h: Label = Label.new()
	h.text = "%s — MILE %d PAUSED" % [route_code, current_mile]
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_color_override("font_color", Color("#d9483b"))
	h.add_theme_font_size_override("font_size", 26)
	vb.add_child(h)

	var resume_btn: Button = _make_btn("RESUME CALIFORNIA HIGHWAY [ESC]", Color("#52e068"))
	resume_btn.pressed.connect(_resume_from_pause)
	vb.add_child(resume_btn)

	var audio_row: HBoxContainer = HBoxContainer.new()
	audio_row.add_theme_constant_override("separation", 10)
	vb.add_child(audio_row)

	var p_music_btn: Button = _make_btn("MUSIC OFF" if MusicEngine.music_muted else "MUSIC ON", Color("#4cc9f0"))
	p_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_music_btn.pressed.connect(func() -> void:
		var is_muted: bool = MusicEngine.toggle_music()
		p_music_btn.text = "MUSIC OFF" if is_muted else "MUSIC ON"
	)
	audio_row.add_child(p_music_btn)

	var p_sfx_btn: Button = _make_btn("SFX OFF" if AudioSynth.muted else "SFX ON", Color("#ffd23f"))
	p_sfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_sfx_btn.pressed.connect(func() -> void:
		AudioSynth.muted = not AudioSynth.muted
		p_sfx_btn.text = "SFX OFF" if AudioSynth.muted else "SFX ON"
	)
	audio_row.add_child(p_sfx_btn)

	var exit_btn: Button = _make_btn("PULL OVER TO LAST PIT STOP", Color("#ffd23f"))
	exit_btn.pressed.connect(func() -> void:
		mode = "TRANSITIONING"
		_overlay_root.visible = false
		MusicEngine.set_duck_muffle(0.0)
		MusicEngine.set_vehicle_driving(false)
		var target: String = "home_yard" if leg_index == 0 else ("gas_station_lot" if leg_index == 1 else "diner_lot")
		var hub: String = "home" if leg_index == 0 else ("gas_station" if leg_index == 1 else "diner")
		GameState.reset_hub_timer(hub)
		SceneManager.goto_room(target, "default")
	)
	vb.add_child(exit_btn)

func _resume_from_pause() -> void:
	_overlay_root.visible = false
	mode = "PLAYING"
	MusicEngine.set_duck_muffle(duck_amount)
	MusicEngine.set_vehicle_driving(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _trigger_end_screen(won: bool) -> void:
	mode = "VICTORY" if won else "GAMEOVER"
	lmb_held = false
	duck_held = false
	_cancel_finger_charge(true)
	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_vehicle_driving(false)
	MusicEngine.set_mode("EXPLORE", leg_index, false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_clear_overlay()
	_overlay_root.visible = true
	if won:
		GameState.run_boss_defeated = true
		GameState.total_miles_driven = 615
		AudioSynth.play_victory_fanfare()

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 5, 16))
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var tag: Label = Label.new()
	tag.text = "GOLIATH MK-IV DEFEATED • LA -> MORRO BAY -> BIG SUR -> GOLDEN GATE -> REDWOODS!" if won else "0 IMAGINATION HEARTS — DAYDREAM BUSTED AT MILE %d!" % current_mile
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#2a9d5c") if won else Color("#e63946"))
	tag.add_theme_font_size_override("font_size", 15)
	vb.add_child(tag)

	var title: Label = Label.new()
	title.text = "WELCOME TO REDWOOD NATIONAL PARK — 615-MILE CALIFORNIA ROAD TRIP COMPLETE!" if won else "BACKSEAT HIGHWAY WIPEOUT!"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 24 if won else 30)
	vb.add_child(title)

	var wep1_name: String = str(GameState.crafted_weapon.get("name", "Dual Finger Guns")) if not GameState.crafted_weapon.is_empty() else "Dual Finger Guns Lv %d" % GameState.finger_level
	var wep2_str: String = (" + " + str(GameState.secondary_weapon.get("name", ""))) if not GameState.secondary_weapon.is_empty() else ""
	var relic_names: PackedStringArray = []
	for rid in GameState.owned_relics:
		if GameState.RELICS.has(rid):
			var rd: Dictionary = GameState.RELICS[rid]
			relic_names.append(str(rd["icon"]))
	var relic_str: String = ", ".join(relic_names) if not relic_names.is_empty() else "None"

	var stats: Label = Label.new()
	stats.text = (
		"MILES DRIVEN: %d / 615 MI   |   TOTAL ENEMIES BLASTED: %d   |   BEST STREAK: x%d\n" % [GameState.total_miles_driven, maxi(GameState.run_kills, total_kills), best_streak]
		+ "INTERCEPTS: %d   |   HITS DUCKED: %d   |   STASH: %d 🔧 SCRAP & $%d CASH\n" % [total_intercepts, total_dodges, GameState.scrap, GameState.cash]
		+ "2x4 ARSENAL: %s%s\n90s RELICS COLLECTED (%d): %s" % [wep1_name, wep2_str, GameState.owned_relics.size(), relic_str]
	)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_color_override("font_color", Color("#4a3726"))
	stats.add_theme_font_size_override("font_size", 15)
	vb.add_child(stats)

	if won:
		var btn_row: HBoxContainer = HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 12)
		vb.add_child(btn_row)

		var outpost_btn: Button = _make_btn("EXPLORE REDWOOD OUTPOST!", Color("#ffd23f"))
		outpost_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		outpost_btn.pressed.connect(func() -> void:
			mode = "TRANSITIONING"
			_overlay_root.visible = false
			GameState.reset_hub_timer("redwood_outpost")
			GameState.patience_paused = true
			if ResourceLoader.exists("res://scripts/world/RedwoodOutpost.gd"):
				SceneManager.goto_room("redwood_outpost", "default")
			else:
				SceneManager.goto_room("diner_lot", "default")
		)
		btn_row.add_child(outpost_btn)

		var replay_btn: Button = _make_btn("PLAY NEW ROAD TRIP!", Color("#52e068"))
		replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		replay_btn.pressed.connect(func() -> void:
			mode = "TRANSITIONING"
			_overlay_root.visible = false
			GameState.reset_run()
			SceneManager.goto_room("kid_bedroom", "default")
		)
		btn_row.add_child(replay_btn)
	else:
		var retry_btn: Button = _make_btn("RETRY %s ▶" % route_code, Color("#52e068"))
		retry_btn.pressed.connect(func() -> void:
			GameState.hearts = GameState.max_hearts
			GameState.stats_changed.emit()
			_start_leg(leg_index)
		)
		vb.add_child(retry_btn)

		var stop_btn: Button = _make_btn("RETURN TO PIT STOP TO FORGE & SHOP", Color("#ffd23f"))
		stop_btn.pressed.connect(func() -> void:
			mode = "TRANSITIONING"
			_overlay_root.visible = false
			GameState.hearts = GameState.max_hearts
			var target: String = "home_yard" if leg_index == 0 else ("gas_station_lot" if leg_index == 1 else "diner_lot")
			var hub: String = "home" if leg_index == 0 else ("gas_station" if leg_index == 1 else "diner")
			GameState.reset_hub_timer(hub)
			SceneManager.goto_room(target, "default")
		)
		vb.add_child(stop_btn)

# ---- DRAWING PRIMITIVES ----

func _draw_comic_text(text: String, pos: Vector2, font_size: int, fill: Color = Color("#ffd23f"), outline_size: int = 5, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	if _font == null or text.is_empty():
		return
	var sz: Vector2 = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var dx: float = pos.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		dx -= sz.x * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		dx -= sz.x
	var dy: float = pos.y + sz.y * 0.28
	if outline_size > 0:
		draw_string_outline(_font, Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline_size, INK)
	draw_string(_font, Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fill)

func _make_rounded_poly(rect: Rect2, radius: float) -> PackedVector2Array:
	var r: float = minf(radius, minf(rect.size.x * 0.5, rect.size.y * 0.5))
	var pts: PackedVector2Array = PackedVector2Array()
	var corners: Array[Vector2] = [
		Vector2(rect.end.x - r, rect.position.y + r),
		Vector2(rect.end.x - r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.position.y + r)
	]
	var starts: Array[float] = [-PI * 0.5, 0.0, PI * 0.5, PI]
	for ci in range(4):
		var c: Vector2 = corners[ci]
		var a0: float = starts[ci]
		for s in range(5):
			var a: float = a0 + (PI * 0.5) * (float(s) / 4.0)
			pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts

func _draw_rounded_rect(rect: Rect2, radius: float, fill: Color, border_w: float = 3.0, border_col: Color = INK) -> void:
	var pts: PackedVector2Array = _make_rounded_poly(rect, radius)
	if fill.a > 0.001:
		draw_colored_polygon(pts, fill)
	if border_w > 0.0:
		var closed: PackedVector2Array = pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, border_col, border_w, true)

func _draw_starburst(center: Vector2, outer_r: float, inner_r: float, points: int, fill: Color, border_w: float = 3.0) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var total: int = points * 2
	for i in range(total):
		var r: float = outer_r if (i % 2 == 0) else inner_r
		var a: float = (float(i) * PI / float(points)) - PI * 0.5
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, fill)
	if border_w > 0.0:
		var closed: PackedVector2Array = pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, INK, border_w, true)

func _draw_ellipse_filled(center: Vector2, rx: float, ry: float, col: Color, segs: int = 24) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(segs):
		var a: float = float(i) * TAU / float(segs)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)

func _draw_dashed_ellipse(center: Vector2, rx: float, ry: float, dashes: int, phase: float, col: Color, width: float) -> void:
	var step: float = TAU / float(dashes)
	for i in range(dashes):
		var a0: float = phase + float(i) * step
		var a1: float = a0 + step * 0.55
		var p0: Vector2 = center + Vector2(cos(a0) * rx, sin(a0) * ry)
		var p1: Vector2 = center + Vector2(cos(a1) * rx, sin(a1) * ry)
		draw_line(p0, p1, col, width, true)

func _draw_heart(center: Vector2, sz: float, filled: bool) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		center + Vector2(0.0, sz * 1.15),
		center + Vector2(-sz * 0.92, sz * 0.25),
		center + Vector2(-sz * 0.85, -sz * 0.35),
		center + Vector2(-sz * 0.35, -sz * 0.52),
		center + Vector2(0.0, -sz * 0.12),
		center + Vector2(sz * 0.35, -sz * 0.52),
		center + Vector2(sz * 0.85, -sz * 0.35),
		center + Vector2(sz * 0.92, sz * 0.25)
	])
	draw_colored_polygon(pts, Color("#ff4d6d") if filled else Color("#4a4038"))
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, INK, 2.8, true)
	if filled:
		draw_circle(center + Vector2(-sz * 0.34, -sz * 0.12), sz * 0.18, Color(1, 1, 1, 0.55))

# ---- MASTER RENDER PIPELINE ----

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_california_horizon_and_highway()

	# Depth-sorted California props, rolling logs, regular enemies & GOLIATH MK-IV Final Boss (far -> near)
	var drawables: Array = []
	for sc_var in scenery:
		var sc: Dictionary = sc_var
		drawables.append({"depth": float(sc["depth"]), "kind": "sc", "ref": sc})
	for rl_var in rolling_logs:
		var rl: Dictionary = rl_var
		drawables.append({"depth": float(rl["depth"]), "kind": "log", "ref": rl})
	for e_var in enemies:
		var e: Dictionary = e_var
		var ed: float = float(e["depth"]) + (0.05 if str(e["type"]) == "chopper" else 0.0)
		drawables.append({"depth": ed, "kind": "en", "ref": e})
	if boss_active and not boss.is_empty():
		drawables.append({"depth": float(boss.get("depth", 0.56)), "kind": "boss", "ref": boss})

	drawables.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["depth"]) < float(b["depth"]))
	for item_var in drawables:
		var item: Dictionary = item_var
		var k: String = str(item["kind"])
		if k == "sc":
			_draw_scenery_prop(item["ref"])
		elif k == "log":
			_draw_rolling_log(item["ref"])
		elif k == "boss":
			_draw_goliath_boss()
		else:
			_draw_enemy(item["ref"])

	# Golden Gate Bridge Towers straddle OVER the road at specific depths during Leg 3 Part 1!
	if _is_golden_gate_crossing():
		_draw_golden_gate_towers_and_cables()

	_draw_stink_clouds()
	for pr_var in projectiles:
		_draw_projectile(pr_var)
	_draw_player_grenades()
	_draw_tracers()

	_draw_station_wagon_interior()
	_draw_foreground_weapon()
	_draw_particles_and_popups()
	_draw_hud()
	_draw_crosshair()

# ---- CALIFORNIA HORIZON LANDMARKS & 40-STRIP WINDING HIGHWAY ----

func _draw_california_horizon_and_highway() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var prog: float = _get_leg_progress()
	var hz_y: float = get_road_ground_y(0.015)

	# 1. Full-screen zero-gap sky & ground base colors
	var sky_col: Color = Color("#58b8eb")
	var ground_col: Color = Color("#d9be7a")
	var bg_key: String = "bg_coast"

	if route_theme == "mojave_canyon":
		sky_col = Color("#60b8e6"); ground_col = Color("#d69e5c"); bg_key = "bg_desert"
	elif route_theme == "big_sur_bixby":
		sky_col = Color("#48a9e0"); ground_col = Color("#4c824e"); bg_key = "bg_coast"
	elif route_theme == "santa_cruz":
		sky_col = Color("#5ac0f0"); ground_col = Color("#d8be6c"); bg_key = "bg_coast"
	elif leg_index == 2:
		if prog < 0.38:
			sky_col = Color("#8db5cc"); ground_col = Color("#2b5d7a"); bg_key = "bg_coast"
		else:
			sky_col = Color("#d97c4e"); ground_col = Color("#5c442f"); bg_key = "bg_redwoods"

	draw_rect(Rect2(-60.0, -40.0, W + 120.0, hz_y + 60.0), sky_col)
	draw_rect(Rect2(-60.0, hz_y, W + 120.0, H - hz_y + 80.0), ground_col)

	# 2. Wide Parallax-Panning Illustrated Backdrop (clamped generously wider than viewport so zero black edges!)
	var bg_tex: Texture2D = _tex.get(bg_key, null)
	var pan_x: float = -road_curve * 115.0
	var hill_pan_y: float = road_hill * 0.55
	if bg_tex != null:
		draw_texture_rect(bg_tex, Rect2(-210.0 + pan_x, -28.0 + hill_pan_y, W + 420.0, H + 48.0), false)

	# 3. 40-Strip Perspective-Projected Winding & Undulating Highway!
	var on_bixby: bool = _is_bixby_crossing()
	var on_gg: bool = _is_golden_gate_crossing()
	var left_edge_pts: PackedVector2Array = PackedVector2Array()
	var right_edge_pts: PackedVector2Array = PackedVector2Array()

	for i in range(ROAD_STRIPS):
		var d0: float = maxf(0.015, float(i) / float(ROAD_STRIPS))
		var d1: float = float(i + 1) / float(ROAD_STRIPS)
		var p0: Dictionary = _project(0.0, d0)
		var p1: Dictionary = _project(0.0, d1)
		var band_idx: int = int(floor(d0 * 20.0 + road_scroll * 3.6))
		var alt: bool = (band_idx % 2 == 0)

		var gy0: float = float(p0["ground_y"])
		var gy1: float = float(p1["ground_y"]) + 1.0
		if gy1 <= gy0 + 0.5:
			continue
		var x0: float = float(p0["x"])
		var x1: float = float(p1["x"])
		var hw0: float = float(p0["road_hw"])
		var hw1: float = float(p1["road_hw"])

		if left_edge_pts.is_empty():
			left_edge_pts.append(Vector2(x0 - hw0, gy0))
			right_edge_pts.append(Vector2(x0 + hw0, gy0))
		left_edge_pts.append(Vector2(x1 - hw1, gy1))
		right_edge_pts.append(Vector2(x1 + hw1, gy1))

		# Per-strip Roadside Biome Terrain (Sparkling Pacific Surf, Cliffs, Bay Water, or Redwood Ferns!)
		_draw_strip_biome_sides(i, d0, gy0, gy1, x0, x1, hw0, hw1, alt, on_bixby, on_gg)

		# Rumble Shoulder / Bridge Deck Curb
		var sh0: float = hw0 * (1.07 if (on_bixby or on_gg) else 1.13)
		var sh1: float = hw1 * (1.07 if (on_bixby or on_gg) else 1.13)
		var sh_col: Color = Color("#b88f56") if alt else Color("#9c7847")
		if on_bixby:
			sh_col = Color("#ece6d8") if alt else Color("#d8d0bf")
		elif on_gg:
			sh_col = Color("#e04f26") if alt else Color("#c23e1b")
		elif _is_redwood_forest():
			sh_col = Color("#6e5036") if alt else Color("#573e29")
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0 - sh0, gy0), Vector2(x0 + sh0, gy0),
			Vector2(x1 + sh1, gy1), Vector2(x1 - sh1, gy1)
		]), sh_col)

		# 4-Lane Curving Asphalt Slab
		var slab_col: Color = Color("#50555e") if (band_idx % 6 == 0) else (Color("#696e78") if alt else Color("#5e636c"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0 - hw0, gy0), Vector2(x0 + hw0, gy0),
			Vector2(x1 + hw1, gy1), Vector2(x1 - hw1, gy1)
		]), slab_col)

		# Outer White Fog Stripes
		var e0: float = maxf(1.8, hw0 * 0.034)
		var e1: float = maxf(2.0, hw1 * 0.034)
		var edge_col: Color = Color("#f5f1e2")
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0 - hw0 + e0, gy0), Vector2(x0 - hw0 + e0 * 2.0, gy0),
			Vector2(x1 - hw1 + e1 * 2.0, gy1), Vector2(x1 - hw1 + e1, gy1)
		]), edge_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0 + hw0 - e0 * 2.0, gy0), Vector2(x0 + hw0 - e0, gy0),
			Vector2(x1 + hw1 - e1, gy1), Vector2(x1 + hw1 - e1 * 2.0, gy1)
		]), edge_col)

		# Double-Yellow California Center Stripes!
		var sep0: float = maxf(1.2, hw0 * 0.016)
		var sep1: float = maxf(1.6, hw1 * 0.016)
		var yw0: float = maxf(1.2, hw0 * 0.014)
		var yw1: float = maxf(1.6, hw1 * 0.014)
		for side_y in [-1.0, 1.0]:
			var sy_f: float = float(side_y)
			var cx0: float = x0 + sy_f * sep0
			var cx1: float = x1 + sy_f * sep1
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx0 - yw0, gy0), Vector2(cx0 + yw0, gy0),
				Vector2(cx1 + yw1, gy1), Vector2(cx1 - yw1, gy1)
			]), Color("#ffd23f"))

		# Dashed White Inner Lane Dividers
		if alt:
			var dash_col: Color = Color(0.96, 0.95, 0.89, 0.80)
			for lm_v in [-0.5, 0.5]:
				var lm: float = float(lm_v)
				var lx0: float = x0 + lm * hw0
				var lx1: float = x1 + lm * hw1
				var dw0: float = maxf(1.1, hw0 * 0.014)
				var dw1: float = maxf(1.5, hw1 * 0.014)
				draw_colored_polygon(PackedVector2Array([
					Vector2(lx0 - dw0, gy0), Vector2(lx0 + dw0, gy0),
					Vector2(lx1 + dw1, gy1), Vector2(lx1 - dw1, gy1)
				]), dash_col)

		# Curving Coastal Sea-Walls, Big Sur Guardrails & Bridge Balustrades!
		_draw_strip_guardrails(i, band_idx, gy0, gy1, x0, x1, sh0, sh1, on_bixby, on_gg)

	# Continuous curved KND ink outlines along both road edges!
	if left_edge_pts.size() >= 2:
		draw_polyline(left_edge_pts, INK, 3.2, true)
		draw_polyline(right_edge_pts, INK, 3.2, true)

func _draw_strip_biome_sides(i: int, d0: float, gy0: float, gy1: float, x0: float, x1: float, hw0: float, hw1: float, alt: bool, on_bixby: bool, on_gg: bool) -> void:
	if gy1 <= gy0 + 0.5:
		return
	var sh0: float = hw0 * 1.13
	var sh1: float = hw1 * 1.13

	if on_gg:
		# Deep San Francisco Bay water on both sides of Golden Gate Bridge!
		var bay_col: Color = Color("#245573") if alt else Color("#1e4963")
		draw_rect(Rect2(0.0, gy0, maxf(0.0, x0 - sh0 + 18.0), gy1 - gy0), bay_col)
		draw_rect(Rect2(minf(W, x0 + sh0 - 18.0), gy0, W, gy1 - gy0), bay_col)
		if i % 4 == 0:
			var foam_x: float = x0 - sh0 - 45.0 - sin(elapsed * 2.5 + d0 * 9.0) * 18.0
			draw_line(Vector2(foam_x - 26.0, gy0 + 2.0), Vector2(foam_x, gy0 + 2.0), Color(0.88, 0.96, 1.0, 0.42), 2.0)
		return

	if on_bixby:
		return

	if route_theme == "malibu_coast" or route_theme == "big_sur_bixby":
		# Left of highway = Sparkling Pacific Ocean & Animated Whitecap Surf!
		var surf_edge0: float = maxf(-390.0, x0 - sh0 - (24.0 + d0 * 55.0))
		var surf_edge1: float = maxf(-390.0, x1 - sh1 - (24.0 + d0 * 58.0))
		var ocean_col: Color = Color("#1691a6") if alt else Color("#127e91")
		draw_colored_polygon(PackedVector2Array([
			Vector2(-420.0, gy0), Vector2(surf_edge0, gy0),
			Vector2(surf_edge1, gy1), Vector2(-420.0, gy1)
		]), ocean_col)
		# Sandy Malibu Beach OR Rocky Big Sur Cliff Drop between ocean and shoulder
		var bank_col: Color = (Color("#f0d394") if alt else Color("#e3c37f")) if route_theme == "malibu_coast" else (Color("#4d6b53") if alt else Color("#3e5743"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(surf_edge0, gy0), Vector2(maxf(surf_edge0 + 4.0, x0 - sh0), gy0),
			Vector2(maxf(surf_edge1 + 4.0, x1 - sh1), gy1), Vector2(surf_edge1, gy1)
		]), bank_col)
		# Animated rolling whitecap surf line!
		var wave_sway: float = sin(elapsed * 3.8 + d0 * 14.0) * (8.0 + d0 * 14.0)
		draw_line(Vector2(surf_edge0 + wave_sway, gy0), Vector2(surf_edge1 + wave_sway, gy1), Color(1.0, 1.0, 1.0, 0.80), 3.0 + d0 * 3.0)
		# Right of highway = Coastal Sandstone Bluff / Emerald Big Sur Slope
		var bluff_col: Color = (Color("#d4a76a") if alt else Color("#c2965b")) if route_theme == "malibu_coast" else (Color("#3d7044") if alt else Color("#325e38"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(minf(W + 390.0, x0 + sh0), gy0), Vector2(W + 420.0, gy0),
			Vector2(W + 420.0, gy1), Vector2(minf(W + 390.0, x1 + sh1), gy1)
		]), bluff_col)
	elif _is_redwood_forest():
		# Warm, rich dappled Redwood forest-floor earth blending naturally with bg_redwoods.jpg & Redwood trunks!
		var forest_col: Color = Color("#6b5139") if alt else Color("#5c442f")
		draw_colored_polygon(PackedVector2Array([
			Vector2(-420.0, gy0), Vector2(maxf(-390.0, x0 - sh0), gy0),
			Vector2(maxf(-390.0, x1 - sh1), gy1), Vector2(-420.0, gy1)
		]), forest_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(minf(W + 390.0, x0 + sh0), gy0), Vector2(W + 420.0, gy0),
			Vector2(W + 420.0, gy1), Vector2(minf(W + 390.0, x1 + sh1), gy1)
		]), forest_col)
	elif alt:
		var dust_col: Color = Color(0.86, 0.68, 0.38, 0.28) if route_theme == "mojave_canyon" else Color(0.84, 0.78, 0.46, 0.26)
		draw_rect(Rect2(0.0, gy0, W, gy1 - gy0), dust_col)

func _draw_strip_guardrails(i: int, band_idx: int, gy0: float, gy1: float, x0: float, x1: float, sh0: float, sh1: float, on_bixby: bool, on_gg: bool) -> void:
	if gy1 <= gy0 + 0.5:
		return
	var sc_factor: float = 0.22 + (float(i) / float(ROAD_STRIPS)) * 0.95
	if on_bixby:
		var rh0: float = 14.0 * sc_factor
		var rh1: float = 15.5 * sc_factor
		var b_col: Color = Color("#f5f2e9") if (band_idx % 2 == 0) else Color("#ded9cc")
		for side_b in [-1.0, 1.0]:
			var sb: float = float(side_b)
			var rx0: float = x0 + sb * sh0
			var rx1: float = x1 + sb * sh1
			draw_line(Vector2(rx0, gy0 - rh0 * 0.5), Vector2(rx1, gy1 - rh1 * 0.5), b_col, maxf(3.0, 7.5 * sc_factor))
			draw_line(Vector2(rx0, gy0 - rh0), Vector2(rx1, gy1 - rh1), INK, 2.0)
	elif on_gg:
		var gh0: float = 15.0 * sc_factor
		var gh1: float = 16.5 * sc_factor
		var g_col: Color = Color("#e04f26") if (band_idx % 2 == 0) else Color("#b83916")
		for side_g in [-1.0, 1.0]:
			var sg: float = float(side_g)
			var gx0: float = x0 + sg * sh0
			var gx1: float = x1 + sg * sh1
			draw_line(Vector2(gx0, gy0 - gh0 * 0.5), Vector2(gx1, gy1 - gh1 * 0.5), g_col, maxf(3.0, 8.0 * sc_factor))
			draw_line(Vector2(gx0, gy0 - gh0), Vector2(gx1, gy1 - gh1), INK, 2.0)
	elif (route_theme == "big_sur_bixby" or route_theme == "malibu_coast") and (band_idx % 2 == 0):
		var wx0: float = x0 - sh0
		var wx1: float = x1 - sh1
		var wh: float = 11.0 * sc_factor
		draw_line(Vector2(wx0, gy0 - wh), Vector2(wx1, gy1 - wh), Color("#f2eee4"), maxf(2.5, 5.5 * sc_factor))
		draw_line(Vector2(wx0, gy0 - wh), Vector2(wx1, gy1 - wh), INK, 1.5)

func _draw_golden_gate_towers_and_cables() -> void:
	var tex: Texture2D = _tex.get("hwy_goldengate_tower", null)
	if tex == null:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var gg_u: float = clampf(_get_leg_progress() / 0.38, 0.0, 1.0)
	# Painted International-Orange Art-Deco Golden Gate Tower Portals framed inside the rear window!
	var tower_depths: Array[float] = [
		0.05 + fposmod(0.08 + gg_u * 0.95, 0.44),
		0.05 + fposmod(0.30 + gg_u * 0.95, 0.44)
	]
	tower_depths.sort()

	for td in tower_depths:
		if td < 0.05 or td > 0.50:
			continue
		var tp: Dictionary = _project(0.0, td)
		var tx: float = get_road_center_x(td)
		var ty: float = float(tp["ground_y"])
		var hw: float = float(tp["road_hw"])
		var tower_w: float = maxf(165.0, hw * 3.15)
		var tower_h: float = tower_w * (324.0 / 237.0)
		var fade_a: float = clampf((0.50 - td) / 0.09, 0.0, 1.0)
		draw_texture_rect(tex, Rect2(tx - tower_w * 0.5, ty + 6.0 - tower_h, tower_w, tower_h), false, Color(1.0, 1.0, 1.0, fade_a))

# ---- PAINTED CALIFORNIA ROADSIDE PROPS & ROLLING REDWOOD LOGS ----

func _draw_scenery_prop(sc: Dictionary) -> void:
	var pos: Dictionary = _project(float(sc["lane_x"]), float(sc["depth"]))
	var s: float = float(pos["scale"])
	if s < 0.11:
		return
	var flash: bool = float(sc["hit_flash"]) > 0.0
	draw_set_transform(Vector2(float(pos["x"]), float(pos["ground_y"])), 0.0, Vector2(s, s))
	var stype: String = str(sc["type"])

	var tex_key: String = "prop_billboard"
	var target_h: float = 188.0
	var shadow_rx: float = 76.0
	var shadow_ry: float = 13.0
	var sink_y: float = 8.0

	match stype:
		"redwood_giant":
			tex_key = "hwy_redwood_trunk"
			target_h = 385.0
			shadow_rx = 128.0
			shadow_ry = 22.0
			sink_y = 14.0
		"lifeguard_tower":
			tex_key = "hwy_lifeguard_surf"
			target_h = 208.0
			shadow_rx = 88.0
			shadow_ry = 15.0
			sink_y = 10.0
		"surf_rack":
			tex_key = "hwy_lifeguard_surf"
			target_h = 172.0
			shadow_rx = 74.0
			shadow_ry = 13.0
			sink_y = 9.0
		"fruit_stand":
			tex_key = "hwy_fruit_stand"
			target_h = 186.0
			shadow_rx = 84.0
			shadow_ry = 15.0
			sink_y = 9.0
		"sasquatch_cutout", "drivethru_sign":
			tex_key = "hwy_sasquatch_sign"
			target_h = 198.0
			shadow_rx = 72.0
			shadow_ry = 14.0
			sink_y = 8.0
		_:
			tex_key = "prop_billboard"
			target_h = 188.0
			shadow_rx = 78.0
			shadow_ry = 13.0
			sink_y = 8.0

	var tex: Texture2D = _tex.get(tex_key, null)
	if tex != null:
		_draw_ellipse_filled(Vector2(0.0, 3.0), shadow_rx, shadow_ry, Color(0.08, 0.06, 0.04, 0.32))
		var tw: float = target_h * (float(tex.get_width()) / maxf(1.0, float(tex.get_height())))
		var mod: Color = Color(2.2, 2.2, 2.0, 1.0) if flash else Color.WHITE
		draw_texture_rect(tex, Rect2(-tw * 0.5, -target_h + sink_y, tw, target_h), false, mod)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_rolling_log(rl: Dictionary) -> void:
	var sx: float = float(rl["sx"])
	var sy: float = float(rl["sy"])
	var pos: Dictionary = _project(float(rl["lane_x"]), float(rl["depth"]))
	var s: float = float(pos["scale"])
	var flash: bool = float(rl["hit_flash"]) > 0.0
	draw_set_transform(Vector2(sx, float(pos["ground_y"])), 0.0, Vector2(s, s))
	_draw_ellipse_filled(Vector2(0.0, 4.0), 82.0, 15.0, Color(0.08, 0.06, 0.04, 0.44))

	var tex: Texture2D = _tex.get("hwy_rolling_log", null)
	draw_set_transform(Vector2(sx, sy), sin(float(rl["rot"])) * 0.08, Vector2(s, s))
	if tex != null:
		var lw: float = 176.0
		var lh: float = lw * (float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
		var mod: Color = Color(2.3, 2.2, 2.0, 1.0) if flash else Color.WHITE
		draw_texture_rect(tex, Rect2(-lw * 0.5, -lh * 0.54, lw, lh), false, mod)
		_draw_comic_text("SHOOT LOG!", Vector2(0.0, -lh * 0.54 - 12.0), 18, Color("#ffd23f"), 4)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- ENEMY & GOLIATH MK-IV FINAL BOSS RENDERING ----

func _draw_enemy(e: Dictionary) -> void:
	var etype: String = str(e["type"])
	var is_air: bool = (etype == "chopper")
	var pos: Dictionary = _project(float(e["lane_x"]), float(e["depth"]), float(e["altitude"]) if is_air else 0.0)
	var s: float = float(pos["scale"])
	var bounce: float = sin(elapsed * 7.2 + float(e["seed"])) * 7.0 if is_air else (sin(elapsed * 26.0 + float(e["seed"])) * 2.8 + float(e["recoil_bounce"]))
	var tilt: float = (sin(elapsed * 2.8 + float(e["seed"])) * 0.07 + float(e["body_roll"])) if is_air else float(e["body_roll"])
	var spec: Dictionary = ENEMY_SPRITES.get(etype, ENEMY_SPRITES["sedan"])
	var base_pt: Vector2 = Vector2(float(pos["x"]), float(pos["y"]) + bounce)
	var flash: bool = float(e["hit_flash"]) > 0.0

	draw_set_transform(base_pt, 0.0, Vector2(s, s))
	if not is_air and float(spec["shadow_w"]) > 0.0:
		_draw_ellipse_filled(Vector2(0, 4), float(spec["shadow_w"]), 18.0, Color(0.09, 0.07, 0.05, 0.40))

	draw_set_transform(base_pt, tilt, Vector2(s, s))
	var draw_h: float = float(spec["h"])

	var tex_key: String = str(spec["key"])
	var is_coastal_route: bool = route_theme in ["malibu_coast", "big_sur_bixby", "santa_cruz"]
	if etype == "pelican_perch" or (etype == "taco_turret" and is_coastal_route):
		tex_key = "hwy_pelican_turret"
	elif etype in ["taco_turret", "logging_tower"]:
		tex_key = "enemy_taco"

	var tex: Texture2D = _tex.get(tex_key, null)
	if tex != null:
		var draw_w: float = draw_h * (float(tex.get_width()) / maxf(1.0, float(tex.get_height())))
		var draw_y: float = -draw_h * 0.5 if is_air else (-draw_h + 10.0)
		var mod: Color = Color(2.4, 2.4, 2.2, 1.0) if flash else Color.WHITE
		if tex_key == "hwy_pelican_turret" and float(e["lane_x"]) > 0.0:
			draw_texture_rect(tex, Rect2(draw_w * 0.5, draw_y, -draw_w, draw_h), false, mod)
		else:
			draw_texture_rect(tex, Rect2(-draw_w * 0.5, draw_y, draw_w, draw_h), false, mod)

		if etype == "police":
			var blink: bool = (int(elapsed * 12.0) % 2 == 0)
			var lcol: Color = Color(1.0, 0.18, 0.18, 0.65) if blink else Color(0.18, 0.55, 1.0, 0.65)
			draw_circle(Vector2(-18.0 if blink else 18.0, -draw_h * 0.78), 22.0, lcol)

	if float(e["shoot_flash"]) > 0.0:
		_draw_starburst(Vector2(0, 36.0 if is_air else -draw_h * float(spec["turret_frac"])), 36.0, 14.0, 7, Color("#5cf2ff"), 3.0)

	draw_set_transform(base_pt, 0.0, Vector2(s, s))
	if float(e.get("jam_timer", 0.0)) > 0.0:
		_draw_comic_text("SAP-JAMMED!", Vector2(0, -draw_h - 32.0), 22, Color("#c9e265"), 4)

	if float(e["aim_lock"]) > 0.0 and float(e["big_charge"]) <= 0.0:
		var ratio: float = clampf(float(e["aim_lock"]) / maxf(0.01, float(e["aim_lock_max"])), 0.0, 1.0)
		var ring_r: float = 24.0 + ratio * 54.0
		var urgent: bool = ratio < 0.35
		var tc: Vector2 = Vector2(0, 28.0 if is_air else -draw_h * float(spec["turret_frac"]))
		draw_arc(tc, ring_r, 0.0, TAU, 28, INK, 7.0, true)
		draw_arc(tc, ring_r, 0.0, TAU, 28, Color("#ff3b3b") if urgent else Color("#ffd23f"), 4.0, true)
		if urgent:
			_draw_comic_text("!", tc, 32, Color("#ff3b3b"), 5)

	if float(e["big_charge"]) > 0.0:
		var pulse: float = 1.0 + sin(elapsed * 28.0) * 0.18
		var pct: float = clampf(1.0 - float(e["big_charge"]) / maxf(0.01, float(e["big_charge_max"])), 0.0, 1.0)
		var bc: Vector2 = Vector2(0, 10.0 if is_air else -float(e["hit_oy"]))
		draw_circle(bc, 56.0 * pct * pulse, Color(1.0, 0.24, 0.16, 0.18 + pct * 0.34))
		draw_arc(bc, 60.0 * pulse, 0.0, TAU, 32, Color("#ff2a2a"), 7.0, true)
		_draw_comic_text("DUCK!!", bc + Vector2(0, -78.0), 40, Color("#ff3b3b"), 6)

	var hp: float = float(e["hp"])
	var max_hp: float = float(e["max_hp"])
	if (hp < max_hp or bool(e["is_armored"])) and hp > 0.0:
		var bw: float = 102.0
		var by: float = -96.0 if is_air else -(draw_h + 14.0)
		draw_rect(Rect2(-bw * 0.5 - 3.0, by - 3.0, bw + 6.0, 16.0), INK)
		draw_rect(Rect2(-bw * 0.5, by, bw, 10.0), Color("#3c3028"))
		var hp_pct: float = clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
		draw_rect(Rect2(-bw * 0.5, by, bw * hp_pct, 10.0), Color("#69c956") if hp_pct > 0.4 else Color("#ff4d4d"))
		if bool(e["is_armored"]):
			var armor_icon: Texture2D = PropSpriteLoader.get_ui_icon("part_tape_wrap")
			if armor_icon != null:
				draw_texture_rect(armor_icon, Rect2(-bw * 0.5 - 27.0, by - 6.0, 22.0, 22.0), false)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_boss_subrect(tex: Texture2D, dst: Rect2, u0: float, v0: float, u1: float, v1: float, mod: Color) -> void:
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	var src: Rect2 = Rect2(tw * u0, th * v0, tw * (u1 - u0), th * (v1 - v0))
	var sub_dst: Rect2 = Rect2(
		dst.position.x + dst.size.x * u0,
		dst.position.y + dst.size.y * v0,
		dst.size.x * (u1 - u0),
		dst.size.y * (v1 - v0)
	)
	draw_texture_rect_region(tex, sub_dst, src, mod)

func _draw_goliath_boss() -> void:
	if boss.is_empty():
		return
	var s: float = float(boss.get("scale", 0.65))
	var gp: Vector2 = boss.get("ground_pt", Vector2(CENTER_X, 470.0))
	var cab_flash: bool = float(boss.get("hit_flash", 0.0)) > 0.0
	var l_alive: bool = bool(boss.get("left_arm_alive", true))
	var r_alive: bool = bool(boss.get("right_arm_alive", true))
	var l_flash: bool = float(boss.get("left_arm_flash", 0.0)) > 0.0
	var r_flash: bool = float(boss.get("right_arm_flash", 0.0)) > 0.0
	var c_flash: bool = float(boss.get("core_flash", 0.0)) > 0.0
	var cur_phase: int = int(boss.get("phase", 1))
	var c_ext: float = float(boss.get("crane_ext", 0.0))
	var body_tilt: float = clampf((float(boss.get("target_lane_x", 0.0)) - float(boss.get("lane_x", 0.0))) * 0.14 - road_curve * 0.03, -0.09, 0.09)

	draw_set_transform(gp, 0.0, Vector2(s, s))
	_draw_ellipse_filled(Vector2(0, 8), 195.0, 28.0, Color(0.08, 0.06, 0.04, 0.52))

	# Main Illustrated GOLIATH MK-IV Boss Sprite (enemy_goliath_boss.png) + Painted Extendable Sky-Crane (hwy_boss_crane.png)!
	draw_set_transform(gp, body_tilt, Vector2(s, s))
	var bh: float = 430.0
	var bw: float = bh * (732.0 / 648.0)
	var dst: Rect2 = Rect2(-bw * 0.5, -bh + 12.0, bw, bh)
	var cab_mod: Color = Color(2.3, 2.2, 2.0, 1.0) if cab_flash else (Color(1.0, 0.88, 0.82, 1.0) if cur_phase == 3 else Color.WHITE)
	var l_mod: Color = Color(2.5, 2.4, 2.0, 1.0) if l_flash else cab_mod
	var r_mod: Color = Color(2.5, 2.4, 2.0, 1.0) if r_flash else cab_mod

	var boss_tex: Texture2D = _tex.get("enemy_goliath_boss", null)
	if boss_tex != null:
		# Top band: Smokestacks, billowing smoke & rear log-bunk
		_draw_boss_subrect(boss_tex, dst, 0.0, 0.0, 1.0, 0.332, cab_mod)

		# Phase 2 & 3 Painted Hydraulic Grapple-Crane rising smoothly from behind Goliath's front cab roof!
		if c_ext > 0.02:
			var crane_tex: Texture2D = _tex.get("hwy_boss_crane", null)
			if crane_tex != null:
				draw_set_transform(gp, 0.0, Vector2(s, s))
				var crane_h: float = 205.0
				var crane_w: float = crane_h * (float(crane_tex.get_width()) / maxf(1.0, float(crane_tex.get_height())))
				var sway_x: float = (sin(elapsed * 4.2) * 18.0 * c_ext) if cur_phase >= 2 else 0.0
				var crane_x: float = -82.0 + sway_x
				var crane_y: float = lerpf(-255.0, -472.0, c_ext)
				var crane_mod: Color = Color(2.2, 2.4, 2.5, 1.0) if c_flash else Color.WHITE
				draw_texture_rect(crane_tex, Rect2(crane_x, crane_y, crane_w, crane_h), false, crane_mod)
				draw_set_transform(gp, body_tilt, Vector2(s, s))

		# Middle band: Front Armored Cab + Optional Left/Right Hydraulic Arms
		_draw_boss_subrect(boss_tex, dst, 0.268, 0.332, 0.732, 0.672, cab_mod)
		if l_alive:
			_draw_boss_subrect(boss_tex, dst, 0.0, 0.332, 0.268, 0.672, l_mod)
		if r_alive:
			_draw_boss_subrect(boss_tex, dst, 0.732, 0.332, 1.0, 0.672, r_mod)
		# Bottom band: Monster Tires & Spiked Cowcatcher + Optional Left/Right Lower Buzzsaws
		_draw_boss_subrect(boss_tex, dst, 0.173, 0.672, 0.827, 1.0, cab_mod)
		if l_alive:
			_draw_boss_subrect(boss_tex, dst, 0.0, 0.672, 0.173, 1.0, l_mod)
		if r_alive:
			_draw_boss_subrect(boss_tex, dst, 0.827, 0.672, 1.0, 1.0, r_mod)
	else:
		var semi_tex: Texture2D = _tex.get("enemy_semi", null)
		if semi_tex != null:
			draw_texture_rect(semi_tex, Rect2(-140.0, -268.0, 280.0, 278.0), false, cab_mod)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Spinning Saw Motion Rings & Subsystem HP Bars on Intact Buzzsaw Arms!
	if l_alive:
		_draw_goliath_saw_fx(boss["left_arm_pos"], s, l_flash, float(boss["left_arm_hp"]) / maxf(1.0, float(boss["left_arm_max"])))
	if r_alive:
		_draw_goliath_saw_fx(boss["right_arm_pos"], s, r_flash, float(boss["right_arm_hp"]) / maxf(1.0, float(boss["right_arm_max"])))

	# Reactor Core Callout (aligned directly onto painted cyan reactor globe of hwy_boss_crane!) + Sweeping Red Grapple-Beam!
	if cur_phase >= 2 and c_ext > 0.02:
		var core_pt: Vector2 = boss["core_pos"]
		var cr: float = float(boss["core_r"])
		var pulse_c: float = 1.0 + sin(elapsed * 14.0) * 0.10
		draw_set_transform(core_pt, 0.0, Vector2.ONE)
		draw_arc(Vector2.ZERO, cr * pulse_c, 0.0, TAU, 24, Color(0.36, 0.95, 1.0, 0.72), 3.0, true)
		_draw_comic_text("2.5x CRIT!", Vector2(0, -cr - 14.0), 18, Color("#5cf2ff"), 4)

		if float(boss["big_charge"]) > 0.0:
			var b_pct: float = clampf(1.0 - float(boss["big_charge"]) / maxf(0.01, float(boss["big_charge_max"])), 0.0, 1.0)
			var beam_sway: float = sin(elapsed * 9.0) * 210.0 * (1.0 - b_pct * 0.65)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_colored_polygon(PackedVector2Array([
				core_pt + Vector2(-12, 0), core_pt + Vector2(12, 0),
				Vector2(CENTER_X + beam_sway + 150.0, 585.0), Vector2(CENTER_X + beam_sway - 150.0, 585.0)
			]), Color(1.0, 0.15, 0.15, 0.16 + b_pct * 0.34))
			draw_line(core_pt, Vector2(CENTER_X + beam_sway, 575.0), Color("#ff2a2a"), 5.0 + b_pct * 7.0)
			_draw_comic_text("GRAPPLE BEAM — [SPACE] DUCK OR BLAST CORE!!", core_pt + Vector2(0, -cr - 38.0), 25, Color("#ff3b3b"), 5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_goliath_saw_fx(hand: Vector2, s: float, flash: bool, hp_pct: float) -> void:
	var blade_r: float = 48.0 * s
	# High-speed spinning motion arcs & sparks overlaid on the illustrated saw blade!
	draw_set_transform(hand, elapsed * 24.0, Vector2.ONE)
	var spin_col: Color = Color.WHITE if flash else Color(1.0, 0.95, 0.75, 0.65)
	draw_arc(Vector2.ZERO, blade_r * 0.86, 0.2, 1.4, 10, spin_col, 3.2 * s)
	draw_arc(Vector2.ZERO, blade_r * 0.86, PI + 0.2, PI + 1.4, 10, spin_col, 3.2 * s)

	draw_set_transform(hand, 0.0, Vector2.ONE)
	var bw: float = 72.0 * s
	var by: float = -blade_r - 18.0 * s
	draw_rect(Rect2(-bw * 0.5 - 2.0, by - 2.0, bw + 4.0, 12.0), INK)
	draw_rect(Rect2(-bw * 0.5, by, bw, 8.0), Color("#383028"))
	draw_rect(Rect2(-bw * 0.5, by, bw * clampf(hp_pct, 0.0, 1.0), 8.0), Color("#52e068") if hp_pct > 0.4 else Color("#ff4d4d"))
	_draw_comic_text("SAW CRIT", Vector2(0, by - 10.0 * s), maxi(10, roundi(14.0 * s)), Color("#ffd23f"), 3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- PROJECTILES, THROWABLES & STINK CLOUDS ----

func _draw_stink_clouds() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for sc_var in stink_clouds:
		var sc: Dictionary = sc_var
		var cp: Vector2 = sc["pos"]
		var cr: float = float(sc["radius"])
		var a: float = clampf(float(sc["timer"]) / 1.2, 0.0, 1.0)
		_draw_ellipse_filled(cp, cr, cr * 0.56, Color(0.72, 0.89, 0.25, 0.22 * a))
		for bi in range(6):
			var ang: float = elapsed * 1.8 + float(bi) * TAU / 6.0
			var bp: Vector2 = cp + Vector2(cos(ang) * cr * 0.58, sin(ang) * cr * 0.30)
			draw_circle(bp, 24.0 + sin(elapsed * 4.0 + float(bi)) * 6.0, Color(0.79, 0.92, 0.35, 0.34 * a))
		_draw_dashed_ellipse(cp, cr, cr * 0.56, 16, elapsed * 1.5, Color(0.79, 0.92, 0.35, 0.75 * a), 3.5)

func _draw_projectile(pr: Dictionary) -> void:
	var t: float = float(pr["progress"])
	var ease_t: float = pow(t, 1.32)
	var x: float = lerpf(float(pr["start_x"]), float(pr["target_x"]), ease_t)
	var y: float = lerpf(float(pr["start_y"]), float(pr["target_y"]), ease_t) - sin(t * PI) * float(pr["arc_h"])
	var sc: float = 0.28 + ease_t * 1.42
	pr["sx"] = x
	pr["sy"] = y
	pr["sr"] = 36.0 * sc

	var kind: String = str(pr["kind"])
	draw_set_transform(Vector2(x, y), 0.0, Vector2.ONE)
	for k in range(1, 4):
		draw_circle(Vector2(20.0 * float(k) * sc, -10.0 * float(k) * sc), (13.0 - 2.0 * float(k)) * sc, Color(1.0, 0.98, 0.92, 0.65 - 0.16 * float(k)))

	if kind == "saw_disc":
		draw_set_transform(Vector2(x, y), elapsed * 24.0, Vector2(sc, sc))
		_draw_starburst(Vector2.ZERO, 28.0, 20.0, 12, Color("#e2e8f0"), 3.0)
		draw_circle(Vector2.ZERO, 9.0, Color("#e63946"))
		draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 12, INK, 2.5)
	elif kind == "water_orb":
		draw_set_transform(Vector2(x, y), 0.0, Vector2(sc, sc))
		draw_circle(Vector2.ZERO, 22.0, Color("#4cc9f0"))
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 22, INK, 3.5, true)
		draw_circle(Vector2(-7, -7), 6.0, Color(1, 1, 1, 0.7))
	elif kind == "cheese":
		draw_set_transform(Vector2(x, y), 0.0, Vector2(sc, sc))
		draw_circle(Vector2.ZERO, 22.0, Color("#ffb703"))
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, INK, 3.5, true)
		draw_circle(Vector2(-6, -5), 4.5, Color("#e08e00"))
		draw_circle(Vector2(7, 5), 5.5, Color("#e08e00"))
	elif kind == "siren":
		draw_set_transform(Vector2(x, y), 0.0, Vector2(sc, sc))
		var col: Color = Color("#ff3b3b") if (int(elapsed * 20.0) % 2 == 0) else Color("#3a86ff")
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, INK, 10.0, true)
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, col, 5.0, true)
		draw_circle(Vector2.ZERO, 10.0, Color("#fff3b0"))
		draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 18, INK, 3.0, true)
	else:
		draw_set_transform(Vector2(x, y), 0.0, Vector2(sc, sc))
		var rtex: Texture2D = _tex.get("prop_rocket", null)
		if rtex != null:
			var rw: float = 82.0
			var rh: float = rw * (float(rtex.get_height()) / maxf(1.0, float(rtex.get_width())))
			draw_texture_rect(rtex, Rect2(-rw * 0.5, -rh * 0.5, rw, rh), false)

	var pulse: float = 1.0 + sin(elapsed * (18.0 + t * 14.0)) * 0.12
	draw_set_transform(Vector2(x, y), 0.0, Vector2(sc * pulse, sc * pulse))
	var rcol: Color = Color("#ff2a2a") if t > 0.65 else Color("#ff595e")
	draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 24, INK, 6.5, true)
	draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 24, rcol, 3.5, true)
	draw_line(Vector2(-42, 0), Vector2(-26, 0), rcol, 3.5, true)
	draw_line(Vector2(26, 0), Vector2(42, 0), rcol, 3.5, true)
	draw_line(Vector2(0, -42), Vector2(0, -26), rcol, 3.5, true)
	draw_line(Vector2(0, 26), Vector2(0, 42), rcol, 3.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_throwable_icon(kind: String, pos: Vector2, rot: float, sc: float, mod_col: Color = Color.WHITE) -> void:
	var tex_key: String = "throw_" + kind
	if not _tex.has(tex_key):
		tex_key = "throw_fizz_bomb"
	var tex: Texture2D = _tex.get(tex_key, null)
	if tex == null:
		return
	draw_set_transform(pos, rot, Vector2(sc, sc))
	var tw: float = maxf(1.0, float(tex.get_width()))
	var th: float = maxf(1.0, float(tex.get_height()))
	var base_sz: float = 64.0
	var fit: float = minf(base_sz / tw, base_sz / th)
	var dw: float = tw * fit
	var dh: float = th * fit
	draw_texture_rect(tex, Rect2(-dw * 0.5, -dh * 0.5, dw, dh), false, mod_col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_player_grenades() -> void:
	for g_var in player_grenades:
		var g: Dictionary = g_var
		var kind: String = str(g.get("kind", "fizz_bomb"))
		var tint: Color = g.get("tint", Color("#52e068"))
		var t: float = clampf(float(g["progress"]), 0.0, 1.0)
		var s_pt: Vector2 = g["start"]
		var t_pt: Vector2 = g["target"]
		var gp: Vector2 = g["pos"]
		var arc_h: float = float(g["arc_h"])
		var g_sc: float = float(g["scale"])
		var ring_r: float = maxf(24.0, (115.0 if kind == "water_cluster" else 145.0) * (0.35 + t * 0.65))
		var pulse: float = 1.0 + sin(elapsed * 20.0) * 0.08

		_draw_ellipse_filled(t_pt, ring_r, ring_r * 0.56, Color(tint.r, tint.g, tint.b, 0.14 + t * 0.16))
		_draw_dashed_ellipse(t_pt, ring_r * pulse, ring_r * 0.56 * pulse, 18, -elapsed * 3.5, INK, 5.5)
		_draw_dashed_ellipse(t_pt, ring_r * pulse, ring_r * 0.56 * pulse, 18, -elapsed * 3.5, Color("#ffd23f") if t > 0.72 else tint, 3.0)

		for k in range(1, 5):
			var pt_t: float = maxf(0.0, t - float(k) * 0.055)
			var sp: Vector2 = s_pt.lerp(t_pt, pt_t) - Vector2(0.0, sin(pt_t * PI) * arc_h)
			var col: Color = tint
			col.a = maxf(0.15, 0.75 - float(k) * 0.15)
			draw_circle(sp, maxf(4.0, (13.0 - float(k) * 2.0) * g_sc), col)

		_draw_throwable_icon(kind, gp, float(g["rot"]), g_sc, Color.WHITE)

func _draw_tracers() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for tr_var in tracers:
		var tr: Dictionary = tr_var
		var a: float = clampf(float(tr["life"]) / maxf(0.01, float(tr["max_life"])), 0.0, 1.0)
		var p1: Vector2 = tr["p1"]
		var p2: Vector2 = tr["p2"]
		var w: float = float(tr["width"])
		var c_ink: Color = Color(INK.r, INK.g, INK.b, a)
		var c_main: Color = tr["color"]
		c_main.a = a
		draw_line(p1, p2, c_ink, w + 6.0, true)
		draw_line(p1, p2, c_main, w, true)
		draw_line(p1, p2, Color(1, 1, 1, a), maxf(2.0, w * 0.42), true)

# ---- STATION WAGON CABIN, CENTRIFUGAL PINE TREE & MODULAR 2x4 WEAPON OVERLAY ----

func _draw_station_wagon_interior() -> void:
	var duck_shift_y: float = duck_amount * 465.0
	var road_vib: float = sin(elapsed * 44.0) * 1.15
	var cabin_bump_y: float = bump_y + road_vib
	var cabin_lean: float = -road_curve * 0.022
	var pivot: Vector2 = Vector2(W * 0.5, 360.0 + cabin_bump_y - duck_shift_y)

	var xf: Transform2D = Transform2D(cabin_lean, pivot) * Transform2D(0.0, -Vector2(W * 0.5, 360.0))
	draw_set_transform_matrix(xf)
	if dodge_flash > 0.0:
		draw_rect(Rect2(165, 165, 950, 405), Color(1.0, 0.82, 0.25, dodge_flash * 0.55))

	var cockpit_tex: Texture2D = _tex.get("cockpit", null)
	if cockpit_tex != null:
		draw_texture_rect(cockpit_tex, Rect2(-138.0, -118.0, 1556.0, 888.0), false)

	# Centrifugal Pendulum Swinging Pine-Tree Air Freshener!
	var tree_tex: Texture2D = _tex.get("prop_tree", null)
	if tree_tex != null:
		var t_xf: Transform2D = xf * Transform2D(tree_angle, Vector2(640.0, 108.0))
		draw_set_transform_matrix(t_xf)
		var th: float = 114.0
		var tw: float = th * (float(tree_tex.get_width()) / maxf(1.0, float(tree_tex.get_height())))
		draw_texture_rect(tree_tex, Rect2(-tw * 0.5, 0.0, tw, th), false)

	# 90s Plaid Backseat Cover when Ducking
	draw_set_transform_matrix(xf)
	var back_y: float = 716.0
	draw_rect(Rect2(-60.0, back_y, W + 120.0, 500.0), Color("#6b4528"))
	var plaid: Color = Color(0.09, 0.07, 0.05, 0.32)
	var cx: float = -40.0
	while cx < W + 40.0:
		draw_line(Vector2(cx, back_y), Vector2(cx, back_y + 500.0), plaid, 4.0)
		cx += 52.0
	var cy: float = back_y
	while cy < back_y + 500.0:
		draw_line(Vector2(-40.0, cy), Vector2(W + 40.0, cy), plaid, 4.0)
		cy += 52.0

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if duck_amount > 0.55:
		var pulse: float = 1.0 + sin(elapsed * 14.0) * 0.05
		draw_set_transform(Vector2(W * 0.5, 435.0), 0.0, Vector2(pulse, pulse))
		_draw_comic_text("DUCKING — SAFE + INSTANT RELOAD!", Vector2(0, -28), 38, Color("#69c956"), 7)
		var grace_txt: String = "GRACE WINDOW ACTIVE!" if duck_hold_time <= 0.45 else "HYPE COOLING DOWN... (RELEASE [SPACE / S / SHIFT])"
		_draw_comic_text(grace_txt, Vector2(0, 26), 28, Color("#ffd23f"), 6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_finger_charge_orb(pos: Vector2, pct: float, ready: bool) -> void:
	var base_r: float = 14.0 + pct * 30.0 + (sin(elapsed * 28.0) * 5.0 if ready else 0.0)
	var outer_col: Color = Color("#ffd23f") if ready else (Color("#ffe066") if pct > 0.65 else Color("#5cf2ff"))
	draw_circle(pos, base_r * 1.55, Color(outer_col.r, outer_col.g, outer_col.b, 0.30))
	draw_circle(pos, base_r * 1.10, Color(outer_col.r, outer_col.g, outer_col.b, 0.55))
	_draw_starburst(pos, base_r * 1.15, base_r * 0.56, 8, outer_col, 2.8)
	draw_circle(pos, base_r * 0.44, Color.WHITE)
	draw_arc(pos, base_r * 0.44, 0, TAU, 16, INK, 2.2)

	var spark_n: int = 6 if ready else 4
	for i in range(spark_n):
		var a: float = elapsed * (11.0 if ready else 7.0) + float(i) * TAU / float(spark_n)
		var dist: float = base_r * (1.2 + sin(elapsed * 12.0 + float(i)) * 0.25)
		var sp: Vector2 = pos + Vector2(cos(a), sin(a)) * dist
		draw_circle(sp, 5.5 if ready else 4.0, Color("#ffd23f") if (i % 2 == 0) else Color("#5cf2ff"))
		draw_arc(sp, 5.5 if ready else 4.0, 0, TAU, 10, INK, 2.0)

func _draw_foreground_weapon() -> void:
	if duck_amount > 0.72:
		return
	var wep: Dictionary = _get_active_weapon()
	var is_finger: bool = bool(wep["is_finger"])
	var sprite_key: String = str(wep["sprite_key"])
	var cfg: Dictionary = WEAPON_DRAW.get(sprite_key, WEAPON_DRAW["wep_finger1"])
	var tex: Texture2D = _tex.get(sprite_key, null)

	var aim_ox: float = (mouse_pos.x - CENTER_X) * 0.22
	var aim_oy: float = (mouse_pos.y - 380.0) * 0.14
	var aim_ang: float = atan2(mouse_pos.y - 620.0, mouse_pos.x - 960.0) + PI * 0.88
	var clamped_ang: float = clampf(aim_ang, -0.48, 0.42)
	var stun_drop: float = (120.0 + sin(elapsed * 32.0) * 14.0) if stun_timer > 0.0 else 0.0
	var reload_drop: float = (78.0 + sin(elapsed * 24.0) * 10.0) if reload_timer > 0.0 else 0.0
	var duck_drop: float = duck_amount * 280.0
	var road_bob: float = sin(elapsed * 16.0) * 4.0 + bump_y * 1.35

	var tremble: float = (2.0 + finger_charge_pct * 5.5) if finger_charging else 0.0
	var tx: float = randf_range(-tremble, tremble)
	var ty: float = randf_range(-tremble, tremble)

	var base_x: float = float(cfg["ax"]) + aim_ox + recoil * 30.0 + tx
	var base_y: float = float(cfg["ay"]) + aim_oy + recoil * 28.0 + stun_drop + reload_drop + duck_drop + road_bob + ty
	var rot: float = clamped_ang * 0.6 + (0.25 if reload_timer > 0.0 else 0.0)
	var muz_local: Vector2 = Vector2(float(cfg["mx"]), float(cfg["my"]))

	# Mirrored left hand for Dual Finger Guns Lv 3
	if is_finger and GameState.finger_level >= 3 and tex != null:
		var lx: float = 315.0 + aim_ox * 0.8 - recoil * 26.0 - tx
		var ly: float = 656.0 + aim_oy + recoil * 22.0 + stun_drop + reload_drop + duck_drop - road_bob + ty
		draw_set_transform(Vector2(lx, ly), -clamped_ang * 0.6, Vector2(-1.0, 1.0))
		var ldw: float = float(cfg["w"]) * 0.92
		var ldh: float = ldw * (float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
		if muzzle_flash > 0.0:
			_draw_starburst(muz_local, 62.0, 24.0, 9, Color("#ffe047"), 4.0)
		draw_texture_rect(tex, Rect2(-ldw * 0.56, -ldh * 0.55, ldw, ldh), false)
		if finger_charging:
			_draw_finger_charge_orb(muz_local, finger_charge_pct, finger_charge_ready)

	draw_set_transform(Vector2(base_x, base_y), rot, Vector2.ONE)
	if muzzle_flash > 0.0:
		_draw_starburst(muz_local, 74.0, 30.0, 9, Color(wep["beam_color"]), 4.0)
		_draw_starburst(muz_local, 40.0, 16.0, 7, Color.WHITE, 2.5)
	if tex != null:
		var dw: float = float(cfg["w"])
		var dh: float = dw * (float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
		draw_texture_rect(tex, Rect2(-dw * 0.56, -dh * 0.55, dw, dh), false)

	if is_finger and finger_charging:
		_draw_finger_charge_orb(muz_local, finger_charge_pct, finger_charge_ready)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_particles_and_popups() -> void:
	for pt_var in particles:
		var pt: Dictionary = pt_var
		var a: float = clampf(float(pt["life"]) / maxf(0.01, float(pt["max_life"])), 0.0, 1.0)
		var col: Color = pt["color"]
		col.a *= a
		draw_set_transform(Vector2(pt["pos"]), float(pt["rot"]), Vector2.ONE)
		var sz: float = float(pt["size"])
		match str(pt["shape"]):
			"tape":
				draw_rect(Rect2(-14, -6, 28, 12), col)
				draw_rect(Rect2(-14, -6, 28, 12), Color(INK.r, INK.g, INK.b, a), false, 2.5)
			"dust":
				draw_circle(Vector2.ZERO, sz, col)
			"burst":
				_draw_starburst(Vector2.ZERO, sz, sz * 0.45, 7, col, 2.5)
			_:
				draw_circle(Vector2.ZERO, sz, col)
				draw_arc(Vector2.ZERO, sz, 0, TAU, 14, Color(INK.r, INK.g, INK.b, a), 2.2)

	for pop_var in popups:
		var pop: Dictionary = pop_var
		var ratio: float = float(pop["life"]) / maxf(0.01, float(pop["max_life"]))
		var t: float = 1.0 - ratio
		var sc: float = (0.4 + (t / 0.18) * 0.85) if t < 0.18 else (1.15 - t * 0.2)
		var a: float = minf(1.0, ratio * 2.2)
		draw_set_transform(Vector2(pop["pos"]), float(pop["rot"]), Vector2(sc, sc))
		if bool(pop["burst"]):
			var bg: Color = pop["bg"]
			bg.a = a
			_draw_starburst(Vector2.ZERO, float(pop["size"]) * 1.35, float(pop["size"]) * 0.72, 9, bg, 3.0)
		var fg: Color = pop["color"]
		fg.a = a
		_draw_comic_text(str(pop["text"]), Vector2.ZERO, int(pop["size"]), fg, 5)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---- COCKPIT HUD (ODOMETER, 2-CURRENCY PILLS + RELICS, 3 WEAPON SLOTS + THROWABLE & BOSS BAR) ----

func _draw_hud() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var is_hyper: bool = hype >= 85.0
	var is_hyped: bool = hype >= 50.0
	var active_cw: Dictionary = _get_slot_weapon_dict(active_slot)
	var show_tape: bool = (active_slot in [2, 3]) and not active_cw.is_empty()

	# 1. TOP-LEFT UNIFIED SURVIVAL & HYPE PANEL
	_draw_rounded_rect(Rect2(84, 10, 366, 80), 12.0, Color("#383028"), 4.5)

	var max_h: int = maxi(5, GameState.max_hearts)
	var h_step: float = 33.5 if max_h >= 6 else 40.0
	for i in range(max_h):
		_draw_heart(Vector2(124.0 + float(i) * h_step, 30.0), 13.5 if max_h >= 6 else 14.5, i < GameState.hearts)

	if show_tape:
		var max_d: int = maxi(1, int(active_cw.get("max_durability", active_cw.get("durability", 4))))
		var cur_d: int = clampi(int(active_cw.get("durability", max_d)), 0, max_d)
		draw_rect(Rect2(320, 18, 3, 26), Color("#8b7e70"))
		var low_pulse: bool = (cur_d == 1 and int(elapsed * 10.0) % 2 == 0)
		_draw_rounded_rect(Rect2(326, 16, 116, 30), 7.0, Color("#6e2c2a") if low_pulse else Color("#25211d"), 2.8)
		_draw_comic_text("TP", Vector2(342, 31), 12, Color("#cfd8df"), 2)
		var pips_x: float = 356.0
		var pips_w: float = 80.0
		var gap: float = 2.5
		var pip_w: float = minf(15.0, (pips_w - float(max_d - 1) * gap) / float(max_d))
		var tot_w: float = float(max_d) * pip_w + float(max_d - 1) * gap
		var sx: float = pips_x + (pips_w - tot_w) * 0.5
		for i in range(max_d):
			var active_p: bool = i < cur_d
			var pcol: Color = (Color("#ff9f1c") if cur_d == 1 else Color("#cfd8df")) if active_p else Color("#443c35")
			_draw_rounded_rect(Rect2(sx + float(i) * (pip_w + gap), 22, pip_w, 18), 3.0, pcol, 1.8)

	# Notched 3-Stage Hype Bar + Streak Pill
	var hx0: float = 108.0; var hy0: float = 55.0; var hw: float = 258.0; var hh: float = 28.0
	_draw_rounded_rect(Rect2(hx0, hy0, hw, hh), 6.0, Color("#241e19"), 3.0)
	var hype_ratio: float = clampf(hype / 100.0, 0.0, 1.0)
	var hype_col: Color = (Color("#ffd23f") if int(elapsed * 14.0) % 2 == 0 else Color("#ff595e")) if is_hyper else (Color("#ff9f1c") if is_hyped else Color("#5cf2ff"))
	if hype_ratio > 0.005:
		draw_rect(Rect2(hx0 + 3.0, hy0 + 3.0, (hw - 6.0) * hype_ratio, hh - 6.0), hype_col)
		draw_rect(Rect2(hx0 + 3.0, hy0 + 3.0, (hw - 6.0) * hype_ratio, 7.0), Color(1, 1, 1, 0.24))
	draw_line(Vector2(hx0 + hw * 0.50, hy0), Vector2(hx0 + hw * 0.50, hy0 + hh), INK, 3.5)
	draw_line(Vector2(hx0 + hw * 0.85, hy0), Vector2(hx0 + hw * 0.85, hy0 + hh), INK, 3.5)
	_draw_rounded_rect(Rect2(hx0, hy0, hw, hh), 6.0, Color(0, 0, 0, 0), 3.0)
	_draw_comic_text("CHILL", Vector2(hx0 + hw * 0.25, hy0 + 15.0), 12, Color.WHITE if hype_ratio >= 0.15 else Color("#bfb3a3"), 3)
	_draw_comic_text("HYPED", Vector2(hx0 + hw * 0.675, hy0 + 15.0), 12, Color("#fff8cc") if is_hyped else Color("#bfb3a3"), 3)
	_draw_comic_text("HYPER!", Vector2(hx0 + hw * 0.925, hy0 + 15.0), 11, Color.WHITE if is_hyper else Color("#ffd23f"), 3)

	var pop_sc: float = (1.0 + minf(0.22, streak_pop * 0.5)) if streak > 0 else 1.0
	draw_set_transform(Vector2(407.0, 69.0), 0.0, Vector2(pop_sc, pop_sc))
	var pill_col: Color = Color("#4a4038") if streak <= 0 else (Color("#ff595e") if is_hyper else Color("#ffd23f"))
	_draw_rounded_rect(Rect2(-35, -14, 70, 28), 8.0, pill_col, 3.0)
	_draw_comic_text("x%d" % streak, Vector2.ZERO, 19, Color("#a89b8c") if streak <= 0 else (Color.WHITE if is_hyper else INK), 3 if (streak > 0 and is_hyper) else 0)

	# Kid Portrait Badge (Painted char_kid Portrait!)
	draw_set_transform(Vector2(54.0, 54.0), 0.0, Vector2.ONE)
	draw_circle(Vector2.ZERO, 39.0, Color("#ff595e") if is_hyper else Color("#ffd23f"))
	var kid_tex: Texture2D = PropSpriteLoader.get_side_sprite("char_kid")
	if kid_tex != null:
		var ktw: float = float(kid_tex.get_width())
		var kth: float = float(kid_tex.get_height())
		var k_src: Rect2 = Rect2(ktw * 0.14, 0.0, ktw * 0.70, kth * 0.50)
		draw_texture_rect_region(kid_tex, Rect2(-31.0, -34.0, 62.0, 64.0), k_src)
	draw_arc(Vector2.ZERO, 39.0, 0, TAU, 28, INK, 4.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 2. TOP-CENTER: CALIFORNIA HIGHWAY ODOMETER & LANDMARK PROGRESS BAR
	_draw_rounded_rect(Rect2(458, 10, 368, 66), 10.0, Color("#f6eed8"), 4.0)
	var is_ca1: bool = route_code.begins_with("CA")
	_draw_rounded_rect(Rect2(468, 16, 44, 24), 6.0, Color("#1b7a46") if is_ca1 else Color("#fffdf5"), 2.5)
	_draw_comic_text("CA-1" if is_ca1 else "101", Vector2(490, 28), 12, Color.WHITE if is_ca1 else INK, 2 if is_ca1 else 0)

	var odo_top: String = "%s • MILE %d/%d" % [route_code, current_mile, leg_miles_end]
	_draw_comic_text(odo_top, Vector2(666, 22), 12, Color("#6b4528"), 0)
	_draw_comic_text(current_landmark_text, Vector2(666, 37), 12, Color("#d9483b") if boss_active else INK, 0)

	var prog: float = _get_leg_progress()
	var tx: float = 474.0; var ty: float = 49.0; var tw: float = 336.0; var th: float = 14.0
	draw_rect(Rect2(tx, ty, tw, th), Color("#d9ccb2"))
	draw_rect(Rect2(tx, ty, tw * prog, th), Color("#2a9d5c") if is_ca1 else Color("#e63946"))
	draw_rect(Rect2(tx, ty, tw, th), INK, false, 2.8)
	for m in beat_markers:
		var mx: float = tx + tw * m
		draw_circle(Vector2(mx, ty + th * 0.5), 5.5, Color("#ffd23f") if prog >= m else Color("#fffdf5"))
		draw_arc(Vector2(mx, ty + th * 0.5), 5.5, 0, TAU, 12, INK, 2.2)
	draw_rect(Rect2(tx - 4.0 + (tw - 8.0) * prog, ty - 3.0, 14.0, 20.0), Color("#ffd23f"))
	draw_rect(Rect2(tx - 4.0 + (tw - 8.0) * prog, ty - 3.0, 14.0, 20.0), INK, false, 2.4)

	# 3. TOP-RIGHT: SIMPLIFIED 2-CURRENCY STRIP (🔧 SCRAP & 💵 CASH) + RELICS & RADIO
	_draw_rounded_rect(Rect2(836, 10, 430, 66), 10.0, Color("#2b231d"), 4.0)

	# Pill 1: 🔧 SCRAP
	var s_sc: float = 1.0 + scrap_pop * 0.14
	draw_set_transform(Vector2(905.0, 29.0), 0.0, Vector2(s_sc, s_sc))
	_draw_rounded_rect(Rect2(-59, -14, 118, 28), 7.0, Color("#ffd23f"), 2.8)
	var scrap_icon: Texture2D = PropSpriteLoader.get_ui_icon("shop_scrap_crate")
	if scrap_icon != null:
		draw_texture_rect(scrap_icon, Rect2(-54.0, -11.0, 22.0, 22.0), false)
	_draw_comic_text("SCRAP: %d" % GameState.scrap, Vector2(10, 0), 14, INK, 0)

	# Pill 2: 💵 CASH
	var c_sc: float = 1.0 + cash_pop * 0.14
	draw_set_transform(Vector2(1033.0, 29.0), 0.0, Vector2(c_sc, c_sc))
	_draw_rounded_rect(Rect2(-59, -14, 118, 28), 7.0, Color("#52e068"), 2.8)
	_draw_rounded_rect(Rect2(-51, -8, 18, 16), 3.0, Color("#1b4332"), 1.5)
	_draw_comic_text("$", Vector2(-42, 0), 12, Color("#ffd23f"), 0)
	_draw_comic_text("CASH: $%d" % GameState.cash, Vector2(10, 0), 14, INK, 0)

	# Car Radio & Dad's Coffee Active Chip
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var rad_info: Dictionary = GameState.CAR_RADIOS.get(GameState.car_radio_id, GameState.CAR_RADIOS["surf_spy"])
	var rad_col: Color = rad_info.get("color", Color("#4cc9f0"))
	var rad_short: String = "99.1 FM" if GameState.car_radio_id == "surf_spy" else ("K-RAD" if GameState.car_radio_id == "skate_punk" else "SYNTH")
	if GameState.dad_coffee_boost:
		rad_short += " +ESP"
	_draw_rounded_rect(Rect2(1158, 15, 98, 28), 7.0, rad_col, 2.5)
	_draw_comic_text(rad_short, Vector2(1207, 29), 12, INK, 0)

	# Active Relic Mini-Icons Strip along bottom of Top-Right Bar
	if GameState.owned_relics.is_empty():
		_draw_comic_text("RELICS: FIND AT TREEHOUSE & PIT STOPS!", Vector2(1051, 58), 11, Color("#bfb3a3"), 0)
	else:
		var rx_start: float = 848.0
		for ri in range(mini(7, GameState.owned_relics.size())):
			var rid: String = GameState.owned_relics[ri]
			var r_def: Dictionary = GameState.RELICS.get(rid, {"icon": "90s", "color": Color("#ffd23f")})
			var rx: float = rx_start + float(ri) * 58.0
			_draw_rounded_rect(Rect2(rx, 46, 54, 23), 5.0, r_def["color"], 2.0)
			var r_tex: Texture2D = PropSpriteLoader.get_ui_icon("relic_" + rid)
			if r_tex != null:
				draw_texture_rect(r_tex, Rect2(rx + 2.0, 47.5, 20.0, 20.0), false)
				_draw_comic_text(str(r_def["icon"]), Vector2(rx + 36.5, 57.5), 10, INK, 0)
			else:
				_draw_comic_text(str(r_def["icon"]), Vector2(rx + 27.0, 57.5), 11, INK, 0)

	# 4. SEGMENTED GOLIATH MK-IV FINAL BOSS HEALTH BAR (when Boss Active!)
	if boss_active and not boss.is_empty():
		_draw_goliath_boss_hud()

	# 5. BOTTOM-LEFT: 3 WEAPON SLOTS + [G] THROWABLE CARD + AMMO/CHARGE GAUGE
	var has_slot3: bool = not GameState.secondary_weapon.is_empty()
	if has_slot3:
		_draw_polaroid_slot(Vector2(76, 636), -0.05, 1, active_slot == 1, 0.90)
		_draw_polaroid_slot(Vector2(184, 640), 0.04, 2, active_slot == 2, 0.90)
		_draw_polaroid_slot(Vector2(292, 636), -0.03, 3, active_slot == 3, 0.90)
		_draw_grenade_pouch_slot(Vector2(394, 644), 0.03)
		_draw_ammo_gauge(450.0)
	else:
		_draw_polaroid_slot(Vector2(92, 634), -0.06, 1, active_slot == 1, 1.0)
		_draw_polaroid_slot(Vector2(216, 638), 0.05, 2, active_slot == 2, 1.0)
		_draw_grenade_pouch_slot(Vector2(330, 644), -0.04)
		_draw_ammo_gauge(390.0)

	# 6. LANDMARK / THREAT SPOTLIGHT BANNER
	if not intro_banner.is_empty() and float(intro_banner.get("timer", 0.0)) > 0.0:
		var a: float = minf(1.0, float(intro_banner["timer"]) * 2.5)
		var bx: float = 230.0; var by: float = 216.0; var bw: float = 820.0; var bh: float = 74.0
		var card_bg: Color = Color(1.0, 0.97, 0.86, a)
		var acc: Color = intro_banner.get("accent", Color("#e63946"))
		acc.a = a
		_draw_rounded_rect(Rect2(bx, by, bw, bh), 14.0, card_bg, 4.5, Color(INK.r, INK.g, INK.b, a))
		_draw_rounded_rect(Rect2(bx + 12, by + 11, 162, 52), 8.0, acc, 3.5, Color(INK.r, INK.g, INK.b, a))
		_draw_comic_text(str(intro_banner.get("tag", "LANDMARK!")), Vector2(bx + 93, by + 37), 14, Color(1, 1, 1, a), 3)
		_draw_comic_text(str(intro_banner.get("title", "")), Vector2(bx + 188, by + 24), 21, Color(INK.r, INK.g, INK.b, a), 0, HORIZONTAL_ALIGNMENT_LEFT)
		_draw_comic_text(str(intro_banner.get("tip", "")), Vector2(bx + 188, by + 52), 13, Color(0.29, 0.22, 0.15, a), 0, HORIZONTAL_ALIGNMENT_LEFT)

	# 7. BIG HIT TELEGRAPH WARNING BANNER
	var has_big: bool = boss_active and float(boss.get("big_charge", 0.0)) > 0.0
	if not has_big:
		for e_var in enemies:
			var e_b: Dictionary = e_var
			if float(e_b["big_charge"]) > 0.0:
				has_big = true
				break
	if has_big and duck_amount < 0.6:
		var flash_on: bool = (int(elapsed * 12.0) % 2 == 0)
		var warn_y: float = 142.0 if boss_active else 112.0
		_draw_rounded_rect(Rect2(280, warn_y, 720, 48), 12.0, Color("#e63946") if flash_on else Color("#ffd23f"), 4.5)
		_draw_comic_text("! BIG HIT (-2 HEARTS) — HOLD [SPACE] TO DUCK OR BLAST CORE !", Vector2(640, warn_y + 24.0), 19, Color.WHITE if flash_on else INK, 4 if flash_on else 0)

	# 8. STUNNED OVERLAY & LOW HEARTS VIGNETTE
	if stun_timer > 0.0:
		for i in range(6):
			var a_st: float = elapsed * 5.2 + float(i) * TAU / 6.0
			_draw_starburst(Vector2(640.0 + cos(a_st) * 220.0, 250.0 + sin(a_st) * 40.0), 20.0, 9.0, 5, Color("#ffd23f"), 3.0)
		_draw_comic_text("STUNNED!!", Vector2(640, 250), 48, Color("#ffd23f"), 7)

	if GameState.hearts <= 1:
		var pulse_v: float = 0.22 + absf(sin(elapsed * 5.0)) * 0.22
		draw_rect(Rect2(0, 0, W, H), Color(0.90, 0.22, 0.27, pulse_v), false, 28.0)

func _draw_goliath_boss_hud() -> void:
	var bx: float = 250.0; var by: float = 82.0; var bw: float = 780.0; var bh: float = 52.0
	_draw_rounded_rect(Rect2(bx, by, bw, bh), 10.0, Color("#241b17"), 4.0)
	var cur_phase: int = int(boss.get("phase", 1))
	var phase_names: Dictionary = {
		1: "PHASE 1: TWIN BUZZSAW ARMS",
		2: "PHASE 2: HYDRAULIC SKY-CRANE (2.5x CRIT!)",
		3: "PHASE 3: FLAMING REACTOR SLALOM!!"
	}
	_draw_comic_text("GOLIATH MK-IV • %s" % str(phase_names.get(cur_phase, "")), Vector2(bx + 16, by + 15), 13, Color("#ffd23f"), 2, HORIZONTAL_ALIGNMENT_LEFT)

	# Subsystem status pills on right of boss bar
	var l_ok: bool = bool(boss.get("left_arm_alive", false))
	var r_ok: bool = bool(boss.get("right_arm_alive", false))
	_draw_rounded_rect(Rect2(bx + bw - 252, by + 5, 76, 18), 4.0, Color("#e63946") if l_ok else Color("#4a4038"), 2.0)
	_draw_comic_text("L-SAW" if l_ok else "L-BROKEN", Vector2(bx + bw - 214, by + 14), 10, Color.WHITE if l_ok else Color("#9e9486"), 0)
	_draw_rounded_rect(Rect2(bx + bw - 170, by + 5, 76, 18), 4.0, Color("#e63946") if r_ok else Color("#4a4038"), 2.0)
	_draw_comic_text("R-SAW" if r_ok else "R-BROKEN", Vector2(bx + bw - 132, by + 14), 10, Color.WHITE if r_ok else Color("#9e9486"), 0)
	_draw_rounded_rect(Rect2(bx + bw - 88, by + 5, 76, 18), 4.0, Color("#4cc9f0") if cur_phase >= 2 else Color("#555555"), 2.0)
	_draw_comic_text("2.5x CORE" if cur_phase >= 2 else "ARMORED", Vector2(bx + bw - 50, by + 14), 10, INK if cur_phase >= 2 else Color("#cccccc"), 0)

	# Segmented Boss HP Bar with Phase Notches at 60% and 28%!
	var bar_x: float = bx + 14.0; var bar_y: float = by + 28.0; var bar_w: float = bw - 28.0; var bar_h: float = 16.0
	var hp_pct: float = clampf(float(boss.get("hp", 0.0)) / maxf(1.0, float(boss.get("max_hp", 1.0))), 0.0, 1.0)
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color("#3c2e27"))
	var b_col: Color = Color("#ff3b3b") if cur_phase == 1 else (Color("#4cc9f0") if cur_phase == 2 else Color("#ff9f1c"))
	draw_rect(Rect2(bar_x, bar_y, bar_w * hp_pct, bar_h), b_col)
	draw_rect(Rect2(bar_x, bar_y, bar_w * hp_pct, 5.0), Color(1, 1, 1, 0.25))
	draw_line(Vector2(bar_x + bar_w * 0.60, bar_y), Vector2(bar_x + bar_w * 0.60, bar_y + bar_h), INK, 3.5)
	draw_line(Vector2(bar_x + bar_w * 0.28, bar_y), Vector2(bar_x + bar_w * 0.28, bar_y + bar_h), INK, 3.5)
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), INK, false, 2.8)
	_draw_comic_text("%d / %d HP" % [roundi(float(boss.get("hp", 0.0))), roundi(float(boss.get("max_hp", 1650.0)))], Vector2(bar_x + bar_w * 0.5, bar_y + 8.0), 11, Color.WHITE, 3)

func _draw_polaroid_slot(center: Vector2, rot: float, slot_num: int, active: bool, base_scale: float = 1.0) -> void:
	var sc: float = (1.07 if active else 1.0) * base_scale
	draw_set_transform(center, rot, Vector2(sc, sc))
	_draw_rounded_rect(Rect2(-56, -66, 112, 132), 6.0, Color("#fffdf5") if active else Color("#dfd7c3"), 4.5 if active else 3.5)

	var cw: Dictionary = _get_slot_weapon_dict(slot_num)
	var unbuilt: bool = (slot_num >= 2 and cw.is_empty() and not GameState.has_ever_crafted)
	draw_rect(Rect2(-46, -54, 92, 74), Color("#e5f7f3") if unbuilt else (Color("#fff0a6") if active else Color("#c6d0d6")))
	draw_rect(Rect2(-46, -54, 92, 74), Color("#2ec4b6") if unbuilt else INK, false, 2.8)

	_draw_rounded_rect(Rect2(-52, -72, 26, 22), 5.0, Color("#ff7b29") if active else Color("#555555"), 2.5)
	_draw_comic_text(str(slot_num), Vector2(-39, -61), 16, Color.WHITE, 3)

	if slot_num == 1:
		var ftex: Texture2D = _tex.get("wep_finger%d" % clampi(GameState.finger_level, 1, 3), null)
		if ftex != null:
			var ftw: float = maxf(1.0, float(ftex.get_width()))
			var fth: float = maxf(1.0, float(ftex.get_height()))
			var f_fit: float = minf(76.0 / ftw, 66.0 / fth)
			var mw: float = ftw * f_fit
			var mh: float = fth * f_fit
			draw_texture_rect(ftex, Rect2(-mw * 0.5, -17.0 - mh * 0.5, mw, mh), false)
		_draw_comic_text("LV%d" % GameState.finger_level, Vector2(28, -43), 13, Color("#e63946"), 3)
		_draw_comic_text("INF", Vector2(-30, 42), 14, INK, 0)
		_draw_rounded_rect(Rect2(-10, 30, 56, 22), 5.0, Color("#ffd23f") if finger_charging else Color("#2ec4b6"), 2.0)
		_draw_comic_text("RMB:AOE", Vector2(18, 41), 11, INK if finger_charging else Color.WHITE, 0 if finger_charging else 2)
	else:
		if cw.is_empty():
			if not GameState.has_ever_crafted:
				_draw_comic_text("2x4 GUN", Vector2(0, -24), 13, Color("#197870"), 0)
				_draw_comic_text("FORGE AT", Vector2(0, -8), 11, Color("#197870"), 0)
				_draw_comic_text("PIT STOP!", Vector2(0, 42), 13, Color("#197870"), 0)
			else:
				_draw_comic_text("EMPTY!" if slot_num == 3 else "BROKEN!", Vector2(0, -17), 16, Color("#e63946"), 3)
				_draw_comic_text("PIT STOP", Vector2(0, 42), 13, Color("#666666"), 0)
		else:
			var c_stats: Dictionary = _get_weapon_stats_for_slot(slot_num)
			var ctex: Texture2D = _tex.get(str(c_stats["sprite_key"]), null)
			if ctex != null:
				var ctw: float = maxf(1.0, float(ctex.get_width()))
				var cth: float = maxf(1.0, float(ctex.get_height()))
				var c_fit: float = minf(76.0 / ctw, 66.0 / cth)
				var mw2: float = ctw * c_fit
				var mh2: float = cth * c_fit
				draw_texture_rect(ctex, Rect2(-4.0 - mw2 * 0.5, -17.0 - mh2 * 0.5, mw2, mh2), false)
			var p_icon: Texture2D = PropSpriteLoader.get_ui_icon("part_" + str(c_stats["payload_id"]))
			if p_icon != null:
				var ptw: float = maxf(1.0, float(p_icon.get_width()))
				var pth: float = maxf(1.0, float(p_icon.get_height()))
				var p_fit: float = minf(22.0 / ptw, 22.0 / pth)
				draw_texture_rect(p_icon, Rect2(32.0 - ptw * p_fit * 0.5, -41.0 - pth * p_fit * 0.5, ptw * p_fit, pth * p_fit), false)
			var g_id_str: String = str(c_stats["gadget_id"])
			if g_id_str != "none" and not g_id_str.is_empty():
				var g_icon: Texture2D = PropSpriteLoader.get_ui_icon("part_" + g_id_str)
				if g_icon != null:
					var gtw: float = maxf(1.0, float(g_icon.get_width()))
					var gth: float = maxf(1.0, float(g_icon.get_height()))
					var g_fit: float = minf(20.0 / gtw, 20.0 / gth)
					draw_texture_rect(g_icon, Rect2(32.0 - gtw * g_fit * 0.5, -18.0 - gth * g_fit * 0.5, gtw * g_fit, gth * g_fit), false)

			var max_d: int = maxi(1, int(cw.get("max_durability", cw.get("durability", 4))))
			var cur_d: int = clampi(int(cw.get("durability", max_d)), 0, max_d)
			_draw_comic_text("TP", Vector2(-34, 42), 11, Color("#3c3028"), 0)
			var gap: float = 2.0
			var pip_w: float = minf(11.0, (58.0 - float(max_d - 1) * gap) / float(max_d))
			var tot_w: float = float(max_d) * pip_w + float(max_d - 1) * gap
			var sx: float = -14.0 + (58.0 - tot_w) * 0.5
			for i in range(max_d):
				var col: Color = (Color("#ff9f1c") if cur_d == 1 else Color("#c5cdd4")) if i < cur_d else Color("#4a433b")
				draw_rect(Rect2(sx + float(i) * (pip_w + gap), 33, pip_w, 16), col)
				draw_rect(Rect2(sx + float(i) * (pip_w + gap), 33, pip_w, 16), INK, false, 1.8)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_grenade_pouch_slot(center: Vector2, rot: float) -> void:
	var cnt: int = maxi(0, GameState.grenades)
	var max_g: int = maxi(1, GameState.max_grenades)
	var has_any: bool = cnt > 0
	var t_type: String = GameState.throwable_type if GameState.THROWABLES.has(GameState.throwable_type) else "fizz_bomb"
	var t_info: Dictionary = GameState.THROWABLES[t_type]
	var t_col: Color = t_info.get("color", Color("#52e068"))

	draw_set_transform(center, rot, Vector2.ONE)
	_draw_rounded_rect(Rect2(-44, -58, 88, 116), 10.0, t_col.darkened(0.35) if has_any else Color("#4f5741"), 4.0)
	_draw_rounded_rect(Rect2(-18, -64, 36, 12), 3.0, Color("#ecdb9f"), 2.2)
	_draw_rounded_rect(Rect2(-42, -64, 24, 22), 5.0, Color("#ffd23f") if has_any else Color("#555555"), 2.5)
	_draw_comic_text("G", Vector2(-30, -53), 15, INK if has_any else Color("#cccccc"), 0)
	_draw_comic_text(str(t_info.get("short", "BOMB")), Vector2(6, -42), 9, Color("#fffdf5"), 2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	_draw_throwable_icon(t_type, center + Vector2(0, -8), rot, 0.88, Color.WHITE if has_any else Color(0.55, 0.55, 0.55, 0.80))

	draw_set_transform(center, rot, Vector2.ONE)
	var pip_w: float = 12.0; var gap: float = 3.0
	var tot_w: float = float(max_g) * pip_w + float(max_g - 1) * gap
	var sx: float = -tot_w * 0.5
	for i in range(max_g):
		draw_rect(Rect2(sx + float(i) * (pip_w + gap), 23, pip_w, 10), t_col.lightened(0.2) if i < cnt else Color("#2e381c"))
		draw_rect(Rect2(sx + float(i) * (pip_w + gap), 23, pip_w, 10), INK, false, 1.8)
	_draw_comic_text("x%d/%d" % [cnt, max_g], Vector2(0, 45), 15, Color("#fff8cc") if has_any else Color("#a8b099"), 3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_ammo_gauge(x_pos: float) -> void:
	if duck_amount > 0.6:
		return
	var x: float = x_pos; var y: float = 640.0; var w: float = 236.0; var h: float = 58.0
	var wep: Dictionary = _get_active_weapon()
	var bg: Color = (Color("#3d2c0a") if finger_charge_ready else Color("#132833")) if finger_charging else Color("#2b231d")
	_draw_rounded_rect(Rect2(x, y, w, h), 10.0, bg, 4.0)

	if finger_charging:
		_draw_comic_text("FINGER BLAST (x%d)" % finger_charge_count, Vector2(x + w * 0.5, y + 16), 15, Color("#ffd23f") if finger_charge_ready else Color("#5cf2ff"), 3)
		draw_rect(Rect2(x + 14, y + 30, w - 28, 18), Color("#241e19"))
		var bar_col: Color = (Color("#ffd23f") if int(elapsed * 16.0) % 2 == 0 else Color.WHITE) if finger_charge_ready else Color("#5cf2ff").lerp(Color("#ffd23f"), finger_charge_pct)
		draw_rect(Rect2(x + 14, y + 30, (w - 28) * finger_charge_pct, 18), bar_col)
		draw_rect(Rect2(x + 14, y + 30, w - 28, 18), INK, false, 2.5)
	elif reload_timer > 0.0:
		var pct: float = 1.0 - clampf(reload_timer / maxf(0.01, reload_max), 0.0, 1.0)
		_draw_comic_text("RELOADING... [SPACE DUCK]", Vector2(x + w * 0.5, y + 16), 13, Color("#ffd23f"), 3)
		draw_rect(Rect2(x + 14, y + 30, w - 28, 18), Color("#4a4038"))
		draw_rect(Rect2(x + 14, y + 30, (w - 28) * pct, 18), Color("#5cf2ff"))
		draw_rect(Rect2(x + 14, y + 30, w - 28, 18), INK, false, 2.5)
	else:
		var max_c: int = maxi(1, int(wep["clip_size"]))
		var cur: int = clampi(int(ammo_by_slot.get(active_slot, max_c)), 0, max_c)
		_draw_comic_text("LOW AMMO! [SPACE DUCK]" if cur <= 1 else "%s: %d/%d" % [str(wep["name"]).left(14), cur, max_c], Vector2(x + w * 0.5, y + 16), 12, Color("#ff595e") if cur <= 1 else Color("#fff7dc"), 3)
		if max_c <= 14:
			var pip_w: float = minf(20.0, (w - 28.0) / float(max_c) - 2.5)
			var tot_w: float = float(max_c) * (pip_w + 2.5) - 2.5
			var sx: float = x + (w - tot_w) * 0.5
			for i in range(max_c):
				draw_rect(Rect2(sx + float(i) * (pip_w + 2.5), y + 30, pip_w, 18), Color("#ffd23f") if i < cur else Color("#4a4038"))
				draw_rect(Rect2(sx + float(i) * (pip_w + 2.5), y + 30, pip_w, 18), INK, false, 1.8)
		else:
			var c_ratio: float = float(cur) / float(max_c)
			draw_rect(Rect2(x + 14, y + 30, w - 28, 18), Color("#4a4038"))
			draw_rect(Rect2(x + 14, y + 30, (w - 28) * c_ratio, 18), Color("#ffd23f"))
			draw_rect(Rect2(x + 14, y + 30, w - 28, 18), INK, false, 2.5)

func _draw_crosshair() -> void:
	if mode != "PLAYING" or duck_amount > 0.65:
		return
	var wep: Dictionary = _get_active_weapon()
	var base_r: float = maxf(16.0, float(wep["spread"]) + 12.0)
	var r: float = base_r + (7.0 if muzzle_flash > 0.0 else 0.0)

	var on_weak: bool = false
	for e_var in enemies:
		var e: Dictionary = e_var
		if mouse_pos.distance_to(Vector2(float(e["weak_x"]), float(e["weak_y"]))) <= float(e["weak_r"]) + 10.0:
			on_weak = true
			break
	if not on_weak and boss_active and not boss.is_empty() and float(boss.get("hp", 0.0)) > 0.0:
		if int(boss.get("phase", 1)) >= 2 and mouse_pos.distance_to(Vector2(boss["core_pos"])) <= float(boss["core_r"]) + 10.0:
			on_weak = true
		elif bool(boss.get("left_arm_alive", false)) and mouse_pos.distance_to(Vector2(boss["left_arm_pos"])) <= float(boss["left_arm_r"]) + 10.0:
			on_weak = true
		elif bool(boss.get("right_arm_alive", false)) and mouse_pos.distance_to(Vector2(boss["right_arm_pos"])) <= float(boss["right_arm_r"]) + 10.0:
			on_weak = true

	draw_set_transform(mouse_pos, 0.0, Vector2.ONE)

	if finger_charging and finger_charge_ready:
		var br: float = finger_charge_radius
		draw_circle(Vector2.ZERO, br, Color(1.0, 0.82, 0.25, 0.13))
		_draw_dashed_ellipse(Vector2.ZERO, br, br, 24, -elapsed * 3.0, INK, 6.0)
		_draw_dashed_ellipse(Vector2.ZERO, br, br, 24, -elapsed * 3.0, Color("#ffd23f"), 3.0)

	var col: Color = Color("#ffd23f") if (finger_charging and finger_charge_ready) else (
		Color("#5cf2ff") if finger_charging else (
			Color("#999999") if (stun_timer > 0.0 or reload_timer > 0.0 or overheat_timer > 0.0) else (
				Color("#ffd23f") if on_weak else Color("#ff3b3b")
			)
		)
	)
	draw_arc(Vector2.ZERO, r, 0, TAU, 28, INK, 6.0, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 28, col, 3.5, true)
	draw_line(Vector2(-r - 10, 0), Vector2(-r + 7, 0), col, 3.5, true)
	draw_line(Vector2(r - 7, 0), Vector2(r + 10, 0), col, 3.5, true)
	draw_line(Vector2(0, -r - 10), Vector2(0, -r + 7), col, 3.5, true)
	draw_line(Vector2(0, r - 7), Vector2(0, r + 10), col, 3.5, true)

	if finger_charging and finger_charge_pct > 0.01:
		var arc_r: float = r + 10.0
		var a0: float = -PI * 0.5
		var a1: float = a0 + TAU * finger_charge_pct
		draw_arc(Vector2.ZERO, arc_r, a0, a1, 32, INK, 8.5, true)
		var acol: Color = Color("#ffd23f") if finger_charge_ready else Color("#5cf2ff").lerp(Color("#ffd23f"), finger_charge_pct)
		draw_arc(Vector2.ZERO, arc_r, a0, a1, 32, acol, 4.5, true)

	if on_weak and not finger_charging and reload_timer <= 0.0 and overheat_timer <= 0.0:
		var d_pts: PackedVector2Array = PackedVector2Array([Vector2(0, -15), Vector2(15, 0), Vector2(0, 15), Vector2(-15, 0), Vector2(0, -15)])
		draw_polyline(d_pts, INK, 5.0, true)
		draw_polyline(d_pts, Color("#ffd23f"), 2.5, true)

	draw_circle(Vector2.ZERO, 4.0, Color.WHITE if (finger_charge_ready or on_weak) else Color("#ffd23f"))
	draw_arc(Vector2.ZERO, 4.0, 0, TAU, 12, INK, 2.0)

	if finger_charging and finger_charge_ready:
		_draw_comic_text("RELEASE! (x%d)" % finger_charge_count, Vector2(0, r + 26), 18, Color("#ffd23f"), 4)
	elif finger_charging:
		_draw_comic_text("CHARGING %d%%" % int(round(finger_charge_pct * 100.0)), Vector2(0, r + 24), 15, Color("#5cf2ff"), 4)
	elif reload_timer > 0.0:
		_draw_comic_text("RELOAD", Vector2(0, r + 20), 15, Color("#5cf2ff"), 4)
	elif on_weak:
		_draw_comic_text("CRIT!", Vector2(0, r + 20), 14, Color("#ffd23f"), 3)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
