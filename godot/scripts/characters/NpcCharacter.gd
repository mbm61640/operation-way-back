class_name NpcCharacter
extends StaticBody2D

# Grounded Side-3/4 Cartoon Network 2D Characters for Dad, Mom, Rick, and Flo!
# - Pixel-scans res://assets/side_sprites/char_<id>.png once per NPC (`_get_sprite_foot_metrics`)
#   to auto-trim bottom transparent padding (`bottom_opaque_y` sits precisely on `y = 0.0`!) and
#   locate left/right shoe contact centers for dual sole-pinned shadows!
# - Ground-pinned foot-anchored Transform2D breathing/talking for Mom & Rick (ZERO shoe levitation!).
# - Stepping Dad state machine: alternates 2.2s planted watch-checking/toe-tap pauses with 1.8s
#   brisk driveway pacing strides (step hop, stride rock, shadow shift & concrete dust puffs!).
# - Skating Flo: smooth ±22px roller-skate push-and-coast glide with graceful banking carve tilt
#   and hot-pink wheel-sparkle trails!
# - Room ambient lighting tint (`set_light_tint`) tints character sprite/rig while keeping
#   `_ui_overlay` comic nametags & speech bubbles bright and crisp!

signal talked_to(npc_id: String, npc_name: String, lines: Array)

static var _foot_metrics_cache: Dictionary = {}

var npc_id: String = "dad"
var display_name: String = "DAD"
var role_tag: String = ""
var interact_radius: float = 104.0
var interact_offset: Vector2 = Vector2.ZERO
var dialogue_lines: Array = []
var vendor_id: String = ""

var floor_min_y: float = 525.0
var floor_max_y: float = 720.0
var actor_scale: float = 1.0
var facing_right: bool = false
var light_tint: Color = Color.WHITE

var anim_time: float = 0.0
var highlighted: bool = false
var speech_text: String = ""
var speech_timer: float = 0.0
var chatter_cooldown: float = 1.5
var speech_urgent: int = 1
var is_calling_dad: bool = false
var _base_x: float = 0.0
var _ui_overlay: Node2D

# Dad driveway pause-and-pace gait state
var _dad_is_pacing: bool = false
var _dad_state_timer: float = 1.6
var _dad_pace_dir: float = 1.0
var _dad_step_phase: float = 0.0
var _dad_last_half_step: int = -1
var _dad_dust_puffs: Array[Dictionary] = []

static func _get_sprite_foot_metrics(key: String, tex: Texture2D) -> Dictionary:
	if _foot_metrics_cache.has(key):
		var cached: Dictionary = _foot_metrics_cache[key]
		return cached

	var fallback: Dictionary = {
		"bottom_opaque_y": 1,
		"top_opaque_y": 0,
		"left_foot_x_norm": -0.16,
		"right_foot_x_norm": 0.16,
		"left_lift_norm": 0.0,
		"right_lift_norm": 0.0
	}
	if tex == null:
		return fallback

	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return fallback

	var w: int = img.get_width()
	var h: int = img.get_height()
	if w <= 1 or h <= 1:
		return fallback

	# 1. Scan upward from bottom for exact lowest row with alpha > 0.15
	var bottom_opaque_y: int = h - 1
	var found_bottom: bool = false
	for y_rev: int in range(h - 1, -1, -1):
		for x: int in range(w):
			if img.get_pixel(x, y_rev).a > 0.15:
				bottom_opaque_y = y_rev
				found_bottom = true
				break
		if found_bottom:
			break

	# 2. Scan downward from top for exact highest opaque row (keeps nametags snug!)
	var top_opaque_y: int = 0
	var found_top: bool = false
	for y_fwd: int in range(bottom_opaque_y + 1):
		for x: int in range(w):
			if img.get_pixel(x, y_fwd).a > 0.15:
				top_opaque_y = y_fwd
				found_top = true
				break
		if found_top:
			break

	# 3. Scan bottom 12% foot band to locate left & right shoe/skate contact clusters!
	var band_h: int = maxi(6, int(float(h) * 0.12))
	var band_top: int = maxi(0, bottom_opaque_y - band_h)
	var col_weights: PackedFloat32Array = PackedFloat32Array()
	col_weights.resize(w)
	var col_max_y: PackedInt32Array = PackedInt32Array()
	col_max_y.resize(w)
	for x: int in range(w):
		col_weights[x] = 0.0
		col_max_y[x] = band_top

	var denom_band: float = float(maxi(1, bottom_opaque_y - band_top))
	for y: int in range(band_top, bottom_opaque_y + 1):
		var row_bias: float = 1.0 + 2.0 * (float(y - band_top) / denom_band)
		for x: int in range(w):
			var a: float = img.get_pixel(x, y).a
			if a > 0.15:
				col_weights[x] += a * row_bias
				if y > col_max_y[x]:
					col_max_y[x] = y

	# Extract contiguous horizontal foot islands
	var islands: Array[Dictionary] = []
	var in_run: bool = false
	var run_start: int = 0
	for x: int in range(w):
		if col_weights[x] > 0.01:
			if not in_run:
				in_run = true
				run_start = x
		else:
			if in_run:
				islands.append(_summarize_foot_island(run_start, x - 1, col_weights, col_max_y))
				in_run = false
	if in_run:
		islands.append(_summarize_foot_island(run_start, w - 1, col_weights, col_max_y))

	var left_cx: float = float(w) * 0.34
	var right_cx: float = float(w) * 0.66
	var left_bot_y: int = bottom_opaque_y
	var right_bot_y: int = bottom_opaque_y

	if islands.size() >= 2:
		# Pick the two heaviest foot islands, then order left-to-right
		islands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["mass"]) > float(b["mass"])
		)
		var isl_a: Dictionary = islands[0]
		var isl_b: Dictionary = islands[1]
		if float(isl_a["cx"]) <= float(isl_b["cx"]):
			left_cx = float(isl_a["cx"])
			left_bot_y = int(isl_a["max_y"])
			right_cx = float(isl_b["cx"])
			right_bot_y = int(isl_b["max_y"])
		else:
			left_cx = float(isl_b["cx"])
			left_bot_y = int(isl_b["max_y"])
			right_cx = float(isl_a["cx"])
			right_bot_y = int(isl_a["max_y"])
	elif islands.size() == 1:
		var only: Dictionary = islands[0]
		var s_x: int = int(only["start_x"])
		var e_x: int = int(only["end_x"])
		var mid_x: int = (s_x + e_x) / 2
		var left_half: Dictionary = _summarize_foot_island(s_x, maxi(s_x, mid_x), col_weights, col_max_y)
		var right_half: Dictionary = _summarize_foot_island(mini(e_x, mid_x + 1), e_x, col_weights, col_max_y)
		left_cx = float(left_half["cx"])
		left_bot_y = int(left_half["max_y"])
		right_cx = float(right_half["cx"])
		right_bot_y = int(right_half["max_y"])

	var result: Dictionary = {
		"bottom_opaque_y": bottom_opaque_y,
		"top_opaque_y": top_opaque_y,
		"left_foot_x_norm": (left_cx / float(w)) - 0.5,
		"right_foot_x_norm": (right_cx / float(w)) - 0.5,
		"left_lift_norm": clampf(float(bottom_opaque_y - left_bot_y) / float(h), 0.0, 0.25),
		"right_lift_norm": clampf(float(bottom_opaque_y - right_bot_y) / float(h), 0.0, 0.25)
	}
	_foot_metrics_cache[key] = result
	return result

