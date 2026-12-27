class_name HighwayWorld3D
extends Node3D

# OPERATION: WAY-BACK! — True 3D Winding & Undulating California Highway World (Godot 4.8)
# - ProceduralSkyMaterial + TONE_MAPPER_AGX + atmospheric depth fog + subtle glow per California route theme
# - DirectionalLight3D with real-time 3D shadows cast by every pursuing vehicle, chopper, log, barrel & stand
# - 46-slice dynamic 3D ArrayMesh highway ribbon with S-bends, hills, double-yellow stripes, ocean surf & bridge curbs
# - Far panoramic hand-painted California gouache horizon (bg_coast.jpg / bg_desert.jpg / bg_redwoods.jpg)
# - True 3D Golden Gate Tower portals & streaming 3D California roadside landmarks using diorama_cutout.gdshader

const ROAD_HALF_WIDTH: float = 5.20
const SHOULDER_HALF_WIDTH: float = 6.05
const APRON_HALF_WIDTH: float = 34.0
const Z_NEAR: float = -2.2
const Z_FAR: float = 88.0
const SLICE_COUNT: int = 46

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

var world_env: WorldEnvironment = null
var env: Environment = null
var sky_mat: ProceduralSkyMaterial = null
var sun_light: DirectionalLight3D = null

var road_mesh_inst: MeshInstance3D = null
var road_mesh: ArrayMesh = null
var road_mat: ShaderMaterial = null

var backdrop_inst: MeshInstance3D = null
var backdrop_mat: StandardMaterial3D = null
var _current_bg_key: String = ""

var props_root: Node3D = null
var gg_towers: Array[MeshInstance3D] = []
var gg_tower_z: Array[float] = [20.0, 56.0]

var cutout_shader: Shader = null
var beam_shader: Shader = null
var _z_samples: PackedFloat32Array = PackedFloat32Array()

# Active 3D roadside scenery landmarks (dicts holding Node3D + MeshInstance3D + gameplay loot data)
var landmarks: Array[Dictionary] = []
var _next_prop_id: int = 1000

func _ready() -> void:
	cutout_shader = load("res://shaders/diorama_cutout.gdshader") as Shader
	beam_shader = load("res://shaders/highway_fx_beam.gdshader") as Shader
	_precompute_z_slices()
	_setup_environment_and_sun()
	_setup_horizon_backdrop()
	_setup_road_mesh()
	props_root = Node3D.new()
	props_root.name = "RoadsideProps3D"
	add_child(props_root)
	_setup_golden_gate_towers()

func _precompute_z_slices() -> void:
	_z_samples.resize(SLICE_COUNT + 1)
	for i in range(SLICE_COUNT + 1):
		var u: float = float(i) / float(SLICE_COUNT)
		# Slightly denser slices near the station-wagon tailgate (Z = -2..25m) for buttery smooth curves & shadows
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
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.78
	env.ambient_light_energy = 1.05
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.06
	env.fog_enabled = true
	env.fog_light_color = Color("#9ad6f5")
	env.fog_density = 0.0055
	env.fog_sky_affect = 0.15

	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "CaliforniaSun3D"
	# Shines from upper-front-left down onto the rear-facing highway so cutouts are warmly lit
	# and cast crisp 3D vehicle & helicopter shadows onto the asphalt right beneath/behind them!
	sun_light.rotation_degrees = Vector3(-52.0, 156.0, 0.0)
	sun_light.light_color = Color("#fff5e0")
	sun_light.light_energy = 1.28
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 68.0
	sun_light.shadow_bias = 0.04
	sun_light.shadow_normal_bias = 1.4
	add_child(sun_light)

func _setup_horizon_backdrop() -> void:
	backdrop_inst = MeshInstance3D.new()
	backdrop_inst.name = "CaliforniaPaintedPanorama"
	backdrop_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Wide panoramic quad facing -Z (toward the rear-facing Camera3D at Z=0)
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

	var sh := load("res://shaders/highway_road.gdshader") as Shader
	road_mat = ShaderMaterial.new()
	road_mat.shader = sh
	road_mesh_inst.material_override = road_mat
	add_child(road_mesh_inst)
	_rebuild_road_mesh()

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
		mat.set_shader_parameter(&"alpha_cutoff", 0.42)
		mat.set_shader_parameter(&"ambient_boost", 0.34)
		mi.material_override = mat
		mi.visible = false
		props_root.add_child(mi)
		gg_towers.append(mi)

# ---- COORDINATE & CURVE HELPERS ----
# Note: Camera3D sits at Z=0 looking toward +Z with +Y up.
# Therefore screen-right (+lat) maps to world -X: world_pos = Vector3(-lat, y, z).

