class_name NpcCharacter
extends StaticBody3D

# Grounded 3D Diorama Cartoon Network Cast (Dad, Mom, Rick, Flo, Ranger Gus!)
# - Sole-aligned hand-painted Sprite cutout on a shadow-casting 3D quad (`diorama_cutout.gdshader`)
# - Zero legacy polygon fallbacks! Casts real 3D directional silhouette shadows onto the floor deck
# - Dad paces across the 3D driveway checking his watch; Flo carves smoothly on roller skates
# - Projects crisp comic speech bubbles & nametags onto the room's 2D world-UI overlay via Camera3D.unproject_position!

signal talked_to(npc_id: String, npc_name: String, lines: Array)

static var _bottom_crop_cache: Dictionary = {}

var npc_id: String = "dad"
var display_name: String = "DAD"
var interact_radius_3d: float = 1.62
var interact_offset_3d: Vector3 = Vector3.ZERO
var dialogue_lines: Array = []
var vendor_id: String = ""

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
var _base_x_3d: float = 0.0
var head_height_3d: float = 1.92

var _pivot: Node3D
var _quad: MeshInstance3D
var _mat: ShaderMaterial

# Dad 3D driveway pacing state
var _dad_is_pacing: bool = false
var _dad_state_timer: float = 1.6
var _dad_pace_dir: float = 1.0
var _dad_step_phase: float = 0.0

static func _get_trimmed_tex(key: String, src_tex: Texture2D) -> Texture2D:
	if src_tex == null:
		return null
	if _bottom_crop_cache.has(key):
		return _bottom_crop_cache[key]
	var img: Image = src_tex.get_image()
	if img == null or img.is_empty():
		return src_tex
	var w: int = img.get_width()
	var h: int = img.get_height()
	var bot_y: int = h - 1
	var found: bool = false
	for y in range(h - 1, -1, -1):
		for x in range(w):
			if img.get_pixel(x, y).a > 0.15:
				bot_y = y
				found = true
				break
		if found:
			break
	var top_y: int = 0
	found = false
	for y in range(bot_y + 1):
		for x in range(w):
			if img.get_pixel(x, y).a > 0.15:
				top_y = y
				found = true
				break
		if found:
			break
	var crop_h: int = maxi(16, bot_y - top_y + 1)
	var cropped := img.get_region(Rect2i(0, top_y, w, crop_h))
	var out_tex := ImageTexture.create_from_image(cropped)
	_bottom_crop_cache[key] = out_tex
	return out_tex

func setup(p_id: String, p_name: String, p_pos_3d: Vector3, p_lines: Array, p_vendor: String = "", p_calling_dad: bool = false) -> void:
	npc_id = p_id
	display_name = p_name
	position = p_pos_3d
	_base_x_3d = p_pos_3d.x
	dialogue_lines = p_lines
	vendor_id = p_vendor
	is_calling_dad = p_calling_dad
	facing_right = (p_id == "rick")
	add_to_group("interactables")
	add_to_group("diorama_npcs")

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.28
	cyl.height = 1.4
	col.shape = cyl
	col.position = Vector3(0.0, 0.7, 0.0)
	add_child(col)

	_pivot = Node3D.new()
	add_child(_pivot)

	var sprite_key := "char_" + npc_id
	var raw_tex: Texture2D = PropSpriteLoader.get_side_sprite(sprite_key)
	var tex: Texture2D = _get_trimmed_tex(sprite_key, raw_tex)
	var base_h: float = 1.84 if (npc_id == "mom" or npc_id == "flo") else 1.96
	head_height_3d = base_h

	var aspect: float = 0.65
	if tex != null:
		aspect = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))

	_quad = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(base_h * aspect, base_h)
	_quad.mesh = qm
	_quad.position = Vector3(0.0, base_h * 0.5, 0.0)
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	if tex != null:
		_mat.set_shader_parameter("albedo_tex", tex)
	_mat.set_shader_parameter("tint_color", light_tint)
	_mat.set_shader_parameter("ambient_boost", 0.15)
	_mat.set_shader_parameter("highlight_color", Color("#ffd23f") if vendor_id == "" else Color("#2ec4b6"))
	_quad.material_override = _mat
	_pivot.add_child(_quad)

	var csh := MeshInstance3D.new()
	var cplane := PlaneMesh.new()
	cplane.size = Vector2(0.92, 0.42)
	csh.mesh = cplane
	csh.position = Vector3(0.0, 0.012, 0.02)
	csh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cmat.albedo_color = Color(0.05, 0.03, 0.02, 0.34)
	csh.material_override = cmat
	add_child(csh)

	if is_calling_dad:
		show_speech("Grab your gear, kiddo! Engine's warming up!", 4.2, 1)
		GameState.patience_stage_changed.connect(_on_patience_stage)

func set_light_tint(c: Color) -> void:
	light_tint = c
	if _mat != null:
		_mat.set_shader_parameter("tint_color", c)

func configure_scale_3d(p_actor_scale: float = 1.0) -> void:
	actor_scale = clampf(p_actor_scale * 1.08, 0.84, 1.18)
	scale = Vector3.ONE * actor_scale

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
	if _mat != null:
		_mat.set_shader_parameter("highlight", 0.95 if h else 0.0)