static func _summarize_foot_island(x0: int, x1: int, weights: PackedFloat32Array, max_ys: PackedInt32Array) -> Dictionary:
	var sum_w: float = 0.0
	var sum_wx: float = 0.0
	var best_y: int = 0
	for x: int in range(x0, x1 + 1):
		var w_val: float = weights[x]
		sum_w += w_val
		sum_wx += w_val * (float(x) + 0.5)
		if max_ys[x] > best_y:
			best_y = max_ys[x]
	var cx: float = (sum_wx / sum_w) if sum_w > 0.0001 else (float(x0 + x1) * 0.5)
	return {
		"start_x": x0,
		"end_x": x1,
		"mass": sum_w,
		"cx": cx,
		"max_y": best_y
	}

func setup(p_id: String, p_name: String, p_pos: Vector2, p_lines: Array, p_vendor: String = "", p_calling_dad: bool = false) -> void:
	npc_id = p_id
	display_name = p_name
	position = p_pos
	_base_x = p_pos.x
	dialogue_lines = p_lines
	vendor_id = p_vendor
	is_calling_dad = p_calling_dad
	facing_right = (p_id == "rick")
	add_to_group("interactables")

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	self_modulate = light_tint
	var col: CollisionShape2D = CollisionShape2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 14.0
	col.shape = shape
	col.position = Vector2(0, -4)
	add_child(col)

	# Child UI overlay stays bright & untinted because light_tint uses self_modulate!
	_ui_overlay = Node2D.new()
	_ui_overlay.z_index = 26
	_ui_overlay.draw.connect(_draw_ui_overlay)
	add_child(_ui_overlay)
	_apply_depth_scale()

	if is_calling_dad:
		show_speech("Grab your gear, kiddo! Engine's warming up!", 4.2, 1)
		GameState.patience_stage_changed.connect(_on_patience_stage)

func set_light_tint(c: Color) -> void:
	light_tint = c
	self_modulate = c
	queue_redraw()

func configure_depth_band(p_min_y: float, p_max_y: float, p_actor_scale: float = 1.0) -> void:
	floor_min_y = p_min_y
	floor_max_y = p_max_y
	actor_scale = p_actor_scale
	_apply_depth_scale()

func _apply_depth_scale() -> void:
	var depth_t: float = clampf((position.y - floor_min_y) / maxf(1.0, floor_max_y - floor_min_y), 0.0, 1.0)
	scale = Vector2.ONE * (actor_scale * lerpf(0.88, 1.08, depth_t))

func _on_patience_stage(stage: int) -> void:
	if not is_calling_dad:
		return
	if stage == 2:
		show_speech("Come on son!! We're burning daylight!", 4.4, 2)
		AudioSynth.play_voice("dad")
	elif stage == 3:
		show_speech("GET IN THE WAY-BACK RIGHT NOW!!", 5.0, 3)
		AudioSynth.play_voice("dad")

func show_speech(txt: String, dur: float = 3.5, urgent: int = 1) -> void:
	speech_text = txt
	speech_timer = dur
	speech_urgent = urgent

func can_interact() -> bool:
	return true

func set_highlighted(h: bool) -> void:
	highlighted = h
	queue_redraw()

func trigger_interact(_player: Node) -> void:
	AudioSynth.play_voice(npc_id)
	talked_to.emit(npc_id, display_name, dialogue_lines)

func _get_flo_sway_x() -> float:
	if npc_id != "flo":
		return 0.0
	return sin(anim_time * 1.65) * 22.0

