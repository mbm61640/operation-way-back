class_name ArmoryWizardView
extends Control

## 2x4 TACTICAL ARMORY — Guided 4-Step Weapon Forge Wizard + Separate Road Bombs Supply Bench
## - Mode 1 ("forge"): True 4-Step Guided Weapon Assembly Wizard:
##     Step 1: Weapon Frame  ->  Step 2: Ammo Core  ->  Step 3: Gadget Mod  ->  Step 4: Review, Pick Slot & Forge
## - Mode 2 ("bombs"): Independent Homemade Road Bombs [G] Pouch & Recipe Bench (never numbered as a weapon step!)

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
var _armory_mode: String = "forge" # "forge" | "bombs"
var _wizard_step: int = 1          # 1..4 (1=Frame, 2=Ammo Core, 3=Gadget Mod, 4=Review & Forge)
var _max_reached_step: int = 1     # Progressive wizard reveal (1..4)
var _sel_chassis: String = "tube_cannon"
var _sel_payload: String = "mentos_fizz"
var _sel_gadget: String = "none"
var _target_slot: int = 0          # 0 = Primary (Slot 2), 1 = Backup (Slot 3)

var _anim_t: float = 0.0
var _redraw_accum: float = 0.0
var _flash_timer: float = 0.0
var _flash_color: Color = UITheme.ACCENT_GOLD
var _suppress_refresh: bool = false

var _mode_forge_btn: Button
var _mode_bombs_btn: Button
var _quick_repair_btn: Button
var _header_scrap_lbl: Label
var _header_cash_lbl: Label

var _forge_workspace: VBoxContainer
var _bombs_workspace: PanelContainer

var _stepper_row: HBoxContainer
var _preview_canvas: _BlueprintPreviewCanvas
var _gun_title_lbl: Label
var _archetype_lbl: Label
var _stage_note_lbl: Label
var _stats_box: VBoxContainer
var _checklist_box: VBoxContainer
var _running_cost_lbl: Label

var _step_body: VBoxContainer
var _footer_left_box: HBoxContainer
var _footer_hint_lbl: Label
var _footer_primary_btn: Button
var _bombs_body: VBoxContainer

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
				0.93,
				true,
				owner_view._anim_t,
				owner_view._wizard_step,
				owner_view._max_reached_step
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
	_armory_mode = "forge"
	_wizard_step = 1
	_max_reached_step = 1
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
		if GameState.secondary_weapon.is_empty():
			_target_slot = 1

func set_wizard_step(step_num: int) -> void:
	_armory_mode = "forge"
	_wizard_step = clampi(step_num, 1, 4)
	_max_reached_step = maxi(_max_reached_step, _wizard_step)
	if is_inside_tree():
		_refresh_all()

func set_armory_mode(mode_id: String) -> void:
	_armory_mode = "bombs" if mode_id == "bombs" else "forge"
	if is_inside_tree():
		_refresh_all()

func _ready() -> void:
	custom_minimum_size = Vector2(1184, 650)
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
		if _preview_canvas != null and _armory_mode == "forge":
			_preview_canvas.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if k >= KEY_1 and k <= KEY_4:
			set_wizard_step((k - KEY_1) + 1)
			AudioSynth.play_reload(false)
			get_viewport().set_input_as_handled()
		elif k == KEY_B or k == KEY_G:
			set_armory_mode("forge" if _armory_mode == "bombs" else "bombs")
			AudioSynth.play_reload(false)
			get_viewport().set_input_as_handled()

func _draw() -> void:
	draw_style_box(UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_SUBTLE, 2, 12, 0, 0), Rect2(Vector2.ZERO, size))

func _part_unlock_leg(part_id: String) -> int:
	return 2 if (part_id == "roman_launcher" or part_id == "pop_rocks") else 1

