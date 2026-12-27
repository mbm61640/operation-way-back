class_name HighwayWorld3D
extends Node3D

# OPERATION: WAY-BACK! — True 3D Winding & Undulating California Highway World (Godot 4.8)
# - GPU-curved 46-slice 3D highway ribbon (built ONLY when biome/bridge geometry changes — zero per-frame mesh uploads!)
# - Zero milky close-range fog or bloom washout: vehicles render with 100% rich Cartoon Network gouache colors & pitch-black ink!
# - Pre-allocated 14-slot 3D Particle Burst Pool + automatic WebGL2 60-FPS quality optimization when `OS.has_feature("web")`.

const ROAD_HALF_WIDTH: float = 5.20
const SHOULDER_HALF_WIDTH: float = 6.05
const APRON_HALF_WIDTH: float = 34.0
const Z_NEAR: float = -2.2
const Z_FAR: float = 88.0
const SLICE_COUNT: int = 46
const BURST_POOL_SIZE: int = 14

# 4 highway lane lateral offsets in meters (- = screen-left, + = screen-right)
const LANE_OFFSETS_M: Array[float] = [-3.45, -1.15, 1.15, 3.45]
const AIR_OFFSETS_M: Array[float] = [-3.30, 0.0, 3.30]

var road_curve: float = 0.0
var road_hill: float = 0.0
var road_scroll_m: float = 0.0
var route_theme: String = "malibu_coast"
var leg_index: int = 0
var bridge_mode: int = 0 # 0 = standard, 1 = Bixby Creek Bridge, 2 = Golden Gate Bridge
var is_redwoods: bool = false
var is_web_runtime: bool = false

var world_env: WorldEnvironment = null
var env: Environment = null
var sky_mat: ProceduralSkyMaterial = null
var sun_light: DirectionalLight3D = null

var road_mesh_inst: MeshInstance3D = null
var road_mesh: ArrayMesh = null
var road_mat: ShaderMaterial = null
var _built_mesh_sig: String = ""

var backdrop_inst: MeshInstance3D = null
var backdrop_mat: StandardMaterial3D = null
var _current_bg_key: String = ""

var props_root: Node3D = null
var gg_towers: Array[MeshInstance3D] = []
var gg_tower_z: Array[float] = [20.0, 56.0]

var cutout_shader: Shader = null
var beam_shader: Shader = null
var ground_fx_shader: Shader = null
var _z_samples: PackedFloat32Array = PackedFloat32Array()

# Pre-warmed 3D particle burst pool (zero runtime shader/texture allocations!)
var _burst_pool: Array[CPUParticles3D] = []
var _burst_cursor: int = 0

# Active 3D roadside scenery landmarks
var landmarks: Array[Dictionary] = []
var _next_prop_id: int = 1000

func _ready() -> void:
	is_web_runtime = OS.has_feature("web")
	if is_web_runtime:
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		get_viewport().scaling_3d_scale = 0.85

	cutout_shader = load("res://shaders/diorama_cutout.gdshader") as Shader
	beam_shader = load("res://shaders/highway_fx_beam.gdshader") as Shader
	ground_fx_shader = load("res://shaders/vehicle_ground_fx.gdshader") as Shader
	_precompute_z_slices()
	_setup_environment_and_sun()
	_setup_horizon_backdrop()
	_setup_road_mesh()
	props_root = Node3D.new()
	props_root.name = "RoadsideProps3D"
	add_child(props_root)
	_setup_golden_gate_towers()
	_setup_burst_particle_pool()

func _precompute_z_slices() -> void:
	_z_samples.resize(SLICE_COUNT + 1)
	for i in range(SLICE_COUNT + 1):
		var u: float = float(i) / float(SLICE_COUNT)
		var eased: float = pow(u, 1.24)
		_z_samples[i] = lerpf(Z_NEAR, Z_FAR, eased)

