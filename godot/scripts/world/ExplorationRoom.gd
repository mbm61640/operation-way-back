class_name ExplorationRoom
extends Node3D

# True Godot 4.8 `Node3D` L-Folded Pop-Up Storybook Diorama Stage!
# - Folds every hand-painted 1990s Cartoon Network stage painting at its floor horizon into:
#     1. A real horizontal 3D Floor Deck (`Y = 0.0`, `Z = -2.15m .. +3.25m`) that receives crisp 3D shadows!
#     2. A tall vertical 3D Scenic Back Wall (`Z = -2.15m`) + angled Side Stage Wings!
# - Adds real 3D Midground & Foreground Cutout Props (`prop_toy_chest`, `prop_picket_tire_swing`, `prop_soda_vending`,
#   `prop_gas_pump_island`, `prop_diner_booth`, `prop_redwood_stump`, `prop_2x4_crate`) so KidHero physically walks
#   IN FRONT OF AND BEHIND real 3D objects with true perspective parallax!
# - Adds DirectionalLight3D cast silhouette shadows, warm OmniLight3D lamps/CRT/neon, 3D atmospheric motes,
#   and a theatrical Camera3D with smooth tracking, lookahead, subtle yaw parallax, and trauma shake!
# - Projects crisp comic speech bubbles & `[E]` action tags via `Camera3D.unproject_position()` (ZERO floor circles!).

const SCALE_M: float = 0.012
const Z_BACK: float = -2.15
const Z_WALK_MIN: float = -1.78
const Z_WALK_MAX: float = 2.25
const Z_FLOOR_FRONT: float = 3.45

var room_title: String = "EXPLORATION DIORAMA"
var stage_bg_key: String = ""
var stage_width: float = 1440.0
var stage_bg_height: float = 700.0
var stage_height: float = 766.0
var actor_scale: float = 1.0
var wagon_sprite_h: float = 194.0
var floor_min_x: float = 95.0
var floor_max_x: float = 1360.0
var floor_min_y: float = 525.0
var floor_max_y: float = 715.0
var floor_surface: String = "wood"
var is_outdoor: bool = true
var room_light_tint: Color = Color.WHITE
var sun_color: Color = Color(1.0, 0.96, 0.86)
var sun_energy: float = 1.15
var sun_angles_deg: Vector3 = Vector3(-46.0, -24.0, 0.0)
var entry_spawn_name: String = "default"

var spawn_points: Dictionary = {"default": Vector2(320.0, 560.0)}
var entities: Node3D
var hero: KidHero
var cam3d: Camera3D
var room_time: float = 0.0

var _cam_target_x: float = 0.0
var _cam_cur_x: float = 0.0
var _cam_cur_z: float = 9.45
var _cam_trauma: float = 0.0
var _cam_noise := FastNoiseLite.new()
var _world_ui_layer: CanvasLayer
var _world_ui_canvas: Control

# Automatic tactile 3D cutout upgrades mapped by container/prop id so every room pops in 3D!
const AUTO_3D_PROP_TEX := {
	"bed_toy_chest":         {"tex": "prop_toy_chest",         "h": 1.24, "solid": true},
	"bed_closet_boxes":      {"tex": "prop_2x4_crate",         "h": 1.12, "solid": true},
	"house_couch_cushions":  {"tex": "prop_coffee_table",      "h": 0.96, "solid": true},
	"yard_shed_boxes":       {"tex": "prop_2x4_crate",         "h": 1.10, "solid": true},
	"yard_cooler":           {"tex": "prop_soda_vending",      "h": 1.62, "solid": true},
	"gas_island_boxes":      {"tex": "prop_gas_pump_island",   "h": 1.72, "solid": true},
	"gas_ice_chest":         {"tex": "prop_2x4_crate",         "h": 1.08, "solid": true},
	"mart_freezer":          {"tex": "prop_soda_vending",      "h": 1.68, "solid": true},
	"mart_stock":            {"tex": "prop_2x4_crate",         "h": 1.14, "solid": true},
	"bixby_driftwood_stash": {"tex": "prop_redwood_stump",     "h": 1.45, "solid": true},
	"bixby_tourist_stash":   {"tex": "prop_2x4_crate",         "h": 1.08, "solid": true},
	"diner_alley_boxes":     {"tex": "prop_diner_booth",       "h": 1.34, "solid": true},
	"diner_alley_soda":      {"tex": "prop_soda_vending",      "h": 1.62, "solid": true},
	"diner_takeout":         {"tex": "prop_diner_booth",       "h": 1.32, "solid": true},
	"redwood_logging_stash": {"tex": "prop_2x4_crate",         "h": 1.16, "solid": true},
	"redwood_curio_stash":   {"tex": "prop_redwood_stump",     "h": 1.52, "solid": true}
}

