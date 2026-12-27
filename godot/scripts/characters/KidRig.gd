class_name KidRig
extends Node3D

# Hand-Drawn Frame-by-Frame 1990s Cartoon Network Boy Animator in True 3D Diorama Space!
# Renders the 7 spine-registered & sole-aligned Nano Banana frames onto a shadow-casting
# 3D cutout quad (`diorama_cutout.gdshader`) anchored cleanly on Y = 0.0!

const WORLD_CHAR_H: float = 1.72 # Meters in 3D diorama space

var facing_right: bool = true
var walk_phase: float = 0.0
var is_moving: bool = false
var anim_time: float = 0.0
var pickup_pop: float = 0.0
var _idle_pose_timer: float = 0.0
var _use_alt_idle: bool = false
var _move_hold: float = 0.0

var _pivot: Node3D
var _quad: MeshInstance3D
var _mat: ShaderMaterial
var _qmesh: QuadMesh
var _squash_tween: Tween = null
var _last_frame_key: String = ""

func _ready() -> void:
	_pivot = Node3D.new()
	add_child(_pivot)

	_quad = MeshInstance3D.new()
	_qmesh = QuadMesh.new()
	_qmesh.size = Vector2(WORLD_CHAR_H * (460.0 / 560.0), WORLD_CHAR_H)
	_quad.mesh = _qmesh
	# Anchor bottom of quad exactly at Y = 0.0!
	_quad.position = Vector3(0.0, WORLD_CHAR_H * 0.5, 0.0)
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("ambient_boost", 0.15)
	_quad.material_override = _mat
	_pivot.add_child(_quad)

	# Grounded 3D contact shadow disc directly beneath sneakers (pairs with DirectionalLight3D cast silhouette!)
	var csh := MeshInstance3D.new()
	var cplane := PlaneMesh.new()
	cplane.size = Vector2(0.86, 0.40)
	csh.mesh = cplane
	csh.position = Vector3(0.0, 0.012, 0.02)
	csh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cmat.albedo_color = Color(0.05, 0.03, 0.02, 0.34)
	csh.material_override = cmat
	add_child(csh)

	_apply_frame_texture("char_kid_idle_0")

func set_light_tint(c: Color) -> void:
	if _mat != null:
		_mat.set_shader_parameter("tint_color", c)

func set_motion(vel2d: Vector2, delta: float) -> void:
	anim_time += delta
	var speed: float = vel2d.length()
	if speed > 18.0:
		is_moving = true
		_move_hold = 0.06
		var spd_factor: float = clampf(speed / 285.0, 0.72, 1.30)
		walk_phase += delta * 10.6 * spd_factor
		if absf(vel2d.x) > 6.0:
			facing_right = vel2d.x >= 0.0
	else:
		if _move_hold > 0.0:
			_move_hold = maxf(0.0, _move_hold - delta)
		else:
			is_moving = false

	if pickup_pop > 0.0:
		pickup_pop = maxf(0.0, pickup_pop - delta * 2.6)

	_idle_pose_timer += delta
	if not _use_alt_idle and _idle_pose_timer >= 3.0:
		_use_alt_idle = true
		_idle_pose_timer = 0.0
	elif _use_alt_idle and _idle_pose_timer >= 1.6:
		_use_alt_idle = false
		_idle_pose_timer = 0.0

	_update_visual_pose()

func trigger_pickup_bounce() -> void:
	pickup_pop = 1.0
	if _squash_tween != null:
		_squash_tween.kill()
	if _pivot != null:
		var flip_s: float = 1.0 if facing_right else -1.0
		_pivot.scale = Vector3(1.18 * flip_s, 0.84, 1.0)
		_squash_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_squash_tween.tween_property(_pivot, "scale", Vector3(1.0 * flip_s, 1.0, 1.0), 0.24)

func get_striking_foot_offset_x(_half_cycle: int) -> float:
	var dir: float = 1.0 if facing_right else -1.0
	return 0.16 * dir

func _get_walk_frame_index() -> int:
	var cyc: float = fposmod(walk_phase, TAU) / TAU
	return clampi(int(floor(cyc * 4.0)), 0, 3)

func _apply_frame_texture(frame_key: String) -> void:
	if frame_key == _last_frame_key:
		return
	var tex: Texture2D = PropSpriteLoader.get_side_sprite(frame_key)
	if tex == null:
		tex = PropSpriteLoader.get_side_sprite("char_kid")
	if tex == null or _mat == null:
		return
	_last_frame_key = frame_key
	_mat.set_shader_parameter("albedo_tex", tex)
	var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
	_qmesh.size = Vector2(WORLD_CHAR_H * aspect, WORLD_CHAR_H)

func _update_visual_pose() -> void:
	if _pivot == null:
		return
	var walk_idx: int = _get_walk_frame_index()
	var frame_key: String = "char_kid_idle_0"
	if pickup_pop > 0.08:
		frame_key = "char_kid_pickup"
	elif is_moving:
		frame_key = "char_kid_walk_%d" % walk_idx
	else:
		frame_key = "char_kid_idle_1" if _use_alt_idle else "char_kid_idle_0"
	_apply_frame_texture(frame_key)

	var flip_x: float = 1.0 if facing_right else -1.0
	if _squash_tween != null and _squash_tween.is_running():
		_pivot.scale.x = absf(_pivot.scale.x) * flip_x
		return

	var sx: float = 1.0
	var sy: float = 1.0
	var lean_z: float = 0.0
	if is_moving:
		var step_pulse: float = sin(walk_phase * 2.0)
		sx = 1.0 - step_pulse * 0.022
		sy = 1.0 + step_pulse * 0.026
		lean_z = -0.032 * flip_x
	else:
		var breath: float = sin(anim_time * 3.0)
		sx = 1.0 - breath * 0.012
		sy = 1.0 + breath * 0.016

	_pivot.scale = Vector3(sx * flip_x, sy, 1.0)
	_pivot.rotation.z = lean_z
