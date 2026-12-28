class_name InteractiveProp
extends StaticBody3D

# True 3D Diorama Interactive Object, Station Wagon, & Parked Rival Sabotage Vehicle!
# - ZERO ugly yellow floor ovals!
# - Physical 3D props stand upright in Z-depth casting real 3D shadows onto the diorama floor
# - Rim-highlights with golden ink shader when KidHero approaches
# - Rummaging squashes & flashes the 3D prop via Tween and bursts out real bouncing `PhysicalLoot3D` tokens!
# - Supports `"sabotage_vehicle"` kind: lets the player pull a 90s kid prank on an idling rival car
#   right in the parking lot before launching onto the 3D highway!

const PhysicalLoot3DScript = preload("res://scripts/world/PhysicalLoot3D.gd")

signal interacted(prop: InteractiveProp, player: Node)

var prop_id: String = ""
var prop_kind: String = "container" # "container", "event", "door", "workbench", "wagon", "sabotage_vehicle"
var prop_style: String = "boxes"
var diorama_tex_key: String = ""    # e.g. "prop_toy_chest", "prop_soda_vending", "prop_gas_pump_island", "enemy_sedan"
var render_mode: String = "hotspot" # "diorama_3d", "side_sprite", or "hotspot" (wall-mounted backdrop item)
var label_text: String = "SEARCH"
var loot_id: String = ""
var reward_mat: String = ""
var reward_qty: int = 1
var badge_color: Color = Color("#ffd23f")
var on_use_callback: Callable = Callable()
var repeatable: bool = true
var event_used: bool = false

# Rival Sabotage metadata
var sabotage_target_label: String = "TAILGATER MUSCLE SEDAN"
var sabotage_prank_desc: String = "TIRE VALVE UNSCREWED & FIZZ-CAP JAMMED!"

var target_room: String = ""
var target_spawn: String = "default"
var world_height_3d: float = 1.35
var solid: bool = false
var body_extents_3d: Vector3 = Vector3(0.95, 1.1, 0.48)
var interact_radius_3d: float = 1.52
var interact_offset_3d: Vector3 = Vector3.ZERO
var light_tint: Color = Color.WHITE

var highlighted: bool = false
var searched: bool = false
var anim_time: float = 0.0
var rummage_word: String = ""
var rummage_timer: float = 0.0

var _pivot: Node3D
var _quad: MeshInstance3D
var _mat: ShaderMaterial
var _glint_particles: CPUParticles3D
var _sabotaged_visual: bool = false

func _ready() -> void:
	add_to_group("interactables")
	add_to_group("diorama_props")

	if prop_kind == "container" and prop_id != "":
		searched = GameState.is_searched(prop_id)
	elif (prop_kind == "event" or prop_kind == "sabotage_vehicle") and not repeatable and prop_id != "":
		event_used = GameState.completed_events.has(prop_id)
		if prop_kind == "sabotage_vehicle" and event_used:
			_sabotaged_visual = true

	var tex: Texture2D = _resolve_prop_texture()
	var has_physical_sprite: bool = (tex != null) and (render_mode != "hotspot" or diorama_tex_key != "" or prop_kind in ["wagon", "sabotage_vehicle"])

	if solid and has_physical_sprite:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = body_extents_3d
		col.shape = box
		col.position = Vector3(0.0, body_extents_3d.y * 0.5, 0.0)
		add_child(col)
	else:
		collision_layer = 0
		collision_mask = 0

	_pivot = Node3D.new()
	add_child(_pivot)

	if has_physical_sprite:
		var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))
		_quad = MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(world_height_3d * aspect, world_height_3d)
		_quad.mesh = qm
		_quad.position = Vector3(0.0, world_height_3d * 0.5, 0.0)
		_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

		var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_mat.set_shader_parameter("albedo_tex", tex)
		_mat.set_shader_parameter("tint_color", light_tint)
		_mat.set_shader_parameter("ambient_boost", 0.15)
		_mat.set_shader_parameter("highlight_color", _get_highlight_color())
		_quad.material_override = _mat
		_pivot.add_child(_quad)

		var csh := MeshInstance3D.new()
		var cplane := PlaneMesh.new()
		cplane.size = Vector2(qm.size.x * 0.86, 0.54)
		csh.mesh = cplane
		csh.position = Vector3(0.0, 0.011, 0.04)
		csh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cmat := StandardMaterial3D.new()
		cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cmat.albedo_color = Color(0.05, 0.03, 0.02, 0.32)
		csh.material_override = cmat
		add_child(csh)

		if _sabotaged_visual:
			_pivot.rotation.z = 0.11
			_pivot.position.y = -0.08
	else:
		# Wall-integrated backdrop interaction point (e.g. bedroom CRT TV, door, kitchen stove):
		# Zero floor circles! Uses a subtle floating 3D golden dust-sparkle mote so the room stays natural!
		_build_subtle_glint()

