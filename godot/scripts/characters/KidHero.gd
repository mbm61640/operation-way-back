class_name KidHero
extends CharacterBody2D

# 2.5D Belt-Scroller Player Controller (Stick of Truth / Night in the Woods / KND TV Camera!)
# - Free panoramic Left/Right movement + shallow Up/Down 2.5D floor depth movement
# - Smooth Y-depth perspective scaling (0.88 at back wall -> 1.08 at foreground!)
# - Room ambient lighting tint support (`set_light_tint`) + `lucky_skate_wheel` 1.18x relic boost
# - Tactile footstep foley & dust puffs synced 1:1 with every PI half-cycle sneaker slap of `rig.walk_phase`!

const MOVE_SPEED_X: float = 305.0
const MOVE_SPEED_Y: float = 205.0
const ACCEL: float = 2300.0
const FRICTION: float = 2400.0
const INTERACT_RADIUS: float = 94.0

var rig: KidRig
var cam: Camera2D
var dust_particles: CPUParticles2D
var floor_surface: String = "wood"
var light_tint: Color = Color.WHITE
var _step_timer: float = 0.0
var _last_step_half_cycle: int = -999999
var _dust_burst_timer: float = 0.0
var nearest_interactable: Node = null

var stage_width: float = 1440.0
var stage_height: float = 766.0
var actor_scale: float = 1.0
var floor_min_x: float = 80.0
var floor_max_x: float = 1360.0
var floor_min_y: float = 525.0
var floor_max_y: float = 715.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	modulate = light_tint

	# Compact foot collider at y = 0 so floor props & NPCs glide smoothly around feet!
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 13.0
	col.shape = shape
	col.position = Vector2(0, -3)
	add_child(col)

	# Cartoon footstep dust puffs synced to sneaker strikes
	dust_particles = CPUParticles2D.new()
	dust_particles.position = Vector2(0, 2)
	dust_particles.emitting = false
	dust_particles.amount = 14
	dust_particles.lifetime = 0.30
	dust_particles.one_shot = false
	dust_particles.explosiveness = 0.45
	dust_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	dust_particles.emission_sphere_radius = 7.0
	dust_particles.direction = Vector2(0, -1)
	dust_particles.spread = 76.0
	dust_particles.gravity = Vector2(0, 28)
	dust_particles.initial_velocity_min = 22.0
	dust_particles.initial_velocity_max = 48.0
	dust_particles.scale_amount_min = 4.2
	dust_particles.scale_amount_max = 7.8
	dust_particles.color = Color(0.96, 0.91, 0.80, 0.74)
	add_child(dust_particles)

	# Side-3/4 Articulated Cel-Shaded KND Puppet Rig
	rig = KidRig.new()
	add_child(rig)

	# Native 720p Panoramic Side-Scroller Camera2D!
	cam = Camera2D.new()
	cam.zoom = Vector2(1.0, 1.0)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(stage_width)
	cam.limit_bottom = int(stage_height)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.5
	cam.drag_horizontal_enabled = true
	cam.drag_vertical_enabled = true
	cam.drag_left_margin = 0.07
	cam.drag_right_margin = 0.07
	cam.drag_top_margin = 0.10
	cam.drag_bottom_margin = 0.10
	add_child(cam)
	cam.make_current()
	_apply_depth_scale()

func set_light_tint(c: Color) -> void:
	light_tint = c
	modulate = c

func configure_stage(p_stage_width: float, p_min_x: float, p_max_x: float, p_min_y: float, p_max_y: float, p_stage_height: float = 766.0, p_actor_scale: float = 1.0) -> void:
	stage_width = maxf(1280.0, p_stage_width)
	stage_height = maxf(720.0, p_stage_height)
	actor_scale = p_actor_scale
	floor_min_x = p_min_x
	floor_max_x = p_max_x
	floor_min_y = p_min_y
	floor_max_y = p_max_y
	position.x = clampf(position.x, floor_min_x, floor_max_x)
	position.y = clampf(position.y, floor_min_y, floor_max_y)
	_apply_depth_scale()
	if cam != null:
		cam.zoom = Vector2(1.0, 1.0)
		cam.limit_left = 0
		cam.limit_top = 0
		cam.limit_right = int(stage_width)
		cam.limit_bottom = int(stage_height)
		cam.position_smoothing_enabled = true
		cam.position_smoothing_speed = 7.5
		cam.reset_smoothing()

