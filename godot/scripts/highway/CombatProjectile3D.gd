class_name CombatProjectile3D
extends Node3D

# OPERATION: WAY-BACK! — Real 3D Physical Projectiles, Counter-Reflect Rockets, Rolling Hazards & Debris
# - Zero hitscan laser lines! Every player shot, enemy rocket, hand-tossed throwable, rolling oil barrel,
#   rolling Redwood log, and blown-off tire/turret scrap travels in true 3D space with Godot 4.8 Trail3D!
# - Casts real 3D shadows onto the curved California highway via diorama_cutout.gdshader.

enum Kind {
	PLAYER_SHOT,
	PLAYER_THROWABLE,
	ENEMY_SHOT,
	ROLLING_HAZARD,
	DEBRIS,
	SONIC_SHOCKWAVE
}

var kind: Kind = Kind.PLAYER_SHOT
var sub_type: String = "finger" # chassis_id / enemy proj kind / "oil_barrel" / "redwood_log" / "tire" / "scrap"
var payload_id: String = "mentos_fizz"
var weapon_data: Dictionary = {}

var velocity: Vector3 = Vector3.ZERO
var gravity_y: float = 0.0
var spin_speed: float = 0.0
var corkscrew_amp: float = 0.0
var corkscrew_phase: float = 0.0
var bounces_left: int = 0
var bounce_damping: float = 0.68

var damage: float = 20.0
var splash_radius_m: float = 0.0
var hit_radius_m: float = 0.55
var hp: float = 35.0
var max_hp: float = 35.0

var is_reflected: bool = false
var owner_vehicle_id: int = -1
var target_lat_m: float = 0.0
var current_lat_m: float = 0.0
var current_z_m: float = 10.0
var hazard_forward_speed_mps: float = 9.5

var life: float = 0.0
var max_life: float = 3.2
var alive: bool = true

var mesh_inst: MeshInstance3D = null
var shader_mat: ShaderMaterial = null
var trail: Trail3D = null

func setup_sprite_and_trail(
	cutout_shader: Shader,
	tex_key: String,
	size_m: float,
	trail_col: Color,
	trail_width: float = 0.22,
	trail_lifetime: float = 0.22,
	additive_trail: bool = true,
	casts_shadow: bool = true,
	tint: Color = Color.WHITE
) -> void:
	var tex: Texture2D = PropSpriteLoader.get_highway_tex(tex_key)
	if tex == null:
		tex = PropSpriteLoader.get_ui_icon(tex_key)

	mesh_inst = MeshInstance3D.new()
	var aspect: float = 1.0
	if tex != null:
		aspect = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	var q := QuadMesh.new()
	q.size = Vector2(size_m * aspect, size_m)
	mesh_inst.mesh = q
	mesh_inst.rotation.y = PI
	mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if cutout_shader != null and tex != null:
		shader_mat = ShaderMaterial.new()
		shader_mat.shader = cutout_shader
		shader_mat.set_shader_parameter(&"albedo_tex", tex)
		shader_mat.set_shader_parameter(&"tint_color", tint)
		shader_mat.set_shader_parameter(&"alpha_cutoff", 0.36)
		shader_mat.set_shader_parameter(&"ambient_boost", 0.58 if kind != Kind.DEBRIS else 0.36)
		mesh_inst.material_override = shader_mat
	add_child(mesh_inst)

	if trail_width > 0.01 and trail_lifetime > 0.01:
		trail = Trail3D.new()
		trail.limit_mode = Trail3D.LIMIT_MODE_LIFETIME
		trail.lifetime = trail_lifetime
		trail.width = trail_width
		trail.min_section_length = 0.08
		trail.mesh_alignment = LineBase3D.MESH_ALIGNMENT_BILLBOARD
		trail.material_mode = LineBase3D.MATERIAL_MODE_ADD if additive_trail else LineBase3D.MATERIAL_MODE_MIX

		var taper := Curve.new()
		taper.add_point(Vector2(0.0, 1.0))
		taper.add_point(Vector2(1.0, 0.0))
		trail.width_curve = taper

		var grad := Gradient.new()
		grad.set_color(0, trail_col)
		grad.set_color(1, Color(trail_col.r, trail_col.g, trail_col.b, 0.0))
		trail.color_gradient = grad
		trail.emitting = true
		add_child(trail)