func _process(delta: float) -> void:
	anim_time += delta
	if speech_timer > 0.0:
		speech_timer -= delta
		if speech_timer <= 0.0:
			speech_text = ""

	# Decay Dad's stepping dust puffs
	for i: int in range(_dad_dust_puffs.size() - 1, -1, -1):
		var puff: Dictionary = _dad_dust_puffs[i]
		var age: float = float(puff["age"]) + delta
		if age >= 0.34:
			_dad_dust_puffs.remove_at(i)
		else:
			puff["age"] = age
			puff["x"] = float(puff["x"]) + float(puff["vx"]) * delta
			puff["y"] = float(puff["y"]) + float(puff["vy"]) * delta

	# Dad Driveway State Machine: 2.2s Planted Watch-Check / Toe-Tap Pause <-> 1.8s Brisk Stepping Walk!
	if is_calling_dad and not GameState.modal_open:
		var st: int = GameState.patience_stage
		_dad_state_timer -= delta
		if _dad_state_timer <= 0.0:
			if _dad_is_pacing:
				_dad_is_pacing = false
				_dad_state_timer = 2.2
				_dad_step_phase = 0.0
				_dad_last_half_step = -1
			else:
				_dad_is_pacing = true
				_dad_state_timer = 1.8
				_dad_pace_dir = 1.0 if position.x <= _base_x else -1.0
				_dad_step_phase = 0.0
				_dad_last_half_step = 0
				facing_right = (_dad_pace_dir > 0.0)

		if _dad_is_pacing:
			var walk_spd: float = 42.0 if st == 3 else (34.0 if st == 2 else 26.0)
			var cadence: float = 13.0 if st == 3 else (11.2 if st == 2 else 9.4)
			position.x += _dad_pace_dir * walk_spd * delta
			if position.x > _base_x + 25.0:
				position.x = _base_x + 25.0
				_dad_pace_dir = -1.0
			elif position.x < _base_x - 25.0:
				position.x = _base_x - 25.0
				_dad_pace_dir = 1.0
			facing_right = (_dad_pace_dir > 0.0)
			_dad_step_phase += delta * cadence

			var half_step: int = floori(_dad_step_phase / PI)
			if half_step > _dad_last_half_step:
				_dad_last_half_step = half_step
				var side_x: float = (-9.0 if (half_step & 1) == 0 else 9.0)
				_dad_dust_puffs.append({
					"x": side_x - _dad_pace_dir * 4.0,
					"y": 0.5,
					"vx": -_dad_pace_dir * (walk_spd + randf_range(8.0, 18.0)),
					"vy": -randf_range(8.0, 16.0),
					"age": 0.0
				})

		chatter_cooldown -= delta
		if chatter_cooldown <= 0.0 and speech_timer <= 0.0:
			var pool: Array[String] = []
			if st == 1:
				pool = [
					"Check your room & garage for scrap!",
					"Got your duct tape, sport?",
					"Mom packed snacks in the kitchen!"
				]
			elif st == 2:
				pool = [
					"Come on son!! Let's hit the road!",
					"We're burning daylight here!",
					"Station wagon's idling, kiddo!"
				]
			else:
				pool = [
					"DON'T MAKE ME LEAVE WITHOUT YOU!",
					"FIVE SECONDS, MISTER!!",
					"HOP IN THE WAY-BACK, NOW!!"
				]
			show_speech(pool[randi() % pool.size()], 3.4, st)
			chatter_cooldown = 7.0 if st == 1 else (5.5 if st == 2 else 4.2)
	elif is_calling_dad and GameState.modal_open:
		_dad_is_pacing = false
		_dad_step_phase = 0.0

	# Naturally face KidHero when nearby (except while Dad is actively stepping in a pace window!)
	var actively_stepping_dad: bool = is_calling_dad and _dad_is_pacing and not GameState.modal_open
	if not actively_stepping_dad:
		var parent_node: Node = get_parent()
		if parent_node != null:
			var hero_node: Node2D = parent_node.get_node_or_null("KidHero") as Node2D
			if hero_node != null and absf(hero_node.position.x - position.x) < 260.0:
				if absf(hero_node.position.x - position.x) > 10.0:
					facing_right = hero_node.position.x > position.x

	_apply_depth_scale()
	queue_redraw()
	if _ui_overlay != null:
		_ui_overlay.queue_redraw()