func get_road_lat(z: float) -> float:
	var d_norm: float = clampf(maxf(0.0, z) / Z_FAR, 0.0, 1.2)
	# Smooth S-bend profile: anchored at 0 right behind the tailgate (Z=0..2m), sweeping smoothly into the distance
	var main_bend: float = road_curve * pow(d_norm, 1.78) * 19.5
	var s_ripple: float = sin(d_norm * PI * 1.35 + road_scroll_m * 0.018) * road_curve * d_norm * 2.2
	return main_bend + s_ripple

func get_road_y(z: float) -> float:
	var d_norm: float = clampf(maxf(0.0, z) / Z_FAR, 0.0, 1.2)
	# Road_hill positive = valley dip (distant road rises), negative = cresting hill!
	var arch: float = sin(d_norm * PI * 0.95) * (-road_hill * 0.22) + pow(d_norm, 1.65) * (-road_hill * 0.16)
	return arch

func get_road_yaw(z: float) -> float:
	var lat0: float = get_road_lat(z - 0.8)
	var lat1: float = get_road_lat(z + 0.8)
	# World X = -lat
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

	if p_is_redwoods:
		theme_id = 4
		bg_key = "bg_redwoods"
		sky_mat.sky_top_color = Color("#8f4f34")
		sky_mat.sky_horizon_color = Color("#e3955c")
		sky_mat.ground_horizon_color = Color("#6e4c33")
		env.fog_light_color = Color("#c98353")
		env.fog_density = 0.0082
		sun_light.light_color = Color("#ffd9a6")
		sun_light.light_energy = 1.18
	elif p_bridge_mode == 2:
		# Golden Gate Bridge & SF Bay Marine Fog
		theme_id = 0
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#5f8fb0")
		sky_mat.sky_horizon_color = Color("#c8dae6")
		sky_mat.ground_horizon_color = Color("#8daab8")
		env.fog_light_color = Color("#bfd4e0")
		env.fog_density = 0.0088
		sun_light.light_color = Color("#fff0db")
		sun_light.light_energy = 1.22
	elif theme_name == "mojave_canyon":
		theme_id = 1
		bg_key = "bg_desert"
		sky_mat.sky_top_color = Color("#2e8be0")
		sky_mat.sky_horizon_color = Color("#f5cfa0")
		sky_mat.ground_horizon_color = Color("#d69a5c")
		env.fog_light_color = Color("#ebd0a7")
		env.fog_density = 0.0052
		sun_light.light_color = Color("#fff1d0")
		sun_light.light_energy = 1.38
	elif theme_name == "big_sur_bixby":
		theme_id = 2
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#247cc9")
		sky_mat.sky_horizon_color = Color("#9fd8f2")
		sky_mat.ground_horizon_color = Color("#6fb2cc")
		env.fog_light_color = Color("#a8dcf0")
		env.fog_density = 0.0062
		sun_light.light_color = Color("#fff7e6")
		sun_light.light_energy = 1.30
	elif theme_name == "santa_cruz":
		theme_id = 3
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#3092e6")
		sky_mat.sky_horizon_color = Color("#aee2fa")
		sky_mat.ground_horizon_color = Color("#c4b678")
		env.fog_light_color = Color("#b5e3f7")
		env.fog_density = 0.0050
		sun_light.light_color = Color("#fff6e0")
		sun_light.light_energy = 1.32
	else:
		# Malibu Sunny Coast
		theme_id = 0
		bg_key = "bg_coast"
		sky_mat.sky_top_color = Color("#2d90e8")
		sky_mat.sky_horizon_color = Color("#9ee0fa")
		sky_mat.ground_horizon_color = Color("#7ecbe6")
		env.fog_light_color = Color("#a4e2fa")
		env.fog_density = 0.0048
		sun_light.light_color = Color("#fff7e3")
		sun_light.light_energy = 1.34

	if road_mat != null:
		road_mat.set_shader_parameter(&"theme_id", theme_id)
		road_mat.set_shader_parameter(&"bridge_mode", p_bridge_mode)

	if bg_key != _current_bg_key:
		_current_bg_key = bg_key
		var bg_tex: Texture2D = PropSpriteLoader.get_highway_tex(bg_key)
		if bg_tex != null and backdrop_mat != null:
			backdrop_mat.albedo_texture = bg_tex

