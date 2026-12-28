class_name ArmoryWizardView
extends Control

# 2x4 TACTICAL ARMORY — Streamlined Dark-Walnut Workbench (1120 x 624)
# - Calm dark-walnut & muted blueprint palette (ZERO rainbow bars, ZERO glaring white cards, ZERO broken emojis!)
# - Left Column: Live Painted Weapon Schematic + 4 Uniform Gold Stat Bars + Target Slot Toggle + ONE Primary Forge CTA!
# - Right Column: 4 Direct Category Tabs ([1] FRAME | [2] AMMO | [3] MOD | [4] BOMBS) + Spacious 2-Column Part Cards!

signal close_requested()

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
var _target_slot: int = 0 # 0 = Primary (Slot 2), 1 = Backup (Slot 3)

var _anim_t: float = 0.0
var _redraw_accum: float = 0.0
var _flash_timer: float = 0.0
var _flash_color: Color = UITheme.ACCENT_GOLD
var _suppress_refresh: bool = false

var _header_scrap_lbl: Label
var _header_cash_lbl: Label
var _preview_canvas: _BlueprintPreviewCanvas
var _gun_title_lbl: Label
var _archetype_lbl: Label
var _recipe_sub_lbl: Label
var _stats_box: VBoxContainer
var _slot_toggle_row: HBoxContainer
var _forge_btn: Button
var _repair_btn: Button
var _stepper_row: HBoxContainer
var _step_body: VBoxContainer

class _BlueprintPreviewCanvas extends Control:
	var owner_view: ArmoryWizardView = null

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_style_box(UITheme.make_box(Color("#0e1c2b"), UITheme.BORDER_SUBTLE, 2, 9, 0, 0), r)

		var gx: float = 20.0
		while gx < size.x - 4.0:
			draw_line(Vector2(gx, 2.0), Vector2(gx, size.y - 2.0), Color(0.28, 0.55, 0.78, 0.14), 1.0)
			gx += 20.0
		var gy: float = 20.0
		while gy < size.y - 4.0:
			draw_line(Vector2(2.0, gy), Vector2(size.x - 2.0, gy), Color(0.28, 0.55, 0.78, 0.14), 1.0)
			gy += 20.0

		if owner_view != null:
			WeaponRenderer.draw_weapon(
				self,
				Vector2(size.x * 0.5, size.y * 0.5),
				owner_view._sel_chassis,
				owner_view._sel_payload,
				owner_view._sel_gadget,
				0.96,
				true,
				owner_view._anim_t
			)
			if owner_view._flash_timer > 0.0:
				var alpha: float = clampf(owner_view._flash_timer / 0.30, 0.0, 1.0) * 0.32
				var fc: Color = owner_view._flash_color
				draw_style_box(UITheme.make_box(Color(fc.r, fc.g, fc.b, alpha), Color.TRANSPARENT, 0, 9, 0, 0), r)

