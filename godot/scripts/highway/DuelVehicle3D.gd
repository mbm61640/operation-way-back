class_name DuelVehicle3D
extends Node3D

# OPERATION: WAY-BACK! — Dimensional 3D KND Vehicle Duelist (Godot 4.8)
# - Dynamic 3-Angle 3D Perspective (`3/4 Left-Side-Front`, `Dead-Front`, `3/4 Right-Side-Front`) driven by real
#   Camera3D viewing angle + lane position + player [A]/[D] backseat lean + active lane-cut steering!
# - 5-Slice 3D Volumetric Extrusion Stack (~0.70m chassis thickness + pitch-black Cartoon Network ink backplate)
# - Grounded Under-Chassis Asphalt Contact Shadow + 4-Tire Contact Patches + Warm Dual Headlight Road Pools!
# - 3 Targetable 3D Sub-Zones (LEFT TIRE, RIGHT TIRE, WEAPON MOUNT) + MAIN CHASSIS & 1.25s 3D shoulder wreck spin-out.

const GroundFxShader: Shader = preload("res://shaders/vehicle_ground_fx.gdshader")

enum DuelState {
	ENTERING,
	CRUISING,
	TELEGRAPHING,
	ATTACKING,
	RECOVERING,
	STUNNED,
	WRECKING
}

var vehicle_id: int = 1
var vehicle_type: String = "sedan" # "sedan", "minivan", "police", "semi", "chopper", "taco_turret", "pelican_perch", "logging_tower"
var is_air: bool = false
var is_roadside: bool = false
var has_bullbar_armor: bool = false

var state: DuelState = DuelState.ENTERING
var state_timer: float = 0.0
var active_attack: String = ""
var is_big_attack: bool = false
var attack_toggle: int = 0
var burst_remaining: int = 0
var burst_timer: float = 0.0
var spotlight_side: float = -1.0 # -1.0 = left half of window, +1.0 = right half

# 3D Highway Coordinates (lat_m: - = screen-left, + = screen-right; z_m: distance behind tailgate)
var lane_idx: int = 1
var current_lat_m: float = 0.0
var target_lat_m: float = 0.0
var pending_lane_idx: int = -1
var lateral_vel: float = 0.0

var z_m: float = 34.0
var cruise_z_m: float = 9.5
var min_z_m: float = 6.8
var max_z_m: float = 13.8
var z_vel: float = 0.0
var altitude_m: float = 0.0

# Dimensions in 3D meters
var width_m: float = 2.35
var width_front_m: float = 2.35
var width_3q_m: float = 2.75
var height_m: float = 2.35
var half_width: float = 1.15

# Health & 3 Destructible Sub-Zones
var hp: float = 150.0
var max_hp: float = 150.0
var left_tire_hp: float = 50.0
var left_tire_max: float = 50.0
var left_tire_blown: bool = false
var right_tire_hp: float = 50.0
var right_tire_max: float = 50.0
var right_tire_blown: bool = false
var mount_hp: float = 58.0
var mount_max: float = 58.0
var mount_shattered: bool = false

# Status timers & physics motion
var blinker_timer: float = 0.0
var blinker_dir: float = 0.0 # -1 = left blinker, +1 = right blinker
var lane_change_cd: float = 2.8
var attack_cd: float = 1.65
var jam_timer: float = 0.0
var sap_timer: float = 0.0
var burn_timer: float = 0.0
var burn_accum: float = 0.0
var blind_timer: float = 0.0
var sideswipe_cd: float = 0.0
var life_timer: float = 99.0

var body_roll: float = 0.0
var wheelie_pitch: float = 0.0
var body_yaw: float = 0.0
var recoil_z: float = 0.0
var hit_flash: float = 0.0
var wreck_timer: float = 0.0
var wreck_dir: float = 1.0
var wreck_puff_timer: float = 0.0
var seed_val: float = 0.0

# Multi-Angle & Volumetric 3D Child Visual Nodes
var tex_front: Texture2D = null
var tex_3q: Texture2D = null
var _view_sector: int = 0 # 0 = front, -1 = left-lane 3/4 (grille left, side right), +1 = right-lane 3/4 (flipped)
var _view_pop: float = 0.0

var visual_pivot: Node3D = null
var body_flip_holder: Node3D = null
var body_mesh: MeshInstance3D = null
var body_mat: ShaderMaterial = null
var depth_slices: Array[MeshInstance3D] = []
var depth_mat: ShaderMaterial = null
var backplate_mesh: MeshInstance3D = null
var backplate_mat: ShaderMaterial = null

var ground_shadow_mesh: MeshInstance3D = null
var ground_shadow_mat: ShaderMaterial = null
var headlight_pool_mesh: MeshInstance3D = null
var headlight_pool_mat: ShaderMaterial = null

var blinker_mesh: MeshInstance3D = null
var blinker_mat: StandardMaterial3D = null
var tell_light: OmniLight3D = null
var police_light: OmniLight3D = null
var beam_mesh: MeshInstance3D = null
var beam_mat: ShaderMaterial = null

var left_rim_sparks: CPUParticles3D = null
var right_rim_sparks: CPUParticles3D = null
var left_skid_trail: Trail3D = null
var right_skid_trail: Trail3D = null
var smoke_particles: CPUParticles3D = null

# Live backwards-compatible Dictionary synced every frame for Main.gd / HUD / Autopilot
var sync_dict: Dictionary = {}

