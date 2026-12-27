class_name CaliforniaMapView
extends Control

# RAND McNALLY '94 / KND ILLUSTRATED CALIFORNIA COAST ROAD-TRIP ATLAS (1140 x 632)
# - Left (~536px): Aspect-preserved Nano Banana hand-painted California Coast Map (`ui_california_map.jpg`),
#   subtle glowing active-route path highlights, non-overlapping numbered landmark badges,
#   and bouncing painted wood-paneled Station Wagon (`side_wagon.png`)!
# - Right (~564px): Current Leg & Odometer Header, Route A vs Route B Highway Shield Cards,
#   Big Juicy Highway Launch Button, and Scenic California Pit-Stop Quick-Travel Bar!

signal close_requested()

const INK: Color = Color("#16110d")

# Normalized (u, v) landmark coordinates on res://assets/side_bg/ui_california_map.jpg
const UV_LA: Vector2 = Vector2(0.80, 0.84)
const UV_VASQ: Vector2 = Vector2(0.84, 0.69)
const UV_MORRO: Vector2 = Vector2(0.65, 0.66)
const UV_BIXBY: Vector2 = Vector2(0.50, 0.55)
const UV_SALINAS: Vector2 = Vector2(0.79, 0.50)
const UV_MONTEREY: Vector2 = Vector2(0.49, 0.39)
const UV_GG: Vector2 = Vector2(0.34, 0.29)
const UV_LOST: Vector2 = Vector2(0.22, 0.22)
const UV_REDWOOD: Vector2 = Vector2(0.16, 0.14)

var _anim_t: float = 0.0
var _redraw_accum: float = 0.0

var _map_canvas: _CaliforniaAtlasCanvas
var _leg_title_lbl: Label
var _odometer_lbl: Label
var _itinerary_lbl: Label
var _route_cards_row: HBoxContainer
var _radio_row: HBoxContainer
var _launch_btn: Button