func _build_skeleton() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	margin.add_child(root_v)

	# 1. TOP HEADER BAR WITH SEPARATE MODE SWITCHER (WEAPON FORGE vs ROAD BOMBS [G])
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 14, 8))
	root_v.add_child(header_panel)

	var header_h := HBoxContainer.new()
	header_h.add_theme_constant_override("separation", 12)
	header_panel.add_child(header_h)

	var title_lbl := UITheme.style_label(Label.new(), 18, UITheme.TXT_PRIMARY, "title")
	title_lbl.text = "2x4 TACTICAL ARMORY"
	header_h.add_child(title_lbl)

	var mode_sep := ColorRect.new()
	mode_sep.color = UITheme.BORDER_SUBTLE
	mode_sep.custom_minimum_size = Vector2(1, 24)
	header_h.add_child(mode_sep)

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 6)
	header_h.add_child(mode_row)

	_mode_forge_btn = UITheme.make_neutral_btn("WEAPON FORGE WIZARD", true, 12, 12, 6)
	_mode_forge_btn.pressed.connect(func():
		_armory_mode = "forge"
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	mode_row.add_child(_mode_forge_btn)

	_mode_bombs_btn = UITheme.make_neutral_btn("ROAD BOMBS [G]", false, 12, 12, 6)
	_mode_bombs_btn.pressed.connect(func():
		_armory_mode = "bombs"
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	mode_row.add_child(_mode_bombs_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_h.add_child(spacer)

	_quick_repair_btn = UITheme.make_neutral_btn("REPAIR TAPE (2 SCRAP)", false, 12, 10, 5)
	_quick_repair_btn.visible = false
	_quick_repair_btn.pressed.connect(_on_quick_repair_pressed)
	header_h.add_child(_quick_repair_btn)

	_header_scrap_lbl = UITheme.style_label(Label.new(), 15, UITheme.ACCENT_GOLD, "bold")
	header_h.add_child(_header_scrap_lbl)

	_header_cash_lbl = UITheme.style_label(Label.new(), 15, UITheme.ACCENT_SAGE, "bold")
	header_h.add_child(_header_cash_lbl)

	var close_btn := UITheme.make_close_btn("CLOSE [ESC]")
	close_btn.pressed.connect(func(): close_requested.emit())
	header_h.add_child(close_btn)

	# 2A. WEAPON FORGE WIZARD WORKSPACE (Full-Width 4-Step Progress Track + 2-Column Body)
	_forge_workspace = VBoxContainer.new()
	_forge_workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_forge_workspace.add_theme_constant_override("separation", 10)
	root_v.add_child(_forge_workspace)

	_stepper_row = HBoxContainer.new()
	_stepper_row.add_theme_constant_override("separation", 6)
	_forge_workspace.add_child(_stepper_row)

	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 14)
	_forge_workspace.add_child(body_h)

	# ---- LEFT COLUMN (392px): STEP-AWARE BLUEPRINT + PROGRESSIVE STATS + 3-PART CHECKLIST ----
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(392, 0)
	left_col.add_theme_constant_override("separation", 8)
	body_h.add_child(left_col)

	_preview_canvas = _BlueprintPreviewCanvas.new()
	_preview_canvas.owner_view = self
	_preview_canvas.custom_minimum_size = Vector2(392, 184)
	left_col.add_child(_preview_canvas)

	var stats_card := PanelContainer.new()
	stats_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_card.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 9, 14, 10))
	left_col.add_child(stats_card)

	var stats_inner := VBoxContainer.new()
	stats_inner.add_theme_constant_override("separation", 7)
	stats_card.add_child(stats_inner)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	stats_inner.add_child(title_row)

	_gun_title_lbl = UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	_gun_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gun_title_lbl.clip_text = true
	title_row.add_child(_gun_title_lbl)

	_archetype_lbl = UITheme.style_label(Label.new(), 11, UITheme.ACCENT_STEEL, "bold")
	title_row.add_child(_archetype_lbl)

	_stage_note_lbl = UITheme.style_label(Label.new(), 11, UITheme.TXT_SECONDARY, "body")
	stats_inner.add_child(_stage_note_lbl)

	_stats_box = VBoxContainer.new()
	_stats_box.add_theme_constant_override("separation", 5)
	stats_inner.add_child(_stats_box)

	var div_line := ColorRect.new()
	div_line.color = UITheme.BORDER_SUBTLE
	div_line.custom_minimum_size = Vector2(0, 1)
	stats_inner.add_child(div_line)

	var chk_head := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "bold")
	chk_head.text = "3-PART ASSEMBLY CHECKLIST:"
	stats_inner.add_child(chk_head)

	_checklist_box = VBoxContainer.new()
	_checklist_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_checklist_box.add_theme_constant_override("separation", 4)
	stats_inner.add_child(_checklist_box)

	_running_cost_lbl = UITheme.style_label(Label.new(), 13, UITheme.ACCENT_GOLD, "bold")
	stats_inner.add_child(_running_cost_lbl)

	# ---- RIGHT COLUMN (~746px): ACTIVE WIZARD STEP BODY + PINNED BACK/NEXT/FORGE FOOTER ----
	var step_panel := PanelContainer.new()
	step_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	step_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	step_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 14, 10))
	body_h.add_child(step_panel)

	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 8)
	step_panel.add_child(right_v)

	_step_body = VBoxContainer.new()
	_step_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_step_body.add_theme_constant_override("separation", 8)
	right_v.add_child(_step_body)

	var foot_div := ColorRect.new()
	foot_div.color = UITheme.BORDER_SUBTLE
	foot_div.custom_minimum_size = Vector2(0, 1)
	right_v.add_child(foot_div)

	var footer_h := HBoxContainer.new()
	footer_h.add_theme_constant_override("separation", 10)
	right_v.add_child(footer_h)

	_footer_left_box = HBoxContainer.new()
	_footer_left_box.add_theme_constant_override("separation", 8)
	footer_h.add_child(_footer_left_box)

	_footer_hint_lbl = UITheme.style_label(Label.new(), 12, UITheme.TXT_DIM, "body")
	_footer_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_footer_hint_lbl.clip_text = true
	_footer_hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	footer_h.add_child(_footer_hint_lbl)

	_footer_primary_btn = UITheme.make_primary_btn("NEXT: AMMO CORE  ▶", 14, 18, 9)
	_footer_primary_btn.pressed.connect(_on_footer_primary_pressed)
	footer_h.add_child(_footer_primary_btn)

	# 2B. SEPARATE ROAD BOMBS [G] SUPPLY BENCH WORKSPACE
	_bombs_workspace = PanelContainer.new()
	_bombs_workspace.visible = false
	_bombs_workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bombs_workspace.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 16, 14))
	root_v.add_child(_bombs_workspace)

	_bombs_body = VBoxContainer.new()
	_bombs_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bombs_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bombs_body.add_theme_constant_override("separation", 12)
	_bombs_workspace.add_child(_bombs_body)

