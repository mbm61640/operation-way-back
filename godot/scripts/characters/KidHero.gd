class_name KidHero
extends CharacterBody3D

# True 3D Diorama Belt-Scroller Player Controller (Godot 4.8 CharacterBody3D!)
# - Smooth X/Z movement across a lit 3D diorama floor with real capsule collision around furniture & cars
# - Casts real-time 3D directional silhouette shadows via KidRig's cutout quad
# - Drives smooth 3D theatrical camera with lookahead, subtle orbit parallax, and trauma shake!
# - Maintains backwards-compatible 2D stage `position_2d` helpers for seamless stage queries.

const MOVE_SPEED_X: float = 4.15 # meters/sec
const MOVE_SPEED_Z: float = 2.95 # meters/sec
const ACCEL: float = 28.0
const FRICTION: float = 30.0
const INTERACT_RADIUS_3D: float = 1.48

var rig: KidRig
var dust_particles: CPUParticles3D
var floor_surface: String = "wood"
var light_tint: Color = Color.WHITE
var _last_step_half_cycle: int = -999999
var nearest_interactable: Node = null

var stage_width: float = 1440.0
var stage_height: float = 766.0
var actor_scale: float = 1.0
var floor_min_x_3d: float = -7.5
var floor_max_x_3d: float = 7.5
var floor_min_z_3d: float = -1.95
var floor_max_z_3d: float = 2.35

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.24
	cap.height = 1.20
	col.shape = cap
	col.position = Vector3(0.0, 0.60, 0.0)
	add_child(col)

	# 3D Footstep Dust Puffs (CPUParticles3D for zero shader-compile hitching on Desktop & Web!)
	dust_particles = CPUParticles3D.new()
	dust_particles.position = Vector3(0.0, 0.06, 0.0)
	dust_particles.emitting = false
	dust_particles.one_shot = true
	dust_particles.explosiveness = 0.88
	dust_particles.amount = 6
	dust_particles.lifetime = 0.26
	dust_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust_particles.direction = Vector3(0.0, 1.0, 0.0)
	dust_particles.spread = 65.0
	dust_particles.initial_velocity_min = 0.45
	dust_particles.initial_velocity_max = 1.15
	dust_particles.gravity = Vector3(0.0, -2.2, 0.0)
	dust_particles.scale_amount_min = 0.55
	dust_particles.scale_amount_max = 1.05
	dust_particles.color = Color(0.95, 0.90, 0.78, 0.72)
	var qm := QuadMesh.new()
	qm.size = Vector2(0.12, 0.12)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.vertex_color_use_as_albedo = true
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.96, 0.91, 0.80, 0.68)
	qm.material = smat
	dust_particles.mesh = qm
	add_child(dust_particles)

	rig = KidRig.new()
	add_child(rig)
	rig.set_light_tint(light_tint)

func set_light_tint(c: Color) -> void:
	light_tint = c
	if rig != null:
		rig.set_light_tint(c)

func configure_bounds_3d(min_x: float, max_x: float, min_z: float, max_z: float, p_actor_scale: float = 1.0) -> void:
	floor_min_x_3d = min_x
	floor_max_x_3d = max_x
	floor_min_z_3d = min_z
	floor_max_z_3d = max_z
	actor_scale = p_actor_scale
	# Keep subtle scale consistency per stage while Camera3D handles real Z foreshortening!
	var visual_s: float = clampf(p_actor_scale * 1.08, 0.82, 1.18)
	if rig != null:
		rig.scale = Vector3.ONE * visual_s
	position.x = clampf(position.x, floor_min_x_3d, floor_max_x_3d)
	position.z = clampf(position.z, floor_min_z_3d, floor_max_z_3d)
	position.y = 0.0

func _physics_process(delta: float) -> void:
	if GameState.modal_open:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		velocity.z = move_toward(velocity.z, 0.0, FRICTION * delta)
		velocity.y = 0.0
		move_and_slide()
		position.y = 0.0
		rig.set_motion(Vector2.ZERO, delta)
		_last_step_half_cycle = -999999
		return

	var input_vec := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	var relic_mult: float = 1.18 if GameState.has_relic("lucky_skate_wheel") else 1.0
	if input_vec.length() > 0.05:
		var tx: float = input_vec.x * MOVE_SPEED_X * relic_mult
		var tz: float = input_vec.y * MOVE_SPEED_Z * relic_mult
		velocity.x = move_toward(velocity.x, tx, ACCEL * relic_mult * delta)
		velocity.z = move_toward(velocity.z, tz, ACCEL * relic_mult * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		velocity.z = move_toward(velocity.z, 0.0, FRICTION * delta)
	velocity.y = 0.0

	move_and_slide()
	position.x = clampf(position.x, floor_min_x_3d, floor_max_x_3d)
	position.z = clampf(position.z, floor_min_z_3d, floor_max_z_3d)
	position.y = 0.0

	# Map 3D m/s velocity back to legacy ~px/s scale for KidRig walk cadence
	var motion_2d := Vector2(velocity.x * 74.0, velocity.z * 74.0)
	rig.set_motion(motion_2d, delta)

	var moving: bool = motion_2d.length() > 24.0 and rig.is_moving
	if moving:
		var step_half_cycle: int = floori((rig.walk_phase - 0.62) / PI)
		if _last_step_half_cycle == -999999:
			_last_step_half_cycle = step_half_cycle
		elif step_half_cycle > _last_step_half_cycle:
			_last_step_half_cycle = step_half_cycle
			AudioSynth.play_step(floor_surface)
			dust_particles.position = Vector3(rig.get_striking_foot_offset_x(step_half_cycle), 0.05, 0.0)
			dust_particles.restart()
	else:
		_last_step_half_cycle = -999999

	_update_nearest_interactable()

func _unhandled_input(event: InputEvent) -> void:
	if GameState.modal_open:
		return
	if event.is_action_pressed("interact") and nearest_interactable != null and is_instance_valid(nearest_interactable):
		if nearest_interactable.has_method("trigger_interact"):
			rig.trigger_pickup_bounce()
			nearest_interactable.trigger_interact(self)
			get_viewport().set_input_as_handled()

func _update_nearest_interactable() -> void:
	var best: Node = null
	var best_d: float = 99999.0
	for node: Node in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		if node.has_method("can_interact") and not node.can_interact():
			continue
		var raw_r: Variant = node.get("interact_radius_3d")
		var custom_r: float = float(raw_r) if raw_r != null else INTERACT_RADIUS_3D
		var raw_off: Variant = node.get("interact_offset_3d")
		var off3: Vector3 = (raw_off as Vector3) if raw_off is Vector3 else Vector3.ZERO
		var target_pos: Vector3 = (node as Node3D).global_position + off3
		var dx: float = global_position.x - target_pos.x
		var dz: float = (global_position.z - target_pos.z) * 0.78
		var d: float = sqrt(dx * dx + dz * dz)
		if d <= custom_r and d < best_d:
			best_d = d
			best = node

	if nearest_interactable != best:
		if nearest_interactable != null and is_instance_valid(nearest_interactable) and nearest_interactable.has_method("set_highlighted"):
			nearest_interactable.set_highlighted(false)
		nearest_interactable = best
		if nearest_interactable != null and nearest_interactable.has_method("set_highlighted"):
			nearest_interactable.set_highlighted(true)
