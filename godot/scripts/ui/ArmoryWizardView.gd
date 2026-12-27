class_name ArmoryWizardView
extends Control

# SECTOR V — 2x4 TACTICAL ARMORY & STEP-BY-STEP WEAPON WIZARD (1140 x 632)
# - Left Column: Live 30fps KND Blueprint Preview Canvas (Painted Weapon + Socket Sprites)
#   + 5 Stat Comparison Bars + 3-Slot Highway Loadout Locker
# - Right Column: 4-Step Interactive Wizard (1: Chassis, 2: Payload, 3: Gadget, 4: Throwables & Forge Summary)
# - Bottom Action Bar: Always-accessible Back/Next, Scrapheap Randomizer, Forge -> Slot 2, Forge -> Slot 3!

signal close_requested()

const INK: Color = Color("#16110d")
const CHASSIS_ORDER: Array[String] = [
	"tube_cannon", "tp_sniper", "band_gatling", "box_shotgun", "soaker_lance", "roman_launcher"
]
const PAYLOAD_ORDER: Array[String] = [
	"mentos_fizz", "jawbreaker_slug", "rubber_swarm", "static_zapper", "hot_sauce", "pop_rocks"
]
const GADGET_ORDER: Array[String] = [
	"none", "tape_wrap", "scope_tube", "fizz_tank", "walkman_amp", "alarm_bell"
]
const THROWABLE_ORDER: Array[String] = [
	"fizz_bomb", "water_cluster", "stink_pinecone"
]

var is_home_bench: bool = true
var _wizard_step: int = 1 # 1..4
var _sel_chassis: String = "tube_cannon"
var _sel_payload: String = "mentos_fizz"
var _sel_gadget: String = "none"
var _compare_slot: int = 0 # 0 = compare vs Slot 2 (Primary), 1 = compare vs Slot 3 (Backup)

var _anim_t: float = 0.0
var _redraw_accum: float = 0.0
var _flash_timer: float = 0.0
var _flash_color: Color = Color("#ffd23f")
var _suppress_refresh: bool = false

var _header_scrap_lbl: Label
var _header_cash_lbl: Label
var _relics_row: HBoxContainer
var _preview_canvas: _BlueprintPreviewCanvas
var _gun_title_lbl: Label
var _archetype_lbl: Label
var _compare_lbl: Label
var _stats_box: VBoxContainer
var _loadout_box: VBoxContainer
var _stepper_row: HBoxContainer
var _step_body: VBoxContainer
var _bottom_bar: HBoxContainer

class _BlueprintPreviewCanvas extends Control:
	var owner_view: ArmoryWizardView = null

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		# Deep KND cyan blueprint drafting paper background
		draw_rect(r, Color("#0f2b46"), true)

		# Minor & major blueprint grid lines
		var gx: float = 16.0
		var idx_x: int = 0
		while gx < size.x:
			var col_x: Color = Color(0.24, 0.56, 0.82, 0.34) if (idx_x % 4 == 0) else Color(0.18, 0.44, 0.68, 0.18)
			draw_line(Vector2(gx, 0.0), Vector2(gx, size.y), col_x, 1.0)
			gx += 16.0
			idx_x += 1

		var gy: float = 16.0
		var idx_y: int = 0
		while gy < size.y:
			var col_y: Color = Color(0.24, 0.56, 0.82, 0.34) if (idx_y % 4 == 0) else Color(0.18, 0.44, 0.68, 0.18)
			draw_line(Vector2(0.0, gy), Vector2(size.x, gy), col_y, 1.0)
			gy += 16.0
			idx_y += 1

		# White blueprint registration corner marks & watermark
		var m: float = 8.0
		var cl: float = 14.0
		var mark_col := Color(0.75, 0.92, 1.0, 0.72)
		draw_line(Vector2(m, m), Vector2(m + cl, m), mark_col, 2.0)
		draw_line(Vector2(m, m), Vector2(m, m + cl), mark_col, 2.0)
		draw_line(Vector2(size.x - m, m), Vector2(size.x - m - cl, m), mark_col, 2.0)
		draw_line(Vector2(size.x - m, m), Vector2(size.x - m, m + cl), mark_col, 2.0)
		draw_line(Vector2(m, size.y - m), Vector2(m + cl, size.y - m), mark_col, 2.0)
		draw_line(Vector2(m, size.y - m), Vector2(m, size.y - m - cl), mark_col, 2.0)
		draw_line(Vector2(size.x - m, size.y - m), Vector2(size.x - m - cl, size.y - m), mark_col, 2.0)
		draw_line(Vector2(size.x - m, size.y - m), Vector2(size.x - m, size.y - m - cl), mark_col, 2.0)

		draw_string(
			ThemeDB.fallback_font,
			Vector2(14.0, size.y - 9.0),
			"KND 2x4 SPEC // LIVE SCHEMATIC",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			10,
			Color(0.68, 0.88, 1.0, 0.65)
		)

		if owner_view != null:
			var center_pt := Vector2(size.x * 0.5, size.y * 0.5)
			WeaponRenderer.draw_weapon(
				self,
				center_pt,
				owner_view._sel_chassis,
				owner_view._sel_payload,
				owner_view._sel_gadget,
				1.0,
				true,
				owner_view._anim_t
			)
			if owner_view._flash_timer > 0.0:
				var alpha: float = clampf(owner_view._flash_timer / 0.32, 0.0, 1.0) * 0.38
				var fc: Color = owner_view._flash_color
				draw_rect(r, Color(fc.r, fc.g, fc.b, alpha), true)

		draw_rect(r, Color("#16110d"), false, 3.0)