func _clear_children(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()

func _style_mode_btn(btn: Button, active: bool) -> void:
	btn.add_theme_font_override("font", UITheme.font_bold() if active else UITheme.font_body())
	var fg: Color = UITheme.ACCENT_GOLD if active else UITheme.TXT_SECONDARY
	var bg: Color = UITheme.BG_CARD_SEL if active else Color("#231d19")
	var br: Color = UITheme.BORDER_GOLD if active else UITheme.BORDER_SUBTLE
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_stylebox_override("normal", UITheme.make_box(bg, br, 2 if active else 1, 7, 12, 6))
	btn.add_theme_stylebox_override("hover", UITheme.make_box(UITheme.BG_CARD_HOVER, UITheme.BORDER_GOLD if active else UITheme.BORDER_HOVER, 2, 7, 12, 6))

func _find_damaged_slot() -> int:
	for idx in [0, 1]:
		var wep: Dictionary = GameState.crafted_weapon if idx == 0 else GameState.secondary_weapon
		if not wep.is_empty():
			var cur_d: int = int(wep.get("durability", 4))
			var max_d: int = maxi(cur_d, int(wep.get("max_durability", cur_d)))
			if cur_d < max_d:
				return idx
	return -1

func _on_quick_repair_pressed() -> void:
	var d_idx: int = _find_damaged_slot()
	if d_idx < 0 or not GameState.spend_scrap(2):
		return
	var wep: Dictionary = GameState.crafted_weapon if d_idx == 0 else GameState.secondary_weapon
	var cur_d: int = int(wep.get("durability", 4))
	var max_d: int = maxi(cur_d, int(wep.get("max_durability", cur_d)))
	wep["durability"] = mini(max_d, cur_d + 2)
	AudioSynth.play_craft()
	GameState.stats_changed.emit()
	_refresh_all()

func _compute_progressive_preview() -> Dictionary:
	var c: Dictionary = GameState.CHASSIS.get(_sel_chassis, GameState.CHASSIS["tube_cannon"])
	var include_p: bool = (_max_reached_step >= 2)
	var include_g: bool = (_max_reached_step >= 3)

	if include_p and include_g:
		return GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)

	var p: Dictionary = GameState.PAYLOADS.get(_sel_payload, GameState.PAYLOADS["mentos_fizz"])
	var dmg: float = float(c["dmg"]) * (float(p["dmg_mult"]) if include_p else 1.0)
	var rate: float = float(c["rate"]) * (float(p["rate_mult"]) if include_p else 1.0)
	var clip: int = int(c["clip"])
	var dur: int = int(c["dur"]) + (1 if GameState.has_relic("mood_ring") else 0)
	var cost: int = int(c["cost_scrap"]) + (int(p["cost_scrap"]) if include_p else 0)
	var w_name: String = (str(p["adj"]) + " " + str(c["noun"])) if include_p else str(c["name"])

	return {
		"name": w_name,
		"archetype": str(c["archetype"]),
		"damage": dmg,
		"fire_rate": maxf(0.06, rate),
		"clip_size": clip,
		"durability": dur,
		"cost_scrap": cost
	}

func _is_exact_build_already_in_target_slot() -> bool:
	var cur: Dictionary = GameState.crafted_weapon if _target_slot == 0 else GameState.secondary_weapon
	if cur.is_empty():
		return false
	return (
		str(cur.get("chassis_id", "")) == _sel_chassis
		and str(cur.get("payload_id", "")) == _sel_payload
		and str(cur.get("gadget_id", "")) == _sel_gadget
	)

func _refresh_all() -> void:
	_header_scrap_lbl.text = "%d SCRAP" % GameState.scrap
	_header_cash_lbl.text = "$%d CASH" % GameState.cash

	_mode_forge_btn.text = "WEAPON FORGE WIZARD"
	_mode_bombs_btn.text = "ROAD BOMBS [G]  (%d/%d)" % [GameState.grenades, GameState.max_grenades]
	_style_mode_btn(_mode_forge_btn, _armory_mode == "forge")
	_style_mode_btn(_mode_bombs_btn, _armory_mode == "bombs")

	var dmg_slot: int = _find_damaged_slot()
	if dmg_slot >= 0:
		var dw: Dictionary = GameState.crafted_weapon if dmg_slot == 0 else GameState.secondary_weapon
		var cd: int = int(dw.get("durability", 4))
		var md: int = maxi(cd, int(dw.get("max_durability", cd)))
		_quick_repair_btn.visible = true
		_quick_repair_btn.text = "REPAIR SLOT %d TAPE (%d/%d) — 2 SCRAP" % [dmg_slot + 2, cd, md]
		_quick_repair_btn.disabled = not GameState.can_afford_scrap(2)
	else:
		_quick_repair_btn.visible = false

	_forge_workspace.visible = (_armory_mode == "forge")
	_bombs_workspace.visible = (_armory_mode == "bombs")

	if _armory_mode == "bombs":
		_refresh_bombs_workspace()
		return

	var preview_data: Dictionary = _compute_progressive_preview()
	var full_compiled: Dictionary = GameState.assemble_weapon(_sel_chassis, _sel_payload, _sel_gadget)
	_refresh_stepper_track(full_compiled)
	_refresh_left_preview_panel(preview_data)
	_refresh_wizard_step_body(full_compiled)
	_refresh_wizard_footer(full_compiled)
	if _preview_canvas != null:
		_preview_canvas.queue_redraw()