class _CaliforniaAtlasCanvas extends Control:
	var owner_view: CaliforniaMapView = null

	func _uv_pt(map_rect: Rect2, uv: Vector2) -> Vector2:
		return map_rect.position + Vector2(map_rect.size.x * uv.x, map_rect.size.y * uv.y)

	func _uv_array_to_pts(map_rect: Rect2, uvs: Array) -> Array[Vector2]:
		var out: Array[Vector2] = []
		for raw_uv in uvs:
			var uv: Vector2 = raw_uv as Vector2
			out.append(_uv_pt(map_rect, uv))
		return out

	func _draw_dashed_path(pts: Array[Vector2], col: Color, lw: float, dash: float, gap: float, phase: float = 0.0) -> void:
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var diff: Vector2 = b - a
			var seg_len: float = diff.length()
			if seg_len <= 0.5:
				continue
			var dir: Vector2 = diff / seg_len
			var period: float = dash + gap
			var d: float = -fmod(phase, period)
			while d < seg_len:
				var s0: float = maxf(0.0, d)
				var s1: float = minf(seg_len, d + dash)
				if s1 > s0 + 0.5:
					draw_line(a + dir * s0, a + dir * s1, col, lw)
				d += period

	func _draw_solid_path(pts: Array[Vector2], col: Color, lw: float) -> void:
		var packed := PackedVector2Array()
		for p in pts:
			packed.append(p)
		if packed.size() >= 2:
			draw_polyline(packed, col, lw, true)

	func _draw_pin_badge(map_rect: Rect2, pin_pos: Vector2, num_txt: String, label_txt: String, offset: Vector2, col: Color, is_active: bool) -> void:
		var font: Font = ThemeDB.fallback_font
		var fsize: int = 10
		var t_sz: Vector2 = font.get_string_size(label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var pill_w: float = t_sz.x + 14.0
		var pill_h: float = 19.0

		var raw_center: Vector2 = pin_pos + offset
		var min_cx: float = map_rect.position.x + pill_w * 0.5 + 5.0
		var max_cx: float = map_rect.end.x - pill_w * 0.5 - 5.0
		var min_cy: float = map_rect.position.y + pill_h * 0.5 + 5.0
		var max_cy: float = map_rect.end.y - pill_h * 0.5 - 5.0
		var pill_center := Vector2(
			clampf(raw_center.x, min_cx, max_cx),
			clampf(raw_center.y, min_cy, max_cy)
		)
		var pill_rect := Rect2(pill_center.x - pill_w * 0.5, pill_center.y - pill_h * 0.5, pill_w, pill_h)

		# Crisp thin pointer line from pin jewel to pill edge
		draw_line(pin_pos, pill_center, Color(0.09, 0.07, 0.05, 0.62), 1.6)

		# Numbered milestone pin jewel on road
		var pin_r: float = 8.5 if is_active else 7.5
		draw_circle(pin_pos + Vector2(1.0, 1.5), pin_r, Color(0.05, 0.04, 0.03, 0.42))
		draw_circle(pin_pos, pin_r, INK)
		draw_circle(pin_pos, pin_r - 2.0, col)
		var n_sz: Vector2 = font.get_string_size(num_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 9)
		draw_string(font, Vector2(pin_pos.x - n_sz.x * 0.5, pin_pos.y + 3.2), num_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, INK)

		# Clean rounded label pill (zero polygons!)
		var sh_sb := StyleBoxFlat.new()
		sh_sb.bg_color = Color(0.05, 0.04, 0.03, 0.40)
		sh_sb.set_corner_radius_all(6)
		draw_style_box(sh_sb, Rect2(pill_rect.position + Vector2(2.0, 2.0), pill_rect.size))

		var pill_sb := StyleBoxFlat.new()
		pill_sb.bg_color = Color(0.11, 0.09, 0.07, 0.88) if not is_active else col
		pill_sb.border_color = col if not is_active else INK
		pill_sb.set_border_width_all(2)
		pill_sb.set_corner_radius_all(6)
		draw_style_box(pill_sb, pill_rect)

		var txt_col: Color = col if not is_active else INK
		var tx: float = pill_rect.position.x + (pill_rect.size.x - t_sz.x) * 0.5
		var ty: float = pill_rect.position.y + (pill_rect.size.y + t_sz.y * 0.68) * 0.5
		draw_string(font, Vector2(tx, ty), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, txt_col)

	func _draw_station_wagon_marker(pos: Vector2, t: float) -> void:
		var wagon_tex: Texture2D = PropSpriteLoader.get_side_sprite("side_wagon")
		if wagon_tex == null:
			draw_circle(pos, 10.0, Color("#ffd23f"))
			return

		var tw: float = maxf(1.0, float(wagon_tex.get_width()))
		var th: float = maxf(1.0, float(wagon_tex.get_height()))
		var target_w: float = 62.0
		var target_h: float = target_w * (th / tw)
		var bob: float = sin(t * 6.2) * 2.6

		# Soft ground shadow & warm beacon halo ring at current milestone stop
		var glow_sb := StyleBoxFlat.new()
		glow_sb.bg_color = Color(1.0, 0.85, 0.25, 0.28)
		glow_sb.border_color = Color(1.0, 0.90, 0.35, 0.85)
		glow_sb.set_border_width_all(2)
		glow_sb.set_corner_radius_all(14)
		draw_style_box(glow_sb, Rect2(pos.x - 25.0, pos.y - 7.0, 50.0, 14.0))

		var sh_sb := StyleBoxFlat.new()
		sh_sb.bg_color = Color(0.04, 0.03, 0.02, 0.42)
		sh_sb.set_corner_radius_all(10)
		draw_style_box(sh_sb, Rect2(pos.x - 23.0, pos.y - 5.0, 46.0, 10.0))

		var w_center: Vector2 = pos + Vector2(0.0, -target_h * 0.42 + bob)
		var w_rect := Rect2(w_center.x - target_w * 0.5, w_center.y - target_h * 0.5, target_w, target_h)
		draw_texture_rect(wagon_tex, w_rect, false)

	func _draw() -> void:
		var t: float = owner_view._anim_t if owner_view != null else 0.0
		var outer_r := Rect2(Vector2.ZERO, size)

		# Dark-ink atlas mat behind aspect-preserved 1:1 painted map
		var mat_sb := StyleBoxFlat.new()
		mat_sb.bg_color = Color("#241b15")
		mat_sb.border_color = INK
		mat_sb.set_border_width_all(3)
		mat_sb.set_corner_radius_all(8)
		draw_style_box(mat_sb, outer_r)

		var pad: float = 8.0
		var avail := Rect2(pad, pad, maxf(32.0, size.x - pad * 2.0), maxf(32.0, size.y - pad * 2.0))
		var map_tex: Texture2D = PropSpriteLoader.get_side_bg("ui_california_map")

		var map_w: float = minf(avail.size.x, avail.size.y)
		var map_h: float = map_w
		if map_tex != null:
			var tw: float = maxf(1.0, float(map_tex.get_width()))
			var th: float = maxf(1.0, float(map_tex.get_height()))
			var fit: float = minf(avail.size.x / tw, avail.size.y / th)
			map_w = tw * fit
			map_h = th * fit

		var map_rect := Rect2(
			avail.position.x + (avail.size.x - map_w) * 0.5,
			avail.position.y + (avail.size.y - map_h) * 0.5,
			map_w,
			map_h
		)

		if map_tex != null:
			draw_texture_rect(map_tex, map_rect, false)
		else:
			draw_rect(map_rect, Color("#2b83ba"), true)

		# Route waypoints following the painted coastal (CA-1) & inland (US-101) roads
		var leg_uv_routes: Array = [
			{
				"A": [UV_LA, Vector2(0.67, 0.78), Vector2(0.64, 0.72), UV_MORRO],
				"B": [UV_LA, Vector2(0.82, 0.77), UV_VASQ, Vector2(0.77, 0.65), UV_MORRO]
			},
			{
				"A": [UV_MORRO, Vector2(0.58, 0.63), UV_BIXBY, Vector2(0.43, 0.49), Vector2(0.54, 0.42), UV_MONTEREY],
				"B": [UV_MORRO, Vector2(0.78, 0.61), UV_SALINAS, Vector2(0.75, 0.41), Vector2(0.62, 0.38), UV_MONTEREY]
			},
			{
				"A": [UV_MONTEREY, Vector2(0.43, 0.35), UV_GG, Vector2(0.25, 0.23), UV_REDWOOD],
				"B": [UV_MONTEREY, Vector2(0.43, 0.35), UV_GG, UV_LOST, UV_REDWOOD]
			}
		]

		var cur_leg: int = clampi(GameState.current_leg_index, 0, 2)
		var sel_br: String = GameState.selected_route_branch

		for li in range(leg_uv_routes.size()):
			var rdict: Dictionary = leg_uv_routes[li]
			var raw_a: Array = rdict["A"]
			var raw_b: Array = rdict["B"]
			var path_a: Array[Vector2] = _uv_array_to_pts(map_rect, raw_a)
			var path_b: Array[Vector2] = _uv_array_to_pts(map_rect, raw_b)

			if li < cur_leg:
				# Completed leg: subtle translucent emerald glow
				_draw_solid_path(path_a, Color(0.18, 0.85, 0.70, 0.38), 6.5)
				_draw_solid_path(path_a, Color(0.40, 1.0, 0.82, 0.80), 2.4)
			elif li == cur_leg:
				var active_path: Array[Vector2] = path_a if sel_br == "A" else path_b
				var alt_path: Array[Vector2] = path_b if sel_br == "A" else path_a
				_draw_dashed_path(alt_path, Color(1.0, 0.96, 0.86, 0.34), 2.0, 6.0, 6.0, 0.0)
				# Subtle glowing active highway highlight + animated dashes
				_draw_solid_path(active_path, Color(1.0, 0.84, 0.22, 0.36), 9.0)
				_draw_dashed_path(active_path, Color(1.0, 0.97, 0.78, 0.92), 3.0, 9.0, 6.0, -t * 32.0)
			else:
				_draw_dashed_path(path_a, Color(1.0, 0.96, 0.86, 0.30), 2.0, 6.0, 6.0, 0.0)

		# Milestone Pin Coordinates
		var p_la: Vector2 = _uv_pt(map_rect, UV_LA)
		var p_vasq: Vector2 = _uv_pt(map_rect, UV_VASQ)
		var p_malibu: Vector2 = _uv_pt(map_rect, Vector2(0.67, 0.78))
		var p_morro: Vector2 = _uv_pt(map_rect, UV_MORRO)
		var p_bixby: Vector2 = _uv_pt(map_rect, UV_BIXBY)
		var p_salinas: Vector2 = _uv_pt(map_rect, UV_SALINAS)
		var p_monterey: Vector2 = _uv_pt(map_rect, UV_MONTEREY)
		var p_gg: Vector2 = _uv_pt(map_rect, UV_GG)
		var p_lost: Vector2 = _uv_pt(map_rect, UV_LOST)
		var p_redwood: Vector2 = _uv_pt(map_rect, UV_REDWOOD)

		# Determine current Station Wagon stop
		var wagon_pos: Vector2 = p_la
		match GameState.current_hub:
			"gas_station":
				wagon_pos = p_morro
			"bixby":
				wagon_pos = p_bixby
			"diner":
				wagon_pos = p_monterey
			"redwood_outpost":
				wagon_pos = p_redwood
			_:
				if cur_leg == 1:
					wagon_pos = p_morro
				elif cur_leg >= 2:
					wagon_pos = p_monterey
				else:
					wagon_pos = p_la

		# Crisp numbered milestone pins & pills placed in open water / empty hills
		# so painted Golden Gate, Bixby Bridge, Drive-Thru Redwood, Diner, Gas Mart & Ferris Wheel stay 100% clear!
		var leg1_mid_pos: Vector2 = p_malibu if sel_br == "A" else p_vasq
		var leg1_mid_txt: String = "MALIBU PCH" if sel_br == "A" else "VASQUEZ ROCKS"
		var leg1_mid_off: Vector2 = Vector2(-128.0, 32.0) if sel_br == "A" else Vector2(-6.0, -40.0)

		var leg2_mid_pos: Vector2 = p_bixby if sel_br == "A" else p_salinas
		var leg2_mid_txt: String = "BIXBY BRIDGE (260)" if sel_br == "A" else "SALINAS VALLEY"
		var leg2_mid_off: Vector2 = Vector2(-146.0, 2.0) if sel_br == "A" else Vector2(18.0, -34.0)

		var pins: Array = [
			[p_la, "1", "LA • SANTA MONICA", Vector2(-114.0, 42.0), Color("#ffd23f"), wagon_pos.distance_to(p_la) < 4.0],
			[leg1_mid_pos, "2", leg1_mid_txt, leg1_mid_off, Color("#ff9f1c"), false],
			[p_morro, "3", "MORRO 99¢ MART (195)", Vector2(-174.0, 6.0), Color("#ff9f1c"), wagon_pos.distance_to(p_morro) < 4.0],
			[leg2_mid_pos, "4", leg2_mid_txt, leg2_mid_off, Color("#4cc9f0"), wagon_pos.distance_to(p_bixby) < 4.0],
			[p_monterey, "5", "MONTEREY DINER (345)", Vector2(118.0, -8.0), Color("#52e068"), wagon_pos.distance_to(p_monterey) < 4.0],
			[p_gg if sel_br == "A" or cur_leg != 2 else p_lost, "6", "GOLDEN GATE (420)" if (sel_br == "A" or cur_leg != 2) else "LOST COAST CLIFFS", Vector2(118.0, -12.0), Color("#ff7b29"), false],
			[p_redwood, "7", "GIANT REDWOODS (615)", Vector2(154.0, -18.0), Color("#ff477e"), wagon_pos.distance_to(p_redwood) < 4.0]
		]

		for raw_pin in pins:
			var p_entry: Array = raw_pin
			var p_pos: Vector2 = p_entry[0] as Vector2
			var p_num: String = str(p_entry[1])
			var p_txt: String = str(p_entry[2])
			var l_off: Vector2 = p_entry[3] as Vector2
			var p_col: Color = p_entry[4] as Color
			var is_here: bool = bool(p_entry[5])
			_draw_pin_badge(map_rect, p_pos, p_num, p_txt, l_off, p_col, is_here)

		# Live painted wood-paneled Station Wagon marker!
		_draw_station_wagon_marker(wagon_pos, t)

		# Clean dark-ink border frame around the painted California map
		draw_rect(map_rect, INK, false, 3.5)
		draw_rect(map_rect.grow(-2.0), Color(1.0, 0.95, 0.82, 0.28), false, 1.0)

func _ready() -> void:
	custom_minimum_size = Vector2(1140, 632)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_build_ui()
	_refresh_planner()

func _process(delta: float) -> void:
	_anim_t += delta
	_redraw_accum += delta
	if _redraw_accum >= (1.0 / 30.0):
		_redraw_accum = 0.0
		if _map_canvas != null:
			_map_canvas.queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	# Vintage 1990s Rand McNally Road-Atlas Cream & Navy/Red Jacket Frame
	draw_rect(r, Color("#1d3557"), true)
	draw_rect(Rect2(6.0, 6.0, size.x - 12.0, size.y - 12.0), Color("#f5ebd2"), true)
	draw_rect(Rect2(6.0, 6.0, size.x - 12.0, size.y - 12.0), Color("#e63946"), false, 2.5)
	draw_rect(r, INK, false, 4.0)

func _make_style(bg: Color, border: Color = INK, bw: int = 3, radius: int = 8, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb

func _make_btn(txt: String, bg: Color = Color("#ffd23f"), fg: Color = INK, fsize: int = 13, pad_h: int = 10, pad_v: int = 6) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_stylebox_override("normal", _make_style(bg, INK, 3, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.12), INK, 3, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.10), INK, 3, 8, pad_h, pad_v))
	return b

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	margin.add_child(root_v)

	# 1. TOP RAND McNALLY ATLAS BANNER
	var top_panel := PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", _make_style(Color("#1d3557"), INK, 3, 8, 12, 6))
	root_v.add_child(top_panel)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 10)
	top_panel.add_child(top_h)

	var atlas_tag := PanelContainer.new()
	atlas_tag.add_theme_stylebox_override("panel", _make_style(Color("#e63946"), INK, 2, 5, 8, 2))
	top_h.add_child(atlas_tag)
	var tag_l := Label.new()
	tag_l.text = "1994 EDITION"
	tag_l.add_theme_color_override("font_color", Color.WHITE)
	tag_l.add_theme_font_size_override("font_size", 11)
	atlas_tag.add_child(tag_l)

	var title_l := Label.new()
	title_l.text = "🗺️ CALIFORNIA COAST ROAD-TRIP ATLAS — LOS ANGELES TO HUMBOLDT REDWOODS"
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_l.add_theme_color_override("font_color", Color("#ffd23f"))
	title_l.add_theme_font_size_override("font_size", 16)
	top_h.add_child(title_l)

	var close_btn := _make_btn("✕ FOLD MAP [ESC]", Color("#ff595e"), Color.WHITE, 13, 10, 4)
	close_btn.pressed.connect(func(): close_requested.emit())
	top_h.add_child(close_btn)

	# 2. MAIN SPLIT: LEFT PAINTED CALIFORNIA MAP (536 x 548 -> ~520x520 1:1 Frame) + RIGHT ROUTE PLANNER
	var split_h := HBoxContainer.new()
	split_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split_h.add_theme_constant_override("separation", 12)
	root_v.add_child(split_h)

	_map_canvas = _CaliforniaAtlasCanvas.new()
	_map_canvas.owner_view = self
	_map_canvas.custom_minimum_size = Vector2(536, 548)
	split_h.add_child(_map_canvas)

	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 8)
	split_h.add_child(right_v)

	# A. Current Leg & Odometer Header Card
	var leg_card := PanelContainer.new()
	leg_card.add_theme_stylebox_override("panel", _make_style(Color("#241b15"), INK, 3, 8, 12, 8))
	right_v.add_child(leg_card)

	var leg_v := VBoxContainer.new()
	leg_v.add_theme_constant_override("separation", 3)
	leg_card.add_child(leg_v)

	var leg_top := HBoxContainer.new()
	leg_top.add_theme_constant_override("separation", 8)
	leg_v.add_child(leg_top)

	_leg_title_lbl = Label.new()
	_leg_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_leg_title_lbl.clip_text = true
	_leg_title_lbl.add_theme_color_override("font_color", Color("#ffd23f"))
	_leg_title_lbl.add_theme_font_size_override("font_size", 15)
	leg_top.add_child(_leg_title_lbl)

	var odo_pill := PanelContainer.new()
	odo_pill.add_theme_stylebox_override("panel", _make_style(Color("#52e068"), INK, 2, 5, 8, 2))
	leg_top.add_child(odo_pill)
	_odometer_lbl = Label.new()
	_odometer_lbl.add_theme_color_override("font_color", INK)
	_odometer_lbl.add_theme_font_size_override("font_size", 12)
	odo_pill.add_child(_odometer_lbl)

	_itinerary_lbl = Label.new()
	_itinerary_lbl.clip_text = true
	_itinerary_lbl.add_theme_color_override("font_color", Color("#d8cfc0"))
	_itinerary_lbl.add_theme_font_size_override("font_size", 11)
	leg_v.add_child(_itinerary_lbl)

	# B. Choose Your Route Branch (Route A vs Route B Highway Shield Cards!)
	var br_lbl := Label.new()
	br_lbl.text = "CHOOSE YOUR CALIFORNIA HIGHWAY CORRIDOR (CLICK SHIELD TO PLOT ROUTE):"
	br_lbl.add_theme_color_override("font_color", INK)
	br_lbl.add_theme_font_size_override("font_size", 12)
	right_v.add_child(br_lbl)

	_route_cards_row = HBoxContainer.new()
	_route_cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_route_cards_row.add_theme_constant_override("separation", 10)
	right_v.add_child(_route_cards_row)

	# C. Dashboard Car Radio Mixtape Quick-Picker
	_radio_row = HBoxContainer.new()
	_radio_row.add_theme_constant_override("separation", 6)
	right_v.add_child(_radio_row)

	# D. Big Juicy Highway Launch Button!
	_launch_btn = _make_btn("🚗 HIT THE HIGHWAY!", Color("#e63946"), Color.WHITE, 17, 14, 10)
	_launch_btn.custom_minimum_size = Vector2(0, 52)
	_launch_btn.pressed.connect(func():
		AudioSynth.play_horn(true)
		close_requested.emit()
		SceneManager.goto_room("highway_leg", "default")
	)
	right_v.add_child(_launch_btn)

	# E. Scenic California Pit-Stop Quick-Travel Bar!
	var stops_panel := PanelContainer.new()
	stops_panel.add_theme_stylebox_override("panel", _make_style(Color("#ebe0c5"), INK, 3, 8, 10, 7))
	right_v.add_child(stops_panel)

	var stops_v := VBoxContainer.new()
	stops_v.add_theme_constant_override("separation", 5)
	stops_panel.add_child(stops_v)

	var stops_head := Label.new()
	stops_head.text = "🧭 VISIT WALKABLE CALIFORNIA COAST PIT STOPS & LANDMARKS:"
	stops_head.add_theme_color_override("font_color", INK)
	stops_head.add_theme_font_size_override("font_size", 11)
	stops_v.add_child(stops_head)

	var stops_grid := GridContainer.new()
	stops_grid.columns = 3
	stops_grid.add_theme_constant_override("h_separation", 6)
	stops_grid.add_theme_constant_override("v_separation", 6)
	stops_v.add_child(stops_grid)

	var pit_stops: Array = [
		["🏠 LA Bedroom & House", "home", "kid_bedroom", "default", Color("#ffd23f")],
		["🌳 LA Home & Treehouse", "home", "home_yard", "from_front_door", Color("#95d5b2")],
		["⛽ Morro Bay 99¢ Mart", "gas_station", "gas_station_lot", "default", Color("#ff9f1c")],
		["🌉 Big Sur Bixby Vista", "bixby", "bixby_overlook", "default", Color("#4cc9f0")],
		["🍔 Monterey Chrome Diner", "diner", "diner_lot", "default", Color("#ff758f")],
		["🌲 Humboldt Redwood Post", "redwood_outpost", "redwood_outpost", "default", Color("#52e068")]
	]
	for entry in pit_stops:
		var s_arr: Array = entry
		var s_label: String = str(s_arr[0])
		var s_hub: String = str(s_arr[1])
		var s_room: String = str(s_arr[2])
		var s_spawn: String = str(s_arr[3])
		var s_col: Color = s_arr[4] as Color

		var sb := _make_btn(s_label, s_col, INK, 11, 6, 5)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.pressed.connect(func():
			GameState.reset_hub_timer(s_hub)
			AudioSynth.play_horn(false)
			close_requested.emit()
			SceneManager.goto_room(s_room, s_spawn)
		)
		stops_grid.add_child(sb)

