class_name DrawUtil
extends RefCounted

# Hand-Inked 1990s Cartoon Network / Codename: Kids Next Door 2.5D Side-View Drawing Toolkit!
# Built around crooked multi-point polygons, 2x4 timber planks, perspective floorboards,
# diagonal window sun shafts, painterly spotlight pools, and jaunty comic speech balloons.

const INK := Color("#16110d")

static func draw_poly(ci: CanvasItem, pts: PackedVector2Array, fill: Color, stroke: Color = INK, lw: float = 3.0) -> void:
	if pts.size() < 3:
		return
	if fill.a > 0.001:
		ci.draw_colored_polygon(pts, fill)
	if lw > 0.0 and stroke.a > 0.001:
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		ci.draw_polyline(closed, stroke, lw, true)

static func draw_crooked_quad(ci: CanvasItem, tl: Vector2, tr: Vector2, br: Vector2, bl: Vector2, fill: Color, stroke: Color = INK, lw: float = 3.0) -> void:
	draw_poly(ci, PackedVector2Array([tl, tr, br, bl]), fill, stroke, lw)

static func draw_crooked_box(ci: CanvasItem, rect: Rect2, jitter: float, fill: Color, stroke: Color = INK, lw: float = 3.0) -> void:
	var h := sin(rect.position.x * 0.037 + rect.position.y * 0.053) * jitter
	var v := cos(rect.position.x * 0.041 - rect.position.y * 0.029) * jitter
	var tl := rect.position + Vector2(h, -v * 0.6)
	var tr := Vector2(rect.end.x - v * 0.7, rect.position.y + h * 0.5)
	var br := rect.end + Vector2(-h * 0.6, v * 0.7)
	var bl := Vector2(rect.position.x + v * 0.5, rect.end.y - h * 0.5)
	draw_poly(ci, PackedVector2Array([tl, tr, br, bl]), fill, stroke, lw)

static func draw_knd_plank(ci: CanvasItem, rect: Rect2, tilt: float, fill: Color, stroke: Color = INK, lw: float = 2.6, with_nails: bool = true) -> void:
	var tl := Vector2(rect.position.x, rect.position.y + tilt)
	var tr := Vector2(rect.end.x, rect.position.y - tilt)
	var br := Vector2(rect.end.x - tilt * 0.3, rect.end.y - tilt + 1.0)
	var bl := Vector2(rect.position.x + tilt * 0.3, rect.end.y + tilt - 1.0)
	draw_poly(ci, PackedVector2Array([tl, tr, br, bl]), fill, stroke, lw)

	var grain := fill.darkened(0.18)
	var mid_y := (rect.position.y + rect.end.y) * 0.5
	ci.draw_line(
		Vector2(rect.position.x + 8.0, mid_y + tilt * 0.6),
		Vector2(rect.end.x - 10.0, mid_y - tilt * 0.6),
		Color(grain.r, grain.g, grain.b, 0.55), 1.4
	)
	if with_nails and rect.size.x > 24.0:
		ci.draw_circle(Vector2(rect.position.x + 7.0, mid_y + tilt * 0.7), 2.1, INK)
		ci.draw_circle(Vector2(rect.end.x - 7.0, mid_y - tilt * 0.7), 2.1, INK)

static func draw_ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, fill: Color, stroke: Color = Color(0, 0, 0, 0), lw: float = 0.0, segs: int = 20) -> void:
	var pts := PackedVector2Array()
	for i in range(segs):
		var a := TAU * float(i) / float(segs)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	if fill.a > 0.001:
		ci.draw_colored_polygon(pts, fill)
	if lw > 0.0 and stroke.a > 0.001:
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		ci.draw_polyline(closed, stroke, lw, true)

static func draw_shadow(ci: CanvasItem, center: Vector2, rx: float, ry: float) -> void:
	draw_ellipse(ci, center, rx, ry, Color(0.07, 0.05, 0.04, 0.34))
	draw_ellipse(ci, center, rx * 0.65, ry * 0.62, Color(0.05, 0.04, 0.03, 0.22))

static func draw_radial_glow(ci: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	draw_ellipse(ci, center, rx, ry, Color(col.r, col.g, col.b, col.a * 0.45))
	draw_ellipse(ci, center, rx * 0.70, ry * 0.70, Color(col.r, col.g, col.b, col.a * 0.65))
	draw_ellipse(ci, center, rx * 0.40, ry * 0.40, Color(col.r, col.g, col.b, col.a * 0.85))

static func draw_sun_shaft(ci: CanvasItem, x_tl: float, x_tr: float, y_top: float, x_bl: float, x_br: float, y_bot: float, col: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x_tl, y_top), Vector2(x_tr, y_top),
		Vector2(x_br, y_bot), Vector2(x_bl, y_bot)
	]), col)

