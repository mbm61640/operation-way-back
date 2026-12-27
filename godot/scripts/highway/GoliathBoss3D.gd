class_name GoliathBoss3D
extends Node3D

# OPERATION: WAY-BACK! — True 3D GOLIATH MK-IV Logging-Mech Final Boss (Avenue of the Giants, Mile 605)
# - Towering 5.6m tall 3D multi-part mech rig straddling the 3D Humboldt Redwood highway (Z = 10.5m..14.0m)
# - Segmented 3D cutout meshes (Top Smokestacks, Armored Diesel Cab, Left Buzzsaw Arm, Right Buzzsaw Arm)
#   + Articulated 3D Hydraulic Sky-Crane (hwy_boss_crane.png) & glowing 3D Reactor Core OmniLight3D + Grapple Beam!
# - Casts a massive real-time 3D shadow across all 4 highway lanes!
# - Syncs bidirectionally with `boss: Dictionary` every frame so external test harnesses & HUD work seamlessly.

const GroundFxShader: Shader = preload("res://shaders/vehicle_ground_fx.gdshader")

var cab_pivot: Node3D = null
var ground_shadow_mesh: MeshInstance3D = null
var headlight_pool_mesh: MeshInstance3D = null
var top_mesh: MeshInstance3D = null
var cab_mesh: MeshInstance3D = null
var lower_cab_mesh: MeshInstance3D = null
var left_arm_upper: MeshInstance3D = null
var left_arm_lower: MeshInstance3D = null
var right_arm_upper: MeshInstance3D = null
var right_arm_lower: MeshInstance3D = null
var crane_mesh: MeshInstance3D = null
var grapple_beam: MeshInstance3D = null
var core_light: OmniLight3D = null
var phase3_smoke: CPUParticles3D = null

var cab_mat: ShaderMaterial = null
var left_arm_mat: ShaderMaterial = null
var right_arm_mat: ShaderMaterial = null
var crane_mat: ShaderMaterial = null
var beam_mat: ShaderMaterial = null

var boss_height_m: float = 5.45
var boss_width_m: float = 6.15
var crane_height_m: float = 2.60
var crane_width_m: float = 2.56

var z_m: float = 26.0
var lat_m: float = 0.0
var crane_sway_m: float = 0.0