func _resolve_prop_texture() -> Texture2D:
	if prop_kind == "wagon":
		return PropSpriteLoader.get_side_sprite("side_wagon")
	if prop_kind == "sabotage_vehicle":
		var k: String = diorama_tex_key if diorama_tex_key != "" else "enemy_sedan"
		return PropSpriteLoader.get_highway_tex(k)
	if diorama_tex_key != "":
		var dt: Texture2D = PropSpriteLoader.get_diorama_prop(diorama_tex_key)
		if dt != null:
			return dt
		return PropSpriteLoader.get_highway_tex(diorama_tex_key)
	return null

func _get_highlight_color() -> Color:
	match prop_kind:
		"wagon": return Color("#ff9f1c")
		"workbench": return Color("#4cc9f0")
		"door": return Color("#52e068")
		"sabotage_vehicle": return Color("#ff477e")
		"event": return badge_color
		_: return Color("#ffd23f")

func _build_subtle_glint() -> void:
	_glint_particles = CPUParticles3D.new()
	_glint_particles.position = Vector3(0.0, 0.72, 0.12)
	_glint_particles.amount = 4
	_glint_particles.lifetime = 1.35
	_glint_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glint_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_glint_particles.emission_sphere_radius = 0.24
	_glint_particles.direction = Vector3(0.0, 1.0, 0.0)
	_glint_particles.spread = 35.0
	_glint_particles.initial_velocity_min = 0.12
	_glint_particles.initial_velocity_max = 0.28
	_glint_particles.gravity = Vector3(0.0, 0.08, 0.0)
	_glint_particles.scale_amount_min = 0.6
	_glint_particles.scale_amount_max = 1.0
	var qm := QuadMesh.new()
	qm.size = Vector2(0.08, 0.08)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.albedo_color = _get_highlight_color()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = sm
	_glint_particles.mesh = qm
	add_child(_glint_particles)
	_update_glint_state()

func _update_glint_state() -> void:
	if _glint_particles != null:
		_glint_particles.emitting = can_interact() and prop_kind != "door"

func set_light_tint(c: Color) -> void:
	light_tint = c
	if _mat != null:
		_mat.set_shader_parameter("tint_color", c)

func can_interact() -> bool:
	if prop_kind == "container" and searched:
		return false
	if (prop_kind == "event" or prop_kind == "sabotage_vehicle") and not repeatable and event_used:
		return false
	return true

func set_highlighted(h: bool) -> void:
	highlighted = h and can_interact()
	if _mat != null:
		_mat.set_shader_parameter("highlight", 1.0 if highlighted else 0.0)

func get_ui_world_anchor() -> Vector3:
	var h_off: float = (world_height_3d + 0.22) if _quad != null else 1.88
	if prop_kind == "wagon":
		return global_position + Vector3(-0.35, world_height_3d * 0.76, 0.25)
	return global_position + Vector3(0.0, h_off, 0.0)

func _play_3d_punch(flash_col: Color = Color.WHITE) -> void:
	if _pivot != null:
		var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_pivot.scale = Vector3(1.20, 0.82, 1.0)
		tw.tween_property(_pivot, "scale", Vector3.ONE, 0.26)
	if _mat != null:
		_mat.set_shader_parameter("flash_color", flash_col)
		_mat.set_shader_parameter("flash", 1.0)
		var ftw := create_tween().set_ignore_time_scale(true)
		ftw.tween_method(func(v: float): _mat.set_shader_parameter("flash", v), 1.0, 0.0, 0.15)

func _spawn_loot_fountain(player: Node3D, s_gain: int, c_gain: int, g_gain: int) -> void:
	var room_parent: Node = get_parent()
	if room_parent == null:
		return
	var kinds: Array[String] = []
	for _i in range(clampi(s_gain, 0, 3)):
		kinds.append("scrap")
	for _i in range(clampi(c_gain, 0, 2)):
		kinds.append("cash")
	if g_gain > 0:
		kinds.append("bomb")
	if kinds.is_empty():
		kinds.append("scrap")

	for idx in range(kinds.size()):
		var tok: RigidBody3D = PhysicalLoot3DScript.new()
		room_parent.add_child(tok)
		tok.global_position = global_position + Vector3(0.0, 0.65, 0.22)
		var ang: float = lerpf(-0.95, 0.95, float(idx) / maxf(1.0, float(kinds.size() - 1))) if kinds.size() > 1 else randf_range(-0.4, 0.4)
		var imp := Vector3(sin(ang) * randf_range(1.4, 2.3), randf_range(3.6, 5.1), randf_range(0.65, 1.65))
		tok.setup(kinds[idx], player, imp)