func _setup_environment_and_sun() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#2f8de0")
	sky_mat.sky_horizon_color = Color("#9ad9f7")
	sky_mat.ground_horizon_color = Color("#8ec8e6")
	sky_mat.ground_bottom_color = Color("#4a3b2c")
	sky_mat.sun_angle_max = 28.0

	var sky := Sky.new()
	sky.sky_material = sky_mat

	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#f4eee1")
	env.ambient_light_energy = 0.48
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	# Disable full-screen glow & milky close-range fog so KND ink lines stay razor-sharp & pitch-black!
	env.glow_enabled = false
	env.fog_enabled = false

	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "CaliforniaSun3D"
	sun_light.rotation_degrees = Vector3(-54.0, 154.0, 0.0)
	sun_light.light_color = Color("#fff5e0")
	sun_light.light_energy = 1.02
	sun_light.shadow_enabled = not is_web_runtime
	sun_light.directional_shadow_max_distance = 46.0
	sun_light.shadow_opacity = 0.72
	sun_light.shadow_bias = 0.04
	sun_light.shadow_normal_bias = 1.4
	add_child(sun_light)

func _setup_horizon_backdrop() -> void:
	backdrop_inst = MeshInstance3D.new()
	backdrop_inst.name = "CaliforniaPaintedPanorama"
	backdrop_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var q := QuadMesh.new()
	q.size = Vector2(215.0, 106.0)
	backdrop_inst.mesh = q
	backdrop_inst.rotation.y = PI
	backdrop_inst.position = Vector3(0.0, 10.5, 91.5)

	backdrop_mat = StandardMaterial3D.new()
	backdrop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	backdrop_mat.disable_fog = true
	backdrop_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	backdrop_inst.material_override = backdrop_mat
	add_child(backdrop_inst)

func _setup_road_mesh() -> void:
	road_mesh = ArrayMesh.new()
	road_mesh_inst = MeshInstance3D.new()
	road_mesh_inst.name = "WindingHighwayRibbon3D"
	road_mesh_inst.mesh = road_mesh
	road_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Wide custom AABB so GPU vertex curving/hills never get frustum-culled!
	road_mesh_inst.custom_aabb = AABB(Vector3(-85.0, -30.0, -6.0), Vector3(170.0, 60.0, 105.0))

	var sh := load("res://shaders/highway_road.gdshader") as Shader
	road_mat = ShaderMaterial.new()
	road_mat.shader = sh
	road_mat.set_shader_parameter(&"z_far", Z_FAR)
	road_mesh_inst.material_override = road_mat
	add_child(road_mesh_inst)
	_ensure_static_road_mesh_built()

func _setup_golden_gate_towers() -> void:
	var tex: Texture2D = PropSpriteLoader.get_highway_tex("hwy_goldengate_tower")
	if tex == null or cutout_shader == null:
		return
	var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	var h: float = 24.0
	var w: float = h * aspect

	for i in range(2):
		var mi := MeshInstance3D.new()
		mi.name = "GoldenGateTower_%d" % i
		var q := QuadMesh.new()
		q.size = Vector2(w, h)
		q.center_offset = Vector3(0.0, h * 0.46, 0.0)
		mi.mesh = q
		mi.rotation.y = PI
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

		var mat := ShaderMaterial.new()
		mat.shader = cutout_shader
		mat.set_shader_parameter(&"albedo_tex", tex)
		mat.set_shader_parameter(&"alpha_cutoff", 0.46)
		mat.set_shader_parameter(&"ambient_boost", 0.56)
		mi.material_override = mat
		mi.visible = false
		props_root.add_child(mi)
		gg_towers.append(mi)

func _setup_burst_particle_pool() -> void:
	for i in range(BURST_POOL_SIZE):
		var p := CPUParticles3D.new()
		p.name = "PooledBurst3D_%d" % i
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 0.94
		p.amount = 14
		p.lifetime = 0.40
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.direction = Vector3(0.0, 0.85, 0.40)
		p.spread = 82.0
		p.scale_amount_min = 0.55
		p.scale_amount_max = 1.10

		var qm := QuadMesh.new()
		qm.size = Vector2(0.22, 0.22)
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		sm.vertex_color_use_as_albedo = true
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = sm
		p.mesh = qm

		var grad := Gradient.new()
		grad.set_color(0, Color.WHITE)
		grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		p.color_ramp = grad

		add_child(p)
		_burst_pool.append(p)

# ---- COORDINATE & CURVE HELPERS ----

func get_road_lat(z: float) -> float:
	var d_norm: float = clampf(maxf(0.0, z) / Z_FAR, 0.0, 1.2)
	var main_bend: float = road_curve * pow(d_norm, 1.78) * 19.5
	var s_ripple: float = sin(d_norm * PI * 1.35 + road_scroll_m * 0.018) * road_curve * d_norm * 2.2
	return main_bend + s_ripple

