class_name KidRig
extends Node2D

# Hand-Drawn Frame-by-Frame 1990s Cartoon Network / Kids Next Door Sprite Animator!
# Uses 7 spine-registered & sole-aligned Nano Banana frames matched 1:1 to char_kid.png:
# - Planted Standing Idle (2 frames: char_kid_idle_0 & char_kid_idle_1, both sneakers flat at y=0!)
# - Excited Loot/Rummage Crouch-Pop (char_kid_pickup)
# - 4-Frame Jaunty Walk Cycle (char_kid_walk_0 -> walk_1 -> walk_2 -> walk_3)
# - Dual foot-pinned contact shadows + ambient floor shadow (ZERO floating, ZERO vector polygon mismatch!)

const CANVAS_DRAW_H: float = 146.0 # Yields ~136.6px visible head-to-sole height on 460x560 registered canvas

var facing_right: bool = true
var walk_phase: float = 0.0
var is_moving: bool = false
var anim_time: float = 0.0
var pickup_pop: float = 0.0
var _idle_pose_timer: float = 0.0
var _use_alt_idle: bool = false
var _move_hold: float = 0.0

func set_motion(vel: Vector2, delta: float) -> void:
	anim_time += delta
	var speed: float = vel.length()
	if speed > 18.0:
		is_moving = true
		_move_hold = 0.06
		var spd_factor: float = clampf(speed / 285.0, 0.72, 1.28)
		walk_phase += delta * 10.4 * spd_factor
		if absf(vel.x) > 6.0:
			facing_right = vel.x >= 0.0
	else:
		if _move_hold > 0.0:
			_move_hold = maxf(0.0, _move_hold - delta)
		else:
			is_moving = false

	if pickup_pop > 0.0:
		pickup_pop = maxf(0.0, pickup_pop - delta * 2.6)

	_idle_pose_timer += delta
	if not _use_alt_idle and _idle_pose_timer >= 3.1:
		_use_alt_idle = true
		_idle_pose_timer = 0.0
	elif _use_alt_idle and _idle_pose_timer >= 1.7:
		_use_alt_idle = false
		_idle_pose_timer = 0.0

	queue_redraw()

func trigger_pickup_bounce() -> void:
	pickup_pop = 1.0

func get_striking_foot_offset_x(_half_cycle: int) -> float:
	var dir: float = 1.0 if facing_right else -1.0
	return 14.0 * dir

func _get_walk_frame_index() -> int:
	var cyc: float = fposmod(walk_phase, TAU) / TAU
	return clampi(int(floor(cyc * 4.0)), 0, 3)

func _draw() -> void:
	var flip_x: float = 1.0 if facing_right else -1.0
	var walk_idx: int = _get_walk_frame_index()

	# 1. Select active hand-drawn animation frame
	var frame_key: String = "char_kid_idle_0"
	if pickup_pop > 0.08:
		frame_key = "char_kid_pickup"
	elif is_moving:
		frame_key = "char_kid_walk_%d" % walk_idx
	else:
		frame_key = "char_kid_idle_1" if _use_alt_idle else "char_kid_idle_0"

	var tex: Texture2D = PropSpriteLoader.get_side_sprite(frame_key)
	if tex == null:
		tex = PropSpriteLoader.get_side_sprite("char_kid")
	if tex == null:
		return

	# 2. Grounding Shadows: Broad soft floor AO + Dual sneaker-pinned contact shadows!
	DrawUtil.draw_ellipse(self, Vector2(0.0, 2.5), 34.0, 9.5, Color(0.06, 0.04, 0.03, 0.22))
	if is_moving and pickup_pop <= 0.08:
		if walk_idx == 0 or walk_idx == 2:
			# Wide contact stride: heel-strike front sneaker + toe-push back sneaker
			DrawUtil.draw_ellipse(self, Vector2(-21.0 * flip_x, 1.5), 14.5, 4.8, Color(0.05, 0.03, 0.02, 0.36))
			DrawUtil.draw_ellipse(self, Vector2(23.0 * flip_x, 1.5), 15.5, 5.0, Color(0.05, 0.03, 0.02, 0.38))
		else:
			# Passing pose: planted flat sneaker bears full dark contact shadow, lifted knee foot has softer shadow
			DrawUtil.draw_ellipse(self, Vector2(-5.5 * flip_x, 1.5), 17.5, 5.6, Color(0.04, 0.03, 0.02, 0.44))
			DrawUtil.draw_ellipse(self, Vector2(13.5 * flip_x, 2.0), 10.5, 3.6, Color(0.05, 0.03, 0.02, 0.22))
	else:
		# Planted standing / rummage crouch: both sneakers firmly planted flat on y = 0!
		var spread: float = 20.0 if pickup_pop > 0.08 else 16.5
		DrawUtil.draw_ellipse(self, Vector2(-spread * 0.92 * flip_x, 1.5), 15.5, 5.2, Color(0.04, 0.03, 0.02, 0.42))
		DrawUtil.draw_ellipse(self, Vector2(spread * 1.02 * flip_x, 1.5), 16.5, 5.4, Color(0.04, 0.03, 0.02, 0.42))

	# 3. Foot-Anchored Transform at (0, 0) — NEVER lifts planted shoe soles off y = 0!
	var sx: float = 1.0
	var sy: float = 1.0
	var lean: float = 0.0
	if pickup_pop > 0.08:
		var pop_s: float = sin(pickup_pop * PI)
		sx = 1.0 + pop_s * 0.05
		sy = 1.0 - pop_s * 0.04
	elif is_moving:
		# Subtle cartoon weight settle on passing frames while keeping planted sole at y = 0
		var step_pulse: float = sin(walk_phase * 2.0)
		sx = 1.0 - step_pulse * 0.016
		sy = 1.0 + step_pulse * 0.018
		lean = 0.022
	else:
		# Gentle foot-pinned breathing (shoes stay 100% stationary on floor!)
		var breath: float = sin(anim_time * 3.0)
		sx = 1.0 - breath * 0.010
		sy = 1.0 + breath * 0.014

	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	var sc: float = CANVAS_DRAW_H / maxf(1.0, th)
	var dw: float = tw * sc
	var dh: float = CANVAS_DRAW_H

	draw_set_transform(Vector2(0.0, 1.5), lean * flip_x, Vector2(flip_x * sx, sy))
	draw_texture_rect(tex, Rect2(-dw * 0.5, -dh, dw, dh), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
