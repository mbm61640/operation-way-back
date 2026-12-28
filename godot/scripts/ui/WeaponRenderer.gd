class_name WeaponRenderer
extends RefCounted

# Hand-Painted 1990s Cartoon Network / Codename: Kids Next Door 2x4 Armory Sprite Renderer!
# Zero procedural polygon art — renders 100% aspect-preserved Nano Banana painted weapon,
# payload, gadget, throwable, relic, and shop sprites loaded via PropSpriteLoader.

const INK: Color = Color("#16110d")

static func _draw_fitted_tex(ci: CanvasItem, tex: Texture2D, box: Rect2, tint: Color = Color.WHITE) -> void:
	if tex == null or box.size.x <= 1.0 or box.size.y <= 1.0:
		return
	var tw: float = maxf(1.0, float(tex.get_width()))
	var th: float = maxf(1.0, float(tex.get_height()))
	var fit: float = minf(box.size.x / tw, box.size.y / th)
	var draw_sz := Vector2(tw * fit, th * fit)
	var draw_pos := box.position + (box.size - draw_sz) * 0.5
	ci.draw_texture_rect(tex, Rect2(draw_pos, draw_sz), false, tint)

static func _draw_dashed(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, lw: float = 2.0, dash: float = 6.0, gap: float = 4.0) -> void:
	var diff: Vector2 = b - a
	var total: float = diff.length()
	if total <= 0.5:
		return
	var dir: Vector2 = diff / total
	var dist: float = 0.0
	while dist < total:
		var seg_end: float = minf(total, dist + dash)
		ci.draw_line(a + dir * dist, a + dir * seg_end, col, lw)
		dist += dash + gap

static func _make_socket_box(bg: Color, border: Color, bw: int = 2, radius: int = 7) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	return sb

