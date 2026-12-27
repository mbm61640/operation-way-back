extends Node3D

# OPERATION: WAY-BACK! — True Godot 4.8 3D Backseat California Highway Vehicle-Duel Arena
# - Camera3D (fov = 52°) in the rear-facing "Way-Back" station-wagon window with A/D Bench-Seat Slide-Lean (±1.45m),
#   SPACE/S Vinyl-Seat Duck-Cover + Instant Reload + PERFECT DUCK, and Juice 3D trauma shake + FOV kicks!
# - Real 3D winding & undulating California highway (HighwayWorld3D), DirectionalLight3D shadows, painted horizons,
#   Golden Gate 3D towers, Bixby white concrete bridge deck, and destructible 3D California roadside stands!
# - Zero hitscan lasers: 100% physical 3D projectiles (CombatProjectile3D) with Godot 4.8 Trail3D ribbons + [RMB] Counter-Reflect!
# - Deliberate 1–2 Close-Range Vehicle Duels (DuelVehicle3D at Z = 5.8m..15.0m), 3-Part Destruction (Tires + Weapon Mount),
#   Car-on-Car Sideswipe Crashes, Parking-Lot Sabotage carryover, and 3D GOLIATH MK-IV Logging-Mech Final Boss!
# - Clean, unobstructed rear window (compact callout tags at top glass y = 78..114) & ZERO code-drawn polygons!

const W: float = 1280.0
const H: float = 720.0
const CENTER_X: float = 640.0
const INK: Color = Color("#18120e")

const BASE_FOV: float = 52.0
const CAM_BASE_Y: float = 1.48
const CAM_DUCK_Y: float = 0.60
const MAX_LEAN_M: float = 1.45
const ROAD_SPEED_MPS: float = 26.5

const FINGER_TIERS: Array[Dictionary] = [
	{
		"level": 1, "name": "FINGER GUN (LV 1)", "sprite_key": "wep_finger1",
		"sfx": ["PEW!", "PEW-PEW!", "SNAP!"],
		"damage": 18.0, "fire_rate": 0.19, "clip_size": 7, "reload_time": 0.60,
		"spread": 4.0, "splash": 0.0, "armor_pierce": 0.70,
		"auto": true, "color": Color("#ffe047"), "beam_color": Color("#5cf2ff")
	},
	{
		"level": 2, "name": "TWO-FINGER GUN (LV 2)", "sprite_key": "wep_finger2",
		"sfx": ["BLAM!", "KRA-PEW!", "BANG!"],
		"damage": 25.0, "fire_rate": 0.17, "clip_size": 9, "reload_time": 0.55,
		"spread": 3.5, "splash": 1.1, "armor_pierce": 0.85,
		"auto": true, "color": Color("#ff9f1c"), "beam_color": Color("#ffea5c")
	},
	{
		"level": 3, "name": "DUAL FINGER GUNS (LV 3)", "sprite_key": "wep_finger3",
		"sfx": ["PEW-BLAM!", "DOUBLE-SNAP!", "ZAP-PEW!"],
		"damage": 26.0, "fire_rate": 0.13, "clip_size": 12, "reload_time": 0.52,
		"spread": 4.5, "splash": 1.3, "armor_pierce": 0.95,
		"auto": true, "color": Color("#ff595e"), "beam_color": Color("#72efdd")
	}
]

const WEAPON_DRAW: Dictionary = {
	"wep_finger1": {"w": 345.0, "ax": 1015.0, "ay": 668.0, "mx": -146.0, "my": -86.0},
	"wep_finger2": {"w": 355.0, "ax": 1015.0, "ay": 668.0, "mx": -152.0, "my": -84.0},
	"wep_finger3": {"w": 365.0, "ax": 1020.0, "ay": 662.0, "mx": -156.0, "my": -66.0},
	"wep_soda":    {"w": 398.0, "ax": 996.0,  "ay": 650.0, "mx": -180.0, "my": -108.0},
	"wep_sniper":  {"w": 420.0, "ax": 992.0,  "ay": 652.0, "mx": -198.0, "my": -95.0},
	"wep_gatling": {"w": 398.0, "ax": 992.0,  "ay": 654.0, "mx": -180.0, "my": -86.0},
	"wep_shield":  {"w": 372.0, "ax": 982.0,  "ay": 640.0, "mx": -150.0, "my": -24.0},
	"wep_soaker":  {"w": 388.0, "ax": 996.0,  "ay": 656.0, "mx": -182.0, "my": -112.0},
	"wep_roman":   {"w": 398.0, "ax": 996.0,  "ay": 656.0, "mx": -188.0, "my": -112.0}
}

# Deliberate 1–2 Vehicle Duel Pacing across the 615-mile California Odyssey!
const LEG_TRACKS: Array[Dictionary] = [
	{
		"duration": 46.0,
		"beats": [
			{
				"at": 0.0, "label": "SANTA MONICA -> MALIBU",
				"max_enemies": 1, "spawn_rate": 2.4, "attack_tokens": 1, "max_proj": 3, "stagger": 1.05,
				"pool": ["sedan"],
				"guaranteed": [{"type": "sedan", "lane_idx": 1, "z_m": 12.5}],
				"banner": {"tag": "LEG 1 • MILE 0", "title": "TAILGATE DUEL: MUSCLE SEDAN", "tip": "[A/D] Lean to dodge Bumper-Ram • Snipe TIRES • [RMB] Reflect Rockets!", "accent": Color("#ff7b29")}
			},
			{
				"at": 11.5, "label": "COASTAL & CANYON STANDS",
				"max_enemies": 2, "spawn_rate": 2.6, "attack_tokens": 1, "max_proj": 3, "stagger": 0.95,
				"pool": ["sedan", "roadside_turret"],
				"guaranteed": [{"type": "sedan", "lane_idx": 2, "z_m": 13.5}],
				"banner": {"tag": "TIRE BLOWOUTS", "title": "2-CAR SIDESWIPE DUELS", "tip": "Blow out a tire or Hydro-Shove cars together for a massive SIDESWIPE CRASH!", "accent": Color("#2ec4b6")}
			},
			{
				"at": 23.0, "label": "SANTA BARBARA BROADSIDERS",
				"max_enemies": 2, "spawn_rate": 2.6, "attack_tokens": 2, "max_proj": 4, "stagger": 0.90,
				"pool": ["minivan", "sedan"],
				"guaranteed": [{"type": "minivan", "lane_idx": 2, "z_m": 13.0}],
				"banner": {"tag": "NEW RIVAL", "title": "RIVAL MINIVAN (THE BROADSIDER)", "tip": "Shoot side-door fuse sparks to detonate in van • Blast dropped Oil Barrels!", "accent": Color("#2a9d5c")}
			},
			{
				"at": 34.0, "label": "MORRO ROCK APPROACH",
				"max_enemies": 2, "spawn_rate": 3.0, "attack_tokens": 2, "max_proj": 4, "stagger": 0.95,
				"pool": ["semi", "sedan"],
				"guaranteed": [{"type": "semi", "lane_idx": 1, "z_m": 14.0}],
				"banner": {"tag": "HEAVY HAULER", "title": "ARMORED SEMI (THE ROADBLOCK)", "tip": "[A/D] Lean wide to flank Bull-Bar & snipe outer TIRES • [SPACE] Duck Air-Horn!", "accent": Color("#e63946")}
			}
		]
	},
	{
		"duration": 48.0,
		"beats": [
			{
				"at": 0.0, "label": "RAGGED POINT -> BIG SUR",
				"max_enemies": 2, "spawn_rate": 2.5, "attack_tokens": 2, "max_proj": 4, "stagger": 0.85,
				"pool": ["police", "sedan", "minivan"],
				"guaranteed": [{"type": "police", "lane_idx": 1, "z_m": 12.5}, {"type": "sedan", "lane_idx": 2, "z_m": 14.5}],
				"banner": {"tag": "LEG 2 • MILE 195", "title": "TRUANCY POLICE INTERCEPTOR", "tip": "Shoot strobe lightbar to stun • [A/D] Lean out of Spotlight Cone!", "accent": Color("#1d4e89")}
			},
			{
				"at": 17.5, "label": "BIXBY BRIDGE CROSSING",
				"max_enemies": 2, "spawn_rate": 2.6, "attack_tokens": 2, "max_proj": 4, "stagger": 0.82,
				"pool": ["chopper", "police"],
				"guaranteed": [{"type": "chopper", "lane_idx": 1, "z_m": 13.5}],
				"banner": {"tag": "AIR SUPPORT", "title": "AUTHORITY SKY-CHOPPER", "tip": "[SPACE] Duck crimson Search-Beam for +18 HYPE — or shatter belly pod!", "accent": Color("#f4a226")}
			},
			{
				"at": 33.0, "label": "MONTEREY BAY PUSH",
				"max_enemies": 2, "spawn_rate": 2.5, "attack_tokens": 2, "max_proj": 4, "stagger": 0.78,
				"pool": ["semi", "police", "minivan"],
				"guaranteed": [{"type": "semi", "lane_idx": 2, "z_m": 14.2}, {"type": "police", "lane_idx": 0, "z_m": 12.8}],
				"banner": {"tag": "MONTEREY AHEAD", "title": "COASTAL CONVOY DUEL", "tip": "Crash the Interceptor into the Semi or reflect rockets with [RMB]!", "accent": Color("#e63946")}
			}
		]
	},
	{
		"duration": 52.0,
		"beats": [
			{
				"at": 0.0, "label": "GOLDEN GATE BRIDGE CROSSING",
				"max_enemies": 2, "spawn_rate": 2.4, "attack_tokens": 2, "max_proj": 5, "stagger": 0.75,
				"pool": ["police", "minivan", "chopper"],
				"guaranteed": [{"type": "police", "lane_idx": 1, "z_m": 12.4}, {"type": "minivan", "lane_idx": 2, "z_m": 14.2}],
				"banner": {"tag": "MILE 345 • SF BAY", "title": "CROSSING THE GOLDEN GATE BRIDGE!", "tip": "Duel through the International-Orange towers toward Northern California!", "accent": Color("#e04f26")}
			},
			{
				"at": 19.8, "label": "HUMBOLDT REDWOOD GROVE",
				"max_enemies": 2, "spawn_rate": 2.4, "attack_tokens": 2, "max_proj": 5, "stagger": 0.72,
				"pool": ["semi", "chopper", "police", "minivan"],
				"guaranteed": [{"type": "semi", "lane_idx": 1, "z_m": 13.8}, {"type": "chopper", "lane_idx": 2, "z_m": 14.5}],
				"banner": {"tag": "MILE 495 • HUMBOLDT", "title": "300-FT HUMBOLDT REDWOOD TUNNEL!", "tip": "Build HYPER overdrive before Avenue of the Giants!", "accent": Color("#2a9d5c")}
			},
			{
				"at": 35.4, "label": "FINAL BOSS: GOLIATH MK-IV",
				"max_enemies": 1, "spawn_rate": 7.0, "attack_tokens": 2, "max_proj": 6, "stagger": 0.68,
				"pool": ["police"],
				"guaranteed": [],
				"banner": {"tag": "FINAL BOSS • MILE 605", "title": "GOLIATH MK-IV LOGGING-MECH!", "tip": "Shatter both BUZZSAW ARMS • [A/D] Dodge Logs • Blast 2.5x REACTOR CORE!", "accent": Color("#ff3b3b")}
			}
		]
	}
]

# SceneManager & Playtest Hooks
var entry_spawn_name: String = "default"
var room_title: String = "CALIFORNIA COAST HIGHWAY — 3D VEHICLE DUEL"
var autopilot_demo: bool = false

# 3D Scene Nodes & CanvasLayers
var _world3d: HighwayWorld3D = null
var _cam_rig: Node3D = null
var _cam3d: Camera3D = null
var _projectiles_root: Node3D = null
var _vehicles_root: Node3D = null
var _boss_node: GoliathBoss3D = null

var _hud_layer: CanvasLayer = null
var _hud_canvas: _CockpitHUDCanvas = null
var _overlay_layer: CanvasLayer = null
var _overlay_root: ColorRect = null
var _font: Font = null

# 3D Camera Trauma & FOV Kick State (connected to Juice autoload!)
var _noise: FastNoiseLite = FastNoiseLite.new()
var _noise_t: float = 0.0
var _cam_trauma: float = 0.0
var _fov_offset: float = 0.0
var _fov_tween: Tween = null
var _screen_punch_col: Color = Color(1.0, 1.0, 1.0, 0.0)
var _screen_punch_timer: float = 0.0
var _screen_punch_max: float = 0.14

# Backseat Slide-Lean (A/D) & Vinyl-Seat Duck (SPACE/S)
var lean_x: float = 0.0        # Current lateral slide across backseat in meters [-1.45 .. +1.45]
var lean_target: float = 0.0
var lean_vel: float = 0.0
var duck_held: bool = false
var duck_amount: float = 0.0
var duck_hold_time: float = 0.0
var dodge_flash: float = 0.0

# Backwards-compatible Leg & Progression State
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
var _pending_sabotage: Dictionary = {}
var _applied_theme_sig: String = ""

var milestone_timer: float = 0.0
var milestone_target_room: String = ""

# Winding & Hilly 3D Highway Motion
var elapsed: float = 0.0
var road_scroll: float = 0.0
var road_curve: float = 0.0
var road_curve_vel: float = 0.0
var target_curve: float = 0.45
var curve_timer: float = 2.4
var last_curve_sign: float = 1.0
var road_hill: float = 0.0
var target_hill: float = 3.5
var hill_timer: float = 2.8

# Cabin Suspension & Centrifugal Pine-Tree Air Freshener
var bump_y: float = 0.0
var bump_vel: float = 0.0
var bump_timer: float = 1.5
var tree_angle: float = 0.0
var tree_vel: float = 0.0

# Combat, Re-Anchored Hype Gauge & Economy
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
var total_sideswipes: int = 0
var total_reflects: int = 0

# 3 Weapon Slots, Clips & [RMB] Sonic Finger-Snap Shockwave
var active_slot: int = 1
var ammo_by_slot: Dictionary = {1: 7, 2: 6, 3: 6}
var reload_timer: float = 0.0
var reload_max: float = 0.65
var fire_cooldown: float = 0.0
var grenade_cooldown: float = 0.0
var recoil: float = 0.0
var muzzle_flash: float = 0.0
var stun_timer: float = 0.0
var hit_invuln: float = 0.0

var finger_charging: bool = false
var finger_charge_timer: float = 0.0
var finger_charge_pct: float = 0.0
var finger_charge_ready: bool = false
var finger_charge_count: int = 0
var rmb_locked: bool = false

# Aiming & Input State
var mouse_pos: Vector2 = Vector2(CENTER_X, 350.0)
var lmb_held: bool = false
var _hover_part_label: String = ""
var _hover_part_pos: Vector2 = Vector2.ZERO
var _hover_part_col: Color = Color("#ffd23f")
var _autopilot_slot_timer: float = 3.5

# Live 3D Entities + Synced Arrays for HUD & Test Compatibility
var _vehicle_nodes: Array[DuelVehicle3D] = []
var _projectile_nodes: Array[CombatProjectile3D] = []
var enemies: Array = []          # Live synced Array of Dictionaries for active DuelVehicle3D targets
var scenery: Array = []          # Live reference to _world3d.landmarks
var projectiles: Array = []      # Screen-projected active enemy projectiles
var rolling_logs: Array = []     # Screen-projected rolling logs/barrels
var stink_clouds: Array[Dictionary] = [] # 3D sap clouds on the highway
var popups: Array[Dictionary] = []

# Final Boss State (GOLIATH MK-IV)
var boss_active: bool = false
var boss_spawned: bool = false
var boss_defeated_anim: float = 0.0
var boss_firework_timer: float = 0.0
var boss: Dictionary = {}

var enemy_spawn_timer: float = 1.1
var scenery_spawn_timer: float = 0.35
var redwood_pillar_timer: float = 0.22
var global_shot_cooldown: float = 0.65
var next_id: int = 1

# ==============================================================================
# 2D COCKPIT & HUD LAYER (ZERO POLYGONS — 100% PAINTED SPRITES + STYLEBOXFLAT)
# ==============================================================================

class _CockpitHUDCanvas extends Control:
	var owner_hwy: Node3D = null

	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if owner_hwy != null and owner_hwy.has_method("_draw_cockpit_and_hud"):
			owner_hwy.call("_draw_cockpit_and_hud", self)

# ==============================================================================
# LIFECYCLE & 3D ARENA INITIALIZATION
# ==============================================================================

func _ready() -> void:
	_font = ThemeDB.fallback_font
	GameState.patience_paused = true

	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	if "--autopilot-demo" in user_args or "--highway-demo" in user_args or OS.has_feature("movie"):
		autopilot_demo = true

	_noise.seed = 941994
	_noise.frequency = 1.0

	# 1. Build True 3D California Highway World
	_world3d = HighwayWorld3D.new()
	_world3d.name = "HighwayWorld3D"
	add_child(_world3d)

	_vehicles_root = Node3D.new()
	_vehicles_root.name = "DuelVehicles3D"
	add_child(_vehicles_root)

	_projectiles_root = Node3D.new()
	_projectiles_root.name = "CombatProjectiles3D"
	add_child(_projectiles_root)

	# 2. Rear-Facing Backseat Camera3D Rig
	_cam_rig = Node3D.new()
	_cam_rig.name = "BackseatCameraRig3D"
	add_child(_cam_rig)

	_cam3d = Camera3D.new()
	_cam3d.name = "WayBackCamera3D"
	_cam3d.fov = BASE_FOV
	_cam3d.near = 0.25
	_cam3d.far = 140.0
	_cam_rig.add_child(_cam3d)
	_cam3d.make_current()
	_update_camera_3d(0.0)

	# Connect Juice Autoload 3D Signals
	if not Juice.trauma_added.is_connected(_on_juice_trauma):
		Juice.trauma_added.connect(_on_juice_trauma)
	if not Juice.fov_kick_requested.is_connected(_on_juice_fov_kick):
		Juice.fov_kick_requested.connect(_on_juice_fov_kick)
	if not Juice.screen_punch_requested.is_connected(_on_juice_screen_punch):
		Juice.screen_punch_requested.connect(_on_juice_screen_punch)

	# 3. 2D Station-Wagon Cockpit & Unobstructed HUD Layer (layer = 18)
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 18
	add_child(_hud_layer)

	_hud_canvas = _CockpitHUDCanvas.new()
	_hud_canvas.owner_hwy = self
	_hud_layer.add_child(_hud_canvas)

	# 4. Pause / Milestone / Victory / Gameover Modal Layer (layer = 40)
	_build_overlay_layer()

	# 5. Start Active California Highway Leg
	_start_leg(clampi(GameState.current_leg_index, 0, LEG_TRACKS.size() - 1))

func _exit_tree() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	GameState.patience_paused = false
	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_vehicle_driving(false)
	if Juice.trauma_added.is_connected(_on_juice_trauma):
		Juice.trauma_added.disconnect(_on_juice_trauma)
	if Juice.fov_kick_requested.is_connected(_on_juice_fov_kick):
		Juice.fov_kick_requested.disconnect(_on_juice_fov_kick)
	if Juice.screen_punch_requested.is_connected(_on_juice_screen_punch):
		Juice.screen_punch_requested.disconnect(_on_juice_screen_punch)

func _on_juice_trauma(amount: float, _dir_hint: Vector2) -> void:
	_cam_trauma = clampf(_cam_trauma + amount * 0.85, 0.0, 1.0)

func _on_juice_fov_kick(delta_deg: float, out_time: float, back_time: float) -> void:
	if _fov_tween != null:
		_fov_tween.kill()
	_fov_tween = create_tween().set_ignore_time_scale(true)
	_fov_tween.tween_property(self, "_fov_offset", delta_deg, maxf(0.03, out_time)).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_fov_tween.tween_property(self, "_fov_offset", 0.0, maxf(0.08, back_time)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _on_juice_screen_punch(color: Color, alpha: float, duration: float) -> void:
	_screen_punch_col = Color(color.r, color.g, color.b, alpha)
	_screen_punch_max = maxf(0.05, duration)
	_screen_punch_timer = _screen_punch_max

func _build_overlay_layer() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 40
	add_child(_overlay_layer)

	_overlay_root = ColorRect.new()
	_overlay_root.visible = false
	_overlay_root.color = Color(0.06, 0.04, 0.03, 0.76)
	_overlay_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.add_child(_overlay_root)

# ==============================================================================
# LEG START, ROUTE THEMES & PARKING-LOT SABOTAGE INTEGRATION
# ==============================================================================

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

	# Consume Parking-Lot Sabotage from Pit Stop exploration!
	_pending_sabotage.clear()
	if not GameState.next_leg_sabotage.is_empty():
		_pending_sabotage = GameState.next_leg_sabotage.duplicate(true)
		GameState.next_leg_sabotage.clear()

	# Leg 3 Branch B route bonus: +2 Bonus Gun-Tape Armor on All Equipped Guns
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

	if GameState.has_relic("walkman_headphones"):
		hype = 58.0
	elif GameState.has_wrist_charm or GameState.has_relic("wrist_slingshot"):
		hype = 30.0
	else:
		hype = 20.0

	time_since_kill = 0.0
	reload_timer = 0.0
	fire_cooldown = 0.0
	grenade_cooldown = 0.0
	stun_timer = 0.0
	hit_invuln = 0.0
	lean_x = 0.0
	lean_target = 0.0
	lean_vel = 0.0
	duck_held = false
	duck_amount = 0.0
	duck_hold_time = 0.0
	lmb_held = false
	_cancel_finger_charge(true)

	if not GameState.crafted_weapon.is_empty():
		active_slot = 2
	elif not GameState.secondary_weapon.is_empty():
		active_slot = 3
	else:
		active_slot = 1

	var f_tier: Dictionary = _get_finger_tier()
	ammo_by_slot[1] = int(f_tier["clip_size"])
	ammo_by_slot[2] = int(_get_weapon_stats_for_slot(2)["clip_size"]) if not GameState.crafted_weapon.is_empty() else 0
	ammo_by_slot[3] = int(_get_weapon_stats_for_slot(3)["clip_size"]) if not GameState.secondary_weapon.is_empty() else 0

	road_curve = 0.18 * curve_mult
	road_curve_vel = 0.0
	target_curve = 0.58 * curve_mult
	last_curve_sign = 1.0
	curve_timer = 2.2
	road_hill = 0.0
	target_hill = 3.5
	hill_timer = 2.6

	_clear_all_3d_entities()

	boss_active = false
	boss_spawned = false
	boss_defeated_anim = 0.0
	boss_firework_timer = 0.0
	boss.clear()

	enemy_spawn_timer = 1.2
	scenery_spawn_timer = 0.25
	redwood_pillar_timer = 0.18
	global_shot_cooldown = 0.65
	_applied_theme_sig = ""
	_sync_world_theme()

	# Pre-seed 3D roadside landmarks along the shoulders so frame 1 looks rich and alive!
	for pre_i in range(4):
		_spawn_scenery(8.0 + float(pre_i) * 16.0)

	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, hype >= 85.0)
	MusicEngine.set_vehicle_driving(true)

	_advance_beat(0)
	_update_landmark_odometer()
	_world3d.update_world(0.016, road_curve, road_hill, ROAD_SPEED_MPS, lean_x)
	_sync_all_arrays()

func _clear_all_3d_entities() -> void:
	for v in _vehicle_nodes:
		if v != null and is_instance_valid(v):
			v.queue_free()
	_vehicle_nodes.clear()
	for p in _projectile_nodes:
		if p != null and is_instance_valid(p):
			p.queue_free()
	_projectile_nodes.clear()
	if _boss_node != null and is_instance_valid(_boss_node):
		_boss_node.queue_free()
	_boss_node = null
	if _world3d != null:
		_world3d.clear_landmarks()
	enemies.clear()
	projectiles.clear()
	rolling_logs.clear()
	stink_clouds.clear()
	popups.clear()

func _get_leg_progress() -> float:
	return clampf(leg_time / maxf(1.0, leg_duration), 0.0, 1.0)

func _is_bixby_crossing() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 1 and route_theme == "big_sur_bixby" and p >= 0.36 and p <= 0.70

func _is_golden_gate_crossing() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 2 and p < 0.38

func _is_redwood_forest() -> bool:
	var p: float = _get_leg_progress()
	return leg_index == 2 and p >= 0.38

func _sync_world_theme() -> void:
	if _world3d == null:
		return
	var b_mode: int = 1 if _is_bixby_crossing() else (2 if _is_golden_gate_crossing() else 0)
	var redwoods: bool = _is_redwood_forest()
	var sig: String = "%s|%d|%d|%s" % [route_theme, leg_index, b_mode, str(redwoods)]
	if sig != _applied_theme_sig:
		_applied_theme_sig = sig
		_world3d.apply_theme(route_theme, leg_index, b_mode, redwoods)