# 2.5D Side-View Foreshortened Crooked Hardwood Plank Floor!
static func draw_side_wood_floor(ci: CanvasItem, x0: float, x1: float, y_wall: float, y_bot: float, col_a: Color, col_b: Color, seam_col: Color) -> void:
	draw_poly(ci, PackedVector2Array([
		Vector2(x0, y_wall), Vector2(x1, y_wall), Vector2(x1, y_bot), Vector2(x0, y_bot)
	]), col_a, Color(0, 0, 0, 0), 0.0)

	var total_h := maxf(1.0, y_bot - y_wall)
	var rows := 8
	var mid_x := (x0 + x1) * 0.5
	for r in range(rows):
		var t0 := pow(float(r) / float(rows), 1.18)
		var t1 := pow(float(r + 1) / float(rows), 1.18)
		var ya := y_wall + total_h * t0
		var yb := y_wall + total_h * t1
		var row_col := col_b if (r % 2 == 1) else col_a.lightened(0.03 * float(r % 3))
		var wobble := sin(float(r) * 1.9) * 1.6
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(x0, ya + wobble), Vector2(x1, ya - wobble),
			Vector2(x1, yb - wobble * 0.5), Vector2(x0, yb + wobble * 0.5)
		]), row_col)
		ci.draw_line(Vector2(x0, ya + wobble), Vector2(x1, ya - wobble), seam_col, 2.0)

		# Staggered perspective plank end-joints + grain streaks
		var step_w := 145.0 + float(r) * 14.0
		var px := x0 + fmod(float(r) * 67.0, step_w)
		while px < x1 - 12.0:
			var lean := (px - mid_x) * 0.022
			ci.draw_line(Vector2(px, ya), Vector2(px + lean, yb), seam_col, 2.0)
			ci.draw_line(
				Vector2(px + 18.0, (ya + yb) * 0.5),
				Vector2(minf(x1 - 8.0, px + step_w * 0.58), (ya + yb) * 0.5 + 1.0),
				Color(seam_col.r, seam_col.g, seam_col.b, 0.35), 1.3
			)
			px += step_w

	# Grounded ambient wall-contact shadow along baseboard
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x0, y_wall), Vector2(x1, y_wall),
		Vector2(x1, y_wall + 18.0), Vector2(x0, y_wall + 18.0)
	]), Color(0.06, 0.04, 0.03, 0.24))
	ci.draw_line(Vector2(x0, y_wall), Vector2(x1, y_wall), INK, 3.6)

# 2.5D Side-View Foreshortened Checkered Kitchen / Mart / Diner Tile Floor!
static func draw_side_checkered_floor(ci: CanvasItem, x0: float, x1: float, y_wall: float, y_bot: float, col_a: Color, col_b: Color, grout_col: Color, tile_w: float = 68.0) -> void:
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x0, y_wall), Vector2(x1, y_wall), Vector2(x1, y_bot), Vector2(x0, y_bot)
	]), col_a)

	var total_h := maxf(1.0, y_bot - y_wall)
	var rows := 7
	var cols := maxi(4, int(ceil((x1 - x0) / tile_w)))
	var mid_x := (x0 + x1) * 0.5

	for r in range(rows):
		var t0 := pow(float(r) / float(rows), 1.20)
		var t1 := pow(float(r + 1) / float(rows), 1.20)
		var ya := y_wall + total_h * t0
		var yb := y_wall + total_h * t1
		var fan0 := lerpf(0.90, 1.08, t0)
		var fan1 := lerpf(0.90, 1.08, t1)
		for c in range(-1, cols + 2):
			if ((r + c) & 1) == 1:
				var raw_l := x0 + float(c) * tile_w
				var raw_r := raw_l + tile_w
				var tl_x := clampf(mid_x + (raw_l - mid_x) * fan0, x0, x1)
				var tr_x := clampf(mid_x + (raw_r - mid_x) * fan0, x0, x1)
				var br_x := clampf(mid_x + (raw_r - mid_x) * fan1, x0, x1)
				var bl_x := clampf(mid_x + (raw_l - mid_x) * fan1, x0, x1)
				if tr_x > tl_x + 0.5 or br_x > bl_x + 0.5:
					ci.draw_colored_polygon(PackedVector2Array([
						Vector2(tl_x, ya), Vector2(tr_x, ya),
						Vector2(br_x, yb), Vector2(bl_x, yb)
					]), col_b)
		ci.draw_line(Vector2(x0, ya), Vector2(x1, ya), Color(grout_col.r, grout_col.g, grout_col.b, 0.45), 1.5)

	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x0, y_wall), Vector2(x1, y_wall),
		Vector2(x1, y_wall + 16.0), Vector2(x0, y_wall + 16.0)
	]), Color(0.05, 0.04, 0.03, 0.20))
	ci.draw_line(Vector2(x0, y_wall), Vector2(x1, y_wall), INK, 3.6)