func setup_sonic_shockwave(beam_shader: Shader, start_radius: float = 1.1) -> void:
	kind = Kind.SONIC_SHOCKWAVE
	sub_type = "sonic_snap"
	max_life = 0.28
	hit_radius_m = 3.9

	mesh_inst = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(start_radius * 2.0, start_radius * 2.0)
	mesh_inst.mesh = q
	mesh_inst.rotation.y = PI
	mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if beam_shader != null:
		shader_mat = ShaderMaterial.new()
		shader_mat.shader = beam_shader
		shader_mat.set_shader_parameter(&"effect_kind", 1)
		shader_mat.set_shader_parameter(&"beam_color", Color(0.42, 0.96, 1.0, 0.92))
		shader_mat.set_shader_parameter(&"energy", 2.4)
		shader_mat.set_shader_parameter(&"pulse_speed", 22.0)
		mesh_inst.material_override = shader_mat
	add_child(mesh_inst)

func flash_hit() -> void:
	if shader_mat != null and kind != Kind.SONIC_SHOCKWAVE:
		shader_mat.set_shader_parameter(&"flash", 1.0)
		var tw := create_tween()
		tw.tween_method(func(v: float) -> void:
			if shader_mat != null:
				shader_mat.set_shader_parameter(&"flash", v)
		, 1.0, 0.0, 0.10)

func reflect_toward(target_world_pos: Vector3, counter_speed: float = 58.0) -> void:
	is_reflected = true
	kind = Kind.PLAYER_SHOT
	sub_type = "reflected_rocket"
	damage = roundf(damage * 2.6 + 95.0)
	splash_radius_m = 3.2
	hit_radius_m = 0.95
	gravity_y = 0.0
	life = 0.0
	max_life = 1.8
	var dir: Vector3 = (target_world_pos - global_position).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3(0.0, 0.0, 1.0)
	velocity = dir * counter_speed
	spin_speed = 18.0
	if shader_mat != null:
		shader_mat.set_shader_parameter(&"tint_color", Color(1.0, 0.92, 0.35, 1.0))
	if trail != null:
		var grad := Gradient.new()
		grad.set_color(0, Color("#ffd23f"))
		grad.set_color(1, Color(1.0, 0.35, 0.15, 0.0))
		trail.color_gradient = grad
		trail.width = 0.36
		trail.clear()

func step_motion(dt: float, world: HighwayWorld3D) -> bool:
	# Returns true when projectile touches or bounces on the 3D asphalt this frame!
	if not alive:
		return false
	life += dt
	if life >= max_life:
		alive = false
		return false

	if kind == Kind.SONIC_SHOCKWAVE:
		global_position += velocity * dt
		var grow: float = 1.0 + (life / maxf(0.01, max_life)) * 3.4
		if mesh_inst != null:
			mesh_inst.scale = Vector3(grow, grow, 1.0)
			mesh_inst.rotation.z += 7.5 * dt
		hit_radius_m = 1.4 + grow * 1.15
		return false

	if kind == Kind.ROLLING_HAZARD and world != null:
		current_z_m -= hazard_forward_speed_mps * dt
		current_lat_m = lerpf(current_lat_m, target_lat_m, minf(1.0, dt * 1.4))
		spin_speed = 11.5
		if mesh_inst != null:
			mesh_inst.rotation.z += spin_speed * dt
		var hop: float = absf(sin(life * 11.0)) * (0.22 if sub_type == "redwood_log" else 0.14)
		var radius_y: float = 0.56 if sub_type == "redwood_log" else 0.46
		global_position = world.get_road_point(current_z_m, current_lat_m, radius_y + hop)
		return false

	velocity.y -= gravity_y * dt
	var step_vec: Vector3 = velocity * dt
	if corkscrew_amp > 0.001:
		corkscrew_phase += dt * 18.0
		step_vec.x += cos(corkscrew_phase) * corkscrew_amp * dt * 14.0
		step_vec.y += sin(corkscrew_phase) * corkscrew_amp * dt * 14.0

	global_position += step_vec

	if mesh_inst != null and absf(spin_speed) > 0.01:
		mesh_inst.rotation.z += spin_speed * dt

	# Check real 3D highway surface contact / bounce!
	if world != null and global_position.z >= -1.0 and global_position.z <= HighwayWorld3D.Z_FAR:
		var road_y: float = world.get_road_y(global_position.z) + 0.24
		if global_position.y <= road_y and velocity.y < 0.0:
			global_position.y = road_y
			if bounces_left > 0:
				bounces_left -= 1
				velocity.y = absf(velocity.y) * bounce_damping
				velocity.x *= 0.88
				return true
			elif kind == Kind.PLAYER_THROWABLE or sub_type == "tube_cannon":
				# Detonate mortar/throwable right on the 3D asphalt!
				alive = false
				return true
			elif kind == Kind.DEBRIS:
				velocity.y = absf(velocity.y) * 0.45
				if velocity.y < 1.0:
					velocity.y = 0.0
				return true

	return false
