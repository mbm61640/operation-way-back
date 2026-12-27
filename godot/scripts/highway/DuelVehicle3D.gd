class_name DuelVehicle3D
extends Node3D

# OPERATION: WAY-BACK! — True 3D KND Vehicle Duelist (Godot 4.8)
# - Close-range, menacing 3D highway rival (Z = 5.8m .. 15.5m) casting real 3D shadows on the curved asphalt!
# - Flashes amber 3D turn-signal blinkers (0.75s tell) before changing lanes.
# - 3 Targetable 3D Sub-Zones (LEFT TIRE, RIGHT TIRE, WEAPON MOUNT) + MAIN CHASSIS:
#     * Tire Blowout -> spinning 3D wheel debris, ±11° chassis tilt, rim-sparks GPUParticles3D, Trail3D skidmark & sideways fishtail!
#     * Weapon Mount Shatter -> cancels windup, launches 3D scrap debris, stuns 2.6s & +22 HYPE!
#     * Bull-Bar Armor on Semi -> deflects frontal low shots unless pierced OR flanked by leaning A/D!
# - 5 Distinct 2-Attack Duelists (Muscle Sedan, Rival Minivan, Truancy Police, Armored Semi, Sky-Chopper)
# - Dramatic 1.25s 3D WRECKING spin-out off the shoulder in thick smoke & comic explosion puffs (zero instant erase!).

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

# Child 3D Visual Nodes
var visual_pivot: Node3D = null
var body_mesh: MeshInstance3D = null
var body_mat: ShaderMaterial = null
var blinker_mesh: MeshInstance3D = null
var blinker_mat: StandardMaterial3D = null
var tell_light: OmniLight3D = null
var police_light: OmniLight3D = null
var beam_mesh: MeshInstance3D = null
var beam_mat: ShaderMaterial = null