# ==============================================================================
# CAMERA3D OPTICS, BACKSEAT SLIDE-LEAN (A/D) & TRAUMA SHAKE
# ==============================================================================

func _update_camera_3d(dt: float) -> void:
	if _cam3d == null or _cam_rig == null:
		return

	# Smooth bench-seat lateral slide (A/D or Left/Right Arrows)
	var lean_input: float = 0.0
	if mode == "PLAYING" and not autopilot_demo:
		var l_pressed: bool = Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
		var r_pressed: bool = Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
		lean_input = (1.0 if r_pressed else 0.0) - (1.0 if l_pressed else 0.0)
		if absf(lean_input) > 0.05:
			lean_target = clampf(lean_target + lean_input * dt * 4.4, -MAX_LEAN_M, MAX_LEAN_M)
		else:
			# Gentle centering spring toward neutral seat center when keys released
			lean_target = move_toward(lean_target, 0.0, dt * 2.1)

	lean_x = lerpf(lean_x, lean_target, 1.0 - exp(-12.0 * maxf(0.001, dt)))

	# Vertical position drops behind the vinyl backseat when SPACE/S ducking!
	var cam_y: float = lerpf(CAM_BASE_Y, CAM_DUCK_Y, duck_amount) + bump_y * 0.0035
	# Remember: screen-right (+lean_x) maps to world -X!
	_cam_rig.position = Vector3(-lean_x, cam_y, 0.0)

	# Aim slightly down the curved 3D highway so road + pursuing cars + horizon fill the rear glass!
	var look_lat: float = lean_x * 0.32 + road_curve * 1.45
	var look_y: float = lerpf(1.18, 0.55, duck_amount) - road_hill * 0.035
	_cam_rig.look_at(Vector3(-look_lat, look_y, 24.0), Vector3.UP)

	# Dynamic backseat lean roll (-2.2° per meter) + centrifugal highway curve roll + 3D trauma noise!
	_noise_t += dt * 22.0
	_cam_trauma = maxf(0.0, _cam_trauma - 1.75 * dt)
	var shake_sq: float = _cam_trauma * _cam_trauma
	_cam3d.h_offset = 0.28 * shake_sq * _noise.get_noise_2d(_noise_t, 0.0)
	_cam3d.v_offset = 0.22 * shake_sq * _noise.get_noise_2d(0.0, _noise_t)

	var lean_roll: float = deg_to_rad(-lean_x * 2.2 - road_curve * 1.35)
	var shake_roll: float = deg_to_rad(3.2) * shake_sq * _noise.get_noise_2d(_noise_t, _noise_t)
	_cam3d.rotation = Vector3(0.0, 0.0, lean_roll + shake_roll)
	_cam3d.fov = clampf(BASE_FOV + _fov_offset, 42.0, 68.0)

# ==============================================================================
# WEAPON STATS, PASSIVE RELICS & CAR RADIO BUFFS
# ==============================================================================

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

func _add_hype(raw_gain: float) -> void:
	var prev_hyper: bool = (hype >= 85.0)
	hype = clampf(hype + raw_gain * _get_hype_gain_mult(), 0.0, 100.0)
	time_since_kill = 0.0
	if not prev_hyper and hype >= 85.0:
		MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, true)
		Juice.fov_kick(4.5, 0.08, 0.28)
		_add_popup("HYPER IMAGINATION!!", CENTER_X, 154.0, 30, Color("#ffd23f"), true, Color("#ff595e"), 1.0)

func _get_weapon_stats_for_slot(slot: int) -> Dictionary:
	var cw: Dictionary = _get_slot_weapon_dict(slot)
	var c_id: String = str(cw.get("chassis_id", "tube_cannon"))
	var p_id: String = str(cw.get("payload_id", "mentos_fizz"))
	var g_id: String = str(cw.get("gadget_id", "none"))

	var sprite_key: String = str(cw.get("sprite_key", "wep_soda"))
	var clip_size: int = maxi(3, int(cw.get("clip_size", 6)))
	var reload_t: float = 0.86
	var spread: float = 6.0
	var splash_px: float = float(cw.get("splash", 48.0))
	var armor_pierce: float = float(cw.get("armor_pierce", 0.85))
	var crit_bonus: float = float(cw.get("crit_bonus", 1.80))
	var pellets: int = maxi(1, int(cw.get("pellets", 1)))
	var intercept_bonus: float = 0.35
	var interrupts_big: bool = false
	var preserves_streak: bool = false
	var proj_col: Color = cw.get("proj_color", Color("#52e068"))
	var accent_col: Color = cw.get("accent_color", Color("#52e068"))
	var sfx: Array = ["FZZZ-POP!", "KA-FIZZ!", "SPLASH!"]

	match c_id:
		"tube_cannon":
			sprite_key = "wep_soda"; reload_t = 0.86; spread = 5.0; splash_px = maxf(splash_px, 78.0)
			sfx = ["FZZZ-BOOM!", "SODA-POP!", "FOAMED!"]
		"tp_sniper":
			sprite_key = "wep_sniper"; reload_t = 0.82; spread = 0.0; interrupts_big = true
			sfx = ["CRACK!", "RAIL-SNAP!", "BULLSEYE!"]
		"band_gatling":
			sprite_key = "wep_gatling"; reload_t = 0.90; spread = 14.0; intercept_bonus = 0.65
			sfx = ["TWANG!", "SNAP!", "ZIP!"]
		"box_shotgun":
			sprite_key = "wep_shield"; reload_t = 0.80; spread = 16.0; pellets = maxi(4, pellets)
			intercept_bonus = 0.65; preserves_streak = true
			sfx = ["KRUNCH!", "FLAK-POW!", "THOOM!"]
		"soaker_lance":
			sprite_key = "wep_soaker"; reload_t = 0.74; spread = 2.5; intercept_bonus = 0.45
			sfx = ["HYDRO-SHOVE!", "SPLSHH!", "SOAKED!"]
		"roman_launcher":
			sprite_key = "wep_roman"; reload_t = 0.86; spread = 12.0; pellets = maxi(3, pellets)
			splash_px = maxf(splash_px, 74.0); interrupts_big = true
			sfx = ["FWOOSH-POP!", "STAR-BOOM!", "KRA-POW!"]

	match p_id:
		"mentos_fizz": splash_px += 18.0
		"jawbreaker_slug":
			armor_pierce = maxf(1.08, armor_pierce)
			crit_bonus += 0.20
		"rubber_swarm": intercept_bonus += 0.45
		"static_zapper": interrupts_big = true
		"hot_sauce": splash_px += 14.0
		"pop_rocks": splash_px += 22.0

	match g_id:
		"tape_wrap": reload_t *= 0.82
		"scope_tube":
			spread *= 0.45
			crit_bonus += 0.25
			interrupts_big = true
		"fizz_tank": splash_px += 18.0
		"walkman_amp": reload_t *= 0.90
		"alarm_bell": reload_t *= 0.76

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
		"splash_m": clampf(splash_px / 32.0, 0.35, 3.8),
		"pellets": pellets,
		"armor_pierce": armor_pierce,
		"crit_bonus": crit_bonus,
		"intercept_bonus_m": intercept_bonus,
		"interrupts_big": interrupts_big,
		"preserves_streak": preserves_streak,
		"auto": true,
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
		t["crit_bonus"] = 1.60
		t["splash_m"] = float(t.get("splash", 0.0))
		t["intercept_bonus_m"] = 0.40
		t["interrupts_big"] = false
		t["preserves_streak"] = false
		if GameState.has_wrist_charm or GameState.has_relic("wrist_slingshot"):
			t["fire_rate"] = maxf(0.08, float(t["fire_rate"]) * 0.86)
		st = t

	if GameState.car_radio_id == "skate_punk":
		st["fire_rate"] = maxf(0.055, float(st["fire_rate"]) * 0.87)
	st["crit_bonus"] = float(st["crit_bonus"]) * _get_crit_passive_mult()

	if hype >= 85.0:
		st["damage"] = roundf(float(st["damage"]) * 1.25)
		st["fire_rate"] = maxf(0.055, float(st["fire_rate"]) * 0.80)
	elif hype >= 50.0:
		st["fire_rate"] = maxf(0.06, float(st["fire_rate"]) * 0.84)
	return st