func _ready() -> void:
	_cam_noise.seed = randi()
	_cam_noise.frequency = 1.0
	MusicEngine.set_duck_muffle(0.0)
	MusicEngine.set_mode("EXPLORE")

	entities = Node3D.new()
	entities.name = "Entities3D"
	add_child(entities)

	build_room()
	stage_height = maxf(720.0, 66.0 + stage_bg_height)
	_infer_indoor_outdoor()

	_build_3d_environment_and_lights()
	_build_l_fold_diorama_stage()
	_build_auto_foreground_parallax_layers()
	_build_auto_rival_sabotage_vehicle()

	hero = KidHero.new()
	hero.name = "KidHero"
	hero.floor_surface = floor_surface
	var default_sp: Vector2 = spawn_points.get("default", Vector2(stage_width * 0.5, (floor_min_y + floor_max_y) * 0.5))
	var sp_2d: Vector2 = spawn_points.get(entry_spawn_name, default_sp)
	hero.position = stage_to_world3d(sp_2d)
	entities.add_child(hero)

	var min_x3: float = _px_to_world_x(floor_min_x)
	var max_x3: float = _px_to_world_x(floor_max_x)
	hero.configure_bounds_3d(min_x3, max_x3, Z_WALK_MIN, Z_WALK_MAX, actor_scale)
	hero.set_light_tint(room_light_tint)

	for child in entities.get_children():
		if child is NpcCharacter:
			var npc_node := child as NpcCharacter
			npc_node.configure_scale_3d(actor_scale)
			npc_node.set_light_tint(room_light_tint)
		elif child is InteractiveProp:
			(child as InteractiveProp).set_light_tint(room_light_tint)

	_build_camera_3d()
	_build_world_ui_overlay()

	if not Juice.trauma_added.is_connected(_on_juice_trauma):
		Juice.trauma_added.connect(_on_juice_trauma)

func _exit_tree() -> void:
	if Juice.trauma_added.is_connected(_on_juice_trauma):
		Juice.trauma_added.disconnect(_on_juice_trauma)

func _on_juice_trauma(amount: float, _dir: Vector2) -> void:
	_cam_trauma = minf(1.0, _cam_trauma + amount)

func build_room() -> void:
	pass

func _infer_indoor_outdoor() -> void:
	if stage_bg_key in ["bedroom", "kid_bedroom", "house_interior", "mini_mart", "diner_interior"]:
		is_outdoor = false
		sun_angles_deg = Vector3(-42.0, 26.0, 0.0)
		sun_energy = 0.76
	else:
		is_outdoor = true
		if stage_bg_key == "redwood_outpost":
			sun_color = Color(1.0, 0.93, 0.76)
			sun_energy = 0.88
			sun_angles_deg = Vector3(-52.0, -18.0, 0.0)
		elif stage_bg_key == "bixby_overlook":
			sun_color = Color(1.0, 0.97, 0.90)
			sun_energy = 0.90
			sun_angles_deg = Vector3(-48.0, -32.0, 0.0)
		else:
			sun_color = Color(1.0, 0.96, 0.85)
			sun_energy = 0.86
			sun_angles_deg = Vector3(-48.0, -24.0, 0.0)

func _px_to_world_x(px_x: float) -> float:
	return (px_x - stage_width * 0.5) * SCALE_M

func stage_to_world3d(pt: Vector2, y_lift: float = 0.0) -> Vector3:
	var wx: float = _px_to_world_x(pt.x)
	var t_z: float = clampf((pt.y - floor_min_y) / maxf(1.0, floor_max_y - floor_min_y), -0.10, 1.15)
	var wz: float = lerpf(Z_WALK_MIN, Z_WALK_MAX, t_z)
	return Vector3(wx, y_lift, wz)

# ---- 1. 3D ENVIRONMENT, SKY, DIRECTIONAL SHADOWS & ATMOSPHERIC PARTICLES ----