func _refresh_stepper_track(full_compiled: Dictionary) -> void:
	_clear_children(_stepper_row)

	var c_part: Dictionary = GameState.CHASSIS[_sel_chassis]
	var p_part: Dictionary = GameState.PAYLOADS[_sel_payload]
	var g_part: Dictionary = GameState.GADGETS[_sel_gadget]
	var slot_txt: String = "Slot 2 Primary" if _target_slot == 0 else "Slot 3 Backup"

	var step_defs: Array = [
		{
			"num": 1,
			"title": "1. WEAPON FRAME",
			"sub": "%s  •  %d Scrap" % [str(c_part["name"]), int(c_part["cost_scrap"])]
		},
		{
			"num": 2,
			"title": "2. AMMO CORE",
			"sub": ("%s  •  %d Scrap" % [str(p_part["name"]), int(p_part["cost_scrap"])]) if _max_reached_step >= 2 else "Choose projectile next..."
		},
		{
			"num": 3,
			"title": "3. GADGET MOD",
			"sub": ("%s  •  %s" % [str(g_part["name"]), "FREE" if int(g_part["cost_scrap"]) == 0 else ("%d Scrap" % int(g_part["cost_scrap"]))]) if _max_reached_step >= 3 else "Optional attachment..."
		},
		{
			"num": 4,
			"title": "4. REVIEW & FORGE",
			"sub": ("%s  •  %d Scrap" % [slot_txt, int(full_compiled["cost_scrap"])]) if _max_reached_step >= 4 else "Pick slot & build weapon"
		}
	]

	for i in range(step_defs.size()):
		var sd: Dictionary = step_defs[i]
		var s_num: int = int(sd["num"])
		var is_cur: bool = (_wizard_step == s_num)
		var is_done: bool = (s_num < _wizard_step) or (s_num < _max_reached_step and not is_cur)

		var bg: Color = UITheme.BG_CARD_SEL if is_cur else (UITheme.BG_CARD if is_done else UITheme.BG_HEADER)
		var br: Color = UITheme.BORDER_GOLD if is_cur else (Color("#496b54") if is_done else UITheme.BORDER_SUBTLE)
		var bw: int = 2 if is_cur else 1

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_box(bg, br, bw, 8, 10, 6))
		_stepper_row.add_child(card)

		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 1)
		card.add_child(v)

		var top_col: Color = UITheme.ACCENT_GOLD if is_cur else (UITheme.ACCENT_SAGE if is_done else UITheme.TXT_DIM)
		var prefix: String = "● " if is_cur else ("✓ " if is_done else "○ ")
		var top_l := UITheme.style_label(Label.new(), 12, top_col, "bold")
		top_l.text = prefix + str(sd["title"])
		top_l.clip_text = true
		v.add_child(top_l)

		var sub_col: Color = UITheme.TXT_PRIMARY if (is_cur or is_done) else UITheme.TXT_DIM
		var sub_l := UITheme.style_label(Label.new(), 11, sub_col, "body")
		sub_l.text = str(sd["sub"])
		sub_l.clip_text = true
		sub_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		v.add_child(sub_l)

		var click_b := Button.new()
		click_b.flat = true
		click_b.focus_mode = Control.FOCUS_ALL
		click_b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_b.modulate = Color(1, 1, 1, 0)
		card.add_child(click_b)
		click_b.pressed.connect(func():
			set_wizard_step(s_num)
			AudioSynth.play_reload(false)
		)

		if i < step_defs.size() - 1:
			var arr := UITheme.style_label(
				Label.new(),
				14,
				UITheme.ACCENT_GOLD if is_cur else (UITheme.ACCENT_SAGE if is_done else UITheme.TXT_DIM),
				"bold"
			)
			arr.text = "▶"
			arr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_stepper_row.add_child(arr)

func _refresh_left_preview_panel(preview_data: Dictionary) -> void:
	_gun_title_lbl.text = str(preview_data["name"])
	_archetype_lbl.text = str(preview_data["archetype"])

	if _max_reached_step == 1:
		_stage_note_lbl.text = "Showing Frame base stats (add Ammo Core in Step 2)"
	elif _max_reached_step == 2:
		_stage_note_lbl.text = "Showing Frame + Ammo Core stats (add Mod in Step 3)"
	else:
		_stage_note_lbl.text = "Complete 3-part weapon stats"

	_clear_children(_stats_box)

	var ref_wep: Dictionary = GameState.crafted_weapon if _target_slot == 0 else GameState.secondary_weapon
	var has_ref: bool = not ref_wep.is_empty()

	var new_dmg: float = float(preview_data["damage"])
	var new_rps: float = 1.0 / maxf(0.05, float(preview_data["fire_rate"]))
	var new_clip: float = float(preview_data["clip_size"])
	var new_tape: float = float(preview_data["durability"])

	var ref_dmg: float = float(ref_wep.get("damage", 0.0)) if has_ref else 0.0
	var ref_rps: float = (1.0 / maxf(0.05, float(ref_wep.get("fire_rate", 0.40)))) if has_ref else 0.0
	var ref_clip: float = float(ref_wep.get("clip_size", 0.0)) if has_ref else 0.0
	var ref_tape: float = float(ref_wep.get("max_durability", ref_wep.get("durability", 0.0))) if has_ref else 0.0

	_add_stat_bar_row("DAMAGE", "%d" % roundi(new_dmg), new_dmg / 150.0, new_dmg - ref_dmg, has_ref, false)
	_add_stat_bar_row("FIRE RATE", "%.1f/s" % new_rps, new_rps / 11.0, new_rps - ref_rps, has_ref, true)
	_add_stat_bar_row("MAGAZINE", "%d" % roundi(new_clip), new_clip / 34.0, new_clip - ref_clip, has_ref, false)
	_add_stat_bar_row("TAPE ARMOR", "%d" % roundi(new_tape), new_tape / 9.0, new_tape - ref_tape, has_ref, false)

	_clear_children(_checklist_box)
	var c_part: Dictionary = GameState.CHASSIS[_sel_chassis]
	var p_part: Dictionary = GameState.PAYLOADS[_sel_payload]
	var g_part: Dictionary = GameState.GADGETS[_sel_gadget]

	_add_checklist_row(1, "1. Frame:", str(c_part["name"]), "%d SCRAP" % int(c_part["cost_scrap"]), true)
	_add_checklist_row(
		2,
		"2. Ammo:",
		str(p_part["name"]) if _max_reached_step >= 2 else "Select in Step 2...",
		("%d SCRAP" % int(p_part["cost_scrap"])) if _max_reached_step >= 2 else "—",
		_max_reached_step >= 2
	)
	var g_cost: int = int(g_part["cost_scrap"])
	_add_checklist_row(
		3,
		"3. Mod:",
		str(g_part["name"]) if _max_reached_step >= 3 else "Select in Step 3...",
		("FREE" if g_cost == 0 else "%d SCRAP" % g_cost) if _max_reached_step >= 3 else "—",
		_max_reached_step >= 3
	)

	var run_cost: int = int(preview_data["cost_scrap"])
	_running_cost_lbl.text = "BUILD COST SO FAR:  %d SCRAP   (Wallet: %d)" % [run_cost, GameState.scrap]