func _draw() -> void:
	var st_12fps: float = floorf(anim_time * 12.0) / 12.0
	var meltdown: bool = is_calling_dad and GameState.patience_stage == 3
	var angry: bool = is_calling_dad and GameState.patience_stage >= 2
	var dad_stepping: bool = is_calling_dad and _dad_is_pacing and not GameState.modal_open
	var sway_x: float = _get_flo_sway_x()
	var flip_x: float = 1.0 if facing_right else -1.0

	# Interaction / Vendor floor rings
	if highlighted:
		DrawUtil.draw_ellipse(self, Vector2(sway_x, 2.5), 33.0, 11.5, Color(1.0, 0.82, 0.25, 0.44), Color("#ffd23f"), 2.8)
	elif vendor_id != "":
		DrawUtil.draw_ellipse(self, Vector2(sway_x, 2.5), 28.0, 9.5, Color(0.18, 0.77, 0.71, 0.30), Color("#2ec4b6"), 2.0)

	var sprite_key: String = "char_" + npc_id
	var custom_tex: Texture2D = PropSpriteLoader.get_side_sprite(sprite_key)
	var target_h: float = 160.0 if (npc_id == "mom" or npc_id == "flo") else 166.0

	# Determine exact left/right foot contact shadow coordinates & lift!
	var left_foot_x: float = sway_x - 10.0 * flip_x
	var right_foot_x: float = sway_x + 10.5 * flip_x
	var left_lift: float = 0.0
	var right_lift: float = 0.0

	var th: float = 1.0
	var tw: float = 1.0
	var sc: float = 1.0
	var dw: float = 1.0
	var bottom_px: float = 1.0
	var tex_flip_x: float = flip_x

	if custom_tex != null:
		th = float(custom_tex.get_height())
		tw = float(custom_tex.get_width())
		sc = target_h / maxf(1.0, th)
		dw = tw * sc
		var native_dir: float = 1.0 if npc_id == "rick" else -1.0
		tex_flip_x = flip_x * native_dir
		var metrics: Dictionary = _get_sprite_foot_metrics(sprite_key, custom_tex)
		var bottom_opaque_y: int = int(metrics.get("bottom_opaque_y", int(th) - 1))
		bottom_px = float(bottom_opaque_y + 1)
		var l_norm: float = float(metrics.get("left_foot_x_norm", -0.16))
		var r_norm: float = float(metrics.get("right_foot_x_norm", 0.16))
		left_foot_x = sway_x + l_norm * dw * tex_flip_x
		right_foot_x = sway_x + r_norm * dw * tex_flip_x
		left_lift = float(metrics.get("left_lift_norm", 0.0)) * 3.5
		right_lift = float(metrics.get("right_lift_norm", 0.0)) * 3.5

	# Dad walk stride shadow shift & step hop
	var dad_hop_y: float = 0.0
	var dad_stride_rock: float = 0.0
	if dad_stepping:
		var s_sin: float = sin(_dad_step_phase)
		dad_hop_y = absf(s_sin) * 5.5
		dad_stride_rock = s_sin * 0.06
		left_foot_x += s_sin * 4.5
		right_foot_x -= s_sin * 4.5
		left_lift = clampf(maxf(0.0, s_sin) * 0.65, 0.0, 0.85)
		right_lift = clampf(maxf(0.0, -s_sin) * 0.65, 0.0, 0.85)

	# 1. MULTI-LAYER GROUNDING SHADOWS: Broad soft ambient floor shadow + Dual crisp sole contact shadows at y = 1.5!
	DrawUtil.draw_ellipse(self, Vector2(sway_x, 2.6), 31.0, 9.2, Color(0.06, 0.04, 0.03, 0.24))
	DrawUtil.draw_ellipse(self, Vector2(sway_x, 2.2), 20.5, 6.0, Color(0.05, 0.03, 0.03, 0.17))

	var l_sh_scale: float = clampf(1.0 - left_lift * 0.42, 0.52, 1.0)
	var r_sh_scale: float = clampf(1.0 - right_lift * 0.42, 0.52, 1.0)
	DrawUtil.draw_ellipse(
		self,
		Vector2(left_foot_x, 1.5),
		12.6 * l_sh_scale,
		4.1 * l_sh_scale,
		Color(0.04, 0.03, 0.02, 0.46 * l_sh_scale)
	)
	DrawUtil.draw_ellipse(
		self,
		Vector2(right_foot_x, 1.5),
		12.6 * r_sh_scale,
		4.1 * r_sh_scale,
		Color(0.04, 0.03, 0.02, 0.46 * r_sh_scale)
	)

	# Flo's Roller-Skate Hot-Pink Wheel-Sparkle Trails!
	if npc_id == "flo":
		_draw_flo_skate_sparkles(sway_x, left_foot_x, right_foot_x)

	# Dad's stepping driveway dust puffs!
	if not _dad_dust_puffs.is_empty():
		_draw_dad_dust_puffs()

	# 2. FOOT-ANCHORED CHARACTER TRANSFORM (Soles pinned at y = 0.0 whenever standing!)
	var talk_pulse: float = sin(anim_time * 15.0) * 0.016 if speech_timer > 0.0 else 0.0
	var breath: float = sin(anim_time * 2.8 + _base_x * 0.03)
	var scale_mag_x: float = 1.0 - breath * 0.014 - talk_pulse * 0.5
	var scale_mag_y: float = 1.0 + breath * 0.022 + talk_pulse
	var skew_x: float = sin(anim_time * 1.9 + _base_x * 0.02) * 0.018
	var rot_ang: float = 0.0
	var lift_y: float = 0.0

	if npc_id == "dad":
		if dad_stepping:
			lift_y = -dad_hop_y
			rot_ang = dad_stride_rock
			var land_sq: float = 1.0 - absf(sin(_dad_step_phase))
			scale_mag_x = 1.0 + land_sq * 0.022
			scale_mag_y = 1.0 - land_sq * 0.020
			skew_x = 0.0
		elif meltdown:
			# Feet 100% glued to y = 0.0 while Dad shudders with Stage-3 meltdown fury!
			lift_y = 0.0
			var shudder: float = absf(sin(anim_time * 16.0))
			scale_mag_x = 1.0 + shudder * 0.026
			scale_mag_y = 1.0 - shudder * 0.032 + talk_pulse
			skew_x = sin(anim_time * 32.0) * 0.032
		elif angry or is_calling_dad:
			# Planted impatient watch-check / knee-bounce pause (feet 100% glued to y = 0.0!)
			lift_y = 0.0
			var knee_tap: float = maxf(0.0, sin(anim_time * 8.5))
			scale_mag_x = 1.0 + knee_tap * 0.016
			scale_mag_y = 1.0 - knee_tap * 0.024 + talk_pulse
			skew_x = sin(anim_time * 2.6) * 0.016
	elif npc_id == "flo":
		# Graceful roller-skate carve banking tilt into each ±22px push-and-coast arc (skates pinned on y = 0.0!)
		var skate_phase: float = anim_time * 1.65
		var bank_tilt: float = cos(skate_phase) * 0.055
		var carve_dip: float = (1.0 - absf(cos(skate_phase))) * 0.020
		lift_y = 0.0
		rot_ang = 0.0
		skew_x = -bank_tilt
		scale_mag_x = 1.0 + carve_dip * 0.5 - breath * 0.010
		scale_mag_y = 1.0 - carve_dip + breath * 0.016 + talk_pulse

	if custom_tex != null:
		var sx: float = tex_flip_x * scale_mag_x
		var sy: float = scale_mag_y
		var c: float = cos(rot_ang)
		var s: float = sin(rot_ang)
		var x_axis: Vector2 = Vector2(c * sx, s * sx)
		var y_axis: Vector2 = Vector2(-s * sy + skew_x, c * sy)
		draw_set_transform_matrix(Transform2D(x_axis, y_axis, Vector2(sway_x, lift_y)))
		# Anchor bottom_px (exact lowest opaque shoe pixel) precisely at local y = 0.0!
		draw_texture_rect(custom_tex, Rect2(-dw * 0.5, -bottom_px * sc, dw, target_h), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Stage-3 Dad Meltdown cartoon steam puffs rising beside his ears!
		if meltdown:
			var puff_bob: float = fmod(anim_time * 18.0, 8.0)
			DrawUtil.draw_ellipse(self, Vector2(sway_x - 28.0, -136.0 - puff_bob), 7.2, 5.2, Color(1.0, 1.0, 1.0, 0.86), DrawUtil.INK, 1.9)
			DrawUtil.draw_ellipse(self, Vector2(sway_x + 28.0, -138.0 - puff_bob), 6.8, 5.0, Color(1.0, 1.0, 1.0, 0.86), DrawUtil.INK, 1.9)
	else:
		var sx_f: float = flip_x * scale_mag_x
		var sy_f: float = scale_mag_y
		var cf: float = cos(rot_ang)
		var sf: float = sin(rot_ang)
		var x_ax: Vector2 = Vector2(cf * sx_f, sf * sx_f)
		var y_ax: Vector2 = Vector2(-sf * sy_f + skew_x, cf * sy_f)
		draw_set_transform_matrix(Transform2D(x_ax, y_ax, Vector2(sway_x, lift_y)))
		match npc_id:
			"dad":
				_draw_dad(st_12fps, angry, meltdown)
			"mom":
				_draw_mom(st_12fps)
			"rick":
				_draw_rick(st_12fps)
			"flo":
				_draw_flo(st_12fps)
			_:
				_draw_dad(st_12fps, false, false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_flo_skate_sparkles(sway_x: float, left_fx: float, right_fx: float) -> void:
	var skate_vel: float = cos(anim_time * 1.65)
	var trail_dir: float = -1.0 if skate_vel >= 0.0 else 1.0
	var speed_mag: float = absf(skate_vel)
	if speed_mag < 0.12:
		return

	# Trailing hot-pink & gold roller-wheel streak lines + 4-point sparkles!
	var bases: Array[float] = [left_fx, right_fx]
	for b_idx: int in range(bases.size()):
		var bx: float = bases[b_idx]
		var streak_len: float = (10.0 + speed_mag * 12.0) * trail_dir
		draw_line(
			Vector2(bx + trail_dir * 3.0, -2.5 - float(b_idx) * 2.0),
			Vector2(bx + streak_len, -2.5 - float(b_idx) * 2.0),
			Color(1.0, 0.28, 0.50, 0.52 * speed_mag),
			2.2
		)

	for i: int in range(3):
		var cyc: float = fmod(anim_time * 3.2 + float(i) * 0.33, 1.0)
		var px: float = sway_x + trail_dir * (10.0 + cyc * 24.0) + float(i - 1) * 4.5
		var py: float = -3.0 - cyc * 9.5 - float(i % 2) * 3.0
		var r: float = (1.0 - cyc) * 4.2 * clampf(speed_mag + 0.25, 0.4, 1.0)
		if r > 0.6:
			var col: Color = Color("#ff477e") if (i % 2 == 0) else Color("#ffd23f")
			col.a = (1.0 - cyc * 0.85) * 0.88
			draw_colored_polygon(PackedVector2Array([
				Vector2(px, py - r),
				Vector2(px + r * 0.42, py - r * 0.42),
				Vector2(px + r, py),
				Vector2(px + r * 0.42, py + r * 0.42),
				Vector2(px, py + r),
				Vector2(px - r * 0.42, py + r * 0.42),
				Vector2(px - r, py),
				Vector2(px - r * 0.42, py - r * 0.42)
			]), col)

func _draw_dad_dust_puffs() -> void:
	for puff: Dictionary in _dad_dust_puffs:
		var age: float = float(puff["age"])
		var t: float = clampf(age / 0.34, 0.0, 1.0)
		var px: float = float(puff["x"])
		var py: float = float(puff["y"])
		var rad: float = lerpf(3.2, 7.4, t)
		var alpha: float = (1.0 - t) * 0.58
		DrawUtil.draw_ellipse(self, Vector2(px, py), rad, rad * 0.72, Color(0.94, 0.89, 0.78, alpha))

func _draw_ui_overlay() -> void:
	if _ui_overlay == null:
		return
	var sway_x: float = _get_flo_sway_x()
	var sprite_key: String = "char_" + npc_id
	var custom_tex: Texture2D = PropSpriteLoader.get_side_sprite(sprite_key)
	var target_h: float = 160.0 if (npc_id == "mom" or npc_id == "flo") else 166.0
	var tag_y: float = -128.0
	if custom_tex != null:
		var th: float = maxf(1.0, float(custom_tex.get_height()))
		var sc: float = target_h / th
		var metrics: Dictionary = _get_sprite_foot_metrics(sprite_key, custom_tex)
		var bottom_y: int = int(metrics.get("bottom_opaque_y", int(th) - 1))
		var top_y: int = int(metrics.get("top_opaque_y", 0))
		var visible_h: float = float(maxi(40, bottom_y + 1 - top_y)) * sc
		tag_y = -(visible_h + 14.0)

	var tag_bg: Color = Color("#ffd23f") if highlighted else (Color("#2ec4b6") if vendor_id != "" else Color("#fffdf5"))
	var tag_txt: String = ("* %s *" % display_name) if vendor_id != "" else display_name
	DrawUtil.draw_comic_label(_ui_overlay, Vector2(sway_x, tag_y), tag_txt, tag_bg, DrawUtil.INK, 11)

	if highlighted and not GameState.modal_open:
		var prompt: String = "[E] SHOP %s" % display_name if vendor_id != "" else "[E] TALK TO %s" % display_name
		DrawUtil.draw_comic_label(_ui_overlay, Vector2(sway_x, tag_y - 24.0), prompt, Color("#ffd23f"), DrawUtil.INK, 11)

	if speech_text != "":
		var by: float = tag_y - (52.0 if highlighted else 30.0)
		var bg: Color = Color("#ff595e") if speech_urgent == 3 else (Color("#fff0a6") if speech_urgent == 2 else Color("#fffdf5"))
		var tc: Color = Color.WHITE if speech_urgent == 3 else DrawUtil.INK
		DrawUtil.draw_comic_bubble(_ui_overlay, Vector2(sway_x, by), speech_text, bg, tc, 11, 0.0)

# ~120px Tall Cartoon Network Suburban Dad (Side-3/4 Fallback Rig — soles anchored cleanly on y = 0.0!)
func _draw_dad(st: float, angry: bool, meltdown: bool) -> void:
	var tap: float = maxf(0.0, sin(st * 15.0)) * 4.5 if ((angry or is_calling_dad) and not _dad_is_pacing) else 0.0

	# Back leg + chunky white Dad sneaker (planted flat on y = 0.0!)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-9.0, -35.0), Vector2(-1.5, -35.0), Vector2(-2.0, -8.0), Vector2(-9.5, -8.0)
	]), Color("#dea57b"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-10.0, -13.0), Vector2(-1.5, -13.0), Vector2(-1.5, -6.0), Vector2(-10.0, -6.0)
	]), Color("#e5dfd0"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-12.5, -7.5), Vector2(-1.0, -7.5), Vector2(6.5, -3.0), Vector2(6.0, 0.0), Vector2(-13.0, 0.0)
	]), Color("#e8e2d4"), DrawUtil.INK, 2.5)

	# Front leg + impatient toe-tapping white Dad sneaker (heel stays pinned at y = 0.0!)
	var fy: float = -tap
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.5, -35.0), Vector2(10.5, -35.0), Vector2(11.0, -8.0 + fy * 0.3), Vector2(3.0, -8.0)
	]), Color("#f2bc93"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.5, -13.5), Vector2(11.5, -13.5 + fy * 0.3),
		Vector2(11.5, -6.5 + fy * 0.4), Vector2(2.5, -6.5)
	]), Color("#fffdf5"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(0.5, -7.5), Vector2(12.0, -8.0 + fy * 0.5),
		Vector2(22.0, -3.5 + fy), Vector2(21.5, 0.0 + fy), Vector2(0.0, 0.0)
	]), Color("#fffdf5"), DrawUtil.INK, 2.6)
	draw_line(Vector2(4.0, -3.5), Vector2(15.0, -3.5 + fy * 0.8), Color("#2f6ea8"), 2.4)

	# Khaki Cargo Shorts + side cargo pocket + leather belt
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-16.5, -53.0), Vector2(16.5, -53.0),
		Vector2(18.0, -32.0), Vector2(2.0, -32.0),
		Vector2(0.0, -39.0), Vector2(-2.5, -32.0), Vector2(-17.5, -32.0)
	]), Color("#c7ae76"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.5, -47.0), Vector2(-3.0, -47.0), Vector2(-3.0, -36.0), Vector2(-13.5, -36.0)
	]), Color("#b39962"), DrawUtil.INK, 2.1)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.0, -55.0), Vector2(17.0, -55.0), Vector2(17.0, -50.5), Vector2(-17.0, -50.5)
	]), Color("#54351c"), DrawUtil.INK, 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.0, -55.5), Vector2(8.0, -55.5), Vector2(8.0, -50.0), Vector2(2.0, -50.0)
	]), Color("#ffd23f"), DrawUtil.INK, 1.8)

	# Back arm on hip
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(13.0, -82.0), Vector2(24.5, -69.0), Vector2(16.5, -54.0),
		Vector2(11.5, -56.5), Vector2(17.5, -68.5), Vector2(10.5, -76.0)
	]), Color("#e0a980"), DrawUtil.INK, 2.5)

	# Broad 90s Striped Polo Torso
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-19.0, -86.5), Vector2(18.5, -85.5),
		Vector2(16.5, -54.0), Vector2(-16.5, -54.0)
	]), Color("#2b6aa3"), DrawUtil.INK, 3.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-18.0, -75.0), Vector2(17.8, -74.2), Vector2(17.4, -68.2), Vector2(-17.6, -69.0)
	]), Color("#ffd23f"), DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.2, -63.0), Vector2(16.8, -62.4), Vector2(16.5, -57.4), Vector2(-16.8, -58.0)
	]), Color("#ffd23f"), DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-9.5, -87.5), Vector2(10.0, -87.0), Vector2(4.0, -80.0), Vector2(1.0, -84.0), Vector2(-5.0, -80.5)
	]), Color("#1d4d7a"), DrawUtil.INK, 2.3)

	# Front arm bent checking wristwatch / hands-on-hip!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-16.5, -84.0), Vector2(-28.5, -68.5), Vector2(-17.5, -54.0),
		Vector2(-12.0, -57.0), Vector2(-20.5, -68.0), Vector2(-13.0, -76.0)
	]), Color("#f2bc93"), DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-19.5, -86.0), Vector2(-11.0, -84.0), Vector2(-15.5, -73.0), Vector2(-24.5, -75.5)
	]), Color("#2b6aa3"), DrawUtil.INK, 2.6)
	draw_line(Vector2(-20.5, -59.5), Vector2(-14.5, -56.5), Color("#ffd23f"), 3.2)

	# BIG BLOCKY LANTERN-JAW CARTOON NETWORK DAD HEAD
	var face_col: Color = Color("#ff8370") if meltdown else (Color("#f7ae92") if angry else Color("#f2be96"))
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.5, -114.0), Vector2(12.5, -114.5),
		Vector2(16.5, -101.0), Vector2(18.5, -90.0),
		Vector2(14.5, -83.5), Vector2(-6.5, -84.5),
		Vector2(-14.5, -93.0)
	]), face_col, DrawUtil.INK, 3.0)
	draw_line(Vector2(10.5, -87.5), Vector2(10.5, -84.5), DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(8.5, -103.5), Vector2(18.5, -99.0), Vector2(9.5, -96.0)
	]), face_col.darkened(0.08), DrawUtil.INK, 2.3)

	# Sculpted 90s swept-back Dad Hair
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-15.5, -102.0), Vector2(-15.0, -116.5),
		Vector2(-2.0, -121.0), Vector2(15.5, -119.5),
		Vector2(12.5, -112.5), Vector2(2.0, -112.0),
		Vector2(-9.5, -108.0), Vector2(-11.0, -98.0)
	]), Color("#543218"), DrawUtil.INK, 2.8)

	# Expressive Dad Eyes + Bushy Eyebrows
	DrawUtil.draw_ellipse(self, Vector2(2.0, -104.0), 3.6, 4.2, Color.WHITE, DrawUtil.INK, 2.0)
	DrawUtil.draw_ellipse(self, Vector2(11.0, -104.2), 3.0, 4.0, Color.WHITE, DrawUtil.INK, 2.0)
	draw_circle(Vector2(3.0, -103.8), 1.7, DrawUtil.INK)
	draw_circle(Vector2(11.8, -103.8), 1.6, DrawUtil.INK)
	if angry:
		draw_line(Vector2(-3.5, -110.5), Vector2(6.0, -106.5), Color("#3b2210"), 3.4)
		draw_line(Vector2(15.5, -110.5), Vector2(8.5, -106.8), Color("#3b2210"), 3.4)
	else:
		draw_line(Vector2(-3.0, -109.5), Vector2(5.5, -108.5), Color("#3b2210"), 3.0)
		draw_line(Vector2(8.5, -108.8), Vector2(15.0, -109.5), Color("#3b2210"), 3.0)

	# GIANT THICK CHEVRON DAD MUSTACHE!
	var stache_jit: float = sin(st * 18.0) * 1.2 if meltdown else 0.0
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-2.0, -92.5 + stache_jit),
		Vector2(2.0, -97.0),
		Vector2(14.5, -97.0),
		Vector2(19.0, -91.8 - stache_jit),
		Vector2(8.5, -93.2)
	]), Color("#4d2d15"), DrawUtil.INK, 2.5)

	if meltdown:
		DrawUtil.draw_ellipse(self, Vector2(-21.0, -107.0 - tap), 6.5, 5.0, Color(1.0, 1.0, 1.0, 0.85), DrawUtil.INK, 1.8)
		DrawUtil.draw_ellipse(self, Vector2(24.0, -109.0 - tap), 6.0, 4.8, Color(1.0, 1.0, 1.0, 0.85), DrawUtil.INK, 1.8)