func _clear_children(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()

func _refresh_planner() -> void:
	var leg_idx: int = clampi(GameState.current_leg_index, 0, GameState.CALIFORNIA_LEGS.size() - 1)
	var leg: Dictionary = GameState.CALIFORNIA_LEGS[leg_idx]

	_leg_title_lbl.text = str(leg["title"])
	var odo_miles: int = maxi(GameState.total_miles_driven, int(leg["miles_start"]))
	_odometer_lbl.text = "MILE %d / 615 MI" % odo_miles

	var lms: Array = leg["landmarks"]
	var lm_strs := PackedStringArray()
	for lm in lms:
		lm_strs.append(str(lm))
	_itinerary_lbl.text = "LANDMARKS: " + "  ──▶  ".join(lm_strs)

	# Rebuild Route A & Route B Highway Shield Cards
	_clear_children(_route_cards_row)
	var br_a: Dictionary = leg["branch_A"]
	var br_b: Dictionary = leg["branch_B"]
	_build_route_shield_card("A", br_a, Color("#2a9d8f"))
	_build_route_shield_card("B", br_b, Color("#3a86ff"))

	# Rebuild Radio Strip
	_clear_children(_radio_row)
	var rad_lbl := Label.new()
	rad_lbl.text = "📻 DASHBOARD TAPE:"
	rad_lbl.add_theme_color_override("font_color", INK)
	rad_lbl.add_theme_font_size_override("font_size", 11)
	_radio_row.add_child(rad_lbl)

	for rad_id in ["surf_spy", "skate_punk", "synth_cruise"]:
		var r_info: Dictionary = GameState.CAR_RADIOS[rad_id]
		var is_rad: bool = (GameState.car_radio_id == rad_id)
		var r_col: Color = r_info["color"] as Color
		var rb := _make_btn(
			("★ " if is_rad else "") + str(r_info["name"]),
			r_col if is_rad else Color("#dfd6c0"),
			INK, 11, 8, 3
		)
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.tooltip_text = str(r_info["desc"])
		rb.pressed.connect(func():
			GameState.car_radio_id = rad_id
			GameState.stats_changed.emit()
			AudioSynth.play_reload(false)
			_refresh_planner()
		)
		_radio_row.add_child(rb)

	var active_br: Dictionary = br_a if GameState.selected_route_branch == "A" else br_b
	_launch_btn.text = "🚗 HIT THE HIGHWAY! (LAUNCH LEG %d VIA %s ▶)" % [
		leg_idx + 1, str(active_br["code"])
	]
	if _map_canvas != null:
		_map_canvas.queue_redraw()

func _curve_rating_text(mult: float) -> String:
	if mult >= 1.32:
		return "HAIRPIN CLIFFS (%.2fx)" % mult
	elif mult >= 1.12:
		return "SCENIC SWEEPERS (%.2fx)" % mult
	return "FAST EXPRESSWAY (%.2fx)" % mult

func _build_route_shield_card(branch_key: String, b_data: Dictionary, shield_col: Color) -> void:
	var is_sel: bool = (GameState.selected_route_branch == branch_key)
	var card_bg: Color = Color("#fff4c2") if is_sel else Color("#faf4e4")
	var border_col: Color = Color("#e63946") if is_sel else INK
	var bw: int = 4 if is_sel else 2

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_style(card_bg, border_col, bw, 10, 10, 8))
	_route_cards_row.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	card.add_child(v)

	# Highway Shield Header Row
	var shield_row := HBoxContainer.new()
	shield_row.add_theme_constant_override("separation", 6)
	v.add_child(shield_row)

	var shield_badge := PanelContainer.new()
	shield_badge.add_theme_stylebox_override("panel", _make_style(shield_col, INK, 2, 6, 8, 3))
	shield_row.add_child(shield_badge)
	var code_l := Label.new()
	code_l.text = "ROUTE %s • %s" % [branch_key, str(b_data["code"])]
	code_l.add_theme_color_override("font_color", Color.WHITE)
	code_l.add_theme_font_size_override("font_size", 11)
	shield_badge.add_child(code_l)

	if is_sel:
		var sel_tag := PanelContainer.new()
		sel_tag.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 2, 5, 6, 2))
		shield_row.add_child(sel_tag)
		var sl := Label.new()
		sl.text = "★ PLOTTED"
		sl.add_theme_color_override("font_color", INK)
		sl.add_theme_font_size_override("font_size", 10)
		sel_tag.add_child(sl)

	var name_l := Label.new()
	name_l.text = str(b_data["name"])
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.add_theme_color_override("font_color", INK)
	name_l.add_theme_font_size_override("font_size", 13)
	v.add_child(name_l)

	var desc_l := Label.new()
	desc_l.text = str(b_data["desc"])
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_l.add_theme_color_override("font_color", Color("#4a3828"))
	desc_l.add_theme_font_size_override("font_size", 11)
	v.add_child(desc_l)

	var curve_l := Label.new()
	curve_l.text = "🛣️ ROAD CURVES: " + _curve_rating_text(float(b_data["curve_mult"]))
	curve_l.add_theme_color_override("font_color", Color("#1d4e89"))
	curve_l.add_theme_font_size_override("font_size", 10)
	v.add_child(curve_l)

	var bonus_box := PanelContainer.new()
	bonus_box.add_theme_stylebox_override("panel", _make_style(Color("#d8f3dc"), INK, 2, 6, 7, 4))
	v.add_child(bonus_box)
	var bonus_l := Label.new()
	bonus_l.text = "★ " + str(b_data["bonus"])
	bonus_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bonus_l.add_theme_color_override("font_color", Color("#155d27"))
	bonus_l.add_theme_font_size_override("font_size", 11)
	bonus_box.add_child(bonus_l)

	var pick_btn := _make_btn(
		"✓ ACTIVE HIGHWAY ROUTE" if is_sel else ("PLOT ROUTE " + branch_key),
		Color("#ffd23f") if is_sel else Color("#e2d8c0"),
		INK, 12, 8, 4
	)
	pick_btn.pressed.connect(func():
		GameState.selected_route_branch = branch_key
		AudioSynth.play_reload(false)
		_refresh_planner()
	)
	v.add_child(pick_btn)