func _add_checklist_row(step_idx: int, slot_lbl: String, val_txt: String, cost_txt: String, filled: bool) -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 6)
	_checklist_box.add_child(r)

	var is_cur: bool = (_wizard_step == step_idx)
	var mark: String = "●" if is_cur else ("✓" if filled else "○")
	var m_col: Color = UITheme.ACCENT_GOLD if is_cur else (UITheme.ACCENT_SAGE if filled else UITheme.TXT_DIM)

	var sl := UITheme.style_label(Label.new(), 12, m_col, "bold")
	sl.text = "%s %s" % [mark, slot_lbl]
	sl.custom_minimum_size = Vector2(78, 0)
	r.add_child(sl)

	var vl := UITheme.style_label(Label.new(), 12, UITheme.TXT_PRIMARY if filled else UITheme.TXT_DIM, "bold" if is_cur else "body")
	vl.text = val_txt
	vl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vl.clip_text = true
	r.add_child(vl)

	var cl := UITheme.style_label(Label.new(), 12, UITheme.ACCENT_GOLD if filled else UITheme.TXT_DIM, "bold")
	cl.text = cost_txt
	r.add_child(cl)

func _add_stat_bar_row(label_txt: String, val_txt: String, ratio: float, delta_v: float, has_ref: bool, is_float: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_stats_box.add_child(row)

	var nl := UITheme.style_label(Label.new(), 11, UITheme.TXT_SECONDARY, "bold")
	nl.text = label_txt
	nl.custom_minimum_size = Vector2(84, 0)
	row.add_child(nl)

	var pb := ProgressBar.new()
	pb.max_value = 100.0
	pb.value = clampf(ratio * 100.0, 5.0, 100.0)
	pb.show_percentage = false
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pb.custom_minimum_size = Vector2(110, 10)
	pb.add_theme_stylebox_override("background", UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 4, 0, 0))
	pb.add_theme_stylebox_override("fill", UITheme.make_box(UITheme.ACCENT_GOLD, Color.TRANSPARENT, 0, 4, 0, 0))
	row.add_child(pb)

	var vl := UITheme.style_label(Label.new(), 12, UITheme.TXT_PRIMARY, "bold")
	vl.text = val_txt
	vl.custom_minimum_size = Vector2(44, 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(vl)

	var dl := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "bold")
	dl.custom_minimum_size = Vector2(42, 0)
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

func _refresh_wizard_step_body(full_compiled: Dictionary) -> void:
	_clear_children(_step_body)

	if _wizard_step == 1:
		_add_step_banner("STEP 1 OF 4", "Choose Weapon Frame", "Sets firing style, fire rate, and base magazine size.")
		_build_part_grid("chassis", CHASSIS_ORDER, GameState.CHASSIS, _sel_chassis)
	elif _wizard_step == 2:
		_add_step_banner("STEP 2 OF 4", "Choose Ammo Core", "Sets projectile damage, splash blast, and armor-piercing effects.")
		_build_part_grid("payload", PAYLOAD_ORDER, GameState.PAYLOADS, _sel_payload)
	elif _wizard_step == 3:
		_add_step_banner("STEP 3 OF 4", "Choose Tactical Mod", "Optional attachment for extra tape shields, crit optics, or clip size.")
		_build_part_grid("gadget", GADGET_ORDER, GameState.GADGETS, _sel_gadget)
	else:
		_add_step_banner("STEP 4 OF 4", "Review Build & Choose Equip Slot", "Confirm your 3 parts, pick Slot 2 or 3, and forge!")
		_build_step4_review_and_forge(full_compiled)

