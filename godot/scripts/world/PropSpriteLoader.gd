class_name PropSpriteLoader
extends RefCounted

# Fast runtime Side-View Backdrop & Side-Sprite Texture Cache for Godot 4.8!
# Checks res://assets/side_bg/*.jpg|png and res://assets/side_sprites/*.png|jpg directly from disk
# with zero import lag and lightweight miss-throttling so newly dropped Nano Banana art hot-loads cleanly.
# NEVER loads legacy top-down res://assets/props/obj_*.png stickers!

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

	# In exported Web (WASM) & standalone .exe builds, always load directly from the packed .pck ResourceLoader!
	if not OS.has_feature("editor") and ResourceLoader.exists(res_path):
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
			if res_path.begins_with("res://assets/side_sprites/"):
				_clean_trapped_chroma(img, false)
			elif res_path.begins_with("res://assets/ui_icons/") or (res_path.begins_with("res://assets/highway/") and res_path.ends_with(".png")):
				_clean_trapped_chroma(img, true)
			var tex := ImageTexture.create_from_image(img)
			_cache[res_path] = tex
			_miss_ticks.erase(res_path)
			return tex

	if ResourceLoader.exists(res_path):
		var res := load(res_path)
		if res is Texture2D:
			_cache[res_path] = res
			_miss_ticks.erase(res_path)
			return res

	_miss_ticks[res_path] = now
	return null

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

static func _clean_trapped_chroma(img: Image, strict_pink_safe: bool = false) -> void:
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.a > 0.01:
				if strict_pink_safe:
					if c.r > 0.80 and c.b > 0.76 and c.g < 0.25 and (c.r - c.g) > 0.58 and (c.b - c.g) > 0.54:
						img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
				else:
					if c.r > 0.72 and c.b > 0.68 and c.g < 0.34 and (c.r - c.g) > 0.44 and (c.b - c.g) > 0.40:
						img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
					elif c.r > 0.64 and c.b > 0.60 and c.g < 0.40 and (c.r - c.g) > 0.33 and (c.b - c.g) > 0.31:
						var lum := (c.r + c.b) * 0.32
						img.set_pixel(x, y, Color(lum, lum, lum, minf(c.a, c.g * 2.1)))