# ~112px Tall 1990s Mom (Fallback Rig — soles anchored cleanly on y = 0.0!)
func _draw_mom(st: float) -> void:
	var wave: float = sin(st * 3.8) * 2.0

	# White canvas sneakers planted flat on y = 0.0
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.0, -6.8), Vector2(-1.0, -6.8), Vector2(3.5, 0.0), Vector2(-11.5, 0.0)
	]), Color("#eae4d7"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1.5, -6.8), Vector2(12.5, -6.8), Vector2(18.0, 0.0), Vector2(1.0, 0.0)
	]), Color("#fffdf5"), DrawUtil.INK, 2.5)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.0, -52.0), Vector2(12.5, -52.0),
		Vector2(11.5, -6.5), Vector2(2.5, -6.5),
		Vector2(0.0, -34.0), Vector2(-2.5, -6.5), Vector2(-11.0, -6.5)
	]), Color("#4272ab"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.5, -11.0), Vector2(-2.0, -11.0), Vector2(-2.0, -6.5), Vector2(-11.5, -6.5)
	]), Color("#89b4e0"), DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.0, -11.0), Vector2(12.0, -11.0), Vector2(12.0, -6.5), Vector2(2.0, -6.5)
	]), Color("#89b4e0"), DrawUtil.INK, 2.0)

	# Back arm holding folded California Road Map!
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(10.0, -76.0), Vector2(22.0, -67.0 + wave), Vector2(18.0, -61.0 + wave), Vector2(8.0, -69.0)
	]), Color("#e06072"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(18.0, -77.0 + wave), Vector2(31.5, -79.5 + wave),
		Vector2(30.0, -59.5 + wave), Vector2(17.0, -58.0 + wave)
	]), Color("#fff4c7"), DrawUtil.INK, 2.3)
	draw_line(Vector2(21.0, -73.0 + wave), Vector2(27.5, -64.0 + wave), Color("#e63946"), 2.0)

	# Coral-Pink Cardigan + Cream Tee
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-14.5, -80.0), Vector2(14.0, -79.5),
		Vector2(16.0, -50.5), Vector2(-16.0, -50.5)
	]), Color("#f06273"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-4.0, -79.0), Vector2(6.5, -79.0),
		Vector2(7.5, -51.0), Vector2(-4.5, -51.0)
	]), Color("#fffdf5"), DrawUtil.INK, 2.0)

	# Front arm holding Travel Thermos
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.5, -77.0), Vector2(-22.5, -64.0), Vector2(-12.5, -57.0), Vector2(-8.5, -63.0)
	]), Color("#f06273"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.5, -67.0), Vector2(-8.5, -67.0), Vector2(-8.0, -49.0), Vector2(-18.0, -49.0)
	]), Color("#d63a3f"), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-17.0, -72.0), Vector2(-9.0, -72.0), Vector2(-8.5, -67.0), Vector2(-17.5, -67.0)
	]), Color("#cfd8df"), DrawUtil.INK, 2.0)

	# Feathered 90s Chestnut Bell-Bob Hair
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-19.5, -86.0), Vector2(-17.5, -108.0),
		Vector2(0.0, -114.5), Vector2(16.5, -107.0),
		Vector2(18.5, -86.0), Vector2(11.0, -81.0), Vector2(-13.0, -81.0)
	]), Color("#6e3d1c"), DrawUtil.INK, 2.8)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-10.5, -105.0), Vector2(11.5, -105.5),
		Vector2(14.5, -94.5), Vector2(11.5, -83.5),
		Vector2(-3.5, -83.0), Vector2(-11.5, -91.0)
	]), Color("#f7c8a4"), DrawUtil.INK, 2.7)
	draw_circle(Vector2(-10.5, -91.5), 2.8, Color("#fffdf5"))

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.5, -101.0), Vector2(-2.0, -112.0), Vector2(14.5, -102.0),
		Vector2(5.5, -100.5), Vector2(-2.5, -104.0)
	]), Color("#7d4722"), DrawUtil.INK, 2.5)
	DrawUtil.draw_ellipse(self, Vector2(1.5, -96.5), 3.2, 3.8, Color.WHITE, DrawUtil.INK, 1.9)
	DrawUtil.draw_ellipse(self, Vector2(9.5, -96.5), 2.8, 3.6, Color.WHITE, DrawUtil.INK, 1.9)
	draw_circle(Vector2(2.3, -96.3), 1.6, DrawUtil.INK)
	draw_circle(Vector2(10.1, -96.3), 1.5, DrawUtil.INK)
	draw_line(Vector2(1.5, -89.5), Vector2(9.5, -89.0), Color("#d1495b"), 2.6)