func _add_step_banner(badge_txt: String, title_txt: String, sub_txt: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	_step_body.add_child(h)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.ACCENT_GOLD, UITheme.BORDER_DARK, 1, 5, 8, 2))
	h.add_child(pill)
	var pl := UITheme.style_label(Label.new(), 11, UITheme.TXT_DARK_INK, "bold")
	pl.text = badge_txt
	pill.add_child(pl)

	var tl := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	tl.text = title_txt
	h.add_child(tl)

	var sl := UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "body")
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
	grid.add_theme_constant_override("v_separation", 8)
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
		card.add_theme_stylebox_override("panel", UITheme.make_box(card_bg, card_border, card_bw, 9, 10, 7))
		grid.add_child(card)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		card.add_child(h)

		var icon_box := _PartIconCanvas.new()
		icon_box.category = category
		icon_box.part_id = p_id
		icon_box.locked = not unlocked
		icon_box.custom_minimum_size = Vector2(68, 68)
		icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(icon_box)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 2)
		h.add_child(info_v)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		info_v.add_child(top_r)

		var name_l := UITheme.style_label(
			Label.new(), 13,
			UITheme.ACCENT_GOLD if is_sel else (UITheme.TXT_PRIMARY if unlocked else UITheme.TXT_DIM),
			"bold"
		)
		name_l.text = ("✓ " + str(part["name"])) if is_sel else str(part["name"])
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
			Label.new(), 11,
			UITheme.ACCENT_STEEL if unlocked else UITheme.TXT_DIM,
			"bold"
		)
		stat_l.text = _short_part_stat(category, part)
		stat_l.clip_text = true
		info_v.add_child(stat_l)

		var desc_l := UITheme.style_label(
			Label.new(), 11,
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

func _build_step4_review_and_forge(full_compiled: Dictionary) -> void:
	var review_v := VBoxContainer.new()
	review_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	review_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	review_v.add_theme_constant_override("separation", 10)
	_step_body.add_child(review_v)

	# 1. 3-PART RECIPE SUMMARY STRIP WITH ONE-CLICK [CHANGE] LINKS
	var rec_head := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "bold")
	rec_head.text = "SELECTED 3-PART WEAPON RECIPE:"
	review_v.add_child(rec_head)

	var parts_row := HBoxContainer.new()
	parts_row.add_theme_constant_override("separation", 8)
	review_v.add_child(parts_row)

	var c_part: Dictionary = GameState.CHASSIS[_sel_chassis]
	var p_part: Dictionary = GameState.PAYLOADS[_sel_payload]
	var g_part: Dictionary = GameState.GADGETS[_sel_gadget]
	var recipe_cards: Array = [
		{"step": 1, "cat": "chassis", "id": _sel_chassis, "eyebrow": "1. WEAPON FRAME", "name": str(c_part["name"]), "cost": int(c_part["cost_scrap"])},
		{"step": 2, "cat": "payload", "id": _sel_payload, "eyebrow": "2. AMMO CORE", "name": str(p_part["name"]), "cost": int(p_part["cost_scrap"])},
		{"step": 3, "cat": "gadget", "id": _sel_gadget, "eyebrow": "3. GADGET MOD", "name": str(g_part["name"]), "cost": int(g_part["cost_scrap"])}
	]

	for rc_item in recipe_cards:
		var rc: Dictionary = rc_item
		var p_card := PanelContainer.new()
		p_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_card.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 8, 10, 8))
		parts_row.add_child(p_card)

		var pv := VBoxContainer.new()
		pv.add_theme_constant_override("separation", 6)
		p_card.add_child(pv)

		var top_h := HBoxContainer.new()
		pv.add_child(top_h)
		var eb := UITheme.style_label(Label.new(), 11, UITheme.ACCENT_SAGE, "bold")
		eb.text = "✓ " + str(rc["eyebrow"])
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_h.add_child(eb)

		var edit_b := UITheme.make_neutral_btn("Edit", false, 11, 8, 2)
		var jump_step: int = int(rc["step"])
		edit_b.pressed.connect(func():
			set_wizard_step(jump_step)
			AudioSynth.play_reload(false)
		)
		top_h.add_child(edit_b)

		var mid_h := HBoxContainer.new()
		mid_h.add_theme_constant_override("separation", 8)
		pv.add_child(mid_h)

		var ic := _PartIconCanvas.new()
		ic.category = str(rc["cat"])
		ic.part_id = str(rc["id"])
		ic.custom_minimum_size = Vector2(48, 48)
		mid_h.add_child(ic)

		var nv := VBoxContainer.new()
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nv.add_theme_constant_override("separation", 2)
		mid_h.add_child(nv)

		var nl := UITheme.style_label(Label.new(), 12, UITheme.TXT_PRIMARY, "bold")
		nl.text = str(rc["name"])
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nv.add_child(nl)

		var c_val: int = int(rc["cost"])
		var cl := UITheme.style_label(Label.new(), 12, UITheme.ACCENT_GOLD, "bold")
		cl.text = "FREE" if c_val == 0 else ("%d SCRAP" % c_val)
		nv.add_child(cl)

	# 2. CHOOSE EQUIP TARGET SLOT (SLOT 2 PRIMARY vs SLOT 3 BACKUP)
	var slot_head := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "bold")
	slot_head.text = "CHOOSE EQUIP DESTINATION (SLOT 1 IS ALWAYS YOUR FINGER GUNS):"
	review_v.add_child(slot_head)

	var slots_row := HBoxContainer.new()
	slots_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slots_row.add_theme_constant_override("separation", 10)
	review_v.add_child(slots_row)

	for s_idx in [0, 1]:
		var is_sel_slot: bool = (_target_slot == s_idx)
		var cur_wep: Dictionary = GameState.crafted_weapon if s_idx == 0 else GameState.secondary_weapon
		var slot_title: String = "SLOT 2 — PRIMARY WEAPON [Key 2]" if s_idx == 0 else "SLOT 3 — BACKUP WEAPON [Key 3]"

		var s_card := PanelContainer.new()
		s_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		s_card.add_theme_stylebox_override("panel", UITheme.make_box(
			UITheme.BG_CARD_SEL if is_sel_slot else UITheme.BG_CARD,
			UITheme.BORDER_GOLD if is_sel_slot else UITheme.BORDER_SUBTLE,
			2 if is_sel_slot else 1, 9, 12, 10
		))
		slots_row.add_child(s_card)

		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 6)
		s_card.add_child(sv)

		var sh := HBoxContainer.new()
		sv.add_child(sh)

		var st_l := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_GOLD if is_sel_slot else UITheme.TXT_PRIMARY, "bold")
		st_l.text = slot_title
		st_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sh.add_child(st_l)

		var badge_l := UITheme.style_label(Label.new(), 11, UITheme.ACCENT_GOLD if is_sel_slot else UITheme.TXT_DIM, "bold")
		badge_l.text = "SELECTED" if is_sel_slot else "CLICK TO TARGET"
		sh.add_child(badge_l)

		if cur_wep.is_empty():
			var emp_l := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_SAGE if is_sel_slot else UITheme.TXT_SECONDARY, "bold")
			emp_l.text = "Empty Slot — Ready for New Weapon"
			sv.add_child(emp_l)

			var emp_sub := UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "body")
			emp_sub.text = "Forging here equips your new gun directly to keyboard [%d]." % (s_idx + 2)
			emp_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sv.add_child(emp_sub)
		else:
			var cur_d: int = int(cur_wep.get("durability", 4))
			var max_d: int = maxi(cur_d, int(cur_wep.get("max_durability", cur_d)))
			var eq_l := UITheme.style_label(Label.new(), 13, UITheme.TXT_PRIMARY, "bold")
			eq_l.text = "Currently Equipped:  %s" % str(cur_wep.get("name", "2x4 Gun"))
			eq_l.clip_text = true
			sv.add_child(eq_l)

			var eq_sub := UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "body")
			var action_note: String = "Matches current build!" if (is_sel_slot and _is_exact_build_already_in_target_slot()) else "Forging here replaces this weapon."
			eq_sub.text = "DMG %d  •  Tape Shields %d/%d  •  %s" % [int(cur_wep.get("damage", 30)), cur_d, max_d, action_note]
			eq_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sv.add_child(eq_sub)

		var pick_btn := Button.new()
		pick_btn.flat = true
		pick_btn.focus_mode = Control.FOCUS_ALL
		pick_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pick_btn.modulate = Color(1, 1, 1, 0)
		s_card.add_child(pick_btn)
		pick_btn.pressed.connect(func():
			_target_slot = s_idx
			AudioSynth.play_reload(false)
			_refresh_all()
		)

	# 3. CLEAR COST & WALLET MATH BANNER
	var total_cost: int = int(full_compiled["cost_scrap"])
	var rem_scrap: int = GameState.scrap - total_cost
	var cost_bar := PanelContainer.new()
	cost_bar.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 8, 14, 9))
	review_v.add_child(cost_bar)

	var cost_h := HBoxContainer.new()
	cost_h.add_theme_constant_override("separation", 12)
	cost_bar.add_child(cost_h)

	var cost_left := UITheme.style_label(Label.new(), 14, UITheme.ACCENT_GOLD, "bold")
	cost_left.text = "TOTAL FORGE COST:  %d SCRAP" % total_cost
	cost_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_h.add_child(cost_left)

	var cost_right := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_SAGE if rem_scrap >= 0 else UITheme.ACCENT_RUST, "bold")
	if _is_exact_build_already_in_target_slot():
		cost_right.text = "✓ ALREADY FORGED & EQUIPPED IN SLOT %d" % (_target_slot + 2)
	elif rem_scrap >= 0:
		cost_right.text = "YOUR SCRAP: %d   →   %d SCRAP LEFT AFTER FORGE" % [GameState.scrap, rem_scrap]
	else:
		cost_right.text = "NEED %d MORE SCRAP  (Try Stripped-Down Mod or cheaper Frame)" % abs(rem_scrap)
	cost_h.add_child(cost_right)