class _PartIconCanvas extends Control:
	var category: String = "chassis"
	var part_id: String = "tube_cannon"
	var locked: bool = false

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var bg_sb := StyleBoxFlat.new()
		bg_sb.bg_color = Color("#133250") if not locked else Color("#282422")
		bg_sb.border_color = Color("#16110d")
		bg_sb.set_border_width_all(2)
		bg_sb.set_corner_radius_all(6)
		draw_style_box(bg_sb, r)

		# Mini blueprint crosshairs
		draw_line(Vector2(2.0, size.y * 0.5), Vector2(size.x - 2.0, size.y * 0.5), Color(0.45, 0.78, 1.0, 0.16), 1.0)
		draw_line(Vector2(size.x * 0.5, 2.0), Vector2(size.x * 0.5, size.y - 2.0), Color(0.45, 0.78, 1.0, 0.16), 1.0)

		var fit_scale: float = maxf(0.4, (minf(size.x, size.y) - 10.0) / 48.0)
		WeaponRenderer.draw_part_icon(self, size * 0.5, category, part_id, fit_scale)

		if locked:
			var dim_sb := StyleBoxFlat.new()
			dim_sb.bg_color = Color(0.06, 0.04, 0.04, 0.60)
			dim_sb.border_color = Color("#16110d")
			dim_sb.set_border_width_all(2)
			dim_sb.set_corner_radius_all(6)
			draw_style_box(dim_sb, r)

			var pill_rect := Rect2(size.x * 0.5 - 29.0, size.y * 0.5 - 10.0, 58.0, 20.0)
			var lock_sb := StyleBoxFlat.new()
			lock_sb.bg_color = Color("#e63946")
			lock_sb.border_color = Color("#16110d")
			lock_sb.set_border_width_all(2)
			lock_sb.set_corner_radius_all(5)
			draw_style_box(lock_sb, pill_rect)
			var font: Font = ThemeDB.fallback_font
			var t_sz: Vector2 = font.get_string_size("LOCKED", HORIZONTAL_ALIGNMENT_CENTER, -1, 10)
			draw_string(font, Vector2(size.x * 0.5 - t_sz.x * 0.5, size.y * 0.5 + 3.5), "LOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

func setup(p_is_home: bool = true) -> void:
	is_home_bench = p_is_home
	if not GameState.crafted_weapon.is_empty():
		var cw: Dictionary = GameState.crafted_weapon
		var cid: String = str(cw.get("chassis_id", "tube_cannon"))
		var pid: String = str(cw.get("payload_id", "mentos_fizz"))
		var gid: String = str(cw.get("gadget_id", "none"))
		if GameState.CHASSIS.has(cid):
			_sel_chassis = cid
		if GameState.PAYLOADS.has(pid):
			_sel_payload = pid
		if GameState.GADGETS.has(gid):
			_sel_gadget = gid

func _ready() -> void:
	custom_minimum_size = Vector2(1140, 632)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_build_skeleton()
	GameState.inventory_changed.connect(_on_state_updated)
	GameState.stats_changed.connect(_on_state_updated)
	GameState.relic_changed.connect(_on_state_updated)
	_refresh_all()

func _exit_tree() -> void:
	if GameState.inventory_changed.is_connected(_on_state_updated):
		GameState.inventory_changed.disconnect(_on_state_updated)
	if GameState.stats_changed.is_connected(_on_state_updated):
		GameState.stats_changed.disconnect(_on_state_updated)
	if GameState.relic_changed.is_connected(_on_state_updated):
		GameState.relic_changed.disconnect(_on_state_updated)

func _on_state_updated() -> void:
	if is_inside_tree() and not _suppress_refresh:
		_refresh_all()

func _process(delta: float) -> void:
	_anim_t += delta
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
	_redraw_accum += delta
	if _redraw_accum >= (1.0 / 30.0):
		_redraw_accum = 0.0
		if _preview_canvas != null:
			_preview_canvas.queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	# Clean KND 2x4 Timber Armory Frame + Inner Dark Blueprint Mat (zero polygon corner triangles!)
	draw_rect(r, Color("#7f522b"), true)
	draw_rect(Rect2(7.0, 7.0, size.x - 14.0, size.y - 14.0), Color("#1a2634"), true)
	draw_rect(Rect2(7.0, 7.0, size.x - 14.0, size.y - 14.0), INK, false, 2.5)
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

func _make_btn(txt: String, bg: Color = Color("#ffd23f"), fg: Color = INK, fsize: int = 13, pad_h: int = 10, pad_v: int = 5) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", Color("#585048"))
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_stylebox_override("normal", _make_style(bg, INK, 3, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.13), INK, 3, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.10), INK, 3, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("disabled", _make_style(Color("#9e9486"), Color("#4a4036"), 2, 7, pad_h, pad_v))
	return b

func _part_unlock_leg(part_id: String) -> int:
	if part_id == "roman_launcher" or part_id == "pop_rocks":
		return 2
	return 1

func _build_skeleton() -> void:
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

	# 1. TOP ARMORY HEADER BAR
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", _make_style(Color("#2a1d15"), INK, 3, 8, 12, 6))
	root_v.add_child(header_panel)

	var header_h := HBoxContainer.new()
	header_h.add_theme_constant_override("separation", 10)
	header_panel.add_child(header_h)

	var title_lbl := Label.new()
	title_lbl.text = "🛠️ SECTOR V — 2x4 TACTICAL ARMORY & WEAPON WIZARD"
	title_lbl.add_theme_color_override("font_color", Color("#ffd23f"))
	title_lbl.add_theme_font_size_override("font_size", 16)
	header_h.add_child(title_lbl)

	_relics_row = HBoxContainer.new()
	_relics_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_relics_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_relics_row.add_theme_constant_override("separation", 4)
	header_h.add_child(_relics_row)

	var scrap_pill := PanelContainer.new()
	scrap_pill.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 2, 6, 9, 3))
	header_h.add_child(scrap_pill)
	_header_scrap_lbl = Label.new()
	_header_scrap_lbl.add_theme_color_override("font_color", INK)
	_header_scrap_lbl.add_theme_font_size_override("font_size", 14)
	scrap_pill.add_child(_header_scrap_lbl)

	var cash_pill := PanelContainer.new()
	cash_pill.add_theme_stylebox_override("panel", _make_style(Color("#52e068"), INK, 2, 6, 9, 3))
	header_h.add_child(cash_pill)
	_header_cash_lbl = Label.new()
	_header_cash_lbl.add_theme_color_override("font_color", INK)
	_header_cash_lbl.add_theme_font_size_override("font_size", 14)
	cash_pill.add_child(_header_cash_lbl)

	var close_btn := _make_btn("✕ CLOSE [ESC]", Color("#ff595e"), Color.WHITE, 13, 10, 4)
	close_btn.pressed.connect(func(): close_requested.emit())
	header_h.add_child(close_btn)

	# 2. MAIN 2-COLUMN WORKBENCH SPLIT
	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 12)
	root_v.add_child(body_h)

	# ---- LEFT COLUMN (~426px): LIVE BLUEPRINT PREVIEW + STATS + DUAL LOADOUT LOCKER ----
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(426, 0)
	left_col.add_theme_constant_override("separation", 6)
	body_h.add_child(left_col)

	_preview_canvas = _BlueprintPreviewCanvas.new()
	_preview_canvas.owner_view = self
	_preview_canvas.custom_minimum_size = Vector2(426, 202)
	left_col.add_child(_preview_canvas)

	# Stats Card
	var stats_card := PanelContainer.new()
	stats_card.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 3, 8, 10, 6))
	left_col.add_child(stats_card)

	var stats_inner := VBoxContainer.new()
	stats_inner.add_theme_constant_override("separation", 4)
	stats_card.add_child(stats_inner)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 6)
	stats_inner.add_child(title_row)

	_gun_title_lbl = Label.new()
	_gun_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gun_title_lbl.clip_text = true
	_gun_title_lbl.add_theme_color_override("font_color", INK)
	_gun_title_lbl.add_theme_font_size_override("font_size", 14)
	title_row.add_child(_gun_title_lbl)

	var arch_pill := PanelContainer.new()
	arch_pill.add_theme_stylebox_override("panel", _make_style(Color("#4cc9f0"), INK, 2, 5, 6, 2))
	title_row.add_child(arch_pill)
	_archetype_lbl = Label.new()
	_archetype_lbl.add_theme_color_override("font_color", INK)
	_archetype_lbl.add_theme_font_size_override("font_size", 11)
	arch_pill.add_child(_archetype_lbl)

	_compare_lbl = Label.new()
	_compare_lbl.add_theme_color_override("font_color", Color("#5a4636"))
	_compare_lbl.add_theme_font_size_override("font_size", 11)
	stats_inner.add_child(_compare_lbl)

	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 3)
	stats_inner.add_child(_stats_box)

	# Active Highway Loadout Locker Card (Slot 1, Slot 2, Slot 3)
	var locker_card := PanelContainer.new()
	locker_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	locker_card.add_theme_stylebox_override("panel", _make_style(Color("#251c16"), INK, 3, 8, 9, 6))
	left_col.add_child(locker_card)

	_loadout_box = VBoxContainer.new()
	_loadout_box.add_theme_constant_override("separation", 4)
	locker_card.add_child(_loadout_box)

	# ---- RIGHT COLUMN (~674px): 4-STEP WIZARD + ALWAYS-ACCESSIBLE BOTTOM FORGE BAR ----
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 6)
	body_h.add_child(right_col)

	_stepper_row = HBoxContainer.new()
	_stepper_row.add_theme_constant_override("separation", 4)
	right_col.add_child(_stepper_row)

	var step_panel := PanelContainer.new()
	step_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	step_panel.add_theme_stylebox_override("panel", _make_style(Color("#efe5cc"), INK, 3, 8, 10, 8))
	right_col.add_child(step_panel)

	_step_body = VBoxContainer.new()
	_step_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step_body.add_theme_constant_override("separation", 6)
	step_panel.add_child(_step_body)

	var bot_panel := PanelContainer.new()
	bot_panel.add_theme_stylebox_override("panel", _make_style(Color("#2a1d15"), INK, 3, 8, 8, 5))
	right_col.add_child(bot_panel)

	_bottom_bar = HBoxContainer.new()
	_bottom_bar.add_theme_constant_override("separation", 6)
	bot_panel.add_child(_bottom_bar)