func get_road_y(z: float) -> float:
	var d_norm: float = clampf(maxf(0.0, z) / Z_FAR, 0.0, 1.2)
	var arch: float = sin(d_norm * PI * 0.95) * (-road_hill * 0.22) + pow(d_norm, 1.65) * (-road_hill * 0.16)
	return arch

func get_road_yaw(z: float) -> float:
	var lat0: float = get_road_lat(z - 0.8)
	var lat1: float = get_road_lat(z + 0.8)
	var dx: float = (-lat1) - (-lat0)
	return atan2(dx, 1.6)

func get_road_point(z: float, lateral_offset_m: float = 0.0, height_above_road_m: float = 0.0) -> Vector3:
	var lat: float = get_road_lat(z) + lateral_offset_m
	var ry: float = get_road_y(z) + height_above_road_m
	return Vector3(-lat, ry, z)

func apply_theme(theme_name: String, p_leg_index: int, p_bridge_mode: int, p_is_redwoods: bool) -> void:
	route_theme = theme_name
	leg_index = p_leg_index
	bridge_mode = p_bridge_mode
	is_redwoods = p_is_redwoods

	var theme_id: int = 0
	var bg_key: String = "bg_coast"
	var horizon_col := Color("#9ee0fa")

	if p_is_redwoods:
		theme_id = 4
		bg_key = "bg_redwoods"
		sky_mat.sky_top_color = Color("#8f4f34")
		sky_mat.sky_horizon_color = Color("#e3955c")
		sky_mat.ground_horizon_color = Color("#6e4c33")
		horizon_col = Color("#d98b55")
		sun_light.light_color = Color("#ffd9a6")
		sun_light.light_energy = 0.98
	elif p_bridge_mode == 2:
		theme_id = 0
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#5f8fb0")
		sky_mat.sky_horizon_color = Color("#c8dae6")
		sky_mat.ground_horizon_color = Color("#8daab8")
		horizon_col = Color("#bfd4e0")
		sun_light.light_color = Color("#fff0db")
		sun_light.light_energy = 1.00
	elif theme_name == "mojave_canyon":
		theme_id = 1
		bg_key = "bg_desert"
		sky_mat.sky_top_color = Color("#2e8be0")
		sky_mat.sky_horizon_color = Color("#f5cfa0")
		sky_mat.ground_horizon_color = Color("#d69a5c")
		horizon_col = Color("#ebd0a7")
		sun_light.light_color = Color("#fff1d0")
		sun_light.light_energy = 1.06
	elif theme_name == "big_sur_bixby":
		theme_id = 2
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#247cc9")
		sky_mat.sky_horizon_color = Color("#9fd8f2")
		sky_mat.ground_horizon_color = Color("#6fb2cc")
		horizon_col = Color("#a8dcf0")
		sun_light.light_color = Color("#fff7e6")
		sun_light.light_energy = 1.02
	elif theme_name == "santa_cruz":
		theme_id = 3
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#3092e6")
		sky_mat.sky_horizon_color = Color("#aee2fa")
		sky_mat.ground_horizon_color = Color("#c4b678")
		horizon_col = Color("#b5e3f7")
		sun_light.light_color = Color("#fff6e0")
		sun_light.light_energy = 1.04
	else:
		theme_id = 0
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#2d90e8")
		sky_mat.sky_horizon_color = Color("#9ee0fa")
		sky_mat.ground_horizon_color = Color("#7ecbe6")
		horizon_col = Color("#a4e2fa")
		sun_light.light_color = Color("#fff7e3")
		sun_light.light_energy = 1.04

	if road_mat != null:
		road_mat.set_shader_parameter(&"theme_id", theme_id)
		road_mat.set_shader_parameter(&"bridge_mode", p_bridge_mode)
		road_mat.set_shader_parameter(&"horizon_color", horizon_col)

	if bg_key != _current_bg_key:
		_current_bg_key = bg_key
		var bg_tex: Texture2D = PropSpriteLoader.get_highway_tex(bg_key)
		if bg_tex != null and backdrop_mat != null:
			backdrop_mat.albedo_texture = bg_tex

	_ensure_static_road_mesh_built()