func setup_boss(cutout_shader: Shader, beam_shader: Shader) -> void:
	var boss_tex: Texture2D = PropSpriteLoader.get_highway_tex("enemy_goliath_boss")
	var crane_tex: Texture2D = PropSpriteLoader.get_highway_tex("hwy_boss_crane")
	if boss_tex != null:
		boss_width_m = boss_height_m * (float(boss_tex.get_width()) / maxf(1.0, float(boss_tex.get_height())))
	if crane_tex != null:
		crane_width_m = crane_height_m * (float(crane_tex.get_width()) / maxf(1.0, float(crane_tex.get_height())))

	cab_pivot = Node3D.new()
	cab_pivot.name = "GoliathCabPivot"
	add_child(cab_pivot)

	# Massive grounded under-mech asphalt contact shadow + fiery cowcatcher headlight pools!
	if GroundFxShader != null:
		ground_shadow_mesh = MeshInstance3D.new()
		var sq := PlaneMesh.new()
		sq.size = Vector2(boss_width_m * 1.18, 6.2)
		ground_shadow_mesh.mesh = sq
		ground_shadow_mesh.position = Vector3(0.0, 0.04, 0.65)
		ground_shadow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var smat := ShaderMaterial.new()
		smat.shader = GroundFxShader
		smat.set_shader_parameter(&"effect_mode", 0)
		smat.set_shader_parameter(&"tint_color", Color(0.03, 0.025, 0.025, 0.92))
		ground_shadow_mesh.material_override = smat
		add_child(ground_shadow_mesh)

		headlight_pool_mesh = MeshInstance3D.new()
		var hq := PlaneMesh.new()
		hq.size = Vector2(boss_width_m * 0.86, 4.0)
		headlight_pool_mesh.mesh = hq
		headlight_pool_mesh.position = Vector3(0.0, 0.05, -2.1)
		headlight_pool_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var hmat := ShaderMaterial.new()
		hmat.shader = GroundFxShader
		hmat.set_shader_parameter(&"effect_mode", 1)
		hmat.set_shader_parameter(&"tint_color", Color(1.0, 0.45, 0.20, 0.50))
		headlight_pool_mesh.material_override = hmat
		add_child(headlight_pool_mesh)

	cab_mat = _make_cutout_mat(cutout_shader, boss_tex)
	left_arm_mat = _make_cutout_mat(cutout_shader, boss_tex)
	right_arm_mat = _make_cutout_mat(cutout_shader, boss_tex)
	crane_mat = _make_cutout_mat(cutout_shader, crane_tex)

	# Build UV-sliced 3D cutout sub-meshes with real multi-plane Z separation so arms, bumper & stacks pop in 3D!
	top_mesh = _make_uv_region_quad(0.0, 0.0, 1.0, 0.332, boss_width_m, boss_height_m, 0.22, cab_mat)
	cab_mesh = _make_uv_region_quad(0.268, 0.332, 0.732, 0.672, boss_width_m, boss_height_m, 0.0, cab_mat)
	lower_cab_mesh = _make_uv_region_quad(0.173, 0.672, 0.827, 1.0, boss_width_m, boss_height_m, -0.22, cab_mat)

	left_arm_upper = _make_uv_region_quad(0.0, 0.332, 0.268, 0.672, boss_width_m, boss_height_m, -0.32, left_arm_mat)
	left_arm_lower = _make_uv_region_quad(0.0, 0.672, 0.173, 1.0, boss_width_m, boss_height_m, -0.40, left_arm_mat)

	right_arm_upper = _make_uv_region_quad(0.732, 0.332, 1.0, 0.672, boss_width_m, boss_height_m, -0.32, right_arm_mat)
	right_arm_lower = _make_uv_region_quad(0.827, 0.672, 1.0, 1.0, boss_width_m, boss_height_m, -0.40, right_arm_mat)

	# Articulated 3D Hydraulic Sky-Crane rising from behind Goliath's cab roof in Phase 2 & 3!
	crane_mesh = MeshInstance3D.new()
	var cq := QuadMesh.new()
	cq.size = Vector2(crane_width_m, crane_height_m)
	cq.center_offset = Vector3(0.0, crane_height_m * 0.5, 0.0)
	crane_mesh.mesh = cq
	crane_mesh.rotation.y = PI
	crane_mesh.position = Vector3(0.0, 3.1, 0.12)
	crane_mesh.material_override = crane_mat
	crane_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	crane_mesh.visible = false
	cab_pivot.add_child(crane_mesh)

	core_light = OmniLight3D.new()
	core_light.omni_range = 10.5
	core_light.light_energy = 0.0
	core_light.light_color = Color("#4cc9f0")
	cab_pivot.add_child(core_light)

	if beam_shader != null:
		grapple_beam = MeshInstance3D.new()
		var bq := QuadMesh.new()
		bq.size = Vector2(2.8, 12.0)
		bq.center_offset = Vector3(0.0, -6.0, 0.0)
		grapple_beam.mesh = bq
		grapple_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam_mat = ShaderMaterial.new()
		beam_mat.shader = beam_shader
		beam_mat.set_shader_parameter(&"effect_kind", 0)
		beam_mat.set_shader_parameter(&"beam_color", Color(1.0, 0.18, 0.18, 0.72))
		beam_mat.set_shader_parameter(&"energy", 2.4)
		grapple_beam.material_override = beam_mat
		grapple_beam.visible = false
		add_child(grapple_beam)

	_build_phase3_smoke()

func _make_cutout_mat(cutout_shader: Shader, tex: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if cutout_shader != null:
		m.shader = cutout_shader
		if tex != null:
			m.set_shader_parameter(&"albedo_tex", tex)
		m.set_shader_parameter(&"alpha_cutoff", 0.46)
		m.set_shader_parameter(&"ambient_boost", 0.56)
	return m

func _make_uv_region_quad(
	u0: float,
	v0: float,
	u1: float,
	v1: float,
	full_w: float,
	full_h: float,
	z_offset: float,
	mat: ShaderMaterial
) -> MeshInstance3D:
	# Note: With rotation.y = PI facing the camera at Z=0:
	# Local -X maps to world +X (screen-left, u=0), Local +X maps to world -X (screen-right, u=1)!
	var x0: float = (u0 - 0.5) * full_w
	var x1: float = (u1 - 0.5) * full_w
	var y_top: float = (1.0 - v0) * full_h
	var y_bot: float = (1.0 - v1) * full_h

	var verts := PackedVector3Array([
		Vector3(x0, y_top, 0.0),
		Vector3(x1, y_top, 0.0),
		Vector3(x1, y_bot, 0.0),
		Vector3(x0, y_bot, 0.0)
	])
	var norms := PackedVector3Array([
		Vector3(0.0, 0.0, 1.0),
		Vector3(0.0, 0.0, 1.0),
		Vector3(0.0, 0.0, 1.0),
		Vector3(0.0, 0.0, 1.0)
	])
	var uvs := PackedVector2Array([
		Vector2(u0, v0),
		Vector2(u1, v0),
		Vector2(u1, v1),
		Vector2(u0, v1)
	])
	var indices := PackedInt32Array([0, 1, 2, 0, 2, 3])

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.rotation.y = PI
	mi.position = Vector3(0.0, -0.10, z_offset)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	cab_pivot.add_child(mi)
	return mi

func _build_phase3_smoke() -> void:
	phase3_smoke = CPUParticles3D.new()
	phase3_smoke.position = Vector3(0.0, boss_height_m * 0.55, 0.0)
	phase3_smoke.emitting = false
	phase3_smoke.amount = 16
	phase3_smoke.lifetime = 0.60
	phase3_smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	phase3_smoke.direction = Vector3(0.0, 1.0, 0.3)
	phase3_smoke.spread = 48.0
	phase3_smoke.initial_velocity_min = 3.0
	phase3_smoke.initial_velocity_max = 6.2
	phase3_smoke.gravity = Vector3(0.0, 3.2, 4.0)

	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.52, 0.12, 0.85))
	grad.set_color(1, Color(0.18, 0.15, 0.14, 0.0))
	phase3_smoke.color_ramp = grad

	var qm := QuadMesh.new()
	qm.size = Vector2(0.28, 0.28)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = sm
	phase3_smoke.mesh = qm
	cab_pivot.add_child(phase3_smoke)