func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()

func _refresh_all() -> void:
	_header_scrap_lbl.text = "🔧 SCRAP: %d" % GameState.scrap
	_header_cash_lbl.text = "💵 CASH: $%d" % GameState.cash

	_refresh_relics_bar()
	var compiled: Dictionary = GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)
	_refresh_stats_panel(compiled)
	_refresh_loadout_strip()
	_refresh_stepper_tabs()
	_refresh_wizard_step_body(compiled)
	_refresh_bottom_action_bar(compiled)
	if _preview_canvas != null:
		_preview_canvas.queue_redraw()

class _MiniRelicCanvas extends Control:
	var relic_id: String = ""

	func _draw() -> void:
		var fit_s: float = maxf(0.25, minf(size.x, size.y) / 48.0)
		WeaponRenderer.draw_part_icon(self, size * 0.5, "relic", relic_id, fit_s)

func _refresh_relics_bar() -> void:
	_clear_children(_relics_row)
	if GameState.owned_relics.is_empty():
		var none_lbl := Label.new()
		none_lbl.text = "RELICS: NONE YET (CHECK TREEHOUSE / SHOPS)"
		none_lbl.add_theme_color_override("font_color", Color("#b8ada0"))
		none_lbl.add_theme_font_size_override("font_size", 11)
		_relics_row.add_child(none_lbl)
		return

	for r_id in GameState.owned_relics:
		if not GameState.RELICS.has(r_id):
			continue
		var r_info: Dictionary = GameState.RELICS[r_id]
		var r_col: Color = r_info["color"] as Color
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.tooltip_text = "%s\n%s" % [str(r_info["name"]), str(r_info["desc"])]
		badge.add_theme_stylebox_override("panel", _make_style(r_col, INK, 2, 5, 5, 2))

		var bh := HBoxContainer.new()
		bh.add_theme_constant_override("separation", 4)
		badge.add_child(bh)

		var ri := _MiniRelicCanvas.new()
		ri.relic_id = r_id
		ri.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ri.custom_minimum_size = Vector2(20, 20)
		bh.add_child(ri)

		var rl := Label.new()
		rl.text = str(r_info["icon"])
		rl.add_theme_color_override("font_color", INK)
		rl.add_theme_font_size_override("font_size", 11)
		bh.add_child(rl)

		_relics_row.add_child(badge)