# ==============================================================================
# INPUT & REAL 3D RAYCAST PHYSICAL PROJECTILE FIRING
# ==============================================================================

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

	if event is InputEventMouseMotion and not autopilot_demo:
		var vp_sz: Vector2 = get_viewport().get_visible_rect().size
		var mp: Vector2 = get_viewport().get_mouse_position()
		mouse_pos = Vector2(clampf(mp.x, 0.0, maxf(W, vp_sz.x)), clampf(mp.y, 0.0, maxf(H, vp_sz.y)))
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
			elif ke.keycode == KEY_F9:
				autopilot_demo = not autopilot_demo
				_add_popup("AUTOPILOT DEMO: %s" % ("ON" if autopilot_demo else "OFF"), CENTER_X, 145.0, 22, Color("#4cc9f0"), false, INK, 0.9)

	elif event is InputEventMouseButton and mode == "PLAYING" and not autopilot_demo:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		var mp2: Vector2 = get_viewport().get_mouse_position()
		mouse_pos = mp2

		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_cycle_weapon_slot(-1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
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
	if pt.y <= 576.0:
		return false
	var has_slot3: bool = not GameState.secondary_weapon.is_empty()
	if has_slot3:
		if pt.x >= 26.0 and pt.x <= 126.0: _swap_slot(1); return true
		elif pt.x >= 134.0 and pt.x <= 234.0: _swap_slot(2); return true
		elif pt.x >= 242.0 and pt.x <= 342.0: _swap_slot(3); return true
		elif pt.x >= 350.0 and pt.x <= 440.0: _throw_grenade(); return true
	else:
		if pt.x >= 36.0 and pt.x <= 148.0: _swap_slot(1); return true
		elif pt.x >= 160.0 and pt.x <= 272.0: _swap_slot(2); return true
		elif pt.x >= 284.0 and pt.x <= 376.0: _throw_grenade(); return true
	return false

func _cycle_weapon_slot(dir: int) -> void:
	var avail: Array[int] = [1]
	if not GameState.crafted_weapon.is_empty(): avail.append(2)
	if not GameState.secondary_weapon.is_empty(): avail.append(3)
	if avail.size() <= 1:
		return
	var cur_idx: int = maxi(0, avail.find(active_slot))
	_swap_slot(avail[posmod(cur_idx + dir, avail.size())])

func _swap_slot(slot: int) -> void:
	if slot == 2 and GameState.crafted_weapon.is_empty():
		AudioSynth.play_empty()
		_add_popup("FORGE PRIMARY 2x4 AT PIT STOP!", 220.0, 548.0, 18, Color("#ff595e"), false, INK, 0.8)
		return
	if slot == 3 and GameState.secondary_weapon.is_empty():
		AudioSynth.play_empty()
		_add_popup("NO BACKUP 2x4 IN SLOT [3]!", 280.0, 548.0, 18, Color("#ffd23f"), false, INK, 0.8)
		return
	if finger_charging:
		_cancel_finger_charge(true)
	active_slot = slot
	reload_timer = 0.0
	var wep: Dictionary = _get_active_weapon()
	if int(ammo_by_slot.get(slot, 0)) <= 0:
		ammo_by_slot[slot] = int(wep["clip_size"])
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
		_add_popup("TACTICAL RELOAD!", CENTER_X, 550.0, 24, Color("#5cf2ff"), false, INK, 0.55)
	elif reload_timer <= 0.0:
		reload_max = float(wep["reload_time"])
		reload_timer = reload_max
		AudioSynth.play_reload(false)

# ---- [RMB] SONIC FINGER-SNAP SHOCKWAVE (3D COUNTER-REFLECT & CLOSE-RANGE PARRY!) ----

func _cancel_finger_charge(silent: bool) -> void:
	if finger_charging and not silent:
		AudioSynth.play_empty()
	finger_charging = false
	finger_charge_timer = 0.0
	finger_charge_pct = 0.0
	finger_charge_ready = false
	finger_charge_count = 0

func _begin_finger_charge() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or rmb_locked:
		return
	if active_slot != 1:
		_swap_slot(1)
	if reload_timer > 0.0:
		return
	var avail: int = int(ammo_by_slot.get(1, 0))
	if avail < 1:
		AudioSynth.play_empty()
		_start_reload(false)
		return
	finger_charging = true
	finger_charge_timer = 0.0
	finger_charge_pct = 0.0
	finger_charge_ready = false
	finger_charge_count = avail

func _release_finger_charge() -> void:
	rmb_locked = false
	if not finger_charging:
		return
	var avail: int = int(ammo_by_slot.get(1, 0))
	# Both quick-tap [RMB] reflex parries AND full-charge [RMB] shockwaves fire cleanly!
	if avail < 1 or duck_amount > 0.35 or stun_timer > 0.0:
		_cancel_finger_charge(false)
		return

	var full_charge: bool = finger_charge_ready
	var power_pct: float = clampf(finger_charge_pct, 0.50, 1.0)
	var n: int = clampi(avail, 1, 12) if full_charge else mini(2, avail)
	var wep: Dictionary = _get_active_weapon()
	var brace_mult: float = 1.20 if (GameState.has_relic("wrist_slingshot") or GameState.has_wrist_charm) else 1.0

	_cancel_finger_charge(true)
	ammo_by_slot[1] = maxi(0, avail - n)
	if int(ammo_by_slot[1]) == 0:
		reload_max = float(wep["reload_time"])
		reload_timer = reload_max

	recoil = 1.25
	muzzle_flash = 0.14
	total_charged_blasts += 1
	AudioSynth.play_charged_boom(maxi(3, n))
	Juice.impact(0.48 if full_charge else 0.28)
	Juice.fov_kick(4.0 if full_charge else 2.4, 0.07, 0.22)

	# Spawn expanding 3D Sonic Shockwave Ring flying out the station-wagon tailgate!
	var aim_3d: Vector3 = _compute_aim_world_3d(mouse_pos, 0.85, false)
	var muzzle_3d: Vector3 = _get_muzzle_world_3d()
	var dir_3d: Vector3 = (aim_3d - muzzle_3d).normalized()
	if dir_3d.z < 0.25:
		dir_3d = Vector3(dir_3d.x, dir_3d.y, 0.85).normalized()

	var shock := CombatProjectile3D.new()
	shock.setup_sonic_shockwave(_world3d.beam_shader, 1.05 + power_pct * 0.65)
	shock.max_life = 0.30 if full_charge else 0.20
	shock.velocity = dir_3d * (54.0 if full_charge else 44.0)
	shock.damage = roundf(float(wep["damage"]) * (1.15 + float(n) * 0.55) * brace_mult)
	_projectiles_root.add_child(shock)
	shock.global_position = muzzle_3d + dir_3d * 0.8
	_projectile_nodes.append(shock)

	# Immediate point-blank parry check right outside the tailgate so last-millisecond parries ALWAYS connect!
	_apply_sonic_shockwave_step(shock, true)

# ---- 3D RAYCAST AIMING + MAGNETISM ONTO 3D VEHICLE SUB-PARTS & ENEMY ROCKETS ----

func _get_muzzle_world_3d() -> Vector3:
	if _cam3d == null:
		return Vector3(-lean_x - 0.38, 1.18, 0.75)
	return _cam3d.global_position + Vector3(-0.34, -0.26, 0.75)

func _dist_ray_to_point(ray_orig: Vector3, ray_dir: Vector3, pt: Vector3) -> float:
	var to_pt: Vector3 = pt - ray_orig
	var t: float = to_pt.dot(ray_dir)
	if t <= 0.8:
		return 999.0
	return (ray_orig + ray_dir * t).distance_to(pt)

func _dist_seg_to_point(a: Vector3, b: Vector3, pt: Vector3) -> float:
	var ab: Vector3 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq <= 0.00001:
		return a.distance_to(pt)
	var t: float = clampf((pt - a).dot(ab) / len_sq, 0.0, 1.0)
	return (a + ab * t).distance_to(pt)

func _compute_aim_world_3d(screen_pt: Vector2, mag_scale: float = 1.0, ground_prefer: bool = false) -> Vector3:
	if _cam3d == null:
		return Vector3(0.0, 1.2, 12.0)
	var ray_orig: Vector3 = _cam3d.project_ray_origin(screen_pt)
	var ray_dir: Vector3 = _cam3d.project_ray_normal(screen_pt)
	if ray_dir.z <= 0.08:
		ray_dir = Vector3(ray_dir.x, ray_dir.y, 0.25).normalized()

	if not ground_prefer:
		var best_score: float = 999.0
		var best_pt: Vector3 = Vector3.ZERO
		var found: bool = false

		# 1. Incoming Enemy Rockets & Rolling Barrels/Logs
		for p in _projectile_nodes:
			if p == null or not p.alive:
				continue
			if p.kind == CombatProjectile3D.Kind.ENEMY_SHOT or p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD:
				var d_p: float = _dist_ray_to_point(ray_orig, ray_dir, p.global_position)
				var lim: float = (1.15 if p.kind == CombatProjectile3D.Kind.ENEMY_SHOT else 1.25) * mag_scale
				if d_p <= lim and d_p < best_score:
					best_score = d_p
					best_pt = p.global_position + p.velocity * 0.06
					found = true

		# 2. Goliath Final Boss Subsystems
		if boss_active and _boss_node != null and float(boss.get("hp", 0.0)) > 0.0:
			var c_ext: float = float(boss.get("crane_ext", 0.0))
			if int(boss.get("phase", 1)) >= 2:
				var core_w: Vector3 = _boss_node.get_core_world(c_ext)
				var dc: float = _dist_ray_to_point(ray_orig, ray_dir, core_w)
				if dc <= 1.25 * mag_scale and dc - 0.25 < best_score:
					best_score = dc - 0.25
					best_pt = core_w
					found = true
			if bool(boss.get("left_arm_alive", false)):
				var law: Vector3 = _boss_node.get_left_arm_world()
				var dl: float = _dist_ray_to_point(ray_orig, ray_dir, law)
				if dl <= 1.20 * mag_scale and dl < best_score:
					best_score = dl
					best_pt = law
					found = true
			if bool(boss.get("right_arm_alive", false)):
				var raw: Vector3 = _boss_node.get_right_arm_world()
				var dr: float = _dist_ray_to_point(ray_orig, ray_dir, raw)
				if dr <= 1.20 * mag_scale and dr < best_score:
					best_score = dr
					best_pt = raw
					found = true
			var cabw: Vector3 = _boss_node.get_cab_world()
			var db: float = _dist_ray_to_point(ray_orig, ray_dir, cabw)
			if not found and db <= 2.2 * mag_scale:
				best_pt = ray_orig + ray_dir * cabw.z
				found = true

		# 3. Pursuing DuelVehicle3D Sub-Zones (Mount, Left Tire, Right Tire, Chassis)
		for v in _vehicle_nodes:
			if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
				continue
			var lead_x: float = -v.lateral_vel * 0.11

			# Weapon Mount
			var mw: Vector3 = v.get_mount_world() + Vector3(lead_x, 0.0, 0.0)
			var dm: float = _dist_ray_to_point(ray_orig, ray_dir, mw)
			if dm <= 0.92 * mag_scale and dm - 0.12 < best_score:
				best_score = dm - 0.12
				best_pt = mw
				found = true

			# Left & Right Tires
			if not v.is_air and not v.is_roadside:
				if not v.left_tire_blown and v.is_semi_flanked_by_lean(lean_x):
					var ltw: Vector3 = v.get_left_tire_world() + Vector3(lead_x, 0.0, 0.0)
					var dlt: float = _dist_ray_to_point(ray_orig, ray_dir, ltw)
					if dlt <= 0.86 * mag_scale and dlt - 0.08 < best_score:
						best_score = dlt - 0.08
						best_pt = ltw
						found = true
				if not v.right_tire_blown and v.is_semi_flanked_by_lean(lean_x):
					var rtw: Vector3 = v.get_right_tire_world() + Vector3(lead_x, 0.0, 0.0)
					var drt: float = _dist_ray_to_point(ray_orig, ray_dir, rtw)
					if drt <= 0.86 * mag_scale and drt - 0.08 < best_score:
						best_score = drt - 0.08
						best_pt = rtw
						found = true

			# Main Chassis
			var cw: Vector3 = v.get_center_world() + Vector3(lead_x, 0.0, 0.0)
			var dcw: float = _dist_ray_to_point(ray_orig, ray_dir, cw)
			if dcw <= v.half_width * 1.05 * mag_scale and dcw + 0.18 < best_score:
				best_score = dcw + 0.18
				var t_plane: float = maxf(2.0, (cw.z - ray_orig.z) / maxf(0.08, ray_dir.z))
				best_pt = (ray_orig + ray_dir * t_plane).lerp(cw, 0.45)
				found = true

		# 4. Destructible 3D Roadside Stands
		if not found and _world3d != null:
			for lm in _world3d.landmarks:
				if bool(lm.get("ambient", false)):
					continue
				var holder: Node3D = lm.get("node", null) as Node3D
				if holder == null or not is_instance_valid(holder):
					continue
				var lmw: Vector3 = holder.global_position + Vector3(0.0, float(lm.get("height_m", 2.4)) * 0.48, 0.0)
				var dlm: float = _dist_ray_to_point(ray_orig, ray_dir, lmw)
				if dlm <= 1.55 * mag_scale and dlm < best_score:
					best_score = dlm
					best_pt = lmw
					found = true

		if found:
			return best_pt

	# Intersect ray with curved 3D highway surface (Z = 5m .. 42m)
	if _world3d != null:
		for step_i in range(18):
			var test_z: float = 5.0 + float(step_i) * 2.2
			var t_z: float = (test_z - ray_orig.z) / maxf(0.08, ray_dir.z)
			if t_z <= 1.0:
				continue
			var pt_z: Vector3 = ray_orig + ray_dir * t_z
			var ry: float = _world3d.get_road_y(test_z)
			if pt_z.y <= ry + 0.35:
				return Vector3(pt_z.x, ry + 0.30, test_z)

	return ray_orig + ray_dir * 26.0

func _handle_fire() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or finger_charging:
		return
	if fire_cooldown > 0.0 or reload_timer > 0.0:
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
	recoil = 0.28 if c_id == "soaker_lance" else 1.0
	muzzle_flash = 0.085

	if bool(wep["is_finger"]):
		AudioSynth.play_finger_pew(GameState.finger_level)
	else:
		AudioSynth.play_weapon_shot(c_id)

	var pellets: int = maxi(1, int(wep["pellets"]))
	var base_dmg: float = float(wep["damage"])
	var pellet_dmg: float = base_dmg
	if pellets >= 4:
		pellet_dmg = roundf(base_dmg * 0.38)
	elif pellets == 3:
		pellet_dmg = roundf(base_dmg * 0.48)
	elif pellets == 2:
		pellet_dmg = roundf(base_dmg * 0.64)

	var muzzle_3d: Vector3 = _get_muzzle_world_3d()
	var is_mortar: bool = (c_id == "tube_cannon")
	var aim_3d: Vector3 = _compute_aim_world_3d(mouse_pos, 1.15 if c_id == "tp_sniper" else 1.0, false)

	var roman_colors: Array[Color] = [Color("#ff477e"), Color("#ffd23f"), Color("#4cc9f0")]

	for pi in range(pellets):
		var spread_deg: float = float(wep["spread"]) * 0.16
		var target_pt: Vector3 = aim_3d
		if pellets > 1:
			var ang: float = (float(pi) / float(pellets)) * TAU + elapsed * 2.7
			var rad_m: float = spread_deg * 0.24 * (0.5 + 0.5 * randf())
			target_pt += Vector3(cos(ang) * rad_m, sin(ang) * rad_m * 0.6, 0.0)
		elif spread_deg > 0.05:
			target_pt += Vector3(randf_range(-spread_deg, spread_deg), randf_range(-spread_deg, spread_deg) * 0.6, 0.0) * 0.14

		_spawn_player_projectile_3d(muzzle_3d, target_pt, wep, pellet_dmg, pi, roman_colors[pi % roman_colors.size()])

		# Dual Finger Guns Lv 3 fires a twin off-hand 3D bolt from the left window corner!
		if bool(wep["is_finger"]) and GameState.finger_level >= 3 and pi == 0:
			var left_muz: Vector3 = muzzle_3d + Vector3(0.68, -0.04, 0.0)
			_spawn_player_projectile_3d(left_muz, target_pt + Vector3(0.08, 0.02, 0.0), wep, roundf(pellet_dmg * 0.55), 1, Color("#ffe047"))

	if c_id == "tp_sniper":
		Juice.impact(0.18)
	elif is_mortar or c_id == "roman_launcher" or c_id == "box_shotgun":
		Juice.impact(0.14)

func _spawn_player_projectile_3d(
	start_3d: Vector3,
	target_3d: Vector3,
	wep: Dictionary,
	pellet_dmg: float,
	pellet_idx: int,
	override_col: Color
) -> void:
	var c_id: String = str(wep["chassis_id"])
	var p_id: String = str(wep["payload_id"])
	var proj := CombatProjectile3D.new()
	proj.kind = CombatProjectile3D.Kind.PLAYER_SHOT
	proj.sub_type = c_id
	proj.payload_id = p_id
	proj.weapon_data = wep
	proj.damage = pellet_dmg
	proj.splash_radius_m = float(wep["splash_m"])

	var tex_key: String = "proj_jawbreaker_slug"
	var spd: float = 64.0
	var grav: float = 0.0
	var size_m: float = 0.42
	var tr_w: float = 0.18
	var tr_life: float = 0.20
	var tr_col: Color = wep.get("beam_color", Color("#5cf2ff"))
	var tint_col: Color = Color.WHITE

	match c_id:
		"finger":
			tex_key = "proj_firework_star"
			spd = 64.0
			size_m = 0.38
			tr_w = 0.17
			tr_life = 0.18
			tr_col = Color("#5cf2ff") if GameState.finger_level == 1 else Color("#ffe047")
			tint_col = tr_col.lightened(0.25)
			proj.hit_radius_m = 0.52
			proj.spin_speed = 14.0
		"tube_cannon":
			tex_key = "proj_fizz_mortar"
			spd = 43.0
			grav = 14.0
			size_m = 0.68
			tr_w = 0.30
			tr_life = 0.30
			tr_col = Color("#52e068")
			proj.hit_radius_m = 0.68
			proj.splash_radius_m = maxf(proj.splash_radius_m, 2.75)
			proj.spin_speed = 9.5
		"tp_sniper":
			tex_key = "proj_jawbreaker_slug"
			spd = 115.0
			size_m = 0.44
			tr_w = 0.22
			tr_life = 0.24
			tr_col = Color("#ffd23f")
			proj.hit_radius_m = 0.56
		"band_gatling":
			tex_key = "proj_jawbreaker_slug"
			spd = 74.0
			size_m = 0.34
			tr_w = 0.13
			tr_life = 0.14
			tr_col = Color("#ff9f1c")
			proj.hit_radius_m = 0.54
		"box_shotgun":
			tex_key = "proj_jawbreaker_slug"
			spd = 68.0
			size_m = 0.36
			tr_w = 0.15
			tr_life = 0.15
			tr_col = Color("#ff8c42")
			proj.hit_radius_m = 0.58
		"soaker_lance":
			tex_key = "proj_hydro_jet_orb"
			spd = 68.0
			grav = 2.5
			size_m = 0.52
			tr_w = 0.26
			tr_life = 0.22
			tr_col = Color("#4cc9f0")
			proj.hit_radius_m = 0.60
		"roman_launcher":
			tex_key = "proj_firework_star"
			spd = 52.0
			grav = 8.5
			size_m = 0.54
			tr_w = 0.24
			tr_life = 0.28
			tr_col = override_col
			tint_col = override_col.lightened(0.25)
			proj.hit_radius_m = 0.62
			proj.splash_radius_m = maxf(proj.splash_radius_m, 2.35)
			proj.corkscrew_amp = 0.22
			proj.corkscrew_phase = float(pellet_idx) * TAU / 3.0
			proj.bounces_left = 2 # Bounces off the 3D highway asphalt in a shower of firework sparks!
			proj.spin_speed = 16.0

	var to_tgt: Vector3 = target_3d - start_3d
	var dist: float = maxf(1.5, to_tgt.length())
	var flight_t: float = dist / spd
	# Ballistic gravity compensation so arcing Fizz Mortars & bouncing Roman Candles hit where you aim!
	var vel: Vector3 = to_tgt / flight_t
	vel.y += 0.5 * grav * flight_t

	proj.velocity = vel
	proj.gravity_y = grav
	proj.max_life = 2.2
	proj.setup_sprite_and_trail(_world3d.cutout_shader, tex_key, size_m, tr_col, tr_w, tr_life, c_id != "tube_cannon", true, tint_col)
	_projectiles_root.add_child(proj)
	proj.global_position = start_3d
	_projectile_nodes.append(proj)

# ---- [G] / [E] REAL 3D HAND-TOSSED THROWABLES ----

func _throw_grenade() -> void:
	if duck_amount > 0.35 or stun_timer > 0.0 or grenade_cooldown > 0.0:
		return
	if GameState.grenades <= 0:
		AudioSynth.play_empty()
		_add_popup("NO THROWABLES! BUY/CRAFT AT PIT STOP", 380.0, 556.0, 18, Color("#ff595e"), false, INK, 0.8)
		return

	GameState.grenades = maxi(0, GameState.grenades - 1)
	GameState.stats_changed.emit()
	grenade_cooldown = 0.48
	total_grenades_thrown += 1
	AudioSynth.play_grenade_throw()

	var t_type: String = GameState.throwable_type if GameState.THROWABLES.has(GameState.throwable_type) else "fizz_bomb"
	var t_info: Dictionary = GameState.THROWABLES[t_type]
	var base_dmg: float = float(t_info.get("dmg", 145.0))
	var start_3d: Vector3 = _get_muzzle_world_3d() + Vector3(0.25, -0.05, 0.2)
	var center_aim: Vector3 = _compute_aim_world_3d(mouse_pos, 1.0, true)
	center_aim.z = clampf(center_aim.z, 6.0, 24.0)
	center_aim.y = _world3d.get_road_y(center_aim.z) + 0.35

	var offsets: Array[float] = [0.0]
	if t_type == "water_cluster":
		offsets = [-2.3, 0.0, 2.3]
	var tex_key: String = "throw_" + t_type

	for i in range(offsets.size()):
		var tgt: Vector3 = center_aim + Vector3(-offsets[i], 0.0, float(i % 2) * 0.6)
		var flight_t: float = 0.52 + float(i) * 0.04
		var grav: float = 19.0
		var vel: Vector3 = (tgt - start_3d) / flight_t
		vel.y += 0.5 * grav * flight_t

		var g_proj := CombatProjectile3D.new()
		g_proj.kind = CombatProjectile3D.Kind.PLAYER_THROWABLE
		g_proj.sub_type = t_type
		g_proj.damage = base_dmg
		g_proj.splash_radius_m = 4.6 if t_type != "water_cluster" else 3.4
		g_proj.hit_radius_m = 0.75
		g_proj.velocity = vel
		g_proj.gravity_y = grav
		g_proj.spin_speed = 13.0
		g_proj.max_life = 1.6
		var tr_col: Color = t_info.get("color", Color("#52e068"))
		g_proj.setup_sprite_and_trail(_world3d.cutout_shader, tex_key, 0.72, tr_col, 0.26, 0.26, false, true)
		_projectiles_root.add_child(g_proj)
		g_proj.global_position = start_3d
		_projectile_nodes.append(g_proj)

# ==============================================================================
# MAIN 3D GAMEPLAY LOOP
# ==============================================================================

func _process(delta: float) -> void:
	var dt: float = minf(0.05, delta)
	elapsed += dt

	if _screen_punch_timer > 0.0:
		_screen_punch_timer = maxf(0.0, _screen_punch_timer - dt)

	if mode == "MILESTONE":
		milestone_timer -= dt
		if milestone_timer <= 0.0:
			_proceed_from_milestone()
		_hud_canvas.queue_redraw()
		return

	if mode != "PLAYING":
		_hud_canvas.queue_redraw()
		return

	# 0. Skilled Autopilot Playtest Driver (when autopilot_demo == true)
	if autopilot_demo:
		_tick_autopilot_demo(dt)

	# 1. Winding S-Curves & Undulating Coastal Hills
	road_scroll += dt * 7.2
	curve_timer -= dt
	var slalom_overdrive: bool = boss_active and int(boss.get("phase", 1)) == 3
	if curve_timer <= 0.0:
		curve_timer = randf_range(1.6, 2.8) if slalom_overdrive else randf_range(2.6, 4.6)
		if randf() < 0.78:
			last_curve_sign = -last_curve_sign
		var mag: float = randf_range(0.75, 1.15) if slalom_overdrive else randf_range(0.38, 0.92)
		if _is_golden_gate_crossing():
			mag *= 0.42
		target_curve = clampf(last_curve_sign * mag * curve_mult, -1.25, 1.25)

	var curve_spring: float = (target_curve - road_curve) * (2.6 if slalom_overdrive else 1.65)
	road_curve_vel += (curve_spring - road_curve_vel * 2.4) * dt
	road_curve = clampf(road_curve + road_curve_vel * dt * 2.2, -1.25, 1.25)

	hill_timer -= dt
	if hill_timer <= 0.0:
		hill_timer = randf_range(2.5, 4.6)
		var hill_amp: float = 3.5 if _is_golden_gate_crossing() else 8.5
		target_hill = clampf(randf_range(-hill_amp, hill_amp) * minf(1.2, curve_mult), -9.5, 9.5)
	road_hill = lerpf(road_hill, target_hill, minf(1.0, dt * 1.25))

	# 2. Station-Wagon Suspension Expansion Joints & Pine-Tree Air-Freshener Pendulum
	bump_timer -= dt
	if bump_timer <= 0.0:
		bump_timer = randf_range(1.55, 1.95)
		bump_vel -= 56.0
		tree_vel += randf_range(-1.1, 1.1)
		MusicEngine.trigger_expansion_joint()
	bump_vel += (-140.0 * bump_y - 14.0 * bump_vel) * dt
	bump_y += bump_vel * dt

	var centrifugal: float = road_curve * 7.6 + road_curve_vel * 3.2 - lean_x * 1.6
	tree_vel += (-21.0 * tree_angle - 3.5 * tree_vel + centrifugal) * dt
	tree_angle = clampf(tree_angle + tree_vel * dt, -0.68, 0.68)

	# 3. Cyber-Dino Tamagotchi Relic: Auto-repairs +1 Gun-Tape every 18s
	if GameState.has_relic("dino_tamagotchi"):
		tamagotchi_timer -= dt
		if tamagotchi_timer <= 0.0:
			tamagotchi_timer = 18.0
			_trigger_tamagotchi_repair()

	# 4. Ducking, Camera3D & Timers
	var duck_target: float = 1.0 if duck_held else 0.0
	duck_amount = lerpf(duck_amount, duck_target, 1.0 - exp(-16.0 * dt))
	MusicEngine.set_duck_muffle(duck_amount)
	duck_hold_time = (duck_hold_time + dt) if duck_held else 0.0

	_update_camera_3d(dt)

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
	global_shot_cooldown = maxf(0.0, global_shot_cooldown - dt)
	if not intro_banner.is_empty() and float(intro_banner.get("timer", 0.0)) > 0.0:
		intro_banner["timer"] = float(intro_banner["timer"]) - dt

	# 5. [RMB] Sonic Finger-Snap Charge
	if finger_charging:
		var has_brace: bool = GameState.has_relic("wrist_slingshot") or GameState.has_wrist_charm
		var arm_time: float = 0.36 * (0.65 if has_brace else 1.0) * (0.82 if hype >= 85.0 else 1.0)
		finger_charge_timer += dt
		finger_charge_pct = minf(1.0, finger_charge_timer / maxf(0.16, arm_time))
		finger_charge_count = int(ammo_by_slot.get(1, 0))
		if not finger_charge_ready and finger_charge_timer >= arm_time:
			finger_charge_ready = true
			AudioSynth.play_charge_ready()

	# 6. Reload & Auto-fire
	if reload_timer > 0.0:
		reload_timer -= dt
		if reload_timer <= 0.0:
			reload_timer = 0.0
			ammo_by_slot[active_slot] = int(_get_active_weapon()["clip_size"])

	if lmb_held and not finger_charging:
		_handle_fire()

	# 7. Re-Anchored Hype Decay (rewarding crits, tire blowouts, reflects, interrupts & perfect ducks!)
	time_since_kill += dt
	var hype_drain: float = 2.4
	if time_since_kill > 3.2:
		hype_drain += 3.2
	if duck_amount > 0.4 and duck_hold_time > 0.55:
		hype_drain += 8.5
	if GameState.has_relic("walkman_headphones"):
		hype_drain *= 0.60
	hype = maxf(0.0, hype - hype_drain * dt)
	MusicEngine.set_mode("HIGHWAY_%d" % leg_index, leg_index, hype >= 85.0)

	# 8. Leg Progression, Theme Updates & Final Boss Trigger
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

	_sync_world_theme()
	_world3d.update_world(dt, road_curve, road_hill, ROAD_SPEED_MPS, lean_x)
	_update_landmark_odometer()

	# 9. Roadside Landmarks, Redwood Trunks & Vehicle Duel Director
	if _is_redwood_forest():
		redwood_pillar_timer -= dt
		if redwood_pillar_timer <= 0.0:
			redwood_pillar_timer = 0.36
			_spawn_redwood_pillars()

	scenery_spawn_timer -= dt
	if scenery_spawn_timer <= 0.0:
		scenery_spawn_timer = randf_range(0.65, 1.15)
		_spawn_scenery()

	var beat_cur: Dictionary = _get_current_beat()
	if boss_defeated_anim <= 0.0:
		enemy_spawn_timer -= dt
		if enemy_spawn_timer <= 0.0:
			enemy_spawn_timer = float(beat_cur["spawn_rate"]) * randf_range(0.82, 1.15)
			_spawn_enemy()

	# 10. Tick 3D Goliath Boss, 3D Duelist Vehicles, Car-on-Car Sideswipes & 3D Projectiles!
	_tick_goliath_boss(dt)
	_tick_duel_vehicles(dt, beat_cur)
	_check_car_on_car_sideswipes()
	_tick_projectiles_and_hazards(dt)
	_tick_stink_clouds_3d(dt)
	_tick_popups_2d(dt)
	_update_hover_part_indicator()
	_sync_all_arrays()

	_hud_canvas.queue_redraw()

# ==============================================================================
# DUELIST VEHICLE SPAWNING, SABOTAGE, ATTACKS, TIRE BLOWOUTS & SIDESWIPE CRASHES
# ==============================================================================

func _get_current_beat() -> Dictionary:
	var leg: Dictionary = LEG_TRACKS[leg_index % LEG_TRACKS.size()]
	var beats: Array = leg["beats"]
	return beats[clampi(beat_index, 0, beats.size() - 1)]

func _count_live_duelists() -> int:
	var cnt: int = 0
	for v in _vehicle_nodes:
		if v != null and v.state != DuelVehicle3D.DuelState.WRECKING and not v.is_roadside:
			cnt += 1
	return cnt

func _find_free_lane(is_air: bool, exclude_id: int = -1) -> int:
	var lanes: Array[float] = HighwayWorld3D.AIR_OFFSETS_M if is_air else HighwayWorld3D.LANE_OFFSETS_M
	var occ: Dictionary = {}
	for v in _vehicle_nodes:
		if v == null or v.vehicle_id == exclude_id or v.is_roadside or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		if v.is_air == is_air:
			occ[v.lane_idx] = true
			if v.pending_lane_idx >= 0:
				occ[v.pending_lane_idx] = true
	var free: Array[int] = []
	for i in range(lanes.size()):
		if not occ.has(i):
			free.append(i)
	if free.is_empty():
		return randi() % lanes.size()
	return free[randi() % free.size()]

func _spawn_enemy(forced_type: String = "", opts: Dictionary = {}) -> void:
	if boss_active and forced_type.is_empty():
		if _count_live_duelists() >= 1 or int(boss.get("phase", 1)) == 1:
			return

	var beat: Dictionary = _get_current_beat()
	var max_allowed: int = mini(2, int(beat.get("max_enemies", 2)))
	if forced_type.is_empty() and _count_live_duelists() >= max_allowed:
		return

	var etype: String = forced_type
	if etype.is_empty():
		var pool: Array = beat["pool"]
		etype = str(pool[randi() % pool.size()])

	if etype == "roadside_turret":
		if _is_bixby_crossing() or _is_golden_gate_crossing():
			etype = "sedan" if leg_index == 0 else "police"
		else:
			etype = "taco_turret" if (leg_index == 0 and route_theme == "mojave_canyon") else ("logging_tower" if leg_index == 2 else "pelican_perch")

	if forced_type.is_empty():
		var heavy_cnt: int = 0
		for v in _vehicle_nodes:
			if v != null and v.state != DuelVehicle3D.DuelState.WRECKING and (v.vehicle_type == "semi" or v.vehicle_type == "chopper"):
				heavy_cnt += 1
		if (etype == "semi" or etype == "chopper") and heavy_cnt >= 1:
			etype = "police" if leg_index >= 1 else "sedan"

	var is_air: bool = (etype == "chopper")
	var lane_idx: int = int(opts["lane_idx"]) if opts.has("lane_idx") else _find_free_lane(is_air)
	var side: float = float(opts.get("side", 1.0 if (route_theme == "big_sur_bixby" or randf() >= 0.5) else -1.0))
	var start_z: float = float(opts.get("z_m", -1.0))

	var dv := DuelVehicle3D.new()
	dv.name = "DuelVehicle_%s_%d" % [etype, next_id]
	_vehicles_root.add_child(dv)
	dv.setup_vehicle(next_id, etype, lane_idx, leg_index, _world3d.cutout_shader, _world3d.beam_shader, start_z, side)
	next_id += 1

	if etype == "police":
		AudioSynth.play_siren()
	elif etype == "semi":
		AudioSynth.play_semi_horn()

	# Position immediately in 3D world so frame-0 projections are exact
	dv.global_position = _world3d.get_road_point(dv.z_m, dv.current_lat_m, dv.altitude_m if dv.is_air else 0.0)
	dv._update_projected_coords(_cam3d)
	_vehicle_nodes.append(dv)

	# Apply Parking-Lot Sabotage to the first spawned ground rival vehicle!
	if not _pending_sabotage.is_empty() and not dv.is_air and not dv.is_roadside:
		var sab: Dictionary = _pending_sabotage.duplicate()
		_pending_sabotage.clear()
		dv.z_m = minf(dv.z_m, 12.5)
		dv.global_position = _world3d.get_road_point(dv.z_m, dv.current_lat_m, 0.0)
		dv._update_projected_coords(_cam3d)
		dv.hp = roundf(dv.hp * 0.72)
		dv.jam_timer = 3.5
		_trigger_vehicle_tire_blowout(dv, true, true)
		dv._update_projected_coords(_cam3d)
		AudioSynth.play_sabotage()
		intro_banner = {
			"tag": "SABOTAGED!",
			"title": "RIVAL TIRE BLOWN & TURRET JAMMED (-28% HP)!",
			"tip": "Your parking-lot sabotage crippled their opening ambush!",
			"accent": Color("#52e068"),
			"timer": 4.0
		}

func _advance_beat(new_idx: int) -> void:
	var leg: Dictionary = LEG_TRACKS[leg_index % LEG_TRACKS.size()]
	var beats: Array = leg["beats"]
	if new_idx < 0 or new_idx >= beats.size():
		return
	beat_index = new_idx
	var beat: Dictionary = beats[new_idx]
	current_beat_label = str(beat["label"])
	if beat.has("banner") and _pending_sabotage.is_empty():
		var b: Dictionary = (beat["banner"] as Dictionary).duplicate()
		b["timer"] = 3.8
		intro_banner = b
		AudioSynth.play_craft()
	var guar: Array = beat.get("guaranteed", [])
	for g_var in guar:
		var g: Dictionary = g_var
		if _count_live_duelists() < 2:
			_spawn_enemy(str(g["type"]), g)

func _tick_duel_vehicles(dt: float, beat_cur: Dictionary) -> void:
	var active_telegraphs: int = 0
	var any_big_charging: bool = boss_active and float(boss.get("big_charge", 0.0)) > 0.0
	for v in _vehicle_nodes:
		if v != null and v.state in [DuelVehicle3D.DuelState.TELEGRAPHING, DuelVehicle3D.DuelState.ATTACKING]:
			active_telegraphs += 1
			if v.is_big_attack:
				any_big_charging = true

	var claimed: int = 0
	for i in range(_vehicle_nodes.size() - 1, -1, -1):
		var v: DuelVehicle3D = _vehicle_nodes[i]
		if v == null or not is_instance_valid(v):
			_vehicle_nodes.remove_at(i)
			continue

		var evt: Dictionary = v.tick_duelist(dt, elapsed, _world3d, _cam3d, ROAD_SPEED_MPS)

		if evt.has("despawn") or evt.has("wreck_done"):
			v.queue_free()
			_vehicle_nodes.remove_at(i)
			continue

		if evt.has("wreck_puff"):
			var puff_pos: Vector3 = evt["wreck_puff"]
			_world3d.spawn_comic_explosion_billboard(puff_pos + Vector3(randf_range(-0.6, 0.6), randf_range(-0.3, 0.5), 0.0), 1.9, Color(1.0, 0.85, 0.45), 0.30)

		if evt.has("burn_tick") and v.state != DuelVehicle3D.DuelState.WRECKING:
			_damage_duel_vehicle(v, float(evt["burn_tick"]), v.get_center_world(), false, false, Color("#ff7b00"))
			if v.state == DuelVehicle3D.DuelState.WRECKING:
				continue

		if evt.has("request_lane_change"):
			var new_lane: int = _find_free_lane(v.is_air, v.vehicle_id)
			var lanes_arr: Array[float] = HighwayWorld3D.AIR_OFFSETS_M if v.is_air else HighwayWorld3D.LANE_OFFSETS_M
			v.queue_lane_change(new_lane, lanes_arr)

		if evt.has("ready_to_attack"):
			var enemy_proj_cnt: int = _count_enemy_projectiles()
			if (active_telegraphs + claimed) < int(beat_cur["attack_tokens"]) and enemy_proj_cnt < int(beat_cur["max_proj"]) and global_shot_cooldown <= 0.0:
				_choose_and_start_vehicle_attack(v, any_big_charging)
				claimed += 1
				if v.is_big_attack:
					any_big_charging = true

		if evt.has("bumper_ram_impact"):
			_resolve_bumper_ram_impact(v)
		if evt.has("spotlight_resolve"):
			_resolve_police_spotlight(v, float(evt["spotlight_resolve"]))
		if evt.has("big_hit_resolve"):
			global_shot_cooldown = maxf(global_shot_cooldown, float(beat_cur["stagger"]))
			_resolve_incoming_hit(true)
		if evt.has("fire_attack"):
			global_shot_cooldown = maxf(global_shot_cooldown, float(beat_cur["stagger"]) * 0.65)
			_execute_vehicle_fire_attack(v, str(evt["fire_attack"]), int(evt.get("burst_idx", 0)))

func _choose_and_start_vehicle_attack(v: DuelVehicle3D, any_big_charging: bool) -> void:
	var use_alt: bool = (v.attack_toggle % 2 == 1)
	match v.vehicle_type:
		"sedan":
			if not use_alt and v.z_m <= 13.0:
				AudioSynth.play_horn(false)
				v.begin_telegraph("bumper_ram", 1.05, false)
				_add_popup("BUMPER-RAM! LEAN [A/D]!", v.sync_dict["sx"], float(v.sync_dict["sy"]) - 56.0, 20, Color("#ffe047"), false, INK, 0.75)
			else:
				v.begin_telegraph("roof_burst", 0.85, false)
		"minivan":
			if not use_alt:
				v.begin_telegraph("twin_rockets", 0.95, false)
			else:
				v.begin_telegraph("barrel_drop", 0.80, false)
		"police":
			if not use_alt:
				AudioSynth.play_siren()
				v.begin_telegraph("sonic_rings", 1.00, false)
			else:
				var side: float = 1.0 if lean_x >= 0.0 else -1.0
				AudioSynth.play_siren()
				v.begin_telegraph("spotlight_cone", 1.25, false, side)
				var dir_hint: String = "LEFT [A]" if side > 0.0 else "RIGHT [D]"
				_add_popup("SPOTLIGHT! LEAN %s!" % dir_hint, CENTER_X + side * 190.0, 148.0, 21, Color("#4cc9f0"), false, INK, 0.85)
		"semi":
			if not use_alt and not any_big_charging:
				AudioSynth.play_semi_horn()
				AudioSynth.play_big_warning()
				v.begin_telegraph("air_horn_blast", 1.50, true)
			else:
				v.begin_telegraph("barrel_and_slug", 0.95, false)
		"chopper":
			if use_alt and not any_big_charging:
				AudioSynth.play_big_warning()
				v.begin_telegraph("search_beam", 1.45, true)
			else:
				v.begin_telegraph("flare_volley", 0.90, false)

func _resolve_bumper_ram_impact(v: DuelVehicle3D) -> void:
	# Did the player physically dodge by Leaning A/D across the backseat?
	var player_lat_equiv: float = lean_x * 2.15
	if absf(player_lat_equiv - v.current_lat_m) > 1.50:
		total_dodges += 1
		_add_hype(16.0)
		AudioSynth.play_duck(false)
		Juice.fov_kick(3.5, 0.07, 0.22)
		_add_popup("RAM WHIFFED!! +16 HYPE", CENTER_X, 154.0, 26, Color("#52e068"), true, INK, 0.80)
		return
	Juice.impact(0.62)
	_resolve_incoming_hit(false, true)

func _resolve_police_spotlight(v: DuelVehicle3D, spot_side: float) -> void:
	# Dodged if player leaned to the opposite half of the backseat OR ducked behind the vinyl seat!
	if duck_amount > 0.55 or (signf(lean_x) != signf(spot_side) and absf(lean_x) >= 0.45) or (spot_side > 0.0 and lean_x < -0.25) or (spot_side < 0.0 and lean_x > 0.25):
		total_dodges += 1
		_add_hype(16.0)
		AudioSynth.play_duck(false)
		Juice.fov_kick(3.2, 0.07, 0.20)
		_add_popup("SLIPPED SPOTLIGHT! +16 HYPE", CENTER_X, 154.0, 25, Color("#4cc9f0"), true, INK, 0.80)
		return
	_resolve_incoming_hit(false, true)

func _execute_vehicle_fire_attack(v: DuelVehicle3D, attack_id: String, burst_idx: int) -> void:
	var orig: Vector3 = v.get_mount_world()
	match attack_id:
		"roof_burst":
			var spread_lat: float = float(burst_idx - 1) * 0.65
			_spawn_enemy_projectile_3d(orig, lean_x + spread_lat, "canister", v.vehicle_id, 18.5, 6.5)
		"twin_rockets":
			_spawn_enemy_projectile_3d(orig + Vector3(0.45, 0.0, 0.0), lean_x - 0.55, "rocket", v.vehicle_id, 19.5, 2.5)
			_spawn_enemy_projectile_3d(orig + Vector3(-0.45, 0.0, 0.0), lean_x + 0.55, "rocket", v.vehicle_id, 19.5, 2.5)
		"barrel_drop":
			_spawn_rolling_hazard_3d("oil_barrel", v.current_lat_m, lean_x * 1.9, v.z_m - 0.6)
		"sonic_rings":
			AudioSynth.play_siren()
			_spawn_enemy_projectile_3d(orig, lean_x + float(burst_idx) * 0.35, "siren", v.vehicle_id, 22.0, 0.0)
		"barrel_and_slug":
			_spawn_rolling_hazard_3d("oil_barrel", v.current_lat_m, lean_x * 1.8, v.z_m - 0.8)
			_spawn_enemy_projectile_3d(orig, lean_x, "rocket", v.vehicle_id, 18.0, 2.0)
		"flare_volley":
			for fi in [-1, 0, 1]:
				_spawn_enemy_projectile_3d(orig, lean_x + float(fi) * 0.95, "flare", v.vehicle_id, 19.0, 1.5)
		"turret_lob":
			_spawn_enemy_projectile_3d(orig, lean_x, "canister", v.vehicle_id, 17.5, 8.5)

func _spawn_enemy_projectile_3d(
	orig: Vector3,
	aim_lat_m: float,
	p_kind: String,
	owner_vid: int,
	speed_mps: float,
	grav: float
) -> void:
	if p_kind != "siren":
		AudioSynth.play_grenade_throw()

	var tgt := Vector3(-clampf(aim_lat_m, -1.55, 1.55), 1.32, 0.85)
	var dist: float = maxf(2.0, orig.distance_to(tgt))
	var flight_t: float = dist / maxf(6.0, speed_mps)
	var vel: Vector3 = (tgt - orig) / flight_t
	vel.y += 0.5 * grav * flight_t

	var ep := CombatProjectile3D.new()
	ep.kind = CombatProjectile3D.Kind.ENEMY_SHOT
	ep.sub_type = p_kind
	ep.owner_vehicle_id = owner_vid
	ep.damage = 46.0
	ep.velocity = vel
	ep.gravity_y = grav
	ep.hit_radius_m = 0.62
	ep.max_life = 3.2

	var tex_key: String = "prop_rocket"
	var tr_col := Color("#ff595e")
	var tint := Color.WHITE
	var sz: float = 0.62
	if p_kind == "flare":
		tex_key = "proj_firework_star"
		tr_col = Color("#ff9f1c")
		ep.spin_speed = 14.0
		sz = 0.54
	elif p_kind == "siren":
		tex_key = "proj_hydro_jet_orb"
		tr_col = Color("#3a86ff")
		tint = Color(1.0, 0.45, 0.55)
		ep.spin_speed = 16.0
		sz = 0.56
	elif p_kind == "saw_disc":
		tex_key = "debris_wheel_tire"
		tr_col = Color("#ffd23f")
		ep.spin_speed = 24.0
		sz = 0.68

	ep.setup_sprite_and_trail(_world3d.cutout_shader, tex_key, sz, tr_col, 0.24, 0.28, true, true, tint)
	_projectiles_root.add_child(ep)
	ep.global_position = orig
	_projectile_nodes.append(ep)

func _spawn_rolling_hazard_3d(h_type: String, start_lat: float, aim_lat: float, start_z: float) -> void:
	var hz := CombatProjectile3D.new()
	hz.kind = CombatProjectile3D.Kind.ROLLING_HAZARD
	hz.sub_type = h_type # "oil_barrel" or "redwood_log"
	hz.current_lat_m = start_lat
	hz.target_lat_m = clampf(aim_lat, -3.6, 3.6)
	hz.current_z_m = maxf(6.5, start_z)
	hz.hazard_forward_speed_mps = 8.4 if h_type == "redwood_log" else 7.8
	hz.hp = 42.0 if h_type == "redwood_log" else 34.0
	hz.max_hp = hz.hp
	hz.hit_radius_m = 0.85 if h_type == "redwood_log" else 0.72
	hz.max_life = 4.5

	var tex_key: String = "hwy_rolling_log" if h_type == "redwood_log" else "hazard_oil_barrel"
	var sz: float = 1.18 if h_type == "redwood_log" else 0.96
	var tr_col := Color(0.32, 0.24, 0.16, 0.55) if h_type == "redwood_log" else Color(0.18, 0.16, 0.16, 0.55)
	hz.setup_sprite_and_trail(_world3d.cutout_shader, tex_key, sz, tr_col, 0.30, 0.35, false, true)
	_projectiles_root.add_child(hz)
	hz.global_position = _world3d.get_road_point(hz.current_z_m, hz.current_lat_m, 0.5)
	_projectile_nodes.append(hz)

func _spawn_3d_debris(world_pos: Vector3, tex_key: String, lat_kick: float = 0.0) -> void:
	var deb := CombatProjectile3D.new()
	deb.kind = CombatProjectile3D.Kind.DEBRIS
	deb.sub_type = tex_key
	var vx: float = -lat_kick if absf(lat_kick) > 0.2 else randf_range(-5.5, 5.5)
	# Flies up, bounces twice on the 3D asphalt, and tumbles toward/past the camera or down +Z!
	var vz: float = randf_range(-6.5, 9.0)
	deb.velocity = Vector3(vx, randf_range(5.2, 8.6), vz)
	deb.gravity_y = 20.0
	deb.bounces_left = 2
	deb.bounce_damping = 0.62
	deb.spin_speed = randf_range(-18.0, 18.0)
	deb.max_life = 1.45
	var sz: float = 0.82 if tex_key == "debris_wheel_tire" else 0.76
	deb.setup_sprite_and_trail(_world3d.cutout_shader, tex_key, sz, Color(0.22, 0.20, 0.19, 0.55), 0.20, 0.25, false, true)
	_projectiles_root.add_child(deb)
	deb.global_position = world_pos
	_projectile_nodes.append(deb)

# ---- TIRE BLOWOUTS, WEAPON MOUNT SHATTERS & CAR-ON-CAR SIDESWIPE CRASHES ----

func _trigger_vehicle_tire_blowout(v: DuelVehicle3D, is_left: bool, from_sabotage: bool = false) -> void:
	if is_left:
		if v.left_tire_blown:
			return
		v.left_tire_blown = true
		v.left_tire_hp = 0.0
		if v.left_rim_sparks != null: v.left_rim_sparks.emitting = true
		if v.left_skid_trail != null: v.left_skid_trail.emitting = true
	else:
		if v.right_tire_blown:
			return
		v.right_tire_blown = true
		v.right_tire_hp = 0.0
		if v.right_rim_sparks != null: v.right_rim_sparks.emitting = true
		if v.right_skid_trail != null: v.right_skid_trail.emitting = true

	var tire_w: Vector3 = v.get_left_tire_world() if is_left else v.get_right_tire_world()
	AudioSynth.play_tire_blowout()
	Juice.impact(0.55)
	_world3d.spawn_burst_particles_3d(tire_w, Color("#ff9f1c"), 18, 4.5, 11.5, 0.42, 0.22)
	_spawn_3d_debris(tire_w, "debris_wheel_tire", -5.5 if is_left else 5.5)

	# Violent sideways fishtail across lanes (steering straight toward neighboring cars for a Sideswipe Crash!)
	var fishtail_dir: float = -1.0 if is_left else 1.0
	for other in _vehicle_nodes:
		if other != null and other != v and other.state != DuelVehicle3D.DuelState.WRECKING and not other.is_air and not other.is_roadside:
			if absf(other.z_m - v.z_m) < 4.5:
				fishtail_dir = signf(other.current_lat_m - v.current_lat_m)
				break

	v.lateral_vel = fishtail_dir * 9.6
	if v.state == DuelVehicle3D.DuelState.ATTACKING and v.active_attack == "bumper_ram":
		v.cancel_telegraph(1.8)

	if not from_sabotage:
		_add_hype(20.0)
		var sp: Vector2 = _cam3d.unproject_position(tire_w) if not _cam3d.is_position_behind(tire_w) else Vector2(CENTER_X, 380.0)
		_add_popup("TIRE BLOWN!! +20 HYPE", sp.x, sp.y - 24.0, 26, Color("#ffd23f"), true, Color("#ff595e"), 0.85)
		_damage_duel_vehicle(v, 28.0, tire_w, true, true)

func _trigger_weapon_mount_shatter(v: DuelVehicle3D) -> void:
	v.mount_shattered = true
	v.mount_hp = v.mount_max * 0.65
	var mw: Vector3 = v.get_mount_world()
	var was_minivan_rockets: bool = (v.vehicle_type == "minivan" and v.active_attack == "twin_rockets")
	v.cancel_telegraph(2.6)

	AudioSynth.play_crit_ping()
	AudioSynth.play_part_clatter()
	Juice.impact(0.52)
	_spawn_3d_debris(mw, "debris_turret_scrap")
	_world3d.spawn_comic_explosion_billboard(mw, 1.85, Color("#ffd23f"), 0.28)
	_world3d.spawn_burst_particles_3d(mw, Color("#5cf2ff"), 18, 4.0, 11.0, 0.40, 0.22, -12.0, true)

	_add_hype(22.0)
	var sp: Vector2 = _cam3d.unproject_position(mw) if not _cam3d.is_position_behind(mw) else Vector2(CENTER_X, 310.0)
	if was_minivan_rockets:
		_add_popup("VAN ROCKETS DETONATED!! +22 HYPE", sp.x, sp.y - 28.0, 27, Color("#ffd23f"), true, Color("#e63946"), 0.95)
		_damage_duel_vehicle(v, 135.0, mw, true, true)
	else:
		_add_popup("WEAPON SHATTERED!! +22 HYPE", sp.x, sp.y - 28.0, 26, Color("#5cf2ff"), true, INK, 0.90)
		_damage_duel_vehicle(v, 68.0, mw, true, true)

func _check_car_on_car_sideswipes() -> void:
	var n: int = _vehicle_nodes.size()
	if n < 2:
		return
	for i in range(n):
		var a: DuelVehicle3D = _vehicle_nodes[i]
		if a == null or a.is_air or a.is_roadside or a.state == DuelVehicle3D.DuelState.WRECKING or a.sideswipe_cd > 0.0:
			continue
		for j in range(i + 1, n):
			var b: DuelVehicle3D = _vehicle_nodes[j]
			if b == null or b.is_air or b.is_roadside or b.state == DuelVehicle3D.DuelState.WRECKING or b.sideswipe_cd > 0.0:
				continue
			if absf(a.z_m - b.z_m) <= 2.85 and absf(a.current_lat_m - b.current_lat_m) <= (a.half_width + b.half_width) * 0.88:
				# MASSIVE CAR-ON-CAR SIDESWIPE CRASH!!
				a.sideswipe_cd = 1.15
				b.sideswipe_cd = 1.15
				total_sideswipes += 1

				var dir_ab: float = -1.0 if a.current_lat_m <= b.current_lat_m else 1.0
				a.lateral_vel = dir_ab * 8.8
				b.lateral_vel = -dir_ab * 8.8
				a.cancel_telegraph(1.4)
				b.cancel_telegraph(1.4)

				var mid_w: Vector3 = (a.get_center_world() + b.get_center_world()) * 0.5
				AudioSynth.play_car_sideswipe()
				Juice.impact(0.78)
				Juice.fov_kick(5.2, 0.08, 0.28)
				_world3d.spawn_comic_explosion_billboard(mid_w, 2.7, Color("#ffd23f"), 0.36)
				_world3d.spawn_burst_particles_3d(mid_w, Color("#ff9f1c"), 26, 5.0, 14.0, 0.48, 0.26, -14.0, true)
				_spawn_3d_debris(mid_w, "debris_turret_scrap", dir_ab * 5.0)
				_spawn_3d_debris(mid_w, "debris_turret_scrap", -dir_ab * 5.0)

				_add_hype(30.0)
				var sp: Vector2 = _cam3d.unproject_position(mid_w) if not _cam3d.is_position_behind(mid_w) else Vector2(CENTER_X, 340.0)
				_add_popup("SIDESWIPE CRASH!! +30 HYPE", sp.x, sp.y - 34.0, 31, Color("#ffd23f"), true, Color("#e63946"), 1.05)

				_damage_duel_vehicle(a, 185.0, mid_w, true, true)
				_damage_duel_vehicle(b, 185.0, mid_w, true, true)

func _damage_duel_vehicle(
	v: DuelVehicle3D,
	dmg: float,
	hit_w: Vector3,
	is_crit: bool,
	silent_audio: bool = false,
	fx_col: Color = Color("#ffd23f")
) -> void:
	if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
		return
	var final_dmg: float = roundf(dmg * (1.30 if v.sap_timer > 0.0 else 1.0))
	v.hp = maxf(0.0, v.hp - final_dmg)
	v.hit_flash = 1.0

	if v.hp <= 0.0:
		_wreck_duel_vehicle(v, hit_w)
	elif not silent_audio:
		if is_crit:
			AudioSynth.play_crit_ping()
			_add_hype(5.0)
		else:
			AudioSynth.play_hit_confirm()
		_world3d.spawn_burst_particles_3d(hit_w, fx_col, 7, 3.0, 8.0, 0.26, 0.18)

func _wreck_duel_vehicle(v: DuelVehicle3D, hit_w: Vector3) -> void:
	if v.state == DuelVehicle3D.DuelState.WRECKING:
		return
	var push_dir: float = 1.0 if v.current_lat_m >= 0.0 else -1.0
	v.begin_wreck(push_dir)

	total_kills += 1
	GameState.run_kills += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	streak_pop = 1.0

	var is_heavy: bool = (v.vehicle_type == "semi" or v.vehicle_type == "chopper")
	var loot_lbl: String = _roll_enemy_loot(v.vehicle_type)
	_add_hype(24.0 if is_heavy else 15.0)

	AudioSynth.play_enemy_explode(is_heavy)
	Juice.impact(0.68 if is_heavy else 0.44)
	tree_vel += randf_range(-8.0, 8.0)

	_world3d.spawn_comic_explosion_billboard(hit_w, 2.8 if is_heavy else 2.2, Color.WHITE, 0.36)
	_world3d.spawn_burst_particles_3d(hit_w, Color("#ff7b29"), 24 if is_heavy else 16, 4.5, 13.0, 0.50, 0.28)
	_spawn_3d_debris(v.get_center_world(), "debris_turret_scrap", push_dir * 6.0)
	if not v.is_air and not v.is_roadside:
		_spawn_3d_debris(v.get_center_world(), "debris_wheel_tire", -push_dir * 5.0)

	var sp: Vector2 = _cam3d.unproject_position(hit_w) if not _cam3d.is_position_behind(hit_w) else Vector2(CENTER_X, 340.0)
	var prefix: String = "WRECKED!" if not is_heavy else "MEGA-WRECK!!"
	var txt: String = (prefix + " " + loot_lbl) if not loot_lbl.is_empty() else prefix
	_add_popup(txt, sp.x, sp.y - 26.0, 29 if is_heavy else 25, Color.WHITE, true, Color("#ff7b29"), 0.90)

# ==============================================================================
# 3D PROJECTILE & ROLLING HAZARD COLLISION STEPPING
# ==============================================================================

func _count_enemy_projectiles() -> int:
	var c: int = 0
	for p in _projectile_nodes:
		if p != null and p.alive and p.kind == CombatProjectile3D.Kind.ENEMY_SHOT:
			c += 1
	return c

func _tick_projectiles_and_hazards(dt: float) -> void:
	for i in range(_projectile_nodes.size() - 1, -1, -1):
		var p: CombatProjectile3D = _projectile_nodes[i]
		if p == null or not is_instance_valid(p):
			_projectile_nodes.remove_at(i)
			continue

		var prev_pos: Vector3 = p.global_position
		var touched_road: bool = p.step_motion(dt, _world3d)

		if p.kind == CombatProjectile3D.Kind.SONIC_SHOCKWAVE:
			_apply_sonic_shockwave_step(p, false)
		elif p.kind == CombatProjectile3D.Kind.PLAYER_SHOT:
			if touched_road:
				if p.sub_type == "roman_launcher":
					# Roman-Candle star bounces off the 3D asphalt in a shower of sparks!
					_world3d.spawn_burst_particles_3d(p.global_position, Color("#ff477e"), 8, 2.5, 7.0, 0.25, 0.18, -12.0, true)
				elif p.sub_type == "tube_cannon":
					_detonate_player_splash_3d(p.global_position, p)
			if p.alive:
				_check_player_shot_hits_3d(p, prev_pos)
		elif p.kind == CombatProjectile3D.Kind.PLAYER_THROWABLE:
			if touched_road or not p.alive:
				_detonate_throwable_3d(p.global_position, p.sub_type)
				p.alive = false
		elif p.kind == CombatProjectile3D.Kind.ENEMY_SHOT:
			# Reached the station-wagon rear window?
			if p.global_position.z <= 1.05:
				p.alive = false
				_resolve_incoming_hit(false, false)
		elif p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD:
			if p.current_z_m <= 1.75:
				p.alive = false
				_resolve_rolling_hazard_arrival(p)
		elif p.kind == CombatProjectile3D.Kind.DEBRIS:
			if touched_road:
				AudioSynth.play_part_clatter()
				_world3d.spawn_burst_particles_3d(p.global_position, Color("#ffd23f"), 5, 2.0, 5.5, 0.20, 0.14)

		if not p.alive or p.global_position.z > HighwayWorld3D.Z_FAR + 6.0 or p.global_position.z < -4.0:
			p.queue_free()
			_projectile_nodes.remove_at(i)

func _apply_sonic_shockwave_step(shock: CombatProjectile3D, initial_pulse: bool) -> void:
	var center: Vector3 = shock.global_position
	var rad: float = shock.hit_radius_m + (1.2 if initial_pulse else 0.0)

	# 1. COUNTER-REFLECT incoming enemy rockets/canisters/saw-discs right back at their firing vehicle!
	for other in _projectile_nodes:
		if other == null or not other.alive or other.kind != CombatProjectile3D.Kind.ENEMY_SHOT:
			continue
		if other.global_position.distance_to(center) <= rad + 1.1:
			var target_w: Vector3 = other.global_position + Vector3(0.0, 0.4, 14.0)
			for v in _vehicle_nodes:
				if v != null and v.state != DuelVehicle3D.DuelState.WRECKING and v.vehicle_id == other.owner_vehicle_id:
					target_w = v.get_center_world()
					break
			if target_w.z <= other.global_position.z + 1.0 and boss_active and _boss_node != null:
				target_w = _boss_node.get_core_world(float(boss.get("crane_ext", 0.0)))
			elif target_w.z <= other.global_position.z + 1.0 and not _vehicle_nodes.is_empty():
				for v2 in _vehicle_nodes:
					if v2 != null and v2.state != DuelVehicle3D.DuelState.WRECKING:
						target_w = v2.get_center_world()
						break

			other.reflect_toward(target_w, 58.0)
			total_reflects += 1
			total_intercepts += 1
			streak += 1
			best_streak = maxi(best_streak, streak)
			streak_pop = 1.0

			AudioSynth.play_reflect_parry()
			Juice.impact(0.65)
			Juice.fov_kick(4.6, 0.07, 0.24)
			_add_hype(24.0)
			_world3d.spawn_burst_particles_3d(other.global_position, Color("#ffd23f"), 16, 4.0, 11.0, 0.32, 0.22, -8.0, true)
			var sp: Vector2 = _cam3d.unproject_position(other.global_position) if not _cam3d.is_position_behind(other.global_position) else Vector2(CENTER_X, 330.0)
			_add_popup("COUNTER-REFLECT!! +24 HYPE", sp.x, sp.y - 24.0, 28, Color("#ffd23f"), true, Color("#1d4e89"), 0.90)

	# 2. Blast close-range tailgaters & stagger Bumper-Rammers!
	if initial_pulse:
		for v in _vehicle_nodes:
			if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
				continue
			if v.z_m <= 11.5 and absf(v.current_lat_m - lean_x * 1.8) <= 3.8:
				v.recoil_z = 2.4
				if v.state in [DuelVehicle3D.DuelState.TELEGRAPHING, DuelVehicle3D.DuelState.ATTACKING]:
					v.cancel_telegraph(1.8)
					_add_hype(14.0)
					_add_popup("SONIC STAGGER!!", v.sync_dict["sx"], float(v.sync_dict["sy"]) - 40.0, 25, Color("#5cf2ff"), true, INK, 0.8)
				_damage_duel_vehicle(v, shock.damage, v.get_center_world(), false, false, Color("#5cf2ff"))

func _check_player_shot_hits_3d(proj: CombatProjectile3D, prev_pos: Vector3) -> void:
	var p1: Vector3 = proj.global_position
	var wep: Dictionary = proj.weapon_data
	var c_id: String = proj.sub_type
	var p_id: String = proj.payload_id
	var intercept_pad: float = float(wep.get("intercept_bonus_m", 0.35))

	# 1. Intercept mid-air Enemy Rockets OR Detonate Rolling Barrels / Redwood Logs!
	for other in _projectile_nodes:
		if other == null or other == proj or not other.alive:
			continue
		if other.kind == CombatProjectile3D.Kind.ENEMY_SHOT:
			if _dist_seg_to_point(prev_pos, p1, other.global_position) <= other.hit_radius_m + proj.hit_radius_m + intercept_pad:
				other.alive = false
				proj.alive = false
				_award_intercept_3d(other.global_position)
				return
		elif other.kind == CombatProjectile3D.Kind.ROLLING_HAZARD:
			if _dist_seg_to_point(prev_pos, p1, other.global_position) <= other.hit_radius_m + proj.hit_radius_m + 0.25:
				other.hp -= proj.damage * (1.5 if c_id == "tp_sniper" else 1.0)
				other.flash_hit()
				proj.alive = false
				if other.hp <= 0.0:
					other.alive = false
					_detonate_rolling_hazard_3d(other)
				else:
					AudioSynth.play_hit_confirm()
					_world3d.spawn_burst_particles_3d(p1, Color("#ffd23f"), 6, 2.5, 6.5, 0.22, 0.16)
				return

	# 2. GOLIATH MK-IV Final Boss 3D Subsystems
	if boss_active and _boss_node != null and float(boss.get("hp", 0.0)) > 0.0:
		if _check_boss_hit_3d(proj, prev_pos, p1):
			proj.alive = false
			return

	# 3. DuelVehicle3D 3-Part Sub-Zones (Left Tire, Right Tire, Weapon Mount, Main Chassis)
	var part_mult: float = 2.25 if c_id == "tp_sniper" else (2.1 if proj.is_reflected else 0.95)
	var armor_pierce: float = 1.5 if proj.is_reflected else float(wep.get("armor_pierce", 0.85))
	var crit_mult: float = 2.0 if proj.is_reflected else maxf(1.55, float(wep.get("crit_bonus", 1.75)))

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue

		# A. Left & Right Tires
		if not v.is_air and not v.is_roadside:
			if not v.left_tire_blown and _dist_seg_to_point(prev_pos, p1, v.get_left_tire_world()) <= 0.72 + proj.hit_radius_m:
				proj.alive = false
				if v.has_bullbar_armor and not v.is_semi_flanked_by_lean(lean_x) and armor_pierce < 1.0:
					_deflect_off_bullbar(v, p1)
					return
				v.left_tire_hp -= proj.damage * part_mult
				_damage_duel_vehicle(v, proj.damage * 0.75, v.get_left_tire_world(), true, false)
				if v.left_tire_hp <= 0.0 and v.state != DuelVehicle3D.DuelState.WRECKING:
					_trigger_vehicle_tire_blowout(v, true)
				return

			if not v.right_tire_blown and _dist_seg_to_point(prev_pos, p1, v.get_right_tire_world()) <= 0.72 + proj.hit_radius_m:
				proj.alive = false
				if v.has_bullbar_armor and not v.is_semi_flanked_by_lean(lean_x) and armor_pierce < 1.0:
					_deflect_off_bullbar(v, p1)
					return
				v.right_tire_hp -= proj.damage * part_mult
				_damage_duel_vehicle(v, proj.damage * 0.75, v.get_right_tire_world(), true, false)
				if v.right_tire_hp <= 0.0 and v.state != DuelVehicle3D.DuelState.WRECKING:
					_trigger_vehicle_tire_blowout(v, false)
				return

		# B. Weapon Mount (Roof Turret / Police Lightbar / Minivan Open Door / Semi Air-Horn / Chopper Pod)
		if _dist_seg_to_point(prev_pos, p1, v.get_mount_world()) <= 0.80 + proj.hit_radius_m:
			proj.alive = false
			var m_dmg: float = roundf(proj.damage * crit_mult)
			v.mount_hp -= m_dmg * (1.5 if c_id == "tp_sniper" else 1.0)
			_apply_weapon_special_on_vehicle(v, proj, p1)
			if v.state == DuelVehicle3D.DuelState.TELEGRAPHING and (v.mount_hp <= 0.0 or bool(wep.get("interrupts_big", false)) or proj.is_reflected or c_id == "tp_sniper"):
				_trigger_weapon_mount_shatter(v)
			else:
				_damage_duel_vehicle(v, m_dmg, v.get_mount_world(), true, false)
				var sp_c: Vector2 = _cam3d.unproject_position(v.get_mount_world()) if not _cam3d.is_position_behind(v.get_mount_world()) else Vector2(CENTER_X, 310.0)
				if randf() < 0.70:
					_add_popup("CRIT! -%d" % int(m_dmg), sp_c.x, sp_c.y - 18.0, 22, Color("#ffea5c"), false, INK, 0.48)
			return

		# C. Main Chassis / Grille
		var cw: Vector3 = v.get_center_world()
		if _dist_seg_to_point(prev_pos, p1, cw) <= v.half_width * 0.94 + proj.hit_radius_m and absf(p1.y - cw.y) <= v.height_m * 0.62:
			proj.alive = false
			if c_id == "tube_cannon" or proj.is_reflected:
				_detonate_player_splash_3d(p1, proj)
				return

			# Semi Lower Bull-Bar Armor check
			var hit_low: bool = (p1.y < v.global_position.y + v.height_m * 0.58)
			if v.has_bullbar_armor and hit_low and armor_pierce < 0.98 and v.sap_timer <= 0.0:
				_deflect_off_bullbar(v, p1)
				_damage_duel_vehicle(v, maxf(3.0, roundf(proj.damage * 0.30)), p1, false, true)
				return

			_apply_weapon_special_on_vehicle(v, proj, p1)
			# Stagger Muscle Sedan Bumper-Ram if blasted hard in the radiator during charge!
			if v.vehicle_type == "sedan" and v.active_attack == "bumper_ram" and v.state in [DuelVehicle3D.DuelState.TELEGRAPHING, DuelVehicle3D.DuelState.ATTACKING]:
				if proj.damage >= 34.0 or c_id in ["box_shotgun", "tp_sniper", "soaker_lance"]:
					v.cancel_telegraph(1.7)
					_add_hype(16.0)
					_add_popup("RAM STAGGERED! +16 HYPE", v.sync_dict["sx"], float(v.sync_dict["sy"]) - 36.0, 23, Color("#52e068"), true, INK, 0.75)

			_damage_duel_vehicle(v, proj.damage, p1, false, false, wep.get("beam_color", Color("#ffd23f")))
			return

	# 4. Destructible 3D Roadside Stands
	if _world3d != null:
		for i in range(_world3d.landmarks.size() - 1, -1, -1):
			var lm: Dictionary = _world3d.landmarks[i]
			if bool(lm.get("ambient", false)):
				continue
			var holder: Node3D = lm.get("node", null) as Node3D
			if holder == null or not is_instance_valid(holder):
				continue
			var lmw: Vector3 = holder.global_position + Vector3(0.0, float(lm["height_m"]) * 0.48, 0.0)
			if _dist_seg_to_point(prev_pos, p1, lmw) <= float(lm["width_m"]) * 0.52 + proj.hit_radius_m:
				proj.alive = false
				lm["hp"] = float(lm["hp"]) - proj.damage
				lm["hit_flash"] = 1.0
				if float(lm["hp"]) <= 0.0:
					_destroy_landmark_3d(lm, lmw)
				else:
					AudioSynth.play_hit_confirm()
					_world3d.spawn_burst_particles_3d(p1, Color("#ffd23f"), 6, 2.5, 6.5, 0.24, 0.16)
				return

func _deflect_off_bullbar(v: DuelVehicle3D, hit_w: Vector3) -> void:
	AudioSynth.play_armor_clang()
	_world3d.spawn_burst_particles_3d(hit_w, Color("#cbd5e1"), 8, 3.0, 8.0, 0.22, 0.15)
	if randf() < 0.48:
		var sp: Vector2 = _cam3d.unproject_position(hit_w) if not _cam3d.is_position_behind(hit_w) else Vector2(CENTER_X, 370.0)
		_add_popup("BULL-BAR! LEAN [A/D] FOR TIRES!", sp.x, sp.y - 18.0, 19, Color("#cbd5e1"), false, INK, 0.55)

func _apply_weapon_special_on_vehicle(v: DuelVehicle3D, proj: CombatProjectile3D, hit_w: Vector3) -> void:
	var c_id: String = proj.sub_type
	var p_id: String = proj.payload_id

	if c_id == "soaker_lance":
		# Hydro-Soaker pushes enemy cars sideways across lanes into neighboring vehicles!
		var shove_dir: float = 1.0 if v.current_lat_m >= 0.0 else -1.0
		for other in _vehicle_nodes:
			if other != null and other != v and other.state != DuelVehicle3D.DuelState.WRECKING and not other.is_air and not other.is_roadside:
				shove_dir = signf(other.current_lat_m - v.current_lat_m)
				break
		if absf(shove_dir) < 0.1:
			shove_dir = 1.0
		v.apply_lateral_shove(shove_dir * 4.6)
		_world3d.spawn_burst_particles_3d(hit_w, Color("#4cc9f0"), 9, 3.0, 8.5, 0.26, 0.20)
	elif c_id in ["box_shotgun", "band_gatling"]:
		v.recoil_z = minf(2.0, v.recoil_z + (0.45 if c_id == "box_shotgun" else 0.16))
	elif c_id == "roman_launcher" or p_id == "hot_sauce":
		v.burn_timer = maxf(v.burn_timer, 3.0)

	if p_id == "static_zapper":
		v.jam_timer = maxf(v.jam_timer, 1.15)
	elif p_id == "pop_rocks":
		_world3d.spawn_burst_particles_3d(hit_w, Color("#ff66d8"), 9, 3.5, 9.0, 0.28, 0.20, -12.0, true)

func _detonate_player_splash_3d(center_w: Vector3, proj: CombatProjectile3D) -> void:
	var is_fizz: bool = (proj.sub_type == "tube_cannon" or proj.payload_id == "mentos_fizz")
	var rad: float = maxf(2.6, proj.splash_radius_m)
	var col := Color("#52e068") if is_fizz else Color("#ffd23f")

	if proj.is_reflected:
		AudioSynth.play_enemy_explode(false)
		Juice.impact(0.55)
	else:
		AudioSynth.play_water_splash() if is_fizz else AudioSynth.play_hit_confirm()
		Juice.impact(0.26)

	_world3d.spawn_comic_explosion_billboard(center_w, 2.2 if proj.is_reflected else 1.75, col, 0.30)
	_world3d.spawn_burst_particles_3d(center_w, col, 20, 4.0, 12.0, 0.44, 0.25)

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		var d: float = v.get_center_world().distance_to(center_w)
		if d <= rad + v.half_width:
			if is_fizz:
				v.apply_foam_blind(2.5)
				var sp_f: Vector2 = _cam3d.unproject_position(v.get_center_world()) if not _cam3d.is_position_behind(v.get_center_world()) else Vector2(CENTER_X, 340.0)
				_add_popup("FOAM-BLINDED! SWERVING!", sp_f.x, sp_f.y - 32.0, 21, Color("#52e068"), false, INK, 0.70)
			if proj.is_reflected and v.state == DuelVehicle3D.DuelState.TELEGRAPHING:
				v.cancel_telegraph(2.0)
			_damage_duel_vehicle(v, proj.damage * (1.0 if d <= rad * 0.65 else 0.72), center_w, proj.is_reflected, true, col)

	if boss_active and _boss_node != null and float(boss.get("hp", 0.0)) > 0.0:
		if _boss_node.get_cab_world().distance_to(center_w) <= rad + 2.8:
			_damage_goliath_core(proj.damage, proj.is_reflected, center_w, proj.is_reflected)

func _detonate_throwable_3d(center_w: Vector3, kind: String) -> void:
	var t_info: Dictionary = GameState.THROWABLES.get(kind, GameState.THROWABLES["fizz_bomb"])
	var base_dmg: float = float(t_info.get("dmg", 145.0))
	var rad_m: float = 5.4 if kind == "water_cluster" else 4.8
	var col: Color = t_info.get("color", Color("#52e068"))

	if kind == "water_cluster":
		AudioSynth.play_water_splash()
	elif kind == "stink_pinecone":
		AudioSynth.play_stink_cloud()
		AudioSynth.play_grenade_boom()
		stink_clouds.append({"world_pos": center_w, "radius_m": 4.5, "timer": 4.5, "tick_accum": 0.0, "emit_accum": 0.0})
	else:
		AudioSynth.play_grenade_boom()

	Juice.impact(0.58 if kind != "water_cluster" else 0.36)
	Juice.fov_kick(3.8, 0.08, 0.24)
	_world3d.spawn_comic_explosion_billboard(center_w + Vector3(0.0, 0.7, 0.0), 2.8, col, 0.38)
	_world3d.spawn_burst_particles_3d(center_w + Vector3(0.0, 0.4, 0.0), col, 26, 4.5, 13.5, 0.52, 0.30)

	var sp: Vector2 = _cam3d.unproject_position(center_w) if not _cam3d.is_position_behind(center_w) else Vector2(CENTER_X, 360.0)
	var pop_txt: String = "PINE-SAP STINK CLOUD!!" if kind == "stink_pinecone" else ("HYDRO SPLASH!!" if kind == "water_cluster" else "FIZZ-KABOOM!!")
	_add_popup(pop_txt, sp.x, sp.y - 30.0, 29, col, true, INK, 0.85)

	# Clear enemy rockets & detonate barrels/logs in blast radius
	for p in _projectile_nodes:
		if p == null or not p.alive:
			continue
		if p.kind == CombatProjectile3D.Kind.ENEMY_SHOT and p.global_position.distance_to(center_w) <= rad_m + 1.2:
			p.alive = false
			_award_intercept_3d(p.global_position)
		elif p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD and p.global_position.distance_to(center_w) <= rad_m + 1.0:
			p.alive = false
			_detonate_rolling_hazard_3d(p)

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		if v.get_center_world().distance_to(center_w) <= rad_m + v.half_width:
			if kind == "stink_pinecone":
				v.jam_timer = 4.5
				v.sap_timer = 4.5
			if v.state == DuelVehicle3D.DuelState.TELEGRAPHING:
				v.cancel_telegraph(2.0)
			_damage_duel_vehicle(v, base_dmg, v.get_center_world(), true, true, col)

	if boss_active and _boss_node != null and float(boss.get("hp", 0.0)) > 0.0:
		if _boss_node.get_cab_world().distance_to(center_w) <= rad_m + 3.4:
			if kind == "stink_pinecone":
				boss["jam_timer"] = 3.2
				boss["sap_timer"] = 4.5
			_damage_goliath_core(base_dmg, true, center_w, true)

func _detonate_rolling_hazard_3d(hz: CombatProjectile3D) -> void:
	var hw: Vector3 = hz.global_position
	var sp: Vector2 = _cam3d.unproject_position(hw) if not _cam3d.is_position_behind(hw) else Vector2(CENTER_X, 420.0)

	if hz.sub_type == "redwood_log":
		var loot: String = _award_currency(2, 0)
		var wep: Dictionary = _get_active_weapon()
		ammo_by_slot[active_slot] = mini(int(wep["clip_size"]), int(ammo_by_slot.get(active_slot, 0)) + 3)
		_add_hype(14.0)
		AudioSynth.play_enemy_explode(false)
		_world3d.spawn_burst_particles_3d(hw, Color("#c98a4b"), 18, 4.0, 11.0, 0.42, 0.25)
		_add_popup("LOG SHATTERED! %s +3 AMMO" % loot, sp.x, sp.y - 20.0, 23, Color("#ffd23f"), true, Color("#6b4528"), 0.80)
		return

	# Exploding 3D Oil Barrel -> Deals massive 135 AOE damage to nearby enemy cars!
	AudioSynth.play_enemy_explode(true)
	Juice.impact(0.62)
	_add_hype(20.0)
	_world3d.spawn_comic_explosion_billboard(hw + Vector3(0.0, 0.5, 0.0), 2.6, Color("#ff7b29"), 0.36)
	_world3d.spawn_burst_particles_3d(hw, Color("#ff7b29"), 24, 4.5, 13.5, 0.48, 0.28)
	_add_popup("BARREL KABOOM!! +20 HYPE", sp.x, sp.y - 26.0, 27, Color("#ffd23f"), true, Color("#e63946"), 0.90)

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		if v.get_center_world().distance_to(hw) <= 5.2:
			v.apply_lateral_shove((1.0 if v.current_lat_m >= hz.current_lat_m else -1.0) * 6.5)
			_damage_duel_vehicle(v, 195.0, hw, true, true, Color("#ff7b29"))

func _resolve_rolling_hazard_arrival(hz: CombatProjectile3D) -> void:
	# Player physically leans A/D across the backseat to dodge lane-targeted barrels & Redwood logs!
	var player_lat_equiv: float = lean_x * 2.15
	if absf(player_lat_equiv - hz.current_lat_m) > 1.45:
		total_dodges += 1
		_add_hype(14.0)
		AudioSynth.play_duck(false)
		_add_popup("LEAN DODGED! +14 HYPE", CENTER_X, 154.0, 24, Color("#52e068"), true, INK, 0.75)
		return
	_resolve_incoming_hit(false, true)

func _tick_stink_clouds_3d(dt: float) -> void:
	for i in range(stink_clouds.size() - 1, -1, -1):
		var sc: Dictionary = stink_clouds[i]
		sc["timer"] = float(sc["timer"]) - dt
		sc["tick_accum"] = float(sc["tick_accum"]) + dt
		sc["emit_accum"] = float(sc["emit_accum"]) + dt
		var cw: Vector3 = sc["world_pos"]
		var rad: float = float(sc["radius_m"])

		if float(sc["emit_accum"]) >= 0.28:
			sc["emit_accum"] = 0.0
			_world3d.spawn_burst_particles_3d(cw + Vector3(randf_range(-1.8, 1.8), 0.3, randf_range(-1.2, 1.2)), Color("#c9e265"), 5, 1.2, 3.2, 0.55, 0.35, 2.0)

		var do_tick: bool = false
		if float(sc["tick_accum"]) >= 0.50:
			sc["tick_accum"] = 0.0
			do_tick = true

		for v in _vehicle_nodes:
			if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
				continue
			if v.get_center_world().distance_to(cw) <= rad + v.half_width:
				v.jam_timer = maxf(v.jam_timer, 0.8)
				v.sap_timer = maxf(v.sap_timer, 1.5)
				if do_tick:
					_damage_duel_vehicle(v, 14.0, v.get_center_world(), false, true, Color("#c9e265"))

		if float(sc["timer"]) <= 0.0:
			stink_clouds.remove_at(i)

# ==============================================================================
# PLAYER HEALTH, PERFECT DUCK (+18 HYPE + FOV KICK) & SILVER GUN-TAPE SHIELDS
# ==============================================================================

func _resolve_incoming_hit(is_big: bool, bypass_duck: bool = false) -> void:
	if mode != "PLAYING" or boss_defeated_anim > 0.0:
		return

	if not bypass_duck and duck_amount > 0.55:
		total_dodges += 1
		dodge_flash = 1.0
		tree_vel += (14.0 if randf() > 0.5 else -14.0)
		AudioSynth.play_duck(false)
		if is_big:
			_add_hype(18.0)
			Juice.fov_kick(5.0, 0.08, 0.28)
			Juice.impact(0.32)
			_add_popup("PERFECT DUCK!! +18 HYPE", CENTER_X, 538.0, 32, Color("#52e068"), true, INK, 0.95)
		else:
			_add_hype(8.0)
			_add_popup("DUCKED! +8 HYPE", CENTER_X, 542.0, 26, Color("#52e068"), true, INK, 0.70)
		return

	if not is_big and GameState.dad_coffee_boost and randf() < 0.22:
		total_dodges += 1
		tree_vel += (11.0 if randf() > 0.5 else -11.0)
		AudioSynth.play_duck(false)
		_add_popup("DAD SWERVED! MISS!", CENTER_X, 154.0, 24, Color("#ffd23f"), true, Color("#2ec4b6"), 0.75)
		return

	if hit_invuln > 0.0 and not is_big:
		return
	hit_invuln = 0.55
	_cancel_finger_charge(true)
	Juice.impact(0.75 if is_big else 0.45)
	Juice.screen_punch(Color("#ff3b30"), 0.22 if is_big else 0.14, 0.16)
	tree_vel += (18.0 if randf() > 0.5 else -18.0)

	if is_big:
		GameState.hearts = maxi(0, GameState.hearts - 2)
		GameState.stats_changed.emit()
		hype = maxf(0.0, hype - 35.0)
		streak = 0
		stun_timer = maxf(stun_timer, 0.50)
		AudioSynth.play_damage_thud()
		_add_popup("BIG HIT! -2 HEARTS! [SPACE] DUCK!", CENTER_X, 156.0, 28, Color("#ffd23f"), true, Color("#e63946"), 0.95)
		if GameState.hearts <= 0:
			_trigger_end_screen(false)
		return

	var wep: Dictionary = _get_active_weapon()
	var slot_cw: Dictionary = _get_slot_weapon_dict(active_slot)
	if not bool(wep["is_finger"]) and not slot_cw.is_empty():
		var cur_d: int = maxi(0, int(slot_cw.get("durability", 1)) - 1)
		slot_cw["durability"] = cur_d
		if bool(wep["preserves_streak"]):
			AudioSynth.play_armor_clang()
			_add_popup("SHIELDED! -1 TAPE", 880.0, 510.0, 24, Color("#ffd23f"), true, Color("#1982c4"), 0.75)
		else:
			hype = maxf(0.0, hype - 12.0)
			stun_timer = maxf(stun_timer, 0.24)
			AudioSynth.play_tape_break()
			_add_popup("TAPE BLOCKED! -1 TAPE", 880.0, 510.0, 24, Color.WHITE, true, Color("#475569"), 0.75)

		if cur_d <= 0:
			var broken_name: String = str(slot_cw.get("name", "2x4 GUN"))
			if active_slot == 2:
				GameState.crafted_weapon = {}
				active_slot = 3 if not GameState.secondary_weapon.is_empty() else 1
			elif active_slot == 3:
				GameState.secondary_weapon = {}
				active_slot = 2 if not GameState.crafted_weapon.is_empty() else 1
			reload_timer = 0.0
			GameState.stats_changed.emit()
			AudioSynth.play_tape_break()
			_add_popup("%s BROKE!" % broken_name, CENTER_X, 158.0, 28, Color("#ffd23f"), true, Color("#e63946"), 1.0)
		return

	GameState.hearts = maxi(0, GameState.hearts - 1)
	GameState.stats_changed.emit()
	hype = maxf(0.0, hype - 22.0)
	streak = 0
	stun_timer = maxf(stun_timer, 0.36)
	AudioSynth.play_damage_thud()
	_add_popup("-1 HEART!", CENTER_X, 156.0, 28, Color("#ffd23f"), true, Color("#e63946"), 0.85)
	if GameState.hearts <= 0:
		_trigger_end_screen(false)

# ==============================================================================
# 3D GOLIATH MK-IV LOGGING-MECH FINAL BOSS (LEG 3 MILE 605)
# ==============================================================================

func _spawn_goliath_boss() -> void:
	if boss_spawned:
		return
	boss_spawned = true
	boss_active = true

	for v in _vehicle_nodes:
		if v != null and is_instance_valid(v):
			v.queue_free()
	_vehicle_nodes.clear()

	if route_branch == "A":
		GameState.grenades = mini(GameState.max_grenades, GameState.grenades + 1)
		GameState.stats_changed.emit()

	boss = {
		"hp": 2500.0, "max_hp": 2500.0, "phase": 1,
		"lane_x": 0.0, "target_lane_x": 0.0,
		"depth": 0.46, "target_depth": 0.56,
		"hit_flash": 0.0,
		"left_arm_hp": 360.0, "left_arm_max": 360.0, "left_arm_alive": true, "left_arm_flash": 0.0,
		"left_arm_pos": Vector2(CENTER_X - 120.0, 380.0), "left_arm_r": 46.0,
		"right_arm_hp": 360.0, "right_arm_max": 360.0, "right_arm_alive": true, "right_arm_flash": 0.0,
		"right_arm_pos": Vector2(CENTER_X + 120.0, 380.0), "right_arm_r": 46.0,
		"crane_ext": 0.0,
		"core_pos": Vector2(CENTER_X, 275.0), "core_r": 38.0, "core_flash": 0.0,
		"cab_pos": Vector2(CENTER_X, 375.0), "cab_r": 88.0,
		"saw_timer": 1.45, "log_timer": 2.25, "grapple_timer": 3.5,
		"big_charge": 0.0, "big_charge_max": 2.10, "big_dmg_taken": 0.0,
		"jam_timer": 0.0, "sap_timer": 0.0, "slalom_phase": 0.0
	}

	_boss_node = GoliathBoss3D.new()
	_boss_node.name = "GoliathBoss3D"
	add_child(_boss_node)
	_boss_node.setup_boss(_world3d.cutout_shader, _world3d.beam_shader)
	_boss_node.sync_from_dict_and_position(boss, elapsed, _world3d, _cam3d)

	Juice.impact(0.75)
	AudioSynth.play_boss_roar()
	AudioSynth.play_semi_horn()
	intro_banner = {
		"tag": "FINAL BOSS!",
		"title": "GOLIATH MK-IV LOGGING-MECH HAULER",
		"tip": "Shatter both BUZZSAW ARMS (+6 🔧 each) • [A/D] Dodge Logs • [RMB] Reflect Saws!",
		"accent": Color("#ff3b3b"),
		"timer": 4.4
	}

func _tick_goliath_boss(dt: float) -> void:
	if not boss_active or boss.is_empty() or _boss_node == null:
		return

	if boss_defeated_anim > 0.0:
		boss_defeated_anim -= dt
		boss_firework_timer -= dt
		_boss_node.sync_from_dict_and_position(boss, elapsed, _world3d, _cam3d)
		if boss_firework_timer <= 0.0:
			boss_firework_timer = 0.24
			var fw: Vector3 = _boss_node.get_cab_world() + Vector3(randf_range(-2.2, 2.2), randf_range(-1.2, 1.8), -0.4)
			_world3d.spawn_comic_explosion_billboard(fw, 2.6, Color("#ffd23f"), 0.34)
			_world3d.spawn_burst_particles_3d(fw, Color("#ff477e"), 22, 4.5, 13.0, 0.48, 0.28, -10.0, true)
			AudioSynth.play_enemy_explode(true)
			Juice.impact(0.45)
			var sp: Vector2 = _cam3d.unproject_position(fw) if not _cam3d.is_position_behind(fw) else Vector2(CENTER_X, 320.0)
			var cheers: Array[String] = ["TIMBERRRR!!", "GOLIATH DOWN!!", "615 MILES!!", "WAY-BACK WIN!!"]
			_add_popup(cheers[randi() % cheers.size()], sp.x, sp.y, 30, Color("#ffd23f"), true, Color("#e63946"), 0.85)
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
		Juice.impact(0.65)
		AudioSynth.play_boss_roar()
		intro_banner = {
			"tag": "PHASE 2!",
			"title": "HYDRAULIC SKY-CRANE & GRAPPLE BEAM",
			"tip": "Blast glowing CRANE REACTOR (2.5x CRIT!) • [SPACE] Duck Grapple-Beam!",
			"accent": Color("#4cc9f0"), "timer": 4.0
		}
	elif cur_phase < 3 and hp_pct <= 0.28:
		boss["phase"] = 3
		cur_phase = 3
		boss["big_charge"] = 0.0
		Juice.impact(0.75)
		AudioSynth.play_boss_roar()
		intro_banner = {
			"tag": "FINAL PHASE!",
			"title": "FLAMING REACTOR REDWOOD SLALOM!",
			"tip": "Finish the exposed Sky-Crane Reactor Core to reach Mile 615!",
			"accent": Color("#ffd23f"), "timer": 4.0
		}

	var target_ext: float = 1.0 if cur_phase == 2 else (0.88 if cur_phase == 3 else 0.0)
	boss["crane_ext"] = lerpf(float(boss["crane_ext"]), target_ext, minf(1.0, dt * 3.5))
	boss["depth"] = lerpf(float(boss["depth"]), float(boss["target_depth"]), minf(1.0, dt * 1.9))
	boss["slalom_phase"] = float(boss["slalom_phase"]) + dt * (2.25 if cur_phase == 3 else 1.0)
	var weave_amp: float = 0.56 if cur_phase == 3 else (0.32 if cur_phase == 2 else 0.20)
	boss["target_lane_x"] = sin(float(boss["slalom_phase"])) * weave_amp
	boss["lane_x"] = lerpf(float(boss["lane_x"]), float(boss["target_lane_x"]), minf(1.0, dt * (3.6 if cur_phase == 3 else 2.2)))

	_boss_node.sync_from_dict_and_position(boss, elapsed, _world3d, _cam3d)

	if float(boss["depth"]) < 0.38 or float(boss["jam_timer"]) > 0.0:
		if float(boss["jam_timer"]) > 0.0:
			boss["big_charge"] = 0.0
		return

	if float(boss["big_charge"]) > 0.0:
		boss["big_charge"] = float(boss["big_charge"]) - dt
		if float(boss["big_charge"]) <= 0.0:
			boss["big_charge"] = 0.0
			boss["grapple_timer"] = 4.2 if cur_phase == 2 else 3.5
			_resolve_incoming_hit(true, false)
		return

	boss["saw_timer"] = float(boss["saw_timer"]) - dt
	if float(boss["saw_timer"]) <= 0.0 and _count_enemy_projectiles() < 4:
		boss["saw_timer"] = 1.45 if cur_phase == 3 else 1.75
		var orig: Vector3 = _boss_node.get_core_world(float(boss["crane_ext"]))
		if bool(boss.get("left_arm_alive", false)) and randf() < 0.55:
			orig = _boss_node.get_left_arm_world()
		elif bool(boss.get("right_arm_alive", false)):
			orig = _boss_node.get_right_arm_world()
		AudioSynth.play_buzzsaw()
		_spawn_enemy_projectile_3d(orig, lean_x + randf_range(-0.6, 0.6), "saw_disc", -99, 19.5, 1.5)

	boss["log_timer"] = float(boss["log_timer"]) - dt
	if float(boss["log_timer"]) <= 0.0:
		boss["log_timer"] = 2.75 if cur_phase == 1 else 3.15
		var lane_lat: float = HighwayWorld3D.LANE_OFFSETS_M[randi() % HighwayWorld3D.LANE_OFFSETS_M.size()]
		_spawn_rolling_hazard_3d("redwood_log", _boss_node.lat_m, lane_lat, _boss_node.z_m - 0.8)

	if cur_phase >= 2:
		boss["grapple_timer"] = float(boss["grapple_timer"]) - dt
		if float(boss["grapple_timer"]) <= 0.0:
			boss["big_charge"] = float(boss["big_charge_max"])
			boss["big_dmg_taken"] = 0.0
			AudioSynth.play_big_warning()
			AudioSynth.play_boss_roar()

func _check_boss_hit_3d(proj: CombatProjectile3D, prev_pos: Vector3, p1: Vector3) -> bool:
	var wep: Dictionary = proj.weapon_data
	var cur_phase: int = int(boss.get("phase", 1))
	var is_multi_pellet: bool = int(wep.get("pellets", 1)) > 1
	var crit_mult: float = 1.45 if is_multi_pellet else maxf(2.1, float(wep.get("crit_bonus", 1.85)))
	var core_crit: float = 1.65 if is_multi_pellet else 2.5
	var c_ext: float = float(boss.get("crane_ext", 0.0))

	if cur_phase >= 2:
		var core_w: Vector3 = _boss_node.get_core_world(c_ext)
		if _dist_seg_to_point(prev_pos, p1, core_w) <= 1.05 + proj.hit_radius_m:
			var c_dmg: float = roundf(proj.damage * core_crit * _get_crit_passive_mult())
			var intr: bool = bool(wep.get("interrupts_big", false)) or proj.is_reflected or proj.payload_id == "static_zapper"
			_damage_goliath_core(c_dmg, true, core_w, intr)
			return true

	if bool(boss.get("left_arm_alive", false)):
		var law: Vector3 = _boss_node.get_left_arm_world()
		if _dist_seg_to_point(prev_pos, p1, law) <= 1.15 + proj.hit_radius_m:
			var l_dmg: float = roundf(proj.damage * crit_mult)
			boss["left_arm_hp"] = float(boss["left_arm_hp"]) - l_dmg
			boss["left_arm_flash"] = 0.16
			_damage_goliath_core(roundf(proj.damage * 0.55), true, law, false)
			if float(boss["left_arm_hp"]) <= 0.0 and bool(boss["left_arm_alive"]):
				_destroy_boss_arm_3d(true)
			return true

	if bool(boss.get("right_arm_alive", false)):
		var raw: Vector3 = _boss_node.get_right_arm_world()
		if _dist_seg_to_point(prev_pos, p1, raw) <= 1.15 + proj.hit_radius_m:
			var r_dmg: float = roundf(proj.damage * crit_mult)
			boss["right_arm_hp"] = float(boss["right_arm_hp"]) - r_dmg
			boss["right_arm_flash"] = 0.16
			_damage_goliath_core(roundf(proj.damage * 0.55), true, raw, false)
			if float(boss["right_arm_hp"]) <= 0.0 and bool(boss["right_arm_alive"]):
				_destroy_boss_arm_3d(false)
			return true

	var cab_w: Vector3 = _boss_node.get_cab_world()
	if _dist_seg_to_point(prev_pos, p1, cab_w) <= 2.3 + proj.hit_radius_m:
		var arms_up: int = (1 if bool(boss.get("left_arm_alive", false)) else 0) + (1 if bool(boss.get("right_arm_alive", false)) else 0)
		var armor_f: float = 1.0
		if arms_up > 0 and float(wep.get("armor_pierce", 0.85)) < 0.98 and not proj.is_reflected and float(boss.get("sap_timer", 0.0)) <= 0.0:
			armor_f = 0.55 if arms_up == 2 else 0.78
			AudioSynth.play_armor_clang()
		_damage_goliath_core(maxf(3.0, roundf(proj.damage * armor_f)), false, p1, proj.is_reflected)
		return true
	return false

func _destroy_boss_arm_3d(is_left: bool) -> void:
	var key_alive: String = "left_arm_alive" if is_left else "right_arm_alive"
	boss[key_alive] = false
	var arm_w: Vector3 = _boss_node.get_left_arm_world() if is_left else _boss_node.get_right_arm_world()
	var loot: String = _award_currency(6, 3)
	_add_hype(30.0)
	AudioSynth.play_enemy_explode(true)
	Juice.impact(0.70)
	_world3d.spawn_comic_explosion_billboard(arm_w, 2.6, Color("#ffd23f"), 0.36)
	_world3d.spawn_burst_particles_3d(arm_w, Color("#ff7b29"), 24, 4.5, 13.0, 0.48, 0.26)
	_spawn_3d_debris(arm_w, "debris_turret_scrap", -6.0 if is_left else 6.0)
	var sp: Vector2 = _cam3d.unproject_position(arm_w) if not _cam3d.is_position_behind(arm_w) else Vector2(CENTER_X, 340.0)
	_add_popup("%s SAW SHATTERED! %s" % [("LEFT" if is_left else "RIGHT"), loot], sp.x, sp.y - 24.0, 28, Color("#ffd23f"), true, Color("#e63946"), 1.0)
	_damage_goliath_core(120.0, true, arm_w, true)

func _damage_goliath_core(dmg: float, is_crit: bool, hit_w: Vector3, can_interrupt: bool) -> void:
	if boss.is_empty() or float(boss["hp"]) <= 0.0:
		return
	var final_dmg: float = roundf(dmg * (1.25 if float(boss.get("sap_timer", 0.0)) > 0.0 else 1.0))
	boss["hp"] = maxf(0.0, float(boss["hp"]) - final_dmg)
	boss["hit_flash"] = 0.14
	if is_crit:
		boss["core_flash"] = 0.18

	if float(boss["big_charge"]) > 0.0:
		boss["big_dmg_taken"] = float(boss.get("big_dmg_taken", 0.0)) + final_dmg
		if can_interrupt or float(boss["big_dmg_taken"]) >= 125.0:
			boss["big_charge"] = 0.0
			boss["grapple_timer"] = 4.4
			_add_hype(22.0)
			AudioSynth.play_crit_ping()
			_add_popup("CRANE BEAM INTERRUPTED!! +22 HYPE", CENTER_X, 152.0, 27, Color("#5cf2ff"), true, INK, 0.90)

	if float(boss["hp"]) <= 0.0:
		_begin_goliath_defeat_finale()
	elif is_crit:
		AudioSynth.play_crit_ping()
		_add_hype(4.0)
		_world3d.spawn_burst_particles_3d(hit_w, Color("#5cf2ff"), 9, 3.5, 9.0, 0.28, 0.20, -10.0, true)
	else:
		AudioSynth.play_hit_confirm()
		_world3d.spawn_burst_particles_3d(hit_w, Color("#ffd23f"), 6, 3.0, 7.5, 0.24, 0.16)

func _begin_goliath_defeat_finale() -> void:
	if boss_defeated_anim > 0.0:
		return
	boss["hp"] = 0.0
	boss["big_charge"] = 0.0
	total_kills += 1
	GameState.run_kills += 1
	GameState.run_boss_defeated = true
	GameState.total_miles_driven = 615
	current_mile = 615
	_award_currency(15, 12)
	boss_defeated_anim = 2.45
	boss_firework_timer = 0.05
	Juice.impact(0.85)
	Juice.slow_motion_beat(0.38, 0.35)
	AudioSynth.play_enemy_explode(true)
	AudioSynth.play_victory_fanfare()
	_add_popup("GOLIATH MK-IV DESTROYED!! +15 🔧 +$12!", CENTER_X, 156.0, 32, Color("#ffd23f"), true, Color("#2a9d5c"), 2.0)

# ==============================================================================
# 3D ROADSIDE LANDMARKS, CURRENCY REWARDS & ODOMETER
# ==============================================================================

func _spawn_scenery(start_z: float = 3.2) -> void:
	if _world3d == null or _is_bixby_crossing() or _is_golden_gate_crossing():
		return
	var side: float = -1.0 if randf() < 0.5 else 1.0
	if route_theme == "big_sur_bixby" and side < 0.0 and randf() < 0.78:
		side = 1.0

	var stype: String = "postcard_billboard"
	var tex_key: String = "prop_billboard"
	var h_m: float = 3.1
	var hp: float = 22.0
	var s_drop: int = 2
	var c_drop: int = 1
	var lat_off: float = side * randf_range(7.0, 8.2)
	var roll: float = randf()

	if leg_index == 0:
		if route_theme == "malibu_coast":
			if roll < 0.45:
				stype = "lifeguard_tower"; tex_key = "hwy_lifeguard_surf"; h_m = 3.2; s_drop = 2; c_drop = 1
			elif roll < 0.78:
				stype = "postcard_billboard"; tex_key = "prop_billboard"; side = 1.0; lat_off = 7.6; h_m = 3.4; s_drop = 2; c_drop = 2
			else:
				stype = "fruit_stand"; tex_key = "hwy_fruit_stand"; side = 1.0; lat_off = 7.4; h_m = 2.9; s_drop = 2; c_drop = 1
		else:
			if roll < 0.48:
				stype = "postcard_billboard"; tex_key = "prop_billboard"; h_m = 3.4; s_drop = 3; c_drop = 1
			elif roll < 0.78:
				stype = "fruit_stand"; tex_key = "hwy_fruit_stand"; h_m = 2.9; s_drop = 2; c_drop = 1
			else:
				stype = "sasquatch_cutout"; tex_key = "hwy_sasquatch_sign"; h_m = 3.0; s_drop = 3; c_drop = 1
	elif leg_index == 1:
		if roll < 0.46:
			stype = "fruit_stand"; tex_key = "hwy_fruit_stand"; h_m = 2.9; s_drop = 2; c_drop = 2
		elif roll < 0.76:
			stype = "postcard_billboard"; tex_key = "prop_billboard"; h_m = 3.4; s_drop = 2; c_drop = 2
		else:
			stype = "lifeguard_tower"; tex_key = "hwy_lifeguard_surf"; h_m = 3.1; s_drop = 2; c_drop = 1
	else:
		if roll < 0.52:
			stype = "sasquatch_cutout"; tex_key = "hwy_sasquatch_sign"; h_m = 3.1; s_drop = 2; c_drop = 2
		elif roll < 0.80:
			stype = "postcard_billboard"; tex_key = "prop_billboard"; h_m = 3.4; s_drop = 3; c_drop = 2
		else:
			stype = "fruit_stand"; tex_key = "hwy_fruit_stand"; h_m = 2.9; s_drop = 2; c_drop = 2

	_world3d.spawn_landmark(stype, tex_key, lat_off, start_z, h_m, hp, s_drop, c_drop, false)

func _spawn_redwood_pillars() -> void:
	if _world3d == null:
		return
	for side_v in [-1.0, 1.0]:
		var lat_m: float = float(side_v) * randf_range(8.2, 10.6)
		_world3d.spawn_landmark("redwood_giant", "hwy_redwood_trunk", lat_m, 2.5, 16.5, 999.0, 0, 0, true)

func _destroy_landmark_3d(lm: Dictionary, lmw: Vector3) -> void:
	var stype: String = str(lm.get("type", "prop"))
	var s_gain: int = int(lm.get("scrap", 2))
	var c_gain: int = int(lm.get("cash", 1))
	if leg_index == 0 and route_theme == "malibu_coast" and stype in ["postcard_billboard", "lifeguard_tower"]:
		c_gain += 1
	if leg_index == 1 and route_theme == "santa_cruz" and stype == "fruit_stand":
		c_gain += 2

	var loot_lbl: String = _award_currency(s_gain, c_gain)
	_add_hype(8.0)
	AudioSynth.play_enemy_explode(false)
	AudioSynth.play_coin_bounce()
	_world3d.spawn_burst_particles_3d(lmw, Color("#ffd23f"), 14, 3.5, 10.0, 0.38, 0.24)
	_spawn_3d_debris(lmw, "debris_turret_scrap")
	var sp: Vector2 = _cam3d.unproject_position(lmw) if not _cam3d.is_position_behind(lmw) else Vector2(CENTER_X, 360.0)
	if not loot_lbl.is_empty():
		_add_popup(loot_lbl, sp.x, sp.y - 16.0, 24, Color("#ffd23f"), true, Color("#2a9d5c"), 0.75)
	_world3d.remove_landmark(lm)

func _award_currency(scrap_amt: int, cash_amt: int) -> String:
	var s: int = scrap_amt
	var c: int = cash_amt
	if GameState.has_relic("spy_periscope"):
		if s > 0: s = maxi(s + 1, roundi(float(s) * 1.40))
		if c > 0: c = maxi(c + 1, roundi(float(c) * 1.40))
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
	var hyper_b: float = 0.30 if hype >= 85.0 else 0.0
	var s_gain: int = 2
	var c_gain: int = 0
	match etype:
		"sedan":
			s_gain = 2 + (1 if randf() < 0.45 + hyper_b else 0)
			c_gain = 1 if randf() < 0.40 else 0
		"minivan":
			s_gain = 3
			c_gain = 1 if randf() < 0.55 + hyper_b else 0
		"police":
			s_gain = 3
			c_gain = 1
		"semi":
			s_gain = 5 + (2 if (leg_index == 0 and route_theme == "mojave_canyon") else 0)
			c_gain = 2
		"chopper":
			s_gain = 4
			c_gain = 2
		_:
			s_gain = 2
			c_gain = 1
	return _award_currency(s_gain, c_gain)

func _award_intercept_3d(world_pt: Vector3) -> void:
	total_intercepts += 1
	streak += 1
	best_streak = maxi(best_streak, streak)
	streak_pop = 1.0
	_add_hype(14.0)
	var got: String = _award_currency(1, 0) if randf() < 0.45 else ""
	AudioSynth.play_intercept()
	_world3d.spawn_burst_particles_3d(world_pt, Color("#ffd23f"), 12, 3.5, 9.5, 0.30, 0.20, -10.0, true)
	var sp: Vector2 = _cam3d.unproject_position(world_pt) if not _cam3d.is_position_behind(world_pt) else Vector2(CENTER_X, 330.0)
	_add_popup(("INTERCEPT! " + got).strip_edges(), sp.x, sp.y - 16.0, 23, Color("#69c956"), true, INK, 0.68)

func _trigger_tamagotchi_repair() -> void:
	var target_cw: Dictionary = {}
	if not GameState.crafted_weapon.is_empty() and int(GameState.crafted_weapon.get("durability", 0)) < int(GameState.crafted_weapon.get("max_durability", 4)):
		target_cw = GameState.crafted_weapon
	elif not GameState.secondary_weapon.is_empty() and int(GameState.secondary_weapon.get("durability", 0)) < int(GameState.secondary_weapon.get("max_durability", 4)):
		target_cw = GameState.secondary_weapon
	if not target_cw.is_empty():
		target_cw["durability"] = int(target_cw["durability"]) + 1
		GameState.stats_changed.emit()
		AudioSynth.play_relic_chime()
		_add_popup("CYBER-DINO BEEP! +1 GUN TAPE!", 350.0, 102.0, 19, Color("#52e068"), false, INK, 0.85)

func _update_landmark_odometer() -> void:
	var p: float = _get_leg_progress()
	if boss_active and not boss.is_empty():
		var boss_pct: float = 1.0 - clampf(float(boss.get("hp", 0.0)) / maxf(1.0, float(boss.get("max_hp", 1.0))), 0.0, 1.0)
		current_mile = roundi(lerpf(605.0, 615.0, boss_pct))
	elif leg_index == 2:
		current_mile = roundi(lerpf(float(leg_miles_start), 605.0, clampf(p / 0.68, 0.0, 1.0)))
	else:
		current_mile = roundi(lerpf(float(leg_miles_start), float(leg_miles_end), p))
	GameState.total_miles_driven = maxi(GameState.total_miles_driven, current_mile)

	if leg_index == 0:
		if route_theme == "malibu_coast":
			current_landmark_text = "SANTA MONICA PIER" if p < 0.25 else ("MALIBU SURF BLUFFS" if p < 0.55 else ("SANTA BARBARA COAST" if p < 0.78 else "APPROACHING: MORRO ROCK!"))
		else:
			current_landmark_text = "SAN FERNANDO PASS" if p < 0.28 else ("VASQUEZ ROCKS CANYON!" if p < 0.70 else "DESCENDING TO: MORRO BAY!")
	elif leg_index == 1:
		if route_theme == "big_sur_bixby":
			current_landmark_text = "CLIMBING: BIG SUR CLIFFS" if p < 0.36 else ("CROSSING: BIXBY CREEK BRIDGE!" if p <= 0.70 else "APPROACHING: MONTEREY BAY!")
		else:
			current_landmark_text = "SALINAS ARTICHOKE TRAIL" if p < 0.42 else ("CASTROVILLE FRUIT STANDS" if p < 0.68 else "SANTA CRUZ GIANT DIPPER!")
	else:
		current_landmark_text = "AVENUE OF THE GIANTS • FINAL BOSS!" if boss_active else ("CROSSING: GOLDEN GATE BRIDGE!" if p < 0.38 else "HUMBOLDT DRIVE-THRU REDWOODS!")

func _sync_all_arrays() -> void:
	enemies.clear()
	for v in _vehicle_nodes:
		if v != null and is_instance_valid(v) and v.state != DuelVehicle3D.DuelState.WRECKING:
			enemies.append(v.sync_dict)
	if _world3d != null:
		scenery = _world3d.landmarks

	projectiles.clear()
	rolling_logs.clear()
	for p in _projectile_nodes:
		if p == null or not p.alive or _cam3d == null or _cam3d.is_position_behind(p.global_position):
			continue
		var sp: Vector2 = _cam3d.unproject_position(p.global_position)
		if p.kind == CombatProjectile3D.Kind.ENEMY_SHOT:
			projectiles.append({"sx": sp.x, "sy": sp.y, "sr": 26.0, "kind": p.sub_type, "node": p})
		elif p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD:
			rolling_logs.append({"sx": sp.x, "sy": sp.y, "sr": 36.0, "kind": p.sub_type, "node": p})

func _update_hover_part_indicator() -> void:
	_hover_part_label = ""
	if _cam3d == null or duck_amount > 0.55:
		return
	var best_d: float = 46.0
	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		var mw: Vector3 = v.get_mount_world()
		if not _cam3d.is_position_behind(mw):
			var mp: Vector2 = _cam3d.unproject_position(mw)
			var d_m: float = mouse_pos.distance_to(mp)
			if d_m < best_d:
				best_d = d_m
				_hover_part_pos = mp
				_hover_part_label = "SHATTER WEAPON!" if v.state == DuelVehicle3D.DuelState.TELEGRAPHING else "CRIT MOUNT"
				_hover_part_col = Color("#5cf2ff") if v.state == DuelVehicle3D.DuelState.TELEGRAPHING else Color("#ffd23f")
		if not v.is_air and not v.is_roadside:
			if not v.left_tire_blown:
				var lw: Vector3 = v.get_left_tire_world()
				if not _cam3d.is_position_behind(lw):
					var lp: Vector2 = _cam3d.unproject_position(lw)
					var dl: float = mouse_pos.distance_to(lp)
					if dl < best_d:
						best_d = dl
						_hover_part_pos = lp
						_hover_part_label = "L-TIRE" if v.is_semi_flanked_by_lean(lean_x) else "LEAN [A/D] TO FLANK"
						_hover_part_col = Color("#ff9f1c")
			if not v.right_tire_blown:
				var rw: Vector3 = v.get_right_tire_world()
				if not _cam3d.is_position_behind(rw):
					var rp: Vector2 = _cam3d.unproject_position(rw)
					var dr: float = mouse_pos.distance_to(rp)
					if dr < best_d:
						best_d = dr
						_hover_part_pos = rp
						_hover_part_label = "R-TIRE" if v.is_semi_flanked_by_lean(lean_x) else "LEAN [A/D] TO FLANK"
						_hover_part_col = Color("#ff9f1c")

# ==============================================================================
# SKILLED AUTOPILOT PLAYTEST DRIVER (autopilot_demo == true)
# ==============================================================================

func _tick_autopilot_demo(dt: float) -> void:
	# 1. Check if a heavy full-window attack (Air-Horn / Chopper Beam / Goliath Grapple Beam) is about to strike -> PERFECT DUCK!
	var imminent_big: bool = boss_active and float(boss.get("big_charge", 0.0)) > 0.0 and float(boss.get("big_charge", 0.0)) < 0.42
	var desired_lean: float = sin(elapsed * 0.85) * 0.35
	var close_enemy_rocket: CombatProjectile3D = null

	for p in _projectile_nodes:
		if p == null or not p.alive:
			continue
		if p.kind == CombatProjectile3D.Kind.ENEMY_SHOT and p.global_position.z < 12.8 and p.global_position.z > 2.0:
			close_enemy_rocket = p
		elif p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD and p.current_z_m < 9.0:
			desired_lean = -MAX_LEAN_M * 0.90 if p.current_lat_m >= 0.0 else MAX_LEAN_M * 0.90

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		if v.state == DuelVehicle3D.DuelState.TELEGRAPHING and v.is_big_attack and v.state_timer < 0.40:
			imminent_big = true
		elif v.active_attack == "bumper_ram" and v.state in [DuelVehicle3D.DuelState.TELEGRAPHING, DuelVehicle3D.DuelState.ATTACKING]:
			desired_lean = -MAX_LEAN_M * 0.92 if v.current_lat_m >= 0.0 else MAX_LEAN_M * 0.92
		elif v.active_attack == "spotlight_cone" and v.state == DuelVehicle3D.DuelState.TELEGRAPHING:
			desired_lean = -v.spotlight_side * MAX_LEAN_M * 0.88
		elif v.has_bullbar_armor and (not v.left_tire_blown or not v.right_tire_blown):
			desired_lean = -MAX_LEAN_M * 0.85 if not v.left_tire_blown else MAX_LEAN_M * 0.85

	lean_target = clampf(desired_lean, -MAX_LEAN_M, MAX_LEAN_M)

	if imminent_big:
		if not duck_held:
			_begin_duck()
		lmb_held = false
		return
	elif duck_held and duck_hold_time > 0.36:
		_release_duck()

	# 2. Counter-Reflect incoming enemy rockets with [RMB] Sonic Finger-Snap!
	if close_enemy_rocket != null and not finger_charging and int(ammo_by_slot.get(1, 0)) >= 2:
		if not _cam3d.is_position_behind(close_enemy_rocket.global_position):
			mouse_pos = mouse_pos.lerp(_cam3d.unproject_position(close_enemy_rocket.global_position), minf(1.0, dt * 18.0))
		_begin_finger_charge()
		return
	if finger_charging and (finger_charge_timer >= 0.16 or close_enemy_rocket == null):
		_release_finger_charge()
		return

	# Periodically showcase Finger Guns [1] -> Crafted Weapons [2] & [3]
	if elapsed > 3.2:
		_autopilot_slot_timer -= dt
		if _autopilot_slot_timer <= 0.0:
			_autopilot_slot_timer = 3.8
			if not GameState.crafted_weapon.is_empty() and active_slot == 1:
				_swap_slot(2)
			elif not GameState.secondary_weapon.is_empty() and active_slot == 2:
				_swap_slot(3)
			else:
				_swap_slot(1)

	# 3. Pick highest-value 3D target (Exploding Barrel -> Telegraphed Mount -> Intact Tire -> Boss Core/Arms -> Chassis)
	var aim_w: Vector3 = Vector3(0.0, 1.3, 12.0)
	var has_tgt: bool = false

	for p in _projectile_nodes:
		if p != null and p.alive and p.kind == CombatProjectile3D.Kind.ROLLING_HAZARD:
			aim_w = p.global_position
			has_tgt = true
			break

	if not has_tgt and boss_active and _boss_node != null and float(boss.get("hp", 0.0)) > 0.0:
		if int(boss.get("phase", 1)) >= 2:
			aim_w = _boss_node.get_core_world(float(boss.get("crane_ext", 0.0)))
		elif bool(boss.get("left_arm_alive", false)):
			aim_w = _boss_node.get_left_arm_world()
		elif bool(boss.get("right_arm_alive", false)):
			aim_w = _boss_node.get_right_arm_world()
		else:
			aim_w = _boss_node.get_cab_world()
		has_tgt = true

	if not has_tgt:
		for v in _vehicle_nodes:
			if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
				continue
			# Prioritize blowing out intact tires first to showcase dramatic fishtails & Sideswipe Crashes!
			if not v.is_air and not v.is_roadside and not v.left_tire_blown and v.is_semi_flanked_by_lean(lean_x):
				aim_w = v.get_left_tire_world()
			elif not v.is_air and not v.is_roadside and not v.right_tire_blown and v.is_semi_flanked_by_lean(lean_x):
				aim_w = v.get_right_tire_world()
			elif v.state == DuelVehicle3D.DuelState.TELEGRAPHING and v.is_big_attack:
				aim_w = v.get_mount_world()
			else:
				aim_w = v.get_mount_world() if (int(elapsed * 2.0) % 2 == 0) else v.get_center_world()
			has_tgt = true
			break

	if has_tgt and _cam3d != null and not _cam3d.is_position_behind(aim_w):
		var desired_2d: Vector2 = _cam3d.unproject_position(aim_w)
		mouse_pos = mouse_pos.lerp(desired_2d, minf(1.0, dt * 14.0))
		lmb_held = true
	else:
		lmb_held = false

# ==============================================================================
# 2D STATION-WAGON COCKPIT & UNOBSTRUCTED HUD (ZERO POLYGONS!)
# ==============================================================================

func _add_popup(text: String, x: float, y: float, size: int = 24, col: Color = Color.WHITE, burst: bool = false, bg: Color = Color("#ffd23f"), life: float = 0.70, vy: float = -46.0) -> void:
	# Keep popups clear of top HUD/banners (y >= 132) and bottom weapon cards (y <= 544), and stack coinciding popups cleanly!
	var px: float = clampf(x, 165.0, W - 165.0)
	var py: float = clampf(y, 132.0, 544.0)
	for existing_var in popups:
		var ex: Dictionary = existing_var
		if str(ex.get("text", "")) == text and float(ex.get("max_life", 0.7)) - float(ex.get("life", 0.0)) < 0.16:
			return
	for _pass in range(5):
		var hit_overlap: bool = false
		for existing_var in popups:
			var ep: Vector2 = existing_var["pos"]
			if absf(ep.x - px) < 156.0 and absf(ep.y - py) < 30.0:
				hit_overlap = true
				break
		if not hit_overlap:
			break
		py -= 32.0
		if py < 132.0:
			py = minf(544.0, py + 160.0)
	popups.append({
		"text": text, "pos": Vector2(px, py),
		"vel": Vector2(randf_range(-8.0, 8.0), vy),
		"size": size, "color": col, "burst": burst, "bg": bg,
		"life": life, "max_life": life
	})

func _tick_popups_2d(dt: float) -> void:
	for i in range(popups.size() - 1, -1, -1):
		var pop: Dictionary = popups[i]
		pop["pos"] = Vector2(pop["pos"]) + Vector2(pop["vel"]) * dt
		pop["life"] = float(pop["life"]) - dt
		if float(pop["life"]) <= 0.0:
			popups.remove_at(i)

func _draw_box(ci: Control, rect: Rect2, bg: Color, radius: int = 8, border_w: int = 3, border_col: Color = INK) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	ci.draw_style_box(sb, rect)

func _draw_text(ci: Control, text: String, pos: Vector2, font_size: int, fill: Color = Color("#ffd23f"), outline_size: int = 4, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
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
		ci.draw_string_outline(_font, Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline_size, INK)
	ci.draw_string(_font, Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fill)

func _draw_cockpit_and_hud(ci: Control) -> void:
	# 1. 3D Enemy Part Target Bracket & Compact 3D Vehicle Health Bars (projected cleanly from 3D space)
	_draw_3d_world_indicators(ci)

	# 2. Station-Wagon Interior Frame (shifts smoothly with Backseat Slide-Lean A/D & Duck!)
	_draw_station_wagon_cockpit(ci)

	# 3. Painted First-Person 2x4 Weapon / Finger Guns
	_draw_first_person_weapon(ci)

	# 4. Comic Action Popups (using painted fx_comic_explosion.png badge bursts — zero polygons!)
	_draw_popups(ci)

	# 5. Clean Top & Bottom HUD + Top-Glass Callout Tag (NEVER obstructing the center rear window!)
	_draw_unobstructed_hud(ci)

	# 6. Dynamic Crosshair Reticle
	_draw_crosshair(ci)

	if _screen_punch_timer > 0.0:
		var pa: float = _screen_punch_col.a * (_screen_punch_timer / maxf(0.01, _screen_punch_max))
		ci.draw_rect(Rect2(0.0, 0.0, W, H), Color(_screen_punch_col.r, _screen_punch_col.g, _screen_punch_col.b, pa), false, 24.0)

func _draw_3d_world_indicators(ci: Control) -> void:
	if _cam3d == null or duck_amount > 0.70:
		return

	for v in _vehicle_nodes:
		if v == null or v.state == DuelVehicle3D.DuelState.WRECKING:
			continue
		var top_w: Vector3 = v.global_position + Vector3(0.0, (v.height_m * 0.58) if v.is_air else (v.height_m + 0.25), 0.0)
		if _cam3d.is_position_behind(top_w):
			continue
		var sp: Vector2 = _cam3d.unproject_position(top_w)
		if sp.y < 82.0 or sp.y > 580.0:
			continue

		var hp_pct: float = clampf(v.hp / maxf(1.0, v.max_hp), 0.0, 1.0)
		var bw: float = 68.0 if v.vehicle_type != "semi" else 88.0
		ci.draw_rect(Rect2(sp.x - bw * 0.5 - 2.0, sp.y - 6.0, bw + 4.0, 10.0), INK)
		ci.draw_rect(Rect2(sp.x - bw * 0.5, sp.y - 4.0, bw, 6.0), Color("#383028"))
		var bar_c: Color = Color("#52e068") if hp_pct > 0.45 else (Color("#ff9f1c") if hp_pct > 0.22 else Color("#ff3b30"))
		ci.draw_rect(Rect2(sp.x - bw * 0.5, sp.y - 4.0, bw * hp_pct, 6.0), bar_c)

		# Amber Turn-Signal Text Pip or Telegraph Ring
		if v.state == DuelVehicle3D.DuelState.TELEGRAPHING:
			var mw: Vector3 = v.get_mount_world()
			if not _cam3d.is_position_behind(mw):
				var mp: Vector2 = _cam3d.unproject_position(mw)
				var pulse_r: float = 20.0 + sin(elapsed * 18.0) * 4.0
				var ring_c: Color = Color("#ff3b30") if v.is_big_attack else Color("#ffd23f")
				ci.draw_arc(mp, pulse_r, 0.0, TAU, 20, INK, 5.0)
				ci.draw_arc(mp, pulse_r, 0.0, TAU, 20, ring_c, 2.6)

		# Subtle Flanked Tire Bracket on Armored Semi when player Leans A/D!
		if v.has_bullbar_armor and v.is_semi_flanked_by_lean(lean_x):
			var flank_w: Vector3 = v.get_left_tire_world() if lean_x < 0.0 else v.get_right_tire_world()
			var tire_ok: bool = (not v.left_tire_blown) if lean_x < 0.0 else (not v.right_tire_blown)
			if tire_ok and not _cam3d.is_position_behind(flank_w):
				var tp: Vector2 = _cam3d.unproject_position(flank_w)
				ci.draw_arc(tp, 16.0, 0.0, TAU, 16, Color("#ff9f1c"), 2.4)

	if not _hover_part_label.is_empty():
		ci.draw_arc(_hover_part_pos, 18.0, 0.0, TAU, 18, INK, 4.5)
		ci.draw_arc(_hover_part_pos, 18.0, 0.0, TAU, 18, _hover_part_col, 2.4)
		_draw_text(ci, _hover_part_label, _hover_part_pos + Vector2(0.0, -24.0), 13, _hover_part_col, 3)

func _draw_station_wagon_cockpit(ci: Control) -> void:
	var vw: float = maxf(W, ci.size.x)
	var vh: float = maxf(H, ci.size.y)
	var duck_shift_y: float = duck_amount * 455.0
	var cabin_bump_y: float = bump_y * 0.65 + sin(elapsed * 42.0) * 0.9
	# Window parallax: when leaning right (+lean_x), the near window frame shifts left on screen!
	var lean_px: float = -lean_x * 42.0
	var cabin_rot: float = -road_curve * 0.018 - lean_x * 0.012
	var pivot := Vector2(vw * 0.5 + lean_px, vh * 0.5 + cabin_bump_y - duck_shift_y)

	var xf: Transform2D = Transform2D(cabin_rot, pivot) * Transform2D(0.0, -Vector2(vw * 0.5, vh * 0.5))
	ci.draw_set_transform_matrix(xf)

	if dodge_flash > 0.0:
		ci.draw_rect(Rect2(140.0, 110.0, vw - 280.0, vh - 255.0), Color(0.42, 0.95, 0.52, dodge_flash * 0.24))

	var cockpit_tex: Texture2D = PropSpriteLoader.get_highway_tex("cockpit_frame")
	if cockpit_tex != null:
		ci.draw_texture_rect(cockpit_tex, Rect2(-168.0, -124.0, vw + 336.0, vh + 184.0), false)

	var tree_tex: Texture2D = PropSpriteLoader.get_highway_tex("prop_tree")
	if tree_tex != null:
		var t_xf: Transform2D = xf * Transform2D(tree_angle, Vector2(640.0, 104.0))
		ci.draw_set_transform_matrix(t_xf)
		var th: float = 106.0
		var tw: float = th * (float(tree_tex.get_width()) / maxf(1.0, float(tree_tex.get_height())))
		ci.draw_texture_rect(tree_tex, Rect2(-tw * 0.5, 0.0, tw, th), false)

	# 1990s Vinyl & Plaid Bench Seatback when Ducking Behind Cover
	ci.draw_set_transform_matrix(xf)
	var back_y: float = 714.0
	ci.draw_rect(Rect2(-120.0, back_y, W + 240.0, 520.0), Color("#6b4528"))
	ci.draw_line(Vector2(-120.0, back_y), Vector2(W + 120.0, back_y), INK, 5.0)
	var plaid := Color(0.09, 0.07, 0.05, 0.30)
	var cx: float = -80.0
	while cx < W + 80.0:
		ci.draw_line(Vector2(cx, back_y), Vector2(cx, back_y + 520.0), plaid, 4.0)
		cx += 52.0
	var cy: float = back_y + 26.0
	while cy < back_y + 520.0:
		ci.draw_line(Vector2(-120.0, cy), Vector2(W + 120.0, cy), plaid, 4.0)
		cy += 52.0

	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if duck_amount > 0.55:
		_draw_box(ci, Rect2(350.0, 446.0, 580.0, 62.0), Color(0.12, 0.10, 0.08, 0.90), 10, 3)
		_draw_text(ci, "DUCKED BEHIND SEAT — SAFE + CLIP RELOADED!", Vector2(CENTER_X, 466.0), 20, Color("#52e068"), 4)
		var g_txt: String = "PERFECT-DUCK WINDOW ACTIVE!" if duck_hold_time <= 0.55 else "RELEASE [SPACE / S] TO POP UP & FIRE!"
		_draw_text(ci, g_txt, Vector2(CENTER_X, 492.0), 14, Color("#ffd23f"), 3)

func _draw_first_person_weapon(ci: Control) -> void:
	if duck_amount > 0.72:
		return
	var wep: Dictionary = _get_active_weapon()
	var is_finger: bool = bool(wep["is_finger"])
	var sprite_key: String = str(wep["sprite_key"])
	var cfg: Dictionary = WEAPON_DRAW.get(sprite_key, WEAPON_DRAW["wep_finger1"])
	var tex: Texture2D = PropSpriteLoader.get_highway_tex(sprite_key)
	var puff_tex: Texture2D = PropSpriteLoader.get_highway_tex("fx_comic_explosion")

	var aim_ox: float = (mouse_pos.x - CENTER_X) * 0.20 + lean_x * 26.0
	var aim_oy: float = (mouse_pos.y - 380.0) * 0.13
	var aim_ang: float = clampf(atan2(mouse_pos.y - 620.0, mouse_pos.x - 960.0) + PI * 0.88, -0.46, 0.40)
	var stun_drop: float = (110.0 + sin(elapsed * 32.0) * 12.0) if stun_timer > 0.0 else 0.0
	var reload_drop: float = (74.0 + sin(elapsed * 24.0) * 9.0) if reload_timer > 0.0 else 0.0
	var duck_drop: float = duck_amount * 280.0
	var road_bob: float = sin(elapsed * 16.0) * 3.5 + bump_y * 0.85
	var tremble: float = (2.0 + finger_charge_pct * 5.0) if finger_charging else 0.0
	var tx: float = randf_range(-tremble, tremble)
	var ty: float = randf_range(-tremble, tremble)

	var base_x: float = float(cfg["ax"]) + aim_ox + recoil * 28.0 + tx
	var base_y: float = float(cfg["ay"]) + aim_oy + recoil * 26.0 + stun_drop + reload_drop + duck_drop + road_bob + ty
	var rot: float = aim_ang * 0.58 + (0.24 if reload_timer > 0.0 else 0.0)
	var muz_local := Vector2(float(cfg["mx"]), float(cfg["my"]))

	if is_finger and GameState.finger_level >= 3 and tex != null:
		var lx: float = 315.0 + aim_ox * 0.85 - recoil * 24.0 - tx
		var ly: float = 656.0 + aim_oy + recoil * 20.0 + stun_drop + reload_drop + duck_drop - road_bob + ty
		ci.draw_set_transform(Vector2(lx, ly), -aim_ang * 0.58, Vector2(-1.0, 1.0))
		var ldw: float = float(cfg["w"]) * 0.90
		var ldh: float = ldw * (float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
		if muzzle_flash > 0.0 and puff_tex != null:
			ci.draw_texture_rect(puff_tex, Rect2(muz_local.x - 48.0, muz_local.y - 48.0, 96.0, 96.0), false, Color("#ffe047"))
		ci.draw_texture_rect(tex, Rect2(-ldw * 0.56, -ldh * 0.55, ldw, ldh), false)

	ci.draw_set_transform(Vector2(base_x, base_y), rot, Vector2.ONE)
	if muzzle_flash > 0.0 and puff_tex != null:
		var mcol: Color = wep.get("beam_color", Color("#ffd23f"))
		ci.draw_texture_rect(puff_tex, Rect2(muz_local.x - 56.0, muz_local.y - 56.0, 112.0, 112.0), false, mcol.lightened(0.25))
	if tex != null:
		var dw: float = float(cfg["w"])
		var dh: float = dw * (float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
		ci.draw_texture_rect(tex, Rect2(-dw * 0.56, -dh * 0.55, dw, dh), false)

	if is_finger and finger_charging:
		var r_orb: float = 14.0 + finger_charge_pct * 26.0 + (sin(elapsed * 26.0) * 4.0 if finger_charge_ready else 0.0)
		var o_col: Color = Color("#ffd23f") if finger_charge_ready else Color("#5cf2ff")
		ci.draw_circle(muz_local, r_orb * 1.35, Color(o_col.r, o_col.g, o_col.b, 0.35))
		ci.draw_circle(muz_local, r_orb * 0.78, o_col)
		ci.draw_circle(muz_local, r_orb * 0.38, Color.WHITE)
		ci.draw_arc(muz_local, r_orb * 0.82, 0.0, TAU, 20, INK, 2.5)

	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_popups(ci: Control) -> void:
	var puff_tex: Texture2D = PropSpriteLoader.get_highway_tex("fx_comic_explosion")
	for pop in popups:
		var ratio: float = float(pop["life"]) / maxf(0.01, float(pop["max_life"]))
		var a: float = minf(1.0, ratio * 2.2)
		var pos: Vector2 = pop["pos"]
		var fsize: int = int(pop["size"])
		if bool(pop["burst"]) and puff_tex != null:
			var bg: Color = pop["bg"]
			var bsz: float = float(fsize) * 2.3
			ci.draw_texture_rect(puff_tex, Rect2(pos.x - bsz * 0.5, pos.y - bsz * 0.5, bsz, bsz), false, Color(bg.r, bg.g, bg.b, a * 0.88))
		var fg: Color = pop["color"]
		fg.a = a
		_draw_text(ci, str(pop["text"]), pos, fsize, fg, 4)

func _draw_unobstructed_hud(ci: Control) -> void:
	var is_hyper: bool = (hype >= 85.0)
	var is_hyped: bool = (hype >= 50.0)
	var active_cw: Dictionary = _get_slot_weapon_dict(active_slot)
	var show_tape: bool = (active_slot in [2, 3]) and not active_cw.is_empty()

	# 1. TOP-LEFT SURVIVAL, HEARTS, TAPE & HYPE PANEL (y = 8..74)
	_draw_box(ci, Rect2(84.0, 8.0, 366.0, 68.0), Color("#383028"), 10, 3)

	var max_h: int = maxi(5, GameState.max_hearts)
	var h_step: float = 32.0 if max_h >= 6 else 38.0
	for i in range(max_h):
		var filled: bool = (i < GameState.hearts)
		var hx: float = 118.0 + float(i) * h_step
		_draw_text(ci, "♥" if filled else "♡", Vector2(hx, 24.0), 22, Color("#ff4d6d") if filled else Color("#7d7064"), 4)

	if show_tape:
		var max_d: int = maxi(1, int(active_cw.get("max_durability", active_cw.get("durability", 4))))
		var cur_d: int = clampi(int(active_cw.get("durability", max_d)), 0, max_d)
		_draw_box(ci, Rect2(326.0, 12.0, 116.0, 26.0), Color("#25211d"), 6, 2)
		_draw_text(ci, "TP", Vector2(341.0, 25.0), 11, Color("#cfd8df"), 2)
		var gap: float = 2.5
		var pip_w: float = minf(14.0, (78.0 - float(max_d - 1) * gap) / float(max_d))
		for i in range(max_d):
			var pcol: Color = Color("#cfd8df") if i < cur_d else Color("#443c35")
			ci.draw_rect(Rect2(356.0 + float(i) * (pip_w + gap), 17.0, pip_w, 16.0), pcol)
			ci.draw_rect(Rect2(356.0 + float(i) * (pip_w + gap), 17.0, pip_w, 16.0), INK, false, 1.5)

	# Hype Bar + Streak Pill
	var hx0: float = 108.0; var hy0: float = 46.0; var hw: float = 258.0; var hh: float = 22.0
	_draw_box(ci, Rect2(hx0, hy0, hw, hh), Color("#241e19"), 5, 2)
	var h_ratio: float = clampf(hype / 100.0, 0.0, 1.0)
	var h_col: Color = (Color("#ffd23f") if int(elapsed * 14.0) % 2 == 0 else Color("#ff595e")) if is_hyper else (Color("#ff9f1c") if is_hyped else Color("#5cf2ff"))
	if h_ratio > 0.005:
		ci.draw_rect(Rect2(hx0 + 2.0, hy0 + 2.0, (hw - 4.0) * h_ratio, hh - 4.0), h_col)
	ci.draw_line(Vector2(hx0 + hw * 0.50, hy0), Vector2(hx0 + hw * 0.50, hy0 + hh), INK, 2.5)
	ci.draw_line(Vector2(hx0 + hw * 0.85, hy0), Vector2(hx0 + hw * 0.85, hy0 + hh), INK, 2.5)
	_draw_text(ci, "CHILL", Vector2(hx0 + hw * 0.25, hy0 + 11.0), 11, Color.WHITE, 3)
	_draw_text(ci, "HYPED", Vector2(hx0 + hw * 0.675, hy0 + 11.0), 11, Color("#fff8cc"), 3)
	_draw_text(ci, "HYPER!", Vector2(hx0 + hw * 0.925, hy0 + 11.0), 10, Color("#ffd23f"), 3)

	_draw_box(ci, Rect2(372.0, 44.0, 70.0, 25.0), Color("#ff595e") if is_hyper else (Color("#ffd23f") if streak > 0 else Color("#4a4038")), 7, 2)
	_draw_text(ci, "x%d" % streak, Vector2(407.0, 56.0), 16, Color.WHITE if is_hyper else (INK if streak > 0 else Color("#a89b8c")), 2 if is_hyper else 0)

	# Kid Portrait Badge (loads char_kid_idle_0 with char_kid fallback!)
	ci.draw_circle(Vector2(50.0, 44.0), 36.0, Color("#ff595e") if is_hyper else Color("#ffd23f"))
	var kid_tex: Texture2D = PropSpriteLoader.get_side_sprite("char_kid_idle_0")
	if kid_tex == null:
		kid_tex = PropSpriteLoader.get_side_sprite("char_kid")
	if kid_tex != null:
		var ktw: float = float(kid_tex.get_width())
		var kth: float = float(kid_tex.get_height())
		ci.draw_texture_rect_region(kid_tex, Rect2(22.0, 14.0, 56.0, 58.0), Rect2(ktw * 0.16, 0.0, ktw * 0.68, kth * 0.44))
	ci.draw_arc(Vector2(50.0, 44.0), 36.0, 0.0, TAU, 28, INK, 4.0)

	# 2. TOP-CENTER CALIFORNIA ODOMETER & LEAN INDICATOR (y = 8..74)
	_draw_box(ci, Rect2(458.0, 8.0, 368.0, 66.0), Color("#f6eed8"), 10, 3)
	var is_ca1: bool = route_code.begins_with("CA")
	_draw_box(ci, Rect2(466.0, 14.0, 44.0, 22.0), Color("#1b7a46") if is_ca1 else Color("#fffdf5"), 5, 2)
	_draw_text(ci, "CA-1" if is_ca1 else "101", Vector2(488.0, 25.0), 11, Color.WHITE if is_ca1 else INK, 2 if is_ca1 else 0)
	_draw_text(ci, "%s • MILE %d/%d" % [route_code, current_mile, leg_miles_end], Vector2(664.0, 20.0), 12, Color("#6b4528"), 0)
	_draw_text(ci, current_landmark_text, Vector2(664.0, 35.0), 12, Color("#d9483b") if boss_active else INK, 0)

	var prog: float = _get_leg_progress()
	var tx: float = 474.0; var ty: float = 48.0; var tw: float = 336.0; var th: float = 13.0
	ci.draw_rect(Rect2(tx, ty, tw, th), Color("#d9ccb2"))
	ci.draw_rect(Rect2(tx, ty, tw * prog, th), Color("#2a9d5c") if is_ca1 else Color("#e63946"))
	ci.draw_rect(Rect2(tx, ty, tw, th), INK, false, 2.4)
	for m in beat_markers:
		ci.draw_circle(Vector2(tx + tw * m, ty + th * 0.5), 4.8, Color("#ffd23f") if prog >= m else Color("#fffdf5"))
		ci.draw_arc(Vector2(tx + tw * m, ty + th * 0.5), 4.8, 0.0, TAU, 12, INK, 1.8)

	# 3. TOP-RIGHT 2-CURRENCY STRIP (🔧 SCRAP & 💵 CASH) + RELICS & RADIO (y = 8..74)
	_draw_box(ci, Rect2(836.0, 8.0, 430.0, 66.0), Color("#2b231d"), 10, 3)
	_draw_box(ci, Rect2(846.0, 14.0, 118.0, 26.0), Color("#ffd23f"), 6, 2)
	var scrap_icon: Texture2D = PropSpriteLoader.get_ui_icon("shop_scrap_crate")
	if scrap_icon != null:
		ci.draw_texture_rect(scrap_icon, Rect2(850.0, 16.0, 20.0, 20.0), false)
	_draw_text(ci, "SCRAP: %d" % GameState.scrap, Vector2(914.0, 27.0), 13, INK, 0)

	_draw_box(ci, Rect2(972.0, 14.0, 118.0, 26.0), Color("#52e068"), 6, 2)
	_draw_text(ci, "CASH: $%d" % GameState.cash, Vector2(1031.0, 27.0), 13, INK, 0)

	var rad_info: Dictionary = GameState.CAR_RADIOS.get(GameState.car_radio_id, GameState.CAR_RADIOS["surf_spy"])
	var rad_short: String = "99.1 FM" if GameState.car_radio_id == "surf_spy" else ("K-RAD" if GameState.car_radio_id == "skate_punk" else "SYNTH")
	_draw_box(ci, Rect2(1098.0, 14.0, 158.0, 26.0), rad_info.get("color", Color("#4cc9f0")), 6, 2)
	_draw_text(ci, "📻 " + rad_short, Vector2(1177.0, 27.0), 12, INK, 0)

	if GameState.owned_relics.is_empty():
		_draw_text(ci, "[A/D] LEAN SEAT  •  [RMB] REFLECT  •  [SPACE] DUCK", Vector2(1051.0, 56.0), 11, Color("#e8dcc8"), 0)
	else:
		for ri in range(mini(7, GameState.owned_relics.size())):
			var rid: String = GameState.owned_relics[ri]
			var r_def: Dictionary = GameState.RELICS.get(rid, {"icon": "90s", "color": Color("#ffd23f")})
			var rx: float = 846.0 + float(ri) * 58.0
			_draw_box(ci, Rect2(rx, 45.0, 54.0, 22.0), r_def["color"], 5, 2)
			var r_tex: Texture2D = PropSpriteLoader.get_ui_icon("relic_" + rid)
			if r_tex != null:
				ci.draw_texture_rect(r_tex, Rect2(rx + 2.0, 46.0, 19.0, 19.0), false)
				_draw_text(ci, str(r_def["icon"]), Vector2(rx + 36.0, 56.0), 10, INK, 0)

	# 4. COMPACT TOP-GLASS CALLOUT PILL (y = 78..116 — NEVER COVERS THE REAR WINDOW!)
	var has_big: bool = boss_active and float(boss.get("big_charge", 0.0)) > 0.0
	if not has_big:
		for v in _vehicle_nodes:
			if v != null and v.state == DuelVehicle3D.DuelState.TELEGRAPHING and v.is_big_attack:
				has_big = true
				break

	if has_big and duck_amount < 0.58:
		var flash_on: bool = (int(elapsed * 12.0) % 2 == 0)
		_draw_box(ci, Rect2(310.0, 78.0, 660.0, 36.0), Color("#e63946") if flash_on else Color("#ffd23f"), 9, 3)
		_draw_text(ci, "⚠ HEAVY BLAST INCOMING — HOLD [SPACE] FOR PERFECT DUCK (+18 HYPE)! ⚠", Vector2(CENTER_X, 96.0), 15, Color.WHITE if flash_on else INK, 3 if flash_on else 0)
	elif boss_active and not boss.is_empty():
		_draw_goliath_boss_top_bar(ci)
	elif not intro_banner.is_empty() and float(intro_banner.get("timer", 0.0)) > 0.0:
		var a: float = minf(1.0, float(intro_banner["timer"]) * 2.5)
		var acc: Color = intro_banner.get("accent", Color("#ff7b29"))
		var tag_str: String = str(intro_banner.get("tag", "DUEL"))
		var combined: String = "%s  —  %s" % [str(intro_banner.get("title", "")), str(intro_banner.get("tip", ""))]
		var fsz: int = 13
		var text_w: float = 560.0
		if _font != null:
			text_w = _font.get_string_size(combined, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			while text_w > 760.0 and fsz > 10:
				fsz -= 1
				text_w = _font.get_string_size(combined, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		var tag_w: float = 132.0
		var box_w: float = clampf(tag_w + text_w + 38.0, 620.0, 960.0)
		var box_x: float = CENTER_X - box_w * 0.5
		_draw_box(ci, Rect2(box_x, 78.0, box_w, 38.0), Color(0.98, 0.95, 0.86, a * 0.95), 9, 3, Color(INK.r, INK.g, INK.b, a))
		_draw_box(ci, Rect2(box_x + 6.0, 83.0, tag_w, 28.0), Color(acc.r, acc.g, acc.b, a), 6, 2, Color(INK.r, INK.g, INK.b, a))
		_draw_text(ci, tag_str, Vector2(box_x + 6.0 + tag_w * 0.5, 97.0), 12, Color(1, 1, 1, a), 2)
		_draw_text(ci, combined, Vector2(box_x + tag_w + 18.0, 97.0), fsz, Color(INK.r, INK.g, INK.b, a), 0, HORIZONTAL_ALIGNMENT_LEFT)

	# 5. BOTTOM WEAPON CARDS [1][2][3][G] + AMMO/SONIC-SNAP GAUGE + BACKSEAT LEAN PILL
	var has_slot3: bool = not GameState.secondary_weapon.is_empty()
	if has_slot3:
		_draw_weapon_card(ci, Rect2(24.0, 588.0, 102.0, 118.0), 1, active_slot == 1)
		_draw_weapon_card(ci, Rect2(132.0, 588.0, 102.0, 118.0), 2, active_slot == 2)
		_draw_weapon_card(ci, Rect2(240.0, 588.0, 102.0, 118.0), 3, active_slot == 3)
		_draw_throwable_card(ci, Rect2(348.0, 596.0, 88.0, 110.0))
		_draw_ammo_and_lean_bar(ci, 446.0)
	else:
		_draw_weapon_card(ci, Rect2(34.0, 586.0, 110.0, 120.0), 1, active_slot == 1)
		_draw_weapon_card(ci, Rect2(154.0, 586.0, 110.0, 120.0), 2, active_slot == 2)
		_draw_throwable_card(ci, Rect2(274.0, 594.0, 92.0, 112.0))
		_draw_ammo_and_lean_bar(ci, 378.0)

	if GameState.hearts <= 1:
		var pv: float = 0.20 + absf(sin(elapsed * 5.0)) * 0.20
		ci.draw_rect(Rect2(0.0, 0.0, W, H), Color(0.90, 0.20, 0.25, pv), false, 24.0)

func _draw_goliath_boss_top_bar(ci: Control) -> void:
	var bx: float = 260.0; var by: float = 78.0; var bw: float = 760.0; var bh: float = 38.0
	_draw_box(ci, Rect2(bx, by, bw, bh), Color(0.14, 0.11, 0.09, 0.94), 9, 3)
	var cur_phase: int = int(boss.get("phase", 1))
	_draw_text(ci, "GOLIATH MK-IV (P%d)" % cur_phase, Vector2(bx + 14.0, by + 13.0), 12, Color("#ffd23f"), 2, HORIZONTAL_ALIGNMENT_LEFT)

	var l_ok: bool = bool(boss.get("left_arm_alive", false))
	var r_ok: bool = bool(boss.get("right_arm_alive", false))
	var sub_txt: String = "L-SAW:%s  R-SAW:%s  CORE:%s" % [("UP" if l_ok else "OFF"), ("UP" if r_ok else "OFF"), ("2.5x CRIT!" if cur_phase >= 2 else "LOCKED")]
	_draw_text(ci, sub_txt, Vector2(bx + bw - 14.0, by + 13.0), 11, Color("#5cf2ff") if cur_phase >= 2 else Color("#e8dcc8"), 2, HORIZONTAL_ALIGNMENT_RIGHT)

	var bar_x: float = bx + 12.0; var bar_y: float = by + 23.0; var bar_w: float = bw - 24.0; var bar_h: float = 10.0
	var hp_pct: float = clampf(float(boss.get("hp", 0.0)) / maxf(1.0, float(boss.get("max_hp", 1650.0))), 0.0, 1.0)
	ci.draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color("#3c2e27"))
	var b_col: Color = Color("#ff3b3b") if cur_phase == 1 else (Color("#4cc9f0") if cur_phase == 2 else Color("#ff9f1c"))
	ci.draw_rect(Rect2(bar_x, bar_y, bar_w * hp_pct, bar_h), b_col)
	ci.draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), INK, false, 2.0)

func _draw_weapon_card(ci: Control, r: Rect2, slot_num: int, active: bool) -> void:
	_draw_box(ci, r, Color("#fffdf5") if active else Color("#dfd7c3"), 8, 4 if active else 3)
	var cw: Dictionary = _get_slot_weapon_dict(slot_num)
	var inner := Rect2(r.position.x + 8.0, r.position.y + 10.0, r.size.x - 16.0, 68.0)
	ci.draw_rect(inner, Color("#fff0a6") if active else Color("#c6d0d6"))
	ci.draw_rect(inner, INK, false, 2.4)

	_draw_box(ci, Rect2(r.position.x + 4.0, r.position.y - 6.0, 24.0, 20.0), Color("#ff7b29") if active else Color("#555555"), 5, 2)
	_draw_text(ci, str(slot_num), Vector2(r.position.x + 16.0, r.position.y + 4.0), 14, Color.WHITE, 2)

	if slot_num == 1:
		var ftex: Texture2D = PropSpriteLoader.get_highway_tex("wep_finger%d" % clampi(GameState.finger_level, 1, 3))
		WeaponRenderer._draw_fitted_tex(ci, ftex, Rect2(inner.position.x + 4.0, inner.position.y + 4.0, inner.size.x - 8.0, inner.size.y - 8.0))
		_draw_box(ci, Rect2(r.position.x + 10.0, r.end.y - 30.0, r.size.x - 20.0, 22.0), Color("#ffd23f") if finger_charging else Color("#2ec4b6"), 5, 2)
		_draw_text(ci, "RMB REFLECT", Vector2(r.position.x + r.size.x * 0.5, r.end.y - 19.0), 10, INK if finger_charging else Color.WHITE, 0 if finger_charging else 2)
	elif cw.is_empty():
		_draw_text(ci, "FORGE AT", Vector2(r.position.x + r.size.x * 0.5, inner.position.y + 28.0), 11, Color("#197870"), 0)
		_draw_text(ci, "PIT STOP!", Vector2(r.position.x + r.size.x * 0.5, inner.position.y + 44.0), 11, Color("#197870"), 0)
	else:
		var c_stats: Dictionary = _get_weapon_stats_for_slot(slot_num)
		var ctex: Texture2D = PropSpriteLoader.get_highway_tex(str(c_stats["sprite_key"]))
		WeaponRenderer._draw_fitted_tex(ci, ctex, Rect2(inner.position.x + 4.0, inner.position.y + 4.0, inner.size.x - 8.0, inner.size.y - 8.0))
		var max_d: int = maxi(1, int(cw.get("max_durability", cw.get("durability", 4))))
		var cur_d: int = clampi(int(cw.get("durability", max_d)), 0, max_d)
		var gap: float = 2.0
		var pip_w: float = minf(11.0, (r.size.x - 22.0 - float(max_d - 1) * gap) / float(max_d))
		var sx: float = r.position.x + (r.size.x - (float(max_d) * pip_w + float(max_d - 1) * gap)) * 0.5
		for i in range(max_d):
			ci.draw_rect(Rect2(sx + float(i) * (pip_w + gap), r.end.y - 26.0, pip_w, 15.0), Color("#c5cdd4") if i < cur_d else Color("#4a433b"))
			ci.draw_rect(Rect2(sx + float(i) * (pip_w + gap), r.end.y - 26.0, pip_w, 15.0), INK, false, 1.5)

func _draw_throwable_card(ci: Control, r: Rect2) -> void:
	var cnt: int = maxi(0, GameState.grenades)
	var t_type: String = GameState.throwable_type if GameState.THROWABLES.has(GameState.throwable_type) else "fizz_bomb"
	var t_info: Dictionary = GameState.THROWABLES[t_type]
	var t_col: Color = t_info.get("color", Color("#52e068"))
	_draw_box(ci, r, t_col.darkened(0.35) if cnt > 0 else Color("#4f5741"), 9, 3)
	_draw_box(ci, Rect2(r.position.x + 4.0, r.position.y - 6.0, 24.0, 20.0), Color("#ffd23f") if cnt > 0 else Color("#555555"), 5, 2)
	_draw_text(ci, "G", Vector2(r.position.x + 16.0, r.position.y + 4.0), 14, INK if cnt > 0 else Color.WHITE, 0)

	var t_tex: Texture2D = PropSpriteLoader.get_ui_icon("throw_" + t_type)
	WeaponRenderer._draw_fitted_tex(ci, t_tex, Rect2(r.position.x + 14.0, r.position.y + 18.0, r.size.x - 28.0, 56.0), Color.WHITE if cnt > 0 else Color(0.6, 0.6, 0.6, 0.8))
	_draw_text(ci, "x%d/%d" % [cnt, GameState.max_grenades], Vector2(r.position.x + r.size.x * 0.5, r.end.y - 16.0), 14, Color("#fff8cc"), 3)

func _draw_ammo_and_lean_bar(ci: Control, x_pos: float) -> void:
	if duck_amount > 0.62:
		return
	var r := Rect2(x_pos, 616.0, 242.0, 88.0)
	_draw_box(ci, r, Color("#2b231d"), 10, 3)

	# Top Half: Clip / Reload / Sonic-Snap Charge
	var wep: Dictionary = _get_active_weapon()
	if finger_charging:
		_draw_text(ci, "SONIC COUNTER-REFLECT!", Vector2(r.position.x + r.size.x * 0.5, r.position.y + 16.0), 13, Color("#ffd23f") if finger_charge_ready else Color("#5cf2ff"), 3)
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, r.size.x - 28.0, 14.0), Color("#181411"))
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, (r.size.x - 28.0) * finger_charge_pct, 14.0), Color("#ffd23f") if finger_charge_ready else Color("#5cf2ff"))
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, r.size.x - 28.0, 14.0), INK, false, 2.0)
	elif reload_timer > 0.0:
		var pct: float = 1.0 - clampf(reload_timer / maxf(0.01, reload_max), 0.0, 1.0)
		_draw_text(ci, "RELOADING... [SPACE DUCK]", Vector2(r.position.x + r.size.x * 0.5, r.position.y + 16.0), 12, Color("#ffd23f"), 3)
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, (r.size.x - 28.0) * pct, 14.0), Color("#5cf2ff"))
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, r.size.x - 28.0, 14.0), INK, false, 2.0)
	else:
		var max_c: int = maxi(1, int(wep["clip_size"]))
		var cur: int = clampi(int(ammo_by_slot.get(active_slot, max_c)), 0, max_c)
		_draw_text(ci, "%s (%d/%d)" % [str(wep["name"]).left(16), cur, max_c], Vector2(r.position.x + r.size.x * 0.5, r.position.y + 16.0), 12, Color("#fff7dc"), 2)
		var c_ratio: float = float(cur) / float(max_c)
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, r.size.x - 28.0, 14.0), Color("#4a4038"))
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, (r.size.x - 28.0) * c_ratio, 14.0), Color("#ffd23f"))
		ci.draw_rect(Rect2(r.position.x + 14.0, r.position.y + 26.0, r.size.x - 28.0, 14.0), INK, false, 2.0)

	# Bottom Half: Bench-Seat Slide-Lean Gauge ([A] <-- SEAT --> [D])
	var lx: float = r.position.x + 14.0
	var ly: float = r.position.y + 62.0
	var lw: float = r.size.x - 28.0
	_draw_text(ci, "[A] LEAN LEFT       SEAT       LEAN RIGHT [D]", Vector2(r.position.x + r.size.x * 0.5, r.position.y + 51.0), 10, Color("#cfc2b2"), 0)
	ci.draw_rect(Rect2(lx, ly, lw, 12.0), Color("#1e1915"))
	ci.draw_rect(Rect2(lx, ly, lw, 12.0), INK, false, 2.0)
	var u_lean: float = clampf((lean_x / MAX_LEAN_M) * 0.5 + 0.5, 0.0, 1.0)
	var knob_x: float = lx + 8.0 + (lw - 16.0) * u_lean
	ci.draw_circle(Vector2(knob_x, ly + 6.0), 7.5, Color("#4cc9f0") if absf(lean_x) > 0.35 else Color("#ffd23f"))
	ci.draw_arc(Vector2(knob_x, ly + 6.0), 7.5, 0.0, TAU, 14, INK, 2.2)