class _PartIconCanvas extends Control:
	var category: String = "chassis"
	var part_id: String = "tube_cannon"
	var locked: bool = false

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var bg: Color = Color("#122233") if not locked else Color("#151210")
		draw_style_box(UITheme.make_box(bg, UITheme.BORDER_SUBTLE, 1, 7, 0, 0), r)

		var fit_scale: float = maxf(0.38, (minf(size.x, size.y) - 10.0) / 48.0)
		WeaponRenderer.draw_part_icon(self, size * 0.5, category, part_id, fit_scale)

		if locked:
			draw_style_box(UITheme.make_box(Color(0.05, 0.04, 0.04, 0.68), UITheme.BORDER_SUBTLE, 1, 7, 0, 0), r)
			var font: Font = UITheme.font_bold()
			var t_sz: Vector2 = font.get_string_size("LOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
			draw_string(font, Vector2((size.x - t_sz.x) * 0.5, size.y * 0.5 + 4.0), "LOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UITheme.TXT_SECONDARY)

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
		# If Primary is already forged and Backup is empty, default target to Backup Slot 3!
		if GameState.secondary_weapon.is_empty():
			_target_slot = 1

func _ready() -> void:
	custom_minimum_size = Vector2(1176, 628)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

	_build_skeleton()
	GameState.inventory_changed.connect(_on_state_updated)
	GameState.stats_changed.connect(_on_state_updated)
	_refresh_all()

func _exit_tree() -> void:
	if GameState.inventory_changed.is_connected(_on_state_updated):
		GameState.inventory_changed.disconnect(_on_state_updated)
	if GameState.stats_changed.is_connected(_on_state_updated):
		GameState.stats_changed.disconnect(_on_state_updated)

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

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_4:
			_wizard_step = (k - KEY_1) + 1
			AudioSynth.play_reload(false)
			_refresh_all()
			get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_style_box(UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_SUBTLE, 2, 12, 0, 0), Rect2(Vector2.ZERO, size))

func _part_unlock_leg(part_id: String) -> int:
	return 2 if (part_id == "roman_launcher" or part_id == "pop_rocks") else 1

func _build_skeleton() -> void:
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
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 16, 10))
	root_v.add_child(header_panel)

	var header_h := HBoxContainer.new()
	header_h.add_theme_constant_override("separation", 16)
	header_panel.add_child(header_h)

	var title_lbl := UITheme.style_label(Label.new(), 19, UITheme.TXT_PRIMARY, "title")
	title_lbl.text = "2x4 TACTICAL ARMORY"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_h.add_child(title_lbl)

	_header_scrap_lbl = UITheme.style_label(Label.new(), 15, UITheme.ACCENT_GOLD, "bold")
	header_h.add_child(_header_scrap_lbl)

	_header_cash_lbl = UITheme.style_label(Label.new(), 15, UITheme.ACCENT_SAGE, "bold")
	header_h.add_child(_header_cash_lbl)

	var close_btn := UITheme.make_close_btn("CLOSE [ESC]")
	close_btn.pressed.connect(func(): close_requested.emit())
	header_h.add_child(close_btn)

	# 2. MAIN 2-COLUMN WORKBENCH
	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 16)
	root_v.add_child(body_h)

	# ---- LEFT COLUMN (404px): PREVIEW + UNIFIED STATS + TARGET SLOT + FORGE CTA ----
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(404, 0)
	left_col.add_theme_constant_override("separation", 10)
	body_h.add_child(left_col)

	_preview_canvas = _BlueprintPreviewCanvas.new()
	_preview_canvas.owner_view = self
	_preview_canvas.custom_minimum_size = Vector2(404, 196)
	left_col.add_child(_preview_canvas)

	# Weapon Name & 4 Cohesive Stat Bars
	var stats_card := PanelContainer.new()
	stats_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_card.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 9, 14, 12))
	left_col.add_child(stats_card)

	var stats_inner := VBoxContainer.new()
	stats_inner.add_theme_constant_override("separation", 8)
	stats_card.add_child(stats_inner)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	stats_inner.add_child(title_row)

	_gun_title_lbl = UITheme.style_label(Label.new(), 16, UITheme.TXT_PRIMARY, "bold")
	_gun_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gun_title_lbl.clip_text = true
	title_row.add_child(_gun_title_lbl)

	_archetype_lbl = UITheme.style_label(Label.new(), 12, UITheme.ACCENT_STEEL, "bold")
	title_row.add_child(_archetype_lbl)

	_recipe_sub_lbl = UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "body")
	_recipe_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_inner.add_child(_recipe_sub_lbl)

	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 6)
	stats_inner.add_child(_stats_box)

	# Target Slot Selector & Single Forge CTA Card
	var forge_card := PanelContainer.new()
	forge_card.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 12, 10))
	left_col.add_child(forge_card)

	var forge_v := VBoxContainer.new()
	forge_v.add_theme_constant_override("separation", 8)
	forge_card.add_child(forge_v)

	var slot_head := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "bold")
	slot_head.text = "EQUIP TARGET SLOT (SLOT 1 IS ALWAYS FINGER GUNS):"
	forge_v.add_child(slot_head)

	_slot_toggle_row = HBoxContainer.new()
	_slot_toggle_row.add_theme_constant_override("separation", 8)
	forge_v.add_child(_slot_toggle_row)

	var cta_row := HBoxContainer.new()
	cta_row.add_theme_constant_override("separation", 8)
	forge_v.add_child(cta_row)

	_forge_btn = UITheme.make_primary_btn("FORGE WEAPON", 14, 14, 10)
	_forge_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_forge_btn.pressed.connect(_on_forge_pressed)
	cta_row.add_child(_forge_btn)

	var rand_btn := UITheme.make_neutral_btn("Randomize", false, 13, 12, 10)
	rand_btn.tooltip_text = "Roll a random affordable 3-part build"
	rand_btn.pressed.connect(_on_randomize_pressed)
	cta_row.add_child(rand_btn)

	_repair_btn = UITheme.make_neutral_btn("Repair Tape (+2) — 2 Scrap", false, 12, 10, 6)
	_repair_btn.visible = false
	_repair_btn.pressed.connect(_on_repair_selected_slot)
	forge_v.add_child(_repair_btn)

	# ---- RIGHT COLUMN (~664px): 4 DIRECT TABS + SPACIOUS 2-COLUMN CARDS ----
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	body_h.add_child(right_col)

	_stepper_row = HBoxContainer.new()
	_stepper_row.add_theme_constant_override("separation", 8)
	right_col.add_child(_stepper_row)

	var step_panel := PanelContainer.new()
	step_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	step_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 14, 12))
	right_col.add_child(step_panel)

	_step_body = VBoxContainer.new()
	_step_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step_body.add_theme_constant_override("separation", 10)
	step_panel.add_child(_step_body)