func _spawn_sabotage_tire_pop() -> void:
	var room_parent: Node = get_parent()
	if room_parent == null:
		return
	var rb := RigidBody3D.new()
	rb.collision_layer = 0
	rb.collision_mask = 1
	rb.gravity_scale = 1.4
	var pmat := PhysicsMaterial.new()
	pmat.bounce = 0.58
	rb.physics_material_override = pmat
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.22
	col.shape = sph
	rb.add_child(col)

	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.75, 0.75)
	q.mesh = qm
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var tire_tex: Texture2D = PropSpriteLoader.get_highway_tex("debris_wheel_tire")
	if tire_tex != null:
		sm.set_shader_parameter("albedo_tex", tire_tex)
	sm.set_shader_parameter("ambient_boost", 0.42)
	q.material_override = sm
	rb.add_child(q)

	room_parent.add_child(rb)
	rb.global_position = global_position + Vector3(-0.45, 0.55, 0.35)
	rb.apply_central_impulse(Vector3(-2.4, 4.6, 1.8))
	rb.angular_velocity = Vector3(0.0, 0.0, 11.0)
	var tw := rb.create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(rb.queue_free)

func trigger_interact(player: Node) -> void:
	var player_3d: Node3D = player as Node3D
	if prop_kind == "container":
		if searched:
			return
		searched = true
		if prop_id != "":
			GameState.mark_searched(prop_id)
		AudioSynth.play_rummage()
		AudioSynth.play_pickup()
		Juice.impact(0.24)
		_play_3d_punch(Color("#fff3b0"))

		var s_gain: int = 2
		var c_gain: int = 0
		var g_gain: int = 0
		if loot_id != "":
			var entry: Dictionary = GameState.collect_loot_item(loot_id)
			s_gain = int(entry.get("scrap_gained", entry.get("scrap", 0)))
			c_gain = int(entry.get("cash_gained", entry.get("cash", 0)))
			g_gain = int(entry.get("grenade_gained", entry.get("grenade", 0)))
		elif reward_mat != "":
			if GameState.LOOT_CATALOG.has(reward_mat):
				var entry2: Dictionary = GameState.collect_loot_item(reward_mat)
				s_gain = int(entry2.get("scrap_gained", 0))
				c_gain = int(entry2.get("cash_gained", 0))
				g_gain = int(entry2.get("grenade_gained", 0))
			else:
				GameState.add_material(reward_mat, reward_qty)
				c_gain = reward_qty if reward_mat == "cash" else 0
				s_gain = 0 if reward_mat == "cash" else reward_qty

		rummage_word = "*FIZZ-POP!*" if g_gain > 0 else ("*CA-CHING!*" if c_gain > 0 else "*SCRAP!*")
		rummage_timer = 0.65
		_spawn_loot_fountain(player_3d, s_gain, c_gain, g_gain)
		highlighted = false
		set_highlighted(false)
		_update_glint_state()
		interacted.emit(self, player)

	elif prop_kind == "sabotage_vehicle":
		if event_used:
			return
		event_used = true
		_sabotaged_visual = true
		if prop_id != "":
			GameState.completed_events[prop_id] = true
		AudioSynth.play_sabotage()
		AudioSynth.play_tire_blowout()
		Juice.impact(0.55)
		_play_3d_punch(Color("#ff477e"))
		if _pivot != null:
			var stw := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			stw.tween_property(_pivot, "rotation:z", 0.11, 0.35)
			_pivot.position.y = -0.07
		_spawn_sabotage_tire_pop()
		_spawn_loot_fountain(player_3d, 3, 0, 0)
		GameState.add_scrap(3, "", true)
		GameState.next_leg_sabotage = {
			"blown_tire": true,
			"jammed_turret": true,
			"target_label": sabotage_target_label
		}
		rummage_word = "*PSSSHH! SABOTAGED!!*"
		rummage_timer = 1.25
		GameState.toast_requested.emit("SABOTAGED %s! (+3 🔧 SCRAP • RIVAL TIRE BLOWN!)" % sabotage_target_label, Color("#ff477e"))
		set_highlighted(false)
		interacted.emit(self, player)

	elif prop_kind == "event":
		if not repeatable and event_used:
			return
		event_used = true
		if not repeatable and prop_id != "":
			GameState.completed_events[prop_id] = true
		AudioSynth.play_rummage()
		Juice.impact(0.20)
		_play_3d_punch(badge_color)
		rummage_word = "*CLICK!*"
		rummage_timer = 0.45
		if on_use_callback.is_valid():
			if on_use_callback.get_argument_count() >= 1:
				on_use_callback.call(self)
			else:
				on_use_callback.call()
		if not repeatable:
			set_highlighted(false)
			_update_glint_state()
		interacted.emit(self, player)

	elif prop_kind == "door":
		AudioSynth.play_door()
		interacted.emit(self, player)
		if target_room != "":
			SceneManager.goto_room(target_room, target_spawn)

	else:
		AudioSynth.play_rummage()
		_play_3d_punch(Color("#4cc9f0"))
		interacted.emit(self, player)

func _process(delta: float) -> void:
	anim_time += delta
	if rummage_timer > 0.0:
		rummage_timer = maxf(0.0, rummage_timer - delta)
	# Subtle idling engine vibration on Dad's Station Wagon & unsabotaged Rival Vehicles!
	if _pivot != null and (prop_kind == "wagon" or (prop_kind == "sabotage_vehicle" and not _sabotaged_visual)):
		_pivot.position.y = sin(anim_time * 26.0) * 0.012