func _build_3d_environment_and_lights() -> void:
	var is_web: bool = OS.has_feature("web")
	if is_web:
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		get_viewport().scaling_3d_scale = 0.85

	var sky_mat := ProceduralSkyMaterial.new()
	if is_outdoor:
		if stage_bg_key == "redwood_outpost":
			sky_mat.sky_top_color = Color("#2f6b55")
			sky_mat.sky_horizon_color = Color("#88b892")
		elif stage_bg_key == "bixby_overlook":
			sky_mat.sky_top_color = Color("#2f82c4")
			sky_mat.sky_horizon_color = Color("#9ad9f5")
		else:
			sky_mat.sky_top_color = Color("#3a92d8")
			sky_mat.sky_horizon_color = Color("#9ee4ff")
		sky_mat.ground_bottom_color = Color("#2b231b")
		sky_mat.ground_horizon_color = Color("#6e5d4a")
	else:
		sky_mat.sky_top_color = Color("#3b2d22")
		sky_mat.sky_horizon_color = Color("#6e5540")
		sky_mat.ground_bottom_color = Color("#1c1510")
		sky_mat.ground_horizon_color = Color("#3b2d22")

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	if is_web:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("#f0e8d8")
	else:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_sky_contribution = 0.50
	env.ambient_light_energy = 0.34
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = false
	env.adjustment_enabled = false
	env.fog_enabled = false

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = sun_angles_deg
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	sun.shadow_enabled = not is_web
	sun.directional_shadow_max_distance = 32.0
	sun.shadow_opacity = 0.74
	add_child(sun)

	# Stage-specific dynamic 3D Point Lights (CRT glow, Arcade neon, Wurlitzer jukebox, Gas canopy, Sunbeams!)
	if stage_bg_key in ["bedroom", "kid_bedroom"]:
		_add_omni_light(Vector3(-4.2, 2.4, -0.6), Color("#ffe4a0"), 1.35, 6.5) # Morning window sunbeam
		_add_omni_light(Vector3(-0.5, 1.2, -1.3), Color("#5cf2ff"), 0.95, 3.8) # 16-Bit SNES CRT glow
	elif stage_bg_key == "house_interior":
		_add_omni_light(Vector3(1.8, 2.5, -0.8), Color("#fff1c2"), 1.25, 7.0)  # Kitchen patio sun
	elif stage_bg_key == "mini_mart":
		_add_omni_light(Vector3(3.8, 1.6, -1.2), Color("#ff477e"), 1.35, 4.4)  # Arcade cabinet neon
		_add_omni_light(Vector3(1.8, 1.8, -1.2), Color("#4cc9f0"), 1.15, 4.8)  # Cold soda cooler glow
	elif stage_bg_key == "diner_interior":
		_add_omni_light(Vector3(3.4, 1.7, -1.1), Color("#ff66d8"), 1.40, 5.2)  # Wurlitzer Jukebox neon
		_add_omni_light(Vector3(0.4, 2.2, -0.6), Color("#ffd23f"), 1.15, 6.0)  # Warm chrome diner lamps
	elif stage_bg_key in ["gas_lot", "gas_station_lot"]:
		_add_omni_light(Vector3(-0.8, 2.8, -0.2), Color("#fff4cc"), 1.10, 7.5) # Surf-Gas canopy light

	# 3D Floating Sunbeam Dust Motes / Coastal Sea-Mist / Redwood Forest Pollen!
	var motes := CPUParticles3D.new()
	motes.position = Vector3(0.0, 2.2, 0.4)
	motes.amount = 18 if is_web else 32
	motes.lifetime = 4.5
	motes.preprocess = 2.0
	motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(9.5, 2.2, 2.6)
	motes.direction = Vector3(0.3, 0.15, 0.1)
	motes.spread = 90.0
	motes.initial_velocity_min = 0.08
	motes.initial_velocity_max = 0.24
	motes.gravity = Vector3(0.0, 0.02, 0.0)
	motes.scale_amount_min = 0.55
	motes.scale_amount_max = 1.15
	var qm := QuadMesh.new()
	qm.size = Vector2(0.07, 0.07)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(1.0, 0.96, 0.80, 0.42) if stage_bg_key != "bixby_overlook" else Color(0.88, 0.97, 1.0, 0.44)
	qm.material = sm
	motes.mesh = qm
	add_child(motes)

