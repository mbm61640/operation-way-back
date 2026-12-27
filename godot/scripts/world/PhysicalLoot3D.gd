class_name PhysicalLoot3D
extends RigidBody3D

# Tactile 3D Bouncing Contraband & Scrap Token (Godot 4.8 RigidBody3D)
# Launches out of rummaged 3D props in a fountain arc, bounces off the 3D floor
# casting a real shadow with pitch-varied clink audio, then magnetically zips into KidHero!

var token_kind: String = "scrap" # "scrap", "cash", "bomb"
var target_hero: Node3D = null
var _age: float = 0.0
var _magnet_active: bool = false
var _bounced_once: bool = false
var _quad: MeshInstance3D = null
var _spin_speed: float = 5.5

func setup(p_kind: String, p_hero: Node3D, impulse: Vector3) -> void:
	token_kind = p_kind
	target_hero = p_hero
	_spin_speed = randf_range(-8.5, 8.5)
	collision_layer = 0
	collision_mask = 1 # Collides ONLY with the 3D floor/walls so tokens bounce cleanly!
	mass = 0.35
	gravity_scale = 1.45
	continuous_cd = true

	var pmat := PhysicsMaterial.new()
	pmat.bounce = 0.50
	pmat.friction = 0.55
	physics_material_override = pmat

	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.14
	col.shape = sph
	add_child(col)

	_quad = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.42, 0.42)
	_quad.mesh = qm
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var icon_key := "shop_scrap_crate"
	var tint := Color(1.0, 0.96, 0.78)
	if token_kind == "cash":
		icon_key = "relic_pog_slammer"
		tint = Color(0.68, 1.0, 0.76)
	elif token_kind == "bomb":
		icon_key = "throw_fizz_bomb"
		tint = Color(1.0, 0.92, 0.85)
	else:
		var scrap_icons: Array[String] = ["part_tape_wrap", "part_jawbreaker_slug", "shop_scrap_crate"]
		icon_key = scrap_icons[randi() % scrap_icons.size()]

	var tex: Texture2D = PropSpriteLoader.get_ui_icon(icon_key)
	var sh: Shader = load("res://shaders/diorama_cutout.gdshader")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	if tex != null:
		sm.set_shader_parameter("albedo_tex", tex)
	sm.set_shader_parameter("tint_color", tint)
	sm.set_shader_parameter("ambient_boost", 0.52)
	sm.set_shader_parameter("highlight_color", Color("#ffd23f") if token_kind != "cash" else Color("#52e068"))
	sm.set_shader_parameter("highlight", 0.65)
	_quad.material_override = sm
	add_child(_quad)

	apply_central_impulse(impulse)

func _physics_process(delta: float) -> void:
	_age += delta
	if _quad != null:
		_quad.rotation.z += _spin_speed * delta
		var pulse: float = 1.0 + sin(_age * 14.0) * 0.08
		_quad.scale = Vector3.ONE * pulse

	if not _bounced_once and global_position.y <= 0.20 and linear_velocity.y < 0.0 and _age > 0.08:
		_bounced_once = true
		AudioSynth.play_coin_bounce()

	if _age >= 0.46 and target_hero != null and is_instance_valid(target_hero):
		if not _magnet_active:
			_magnet_active = true
			freeze = true
			collision_mask = 0
		var dest: Vector3 = target_hero.global_position + Vector3(0.0, 0.82, 0.05)
		var to_hero: Vector3 = dest - global_position
		var dist: float = to_hero.length()
		var zip_spd: float = lerpf(8.5, 22.0, clampf((_age - 0.46) * 2.2, 0.0, 1.0))
		global_position = global_position.move_toward(dest, zip_spd * delta)
		if dist <= 0.24 or _age >= 1.55:
			AudioSynth.play_coin_bounce()
			Juice.impact(0.09)
			queue_free()
	elif _age >= 2.0:
		queue_free()
