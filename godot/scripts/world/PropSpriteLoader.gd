class_name PropSpriteLoader
extends RefCounted

# Zero-Hitch GPU Texture Cache for Godot 4.8 (Desktop & WebAssembly)
# Always loads pre-imported GPU `.ctex` textures via `ResourceLoader.load()` first (0.01ms, zero main-thread
# GDScript pixel loops!), with lightweight disk fallback only for brand-new unimported dev files.

static var _cache: Dictionary = {}
static var _miss_ticks: Dictionary = {}
const RETRY_MS := 1500

static func get_tex(res_path: String) -> Texture2D:
	if res_path == "":
		return null
	if _cache.has(res_path):
		return _cache[res_path]

	var now := Time.get_ticks_msec()
	if _miss_ticks.has(res_path) and (now - int(_miss_ticks[res_path])) < RETRY_MS:
		return null

	# Always prefer Godot's compiled GPU resource (instantaneous, zero CPU pixel scanning!)
	if ResourceLoader.exists(res_path):
		var packed_res := load(res_path)
		if packed_res is Texture2D:
			_cache[res_path] = packed_res
			_miss_ticks.erase(res_path)
			return packed_res

	var abs_path := ProjectSettings.globalize_path(res_path)
	if not OS.has_feature("web") and FileAccess.file_exists(abs_path):
		var img := Image.new()
		var err := img.load(abs_path)
		if err == OK and not img.is_empty():
			var tex := ImageTexture.create_from_image(img)
			_cache[res_path] = tex
			_miss_ticks.erase(res_path)
			return tex

	_miss_ticks[res_path] = now
	return null

static func prewarm_animation_frames() -> void:
	for k in [
		"char_kid_idle_0", "char_kid_idle_1", "char_kid_pickup",
		"char_kid_walk_0", "char_kid_walk_1", "char_kid_walk_2", "char_kid_walk_3",
		"char_dad", "char_mom", "side_wagon"
	]:
		get_side_sprite(k)
	for hk in [
		"fx_comic_explosion", "debris_wheel_tire", "debris_turret_scrap", "hazard_oil_barrel",
		"proj_fizz_mortar", "proj_jawbreaker_slug", "proj_hydro_jet_orb", "proj_firework_star",
		"enemy_sedan", "enemy_sedan_3q", "enemy_minivan", "enemy_minivan_3q",
		"enemy_police", "enemy_police_3q", "enemy_semi", "enemy_semi_3q", "enemy_chopper"
	]:
		get_highway_tex(hk)

static func get_side_bg(bg_key: String) -> Texture2D:
	if bg_key == "":
		return null
	var jpg := get_tex("res://assets/side_bg/%s.jpg" % bg_key)
	if jpg != null:
		return jpg
	return get_tex("res://assets/side_bg/%s.png" % bg_key)

static func get_side_sprite(sprite_key: String) -> Texture2D:
	if sprite_key == "":
		return null
	var png := get_tex("res://assets/side_sprites/%s.png" % sprite_key)
	if png != null:
		return png
	return get_tex("res://assets/side_sprites/%s.jpg" % sprite_key)

static func get_ui_icon(icon_key: String) -> Texture2D:
	if icon_key == "":
		return null
	var png := get_tex("res://assets/ui_icons/%s.png" % icon_key)
	if png != null:
		return png
	return get_tex("res://assets/highway/%s.png" % icon_key)

static func get_highway_tex(tex_key: String) -> Texture2D:
	if tex_key == "":
		return null
	var png := get_tex("res://assets/highway/%s.png" % tex_key)
	if png != null:
		return png
	return get_tex("res://assets/highway/%s.jpg" % tex_key)

static func get_diorama_prop(prop_key: String) -> Texture2D:
	if prop_key == "":
		return null
	var png := get_tex("res://assets/diorama_props/%s.png" % prop_key)
	if png != null:
		return png
	return get_side_sprite(prop_key)