func _refresh_stats_panel(compiled: Dictionary) -> void:
	_gun_title_lbl.text = str(compiled["name"])
	_archetype_lbl.text = str(compiled["archetype"])

	var ref_wep: Dictionary = GameState.crafted_weapon if _compare_slot == 0 else GameState.secondary_weapon
	var slot_tag: String = "SLOT 2 (PRIMARY)" if _compare_slot == 0 else "SLOT 3 (BACKUP)"
	var cost_s: int = int(compiled["cost_scrap"])
	if ref_wep.is_empty():
		_compare_lbl.text = "RECIPE COST: 🔧 %d SCRAP   •   COMPARING VS %s (EMPTY)" % [cost_s, slot_tag]
	else:
		_compare_lbl.text = "COST: 🔧 %d SCRAP   •   VS %s: %s" % [cost_s, slot_tag, str(ref_wep.get("name", "2x4 GUN"))]

	_clear_children(_stats_box)

	var new_dmg: float = float(compiled["damage"])
	var new_rps: float = 1.0 / maxf(0.05, float(compiled["fire_rate"]))
	var new_clip: float = float(compiled["clip_size"])
	var new_pellets: int = int(compiled["pellets"])
	var new_blast: float = float(compiled["splash"])
	var new_tape: float = float(compiled["durability"])

	var has_ref: bool = not ref_wep.is_empty()
	var ref_dmg: float = float(ref_wep.get("damage", 0.0)) if has_ref else 0.0
	var ref_rps: float = (1.0 / maxf(0.05, float(ref_wep.get("fire_rate", 0.40)))) if has_ref else 0.0
	var ref_clip: float = float(ref_wep.get("clip_size", 0.0)) if has_ref else 0.0
	var ref_blast: float = float(ref_wep.get("splash", 0.0)) if has_ref else 0.0
	var ref_tape: float = float(ref_wep.get("max_durability", ref_wep.get("durability", 0.0))) if has_ref else 0.0

	_add_stat_bar_row("FIREPOWER", "%d" % int(new_dmg), new_dmg / 150.0, new_dmg - ref_dmg, has_ref, false, Color("#ff595e"))
	_add_stat_bar_row("FIRE RATE", "%.1f/s" % new_rps, new_rps / 11.0, new_rps - ref_rps, has_ref, true, Color("#ff9f1c"))
	_add_stat_bar_row("CLIP SIZE", "%d" % int(new_clip), new_clip / 34.0, new_clip - ref_clip, has_ref, false, Color("#4cc9f0"))
	var blast_txt: String = "%d (x%d)" % [int(new_blast), new_pellets] if new_pellets > 1 else "%d" % int(new_blast)
	_add_stat_bar_row("BLAST / PEL", blast_txt, (new_blast + float(new_pellets - 1) * 14.0) / 115.0, new_blast - ref_blast, has_ref, false, Color("#9b5de5"))
	_add_stat_bar_row("TAPE SHIELDS", "%d 🛡" % int(new_tape), new_tape / 9.0, new_tape - ref_tape, has_ref, false, Color("#52e068"))