func update_world(dt: float, p_curve: float, p_hill: float, p_speed_mps: float, lean_x: float) -> void:
	road_curve = p_curve
	road_hill = p_hill
	road_scroll_m += p_speed_mps * dt

	if road_mat != null:
		road_mat.set_shader_parameter(&"road_scroll_m", road_scroll_m)
		road_mat.set_shader_parameter(&"road_curve", road_curve)
		road_mat.set_shader_parameter(&"road_hill", road_hill)

	if backdrop_inst != null:
		var pan_lat: float = road_curve * 12.5 - lean_x * 0.45
		var far_road_y: float = get_road_y(Z_FAR)
		backdrop_inst.position = Vector3(-pan_lat, 5.5 + far_road_y * 0.55, 91.5)

	_tick_golden_gate_towers(dt, p_speed_mps)
	_tick_landmarks(dt, p_speed_mps)

func _ensure_static_road_mesh_built() -> void:
	if road_mesh == null:
		return
	var sig: String = "%s_%d" % [route_theme, bridge_mode]
	if sig == _built_mesh_sig:
		return
	_built_mesh_sig = sig
	road_mesh.clear_surfaces()

	var cols: int = 7
	var row_count: int = SLICE_COUNT + 1

	var left_ocean: bool = (bridge_mode > 0) or (route_theme == "malibu_coast" or route_theme == "big_sur_bixby")
	var right_ocean: bool = (bridge_mode > 0)
	var left_apron_y: float = -1.15 if bridge_mode > 0 else (-0.42 if left_ocean else 0.85)
	var right_apron_y: float = -1.15 if right_ocean else (2.35 if route_theme == "big_sur_bixby" else 1.25)

	var has_left_rail: bool = (bridge_mode > 0) or (route_theme == "malibu_coast" or route_theme == "big_sur_bixby")
	var has_right_rail: bool = (bridge_mode > 0)
	var rail_h: float = 0.96 if bridge_mode == 2 else (0.86 if bridge_mode == 1 else 0.58)
	var rail_col := Color("#e04f26") if bridge_mode == 2 else Color("#f2eee4")
	rail_col.a = 0.0

	var ground_col := Color(1.0, 1.0, 1.0, 1.0)

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	var lat_profile: Array[float] = [
		-APRON_HALF_WIDTH, -SHOULDER_HALF_WIDTH, -ROAD_HALF_WIDTH, 0.0,
		ROAD_HALF_WIDTH, SHOULDER_HALF_WIDTH, APRON_HALF_WIDTH
	]
	var y_profile: Array[float] = [
		left_apron_y, -0.04, 0.0, 0.035,
		0.0, -0.04, right_apron_y
	]
	var u_profile: Array[float] = [
		-4.4, -1.16, -1.0, 0.0,
		1.0, 1.16, 4.4
	]

	for r in range(row_count):
		var z: float = _z_samples[r]
		for c in range(cols):
			var wx: float = -lat_profile[c]
			var wy: float = y_profile[c]
			verts.append(Vector3(wx, wy, z))
			norms.append(Vector3.UP)
			uvs.append(Vector2(u_profile[c], z))
			colors.append(ground_col)

	for r in range(SLICE_COUNT):
		var row0: int = r * cols
		var row1: int = (r + 1) * cols
		for c in range(cols - 1):
			var i00: int = row0 + c
			var i10: int = row0 + c + 1
			var i01: int = row1 + c
			var i11: int = row1 + c + 1
			indices.append(i00)
			indices.append(i10)
			indices.append(i01)
			indices.append(i10)
			indices.append(i11)
			indices.append(i01)

	if has_left_rail:
		_append_guardrail_strip(verts, norms, uvs, colors, indices, -SHOULDER_HALF_WIDTH + 0.12, rail_h, rail_col, 1.0)
	if has_right_rail:
		_append_guardrail_strip(verts, norms, uvs, colors, indices, SHOULDER_HALF_WIDTH - 0.12, rail_h, rail_col, -1.0)

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	road_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func _append_guardrail_strip(
	verts: PackedVector3Array,
	norms: PackedVector3Array,
	uvs: PackedVector2Array,
	colors: PackedColorArray,
	indices: PackedInt32Array,
	lat_off: float,
	height_m: float,
	rail_col: Color,
	inward_sign: float
) -> void:
	var base_idx: int = verts.size()
	var row_count: int = SLICE_COUNT + 1
	var nrm := Vector3(inward_sign * 0.85, 0.52, 0.0).normalized()

	for r in range(row_count):
		var z: float = _z_samples[r]
		var wx: float = -lat_off
		verts.append(Vector3(wx, -0.05, z))
		norms.append(nrm)
		uvs.append(Vector2(0.0, z))
		colors.append(rail_col)
		verts.append(Vector3(wx, height_m, z))
		norms.append(nrm)
		uvs.append(Vector2(1.0, z))
		colors.append(rail_col)

	for r in range(SLICE_COUNT):
		var b0: int = base_idx + r * 2
		var t0: int = b0 + 1
		var b1: int = base_idx + (r + 1) * 2
		var t1: int = b1 + 1
		indices.append(b0)
		indices.append(t0)
		indices.append(b1)
		indices.append(t0)
		indices.append(t1)
		indices.append(b1)