func _refresh_wizard_footer(full_compiled: Dictionary) -> void:
	_clear_children(_footer_left_box)

	if _wizard_step > 1:
		var back_names: Array[String] = ["", "", "◀  BACK: FRAME", "◀  BACK: AMMO CORE", "◀  BACK: GADGET MOD"]
		var back_btn := UITheme.make_neutral_btn(back_names[_wizard_step], false, 13, 12, 8)
		back_btn.pressed.connect(func():
			_wizard_step = maxi(1, _wizard_step - 1)
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		_footer_left_box.add_child(back_btn)

	var rand_btn := UITheme.make_neutral_btn("Randomize Build", false, 13, 12, 8)
	rand_btn.tooltip_text = "Roll a random affordable 3-part build and preview it in Step 4"
	rand_btn.pressed.connect(_on_randomize_pressed)
	_footer_left_box.add_child(rand_btn)

	if _wizard_step == 4 and _is_exact_build_already_in_target_slot() and GameState.secondary_weapon.is_empty() and _target_slot == 0:
		var backup_btn := UITheme.make_neutral_btn("Build Backup Gun (Slot 3) ▶", false, 13, 12, 8)
		backup_btn.pressed.connect(func():
			_target_slot = 1
			_wizard_step = 1
			_max_reached_step = 1
			AudioSynth.play_reload(false)
			_refresh_all()
		)
		_footer_left_box.add_child(backup_btn)

	if _wizard_step == 1:
		_footer_hint_lbl.text = "Keys [1–4] jump steps  •  [B] Road Bombs"
		_footer_primary_btn.text = "NEXT: AMMO CORE  ▶"
		_footer_primary_btn.disabled = false
	elif _wizard_step == 2:
		_footer_hint_lbl.text = ""
		_footer_primary_btn.text = "NEXT: GADGET MOD  ▶"
		_footer_primary_btn.disabled = false
	elif _wizard_step == 3:
		_footer_hint_lbl.text = ""
		_footer_primary_btn.text = "NEXT: REVIEW & FORGE  ▶"
		_footer_primary_btn.disabled = false
	else:
		var total_cost: int = int(full_compiled["cost_scrap"])
		var all_unlocked: bool = (
			GameState.is_part_unlocked(_sel_chassis)
			and GameState.is_part_unlocked(_sel_payload)
			and GameState.is_part_unlocked(_sel_gadget)
		)
		var already_same: bool = _is_exact_build_already_in_target_slot()
		var affordable: bool = all_unlocked and GameState.can_afford_scrap(total_cost) and not already_same
		var slot_word: String = "SLOT 2" if _target_slot == 0 else "SLOT 3"
		_footer_hint_lbl.text = ""
		if already_same:
			_footer_primary_btn.text = "✓ EQUIPPED IN %s" % slot_word
		else:
			_footer_primary_btn.text = "FORGE TO %s  —  %d SCRAP" % [slot_word, total_cost]
		_footer_primary_btn.disabled = not affordable

func _on_footer_primary_pressed() -> void:
	if _wizard_step < 4:
		set_wizard_step(_wizard_step + 1)
		AudioSynth.play_reload(false)
	else:
		_on_forge_pressed()

func _refresh_bombs_workspace() -> void:
	_clear_children(_bombs_body)

	var head_h := HBoxContainer.new()
	head_h.add_theme_constant_override("separation", 12)
	_bombs_body.add_child(head_h)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.ACCENT_SAGE, UITheme.BORDER_DARK, 1, 5, 8, 2))
	head_h.add_child(pill)
	var pl := UITheme.style_label(Label.new(), 11, UITheme.TXT_DARK_INK, "bold")
	pl.text = "STANDALONE POUCH [G]"
	pill.add_child(pl)

	var tl := UITheme.style_label(Label.new(), 16, UITheme.TXT_PRIMARY, "bold")
	tl.text = "Homemade Road Bombs"
	head_h.add_child(tl)

	var sl := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	sl.text = "—  Separate from your crafted guns! Tossed with [G] on the highway to clear traffic & incoming rockets."
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.clip_text = true
	head_h.add_child(sl)

	var th_row := HBoxContainer.new()
	th_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	th_row.add_theme_constant_override("separation", 14)
	_bombs_body.add_child(th_row)

	for t_id in THROWABLE_ORDER:
		var t_info: Dictionary = GameState.THROWABLES[t_id]
		var is_eq: bool = (GameState.throwable_type == t_id)

		var t_card := PanelContainer.new()
		t_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_card.add_theme_stylebox_override("panel", UITheme.make_box(
			UITheme.BG_CARD_SEL if is_eq else UITheme.BG_CARD,
			UITheme.BORDER_GOLD if is_eq else UITheme.BORDER_SUBTLE,
			2 if is_eq else 1, 9, 16, 14
		))
		th_row.add_child(t_card)

		var tv := VBoxContainer.new()
		tv.add_theme_constant_override("separation", 10)
		t_card.add_child(tv)

		var t_icon := _PartIconCanvas.new()
		t_icon.category = "throwable"
		t_icon.part_id = t_id
		t_icon.custom_minimum_size = Vector2(88, 88)
		t_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tv.add_child(t_icon)

		var t_name := UITheme.style_label(Label.new(), 16, UITheme.ACCENT_GOLD if is_eq else UITheme.TXT_PRIMARY, "bold")
		t_name.text = str(t_info["name"])
		t_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(t_name)

		var t_stat := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_STEEL, "bold")
		t_stat.text = "BLAST DMG %d   •   RADIUS %d   •   %d SCRAP / CHARGE" % [int(t_info["dmg"]), int(t_info["radius"]), int(t_info["craft_scrap"])]
		t_stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tv.add_child(t_stat)

		var t_desc := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
		t_desc.text = str(t_info["desc"])
		t_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tv.add_child(t_desc)

		var eq_btn: Button = UITheme.make_neutral_btn("✓ ACTIVE [G] BOMB" if is_eq else "EQUIP BOMB RECIPE", is_eq, 13, 12, 9)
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
	_bombs_body.add_child(pouch_panel)

	var pouch_h := HBoxContainer.new()
	pouch_h.add_theme_constant_override("separation", 12)
	pouch_panel.add_child(pouch_h)

	var back_forge_btn := UITheme.make_neutral_btn("◀  Back to Weapon Forge", false, 13, 12, 8)
	back_forge_btn.pressed.connect(func():
		_armory_mode = "forge"
		AudioSynth.play_reload(false)
		_refresh_all()
	)
	pouch_h.add_child(back_forge_btn)

	var slots_str := ""
	for bi in range(GameState.max_grenades):
		slots_str += "● " if bi < GameState.grenades else "○ "

	var pouch_lbl := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
	pouch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pouch_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pouch_lbl.text = "BOMB POUCH:  %s  (%d / %d %s)" % [slots_str.strip_edges(), GameState.grenades, GameState.max_grenades, str(active_t["short"])]
	pouch_h.add_child(pouch_lbl)

	var can_pack: bool = (GameState.grenades < GameState.max_grenades) and GameState.can_afford_scrap(craft_s)
	var pack_txt: String = "POUCH FULL (%d/%d)" % [GameState.grenades, GameState.max_grenades] if GameState.grenades >= GameState.max_grenades else ("PACK +1 %s  —  %d SCRAP" % [str(active_t["short"]), craft_s])
	var pack_btn := UITheme.make_primary_btn(pack_txt, 14, 16, 8)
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
	_armory_mode = "forge"
	_wizard_step = 4
	_max_reached_step = 4
	_flash_color = UITheme.ACCENT_STEEL
	_flash_timer = 0.28
	AudioSynth.play_rummage()
	_refresh_all()

func _on_forge_pressed() -> void:
	if _is_exact_build_already_in_target_slot():
		return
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
	_target_slot = landed_slot

	_flash_color = UITheme.ACCENT_GOLD
	_flash_timer = 0.32
	AudioSynth.play_craft()

	var slot_name: String = "SLOT 2 (PRIMARY)" if landed_slot == 0 else "SLOT 3 (BACKUP)"
	GameState.toast_requested.emit("Forged %s into %s!" % [str(compiled["name"]), slot_name], UITheme.ACCENT_GOLD)
	_refresh_all()