func get_cab_world() -> Vector3:
	return global_position + Vector3(0.0, boss_height_m * 0.46, -0.25)

func get_left_arm_world() -> Vector3:
	# Screen-left = +X in world space
	return global_position + Vector3(boss_width_m * 0.41, boss_height_m * 0.33, -0.35)

func get_right_arm_world() -> Vector3:
	# Screen-right = -X in world space
	return global_position + Vector3(-boss_width_m * 0.41, boss_height_m * 0.33, -0.35)

func get_core_world(c_ext: float) -> Vector3:
	var crane_base_y: float = lerpf(3.05, 5.25, c_ext)
	return global_position + Vector3(-crane_sway_m + crane_width_m * 0.22, crane_base_y + crane_height_m * 0.22, -0.20)

func sync_from_dict_and_position(
	boss_dict: Dictionary,
	elapsed: float,
	world: HighwayWorld3D,
	cam: Camera3D
) -> void:
	if boss_dict.is_empty():
		visible = false
		return
	visible = true

	var d_val: float = clampf(float(boss_dict.get("depth", 0.56)), 0.12, 0.88)
	# Map legacy depth (0.14 far -> 0.58 combat distance) cleanly to 3D Z meters (26m -> 11.4m)!
	z_m = lerpf(27.0, 9.2, clampf((d_val - 0.12) / 0.56, 0.0, 1.0))
	lat_m = float(boss_dict.get("lane_x", 0.0)) * 3.8

	var rumble_y: float = sin(elapsed * 22.0) * 0.04
	if world != null:
		global_position = world.get_road_point(z_m, lat_m, rumble_y)
		var road_yaw: float = world.get_road_yaw(z_m)
		var tilt: float = clampf((float(boss_dict.get("target_lane_x", 0.0)) - float(boss_dict.get("lane_x", 0.0))) * 0.18, -0.10, 0.10)
		cab_pivot.rotation = Vector3(0.0, road_yaw, tilt)

	var l_alive: bool = bool(boss_dict.get("left_arm_alive", true))
	var r_alive: bool = bool(boss_dict.get("right_arm_alive", true))
	left_arm_upper.visible = l_alive
	left_arm_lower.visible = l_alive
	right_arm_upper.visible = r_alive
	right_arm_lower.visible = r_alive

	var cur_phase: int = int(boss_dict.get("phase", 1))
	var c_ext: float = clampf(float(boss_dict.get("crane_ext", 0.0)), 0.0, 1.0)
	crane_mesh.visible = (c_ext > 0.02)
	crane_sway_m = (sin(elapsed * 4.2) * 0.42 * c_ext) if cur_phase >= 2 else 0.0
	if crane_mesh.visible:
		# Note: crane_mesh is inside cab_pivot; world -X is screen-right (+lat)
		crane_mesh.position = Vector3(-crane_sway_m + 0.15, lerpf(2.85, 4.95, c_ext), 0.14)

	if phase3_smoke != null:
		phase3_smoke.emitting = (cur_phase >= 3)

	# Shader hit flashes
	if cab_mat != null:
		cab_mat.set_shader_parameter(&"flash", clampf(float(boss_dict.get("hit_flash", 0.0)) * 7.5, 0.0, 1.0))
	if left_arm_mat != null:
		left_arm_mat.set_shader_parameter(&"flash", clampf(float(boss_dict.get("left_arm_flash", 0.0)) * 7.0, 0.0, 1.0))
	if right_arm_mat != null:
		right_arm_mat.set_shader_parameter(&"flash", clampf(float(boss_dict.get("right_arm_flash", 0.0)) * 7.0, 0.0, 1.0))
	if crane_mat != null:
		var c_fl: float = clampf(float(boss_dict.get("core_flash", 0.0)) * 6.5, 0.0, 1.0)
		crane_mat.set_shader_parameter(&"flash", c_fl)
		crane_mat.set_shader_parameter(&"highlight_color", Color("#5cf2ff"))
		crane_mat.set_shader_parameter(&"highlight", 0.55 + 0.45 * absf(sin(elapsed * 10.0)) if cur_phase >= 2 else 0.0)

	var core_w: Vector3 = get_core_world(c_ext)
	var cab_w: Vector3 = get_cab_world()
	var l_arm_w: Vector3 = get_left_arm_world()
	var r_arm_w: Vector3 = get_right_arm_world()

	var big_chg: float = float(boss_dict.get("big_charge", 0.0))
	if core_light != null:
		core_light.global_position = core_w + Vector3(0.0, 0.0, -0.4)
		if big_chg > 0.0:
			core_light.light_color = Color("#ff2a2a")
			core_light.light_energy = 4.2
		elif cur_phase >= 2:
			core_light.light_color = Color("#4cc9f0")
			core_light.light_energy = 2.2
		else:
			core_light.light_energy = 0.0

	if grapple_beam != null:
		if big_chg > 0.0:
			grapple_beam.visible = true
			var b_pct: float = clampf(1.0 - big_chg / maxf(0.01, float(boss_dict.get("big_charge_max", 2.1))), 0.0, 1.0)
			var sweep_lat: float = sin(elapsed * 8.5) * 1.45 * (1.0 - b_pct * 0.65)
			var tgt := Vector3(-sweep_lat, 1.32, 0.45)
			var diff: Vector3 = tgt - core_w
			var dist: float = maxf(0.5, diff.length())
			var bq: QuadMesh = grapple_beam.mesh as QuadMesh
			if bq != null:
				bq.size = Vector2(1.9 + b_pct * 1.2, dist)
				bq.center_offset = Vector3(0.0, -dist * 0.5, 0.0)
			grapple_beam.global_position = core_w
			var dir: Vector3 = diff / dist
			var right_axis: Vector3 = dir.cross(Vector3.FORWARD).normalized()
			var fwd_axis: Vector3 = right_axis.cross(-dir).normalized()
			grapple_beam.global_transform.basis = Basis(right_axis, -dir, fwd_axis)
		else:
			grapple_beam.visible = false

	# Project exact 3D subsystem coordinates to 2D screen positions for HUD indicators & Main.gd --action-test!
	if cam != null:
		if not cam.is_position_behind(cab_w):
			var cab_2d: Vector2 = cam.unproject_position(cab_w)
			var edge_2d: Vector2 = cam.unproject_position(cab_w + Vector3(1.5, 0.0, 0.0))
			boss_dict["cab_pos"] = cab_2d
			boss_dict["cab_r"] = clampf(cab_2d.distance_to(edge_2d), 52.0, 175.0)
		if not cam.is_position_behind(l_arm_w):
			var la_2d: Vector2 = cam.unproject_position(l_arm_w)
			var la_e: Vector2 = cam.unproject_position(l_arm_w + Vector3(0.85, 0.0, 0.0))
			boss_dict["left_arm_pos"] = la_2d
			boss_dict["left_arm_r"] = clampf(la_2d.distance_to(la_e), 32.0, 95.0)
		if not cam.is_position_behind(r_arm_w):
			var ra_2d: Vector2 = cam.unproject_position(r_arm_w)
			var ra_e: Vector2 = cam.unproject_position(r_arm_w + Vector3(0.85, 0.0, 0.0))
			boss_dict["right_arm_pos"] = ra_2d
			boss_dict["right_arm_r"] = clampf(ra_2d.distance_to(ra_e), 32.0, 95.0)
		if not cam.is_position_behind(core_w):
			var co_2d: Vector2 = cam.unproject_position(core_w)
			var co_e: Vector2 = cam.unproject_position(core_w + Vector3(0.75, 0.0, 0.0))
			boss_dict["core_pos"] = co_2d
			boss_dict["core_r"] = clampf(co_2d.distance_to(co_e), 28.0, 82.0)