func configure_camera(bounds: Rect2, zoom_level: float = 1.0) -> void:
	if cam == null:
		return
	cam.zoom = Vector2(zoom_level, zoom_level)
	cam.limit_left = int(bounds.position.x)
	cam.limit_top = int(bounds.position.y)
	cam.limit_right = int(bounds.end.x)
	cam.limit_bottom = int(bounds.end.y)
	cam.reset_smoothing()

func _apply_depth_scale() -> void:
	var depth_t: float = clampf((position.y - floor_min_y) / maxf(1.0, floor_max_y - floor_min_y), 0.0, 1.0)
	scale = Vector2.ONE * (actor_scale * lerpf(0.88, 1.08, depth_t))

func _physics_process(delta: float) -> void:
	if GameState.modal_open:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		move_and_slide()
		position.x = clampf(position.x, floor_min_x, floor_max_x)
		position.y = clampf(position.y, floor_min_y, floor_max_y)
		_apply_depth_scale()
		rig.set_motion(Vector2.ZERO, delta)
		_last_step_half_cycle = -999999
		_dust_burst_timer = 0.0
		dust_particles.emitting = false
		return

	var input_vec: Vector2 = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	var relic_mult: float = 1.18 if GameState.has_relic("lucky_skate_wheel") else 1.0
	if input_vec.length() > 0.05:
		var target_vel: Vector2 = Vector2(
			input_vec.x * MOVE_SPEED_X * relic_mult,
			input_vec.y * MOVE_SPEED_Y * relic_mult
		)
		velocity = velocity.move_toward(target_vel, ACCEL * relic_mult * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

	move_and_slide()
	position.x = clampf(position.x, floor_min_x, floor_max_x)
	position.y = clampf(position.y, floor_min_y, floor_max_y)
	_apply_depth_scale()

	rig.set_motion(velocity, delta)

	# Tactile footstep foley & dust puffs synced cleanly with every PI half-cycle sneaker slap!
	var moving: bool = velocity.length() > 24.0 and rig.is_moving
	if moving:
		# Flat slap occurs ~0.62 rad after each PI heel-strike boundary
		var step_half_cycle: int = floori((rig.walk_phase - 0.62) / PI)
		if _last_step_half_cycle == -999999:
			_last_step_half_cycle = step_half_cycle
		elif step_half_cycle > _last_step_half_cycle:
			_last_step_half_cycle = step_half_cycle
			AudioSynth.play_step(floor_surface)
			dust_particles.position = Vector2(rig.get_striking_foot_offset_x(step_half_cycle), 2.0)
			_dust_burst_timer = 0.11
	else:
		_last_step_half_cycle = -999999

	if _dust_burst_timer > 0.0:
		_dust_burst_timer = maxf(0.0, _dust_burst_timer - delta)
		dust_particles.emitting = true
	else:
		dust_particles.emitting = false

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
		if not is_instance_valid(node) or not (node is Node2D):
			continue
		if node.has_method("can_interact") and not node.can_interact():
			continue
		var raw_r: Variant = node.get("interact_radius")
		var custom_r: float = float(raw_r) if raw_r != null else INTERACT_RADIUS
		var raw_off: Variant = node.get("interact_offset")
		var off: Vector2 = (raw_off as Vector2) if raw_off is Vector2 else Vector2.ZERO
		var target_pos: Vector2 = (node as Node2D).global_position + off
		# Slight 2.5D depth forgiveness on Y so wall hotspots & counters highlight naturally!
		var diff: Vector2 = global_position - target_pos
		var d: float = Vector2(diff.x, diff.y * 0.85).length()
		if d <= custom_r and d < best_d:
			best_d = d
			best = node

	if nearest_interactable != best:
		if nearest_interactable != null and is_instance_valid(nearest_interactable) and nearest_interactable.has_method("set_highlighted"):
			nearest_interactable.set_highlighted(false)
		nearest_interactable = best
		if nearest_interactable != null and nearest_interactable.has_method("set_highlighted"):
			nearest_interactable.set_highlighted(true)