var left_rim_sparks: GPUParticles3D = null
var right_rim_sparks: GPUParticles3D = null
var left_skid_trail: Trail3D = null
var right_skid_trail: Trail3D = null
var smoke_particles: GPUParticles3D = null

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
			height_m = 2.38
			hp = roundf(365.0 * leg_scale)
			left_tire_hp = roundf(96.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(115.0 * leg_scale)
			min_z_m = 6.4
			max_z_m = 10.8
			attack_cd = randf_range(0.65, 1.05)
		"minivan":
			tex_key = "enemy_minivan"
			height_m = 2.52
			hp = roundf(495.0 * leg_scale)
			left_tire_hp = roundf(118.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(138.0 * leg_scale)
			min_z_m = 7.4
			max_z_m = 12.2
			attack_cd = randf_range(0.70, 1.10)
		"police":
			tex_key = "enemy_police"
			height_m = 2.32
			hp = roundf(460.0 * leg_scale)
			left_tire_hp = roundf(112.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(132.0 * leg_scale)
			min_z_m = 7.8
			max_z_m = 12.8
			attack_cd = randf_range(0.65, 1.05)
		"semi":
			tex_key = "enemy_semi"
			height_m = 3.42
			hp = roundf(810.0 * leg_scale)
			left_tire_hp = roundf(148.0 * leg_scale)
			right_tire_hp = left_tire_hp
			mount_hp = roundf(185.0 * leg_scale)
			min_z_m = 8.8
			max_z_m = 13.8
			attack_cd = randf_range(0.85, 1.25)
		"chopper":
			tex_key = "enemy_chopper"
			height_m = 2.30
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
	_refresh_sync_dict(Vector2(640.0, 360.0), Vector2(640.0, 310.0), 64.0, 36.0)

func _build_3d_rig(tex_key: String, cutout_shader: Shader, beam_shader: Shader) -> void:
	var tex: Texture2D = PropSpriteLoader.get_highway_tex(tex_key)
	var aspect: float = 1.0
	if tex != null:
		aspect = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	width_m = height_m * aspect
	half_width = width_m * 0.46

	visual_pivot = Node3D.new()
	visual_pivot.name = "VisualPivot"
	add_child(visual_pivot)

	body_mesh = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(width_m, height_m)
	# Bottom-anchored for ground vehicles so wheels plant right onto the 3D highway asphalt!
	q.center_offset = Vector3(0.0, 0.0 if is_air else height_m * 0.47, 0.0)
	body_mesh.mesh = q
	body_mesh.rotation.y = PI
	body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	if cutout_shader != null and tex != null:
		body_mat = ShaderMaterial.new()
		body_mat.shader = cutout_shader
		body_mat.set_shader_parameter(&"albedo_tex", tex)
		body_mat.set_shader_parameter(&"alpha_cutoff", 0.40)
		body_mat.set_shader_parameter(&"ambient_boost", 0.34)
		body_mesh.material_override = body_mat
	visual_pivot.add_child(body_mesh)

	# 3D Amber Turn-Signal Blinker Quad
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

	# Telegraph / Headlight Flare OmniLight3D
	tell_light = OmniLight3D.new()
	tell_light.position = Vector3(0.0, height_m * 0.65, -0.55)
	tell_light.omni_range = 7.5
	tell_light.light_energy = 0.0
	tell_light.shadow_enabled = false
	visual_pivot.add_child(tell_light)

	# Truancy Police Cruiser Real Red & Blue 3D Highway Strobe Light!
	if vehicle_type == "police":
		police_light = OmniLight3D.new()
		police_light.position = Vector3(0.0, height_m * 0.92, -0.35)
		police_light.omni_range = 12.5
		police_light.light_energy = 2.6
		police_light.light_color = Color("#ff2a3a")
		police_light.shadow_enabled = false
		visual_pivot.add_child(police_light)

	# 3D Volumetric Spotlight Cone (Police) / Search-Beam (Chopper)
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

	# Wheel Rim Sparks & Dark Skidmark Trail3D nodes (activated on Tire Blowout!)
	if not is_air and not is_roadside:
		left_rim_sparks = _create_rim_spark_emitter(Vector3(half_width * 0.72, 0.22, -0.20))
		right_rim_sparks = _create_rim_spark_emitter(Vector3(-half_width * 0.72, 0.22, -0.20))
		left_skid_trail = _create_skid_trail(Vector3(half_width * 0.72, 0.06, 0.10))
		right_skid_trail = _create_skid_trail(Vector3(-half_width * 0.72, 0.06, 0.10))

	smoke_particles = _create_wreck_smoke_emitter()

func _create_rim_spark_emitter(local_pos: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = local_pos
	p.emitting = false
	p.amount = 18
	p.lifetime = 0.28
	p.visibility_aabb = AABB(Vector3(-6, -4, -6), Vector3(12, 8, 12))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.65, 1.0)
	pm.spread = 48.0
	pm.initial_velocity_min = 4.0
	pm.initial_velocity_max = 9.0
	pm.gravity = Vector3(0.0, -16.0, 0.0)

	var grad := Gradient.new()
	grad.set_color(0, Color("#ffd23f"))
	grad.set_color(1, Color(1.0, 0.35, 0.05, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	pm.color_ramp = gt
	p.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.16, 0.16)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = sm
	p.draw_pass_1 = qm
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

func _create_wreck_smoke_emitter() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = Vector3(0.0, height_m * 0.45, 0.0)
	p.emitting = false
	p.amount = 14
	p.lifetime = 0.58
	p.visibility_aabb = AABB(Vector3(-10, -4, -10), Vector3(20, 14, 20))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 1.0, 0.4)
	pm.spread = 52.0
	pm.initial_velocity_min = 2.4
	pm.initial_velocity_max = 5.2
	pm.gravity = Vector3(0.0, 2.8, 3.5)
	pm.scale_min = 0.55
	pm.scale_max = 1.15

	var grad := Gradient.new()
	grad.set_color(0, Color(0.22, 0.17, 0.14, 0.72))
	grad.set_color(1, Color(0.14, 0.11, 0.10, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	pm.color_ramp = gt
	p.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(0.24, 0.24)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = sm
	p.draw_pass_1 = qm
	add_child(p)
	return p

# ---- 3D TARGETABLE SUB-ZONES IN WORLD SPACE ----
# Note: Screen-left of vehicle = -lat = +X in world space; Screen-right = +lat = -X in world space.

func get_center_world() -> Vector3:
	return global_position + Vector3(0.0, 0.0 if is_air else height_m * 0.46, 0.0)

func get_mount_world() -> Vector3:
	if is_air:
		return global_position + Vector3(0.0, -height_m * 0.18, -0.25)
	elif vehicle_type == "minivan":
		# Sliding side-door rocket rack / roof
		return global_position + Vector3(0.0, height_m * 0.64, -0.20)
	elif vehicle_type == "semi":
		# High cab roof Air-Horn stack above the armored bull-bar!
		return global_position + Vector3(0.0, height_m * 0.80, -0.25)
	return global_position + Vector3(0.0, height_m * 0.80, -0.20)

func get_left_tire_world() -> Vector3:
	return global_position + Vector3(half_width * 0.76, 0.42, -0.22)

func get_right_tire_world() -> Vector3:
	return global_position + Vector3(-half_width * 0.76, 0.42, -0.22)

func is_semi_flanked_by_lean(player_lean_m: float) -> bool:
	if not has_bullbar_armor:
		return true
	# Leaning across the backseat opens a flanking sightline around the Semi's front bull-bar!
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
	blinker_timer = 0.75 # 0.75s authentic amber turn-signal tell!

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
	# Returns action events dict if an attack fires, bumper-rams, or wreck completes this frame!
	var evt: Dictionary = {}

	hit_flash = maxf(0.0, hit_flash - dt * 8.5)
	jam_timer = maxf(0.0, jam_timer - dt)
	sap_timer = maxf(0.0, sap_timer - dt)
	sideswipe_cd = maxf(0.0, sideswipe_cd - dt)
	recoil_z = move_toward(recoil_z, 0.0, dt * 6.5)

	if body_mat != null:
		body_mat.set_shader_parameter(&"flash", clampf(hit_flash, 0.0, 1.0))
		if sap_timer > 0.0:
			body_mat.set_shader_parameter(&"tint_color", Color(0.82, 0.96, 0.58, 1.0))
		elif blind_timer > 0.0:
			body_mat.set_shader_parameter(&"tint_color", Color(0.68, 1.0, 0.78, 1.0))
		else:
			body_mat.set_shader_parameter(&"tint_color", Color.WHITE)

	# Police Cruiser Red & Blue Alternating 3D OmniLight3D!
	if police_light != null:
		var red_phase: bool = (int(elapsed * 13.0) % 2 == 0)
		police_light.light_color = Color("#ff2638") if red_phase else Color("#2979ff")
		police_light.light_energy = 3.4 if state == DuelState.TELEGRAPHING else 2.2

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
		if visual_pivot != null:
			visual_pivot.rotation = Vector3(wheelie_pitch, body_yaw, body_roll)

		if wreck_puff_timer <= 0.0:
			wreck_puff_timer = 0.24
			evt["wreck_puff"] = get_center_world()
		if wreck_timer <= 0.0:
			evt["wreck_done"] = true
		_update_projected_coords(cam)
		return evt

	# Burn DoT (Roman Candle / Chili Hot-Sauce)
	if burn_timer > 0.0:
		burn_timer -= dt
		burn_accum += dt
		if burn_accum >= 0.45:
			burn_accum = 0.0
			evt["burn_tick"] = 8.0

	# 2. ROADSIDE TURRET MOTION (recedes smoothly along shoulder as Dad drives forward)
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
			# Screen-left (-1) = +X in local rotated mesh? Wait: body_mesh has rotation.y = PI!
			# In visual_pivot space (not rotated by PI), world +X is screen-left (-lat), world -X is screen-right (+lat)!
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

	# 4. FOAM-BLINDED DRUNKEN SWERVE (2-Liter Fizz Bazooka!)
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
		blown_tilt = -0.19 # ~11° permanent wounded tilt!
	elif right_tire_blown and not left_tire_blown:
		blown_tilt = 0.19

	var road_curve_val: float = world.road_curve if world != null else 0.0
	var target_roll: float = clampf(blown_tilt + lateral_vel * 0.045 - road_curve_val * 0.06, -0.34, 0.34)
	body_roll = lerpf(body_roll, target_roll, minf(1.0, dt * 10.0))

	# 6. STATE MACHINE & Z-DISTANCE PACING (ENTERING -> CRUISING -> TELEGRAPHING -> ATTACKING -> RECOVERING)
	var desired_z: float = cruise_z_m + recoil_z
	var z_lerp_spd: float = 2.6
	var target_pitch: float = 0.0

	if jam_timer > 0.0 and state in [DuelState.TELEGRAPHING, DuelState.ATTACKING]:
		cancel_telegraph(jam_timer)

	match state:
		DuelState.ENTERING:
			desired_z = cruise_z_m
			z_lerp_spd = 3.2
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
				# Muscle Sedan pulls back slightly, flares yellow headlights & lifts front end in a wheelie!
				desired_z = cruise_z_m + 1.4
				target_pitch = -0.15
				if tell_light != null:
					tell_light.light_color = Color("#ffe047")
					tell_light.light_energy = 3.5
			elif active_attack == "spotlight_cone" and beam_mesh != null:
				# Police Cruiser projects 3D searchlight cone onto Left or Right half of rear window!
				beam_mesh.visible = true
				var spot_lat: float = spotlight_side * 1.15
				var origin_pt: Vector3 = get_mount_world()
				var window_pt := Vector3(-spot_lat, 1.38, 0.4)
				_orient_beam_between(origin_pt, window_pt, 2.2)
			elif active_attack == "search_beam" and beam_mesh != null:
				# Sky-Chopper projects 3D crimson grapple search-beam onto the tailgate window!
				beam_mesh.visible = true
				var origin_pt2: Vector3 = get_mount_world()
				var sweep_lat: float = sin(elapsed * 5.0) * 0.85
				_orient_beam_between(origin_pt2, Vector3(-sweep_lat, 1.35, 0.5), 2.5)
			elif active_attack == "flare_volley":
				target_pitch = 0.16 # Chopper nose-dip tell!
				desired_z = maxf(7.5, cruise_z_m - 1.2)
			else:
				desired_z = maxf(5.8, cruise_z_m - 1.1)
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
				# High-speed 3D tailgate charge straight down its lane to Z = 3.55m!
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

	# Position & orient in true 3D highway space!
	var bob_y: float = sin(elapsed * 6.5 + seed_val) * 0.16 if is_air else sin(elapsed * 26.0 + seed_val) * 0.025
	if world != null:
		global_position = world.get_road_point(z_m, current_lat_m, (altitude_m if is_air else 0.0) + bob_y)
		var road_yaw: float = world.get_road_yaw(z_m)
		var steer_yaw: float = clampf(-lateral_vel * 0.035, -0.28, 0.28)
		if visual_pivot != null:
			visual_pivot.rotation = Vector3(wheelie_pitch, road_yaw + steer_yaw, body_roll)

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
	# Orient local -Y along diff toward window while facing camera!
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