func _draw_crosshair(ci: Control) -> void:
	if mode != "PLAYING" or duck_amount > 0.65:
		return
	var wep: Dictionary = _get_active_weapon()
	var r: float = clampf(16.0 + float(wep["spread"]) * 0.9, 16.0, 34.0) + (5.0 if muzzle_flash > 0.0 else 0.0)
	var on_part: bool = not _hover_part_label.is_empty()
	var col: Color = _hover_part_col if on_part else (Color("#ffd23f") if finger_charging else Color("#fffdf5"))

	ci.draw_arc(mouse_pos, r, 0.0, TAU, 24, INK, 5.2)
	ci.draw_arc(mouse_pos, r, 0.0, TAU, 24, col, 2.6)
	for d_vec in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var dv: Vector2 = d_vec
		ci.draw_line(mouse_pos + dv * (r - 5.0), mouse_pos + dv * (r + 7.0), INK, 4.5)
		ci.draw_line(mouse_pos + dv * (r - 5.0), mouse_pos + dv * (r + 7.0), col, 2.2)
	ci.draw_circle(mouse_pos, 3.2, col)

# ==============================================================================
# MILESTONE ARRIVAL CARDS, PAUSE MENU & VICTORY/GAMEOVER OVERLAYS (LAYER 40)
# ==============================================================================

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
				relic_bonus_line = "\nBIXBY BRIDGE BONUS RELIC: %s!" % str(GameState.RELICS[picked_r]["name"])
		GameState.reset_hub_timer("diner")
		AudioSynth.play_victory_fanfare()
		_show_milestone_arrival_card(
			"MILE 345 • LEG 2 COMPLETE!",
			"ARRIVED: MONTEREY BAY — ROMAN-CANDLE & POP-ROCKS UNLOCKED!",
			"UNLOCKED: PVC ROMAN-CANDLE POD • POP-ROCKS CLUSTER!   |   DUAL FINGER GUNS LV 3!\nLEG HAUL: +%d 🔧 SCRAP & +$%d CASH%s" % [leg_scrap_earned, leg_cash_earned, relic_bonus_line],
			"PULL INTO MONTEREY CHROME STAR DINER ▶",
			"diner_lot",
			Color("#4cc9f0")
		)
	else:
		_trigger_end_screen(true)

