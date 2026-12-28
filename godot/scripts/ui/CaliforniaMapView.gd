class_name CaliforniaMapView
extends Control

# CALIFORNIA COAST ROAD-TRIP ATLAS — Focused Dark-Walnut Planner (1120 x 624)
# - Left (536px): Hand-painted California Coast Map with ONLY 4 clean warm-gold milestone pins + bouncing Station Wagon!
# - Right (532px): Leg Header + 2 Clickable Route Corridor Cards (CA-1 vs US-101) + ONE Primary Gold `DRIVE` CTA!
# - Removed redundant cassette radio buttons, removed 6 rainbow cheat-teleport buttons, and eliminated glaring white fills.

signal close_requested()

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
var _route_cards_col: VBoxContainer
var _launch_btn: Button

class _CaliforniaAtlasCanvas extends Control:
	var owner_view: CaliforniaMapView = null

	func _uv_pt(map_rect: Rect2, uv: Vector2) -> Vector2:
		return map_rect.position + Vector2(map_rect.size.x * uv.x, map_rect.size.y * uv.y)

	func _uv_array_to_pts(map_rect: Rect2, uvs: Array) -> Array[Vector2]:
		var out: Array[Vector2] = []
		for raw_uv in uvs:
			out.append(_uv_pt(map_rect, raw_uv as Vector2))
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

	func _draw_pin_badge(map_rect: Rect2, pin_pos: Vector2, num_txt: String, label_txt: String, offset: Vector2, is_active: bool) -> void:
		var font: Font = UITheme.font_bold()
		var fsize: int = 11
		var t_sz: Vector2 = font.get_string_size(label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var pill_w: float = t_sz.x + 16.0
		var pill_h: float = 22.0

		var raw_center: Vector2 = pin_pos + offset
		var pill_center := Vector2(
			clampf(raw_center.x, map_rect.position.x + pill_w * 0.5 + 6.0, map_rect.end.x - pill_w * 0.5 - 6.0),
			clampf(raw_center.y, map_rect.position.y + pill_h * 0.5 + 6.0, map_rect.end.y - pill_h * 0.5 - 6.0)
		)
		var pill_rect := Rect2(pill_center.x - pill_w * 0.5, pill_center.y - pill_h * 0.5, pill_w, pill_h)

		draw_line(pin_pos, pill_center, Color(0.08, 0.06, 0.05, 0.72), 1.8)

		var pin_r: float = 9.0 if is_active else 7.5
		var pin_fill: Color = UITheme.ACCENT_GOLD if is_active else Color("#e6dcc8")
		draw_circle(pin_pos, pin_r, UITheme.BORDER_DARK)
		draw_circle(pin_pos, pin_r - 2.0, pin_fill)
		var n_sz: Vector2 = font.get_string_size(num_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
		draw_string(font, Vector2(pin_pos.x - n_sz.x * 0.5, pin_pos.y + 3.5), num_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UITheme.TXT_DARK_INK)

		var bg_c: Color = UITheme.ACCENT_GOLD if is_active else Color(0.11, 0.09, 0.075, 0.92)
		var br_c: Color = UITheme.BORDER_DARK if is_active else UITheme.BORDER_SUBTLE
		var fg_c: Color = UITheme.TXT_DARK_INK if is_active else UITheme.TXT_PRIMARY
		draw_style_box(UITheme.make_box(bg_c, br_c, 2, 6, 0, 0), pill_rect)

		var tx: float = pill_rect.position.x + (pill_rect.size.x - t_sz.x) * 0.5
		var ty: float = pill_rect.position.y + (pill_rect.size.y + font.get_ascent(fsize) - font.get_descent(fsize)) * 0.5
		draw_string(font, Vector2(tx, ty), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, fg_c)

	func _draw_station_wagon_marker(pos: Vector2, t: float) -> void:
		var wagon_tex: Texture2D = PropSpriteLoader.get_side_sprite("side_wagon")
		if wagon_tex == null:
			draw_circle(pos, 10.0, UITheme.ACCENT_GOLD)
			return
		var tw: float = maxf(1.0, float(wagon_tex.get_width()))
		var th: float = maxf(1.0, float(wagon_tex.get_height()))
		var target_w: float = 64.0
		var target_h: float = target_w * (th / tw)
		var bob: float = sin(t * 5.5) * 2.2

		draw_style_box(
			UITheme.make_box(Color(0.88, 0.66, 0.24, 0.28), UITheme.ACCENT_GOLD, 2, 12, 0, 0),
			Rect2(pos.x - 24.0, pos.y - 6.0, 48.0, 12.0)
		)
		var w_center: Vector2 = pos + Vector2(0.0, -target_h * 0.42 + bob)
		draw_texture_rect(wagon_tex, Rect2(w_center.x - target_w * 0.5, w_center.y - target_h * 0.5, target_w, target_h), false)

	func _draw() -> void:
		var t: float = owner_view._anim_t if owner_view != null else 0.0
		draw_style_box(UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 2, 10, 0, 0), Rect2(Vector2.ZERO, size))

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
			var path_a: Array[Vector2] = _uv_array_to_pts(map_rect, rdict["A"])
			var path_b: Array[Vector2] = _uv_array_to_pts(map_rect, rdict["B"])

			if li < cur_leg:
				_draw_solid_path(path_a, Color(0.36, 0.72, 0.45, 0.75), 3.0)
			elif li == cur_leg:
				var active_path: Array[Vector2] = path_a if sel_br == "A" else path_b
				var alt_path: Array[Vector2] = path_b if sel_br == "A" else path_a
				_draw_dashed_path(alt_path, Color(0.95, 0.90, 0.80, 0.34), 2.0, 6.0, 6.0, 0.0)
				_draw_solid_path(active_path, Color(0.88, 0.66, 0.24, 0.40), 8.0)
				_draw_dashed_path(active_path, Color(1.0, 0.95, 0.75, 0.95), 3.0, 9.0, 6.0, -t * 28.0)
			else:
				_draw_dashed_path(path_a, Color(0.95, 0.90, 0.80, 0.26), 2.0, 6.0, 6.0, 0.0)

		var p_la: Vector2 = _uv_pt(map_rect, UV_LA)
		var p_morro: Vector2 = _uv_pt(map_rect, UV_MORRO)
		var p_bixby: Vector2 = _uv_pt(map_rect, UV_BIXBY)
		var p_monterey: Vector2 = _uv_pt(map_rect, UV_MONTEREY)
		var p_redwood: Vector2 = _uv_pt(map_rect, UV_REDWOOD)

		var wagon_pos: Vector2 = p_la
		match GameState.current_hub:
			"gas_station": wagon_pos = p_morro
			"bixby": wagon_pos = p_bixby
			"diner": wagon_pos = p_monterey
			"redwood_outpost": wagon_pos = p_redwood
			_:
				wagon_pos = p_morro if cur_leg == 1 else (p_monterey if cur_leg >= 2 else p_la)

		# Only 4 calm, non-overlapping major milestone badges in uniform warm-walnut & gold!
		var pins: Array = [
			[p_la, "1", "LOS ANGELES (START)", Vector2(-118.0, 38.0), wagon_pos.distance_to(p_la) < 4.0],
			[p_morro, "2", "MORRO BAY (195 MI)", Vector2(-164.0, 6.0), wagon_pos.distance_to(p_morro) < 4.0],
			[p_monterey, "3", "MONTEREY (345 MI)", Vector2(124.0, -8.0), wagon_pos.distance_to(p_monterey) < 4.0 or wagon_pos.distance_to(p_bixby) < 4.0],
			[p_redwood, "4", "REDWOODS (615 MI)", Vector2(146.0, -14.0), wagon_pos.distance_to(p_redwood) < 4.0]
		]
		for raw_pin in pins:
			var pe: Array = raw_pin
			_draw_pin_badge(map_rect, pe[0] as Vector2, str(pe[1]), str(pe[2]), pe[3] as Vector2, bool(pe[4]))

		_draw_station_wagon_marker(wagon_pos, t)
		draw_rect(map_rect, UITheme.BORDER_DARK, false, 3.0)

func _ready() -> void:
	custom_minimum_size = Vector2(1120, 624)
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
	draw_style_box(UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_SUBTLE, 2, 12, 0, 0), Rect2(Vector2.ZERO, size))

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	# 1. CLEAN DARK HEADER
	var top_panel := PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 16, 10))
	root_v.add_child(top_panel)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	top_panel.add_child(top_h)

	var title_l := UITheme.style_label(Label.new(), 19, UITheme.TXT_PRIMARY, "title")
	title_l.text = "CALIFORNIA COAST ROAD-TRIP ATLAS"
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(title_l)

	_odometer_lbl = UITheme.style_label(Label.new(), 14, UITheme.ACCENT_SAGE, "bold")
	top_h.add_child(_odometer_lbl)

	var close_btn := UITheme.make_close_btn("CLOSE [ESC]")
	close_btn.pressed.connect(func(): close_requested.emit())
	top_h.add_child(close_btn)

	# 2. MAIN SPLIT: LEFT MAP (536px) + RIGHT FOCUSED CORRIDOR PICKER
	var split_h := HBoxContainer.new()
	split_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split_h.add_theme_constant_override("separation", 18)
	root_v.add_child(split_h)

	_map_canvas = _CaliforniaAtlasCanvas.new()
	_map_canvas.owner_view = self
	_map_canvas.custom_minimum_size = Vector2(536, 530)
	split_h.add_child(_map_canvas)

	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 12)
	split_h.add_child(right_v)

	# Current Leg Card
	var leg_card := PanelContainer.new()
	leg_card.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 16, 12))
	right_v.add_child(leg_card)

	var leg_v := VBoxContainer.new()
	leg_v.add_theme_constant_override("separation", 4)
	leg_card.add_child(leg_v)

	_leg_title_lbl = UITheme.style_label(Label.new(), 17, UITheme.ACCENT_GOLD, "bold")
	leg_v.add_child(_leg_title_lbl)

	_itinerary_lbl = UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	_itinerary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	leg_v.add_child(_itinerary_lbl)

	var choose_lbl := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "bold")
	choose_lbl.text = "SELECT HIGHWAY ROUTE FOR THIS LEG:"
	right_v.add_child(choose_lbl)

	# 2 Stacked Full-Width Clickable Route Corridor Cards (much easier to scan than narrow side-by-side columns!)
	_route_cards_col = VBoxContainer.new()
	_route_cards_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_route_cards_col.add_theme_constant_override("separation", 12)
	right_v.add_child(_route_cards_col)

	# Single Clear Primary Action Button
	_launch_btn = UITheme.make_primary_btn("DRIVE HIGHWAY LEG  ▶", 16, 20, 14)
	_launch_btn.custom_minimum_size = Vector2(0, 56)
	_launch_btn.pressed.connect(func():
		AudioSynth.play_horn(true)
		close_requested.emit()
		SceneManager.goto_room("highway_leg", "default")
	)
	right_v.add_child(_launch_btn)
	_launch_btn.call_deferred("grab_focus")