# ~114px Tall Rick (Fallback Rig — work boots anchored cleanly on y = 0.0!)
func _draw_rick(st: float) -> void:
	var cup_bob: float = sin(st * 4.2) * 2.0

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.0, -7.5), Vector2(-1.5, -7.5), Vector2(3.0, 0.0), Vector2(-11.5, 0.0)
	]), Color("#4a3423"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(1.5, -7.5), Vector2(12.0, -7.5), Vector2(18.5, 0.0), Vector2(1.0, 0.0)
	]), Color("#5e432d"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-12.5, -54.0), Vector2(12.5, -54.0),
		Vector2(11.5, -7.0), Vector2(2.0, -7.0),
		Vector2(0.0, -34.0), Vector2(-2.0, -7.0), Vector2(-11.0, -7.0)
	]), Color("#365d91"), DrawUtil.INK, 2.8)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-14.5, -82.0), Vector2(14.0, -81.5),
		Vector2(13.5, -52.0), Vector2(-13.5, -52.0)
	]), Color("#e63946"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-6.5, -74.0), Vector2(7.0, -74.0),
		Vector2(8.0, -52.0), Vector2(-7.5, -52.0)
	]), Color("#365d91"), DrawUtil.INK, 2.3)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(11.0, -78.0), Vector2(24.0, -71.0 + cup_bob),
		Vector2(21.0, -64.0 + cup_bob), Vector2(9.5, -70.0)
	]), Color("#f2ba90"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(18.5, -86.0 + cup_bob), Vector2(31.5, -86.0 + cup_bob),
		Vector2(29.0, -64.0 + cup_bob), Vector2(21.0, -64.0 + cup_bob)
	]), Color("#52e068"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(18.0, -86.0 + cup_bob), Vector2(22.0, -92.5 + cup_bob),
		Vector2(28.0, -92.5 + cup_bob), Vector2(32.0, -86.0 + cup_bob)
	]), Color("#d8f8ff"), DrawUtil.INK, 2.2)
	draw_line(Vector2(25.5, -91.0 + cup_bob), Vector2(29.5, -100.0 + cup_bob), Color("#ff3b47"), 3.0)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-13.5, -79.0), Vector2(-21.0, -65.0), Vector2(-13.5, -54.0), Vector2(-9.5, -57.0)
	]), Color("#f2ba90"), DrawUtil.INK, 2.4)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-15.5, -96.0), Vector2(-20.0, -88.0), Vector2(-12.0, -85.0)
	]), Color("#59391f"), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.5, -106.0), Vector2(11.0, -106.0),
		Vector2(14.5, -95.0), Vector2(11.0, -83.5),
		Vector2(-5.5, -84.0), Vector2(-12.5, -92.0)
	]), Color("#f2ba90"), DrawUtil.INK, 2.8)
	DrawUtil.draw_ellipse(self, Vector2(1.5, -97.0), 3.4, 3.6, Color.WHITE, DrawUtil.INK, 1.9)
	DrawUtil.draw_ellipse(self, Vector2(9.8, -97.0), 2.9, 3.4, Color.WHITE, DrawUtil.INK, 1.9)
	draw_circle(Vector2(2.3, -96.5), 1.5, DrawUtil.INK)
	draw_circle(Vector2(10.3, -96.5), 1.5, DrawUtil.INK)
	draw_line(Vector2(-2.0, -99.2), Vector2(5.0, -99.0), DrawUtil.INK, 2.6)
	draw_line(Vector2(7.0, -99.0), Vector2(12.8, -99.2), DrawUtil.INK, 2.6)
	draw_line(Vector2(2.0, -89.5), Vector2(9.5, -90.5), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(6.5, -85.5), Vector2(11.0, -85.5), Vector2(9.0, -81.5)
	]), Color("#59391f"), DrawUtil.INK, 1.8)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-14.0, -104.5), Vector2(-11.5, -116.5),
		Vector2(8.5, -117.0), Vector2(13.5, -105.0)
	]), Color("#e63946"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-3.5, -114.5), Vector2(9.5, -114.5),
		Vector2(11.0, -106.0), Vector2(-4.0, -106.0)
	]), Color("#fffdf5"), DrawUtil.INK, 2.0)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.0, -106.0), Vector2(23.5, -103.5),
		Vector2(21.5, -100.0), Vector2(-2.0, -103.5)
	]), Color("#e63946"), DrawUtil.INK, 2.5)