func setup_vehicle(
	p_id: int,
	p_type: String,
	p_lane_idx: int,
	p_leg_index: int,
	cutout_shader: Shader,
	beam_shader: Shader,
	start_z_override: float = -1.0,
	roadside_side: float = 1.0
) -> void:
	vehicle_id = p_id
	vehicle_type = p_type
	lane_idx = p_lane_idx
	seed_val = randf() * 100.0

	is_air = (vehicle_type == "chopper")
	is_roadside = vehicle_type in ["taco_turret", "pelican_perch", "logging_tower"]
	has_bullbar_armor = (vehicle_type == "semi")

	var leg_scale: float = 1.0 + float(p_leg_index) * 0.18
	var tex_key: String = "enemy_sedan"

	match vehicle_type:
		"sedan":
			tex_key = "enemy_sedan"
			height_m = 2.44
			hp = roundf(365.0 * leg_scale)
			left_tire_hp = roundf(96.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(115.0 * leg_scale)
			min_z_m = 6.4
			max_z_m = 10.8
			attack_cd = randf_range(0.65, 1.05)
		"minivan":
			tex_key = "enemy_minivan"
			height_m = 2.58
			hp = roundf(495.0 * leg_scale)
			left_tire_hp = roundf(118.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(138.0 * leg_scale)
			min_z_m = 7.4
			max_z_m = 12.2
			attack_cd = randf_range(0.70, 1.10)
		"police":
			tex_key = "enemy_police"
			height_m = 2.38
			hp = roundf(460.0 * leg_scale)
			left_tire_hp = roundf(112.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(132.0 * leg_scale)
			min_z_m = 7.8
			max_z_m = 12.8
			attack_cd = randf_range(0.65, 1.05)
		"semi":
			tex_key = "enemy_semi"
			height_m = 3.48
			hp = roundf(810.0 * leg_scale)
			left_tire_hp = roundf(148.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(185.0 * leg_scale)
			min_z_m = 8.8
			max_z_m = 13.8
			attack_cd = randf_range(0.85, 1.25)
		"chopper":
			tex_key = "enemy_chopper"
			height_m = 2.34
			altitude_m = 4.05
			hp = roundf(640.0 * leg_scale)
			left_tire_hp = 0.0
			right_tire_hp = 0.0
			mount_hp = roundf(165.0 * leg_scale)
			min_z_m = 9.4
			max_z_m = 14.4
			attack_cd = randf_range(0.75, 1.15)
		"taco_turret", "logging_tower":
			tex_key = "enemy_taco"
			height_m = 2.78
			hp = roundf(185.0 * leg_scale)
			mount_hp = roundf(80.0 * leg_scale)
			min_z_m = 7.0
			max_z_m = 18.0
			life_timer = 11.5
			attack_cd = 0.90
		"pelican_perch":
			tex_key = "hwy_pelican_turret"
			height_m = 2.82
			hp = roundf(185.0 * leg_scale)
			mount_hp = roundf(80.0 * leg_scale)
			min_z_m = 7.0
			max_z_m = 18.0
			life_timer = 11.5
			attack_cd = 0.90

	max_hp = hp
	left_tire_max = maxf(1.0, left_tire_hp)
	right_tire_max = maxf(1.0, right_tire_hp)
	mount_max = maxf(1.0, mount_hp)

	if is_roadside:
		current_lat_m = roadside_side * 6.85
		target_lat_m = current_lat_m
		cruise_z_m = 11.5
		z_m = start_z_override if start_z_override > 0.0 else 4.5
		state = DuelState.CRUISING
	elif is_air:
		var air_lanes: Array[float] = HighwayWorld3D.AIR_OFFSETS_M
		lane_idx = clampi(lane_idx, 0, air_lanes.size() - 1)
		current_lat_m = air_lanes[lane_idx]
		target_lat_m = current_lat_m
		cruise_z_m = randf_range(min_z_m, max_z_m)
		z_m = start_z_override if start_z_override > 0.0 else 28.0
	else:
		var g_lanes: Array[float] = HighwayWorld3D.LANE_OFFSETS_M
		lane_idx = clampi(lane_idx, 0, g_lanes.size() - 1)
		current_lat_m = g_lanes[lane_idx]
		target_lat_m = current_lat_m
		cruise_z_m = randf_range(min_z_m, max_z_m)
		z_m = start_z_override if start_z_override > 0.0 else 30.0

	_build_3d_rig(tex_key, cutout_shader, beam_shader)
	_update_3d_perspective_sector(0.0, true)
	_refresh_sync_dict(Vector2(640.0, 360.0), Vector2(640.0, 310.0), 64.0, 36.0)

func _build_3d_rig(tex_key: String, cutout_shader: Shader, beam_shader: Shader) -> void:
	var is_web: bool = OS.has_feature("web")
	tex_front = PropSpriteLoader.get_highway_tex(tex_key)
	if not is_air and not is_roadside:
		tex_3q = PropSpriteLoader.get_highway_tex(tex_key + "_3q")

	var aspect_f: float = 1.0
	if tex_front != null:
		aspect_f = float(tex_front.get_width()) / maxf(1.0, float(tex_front.get_height()))
	width_front_m = height_m * aspect_f

	if tex_3q != null:
		var aspect_3q: float = float(tex_3q.get_width()) / maxf(1.0, float(tex_3q.get_height()))
		width_3q_m = height_m * aspect_3q
	else:
		width_3q_m = width_front_m

	width_m = width_front_m
	half_width = width_front_m * 0.46

	# 1. Grounded Under-Chassis Asphalt Contact Shadow + 4-Tire Contact Patches!
	if GroundFxShader != null:
		ground_shadow_mesh = MeshInstance3D.new()
		ground_shadow_mesh.name = "AsphaltContactShadow3D"
		var sq := PlaneMesh.new()
		var sh_len: float = 4.2 if vehicle_type == "semi" else (2.4 if is_roadside else 2.9)
		sq.size = Vector2(width_front_m * 1.04, sh_len)
		ground_shadow_mesh.mesh = sq
		ground_shadow_mesh.position = Vector3(0.0, 0.035, 0.08)
		ground_shadow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ground_shadow_mat = ShaderMaterial.new()
		ground_shadow_mat.shader = GroundFxShader
		ground_shadow_mat.set_shader_parameter(&"effect_mode", 0)
		var sh_alpha: float = 0.50 if is_air else 0.88
		ground_shadow_mat.set_shader_parameter(&"tint_color", Color(0.035, 0.03, 0.03, sh_alpha))
		ground_shadow_mesh.material_override = ground_shadow_mat
		add_child(ground_shadow_mesh)

		# 2. Warm Dual Headlight Road Pools ahead of front bumper on the 3D asphalt!
		if not is_air and not is_roadside:
			headlight_pool_mesh = MeshInstance3D.new()
			headlight_pool_mesh.name = "HeadlightRoadPool3D"
			var hq := PlaneMesh.new()
			hq.size = Vector2(width_front_m * 1.08, 3.1)
			headlight_pool_mesh.mesh = hq
			headlight_pool_mesh.position = Vector3(0.0, 0.042, -1.65)
			headlight_pool_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			headlight_pool_mat = ShaderMaterial.new()
			headlight_pool_mat.shader = GroundFxShader
			headlight_pool_mat.set_shader_parameter(&"effect_mode", 1)
			headlight_pool_mat.set_shader_parameter(&"tint_color", Color(1.0, 0.88, 0.46, 0.26))
			headlight_pool_mesh.material_override = headlight_pool_mat
			add_child(headlight_pool_mesh)

	visual_pivot = Node3D.new()
	visual_pivot.name = "VisualPivot"
	add_child(visual_pivot)

	body_flip_holder = Node3D.new()
	body_flip_holder.name = "BodyFlipHolder"
	visual_pivot.add_child(body_flip_holder)

	var y_center: float = 0.0 if is_air else height_m * 0.47

	# 3. Primary Hand-Painted Front / 3-Quarter Gouache Face
	body_mesh = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(width_m, height_m)
	q.center_offset = Vector3(0.0, y_center, 0.0)
	body_mesh.mesh = q
	body_mesh.rotation.y = PI
	body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if is_web else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	if cutout_shader != null and tex_front != null:
		body_mat = ShaderMaterial.new()
		body_mat.shader = cutout_shader
		body_mat.set_shader_parameter(&"albedo_tex", tex_front)
		body_mat.set_shader_parameter(&"alpha_cutoff", 0.46)
		body_mat.set_shader_parameter(&"ambient_boost", 0.56)
		body_mesh.material_override = body_mat
	body_flip_holder.add_child(body_mesh)

	# 4. Subtle 0.06m Comic-Ink Silhouette Rim Backplate (casts full 3D shadow with zero ghost-accordion echo!)
	if cutout_shader != null and tex_front != null:
		backplate_mat = ShaderMaterial.new()
		backplate_mat.shader = cutout_shader
		backplate_mat.set_shader_parameter(&"albedo_tex", tex_front)
		backplate_mat.set_shader_parameter(&"tint_color", Color(0.065, 0.05, 0.04, 1.0))
		backplate_mat.set_shader_parameter(&"alpha_cutoff", 0.46)
		backplate_mat.set_shader_parameter(&"ambient_boost", 0.04)

		backplate_mesh = MeshInstance3D.new()
		var bq_back := QuadMesh.new()
		bq_back.size = Vector2(width_m * 1.016, height_m * 1.016)
		bq_back.center_offset = Vector3(0.0, y_center, 0.0)
		backplate_mesh.mesh = bq_back
		backplate_mesh.rotation.y = PI
		backplate_mesh.position = Vector3(0.0, 0.0, 0.05)
		backplate_mesh.material_override = backplate_mat
		backplate_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if is_web else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		body_flip_holder.add_child(backplate_mesh)

	# 5. 3D Amber Turn-Signal Blinker Quad
	blinker_mesh = MeshInstance3D.new()
	var bq := QuadMesh.new()
	bq.size = Vector2(0.42, 0.28)
	blinker_mesh.mesh = bq
	blinker_mesh.rotation.y = PI
	blinker_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blinker_mat = StandardMaterial3D.new()
	blinker_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blinker_mat.albedo_color = Color(1.0, 0.72, 0.08, 0.95)
	blinker_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blinker_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	blinker_mesh.material_override = blinker_mat
	blinker_mesh.visible = false
	visual_pivot.add_child(blinker_mesh)

	# 6. Telegraph / Headlight Flare OmniLight3D
	tell_light = OmniLight3D.new()
	tell_light.position = Vector3(0.0, height_m * 0.65, -0.55)
	tell_light.omni_range = 7.5
	tell_light.light_energy = 0.0
	tell_light.shadow_enabled = false
	visual_pivot.add_child(tell_light)

	# 7. Truancy Police Cruiser Real Red & Blue 3D Highway Strobe Light
	if vehicle_type == "police":
		police_light = OmniLight3D.new()
		police_light.position = Vector3(0.0, height_m * 0.92, -0.35)
		police_light.omni_range = 12.5
		police_light.light_energy = 2.6
		police_light.light_color = Color("#ff2a3a")
		police_light.shadow_enabled = false
		visual_pivot.add_child(police_light)

	# 8. 3D Volumetric Spotlight Cone (Police) / Search-Beam (Chopper)
	if (vehicle_type == "police" or vehicle_type == "chopper") and beam_shader != null:
		beam_mesh = MeshInstance3D.new()
		var cm := QuadMesh.new()
		cm.size = Vector2(2.6, 11.5)
		cm.center_offset = Vector3(0.0, -5.75, 0.0)
		beam_mesh.mesh = cm
		beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam_mat = ShaderMaterial.new()
		beam_mat.shader = beam_shader
		beam_mat.set_shader_parameter(&"effect_kind", 0)
		var bcol := Color(0.35, 0.88, 1.0, 0.55) if vehicle_type == "police" else Color(1.0, 0.22, 0.22, 0.68)
		beam_mat.set_shader_parameter(&"beam_color", bcol)
		beam_mat.set_shader_parameter(&"energy", 2.1)
		beam_mesh.material_override = beam_mat
		beam_mesh.visible = false
		add_child(beam_mesh)

	# 9. Wheel Rim Sparks & Dark Skidmark Trail3D nodes (activated on Tire Blowout!)
	if not is_air and not is_roadside:
		left_rim_sparks = _create_rim_spark_emitter(Vector3(half_width * 0.72, 0.22, -0.20))
		right_rim_sparks = _create_rim_spark_emitter(Vector3(-half_width * 0.72, 0.22, -0.20))
		left_skid_trail = _create_skid_trail(Vector3(half_width * 0.72, 0.06, 0.10))
		right_skid_trail = _create_skid_trail(Vector3(-half_width * 0.72, 0.06, 0.10))

	smoke_particles = _create_wreck_smoke_emitter()

func _update_3d_perspective_sector(cam_lat_m: float, force: bool = false) -> void:
	if is_roadside:
		return
	var rel_lat: float = current_lat_m - cam_lat_m
	var view_angle: float = atan2(rel_lat, maxf(4.5, z_m)) + lateral_vel * 0.045

	if is_air:
		# enemy_chopper.png is already painted in 3/4 view (nose left, tail right): flip cleanly toward center!
		var air_flip: bool = (view_angle > 0.08)
		if body_flip_holder != null:
			body_flip_holder.scale.x = -1.0 if air_flip else 1.0
		return

	if tex_3q == null:
		return

	var desired_sector: int = _view_sector
	if _view_sector == 0:
		if view_angle > 0.145:
			desired_sector = 1
		elif view_angle < -0.145:
			desired_sector = -1
	elif _view_sector == 1:
		if view_angle < -0.145:
			desired_sector = -1
		elif view_angle < 0.088:
			desired_sector = 0
	elif _view_sector == -1:
		if view_angle > 0.145:
			desired_sector = 1
		elif view_angle > -0.088:
			desired_sector = 0

	if not force and desired_sector == _view_sector:
		return

	_view_sector = desired_sector
	if not force:
		_view_pop = 1.0

	var use_3q: bool = (_view_sector != 0)
	var active_tex: Texture2D = tex_3q if use_3q else tex_front
	width_m = width_3q_m if use_3q else width_front_m

	if body_mat != null and active_tex != null:
		body_mat.set_shader_parameter(&"albedo_tex", active_tex)
	if depth_mat != null and active_tex != null:
		depth_mat.set_shader_parameter(&"albedo_tex", active_tex)
	if backplate_mat != null and active_tex != null:
		backplate_mat.set_shader_parameter(&"albedo_tex", active_tex)

	var q_main: QuadMesh = body_mesh.mesh as QuadMesh if body_mesh != null else null
	if q_main != null:
		q_main.size = Vector2(width_m, height_m)

	if backplate_mesh != null:
		var bq_b: QuadMesh = backplate_mesh.mesh as QuadMesh
		if bq_b != null:
			bq_b.size = Vector2(width_m * 1.016, height_m * 1.016)
		backplate_mesh.position = Vector3(0.0, 0.0, 0.05)

	if body_flip_holder != null:
		# Raw _3q sprite has front grille on screen-left & side doors receding toward screen-right (sector -1).
		# Sector +1 (right lane / turning right) mirrors X so front grille is on screen-right & side doors converge inward!
		body_flip_holder.scale.x = -1.0 if (_view_sector == 1) else 1.0

func _create_rim_spark_emitter(local_pos: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = local_pos
	p.emitting = false
	p.amount = 14
	p.lifetime = 0.26
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.direction = Vector3(0.0, 0.65, 1.0)
	p.spread = 48.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 9.0
	p.gravity = Vector3(0.0, -16.0, 0.0)

	var grad := Gradient.new()
	grad.set_color(0, Color("#ffd23f"))
	grad.set_color(1, Color(1.0, 0.35, 0.05, 0.0))
	p.color_ramp = grad

	var qm := QuadMesh.new()
	qm.size = Vector2(0.15, 0.15)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = sm
	p.mesh = qm
	add_child(p)
	return p

func _create_skid_trail(local_pos: Vector3) -> Trail3D:
	var holder := Node3D.new()
	holder.position = local_pos
	add_child(holder)

	var tr := Trail3D.new()
	tr.emitting = false
	tr.limit_mode = Trail3D.LIMIT_MODE_LIFETIME
	tr.lifetime = 0.55
	tr.width = 0.34
	tr.min_section_length = 0.12
	tr.mesh_alignment = LineBase3D.MESH_ALIGNMENT_BILLBOARD
	tr.material_mode = LineBase3D.MATERIAL_MODE_MIX
	var grad := Gradient.new()
	grad.set_color(0, Color(0.10, 0.09, 0.09, 0.78))
	grad.set_color(1, Color(0.12, 0.11, 0.11, 0.0))
	tr.color_gradient = grad
	holder.add_child(tr)
	return tr

func _create_wreck_smoke_emitter() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = Vector3(0.0, height_m * 0.45, 0.0)
	p.emitting = false
	p.amount = 12
	p.lifetime = 0.55
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.direction = Vector3(0.0, 1.0, 0.4)
	p.spread = 52.0
	p.initial_velocity_min = 2.4
	p.initial_velocity_max = 5.2
	p.gravity = Vector3(0.0, 2.8, 3.5)
	p.scale_amount_min = 0.55
	p.scale_amount_max = 1.15

	var grad := Gradient.new()
	grad.set_color(0, Color(0.22, 0.17, 0.14, 0.72))
	grad.set_color(1, Color(0.14, 0.11, 0.10, 0.0))
	p.color_ramp = grad

	var qm := QuadMesh.new()
	qm.size = Vector2(0.22, 0.22)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = sm
	p.mesh = qm
	add_child(p)
	return p

# ---- 3D TARGETABLE SUB-ZONES IN WORLD SPACE ----

func get_center_world() -> Vector3:
	return global_position + Vector3(0.0, 0.0 if is_air else height_m * 0.46, 0.0)

func get_mount_world() -> Vector3:
	if is_air:
		return global_position + Vector3(0.0, -height_m * 0.18, -0.25)
	elif vehicle_type == "minivan":
		return global_position + Vector3(0.0, height_m * 0.80, -0.20)
	elif vehicle_type == "semi":
		return global_position + Vector3(0.0, height_m * 0.80, -0.25)
	return global_position + Vector3(0.0, height_m * 0.80, -0.20)

func get_left_tire_world() -> Vector3:
	return global_position + Vector3(half_width * 0.76, 0.42, -0.22)

func get_right_tire_world() -> Vector3:
	return global_position + Vector3(-half_width * 0.76, 0.42, -0.22)

func is_semi_flanked_by_lean(player_lean_m: float) -> bool:
	if not has_bullbar_armor:
		return true
	return absf(player_lean_m - current_lat_m * 0.35) >= 0.42

func apply_lateral_shove(lat_impulse_mps: float) -> void:
	if is_roadside or state == DuelState.WRECKING:
		return
	lateral_vel = clampf(lateral_vel + lat_impulse_mps, -13.5, 13.5)
	body_roll = clampf(body_roll + lat_impulse_mps * 0.035, -0.35, 0.35)

func apply_foam_blind(duration: float = 2.5) -> void:
	if is_roadside or state == DuelState.WRECKING:
		return
	blind_timer = maxf(blind_timer, duration)
	if state == DuelState.TELEGRAPHING and not is_big_attack:
		cancel_telegraph(1.1)

func cancel_telegraph(stun_duration: float = 2.2) -> void:
	is_big_attack = false
	active_attack = ""
	burst_remaining = 0
	if beam_mesh != null:
		beam_mesh.visible = false
	if tell_light != null:
		tell_light.light_energy = 0.0
	if body_mat != null:
		body_mat.set_shader_parameter(&"highlight", 0.0)
	state = DuelState.STUNNED
	state_timer = stun_duration
	attack_cd = randf_range(1.6, 2.3)

func queue_lane_change(new_lane_idx: int, lanes_arr: Array[float]) -> void:
	var clamped: int = clampi(new_lane_idx, 0, lanes_arr.size() - 1)
	if clamped == lane_idx or blinker_timer > 0.0:
		return
	pending_lane_idx = clamped
	var next_lat: float = lanes_arr[clamped]
	blinker_dir = -1.0 if next_lat < current_lat_m else 1.0
	blinker_timer = 0.75

func begin_telegraph(attack_id: String, windup_sec: float, big_hit: bool = false, p_spotlight_side: float = -1.0) -> void:
	state = DuelState.TELEGRAPHING
	active_attack = attack_id
	state_timer = windup_sec
	is_big_attack = big_hit
	spotlight_side = p_spotlight_side
	attack_toggle += 1

func begin_wreck(push_lat_dir: float = 0.0) -> void:
	if state == DuelState.WRECKING:
		return
	state = DuelState.WRECKING
	wreck_timer = 1.25
	wreck_puff_timer = 0.02
	is_big_attack = false
	active_attack = ""
	if beam_mesh != null:
		beam_mesh.visible = false
	if blinker_mesh != null:
		blinker_mesh.visible = false
	if headlight_pool_mesh != null:
		headlight_pool_mesh.visible = false
	if tell_light != null:
		tell_light.light_energy = 0.0
	if body_mat != null:
		body_mat.set_shader_parameter(&"highlight", 0.0)
	if smoke_particles != null:
		smoke_particles.emitting = true

	if absf(push_lat_dir) > 0.1:
		wreck_dir = signf(push_lat_dir)
	else:
		wreck_dir = 1.0 if current_lat_m >= 0.0 else -1.0

	lateral_vel = wreck_dir * 9.8
	z_vel = 7.5

func tick_duelist(
	dt: float,
	elapsed: float,
	world: HighwayWorld3D,
	cam: Camera3D,
	road_speed_mps: float
) -> Dictionary:
	var evt: Dictionary = {}

	hit_flash = maxf(0.0, hit_flash - dt * 8.5)
	jam_timer = maxf(0.0, jam_timer - dt)
	sap_timer = maxf(0.0, sap_timer - dt)
	sideswipe_cd = maxf(0.0, sideswipe_cd - dt)
	recoil_z = move_toward(recoil_z, 0.0, dt * 6.5)
	_view_pop = maxf(0.0, _view_pop - dt * 13.0)

	if body_mat != null:
		body_mat.set_shader_parameter(&"flash", clampf(hit_flash, 0.0, 1.0))
		if sap_timer > 0.0:
			body_mat.set_shader_parameter(&"tint_color", Color(0.82, 0.96, 0.58, 1.0))
		elif blind_timer > 0.0:
			body_mat.set_shader_parameter(&"tint_color", Color(0.68, 1.0, 0.78, 1.0))
		else:
			body_mat.set_shader_parameter(&"tint_color", Color.WHITE)

	if ground_shadow_mat != null:
		ground_shadow_mat.set_shader_parameter(&"left_tire_ok", 0.35 if left_tire_blown else 1.0)
		ground_shadow_mat.set_shader_parameter(&"right_tire_ok", 0.35 if right_tire_blown else 1.0)

	if headlight_pool_mat != null:
		if state == DuelState.TELEGRAPHING:
			var hcol := Color(1.0, 0.32, 0.24, 0.62) if is_big_attack else Color(1.0, 0.88, 0.36, 0.58)
			headlight_pool_mat.set_shader_parameter(&"tint_color", hcol)
		else:
			headlight_pool_mat.set_shader_parameter(&"tint_color", Color(1.0, 0.88, 0.46, 0.26))

	if police_light != null:
		var red_phase: bool = (int(elapsed * 13.0) % 2 == 0)
		police_light.light_color = Color("#ff2638") if red_phase else Color("#2979ff")
		police_light.light_energy = 3.4 if state == DuelState.TELEGRAPHING else 2.2

	var cam_lat_m: float = -cam.global_position.x if cam != null else 0.0
	_update_3d_perspective_sector(cam_lat_m, false)

	# 1. DRAMATIC 1.25s 3D WRECKAGE SPIN-OUT OFF THE SHOULDER!
	if state == DuelState.WRECKING:
		wreck_timer -= dt
		wreck_puff_timer -= dt
		z_vel += 17.5 * dt
		z_m += z_vel * dt
		current_lat_m += lateral_vel * dt
		lateral_vel = move_toward(lateral_vel, wreck_dir * 4.5, dt * 4.0)
		body_yaw += wreck_dir * 3.6 * dt
		body_roll += wreck_dir * 1.15 * dt
		if is_air:
			altitude_m = maxf(0.3, altitude_m - 3.4 * dt)

		if world != null:
			global_position = world.get_road_point(z_m, current_lat_m, altitude_m)
			if ground_shadow_mesh != null:
				ground_shadow_mesh.position.y = (0.035 - altitude_m) if is_air else 0.035
		if visual_pivot != null:
			visual_pivot.rotation = Vector3(wheelie_pitch, body_yaw, body_roll)

		if wreck_puff_timer <= 0.0:
			wreck_puff_timer = 0.24
			evt["wreck_puff"] = get_center_world()
		if wreck_timer <= 0.0:
			evt["wreck_done"] = true
		_update_projected_coords(cam)
		return evt

	# Burn DoT
	if burn_timer > 0.0:
		burn_timer -= dt
		burn_accum += dt
		if burn_accum >= 0.45:
			burn_accum = 0.0
			evt["burn_tick"] = 8.0

	# 2. ROADSIDE TURRET MOTION
	if is_roadside:
		life_timer -= dt
		z_m += road_speed_mps * dt * 0.48
		if world != null:
			global_position = world.get_road_point(z_m, current_lat_m, 0.0)
		if z_m > 58.0 or life_timer <= 0.0:
			evt["despawn"] = true
			return evt

		if jam_timer <= 0.0:
			if state == DuelState.TELEGRAPHING:
				state_timer -= dt
				if body_mat != null:
					body_mat.set_shader_parameter(&"highlight", 0.85)
				if state_timer <= 0.0:
					if body_mat != null:
						body_mat.set_shader_parameter(&"highlight", 0.0)
					state = DuelState.CRUISING
					attack_cd = randf_range(2.1, 2.8)
					evt["fire_attack"] = "turret_lob"
			else:
				attack_cd -= dt
				if attack_cd <= 0.0 and z_m >= 7.0 and z_m <= 32.0:
					begin_telegraph("turret_lob", 0.80, false)
		_update_projected_coords(cam)
		return evt

	# 3. AMBER TURN-SIGNAL BLINKER TELL (0.75s before lane change!)
	if blinker_timer > 0.0:
		blinker_timer -= dt
		var blink_on: bool = (int(blinker_timer * 13.0) % 2 == 0)
		if blinker_mesh != null:
			blinker_mesh.visible = blink_on and not is_air
			blinker_mesh.position = Vector3(-blinker_dir * half_width * 0.78, height_m * 0.42, -0.32)
		if blinker_timer <= 0.0:
			if blinker_mesh != null:
				blinker_mesh.visible = false
			if pending_lane_idx >= 0:
				lane_idx = pending_lane_idx
				pending_lane_idx = -1
				var lanes_arr: Array[float] = HighwayWorld3D.AIR_OFFSETS_M if is_air else HighwayWorld3D.LANE_OFFSETS_M
				target_lat_m = lanes_arr[clampi(lane_idx, 0, lanes_arr.size() - 1)]
	else:
		if blinker_mesh != null:
			blinker_mesh.visible = false

	# 4. FOAM-BLINDED DRUNKEN SWERVE
	if blind_timer > 0.0:
		blind_timer -= dt
		lateral_vel += sin(elapsed * 10.5 + seed_val) * 18.0 * dt

	# 5. LATERAL LANE STEERING + TIRE-BLOWOUT TILT & FISHTAIL
	var steer_gain: float = 9.5 if (vehicle_type == "police" or is_air) else 7.2
	if left_tire_blown or right_tire_blown:
		steer_gain *= 0.52
	var steer_accel: float = (target_lat_m - current_lat_m) * steer_gain
	lateral_vel += (steer_accel - lateral_vel * 3.8) * dt
	current_lat_m = clampf(current_lat_m + lateral_vel * dt, -5.0, 5.0)

	var blown_tilt: float = 0.0
	if left_tire_blown and not right_tire_blown:
		blown_tilt = -0.19
	elif right_tire_blown and not left_tire_blown:
		blown_tilt = 0.19

	var road_curve_val: float = world.road_curve if world != null else 0.0
	var target_roll: float = clampf(blown_tilt + lateral_vel * 0.045 - road_curve_val * 0.06, -0.34, 0.34)
	body_roll = lerpf(body_roll, target_roll, minf(1.0, dt * 10.0))

	# 6. STATE MACHINE & Z-DISTANCE PACING
	var desired_z: float = cruise_z_m + recoil_z
	var z_lerp_spd: float = 2.6
	var target_pitch: float = 0.0

	if jam_timer > 0.0 and state in [DuelState.TELEGRAPHING, DuelState.ATTACKING]:
		cancel_telegraph(jam_timer)

	match state:
		DuelState.ENTERING:
			desired_z = cruise_z_m
			z_lerp_spd = 3.2
			target_pitch = 0.035 # Subtle forward brake-dive as rival catches Dad's tailgate!
			if absf(z_m - cruise_z_m) <= 1.2:
				state = DuelState.CRUISING
		DuelState.CRUISING:
			lane_change_cd -= dt
			attack_cd -= dt
			if lane_change_cd <= 0.0 and blinker_timer <= 0.0:
				lane_change_cd = randf_range(2.6, 4.4)
				evt["request_lane_change"] = true
			if attack_cd <= 0.0 and jam_timer <= 0.0:
				evt["ready_to_attack"] = true
		DuelState.TELEGRAPHING:
			state_timer -= dt
			var pulse: float = 0.55 + 0.45 * absf(sin(elapsed * 16.0))
			if body_mat != null:
				var h_col := Color(1.0, 0.24, 0.22, 1.0) if is_big_attack else Color(1.0, 0.84, 0.22, 1.0)
				body_mat.set_shader_parameter(&"highlight_color", h_col)
				body_mat.set_shader_parameter(&"highlight", pulse * 0.95)

			if active_attack == "bumper_ram":
				desired_z = cruise_z_m + 1.4
				target_pitch = -0.15
				if tell_light != null:
					tell_light.light_color = Color("#ffe047")
					tell_light.light_energy = 3.5
			elif active_attack == "spotlight_cone" and beam_mesh != null:
				beam_mesh.visible = true
				var spot_lat: float = spotlight_side * 1.15
				var origin_pt: Vector3 = get_mount_world()
				var window_pt := Vector3(-spot_lat, 1.38, 0.4)
				_orient_beam_between(origin_pt, window_pt, 2.2)
			elif active_attack == "search_beam" and beam_mesh != null:
				beam_mesh.visible = true
				var origin_pt2: Vector3 = get_mount_world()
				var sweep_lat: float = sin(elapsed * 5.0) * 0.85
				_orient_beam_between(origin_pt2, Vector3(-sweep_lat, 1.35, 0.5), 2.5)
			elif active_attack == "flare_volley":
				target_pitch = 0.16
				desired_z = maxf(7.5, cruise_z_m - 1.2)
			else:
				desired_z = maxf(5.8, cruise_z_m - 1.1)
				target_pitch = -0.04
				if tell_light != null:
					tell_light.light_color = Color("#ff3b30") if is_big_attack else Color("#ffb703")
					tell_light.light_energy = 2.8 * pulse

			if state_timer <= 0.0:
				if body_mat != null:
					body_mat.set_shader_parameter(&"highlight", 0.0)
				if tell_light != null:
					tell_light.light_energy = 0.0
				_enter_attack_execution(evt)

		DuelState.ATTACKING:
			if active_attack == "bumper_ram":
				target_pitch = -0.08
				z_m = move_toward(z_m, 3.45, dt * 19.5)
				desired_z = z_m
				if z_m <= 3.60:
					evt["bumper_ram_impact"] = current_lat_m
					state = DuelState.RECOVERING
					state_timer = 1.15
			elif burst_remaining > 0:
				desired_z = maxf(5.8, cruise_z_m - 1.0)
				burst_timer -= dt
				if burst_timer <= 0.0:
					burst_remaining -= 1
					burst_timer = 0.22
					evt["fire_attack"] = active_attack
					evt["burst_idx"] = burst_remaining
					if burst_remaining <= 0:
						state = DuelState.RECOVERING
						state_timer = 0.95
			else:
				state = DuelState.RECOVERING
				state_timer = 0.85

		DuelState.RECOVERING:
			if beam_mesh != null:
				beam_mesh.visible = false
			desired_z = cruise_z_m + 0.9
			target_pitch = 0.03
			state_timer -= dt
			if state_timer <= 0.0:
				state = DuelState.CRUISING
				attack_cd = randf_range(1.45, 2.35)

		DuelState.STUNNED:
			if beam_mesh != null:
				beam_mesh.visible = false
			desired_z = cruise_z_m + 1.5
			body_roll += sin(elapsed * 28.0) * 0.02
			state_timer -= dt
			if state_timer <= 0.0:
				state = DuelState.CRUISING
				attack_cd = randf_range(1.5, 2.2)

	if not (state == DuelState.ATTACKING and active_attack == "bumper_ram"):
		z_m = lerpf(z_m, desired_z, minf(1.0, dt * z_lerp_spd))

	wheelie_pitch = lerpf(wheelie_pitch, target_pitch, minf(1.0, dt * 10.0))

	# Dual-frequency V8 engine idle vibration + asphalt road suspension bounce!
	var engine_rumble: float = sin(elapsed * 44.0 + seed_val) * 0.012 + sin(elapsed * 13.5 + seed_val * 1.7) * 0.024
	var bob_y: float = (sin(elapsed * 6.5 + seed_val) * 0.16) if is_air else engine_rumble
	var lowered_y: float = -0.09 if (left_tire_blown or right_tire_blown) else 0.0

	if world != null:
		global_position = world.get_road_point(z_m, current_lat_m, (altitude_m if is_air else 0.0))
		var road_yaw: float = world.get_road_yaw(z_m)
		var steer_yaw: float = clampf(-lateral_vel * 0.038, -0.30, 0.30)
		if visual_pivot != null:
			visual_pivot.position.y = bob_y + lowered_y
			visual_pivot.rotation = Vector3(wheelie_pitch, road_yaw + steer_yaw, body_roll)
			var pop_s := Vector3(1.0 - _view_pop * 0.025, 1.0 + _view_pop * 0.038, 1.0)
			visual_pivot.scale = pop_s
		if ground_shadow_mesh != null:
			# Keep contact shadow glued flat onto the 3D asphalt surface right beneath the vehicle!
			var sh_x: float = (-0.18 * float(_view_sector)) if _view_sector != 0 else 0.0
			ground_shadow_mesh.position = Vector3(sh_x, (0.035 - altitude_m) if is_air else 0.035, 0.08)
			ground_shadow_mesh.rotation.y = road_yaw + steer_yaw * 0.65
		if headlight_pool_mesh != null:
			headlight_pool_mesh.rotation.y = road_yaw + steer_yaw

	_update_projected_coords(cam)
	return evt

func _orient_beam_between(from_world: Vector3, to_world: Vector3, width: float) -> void:
	if beam_mesh == null:
		return
	var diff: Vector3 = to_world - from_world
	var dist: float = maxf(0.5, diff.length())
	var q: QuadMesh = beam_mesh.mesh as QuadMesh
	if q != null:
		q.size = Vector2(width, dist)
		q.center_offset = Vector3(0.0, -dist * 0.5, 0.0)
	beam_mesh.global_position = from_world
	var dir: Vector3 = diff / dist
	var right_axis: Vector3 = dir.cross(Vector3.FORWARD)
	if right_axis.length_squared() < 0.001:
		right_axis = Vector3.RIGHT
	right_axis = right_axis.normalized()
	var fwd_axis: Vector3 = right_axis.cross(-dir).normalized()
	beam_mesh.global_transform.basis = Basis(right_axis, -dir, fwd_axis)

func _enter_attack_execution(evt: Dictionary) -> void:
	if beam_mesh != null:
		beam_mesh.visible = false

	match active_attack:
		"bumper_ram":
			state = DuelState.ATTACKING
		"roof_burst":
			state = DuelState.ATTACKING
			burst_remaining = 2
			burst_timer = 0.22
			evt["fire_attack"] = "roof_burst"
			evt["burst_idx"] = 2
		"twin_rockets":
			evt["fire_attack"] = "twin_rockets"
			state = DuelState.RECOVERING
			state_timer = 1.0
		"barrel_drop":
			evt["fire_attack"] = "barrel_drop"
			state = DuelState.RECOVERING
			state_timer = 0.95
		"sonic_rings":
			state = DuelState.ATTACKING
			burst_remaining = 1
			burst_timer = 0.24
			evt["fire_attack"] = "sonic_rings"
			evt["burst_idx"] = 1
		"spotlight_cone":
			evt["spotlight_resolve"] = spotlight_side
			state = DuelState.RECOVERING
			state_timer = 1.0
		"air_horn_blast":
			evt["big_hit_resolve"] = "air_horn_blast"
			state = DuelState.RECOVERING
			state_timer = 1.25
		"barrel_and_slug":
			evt["fire_attack"] = "barrel_and_slug"
			state = DuelState.RECOVERING
			state_timer = 1.05
		"flare_volley":
			evt["fire_attack"] = "flare_volley"
			state = DuelState.RECOVERING
			state_timer = 1.0
		"search_beam":
			evt["big_hit_resolve"] = "search_beam"
			state = DuelState.RECOVERING
			state_timer = 1.25
		_:
			evt["fire_attack"] = active_attack
			state = DuelState.RECOVERING
			state_timer = 0.9

func _update_projected_coords(cam: Camera3D) -> void:
	var c_screen := Vector2(640.0, 360.0)
	var w_screen := Vector2(640.0, 305.0)
	var body_r_px: float = 68.0
	var weak_r_px: float = 38.0

	if cam != null:
		var cw: Vector3 = get_center_world()
		var mw: Vector3 = get_mount_world()
		if not cam.is_position_behind(cw):
			c_screen = cam.unproject_position(cw)
			var edge_pt: Vector3 = cw + Vector3(half_width, 0.0, 0.0)
			body_r_px = clampf(c_screen.distance_to(cam.unproject_position(edge_pt)), 28.0, 220.0)
		if not cam.is_position_behind(mw):
			w_screen = cam.unproject_position(mw)
			weak_r_px = clampf(body_r_px * 0.52, 22.0, 110.0)

	_refresh_sync_dict(c_screen, w_screen, body_r_px, weak_r_px)

func _refresh_sync_dict(c_screen: Vector2, w_screen: Vector2, body_r_px: float, weak_r_px: float) -> void:
	sync_dict["id"] = vehicle_id
	sync_dict["type"] = vehicle_type
	sync_dict["node"] = self
	sync_dict["lane_idx"] = lane_idx
	sync_dict["lane_x"] = current_lat_m / HighwayWorld3D.ROAD_HALF_WIDTH
	sync_dict["lat_m"] = current_lat_m
	sync_dict["z_m"] = z_m
	sync_dict["depth"] = clampf(1.0 - (z_m / 45.0), 0.12, 0.96)
	sync_dict["hp"] = hp
	sync_dict["max_hp"] = max_hp
	sync_dict["left_tire_hp"] = left_tire_hp
	sync_dict["left_tire_blown"] = left_tire_blown
	sync_dict["right_tire_hp"] = right_tire_hp
	sync_dict["right_tire_blown"] = right_tire_blown
	sync_dict["mount_hp"] = mount_hp
	sync_dict["mount_shattered"] = mount_shattered
	sync_dict["is_roadside"] = is_roadside
	sync_dict["is_air"] = is_air
	sync_dict["is_armored"] = has_bullbar_armor
	sync_dict["is_big"] = (vehicle_type == "semi" or vehicle_type == "chopper")
	sync_dict["big_charge"] = state_timer if (state == DuelState.TELEGRAPHING and is_big_attack) else 0.0
	sync_dict["aim_lock"] = state_timer if (state == DuelState.TELEGRAPHING and not is_big_attack) else 0.0
	sync_dict["active_attack"] = active_attack
	sync_dict["spotlight_side"] = spotlight_side
	sync_dict["blinker_timer"] = blinker_timer
	sync_dict["blinker_dir"] = blinker_dir
	sync_dict["blind_timer"] = blind_timer
	sync_dict["jam_timer"] = jam_timer
	sync_dict["sap_timer"] = sap_timer
	sync_dict["burn_timer"] = burn_timer
	sync_dict["wrecking"] = (state == DuelState.WRECKING)
	sync_dict["sx"] = c_screen.x
	sync_dict["sy"] = c_screen.y
	sync_dict["sr"] = body_r_px
	sync_dict["weak_x"] = w_screen.x
	sync_dict["weak_y"] = w_screen.y
	sync_dict["weak_r"] = weak_r_px