func _clear_children(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()

func _refresh_planner() -> void:
	var leg_idx: int = clampi(GameState.current_leg_index, 0, GameState.CALIFORNIA_LEGS.size() - 1)
	var leg: Dictionary = GameState.CALIFORNIA_LEGS[leg_idx]

	_leg_title_lbl.text = str(leg["title"])
	var odo_miles: int = maxi(GameState.total_miles_driven, int(leg["miles_start"]))
	_odometer_lbl.text = "MILE %d / 615" % odo_miles

	var lms: Array = leg["landmarks"]
	var lm_strs := PackedStringArray()
	for lm in lms:
		lm_strs.append(str(lm))
	_itinerary_lbl.text = "Stops:  " + "   ->   ".join(lm_strs)

	_clear_children(_route_cards_col)
	var br_a: Dictionary = leg["branch_A"]
	var br_b: Dictionary = leg["branch_B"]
	_build_route_card("A", br_a)
	_build_route_card("B", br_b)

	var active_br: Dictionary = br_a if GameState.selected_route_branch == "A" else br_b
	_launch_btn.text = "DRIVE LEG %d  —  %s  ▶" % [leg_idx + 1, str(active_br["code"])]
	if _map_canvas != null:
		_map_canvas.queue_redraw()

func _build_route_card(branch_key: String, b_data: Dictionary) -> void:
	var is_sel: bool = (GameState.selected_route_branch == branch_key)
	var card_bg: Color = UITheme.BG_CARD_SEL if is_sel else UITheme.BG_CARD
	var border_col: Color = UITheme.BORDER_GOLD if is_sel else UITheme.BORDER_SUBTLE
	var bw: int = 2 if is_sel else 1

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UITheme.make_box(card_bg, border_col, bw, 10, 16, 14))
	_route_cards_col.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)

	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 10)
	v.add_child(top_r)

	var code_pill := PanelContainer.new()
	code_pill.add_theme_stylebox_override("panel", UITheme.make_box(
		UITheme.ACCENT_GOLD if is_sel else Color("#332a23"),
		UITheme.BORDER_DARK if is_sel else UITheme.BORDER_SUBTLE,
		1, 5, 8, 3
	))
	top_r.add_child(code_pill)
	var code_l := UITheme.style_label(
		Label.new(), 12,
		UITheme.TXT_DARK_INK if is_sel else UITheme.TXT_PRIMARY,
		"bold"
	)
	code_l.text = str(b_data["code"])
	code_pill.add_child(code_l)

	var status_l := UITheme.style_label(
		Label.new(), 12,
		UITheme.ACCENT_GOLD if is_sel else UITheme.TXT_DIM,
		"bold"
	)
	status_l.text = "SELECTED" if is_sel else "CLICK TO SELECT"
	status_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top_r.add_child(status_l)

	var name_l := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	name_l.text = str(b_data["name"])
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(name_l)

	var desc_l := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	desc_l.text = str(b_data["desc"])
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(desc_l)

	var bonus_l := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_SAGE, "bold")
	bonus_l.text = "Route Perk:  " + str(b_data["bonus"])
	v.add_child(bonus_l)

	var click_overlay := Button.new()
	click_overlay.flat = true
	click_overlay.focus_mode = Control.FOCUS_ALL
	click_overlay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	click_overlay.modulate = Color(1, 1, 1, 0)
	card.add_child(click_overlay)
	click_overlay.pressed.connect(func():
		GameState.selected_route_branch = branch_key
		AudioSynth.play_reload(false)
		_refresh_planner()
	)