# ~114px Tall Flo (Fallback Rig — roller skate wheels touch y = 0.0!)
func _draw_flo(st: float) -> void:
	var tray_bob: float = sin(st * 5.0) * 1.5

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-8.5, -31.0), Vector2(-2.5, -31.0), Vector2(-3.0, -12.0), Vector2(-9.0, -12.0)
	]), Color("#e8b692"), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(2.5, -31.0), Vector2(8.5, -31.0), Vector2(9.5, -12.0), Vector2(3.5, -12.0)
	]), Color("#f7c8a4"), DrawUtil.INK, 2.4)

	for sx: float in [-6.5, 6.5]:
		DrawUtil.draw_poly(self, PackedVector2Array([
			Vector2(sx - 5.5, -14.5), Vector2(sx + 4.0, -14.5),
			Vector2(sx + 9.5, -6.2), Vector2(sx - 6.0, -6.2)
		]), Color("#fffdf5"), DrawUtil.INK, 2.4)
		draw_circle(Vector2(sx - 3.5, -3.2), 3.2, Color("#ff477e"))
		draw_circle(Vector2(sx + 5.5, -3.2), 3.2, Color("#ff477e"))
		draw_circle(Vector2(sx - 3.5, -3.2), 1.2, DrawUtil.INK)
		draw_circle(Vector2(sx + 5.5, -3.2), 1.2, DrawUtil.INK)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-12.0, -80.0), Vector2(12.0, -79.5),
		Vector2(21.5, -28.5), Vector2(-20.5, -28.5)
	]), Color("#2ec4b6"), DrawUtil.INK, 2.8)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-8.0, -56.0), Vector2(9.5, -56.0),
		Vector2(14.5, -31.0), Vector2(-12.0, -31.0)
	]), Color("#fffdf5"), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-8.5, -80.5), Vector2(8.5, -80.0), Vector2(2.0, -73.5)
	]), Color("#ff7aa2"), DrawUtil.INK, 2.1)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(10.0, -75.0), Vector2(23.5, -67.0), Vector2(26.5, -77.5 + tray_bob),
		Vector2(21.5, -78.5 + tray_bob), Vector2(19.5, -71.0), Vector2(9.5, -70.0)
	]), Color("#f7c8a4"), DrawUtil.INK, 2.4)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(12.0, -78.5 + tray_bob), Vector2(44.0, -78.5 + tray_bob),
		Vector2(41.0, -74.5 + tray_bob), Vector2(15.0, -74.5 + tray_bob)
	]), Color("#d9e3eb"), DrawUtil.INK, 2.3)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(15.0, -78.5 + tray_bob), Vector2(17.0, -86.5 + tray_bob),
		Vector2(26.0, -86.5 + tray_bob), Vector2(28.0, -78.5 + tray_bob)
	]), Color("#e89c38"), DrawUtil.INK, 2.1)
	draw_line(Vector2(15.5, -81.0 + tray_bob), Vector2(27.5, -81.0 + tray_bob), Color("#5c3216"), 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(30.5, -94.0 + tray_bob), Vector2(40.5, -94.0 + tray_bob),
		Vector2(38.5, -78.5 + tray_bob), Vector2(32.5, -78.5 + tray_bob)
	]), Color("#ff8fb1"), DrawUtil.INK, 2.1)
	DrawUtil.draw_ellipse(self, Vector2(35.5, -96.0 + tray_bob), 4.8, 3.5, Color("#fffdf5"), DrawUtil.INK, 1.8)
	draw_circle(Vector2(35.5, -100.0 + tray_bob), 2.4, Color("#e63946"))

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.5, -76.0), Vector2(-23.5, -62.5), Vector2(-19.5, -58.5), Vector2(-9.5, -70.0)
	]), Color("#f7c8a4"), DrawUtil.INK, 2.4)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-12.5, -104.0), Vector2(-25.5, -110.5),
		Vector2(-29.5, -96.0), Vector2(-21.5, -86.5), Vector2(-13.5, -95.0)
	]), Color("#ffd23f"), DrawUtil.INK, 2.6)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-15.0, -108.0), Vector2(-9.0, -112.0), Vector2(-9.5, -102.0)
	]), Color("#2ec4b6"), DrawUtil.INK, 2.0)

	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-10.5, -105.5), Vector2(11.0, -105.5),
		Vector2(14.0, -94.5), Vector2(10.5, -83.5),
		Vector2(-4.5, -83.5), Vector2(-11.5, -92.0)
	]), Color("#f7c8a4"), DrawUtil.INK, 2.7)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-11.5, -103.5), Vector2(1.0, -112.5), Vector2(14.0, -102.5), Vector2(3.0, -101.0)
	]), Color("#ffd23f"), DrawUtil.INK, 2.5)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(-2.5, -99.5), Vector2(5.5, -100.5), Vector2(4.5, -94.5), Vector2(-1.5, -94.5)
	]), Color.WHITE, Color("#ff477e"), 2.2)
	DrawUtil.draw_poly(self, PackedVector2Array([
		Vector2(6.5, -99.5), Vector2(14.5, -101.0), Vector2(13.0, -94.5), Vector2(7.0, -94.5)
	]), Color.WHITE, Color("#ff477e"), 2.2)
	draw_circle(Vector2(2.0, -97.0), 1.5, DrawUtil.INK)
	draw_circle(Vector2(10.2, -97.0), 1.5, DrawUtil.INK)
	draw_line(Vector2(2.0, -89.5), Vector2(9.5, -89.0), Color("#e63946"), 2.5)