func _tick_golden_gate_towers(dt: float, speed_mps: float) -> void:
	var show_gg: bool = (bridge_mode == 2)
	for i in range(gg_towers.size()):
		var mi: MeshInstance3D = gg_towers[i]
		mi.visible = show_gg
		if not show_gg:
			continue
		gg_tower_z[i] += speed_mps * dt * 0.92
		if gg_tower_z[i] > 84.0:
			gg_tower_z[i] -= 74.0
		var tz: float = gg_tower_z[i]
		mi.position = get_road_point(tz, 0.0, -0.35)
		mi.rotation.y = PI + get_road_yaw(tz)

# ---- 3D ROADSIDE LANDMARKS ----

func clear_landmarks() -> void:
	for lm in landmarks:
		var n: Node3D = lm.get("node", null) as Node3D
		if n != null and is_instance_valid(n):
			n.queue_free()
	landmarks.clear()

func spawn_landmark(
	stype: String,
	tex_key: String,
	lat_offset_m: float,
	start_z: float,
	height_m: float,
	hp: float,
	scrap_drop: int,
	cash_drop: int,
	ambient: bool = false
) -> Dictionary:
	var tex: Texture2D = PropSpriteLoader.get_highway_tex(tex_key)
	if tex == null or cutout_shader == null:
		return {}

	var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	var w_m: float = height_m * aspect

	var holder := Node3D.new()
	holder.name = "Landmark_%s_%d" % [stype, _next_prop_id]
	props_root.add_child(holder)
	holder.position = get_road_point(start_z, lat_offset_m, 0.0)

	# Grounded asphalt/terrain contact shadow pad beneath every roadside stand & giant redwood!
	if ground_fx_shader != null:
		var sh_mi := MeshInstance3D.new()
		var sq := PlaneMesh.new()
		sq.size = Vector2(w_m * 1.05, maxf(1.6, w_m * 0.55))
		sh_mi.mesh = sq
		sh_mi.position = Vector3(0.0, 0.04, 0.15)
		sh_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var smat := ShaderMaterial.new()
		smat.shader = ground_fx_shader
		smat.set_shader_parameter(&"effect_mode", 0)
		smat.set_shader_parameter(&"tint_color", Color(0.04, 0.03, 0.03, 0.72))
		sh_mi.material_override = smat
		holder.add_child(sh_mi)

	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(w_m, height_m)
	q.center_offset = Vector3(0.0, height_m * 0.48, 0.0)
	mi.mesh = q
	mi.rotation.y = PI
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if is_web_runtime else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var mat := ShaderMaterial.new()
	mat.shader = cutout_shader
	mat.set_shader_parameter(&"albedo_tex", tex)
	mat.set_shader_parameter(&"alpha_cutoff", 0.46)
	mat.set_shader_parameter(&"ambient_boost", 0.56)
	mat.set_shader_parameter(&"wind_sway", 0.08 if stype == "redwood_giant" else 0.0)
	mi.material_override = mat
	holder.add_child(mi)

	var entry: Dictionary = {
		"id": _next_prop_id,
		"type": stype,
		"tex_key": tex_key,
		"node": holder,
		"mesh": mi,
		"mat": mat,
		"lat_m": lat_offset_m,
		"z": start_z,
		"width_m": w_m,
		"height_m": height_m,
		"hp": hp,
		"max_hp": hp,
		"scrap": scrap_drop,
		"cash": cash_drop,
		"hit_flash": 0.0,
		"ambient": ambient,
		"lane_x": lat_offset_m / ROAD_HALF_WIDTH,
		"depth": clampf(1.0 - start_z / Z_FAR, 0.02, 1.0)
	}
	_next_prop_id += 1
	landmarks.append(entry)
	return entry