func _make_style(bg: Color, border: Color = INK, bw: int = 4, rad: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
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
	var b := Button.new()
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

func _show_milestone_arrival_card(tag_txt: String, title_txt: String, body_txt: String, btn_txt: String, target_room: String, accent: Color) -> void:
	mode = "MILESTONE"
	milestone_timer = 3.6
	milestone_target_room = target_room
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_clear_overlay()
	_overlay_root.visible = true

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 5, 16))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var tag := Label.new()
	tag.text = tag_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#2a9d5c"))
	tag.add_theme_font_size_override("font_size", 17)
	vb.add_child(tag)

	var title := Label.new()
	title.text = title_txt
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 24)
	vb.add_child(title)

	var desc := Label.new()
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

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8")))
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var h := Label.new()
	h.text = "%s — MILE %d PAUSED" % [route_code, current_mile]
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_color_override("font_color", Color("#d9483b"))
	h.add_theme_font_size_override("font_size", 26)
	vb.add_child(h)

	var resume_btn: Button = _make_btn("RESUME CALIFORNIA HIGHWAY [ESC]", Color("#52e068"))
	resume_btn.pressed.connect(_resume_from_pause)
	vb.add_child(resume_btn)

	var audio_row := HBoxContainer.new()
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

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 5, 16))
	center.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var tag := Label.new()
	tag.text = "GOLIATH MK-IV DEFEATED • LA -> MORRO BAY -> BIG SUR -> GOLDEN GATE -> REDWOODS!" if won else "0 IMAGINATION HEARTS — DAYDREAM BUSTED AT MILE %d!" % current_mile
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_color_override("font_color", Color("#2a9d5c") if won else Color("#e63946"))
	tag.add_theme_font_size_override("font_size", 15)
	vb.add_child(tag)

	var title := Label.new()
	title.text = "WELCOME TO REDWOOD NATIONAL PARK — 615-MILE CALIFORNIA ROAD TRIP COMPLETE!" if won else "BACKSEAT HIGHWAY WIPEOUT!"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", INK)
	title.add_theme_font_size_override("font_size", 24 if won else 30)
	vb.add_child(title)

	var wep1_name: String = str(GameState.crafted_weapon.get("name", "Dual Finger Guns")) if not GameState.crafted_weapon.is_empty() else "Dual Finger Guns Lv %d" % GameState.finger_level
	var wep2_str: String = (" + " + str(GameState.secondary_weapon.get("name", ""))) if not GameState.secondary_weapon.is_empty() else ""

	var stats := Label.new()
	stats.text = (
		"MILES DRIVEN: %d / 615 MI   |   RIVALS WRECKED: %d   |   SIDESWIPE CRASHES: %d\n" % [GameState.total_miles_driven, maxi(GameState.run_kills, total_kills), total_sideswipes]
		+ "COUNTER-REFLECTS: %d   |    DODGES / PERFECT DUCKS: %d   |   STASH: %d 🔧 & $%d\n" % [total_reflects, total_dodges, GameState.scrap, GameState.cash]
		+ "2x4 ARSENAL: %s%s" % [wep1_name, wep2_str]
	)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_color_override("font_color", Color("#4a3726"))
	stats.add_theme_font_size_override("font_size", 15)
	vb.add_child(stats)

	if won:
		var btn_row := HBoxContainer.new()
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