func update_world(dt: float, p_curve: float, p_hill: float, p_speed_mps: float, lean_x: float) -> void:
	road_curve = p_curve
	road_hill = p_hill
	road_scroll_m += p_speed_mps * dt

	if road_mat != null:
		road_mat.set_shader_parameter(&"road_scroll_m", road_scroll_m)

	# Parallax-pan the far hand-painted California gouache horizon smoothly with road curve & hill!
	if backdrop_inst != null:
		var pan_lat: float = road_curve * 12.5 - lean_x * 0.45
		var far_road_y: float = get_road_y(Z_FAR)
		backdrop_inst.position = Vector3(-pan_lat, 5.5 + far_road_y * 0.55, 91.5)

	_rebuild_road_mesh()
	_tick_golden_gate_towers(dt, p_speed_mps)
	_tick_landmarks(dt, p_speed_mps)

func _rebuild_road_mesh() -> void:
	if road_mesh == null:
		return
	road_mesh.clear_surfaces()

	# 7 cross-section points per Z slice:
	# [0] Far-left biome, [1] Left shoulder outer, [2] Left asphalt edge, [3] Road crown center,
	# [4] Right asphalt edge, [5] Right shoulder outer, [6] Far-right biome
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
	rail_col.a = 0.0 # Signals highway_road.gdshader vertex() that this is raised guardrail geometry!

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
		var center_lat: float = get_road_lat(z)
		var base_y: float = get_road_y(z)
		for c in range(cols):
			var wx: float = -(center_lat + lat_profile[c])
			var wy: float = base_y + y_profile[c]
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

	# Raised 3D Bridge Balustrades & Coastal Cliff Guardrails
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
		var wx: float = -(get_road_lat(z) + lat_off)
		var wy: float = get_road_y(z)
		# Bottom vertex
		verts.append(Vector3(wx, wy - 0.05, z))
		norms.append(nrm)
		uvs.append(Vector2(0.0, z))
		colors.append(rail_col)
		# Top cap vertex
		verts.append(Vector3(wx, wy + height_m, z))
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

# ---- 3D ROADSIDE LANDMARKS (CASTING REAL 3D SHADOWS + SHOOTABLE LOOT!) ----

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

	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(w_m, height_m)
	q.center_offset = Vector3(0.0, height_m * 0.48, 0.0)
	mi.mesh = q
	mi.rotation.y = PI
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var mat := ShaderMaterial.new()
	mat.shader = cutout_shader
	mat.set_shader_parameter(&"albedo_tex", tex)
	mat.set_shader_parameter(&"alpha_cutoff", 0.42)
	mat.set_shader_parameter(&"ambient_boost", 0.34)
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
		# Backwards-compat fields
		"lane_x": lat_offset_m / ROAD_HALF_WIDTH,
		"depth": clampf(1.0 - start_z / Z_FAR, 0.02, 1.0)
	}
	_next_prop_id += 1
	landmarks.append(entry)
	return entry

func _tick_landmarks(dt: float, speed_mps: float) -> void:
	for i in range(landmarks.size() - 1, -1, -1):
		var lm: Dictionary = landmarks[i]
		# Stationary roadside props recede down +Z away from Dad's speeding station wagon!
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

# ---- ONE-SHOT 3D GPU PARTICLE BURST HELPER (SPARKS, SODA FOAM, SMOKE, WATER, FIREWORKS) ----

func spawn_burst_particles_3d(
	world_pos: Vector3,
	base_color: Color,
	amount_count: int = 16,
	speed_min: float = 3.5,
	speed_max: float = 10.5,
	lifetime_sec: float = 0.45,
	quad_size: float = 0.24,
	gravity_y: float = -14.0,
	additive: bool = false
) -> void:
	var p := GPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.94
	p.amount = maxi(4, amount_count)
	p.lifetime = lifetime_sec
	p.visibility_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.0, 0.65, -0.35)
	pm.spread = 155.0
	pm.initial_velocity_min = speed_min
	pm.initial_velocity_max = speed_max
	pm.gravity = Vector3(0.0, gravity_y, 6.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.35

	var grad := Gradient.new()
	grad.set_color(0, base_color)
	grad.set_color(1, Color(base_color.r, base_color.g, base_color.b, 0.0))
	var grad_tex := GradientTexture1D.new()
	grad_tex.gradient = grad
	pm.color_ramp = grad_tex
	p.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(quad_size, quad_size)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.material = sm
	p.draw_pass_1 = qm

	add_child(p)
	p.global_position = world_pos
	p.emitting = true
	p.finished.connect(p.queue_free)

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
	mat.set_shader_parameter(&"ambient_boost", 0.85)
	mat.set_shader_parameter(&"alpha_cutoff", 0.35)
	mi.material_override = mat

	add_child(mi)
	mi.global_position = world_pos
	mi.scale = Vector3.ONE * 0.35

	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 1.18, duration * 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "scale", Vector3.ONE * 0.72, duration * 0.62)
	tw.tween_callback(mi.queue_free)