static func _draw_tag_pill(ci: CanvasItem, rect: Rect2, label_txt: String, bg: Color, border: Color, fg: Color, fsize: int = 10) -> void:
	var sb := _make_socket_box(bg, border, 2, 5)
	ci.draw_style_box(sb, rect)
	var font: Font = ThemeDB.fallback_font
	var t_sz: Vector2 = font.get_string_size(label_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var tx: float = rect.position.x + (rect.size.x - t_sz.x) * 0.5
	var ty: float = rect.position.y + (rect.size.y + t_sz.y * 0.70) * 0.5
	ci.draw_string(font, Vector2(tx, ty), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, fg)

static func _draw_socket_card(ci: CanvasItem, card_rect: Rect2, header_txt: String, accent: Color, icon_tex: Texture2D, s: float) -> void:
	var card_sb := _make_socket_box(Color(0.05, 0.14, 0.25, 0.92), accent, 2, 7)
	ci.draw_style_box(card_sb, card_rect)

	var head_h: float = 17.0 * s
	var head_sb := _make_socket_box(Color(accent.r, accent.g, accent.b, 0.20), Color(0, 0, 0, 0), 0, 5)
	ci.draw_style_box(head_sb, Rect2(card_rect.position.x + 2.0, card_rect.position.y + 2.0, card_rect.size.x - 4.0, head_h))

	var font: Font = ThemeDB.fallback_font
	var fsize: int = maxi(9, roundi(10.0 * s))
	var t_sz: Vector2 = font.get_string_size(header_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var tx: float = card_rect.position.x + (card_rect.size.x - t_sz.x) * 0.5
	var ty: float = card_rect.position.y + 2.0 + (head_h + t_sz.y * 0.70) * 0.5
	ci.draw_string(font, Vector2(tx, ty), header_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, accent)

	var pad: float = 6.0 * s
	var icon_box := Rect2(
		card_rect.position.x + pad,
		card_rect.position.y + head_h + 4.0 * s,
		card_rect.size.x - pad * 2.0,
		card_rect.size.y - head_h - pad - 4.0 * s
	)
	_draw_fitted_tex(ci, icon_tex, icon_box)

static func _draw_unfilled_socket_card(ci: CanvasItem, card_rect: Rect2, header_txt: String, step_hint: String, s: float) -> void:
	var dim_accent := Color(0.42, 0.56, 0.68, 0.50)
	var card_sb := _make_socket_box(Color(0.04, 0.09, 0.16, 0.72), dim_accent, 1, 7)
	ci.draw_style_box(card_sb, card_rect)

	var head_h: float = 17.0 * s
	var head_sb := _make_socket_box(Color(0.22, 0.34, 0.46, 0.18), Color(0, 0, 0, 0), 0, 5)
	ci.draw_style_box(head_sb, Rect2(card_rect.position.x + 2.0, card_rect.position.y + 2.0, card_rect.size.x - 4.0, head_h))

	var font: Font = UITheme.font_bold()
	var fsize: int = maxi(9, roundi(10.0 * s))
	var t_sz: Vector2 = font.get_string_size(header_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var tx: float = card_rect.position.x + (card_rect.size.x - t_sz.x) * 0.5
	var ty: float = card_rect.position.y + 2.0 + (head_h + t_sz.y * 0.70) * 0.5
	ci.draw_string(font, Vector2(tx, ty), header_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color(0.62, 0.74, 0.84, 0.72))

	var hint_sz: int = maxi(10, roundi(11.0 * s))
	var h_sz: Vector2 = font.get_string_size(step_hint, HORIZONTAL_ALIGNMENT_CENTER, -1, hint_sz)
	var hx: float = card_rect.position.x + (card_rect.size.x - h_sz.x) * 0.5
	var hy: float = card_rect.position.y + head_h + (card_rect.size.y - head_h + h_sz.y * 0.65) * 0.5
	ci.draw_string(font, Vector2(hx, hy), step_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_sz, Color(0.55, 0.67, 0.78, 0.58))

static func draw_weapon(
	ci: CanvasItem,
	origin: Vector2,
	c_id: String,
	p_id: String,
	g_id: String,
	scale_f: float = 1.0,
	show_callouts: bool = false,
	anim_t: float = 0.0,
	active_step: int = 4,
	reached_step: int = 4
) -> void:
	var s: float = maxf(0.2, absf(scale_f))
	var c_info: Dictionary = GameState.CHASSIS.get(c_id, GameState.CHASSIS["tube_cannon"])
	var sprite_key: String = str(c_info.get("sprite_key", "wep_soda"))
	var c_tex: Texture2D = PropSpriteLoader.get_highway_tex(sprite_key)
	var p_tex: Texture2D = PropSpriteLoader.get_ui_icon("part_" + p_id)
	var g_tex: Texture2D = PropSpriteLoader.get_ui_icon("part_" + g_id)

	var bob_y: float = sin(anim_t * 3.0) * 3.2 * s

	if show_callouts:
		# Soft blueprint workbench shadow oval beneath painted weapon illustration
		var sh_sb := _make_socket_box(Color(0.02, 0.06, 0.11, 0.45), Color(0, 0, 0, 0), 0, 12)
		ci.draw_style_box(sh_sb, Rect2(origin.x - 164.0 * s, origin.y + 74.0 * s, 174.0 * s, 12.0 * s))

		# 1. Large Painted Chassis Weapon Sprite on Center-Left
		var chassis_box := Rect2(
			origin.x - 194.0 * s,
			origin.y - 90.0 * s + bob_y,
			230.0 * s,
			180.0 * s
		)
		_draw_fitted_tex(ci, c_tex, chassis_box)

		# 2. Step-Aware Blueprint Socket Boxes on Right for Painted Payload (Step 2) & Gadget (Step 3)
		var p_card := Rect2(origin.x + 68.0 * s, origin.y - 90.0 * s, 128.0 * s, 85.0 * s)
		var g_card := Rect2(origin.x + 68.0 * s, origin.y + 4.0 * s, 128.0 * s, 85.0 * s)

		var has_p: bool = (reached_step >= 2)
		var has_g: bool = (reached_step >= 3)
		var p_col: Color = UITheme.BORDER_GOLD if active_step == 2 else (UITheme.ACCENT_SAGE if has_p else Color(0.42, 0.56, 0.68, 0.32))
		var g_col: Color = UITheme.BORDER_GOLD if active_step == 3 else (UITheme.ACCENT_SAGE if has_g else Color(0.42, 0.56, 0.68, 0.32))
		var c_col: Color = UITheme.BORDER_GOLD if active_step == 1 else UITheme.ACCENT_SAGE

		if has_p:
			_draw_socket_card(ci, p_card, "2. AMMO CORE", p_col, p_tex, s)
		else:
			_draw_unfilled_socket_card(ci, p_card, "2. AMMO CORE", "STEP 2 ->", s)

		if has_g:
			_draw_socket_card(ci, g_card, "3. GADGET MOD", g_col, g_tex, s)
		else:
			_draw_unfilled_socket_card(ci, g_card, "3. GADGET MOD", "STEP 3 ->", s)

		# 3. Crisp Dashed Blueprint Leader Lines & Anchor Nodes
		var p_from := Vector2(p_card.position.x, p_card.position.y + p_card.size.y * 0.54)
		var p_elbow := Vector2(origin.x + 40.0 * s, p_from.y)
		var p_anch := Vector2(origin.x - 24.0 * s, origin.y - 24.0 * s + bob_y)
		_draw_dashed(ci, p_from, p_elbow, p_col, 1.8, 5.0, 3.5)
		_draw_dashed(ci, p_elbow, p_anch, p_col, 1.8, 5.0, 3.5)

		var g_from := Vector2(g_card.position.x, g_card.position.y + g_card.size.y * 0.54)
		var g_elbow := Vector2(origin.x + 40.0 * s, g_from.y)
		var g_anch := Vector2(origin.x - 8.0 * s, origin.y + 18.0 * s + bob_y)
		_draw_dashed(ci, g_from, g_elbow, g_col, 1.8, 5.0, 3.5)
		_draw_dashed(ci, g_elbow, g_anch, g_col, 1.8, 5.0, 3.5)

		# [1. FRAME] Pill Tag in bottom-left schematic corner
		var c_pill := Rect2(origin.x - 196.0 * s, origin.y + 56.0 * s, 96.0 * s, 19.0 * s)
		var c_from := Vector2(c_pill.end.x, c_pill.position.y + c_pill.size.y * 0.5)
		var c_anch := Vector2(origin.x - 86.0 * s, origin.y + 20.0 * s + bob_y)
		_draw_dashed(ci, c_from, c_anch, c_col, 1.8, 5.0, 3.5)
		_draw_tag_pill(
			ci,
			c_pill,
			"1. FRAME",
			Color(0.05, 0.14, 0.25, 0.94),
			c_col,
			c_col,
			maxi(9, roundi(10.0 * s))
		)

		var node_pairs: Array = [
			[c_anch, c_col],
			[p_anch, p_col],
			[g_anch, g_col]
		]
		for pair in node_pairs:
			var np: Array = pair
			var pt: Vector2 = np[0] as Vector2
			var ncol: Color = np[1] as Color
			ci.draw_circle(pt, 4.6 * s, INK)
			ci.draw_circle(pt, 2.8 * s, ncol)
	else:
		var main_box := Rect2(
			origin.x - 110.0 * s,
			origin.y - 92.0 * s + bob_y,
			220.0 * s,
			184.0 * s
		)
		_draw_fitted_tex(ci, c_tex, main_box)

static func draw_part_icon(
	ci: CanvasItem,
	center: Vector2,
	category: String,
	part_id: String,
	scale_f: float = 1.0
) -> void:
	var s: float = maxf(0.15, absf(scale_f))
	var side: float = 48.0 * s
	var box := Rect2(center.x - side * 0.5, center.y - side * 0.5, side, side)
	var tex: Texture2D = null

	match category:
		"chassis":
			var c_info: Dictionary = GameState.CHASSIS.get(part_id, GameState.CHASSIS["tube_cannon"])
			var sprite_key: String = str(c_info.get("sprite_key", "wep_soda"))
			tex = PropSpriteLoader.get_highway_tex(sprite_key)
		"payload", "gadget":
			tex = PropSpriteLoader.get_ui_icon("part_" + part_id)
		"throwable":
			tex = PropSpriteLoader.get_ui_icon("throw_" + part_id)
		"relic":
			tex = PropSpriteLoader.get_ui_icon("relic_" + part_id)
		"shop":
			tex = PropSpriteLoader.get_ui_icon(part_id)

	_draw_fitted_tex(ci, tex, box)