func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()

func _refresh_all() -> void:
	_header_scrap_lbl.text = "%d SCRAP" % GameState.scrap
	_header_cash_lbl.text = "$%d CASH" % GameState.cash

	var compiled: Dictionary = GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)
	_refresh_stats_panel(compiled)
	_refresh_slot_and_forge_controls(compiled)
	_refresh_stepper_tabs()
	_refresh_wizard_step_body()
	if _preview_canvas != null:
		_preview_canvas.queue_redraw()

func _refresh_stats_panel(compiled: Dictionary) -> void:
	_gun_title_lbl.text = str(compiled["name"])
	_archetype_lbl.text = str(compiled["archetype"])

	var c_name: String = str(GameState.CHASSIS[_sel_chassis]["name"])
	var p_name: String = str(GameState.PAYLOADS[_sel_payload]["name"])
	var g_name: String = str(GameState.GADGETS[_sel_gadget]["name"])
	_recipe_sub_lbl.text = "%s  +  %s  +  %s" % [c_name, p_name, g_name]

	_clear_children(_stats_box)

	var ref_wep: Dictionary = GameState.crafted_weapon if _target_slot == 0 else GameState.secondary_weapon
	var has_ref: bool = not ref_wep.is_empty()

	var new_dmg: float = float(compiled["damage"])
	var new_rps: float = 1.0 / maxf(0.05, float(compiled["fire_rate"]))
	var new_clip: float = float(compiled["clip_size"])
	var new_tape: float = float(compiled["durability"])

	var ref_dmg: float = float(ref_wep.get("damage", 0.0)) if has_ref else 0.0
	var ref_rps: float = (1.0 / maxf(0.05, float(ref_wep.get("fire_rate", 0.40)))) if has_ref else 0.0
	var ref_clip: float = float(ref_wep.get("clip_size", 0.0)) if has_ref else 0.0
	var ref_tape: float = float(ref_wep.get("max_durability", ref_wep.get("durability", 0.0))) if has_ref else 0.0

	_add_stat_bar_row("DAMAGE", "%d" % int(new_dmg), new_dmg / 150.0, new_dmg - ref_dmg, has_ref, false)
	_add_stat_bar_row("FIRE RATE", "%.1f/s" % new_rps, new_rps / 11.0, new_rps - ref_rps, has_ref, true)
	_add_stat_bar_row("MAGAZINE", "%d" % int(new_clip), new_clip / 34.0, new_clip - ref_clip, has_ref, false)
	_add_stat_bar_row("TAPE ARMOR", "%d" % int(new_tape), new_tape / 9.0, new_tape - ref_tape, has_ref, false)