func trigger_interact(_player: Node) -> void:
	AudioSynth.play_voice(npc_id)
	if _pivot != null:
		var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var cur_sign: float = signf(_pivot.scale.x) if absf(_pivot.scale.x) > 0.01 else 1.0
		_pivot.scale = Vector3(1.14 * cur_sign, 0.88, 1.0)
		tw.tween_property(_pivot, "scale", Vector3(1.0 * cur_sign, 1.0, 1.0), 0.22)
	talked_to.emit(npc_id, display_name, dialogue_lines)

func get_ui_world_anchor() -> Vector3:
	var sway_x: float = (sin(anim_time * 1.65) * 0.28) if npc_id == "flo" else 0.0
	return global_position + Vector3(sway_x, head_height_3d * actor_scale + 0.14, 0.0)

func _process(delta: float) -> void:
	anim_time += delta
	if speech_timer > 0.0:
		speech_timer -= delta
		if speech_timer <= 0.0:
			speech_text = ""

	var meltdown: bool = is_calling_dad and GameState.patience_stage == 3
	var dad_stepping: bool = false

	if is_calling_dad and not GameState.modal_open:
		var st: int = GameState.patience_stage
		_dad_state_timer -= delta
		if _dad_state_timer <= 0.0:
			if _dad_is_pacing:
				_dad_is_pacing = false
				_dad_state_timer = 2.2
				_dad_step_phase = 0.0
			else:
				_dad_is_pacing = true
				_dad_state_timer = 1.8
				_dad_pace_dir = 1.0 if position.x <= _base_x_3d else -1.0
				_dad_step_phase = 0.0
				facing_right = (_dad_pace_dir > 0.0)

		if _dad_is_pacing:
			dad_stepping = true
			var walk_spd: float = 0.62 if st == 3 else (0.48 if st == 2 else 0.36)
			var cadence: float = 13.0 if st == 3 else (11.2 if st == 2 else 9.4)
			position.x += _dad_pace_dir * walk_spd * delta
			if position.x > _base_x_3d + 0.42:
				position.x = _base_x_3d + 0.42
				_dad_pace_dir = -1.0
			elif position.x < _base_x_3d - 0.42:
				position.x = _base_x_3d - 0.42
				_dad_pace_dir = 1.0
			facing_right = (_dad_pace_dir > 0.0)
			_dad_step_phase += delta * cadence

		chatter_cooldown -= delta
		if chatter_cooldown <= 0.0 and speech_timer <= 0.0:
			var pool: Array[String] = []
			if st == 1:
				pool = ["Check your room & garage for scrap!", "Got your duct tape, sport?", "Watch out for that shady car out by the curb!"]
			elif st == 2:
				pool = ["Come on son!! Let's hit the road!", "We're burning daylight here!", "Station wagon's idling, kiddo!"]
			else:
				pool = ["DON'T MAKE ME LEAVE WITHOUT YOU!", "FIVE SECONDS, MISTER!!", "HOP IN THE WAY-BACK, NOW!!"]
			show_speech(pool[randi() % pool.size()], 3.4, st)
			chatter_cooldown = 7.2 if st == 1 else (5.5 if st == 2 else 4.2)

	if not dad_stepping:
		var parent_node: Node = get_parent()
		if parent_node != null:
			var hero_node: Node3D = parent_node.get_node_or_null("KidHero") as Node3D
			if hero_node != null and absf(hero_node.global_position.x - global_position.x) < 3.6:
				if absf(hero_node.global_position.x - global_position.x) > 0.14:
					facing_right = hero_node.global_position.x > global_position.x

	if _pivot == null:
		return

	var native_dir: float = 1.0 if npc_id == "rick" else -1.0
	var flip_x: float = (1.0 if facing_right else -1.0) * native_dir
	var talk_pulse: float = sin(anim_time * 15.0) * 0.018 if speech_timer > 0.0 else 0.0
	var breath: float = sin(anim_time * 2.8 + _base_x_3d * 1.4)
	var sx: float = 1.0 - breath * 0.014 - talk_pulse * 0.5
	var sy: float = 1.0 + breath * 0.020 + talk_pulse
	var rot_z: float = 0.0
	var pos_x: float = 0.0
	var pos_y: float = 0.0

	if dad_stepping:
		var s_sin: float = sin(_dad_step_phase)
		pos_y = absf(s_sin) * 0.055
		rot_z = s_sin * 0.05
	elif meltdown:
		var shudder: float = absf(sin(anim_time * 16.0))
		sx = 1.0 + shudder * 0.026
		sy = 1.0 - shudder * 0.030 + talk_pulse
		rot_z = sin(anim_time * 28.0) * 0.025
	elif npc_id == "flo":
		var sp: float = anim_time * 1.65
		pos_x = sin(sp) * 0.28
		rot_z = -cos(sp) * 0.065

	_pivot.position = Vector3(pos_x, pos_y, 0.0)
	_pivot.rotation.z = rot_z
	_pivot.scale = Vector3(sx * flip_x, sy, 1.0)