# Jaunty Hand-Inked Comic Label Card (zero rounded-rect boxes!)
static func draw_comic_label(ci: CanvasItem, pos: Vector2, text: String, bg: Color, text_col: Color = INK, font_size: int = 12) -> void:
	var font := ThemeDB.fallback_font
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var pad := Vector2(11.0, 5.5)
	var hw := sz.x * 0.5 + pad.x
	var hh := sz.y * 0.5 + pad.y
	var pts := PackedVector2Array([
		pos + Vector2(-hw - 2.0, -hh + 1.2),
		pos + Vector2(hw + 1.5, -hh - 1.4),
		pos + Vector2(hw - 1.2, hh + 1.2),
		pos + Vector2(-hw + 1.6, hh - 0.8)
	])
	var shad := PackedVector2Array()
	for pt in pts:
		shad.append(pt + Vector2(2.5, 3.0))
	ci.draw_colored_polygon(shad, Color(0.07, 0.05, 0.04, 0.42))
	draw_poly(ci, pts, bg, INK, 2.5)
	ci.draw_string(
		font,
		Vector2(pos.x - sz.x * 0.5, pos.y + sz.y * 0.34),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		text_col
	)

# Expressive Crooked Comic Speech Balloon with Pointer Tail!
static func draw_comic_bubble(ci: CanvasItem, pos: Vector2, text: String, bg: Color, text_col: Color = INK, font_size: int = 11, tail_dx: float = 0.0) -> void:
	var font := ThemeDB.fallback_font
	var sz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var pad := Vector2(13.0, 6.5)
	var hw := sz.x * 0.5 + pad.x
	var hh := sz.y * 0.5 + pad.y
	var tx := clampf(tail_dx, -hw * 0.55, hw * 0.55)
	var pts := PackedVector2Array([
		pos + Vector2(-hw - 2.5, -hh + 1.5),
		pos + Vector2(0.0, -hh - 2.0),
		pos + Vector2(hw + 2.5, -hh + 0.8),
		pos + Vector2(hw - 1.0, hh + 1.0),
		pos + Vector2(tx + 7.0, hh + 0.8),
		pos + Vector2(tx - 1.5, hh + 11.5),
		pos + Vector2(tx - 6.0, hh + 0.6),
		pos + Vector2(-hw + 1.5, hh - 0.5)
	])
	var shad := PackedVector2Array()
	for pt in pts:
		shad.append(pt + Vector2(2.8, 3.2))
	ci.draw_colored_polygon(shad, Color(0.07, 0.05, 0.04, 0.40))
	draw_poly(ci, pts, bg, INK, 2.5)
	ci.draw_string(
		font,
		Vector2(pos.x - sz.x * 0.5, pos.y + sz.y * 0.34),
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		text_col
	)

# Legacy signature kept only for API compatibility (never used in 2.5D stages/rigs)
static func draw_rounded_rect(ci: CanvasItem, rect: Rect2, _radius: float, fill: Color, stroke: Color = INK, lw: float = 3.0) -> void:
	draw_crooked_box(ci, rect, 1.5, fill, stroke, lw)

static func draw_checkered_floor(ci: CanvasItem, rect: Rect2, tile: float, col_a: Color, col_b: Color) -> void:
	draw_side_checkered_floor(ci, rect.position.x, rect.end.x, rect.position.y, rect.end.y, col_a, col_b, INK, tile)

static func draw_wood_planks(ci: CanvasItem, rect: Rect2, _plank_h: float, col_a: Color, col_b: Color, seam: Color) -> void:
	draw_side_wood_floor(ci, rect.position.x, rect.end.x, rect.position.y, rect.end.y, col_a, col_b, seam)