func _add_stat_bar_row(label_txt: String, val_txt: String, ratio: float, delta_v: float, has_ref: bool, is_float: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_stats_box.add_child(row)

	var nl := UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "bold")
	nl.text = label_txt
	nl.custom_minimum_size = Vector2(88, 0)
	row.add_child(nl)

	var pb := ProgressBar.new()
	pb.max_value = 100.0
	pb.value = clampf(ratio * 100.0, 5.0, 100.0)
	pb.show_percentage = false
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.custom_minimum_size = Vector2(120, 11)
	pb.add_theme_stylebox_override("background", UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 4, 0, 0))
	pb.add_theme_stylebox_override("fill", UITheme.make_box(UITheme.ACCENT_GOLD, Color.TRANSPARENT, 0, 4, 0, 0))
	row.add_child(pb)

	var vl := UITheme.style_label(Label.new(), 13, UITheme.TXT_PRIMARY, "bold")
	vl.text = val_txt
	vl.custom_minimum_size = Vector2(46, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(vl)

	var dl := UITheme.style_label(Label.new(), 12, UITheme.TXT_DIM, "bold")
	dl.custom_minimum_size = Vector2(44, 0)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if not has_ref:
		dl.text = "NEW"
		dl.add_theme_color_override("font_color", UITheme.ACCENT_SAGE)
	elif absf(delta_v) < 0.05:
		dl.text = "—"
	elif delta_v > 0.0:
		dl.text = ("+%.1f" % delta_v) if is_float else ("+%d" % roundi(delta_v))
		dl.add_theme_color_override("font_color", UITheme.ACCENT_SAGE)
	else:
		dl.text = ("%.1f" % delta_v) if is_float else ("%d" % roundi(delta_v))
		dl.add_theme_color_override("font_color", UITheme.ACCENT_RUST)
	row.add_child(dl)

func _refresh_slot_and_forge_controls(compiled: Dictionary) -> void:
	_clear_children(_slot_toggle_row)

	for s_idx in [0, 1]:
		var wep: Dictionary = GameState.crafted_weapon if s_idx == 0 else GameState.secondary_weapon
		var prefix: String = "SLOT 2 (PRIMARY)" if s_idx == 0 else "SLOT 3 (BACKUP)"
		var sub: String = "Empty" if wep.is_empty() else str(wep.get("name", "Gun")).left(15)
		var b := UITheme.make_neutral_btn("%s\n%s" % [prefix, sub], _target_slot == s_idx, 11, 8, 5)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			_target_slot = s_idx
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		_slot_toggle_row.add_child(b)

	var total_cost: int = int(compiled["cost_scrap"])
	var all_unlocked: bool = (
		GameState.is_part_unlocked(_sel_chassis)
		and GameState.is_part_unlocked(_sel_payload)
		and GameState.is_part_unlocked(_sel_gadget)
	)
	var affordable: bool = all_unlocked and GameState.can_afford_scrap(total_cost)
	var slot_word: String = "SLOT 2" if _target_slot == 0 else "SLOT 3"
	_forge_btn.text = "FORGE TO %s  —  %d SCRAP" % [slot_word, total_cost]
	_forge_btn.disabled = not affordable

	var sel_wep: Dictionary = GameState.crafted_weapon if _target_slot == 0 else GameState.secondary_weapon
	if not sel_wep.is_empty():
		var cur_d: int = int(sel_wep.get("durability", 4))
		var max_d: int = maxi(cur_d, int(sel_wep.get("max_durability", cur_d)))
		if cur_d < max_d:
			_repair_btn.visible = true
			_repair_btn.text = "Repair %s Tape (%d/%d -> %d/%d) — 2 Scrap" % [slot_word, cur_d, max_d, mini(max_d, cur_d + 2), max_d]
			_repair_btn.disabled = not GameState.can_afford_scrap(2)
		else:
			_repair_btn.visible = false
	else:
		_repair_btn.visible = false

func _on_repair_selected_slot() -> void:
	if not GameState.spend_scrap(2):
		return
	var wep: Dictionary = GameState.crafted_weapon if _target_slot == 0 else GameState.secondary_weapon
	if not wep.is_empty():
		var cur_d: int = int(wep.get("durability", 4))
		var max_d: int = maxi(cur_d, int(wep.get("max_durability", cur_d)))
		wep["durability"] = mini(max_d, cur_d + 2)
		AudioSynth.play_craft()
		GameState.stats_changed.emit()
		_refresh_all()

func _refresh_stepper_tabs() -> void:
	_clear_children(_stepper_row)
	var labels: Array[String] = [
		"1. FRAME",
		"2. AMMO CORE",
		"3. GADGET MOD",
		"4. THROWABLES"
	]
	for i in range(labels.size()):
		var step_num: int = i + 1
		var active: bool = (_wizard_step == step_num)
		var tab := UITheme.make_neutral_btn(labels[i], active, 13, 12, 8)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.pressed.connect(func():
			_wizard_step = step_num
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		_stepper_row.add_child(tab)

func _refresh_wizard_step_body() -> void:
	_clear_children(_step_body)

	if _wizard_step == 1:
		_add_step_banner("Choose Weapon Frame", "Sets firing style, fire rate, and base magazine size.")
		_build_part_grid("chassis", CHASSIS_ORDER, GameState.CHASSIS, _sel_chassis)
	elif _wizard_step == 2:
		_add_step_banner("Choose Ammo Core", "Sets projectile damage, splash blast, and special status effects.")
		_build_part_grid("payload", PAYLOAD_ORDER, GameState.PAYLOADS, _sel_payload)
	elif _wizard_step == 3:
		_add_step_banner("Choose Tactical Mod", "Optional upgrade for extra tape armor, crit optics, or magazine size.")
		_build_part_grid("gadget", GADGET_ORDER, GameState.GADGETS, _sel_gadget)
	else:
		_build_step4_throwables()

func _add_step_banner(title_txt: String, sub_txt: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	_step_body.add_child(h)

	var tl := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	tl.text = title_txt
	h.add_child(tl)

	var sl := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	sl.text = "—  " + sub_txt
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.clip_text = true
	h.add_child(sl)

func _short_part_stat(category: String, part: Dictionary) -> String:
	if category == "chassis":
		var pel: int = int(part["pellets"])
		var extra: String = ("x%d Pellets" % pel) if pel > 1 else ("%.1fx Crit" % float(part["crit_bonus"]))
		return "DMG %d  •  Clip %d  •  %s" % [int(part["dmg"]), int(part["clip"]), extra]
	elif category == "payload":
		var dm: int = roundi((float(part["dmg_mult"]) - 1.0) * 100.0)
		var sp: int = roundi(float(part["splash_add"]))
		var dm_s: String = ("+%d%% DMG" % dm) if dm >= 0 else ("%d%% DMG" % dm)
		return "%s  •  +%d Blast  •  %.0f%% Pierce" % [dm_s, sp, float(part["armor_pierce"]) * 100.0]
	else:
		var dm2: int = roundi((float(part["dmg_mult"]) - 1.0) * 100.0)
		var cm2: int = roundi((float(part["clip_mult"]) - 1.0) * 100.0)
		var da: int = int(part["dur_add"])
		return "+%d%% DMG  •  +%d%% Clip  •  +%d Tape" % [dm2, cm2, da]

func _build_part_grid(category: String, order: Array[String], table: Dictionary, selected_id: String) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_step_body.add_child(grid)

	for p_id in order:
		if not table.has(p_id):
			continue
		var part: Dictionary = table[p_id]
		var unlocked: bool = GameState.is_part_unlocked(p_id)
		var is_sel: bool = (p_id == selected_id)
		var cost_s: int = int(part["cost_scrap"])

		var card_bg: Color = UITheme.BG_CARD_SEL if is_sel else (UITheme.BG_CARD if unlocked else UITheme.BG_CARD_LOCKED)
		var card_border: Color = UITheme.BORDER_GOLD if is_sel else UITheme.BORDER_SUBTLE
		var card_bw: int = 2 if is_sel else 1

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_box(card_bg, card_border, card_bw, 9, 10, 8))
		grid.add_child(card)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		card.add_child(h)

		var icon_box := _PartIconCanvas.new()
		icon_box.category = category
		icon_box.part_id = p_id
		icon_box.locked = not unlocked
		icon_box.custom_minimum_size = Vector2(72, 72)
		h.add_child(icon_box)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		h.add_child(info_v)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		info_v.add_child(top_r)

		var name_l := UITheme.style_label(
			Label.new(), 13,
			UITheme.ACCENT_GOLD if is_sel else (UITheme.TXT_PRIMARY if unlocked else UITheme.TXT_DIM),
			"bold"
		)
		name_l.text = str(part["name"])
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(name_l)

		var cost_l := UITheme.style_label(
			Label.new(), 12,
			UITheme.ACCENT_GOLD if unlocked else UITheme.TXT_DIM,
			"bold"
		)
		cost_l.text = ("FREE" if cost_s == 0 else "%d SCRAP" % cost_s) if unlocked else ("LEG %d" % _part_unlock_leg(p_id))
		top_r.add_child(cost_l)

		var stat_l := UITheme.style_label(
			Label.new(), 12,
			UITheme.ACCENT_STEEL if unlocked else UITheme.TXT_DIM,
			"bold"
		)
		stat_l.text = _short_part_stat(category, part)
		stat_l.clip_text = true
		info_v.add_child(stat_l)

		var desc_l := UITheme.style_label(
			Label.new(), 12,
			UITheme.TXT_SECONDARY if unlocked else UITheme.TXT_DIM,
			"body"
		)
		desc_l.text = str(part["desc"]) if unlocked else ("Unlocks after clearing Highway Leg %d." % _part_unlock_leg(p_id))
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_v.add_child(desc_l)

		var click_overlay := Button.new()
		click_overlay.flat = true
		click_overlay.focus_mode = Control.FOCUS_ALL
		click_overlay.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_overlay.modulate = Color(1, 1, 1, 0)
		card.add_child(click_overlay)
		click_overlay.pressed.connect(func():
			if not unlocked:
				AudioSynth.play_empty()
				GameState.toast_requested.emit("Unlocks after clearing Highway Leg %d." % _part_unlock_leg(p_id), UITheme.ACCENT_RUST)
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

func _build_step4_throwables() -> void:
	_add_step_banner("Homemade Road Bombs", "Select your active [G] throwable type and craft extra charges for the road.")

	var th_row := HBoxContainer.new()
	th_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	th_row.add_theme_constant_override("separation", 10)
	_step_body.add_child(th_row)

	for t_id in THROWABLE_ORDER:
		var t_info: Dictionary = GameState.THROWABLES[t_id]
		var is_eq: bool = (GameState.throwable_type == t_id)

		var t_card := PanelContainer.new()
		t_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_card.add_theme_stylebox_override("panel", UITheme.make_box(
			UITheme.BG_CARD_SEL if is_eq else UITheme.BG_CARD,
			UITheme.BORDER_GOLD if is_eq else UITheme.BORDER_SUBTLE,
			2 if is_eq else 1, 9, 12, 12
		))
		th_row.add_child(t_card)

		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 8)
		t_card.add_child(tv)

		var t_icon := _PartIconCanvas.new()
		t_icon.category = "throwable"
		t_icon.part_id = t_id
		t_icon.custom_minimum_size = Vector2(72, 72)
		t_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tv.add_child(t_icon)

		var t_name := UITheme.style_label(Label.new(), 15, UITheme.ACCENT_GOLD if is_eq else UITheme.TXT_PRIMARY, "bold")
		t_name.text = str(t_info["name"])
		t_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(t_name)

		var t_stat := UITheme.style_label(Label.new(), 12, UITheme.ACCENT_STEEL, "bold")
		t_stat.text = "DMG %d   •   BLAST %d" % [int(t_info["dmg"]), int(t_info["radius"])]
		t_stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tv.add_child(t_stat)

		var t_desc := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
		t_desc.text = str(t_info["desc"])
		t_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tv.add_child(t_desc)

		var eq_btn: Button = UITheme.make_neutral_btn("EQUIPPED" if is_eq else "SELECT BOMB", is_eq, 13, 10, 7)
		eq_btn.pressed.connect(func():
			GameState.throwable_type = t_id
			GameState.stats_changed.emit()
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		tv.add_child(eq_btn)

	var active_t: Dictionary = GameState.THROWABLES.get(GameState.throwable_type, GameState.THROWABLES["fizz_bomb"])
	var craft_s: int = int(active_t["craft_scrap"])

	var pouch_panel := PanelContainer.new()
	pouch_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 9, 14, 12))
	_step_body.add_child(pouch_panel)

	var pouch_h := HBoxContainer.new()
	pouch_h.add_theme_constant_override("separation", 12)
	pouch_panel.add_child(pouch_h)

	var pouch_lbl := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	pouch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pouch_lbl.text = "BOMB POUCH:  %d / %d  (%s)" % [GameState.grenades, GameState.max_grenades, str(active_t["short"])]
	pouch_h.add_child(pouch_lbl)

	var can_pack: bool = (GameState.grenades < GameState.max_grenades) and GameState.can_afford_scrap(craft_s)
	var pack_txt: String = "POUCH FULL" if GameState.grenades >= GameState.max_grenades else ("PACK +1 BOMB  —  %d SCRAP" % craft_s)
	var pack_btn := UITheme.make_primary_btn(pack_txt, 13, 14, 8)
	pack_btn.disabled = not can_pack
	pack_btn.pressed.connect(func():
		if GameState.spend_scrap(craft_s):
			GameState.grenades = mini(GameState.max_grenades, GameState.grenades + 1)
			GameState.stats_changed.emit()
			AudioSynth.play_craft()
			_refresh_all()
	)
	pouch_h.add_child(pack_btn)

func _on_randomize_pressed() -> void:
	var rolled: Dictionary = GameState.roll_random_affordable_build()
	if rolled.is_empty():
		AudioSynth.play_empty()
		GameState.toast_requested.emit("Need at least 10 Scrap to roll a full build.", UITheme.ACCENT_RUST)
		return
	_sel_chassis = str(rolled["chassis_id"])
	_sel_payload = str(rolled["payload_id"])
	_sel_gadget = str(rolled["gadget_id"])
	_flash_color = UITheme.ACCENT_STEEL
	_flash_timer = 0.28
	AudioSynth.play_rummage()
	_refresh_all()

func _on_forge_pressed() -> void:
	var compiled: Dictionary = GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)
	var cost_s: int = int(compiled["cost_scrap"])
	_suppress_refresh = true
	if not GameState.spend_scrap(cost_s):
		_suppress_refresh = false
		AudioSynth.play_empty()
		return

	var primary_was_empty: bool = GameState.crafted_weapon.is_empty()
	GameState.equip_crafted_weapon(compiled, _target_slot)
	_suppress_refresh = false
	var landed_slot: int = 0 if (_target_slot == 0 or primary_was_empty) else 1

	_flash_color = UITheme.ACCENT_GOLD
	_flash_timer = 0.32
	AudioSynth.play_craft()

	var slot_name: String = "SLOT 2 (PRIMARY)" if landed_slot == 0 else "SLOT 3 (BACKUP)"
	GameState.toast_requested.emit("Forged %s into %s!" % [str(compiled["name"]), slot_name], UITheme.ACCENT_GOLD)
	_refresh_all()