func _add_stat_bar_row(label_txt: String, val_txt: String, ratio: float, delta_v: float, has_ref: bool, is_float: bool, bar_col: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_stats_box.add_child(row)

	var nl := Label.new()
	nl.text = label_txt
	nl.custom_minimum_size = Vector2(92, 0)
	nl.add_theme_color_override("font_color", INK)
	nl.add_theme_font_size_override("font_size", 11)
	row.add_child(nl)

	var pb := ProgressBar.new()
	pb.max_value = 100.0
	pb.value = clampf(ratio * 100.0, 4.0, 100.0)
	pb.show_percentage = false
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.custom_minimum_size = Vector2(120, 13)
	pb.add_theme_stylebox_override("background", _make_style(Color("#d8cbb0"), INK, 2, 4, 0, 0))
	pb.add_theme_stylebox_override("fill", _make_style(bar_col, INK, 2, 4, 0, 0))
	row.add_child(pb)

	var vl := Label.new()
	vl.text = val_txt
	vl.custom_minimum_size = Vector2(56, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vl.add_theme_color_override("font_color", INK)
	vl.add_theme_font_size_override("font_size", 11)
	row.add_child(vl)

	var dl := Label.new()
	dl.custom_minimum_size = Vector2(52, 0)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dl.add_theme_font_size_override("font_size", 11)
	if not has_ref:
		dl.text = "NEW!"
		dl.add_theme_color_override("font_color", Color("#1d8a3b"))
	elif absf(delta_v) < 0.05:
		dl.text = "=0"
		dl.add_theme_color_override("font_color", Color("#7d7265"))
	elif delta_v > 0.0:
		dl.text = ("+%.1f" % delta_v) if is_float else ("+%d" % roundi(delta_v))
		dl.add_theme_color_override("font_color", Color("#1d8a3b"))
	else:
		dl.text = ("%.1f" % delta_v) if is_float else ("%d" % roundi(delta_v))
		dl.add_theme_color_override("font_color", Color("#d92638"))
	row.add_child(dl)

func _refresh_loadout_strip() -> void:
	_clear_children(_loadout_box)

	var head := Label.new()
	head.text = "ACTIVE HIGHWAY LOADOUT LOCKER (CLICK SLOT 2/3 TO COMPARE)"
	head.add_theme_color_override("font_color", Color("#ffd23f"))
	head.add_theme_font_size_override("font_size", 11)
	_loadout_box.add_child(head)

	# SLOT 1: Finger Guns
	var s1_row := HBoxContainer.new()
	s1_row.add_theme_constant_override("separation", 6)
	_loadout_box.add_child(s1_row)
	var s1_lbl := Label.new()
	s1_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var charm_tag: String = " + WRIST CHARM!" if GameState.has_wrist_charm else " (INF AMMO + RMB BLAST)"
	s1_lbl.text = "SLOT 1: FINGER GUNS (LV %d)%s" % [GameState.finger_level, charm_tag]
	s1_lbl.add_theme_color_override("font_color", Color("#f6eed8"))
	s1_lbl.add_theme_font_size_override("font_size", 11)
	s1_row.add_child(s1_lbl)

	if is_home_bench and not GameState.has_wrist_charm:
		var charm_btn := _make_btn("+CHARM (4🔧)", Color("#52e068"), INK, 10, 6, 2)
		charm_btn.disabled = not GameState.can_afford_scrap(4)
		charm_btn.pressed.connect(func():
			if GameState.spend_scrap(4):
				GameState.has_wrist_charm = true
				AudioSynth.play_craft()
				GameState.toast_requested.emit("WRIST-TAPE CHARM EQUIPPED! (+CHARGE SPEED)", Color("#52e068"))
				_refresh_all()
		)
		s1_row.add_child(charm_btn)

	# SLOT 2: Primary 2x4 Weapon
	_add_crafted_slot_row(0, "SLOT 2 (PRIMARY):", GameState.crafted_weapon, "EMPTY — FORGE PRIMARY!")
	# SLOT 3: Backup 2x4 Weapon
	_add_crafted_slot_row(1, "SLOT 3 (BACKUP):", GameState.secondary_weapon, "EMPTY — FORGE A 2ND GUN!")

func _add_crafted_slot_row(slot_idx: int, prefix: String, wep: Dictionary, empty_txt: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	_loadout_box.add_child(row)

	var is_cmp: bool = (_compare_slot == slot_idx)
	var btn_bg: Color = Color("#ffd23f") if is_cmp else Color("#3c2f26")
	var btn_fg: Color = INK if is_cmp else Color("#f6eed8")

	var label_txt: String = "%s %s" % [prefix, empty_txt]
	var cur_d: int = 0
	var max_d: int = 0
	if not wep.is_empty():
		cur_d = int(wep.get("durability", 4))
		max_d = maxi(cur_d, int(wep.get("max_durability", cur_d)))
		label_txt = "%s %s [🛡%d/%d]" % [prefix, str(wep.get("name", "2x4 GUN")), cur_d, max_d]

	var pick_btn := _make_btn(label_txt, btn_bg, btn_fg, 11, 7, 3)
	pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pick_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	pick_btn.clip_text = true
	pick_btn.pressed.connect(func():
		_compare_slot = slot_idx
		if not wep.is_empty():
			_sel_chassis = str(wep.get("chassis_id", _sel_chassis))
			_sel_payload = str(wep.get("payload_id", _sel_payload))
			_sel_gadget = str(wep.get("gadget_id", _sel_gadget))
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	row.add_child(pick_btn)

	if not wep.is_empty() and cur_d < max_d:
		var rep_btn := _make_btn("REPAIR +2🛡 (2🔧)", Color("#52e068"), INK, 10, 6, 3)
		rep_btn.disabled = not GameState.can_afford_scrap(2)
		rep_btn.pressed.connect(func():
			if GameState.spend_scrap(2):
				if slot_idx == 0:
					GameState.crafted_weapon["durability"] = mini(max_d, cur_d + 2)
				else:
					GameState.secondary_weapon["durability"] = mini(max_d, cur_d + 2)
				AudioSynth.play_craft()
				GameState.stats_changed.emit()
				GameState.toast_requested.emit("GUN-TAPE REPAIRED (+2 SHIELDS)!", Color("#52e068"))
				_refresh_all()
		)
		row.add_child(rep_btn)

func _refresh_stepper_tabs() -> void:
	_clear_children(_stepper_row)
	var labels: Array[String] = [
		"1: CHASSIS",
		"2: PAYLOAD",
		"3: GADGET",
		"4: THROWABLES & FORGE!"
	]
	for i in range(labels.size()):
		var step_num: int = i + 1
		var active: bool = (_wizard_step == step_num)
		var bg: Color = Color("#ffd23f") if active else Color("#d9ceb6")
		var tab := _make_btn("STEP " + labels[i], bg, INK, 12, 8, 5)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.pressed.connect(func():
			_wizard_step = step_num
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		_stepper_row.add_child(tab)
		if i < labels.size() - 1:
			var arr := Label.new()
			arr.text = "▶"
			arr.add_theme_color_override("font_color", Color("#ffd23f"))
			arr.add_theme_font_size_override("font_size", 12)
			_stepper_row.add_child(arr)

func _refresh_wizard_step_body(compiled: Dictionary) -> void:
	_clear_children(_step_body)

	if _wizard_step == 1:
		_add_step_banner("STEP 1 OF 4 — CHOOSE YOUR 2x4 CHASSIS FRAME", "Sets your weapon's silhouette, firing archetype, pellet count & base clip!")
		_build_part_grid("chassis", CHASSIS_ORDER, GameState.CHASSIS, _sel_chassis)
	elif _wizard_step == 2:
		_add_step_banner("STEP 2 OF 4 — MOUNT YOUR BREECH PAYLOAD CORE", "Supercharges ammo damage, splash radius, armor piercing & elemental effects!")
		_build_part_grid("payload", PAYLOAD_ORDER, GameState.PAYLOADS, _sel_payload)
	elif _wizard_step == 3:
		_add_step_banner("STEP 3 OF 4 — BOLT ON A TACTICAL 90s GADGET", "Adds Gun-Tape Shields, crit optics, Walkman overdrive, or oversized magazines!")
		_build_part_grid("gadget", GADGET_ORDER, GameState.GADGETS, _sel_gadget)
	else:
		_build_step4_throwables_and_summary(compiled)

func _add_step_banner(title_txt: String, sub_txt: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	_step_body.add_child(h)

	var tl := Label.new()
	tl.text = title_txt
	tl.add_theme_color_override("font_color", INK)
	tl.add_theme_font_size_override("font_size", 14)
	h.add_child(tl)

	var sl := Label.new()
	sl.text = "— " + sub_txt
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.clip_text = true
	sl.add_theme_color_override("font_color", Color("#5c4838"))
	sl.add_theme_font_size_override("font_size", 11)
	h.add_child(sl)

func _format_part_stats(category: String, part: Dictionary) -> String:
	if category == "chassis":
		var pel: int = int(part["pellets"])
		var pel_str: String = ("x%d PEL" % pel) if pel > 1 else ("%.1fx CRIT" % float(part["crit_bonus"]))
		return "DMG %d  •  %.2fs  •  CLIP %d  •  %d🛡  •  %s" % [
			int(part["dmg"]), float(part["rate"]), int(part["clip"]), int(part["dur"]), pel_str
		]
	elif category == "payload":
		var dm: int = roundi((float(part["dmg_mult"]) - 1.0) * 100.0)
		var rm: int = roundi((1.0 - float(part["rate_mult"])) * 100.0)
		var sp: int = roundi(float(part["splash_add"]))
		var dm_s: String = ("+%d%% DMG" % dm) if dm >= 0 else ("%d%% DMG" % dm)
		var rm_s: String = ("+%d%% SPD" % rm) if rm >= 0 else ("%d%% SPD" % rm)
		return "%s  •  %s  •  +%d BLAST  •  %.0f%% PIERCE" % [
			dm_s, rm_s, sp, float(part["armor_pierce"]) * 100.0
		]
	else:
		var dm2: int = roundi((float(part["dmg_mult"]) - 1.0) * 100.0)
		var cm2: int = roundi((float(part["clip_mult"]) - 1.0) * 100.0)
		var da: int = int(part["dur_add"])
		return "+%d%% DMG  •  +%d%% CLIP  •  +%d🛡 TAPE" % [dm2, cm2, da]

func _build_part_grid(category: String, order: Array[String], table: Dictionary, selected_id: String) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_step_body.add_child(grid)

	for p_id in order:
		if not table.has(p_id):
			continue
		var part: Dictionary = table[p_id]
		var unlocked: bool = GameState.is_part_unlocked(p_id)
		var is_sel: bool = (p_id == selected_id)
		var cost_s: int = int(part["cost_scrap"])

		var card_bg: Color = Color("#fff3bf") if is_sel else (Color("#faf4e4") if unlocked else Color("#cfc7b8"))
		var card_border: Color = Color("#ff9f1c") if is_sel else INK
		var card_bw: int = 4 if is_sel else 2

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_style(card_bg, card_border, card_bw, 8, 7, 6))
		grid.add_child(card)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		card.add_child(h)

		var icon_box := _PartIconCanvas.new()
		icon_box.category = category
		icon_box.part_id = p_id
		icon_box.locked = not unlocked
		icon_box.custom_minimum_size = Vector2(92, 92)
		h.add_child(icon_box)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		h.add_child(info_v)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 4)
		info_v.add_child(top_r)

		var name_l := Label.new()
		name_l.text = ("★ " if is_sel else "") + str(part["name"])
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.clip_text = true
		name_l.add_theme_color_override("font_color", INK)
		name_l.add_theme_font_size_override("font_size", 12)
		top_r.add_child(name_l)

		var cost_pill := PanelContainer.new()
		var pill_col: Color = Color("#ffd23f") if unlocked else Color("#e63946")
		cost_pill.add_theme_stylebox_override("panel", _make_style(pill_col, INK, 2, 5, 5, 1))
		top_r.add_child(cost_pill)
		var cost_l := Label.new()
		cost_l.text = ("FREE" if cost_s == 0 else "🔧 %d" % cost_s) if unlocked else ("🔒 LEG %d" % _part_unlock_leg(p_id))
		cost_l.add_theme_color_override("font_color", INK if unlocked else Color.WHITE)
		cost_l.add_theme_font_size_override("font_size", 11)
		cost_pill.add_child(cost_l)

		var stat_l := Label.new()
		stat_l.text = _format_part_stats(category, part)
		stat_l.clip_text = true
		stat_l.add_theme_color_override("font_color", Color("#1b4d7e") if unlocked else Color("#5c5349"))
		stat_l.add_theme_font_size_override("font_size", 10)
		info_v.add_child(stat_l)

		var desc_l := Label.new()
		if unlocked:
			desc_l.text = str(part["desc"])
			desc_l.add_theme_color_override("font_color", Color("#4a3828"))
		else:
			desc_l.text = "🔒 UNLOCKS AFTER CLEARING HIGHWAY LEG %d!" % _part_unlock_leg(p_id)
			desc_l.add_theme_color_override("font_color", Color("#b8252f"))
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desc_l.add_theme_font_size_override("font_size", 10)
		info_v.add_child(desc_l)

		# Full-card transparent click button overlay for crisp 1-click wizard picking!
		var click_overlay := Button.new()
		click_overlay.flat = true
		click_overlay.focus_mode = Control.FOCUS_NONE
		click_overlay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_overlay.modulate = Color(1, 1, 1, 0)
		card.add_child(click_overlay)
		click_overlay.pressed.connect(func():
			if not unlocked:
				AudioSynth.play_empty()
				GameState.toast_requested.emit("LOCKED BLUEPRINT! CLEAR LEG %d TO UNLOCK!" % _part_unlock_leg(p_id), Color("#ff595e"))
				return
			if category == "chassis":
				_sel_chassis = p_id
			elif category == "payload":
				_sel_payload = p_id
			elif category == "gadget":
				_sel_gadget = p_id
			AudioSynth.play_reload(false)
			_refresh_all()
		)

func _build_step4_throwables_and_summary(compiled: Dictionary) -> void:
	_add_step_banner("STEP 4 OF 4 — HOMEMADE THROWABLES, MIXTAPE & FINAL FORGE!", "Pick your road-bomb loadout, pack extra charges & review your 3-part 2x4 recipe!")

	# 1. 3 Illustrated Homemade Throwable Cards
	var th_row := HBoxContainer.new()
	th_row.add_theme_constant_override("separation", 8)
	_step_body.add_child(th_row)

	for t_id in THROWABLE_ORDER:
		var t_info: Dictionary = GameState.THROWABLES[t_id]
		var is_eq: bool = (GameState.throwable_type == t_id)
		var t_col: Color = t_info["color"] as Color

		var t_card := PanelContainer.new()
		t_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_card.add_theme_stylebox_override("panel", _make_style(
			Color("#fff3bf") if is_eq else Color("#faf4e4"),
			Color("#ff9f1c") if is_eq else INK,
			4 if is_eq else 2, 8, 8, 6
		))
		th_row.add_child(t_card)

		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 4)
		t_card.add_child(tv)

		var top_h := HBoxContainer.new()
		top_h.add_theme_constant_override("separation", 6)
		tv.add_child(top_h)

		var t_icon := _PartIconCanvas.new()
		t_icon.category = "throwable"
		t_icon.part_id = t_id
		t_icon.custom_minimum_size = Vector2(58, 58)
		top_h.add_child(t_icon)

		var meta_v := VBoxContainer.new()
		meta_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_h.add_child(meta_v)

		var t_name := Label.new()
		t_name.text = str(t_info["name"])
		t_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_name.add_theme_color_override("font_color", INK)
		t_name.add_theme_font_size_override("font_size", 11)
		meta_v.add_child(t_name)

		var t_stat := Label.new()
		t_stat.text = "DMG %d • RAD %d" % [int(t_info["dmg"]), int(t_info["radius"])]
		t_stat.add_theme_color_override("font_color", Color("#1b4d7e"))
		t_stat.add_theme_font_size_override("font_size", 10)
		meta_v.add_child(t_stat)

		var t_desc := Label.new()
		t_desc.text = str(t_info["desc"])
		t_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_desc.custom_minimum_size = Vector2(0, 32)
		t_desc.add_theme_color_override("font_color", Color("#4a3828"))
		t_desc.add_theme_font_size_override("font_size", 10)
		tv.add_child(t_desc)

		var eq_btn := _make_btn("★ ACTIVE BOMB" if is_eq else "EQUIP TYPE", t_col if is_eq else Color("#e2d8c0"), INK, 11, 6, 3)
		eq_btn.pressed.connect(func():
			GameState.throwable_type = t_id
			GameState.stats_changed.emit()
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		tv.add_child(eq_btn)

	# 2. Pack +1 Throwable Pouch Row & Car Radio Cassette Buff Selector
	var active_t: Dictionary = GameState.THROWABLES.get(GameState.throwable_type, GameState.THROWABLES["fizz_bomb"])
	var craft_s: int = int(active_t["craft_scrap"])

	var pouch_panel := PanelContainer.new()
	pouch_panel.add_theme_stylebox_override("panel", _make_style(Color("#faf4e4"), INK, 2, 7, 10, 6))
	_step_body.add_child(pouch_panel)

	var pouch_h := HBoxContainer.new()
	pouch_h.add_theme_constant_override("separation", 10)
	pouch_panel.add_child(pouch_h)

	var pouch_lbl := Label.new()
	pouch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pouch_lbl.text = "💣 THROWABLE POUCH: %d / %d (%s)" % [GameState.grenades, GameState.max_grenades, str(active_t["short"])]
	pouch_lbl.add_theme_color_override("font_color", INK)
	pouch_lbl.add_theme_font_size_override("font_size", 13)
	pouch_h.add_child(pouch_lbl)

	var can_pack: bool = (GameState.grenades < GameState.max_grenades) and GameState.can_afford_scrap(craft_s)
	var pack_txt: String = "POUCH FULL!" if GameState.grenades >= GameState.max_grenades else ("+1 PACK THROWABLE (🔧 %d SCRAP)" % craft_s)
	var pack_btn := _make_btn(pack_txt, Color("#ff9f1c"), INK, 12, 10, 4)
	pack_btn.disabled = not can_pack
	pack_btn.pressed.connect(func():
		if GameState.spend_scrap(craft_s):
			GameState.grenades = mini(GameState.max_grenades, GameState.grenades + 1)
			GameState.stats_changed.emit()
			AudioSynth.play_craft()
			GameState.toast_requested.emit("+1 %s PACKED!" % str(active_t["short"]), Color("#ff9f1c"))
			_refresh_all()
	)
	pouch_h.add_child(pack_btn)

	# Station Wagon Radio Cassette Strip
	var radio_row := HBoxContainer.new()
	radio_row.add_theme_constant_override("separation", 6)
	_step_body.add_child(radio_row)

	var rad_lbl := Label.new()
	rad_lbl.text = "📻 WAGON TAPE:"
	rad_lbl.add_theme_color_override("font_color", INK)
	rad_lbl.add_theme_font_size_override("font_size", 11)
	radio_row.add_child(rad_lbl)

	for rad_id in ["surf_spy", "skate_punk", "synth_cruise"]:
		var r_data: Dictionary = GameState.CAR_RADIOS[rad_id]
		var r_sel: bool = (GameState.car_radio_id == rad_id)
		var r_col: Color = r_data["color"] as Color
		var rb := _make_btn(
			("%s (%s)" % [str(r_data["name"]), str(r_data["desc"])]) if r_sel else str(r_data["name"]),
			r_col if r_sel else Color("#dfd6c0"),
			INK, 10, 7, 3
		)
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.tooltip_text = str(r_data["desc"])
		rb.pressed.connect(func():
			GameState.car_radio_id = rad_id
			GameState.stats_changed.emit()
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		radio_row.add_child(rb)

	# 3. Complete 3-Part Recipe Cost Breakdown Card!
	var c_part: Dictionary = GameState.CHASSIS[_sel_chassis]
	var p_part: Dictionary = GameState.PAYLOADS[_sel_payload]
	var g_part: Dictionary = GameState.GADGETS[_sel_gadget]
	var total_s: int = int(compiled["cost_scrap"])
	var can_buy: bool = GameState.can_afford_scrap(total_s)

	var rec_panel := PanelContainer.new()
	rec_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rec_panel.add_theme_stylebox_override("panel", _make_style(Color("#19344f"), INK, 3, 8, 12, 8))
	_step_body.add_child(rec_panel)

	var rec_v := VBoxContainer.new()
	rec_v.alignment = BoxContainer.ALIGNMENT_CENTER
	rec_v.add_theme_constant_override("separation", 5)
	rec_panel.add_child(rec_v)

	var breakdown_l := Label.new()
	breakdown_l.text = "[1] %s (🔧%d)   +   [2] %s (🔧%d)   +   [3] %s (🔧%d)" % [
		str(c_part["name"]), int(c_part["cost_scrap"]),
		str(p_part["name"]), int(p_part["cost_scrap"]),
		str(g_part["name"]), int(g_part["cost_scrap"])
	]
	breakdown_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	breakdown_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	breakdown_l.add_theme_color_override("font_color", Color("#b8ecff"))
	breakdown_l.add_theme_font_size_override("font_size", 12)
	rec_v.add_child(breakdown_l)

	var tot_l := Label.new()
	tot_l.text = "TOTAL COST: 🔧 %d SCRAP   —   YOU HAVE: 🔧 %d SCRAP %s" % [
		total_s, GameState.scrap, ("(READY TO FORGE!)" if can_buy else "(SCAVENGE MORE SCRAP!)")
	]
	tot_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tot_l.add_theme_color_override("font_color", Color("#52e068") if can_buy else Color("#ff6b6b"))
	tot_l.add_theme_font_size_override("font_size", 15)
	rec_v.add_child(tot_l)

func _refresh_bottom_action_bar(compiled: Dictionary) -> void:
	_clear_children(_bottom_bar)

	var back_btn := _make_btn("◀ BACK", Color("#dfd6c0"), INK, 12, 8, 5)
	back_btn.disabled = (_wizard_step <= 1)
	back_btn.pressed.connect(func():
		_wizard_step = maxi(1, _wizard_step - 1)
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	_bottom_bar.add_child(back_btn)

	var next_btn := _make_btn("NEXT ▶", Color("#ffd23f"), INK, 12, 8, 5)
	next_btn.disabled = (_wizard_step >= 4)
	next_btn.pressed.connect(func():
		_wizard_step = mini(4, _wizard_step + 1)
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	_bottom_bar.add_child(next_btn)

	var rand_btn := _make_btn("🎲 SCRAPHEAP RANDOMIZER", Color("#9b5de5"), Color.WHITE, 12, 9, 5)
	rand_btn.pressed.connect(_on_randomize_pressed)
	_bottom_bar.add_child(rand_btn)

	var total_cost: int = int(compiled["cost_scrap"])
	var all_unlocked: bool = (
		GameState.is_part_unlocked(_sel_chassis)
		and GameState.is_part_unlocked(_sel_payload)
		and GameState.is_part_unlocked(_sel_gadget)
	)
	var affordable: bool = all_unlocked and GameState.can_afford_scrap(total_cost)

	var forge_s2 := _make_btn("⚒️ FORGE -> SLOT 2 (🔧%d)" % total_cost, Color("#52e068"), INK, 12, 9, 5)
	forge_s2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	forge_s2.disabled = not affordable
	forge_s2.pressed.connect(func(): _forge_into_slot(0))
	_bottom_bar.add_child(forge_s2)

	var forge_s3 := _make_btn("⚒️ FORGE -> SLOT 3 (🔧%d)" % total_cost, Color("#4cc9f0"), INK, 12, 9, 5)
	forge_s3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	forge_s3.disabled = not affordable
	forge_s3.pressed.connect(func(): _forge_into_slot(1))
	_bottom_bar.add_child(forge_s3)

func _on_randomize_pressed() -> void:
	var rolled: Dictionary = GameState.roll_random_affordable_build()
	if rolled.is_empty():
		AudioSynth.play_empty()
		GameState.toast_requested.emit("NEED AT LEAST 🔧 10 SCRAP TO ROLL AN AFFORDABLE GUN!", Color("#ff595e"))
		return
	_sel_chassis = str(rolled["chassis_id"])
	_sel_payload = str(rolled["payload_id"])
	_sel_gadget = str(rolled["gadget_id"])
	_flash_color = Color("#9b5de5")
	_flash_timer = 0.30
	AudioSynth.play_rummage()
	GameState.toast_requested.emit("ROLLED: %s (🔧 %d SCRAP)!" % [str(rolled["name"]), int(rolled["cost_scrap"])], Color("#9b5de5"))
	_refresh_all()

func _forge_into_slot(slot_index: int) -> void:
	var compiled: Dictionary = GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)
	var cost_s: int = int(compiled["cost_scrap"])
	_suppress_refresh = true
	if not GameState.spend_scrap(cost_s):
		_suppress_refresh = false
		AudioSynth.play_empty()
		GameState.toast_requested.emit("NOT ENOUGH 2x4 SCRAP!", Color("#ff595e"))
		return

	var primary_was_empty: bool = GameState.crafted_weapon.is_empty()
	GameState.equip_crafted_weapon(compiled, slot_index)
	_suppress_refresh = false
	var landed_slot: int = 0 if (slot_index == 0 or primary_was_empty) else 1
	_compare_slot = landed_slot

	_flash_color = Color("#52e068") if landed_slot == 0 else Color("#4cc9f0")
	_flash_timer = 0.34
	AudioSynth.play_craft()

	var slot_name: String = "SLOT 2 (PRIMARY)" if landed_slot == 0 else "SLOT 3 (BACKUP)"
	GameState.toast_requested.emit("FORGED %s -> %s!" % [str(compiled["name"]), slot_name], _flash_color)
	_refresh_all()