func _tick_landmarks(dt: float, speed_mps: float) -> void:
	for i in range(landmarks.size() - 1, -1, -1):
		var lm: Dictionary = landmarks[i]
		var z_now: float = float(lm["z"]) + speed_mps * dt * 0.90
		lm["z"] = z_now
		lm["depth"] = clampf(1.0 - z_now / Z_FAR, 0.02, 1.0)

		var hf: float = maxf(0.0, float(lm["hit_flash"]) - dt * 7.5)
		lm["hit_flash"] = hf
		var mat: ShaderMaterial = lm.get("mat", null) as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter(&"flash", clampf(hf, 0.0, 1.0))

		var holder: Node3D = lm.get("node", null) as Node3D
		if holder != null and is_instance_valid(holder):
			holder.position = get_road_point(z_now, float(lm["lat_m"]), -0.05)

		if z_now > Z_FAR + 4.0:
			if holder != null and is_instance_valid(holder):
				holder.queue_free()
			landmarks.remove_at(i)

func remove_landmark(lm: Dictionary) -> void:
	var holder: Node3D = lm.get("node", null) as Node3D
	if holder != null and is_instance_valid(holder):
		holder.queue_free()
	landmarks.erase(lm)

# ---- ZERO-ALLOCATION POOLED 3D PARTICLE BURST HELPER ----

func spawn_burst_particles_3d(
	world_pos: Vector3,
	base_color: Color,
	amount_count: int = 14,
	speed_min: float = 3.5,
	speed_max: float = 10.5,
	lifetime_sec: float = 0.42,
	quad_size: float = 0.22,
	gravity_y: float = -14.0,
	_additive: bool = false
) -> void:
	if _burst_pool.is_empty():
		return
	var p: CPUParticles3D = _burst_pool[_burst_cursor]
	_burst_cursor = (_burst_cursor + 1) % _burst_pool.size()

	p.emitting = false
	p.amount = clampi(amount_count if not is_web_runtime else mini(8, amount_count), 4, 24)
	p.lifetime = lifetime_sec
	p.initial_velocity_min = speed_min
	p.initial_velocity_max = speed_max
	p.gravity = Vector3(0.0, gravity_y, 6.0)
	var qm: QuadMesh = p.mesh as QuadMesh
	if qm != null:
		qm.size = Vector2(quad_size, quad_size)
	if p.color_ramp != null:
		p.color_ramp.set_color(0, base_color)
		p.color_ramp.set_color(1, Color(base_color.r, base_color.g, base_color.b, 0.0))

	p.global_position = world_pos
	p.restart()

func spawn_comic_explosion_billboard(world_pos: Vector3, scale_m: float = 2.4, tint: Color = Color.WHITE, duration: float = 0.34) -> void:
	var tex: Texture2D = PropSpriteLoader.get_highway_tex("fx_comic_explosion")
	if tex == null or cutout_shader == null:
		return
	var mi := MeshInstance3D.new()
	var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	var q := QuadMesh.new()
	q.size = Vector2(scale_m * aspect, scale_m)
	mi.mesh = q
	mi.rotation.y = PI
	mi.rotation.z = randf_range(-0.35, 0.35)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat := ShaderMaterial.new()
	mat.shader = cutout_shader
	mat.set_shader_parameter(&"albedo_tex", tex)
	mat.set_shader_parameter(&"tint_color", tint)
	mat.set_shader_parameter(&"ambient_boost", 0.72)
	mat.set_shader_parameter(&"alpha_cutoff", 0.40)
	mi.material_override = mat

	add_child(mi)
	mi.global_position = world_pos
	mi.scale = Vector3.ONE * 0.35

	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 1.18, duration * 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "scale", Vector3.ONE * 0.72, duration * 0.62)
	tw.tween_callback(mi.queue_free)