func _add_omni_light(pos: Vector3, col: Color, energy: float, rng: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	add_child(l)

# ---- 2. L-FOLDED PAINTED 3D FLOOR DECK, SCENIC BACK WALL & SIDE WINGS ----

func _build_l_fold_diorama_stage() -> void:
	var bg_tex: Texture2D = PropSpriteLoader.get_side_bg(stage_bg_key)
	var world_w: float = stage_width * SCALE_M + 2.4
	var horizon_v: float = clampf((floor_min_y - 66.0) / maxf(1.0, stage_bg_height), 0.60, 0.83)
	var wall_h: float = maxf(5.6, stage_bg_height * horizon_v * SCALE_M * 1.16)
	var floor_depth: float = Z_FLOOR_FRONT - Z_BACK

	var surf_shader: Shader = load("res://shaders/diorama_stage_surface.gdshader")

	# A. Horizontal 3D Floor Deck (Y = 0.0) + StaticBody3D Physics Floor for KidHero & Bouncing RigidBody3D Loot!
	var floor_body := StaticBody3D.new()
	floor_body.name = "DioramaFloorBody3D"
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var fcol := CollisionShape3D.new()
	var fbox := BoxShape3D.new()
	fbox.size = Vector3(world_w + 4.0, 0.40, floor_depth + 4.0)
	fcol.shape = fbox
	fcol.position = Vector3(0.0, -0.20, (Z_BACK + Z_FLOOR_FRONT) * 0.5)
	floor_body.add_child(fcol)
	add_child(floor_body)

	var floor_mesh_inst := MeshInstance3D.new()
	var fplane := PlaneMesh.new()
	fplane.size = Vector2(world_w, floor_depth)
	floor_mesh_inst.mesh = fplane
	floor_mesh_inst.position = Vector3(0.0, 0.0, (Z_BACK + Z_FLOOR_FRONT) * 0.5)
	floor_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var floor_mat := ShaderMaterial.new()
	floor_mat.shader = surf_shader
	if bg_tex != null:
		floor_mat.set_shader_parameter("albedo_tex", bg_tex)
	floor_mat.set_shader_parameter("tint_color", room_light_tint)
	floor_mat.set_shader_parameter("uv_offset", Vector2(0.0, horizon_v))
	floor_mat.set_shader_parameter("uv_scale", Vector2(1.0, 1.0 - horizon_v))
	floor_mat.set_shader_parameter("unlit_floor", 0.16)
	floor_mat.set_shader_parameter("crease_ao", 0.28)
	floor_mat.set_shader_parameter("is_floor", true)
	floor_mesh_inst.material_override = floor_mat
	add_child(floor_mesh_inst)

	# B. Vertical 3D Scenic Back Wall (pitched back -3.5 deg for rich theatrical depth!)
	var wall_mesh_inst := MeshInstance3D.new()
	var wquad := QuadMesh.new()
	wquad.size = Vector2(world_w, wall_h)
	wall_mesh_inst.mesh = wquad
	wall_mesh_inst.position = Vector3(0.0, wall_h * 0.49, Z_BACK)
	wall_mesh_inst.rotation_degrees.x = -3.0
	wall_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var wall_mat := ShaderMaterial.new()
	wall_mat.shader = surf_shader
	if bg_tex != null:
		wall_mat.set_shader_parameter("albedo_tex", bg_tex)
	wall_mat.set_shader_parameter("tint_color", room_light_tint)
	wall_mat.set_shader_parameter("uv_offset", Vector2(0.0, 0.0))
	wall_mat.set_shader_parameter("uv_scale", Vector2(1.0, horizon_v))
	wall_mat.set_shader_parameter("unlit_floor", 0.24)
	wall_mat.set_shader_parameter("crease_ao", 0.24)
	wall_mat.set_shader_parameter("is_floor", false)
	wall_mesh_inst.material_override = wall_mat
	add_child(wall_mesh_inst)

	# C. Outer Diorama Side Framing Wings (angled outward beyond world_w so they never intrude into the 16:9 frame)
	for side_s: float in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wing_q := QuadMesh.new()
		wing_q.size = Vector2(floor_depth + 2.0, wall_h + 1.5)
		wing.mesh = wing_q
		wing.position = Vector3(side_s * (world_w * 0.5 + 0.45), wall_h * 0.46, (Z_BACK + Z_FLOOR_FRONT) * 0.5)
		wing.rotation_degrees.y = -side_s * 96.0
		var wm := StandardMaterial3D.new()
		wm.albedo_color = Color("#1b140f")
		wm.roughness = 1.0
		wm.cull_mode = BaseMaterial3D.CULL_DISABLED
		wing.material_override = wm
		add_child(wing)

# ---- 3. MULTI-PLANE FOREGROUND 3D PARALLAX PROPS & RIVAL PARKING-LOT SABOTAGE ----

func add_foreground_cutout_3d(tex_key: String, world_pos: Vector3, height_m: float = 1.65, sway: float = 0.0) -> MeshInstance3D:
	var tex: Texture2D = PropSpriteLoader.get_diorama_prop(tex_key)
	if tex == null:
		tex = PropSpriteLoader.get_highway_tex(tex_key)
	if tex == null:
		return null
	var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(height_m * aspect, height_m)
	mi.mesh = qm
	mi.position = world_pos + Vector3(0.0, height_m * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("tint_color", room_light_tint.darkened(0.08))
	sm.set_shader_parameter("ambient_boost", 0.12)
	sm.set_shader_parameter("wind_sway", sway)
	mi.material_override = sm
	add_child(mi)
	return mi

func _build_auto_foreground_parallax_layers() -> void:
	# Places genuine foreground 3D cutout silhouettes at Z = +2.85m so as the camera tracks KidHero,
	# foreground fences, diner booths, crates & redwood ferns sweep across the lens in rich 3D parallax!
	match stage_bg_key:
		"home_yard":
			add_foreground_cutout_3d("prop_picket_tire_swing", Vector3(-6.2, -0.18, 2.84), 1.92, 0.05)
			add_foreground_cutout_3d("prop_picket_tire_swing", Vector3(-2.7, -0.24, 2.92), 1.72, 0.04)
		"gas_lot", "gas_station_lot":
			add_foreground_cutout_3d("prop_2x4_crate", Vector3(-6.2, -0.15, 2.85), 1.15)
		"bixby_overlook":
			add_foreground_cutout_3d("prop_redwood_stump", Vector3(-5.8, -0.22, 2.88), 1.65, 0.04)
		"diner_lot":
			add_foreground_cutout_3d("prop_diner_booth", Vector3(-5.6, -0.20, 2.86), 1.38)
		"diner_interior":
			add_foreground_cutout_3d("prop_diner_booth", Vector3(-4.8, -0.22, 2.82), 1.42)
		"redwood_outpost":
			add_foreground_cutout_3d("prop_redwood_stump", Vector3(-6.1, -0.20, 2.88), 1.95, 0.06)
			add_foreground_cutout_3d("prop_redwood_stump", Vector3(5.9, -0.22, 2.92), 1.85, 0.06)

func _build_auto_rival_sabotage_vehicle() -> void:
	# Systemic Exploration <-> Highway Combat Bridge:
	# Every exterior departure stage parks an idling Rival Ambush Vehicle in 3D that you can SABOTAGE!
	var cfg: Dictionary = {}
	match stage_bg_key:
		"home_yard":
			cfg = {"id": "sabotage_la_sedan", "tex": "enemy_sedan", "x": 815.0, "y": 738.0, "h": 1.68, "target": "RIVAL TAILGATER SEDAN", "prompt": "SABOTAGE RIVAL SEDAN TIRE!"}
		"gas_lot", "gas_station_lot":
			cfg = {"id": "sabotage_morro_police", "tex": "enemy_police", "x": 385.0, "y": 718.0, "h": 1.68, "target": "TRUANCY PATROL CRUISER", "prompt": "PRANK PATROL CRUISER TIRE!"}
		"bixby_overlook":
			cfg = {"id": "sabotage_bixby_minivan", "tex": "enemy_minivan", "x": 585.0, "y": 706.0, "h": 1.78, "target": "RIVAL ROCKET MINIVAN", "prompt": "JAM RIVAL MINIVAN LAUNCHER!"}
		"diner_lot":
			cfg = {"id": "sabotage_diner_minivan", "tex": "enemy_minivan", "x": 645.0, "y": 722.0, "h": 1.78, "target": "MONTEREY CONVOY MINIVAN", "prompt": "SABOTAGE RIVAL MINIVAN!"}
		"redwood_outpost":
			cfg = {"id": "sabotage_redwood_semi", "tex": "enemy_semi", "x": 565.0, "y": 718.0, "h": 2.25, "target": "GOLIATH ESCORT SEMI", "prompt": "UNSCREW LOGGING SEMI VALVE!"}
	if cfg.is_empty():
		return

	var p := InteractiveProp.new()
	p.prop_id = str(cfg["id"])
	p.prop_kind = "sabotage_vehicle"
	p.diorama_tex_key = str(cfg["tex"])
	p.render_mode = "diorama_3d"
	p.label_text = str(cfg["prompt"])
	p.sabotage_target_label = str(cfg["target"])
	p.repeatable = false
	p.solid = true
	p.world_height_3d = float(cfg["h"])
	p.body_extents_3d = Vector3(1.55, 1.35, 0.72)
	p.interact_radius_3d = 2.05
	p.position = stage_to_world3d(Vector2(float(cfg["x"]), float(cfg["y"])))
	entities.add_child(p)

# ---- 4. THEATRICAL 3D CAMERA RIG (SMOOTH FOLLOW, LOOKAHEAD, ORBIT PARALLAX & TRAUMA) ----

func _build_camera_3d() -> void:
	cam3d = Camera3D.new()
	cam3d.fov = 34.0
	cam3d.near = 0.15
	cam3d.far = 90.0
	var start_x: float = hero.position.x if hero != null else 0.0
	_cam_cur_x = _clamp_camera_x(start_x)
	_cam_target_x = _cam_cur_x
	cam3d.position = Vector3(_cam_cur_x, 3.38, 9.35)
	add_child(cam3d)
	cam3d.look_at(Vector3(_cam_cur_x, 1.48, -0.35), Vector3.UP)
	cam3d.make_current()

func _clamp_camera_x(raw_x: float) -> float:
	var half_stage: float = (stage_width * SCALE_M + 2.4) * 0.5
	var half_view: float = 6.72
	var max_pan: float = maxf(0.05, half_stage - half_view)
	return clampf(raw_x, -max_pan, max_pan)

func _process(delta: float) -> void:
	room_time += delta
	if cam3d != null and hero != null:
		var lookahead_x: float = clampf(hero.velocity.x * 0.28, -0.95, 0.95)
		_cam_target_x = _clamp_camera_x(hero.position.x + lookahead_x)
		var smooth_t: float = 1.0 - exp(-6.5 * delta)
		_cam_cur_x = lerpf(_cam_cur_x, _cam_target_x, smooth_t)
		var target_z: float = 9.25 + clampf(hero.position.z * 0.22, -0.28, 0.42)
		_cam_cur_z = lerpf(_cam_cur_z, target_z, smooth_t)

		cam3d.position = Vector3(_cam_cur_x, 3.36, _cam_cur_z)
		# Subtle horizontal diorama yaw shift toward hero, clamped so frustum never peeks past the painted back wall!
		var half_stage: float = (stage_width * SCALE_M + 2.4) * 0.5
		var max_aim: float = maxf(0.05, half_stage - 6.42)
		var aim_x: float = clampf(lerpf(_cam_cur_x, hero.position.x, 0.20), -max_aim, max_aim)
		cam3d.look_at(Vector3(aim_x, 1.46, -0.38), Vector3.UP)

		if _cam_trauma > 0.0:
			_cam_trauma = maxf(0.0, _cam_trauma - 1.8 * delta)
			var s: float = _cam_trauma * _cam_trauma
			var nt: float = room_time * 22.0
			cam3d.h_offset = 0.24 * s * _cam_noise.get_noise_2d(nt, 0.0)
			cam3d.v_offset = 0.18 * s * _cam_noise.get_noise_2d(0.0, nt)
		else:
			cam3d.h_offset = 0.0
			cam3d.v_offset = 0.0

	if _world_ui_canvas != null:
		_world_ui_canvas.queue_redraw()

# ---- 5. DIEGETIC 2D COMIC SPEECH & PROMPT OVERLAY (UNPROJECTED FROM 3D ACTORS) ----

class _DioramaWorldUICanvas extends Control:
	var room_ref: ExplorationRoom = null

	func _draw_pill(center: Vector2, txt: String, bg: Color, fg: Color, fsize: int = 12) -> void:
		var font: Font = ThemeDB.fallback_font
		var tsz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var w: float = tsz.x + 18.0
		var h: float = tsz.y + 10.0
		var vw: float = maxf(1280.0, size.x)
		var rx: float = clampf(center.x - w * 0.5, 14.0, maxf(14.0, vw - w - 14.0))
		var ry: float = clampf(center.y - h * 0.5, 76.0, 680.0 - h)
		var r := Rect2(rx, ry, w, h)
		var sh := StyleBoxFlat.new()
		sh.bg_color = Color(0.05, 0.03, 0.02, 0.42)
		sh.set_corner_radius_all(6)
		draw_style_box(sh, Rect2(r.position + Vector2(2.0, 3.0), r.size))
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = Color("#16110d")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		draw_style_box(sb, r)
		draw_string(font, Vector2(r.position.x + 9.0, r.position.y + h * 0.5 + tsz.y * 0.32), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, fg)

	func _draw() -> void:
		if room_ref == null or room_ref.cam3d == null or GameState.modal_open:
			return
		var cam: Camera3D = room_ref.cam3d

		# 1. NPC Nametags, Speech Bubbles & Highlight Prompts
		for node in room_ref.get_tree().get_nodes_in_group("diorama_npcs"):
			var npc := node as NpcCharacter
			if npc == null:
				continue
			var wpt: Vector3 = npc.get_ui_world_anchor()
			if cam.is_position_behind(wpt):
				continue
			var spt: Vector2 = cam.unproject_position(wpt)
			spt.x = clampf(spt.x, 90.0, 1190.0)
			spt.y = clampf(spt.y, 82.0, 660.0)

			var tag_bg: Color = Color("#ffd23f") if npc.highlighted else (Color("#2ec4b6") if npc.vendor_id != "" else Color("#fff8e4"))
			var tag_txt: String = ("★ %s ★" % npc.display_name) if npc.vendor_id != "" else npc.display_name
			_draw_pill(spt, tag_txt, tag_bg, Color("#16110d"), 11)

			if npc.highlighted:
				var prompt: String = "[E] SHOP %s" % npc.display_name if npc.vendor_id != "" else "[E] TALK TO %s" % npc.display_name
				_draw_pill(spt + Vector2(0.0, -26.0), prompt, Color("#ffd23f"), Color("#16110d"), 12)

			if npc.speech_text != "":
				var by: float = -54.0 if npc.highlighted else -30.0
				var bg: Color = Color("#ff595e") if npc.speech_urgent == 3 else (Color("#fff0a6") if npc.speech_urgent == 2 else Color("#fffdf5"))
				var fg: Color = Color.WHITE if npc.speech_urgent == 3 else Color("#16110d")
				_draw_pill(spt + Vector2(0.0, by), npc.speech_text, bg, fg, 12)

		# 2. Highlighted Interactive 3D Prop Action Tag & Rummage Pop-Words (NO idle clutter!)
		for node in room_ref.get_tree().get_nodes_in_group("diorama_props"):
			var prop := node as InteractiveProp
			if prop == null:
				continue
			var show_rummage: bool = prop.rummage_timer > 0.0
			var show_tag: bool = prop.highlighted and prop.can_interact()
			var show_sabotage_badge: bool = (prop.prop_kind == "sabotage_vehicle" and prop.can_interact())
			var show_wagon_badge: bool = (prop.prop_kind == "wagon")
			if not show_rummage and not show_tag and not show_sabotage_badge and not show_wagon_badge:
				continue

			var wpt: Vector3 = prop.get_ui_world_anchor()
			if cam.is_position_behind(wpt):
				continue
			var spt: Vector2 = cam.unproject_position(wpt)
			spt.x = clampf(spt.x, 95.0, 1185.0)
			spt.y = clampf(spt.y, 84.0, 665.0)

			if show_rummage:
				var lift: float = (1.0 - prop.rummage_timer) * 26.0
				_draw_pill(spt + Vector2(0.0, -lift), prop.rummage_word, Color("#52e068"), Color("#16110d"), 13)
			elif show_tag:
				var col: Color = prop._get_highlight_color()
				_draw_pill(spt, "[E] " + prop.label_text, col, Color("#16110d"), 12)
			elif show_sabotage_badge:
				var bob: float = sin(room_ref.room_time * 4.2) * 4.0
				_draw_pill(spt + Vector2(0.0, bob), "⚠ RIVAL CAR!", Color("#ff477e"), Color.WHITE, 11)
			elif show_wagon_badge:
				var bob2: float = sin(room_ref.room_time * 3.4) * 3.5
				_draw_pill(spt + Vector2(0.0, bob2), "🚗 WAY-BACK!", Color("#ffd23f"), Color("#16110d"), 11)

func _build_world_ui_overlay() -> void:
	_world_ui_layer = CanvasLayer.new()
	_world_ui_layer.layer = 5
	add_child(_world_ui_layer)
	_world_ui_canvas = _DioramaWorldUICanvas.new()
	_world_ui_canvas.room_ref = self
	_world_ui_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world_ui_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_ui_layer.add_child(_world_ui_canvas)

# ---- 6. STAGE BUILDER API (100% COMPATIBLE WITH ALL 9 CALIFORNIA STAGE SCRIPTS!) ----

func add_wall(_rect: Rect2) -> void:
	pass

func _configure_auto_3d_prop(p: InteractiveProp, id: String, pos_2d: Vector2) -> void:
	if AUTO_3D_PROP_TEX.has(id):
		var cfg: Dictionary = AUTO_3D_PROP_TEX[id]
		p.diorama_tex_key = str(cfg["tex"])
		p.world_height_3d = float(cfg["h"])
		p.solid = bool(cfg["solid"])
		p.render_mode = "diorama_3d"
		p.body_extents_3d = Vector3(0.85, p.world_height_3d * 0.85, 0.44)
		# Pull 3D furniture slightly forward off the back wall so KidHero can walk behind & around it!
		var base_3d: Vector3 = stage_to_world3d(pos_2d)
		base_3d.z = clampf(base_3d.z + 0.48, -1.15, 1.65)
		p.position = base_3d
	else:
		p.position = stage_to_world3d(pos_2d)

func add_container(id: String, pos: Vector2, style: String, label: String, mat: String = "", qty: int = 1, mode: String = "hotspot", p_loot_id: String = "") -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "container"
	p.prop_style = style
	p.render_mode = mode
	p.label_text = label
	if p_loot_id != "":
		p.loot_id = p_loot_id
	elif GameState.LOOT_CATALOG.has(mat):
		p.loot_id = mat
	else:
		p.reward_mat = mat
		p.reward_qty = qty
	_configure_auto_3d_prop(p, id, pos)
	entities.add_child(p)
	return p

func add_loot_spot(id: String, pos: Vector2, label: String, p_loot_id: String, mode: String = "hotspot", style: String = "boxes") -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "container"
	p.prop_style = style
	p.render_mode = mode
	p.label_text = label
	p.loot_id = p_loot_id
	_configure_auto_3d_prop(p, id, pos)
	entities.add_child(p)
	return p

func add_event_spot(id: String, pos: Vector2, label: String, p_badge_color: Color, on_use: Callable, repeatable: bool = true) -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_id = id
	p.prop_kind = "event"
	p.prop_style = "event"
	p.render_mode = "hotspot"
	p.label_text = label
	p.badge_color = p_badge_color
	p.on_use_callback = on_use
	p.repeatable = repeatable
	p.position = stage_to_world3d(pos)
	entities.add_child(p)
	return p

func add_door(pos: Vector2, label: String, to_room: String, to_spawn: String = "default") -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_kind = "door"
	p.prop_style = "door"
	p.render_mode = "hotspot"
	p.label_text = label
	p.target_room = to_room
	p.target_spawn = to_spawn
	p.interact_radius_3d = 1.48
	p.position = stage_to_world3d(pos)
	entities.add_child(p)
	return p

func add_workbench(pos: Vector2, label: String = "USE 2x4 ARMORY", mode: String = "hotspot") -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_kind = "workbench"
	p.prop_style = "workbench"
	p.render_mode = mode
	p.label_text = label
	p.interact_radius_3d = 1.62
	p.position = stage_to_world3d(pos)
	p.interacted.connect(_on_workbench_interacted)
	entities.add_child(p)
	return p

func add_wagon(pos: Vector2) -> InteractiveProp:
	var p := InteractiveProp.new()
	p.prop_kind = "wagon"
	p.prop_style = "wagon"
	p.render_mode = "side_sprite"
	p.label_text = "HOP IN WAY-BACK!"
	p.solid = true
	p.world_height_3d = clampf(wagon_sprite_h * SCALE_M * 1.06, 2.05, 2.48)
	p.body_extents_3d = Vector3(2.85, 1.55, 0.86)
	p.interact_offset_3d = Vector3(-1.55, 0.0, 0.12)
	p.interact_radius_3d = 2.25
	p.position = stage_to_world3d(pos)
	p.interacted.connect(_on_wagon_interacted)
	entities.add_child(p)
	return p

func add_npc(id: String, p_name: String, pos: Vector2, lines: Array, vendor: String = "", calling_dad: bool = false) -> NpcCharacter:
	var npc := NpcCharacter.new()
	npc.setup(id, p_name, stage_to_world3d(pos), lines, vendor, calling_dad)
	npc.talked_to.connect(_on_npc_talked)
	entities.add_child(npc)
	return npc

func _on_workbench_interacted(_prop: InteractiveProp, _player: Node) -> void:
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_forge"):
		hud.call("open_forge", GameState.current_hub == "home")

func _on_wagon_interacted(_prop: InteractiveProp, _player: Node) -> void:
	AudioSynth.play_door()
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud != null and hud.has_method("open_roadtrip_map"):
		hud.call("open_roadtrip_map")

func _on_npc_talked(npc_id: String, npc_name: String, lines: Array) -> void:
	var hud: Node = get_tree().get_first_node_in_group("exploration_hud")
	if hud == null:
		return
	if npc_id == "rick" or npc_id == "flo" or npc_id == "ranger":
		if hud.has_method("open_vendor"):
			var greet: String = str(lines[0]) if not lines.is_empty() else "Welcome!"
			hud.call("open_vendor", npc_id, npc_name, greet)
	elif hud.has_method("open_dialogue"):
		hud.call("open_dialogue", npc_name, lines)
