class_name ExplorationHUD
extends CanvasLayer

# OPERATION: WAY-BACK! — Streamlined Dark-Walnut Exploration HUD & Modal Suite
# - Calm, high-contrast dark-walnut top bar with ONLY 3 clean buttons (`MAP [M]`, `ARMORY [C]`, `AUDIO`)
# - Keyboard hotkeys `[M]` (Map) and `[C]` / `[TAB]` (Armory) + `[ESC]` to close any modal
# - Zero broken Unicode emojis: uses real painted Nano Banana game icons & emboldened UITheme typography!

const STARTER_RELICS: Array[String] = [
	"pog_slammer",
	"walkman_headphones",
	"wrist_slingshot",
	"spy_periscope",
	"lucky_skate_wheel",
	"road_atlas"
]

var room_label: Label
var hearts_label: Label
var grenades_label: Label
var patience_bar: ProgressBar
var patience_label: Label
var relic_pills_box: HBoxContainer
var scrap_badge_lbl: Label
var cash_badge_lbl: Label
var audio_btn: Button

var toast_box: PanelContainer
var toast_label: Label
var toast_timer: float = 0.0

var _loot_card: _ComicLootCard
var _loot_card_timer: float = 0.0
var _loot_card_max: float = 2.6

var modal_backdrop: ColorRect
var modal_panel: PanelContainer
var modal_content: VBoxContainer

var _dialogue_lines: Array = []
var _dialogue_idx: int = 0
var _dialogue_speaker: String = ""

# 'GALAXY FINGER '94' Arcade Reflex Minigame State
var _arcade_open: bool = false
var _arcade_spinning: bool = false
var _arcade_time: float = 0.0
var _arcade_cursor: float = 0.5
var _arcade_last_msg: String = "STOP THE CURSOR INSIDE THE GREEN TARGET ZONE"
var _arcade_last_col: Color = UITheme.ACCENT_STEEL
var _arcade_bar_ctrl: _ArcadeReflexCanvas = null
var _arcade_action_btn: Button = null
var _arcade_wallet_lbl: Label = null
var _arcade_status_lbl: Label = null

# ==============================================================================
# PAINTED SPRITE SUB-CONTROLS
# ==============================================================================

class _PaintedSmallIcon extends Control:
	var icon_key: String = "shop_scrap_crate"

	func _draw() -> void:
		var tex: Texture2D = PropSpriteLoader.get_ui_icon(icon_key)
		if tex != null:
			WeaponRenderer._draw_fitted_tex(self, tex, Rect2(Vector2.ZERO, size))

class _ComicLootCard extends Control:
	var item_tag: String = "FOUND"
	var item_name: String = "Assorted 90s Stash"
	var scrap_gain: int = 0
	var cash_gain: int = 0
	var bomb_gain: int = 0
	var has_event: bool = false

	func _draw_pill(rect: Rect2, txt: String, bg: Color, fg: Color) -> void:
		var sb := UITheme.make_box(bg, UITheme.BORDER_DARK, 2, 5, 0, 0)
		draw_style_box(sb, rect)
		var font: Font = UITheme.font_bold()
		var t_sz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		var tx: float = rect.position.x + (rect.size.x - t_sz.x) * 0.5
		var ty: float = rect.position.y + (rect.size.y + font.get_ascent(12) - font.get_descent(12)) * 0.5
		draw_string(font, Vector2(tx, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, fg)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var card_r := Rect2(2.0, 4.0, w - 4.0, h - 6.0)

		var sh_sb := UITheme.make_box(Color(0.03, 0.02, 0.02, 0.55), Color.TRANSPARENT, 0, 10, 0, 0)
		draw_style_box(sh_sb, Rect2(card_r.position + Vector2(3.0, 4.0), card_r.size))

		var card_sb := UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_GOLD, 2, 10, 0, 0)
		draw_style_box(card_sb, card_r)

		var well_sb := UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 7, 0, 0)
		draw_style_box(well_sb, Rect2(12.0, 13.0, 60.0, 62.0))

		var icon_key: String = "shop_scrap_crate"
		if bomb_gain > 0 and scrap_gain <= 0:
			icon_key = "throw_fizz_bomb"
		elif cash_gain > 0 and scrap_gain <= 0:
			icon_key = "relic_pog_slammer"
		var loot_tex: Texture2D = PropSpriteLoader.get_ui_icon(icon_key)
		WeaponRenderer._draw_fitted_tex(self, loot_tex, Rect2(16.0, 17.0, 52.0, 54.0))

		draw_string(UITheme.font_bold(), Vector2(84.0, 26.0), item_tag.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, w - 96.0, 11, UITheme.ACCENT_GOLD)
		draw_string(UITheme.font_bold(), Vector2(84.0, 46.0), item_name, HORIZONTAL_ALIGNMENT_LEFT, w - 96.0, 15, UITheme.TXT_PRIMARY)

		var px: float = 84.0
		var py: float = 55.0
		if scrap_gain > 0:
			_draw_pill(Rect2(px, py, 86.0, 21.0), "+%d SCRAP" % scrap_gain, UITheme.ACCENT_GOLD, UITheme.TXT_DARK_INK)
			px += 92.0
		if cash_gain > 0:
			_draw_pill(Rect2(px, py, 76.0, 21.0), "+$%d CASH" % cash_gain, UITheme.ACCENT_SAGE, UITheme.TXT_DARK_INK)
			px += 82.0
		if bomb_gain > 0:
			_draw_pill(Rect2(px, py, 78.0, 21.0), "+%d BOMB" % bomb_gain, Color("#d97f38"), UITheme.TXT_DARK_INK)
			px += 84.0
		if has_event and px + 78.0 <= w - 8.0:
			_draw_pill(Rect2(px, py, 78.0, 21.0), "KEY ITEM", UITheme.ACCENT_STEEL, UITheme.TXT_DARK_INK)

class _PortraitBadgeCanvas extends Control:
	var speaker_key: String = "dad"

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var key: String = speaker_key.to_lower()

		var sprite_name: String = "char_kid_idle_0"
		var bg_col := Color("#2a221b")
		var head_u: float = 0.50

		if key.contains("dad"):
			sprite_name = "char_dad"
			head_u = 0.50
		elif key.contains("mom"):
			sprite_name = "char_mom"
			head_u = 0.68
		elif key.contains("rick"):
			sprite_name = "char_rick"
			head_u = 0.54
		elif key.contains("flo"):
			sprite_name = "char_flo"
			head_u = 0.63
		elif key.contains("ranger") or key.contains("gus"):
			sprite_name = "char_ranger"
			head_u = 0.55

		draw_style_box(UITheme.make_box(bg_col, UITheme.BORDER_SUBTLE, 2, 10, 0, 0), r)

		var tex: Texture2D = PropSpriteLoader.get_side_sprite(sprite_name)
		if tex == null:
			tex = PropSpriteLoader.get_side_sprite("char_kid_idle_0")

		if tex != null:
			var tw: float = maxf(1.0, float(tex.get_width()))
			var th: float = maxf(1.0, float(tex.get_height()))
			var src_h: float = th * 0.42
			var src_w: float = minf(tw, src_h * 1.10)
			var src_x: float = clampf(tw * head_u - src_w * 0.5, 0.0, maxf(0.0, tw - src_w))
			var src_rect := Rect2(src_x, 0.0, src_w, src_h)

			var inner := Rect2(3.0, 3.0, maxf(4.0, size.x - 6.0), maxf(4.0, size.y - 6.0))
			var fit: float = minf(inner.size.x / maxf(1.0, src_rect.size.x), inner.size.y / maxf(1.0, src_rect.size.y))
			var dst_sz := src_rect.size * fit
			var dst_pos := Vector2(inner.position.x + (inner.size.x - dst_sz.x) * 0.5, inner.end.y - dst_sz.y)
			draw_texture_rect_region(tex, Rect2(dst_pos, dst_sz), src_rect)

		draw_style_box(UITheme.make_box(Color.TRANSPARENT, UITheme.BORDER_SUBTLE, 2, 10, 0, 0), r)

class _VendorItemCanvas extends Control:
	var offer_kind: String = "heal"
	var offer_id: String = ""
	var relic_id: String = ""

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_style_box(UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 8, 0, 0), r)

		var fit_s: float = maxf(0.35, (minf(size.x, size.y) - 10.0) / 48.0)
		if offer_kind == "relic" and relic_id != "":
			WeaponRenderer.draw_part_icon(self, size * 0.5, "relic", relic_id, fit_s)
			return

		var icon_key: String = "shop_slushie_shake"
		if offer_kind == "full_meal":
			icon_key = "shop_burger_box"
		elif offer_kind == "dad_coffee":
			icon_key = "shop_coffee_cider"
		elif offer_kind == "heal":
			icon_key = "shop_coffee_cider" if offer_id.contains("cider") else "shop_slushie_shake"
		elif offer_kind == "scrap" or offer_kind == "cash":
			icon_key = "shop_scrap_crate"
		elif offer_kind == "grenade":
			icon_key = "throw_fizz_bomb"

		var tex: Texture2D = PropSpriteLoader.get_ui_icon(icon_key)
		WeaponRenderer._draw_fitted_tex(self, tex, Rect2(6.0, 6.0, size.x - 12.0, size.y - 12.0))

class _RelicCardIcon extends Control:
	var relic_id: String = "pog_slammer"
	var dimmed: bool = false
	var framed: bool = true

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if framed:
			draw_style_box(UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 7, 0, 0), r)
		var pad: float = 8.0 if framed else 1.0
		var fit_s: float = maxf(0.25, (minf(size.x, size.y) - pad) / 48.0)
		WeaponRenderer.draw_part_icon(self, size * 0.5, "relic", relic_id, fit_s)
		if dimmed and framed:
			draw_style_box(UITheme.make_box(Color(0.06, 0.05, 0.04, 0.60), UITheme.BORDER_SUBTLE, 1, 7, 0, 0), r)

class _ArcadeReflexCanvas extends Control:
	var hud_ref: ExplorationHUD = null

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_style_box(UITheme.make_box(Color("#10151c"), UITheme.BORDER_SUBTLE, 2, 8, 0, 0), r)

		var pad_x: float = 28.0
		var track_w: float = size.x - pad_x * 2.0
		var track_y: float = 28.0
		var track_h: float = 32.0

		draw_rect(Rect2(pad_x, track_y, track_w, track_h), Color("#1d2633"), true)
		draw_rect(Rect2(pad_x + track_w * 0.28, track_y + 2.0, track_w * 0.44, track_h - 4.0), Color("#4a3820"), true)
		var bull_x: float = pad_x + track_w * 0.40
		var bull_w: float = track_w * 0.20
		draw_rect(Rect2(bull_x, track_y, bull_w, track_h), UITheme.ACCENT_SAGE, true)
		draw_rect(Rect2(pad_x, track_y, track_w, track_h), UITheme.BORDER_HOVER, false, 2.0)

		draw_string(UITheme.font_bold(), Vector2(bull_x + bull_w * 0.5 - 30.0, track_y - 7.0), "JACKPOT", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UITheme.ACCENT_SAGE)

		var cur_u: float = hud_ref._arcade_cursor if hud_ref != null else 0.5
		var cx: float = pad_x + track_w * clampf(cur_u, 0.0, 1.0)
		var cy: float = track_y + track_h * 0.5
		draw_line(Vector2(cx, track_y - 6.0), Vector2(cx, track_y + track_h + 6.0), UITheme.ACCENT_GOLD, 3.5)
		draw_circle(Vector2(cx, cy), 8.5, UITheme.BORDER_DARK)
		draw_circle(Vector2(cx, cy), 6.5, UITheme.ACCENT_GOLD)

		if hud_ref != null:
			draw_string(UITheme.font_body(), Vector2(pad_x, size.y - 10.0), hud_ref._arcade_last_msg, HORIZONTAL_ALIGNMENT_CENTER, track_w, 12, hud_ref._arcade_last_col)

# ==============================================================================
# LIFECYCLE & CALM DARK-WALNUT TOP HUD
# ==============================================================================

func _ready() -> void:
	layer = 20
	add_to_group("exploration_hud")
	_build_hud()
	_build_modal_shell()

	GameState.inventory_changed.connect(_refresh_hud)
	GameState.stats_changed.connect(_refresh_hud)
	GameState.relic_changed.connect(_refresh_hud)
	GameState.toast_requested.connect(show_toast)
	GameState.loot_card_requested.connect(_on_loot_card_requested)
	SceneManager.room_loaded.connect(_on_room_loaded)
	_refresh_hud()

func _build_hud() -> void:
	var top_bar := MarginContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 58
	top_bar.add_theme_constant_override("margin_left", 14)
	top_bar.add_theme_constant_override("margin_right", 14)
	top_bar.add_theme_constant_override("margin_top", 8)
	add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	top_bar.add_child(hbox)

	# 1. Left Capsule: Stage Name + Hearts + Bombs + Dad's Patience Bar
	var status_card := PanelContainer.new()
	status_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_card.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.11, 0.09, 0.075, 0.93), UITheme.BORDER_SUBTLE, 2, 9, 14, 7))
	hbox.add_child(status_card)

	var status_h := HBoxContainer.new()
	status_h.add_theme_constant_override("separation", 16)
	status_card.add_child(status_h)

	room_label = UITheme.style_label(Label.new(), 14, UITheme.TXT_PRIMARY, "bold")
	room_label.text = GameState.current_room_title
	status_h.add_child(room_label)

	hearts_label = UITheme.style_label(Label.new(), 15, UITheme.ACCENT_RUST, "bold")
	status_h.add_child(hearts_label)

	grenades_label = UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "bold")
	status_h.add_child(grenades_label)

	var pat_box := HBoxContainer.new()
	pat_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pat_box.alignment = BoxContainer.ALIGNMENT_END
	pat_box.add_theme_constant_override("separation", 8)
	status_h.add_child(pat_box)

	relic_pills_box = HBoxContainer.new()
	relic_pills_box.add_theme_constant_override("separation", 4)
	pat_box.add_child(relic_pills_box)

	patience_label = UITheme.style_label(Label.new(), 12, UITheme.TXT_SECONDARY, "bold")
	patience_label.text = "DAD: 105s"
	pat_box.add_child(patience_label)

	patience_bar = ProgressBar.new()
	patience_bar.max_value = 100.0
	patience_bar.value = 100.0
	patience_bar.show_percentage = false
	patience_bar.custom_minimum_size = Vector2(118, 12)
	patience_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	patience_bar.add_theme_stylebox_override("background", UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 4, 0, 0))
	patience_bar.add_theme_stylebox_override("fill", UITheme.make_box(UITheme.ACCENT_SAGE, Color.TRANSPARENT, 0, 4, 0, 0))
	pat_box.add_child(patience_bar)

	# 2. Right Capsule: Wallet (SCRAP & CASH) + 3 Calm Navigation Buttons (MAP [M], ARMORY [C], AUDIO)
	var nav_card := PanelContainer.new()
	nav_card.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.11, 0.09, 0.075, 0.93), UITheme.BORDER_SUBTLE, 2, 9, 12, 6))
	hbox.add_child(nav_card)

	var nav_h := HBoxContainer.new()
	nav_h.add_theme_constant_override("separation", 10)
	nav_card.add_child(nav_h)

	var scrap_h := HBoxContainer.new()
	scrap_h.add_theme_constant_override("separation", 5)
	nav_h.add_child(scrap_h)
	var scrap_ic := _PaintedSmallIcon.new()
	scrap_ic.icon_key = "shop_scrap_crate"
	scrap_ic.custom_minimum_size = Vector2(20, 20)
	scrap_h.add_child(scrap_ic)
	scrap_badge_lbl = UITheme.style_label(Label.new(), 14, UITheme.ACCENT_GOLD, "bold")
	scrap_h.add_child(scrap_badge_lbl)

	cash_badge_lbl = UITheme.style_label(Label.new(), 14, UITheme.ACCENT_SAGE, "bold")
	nav_h.add_child(cash_badge_lbl)

	var sep := ColorRect.new()
	sep.color = UITheme.BORDER_SUBTLE
	sep.custom_minimum_size = Vector2(1, 22)
	nav_h.add_child(sep)

	var map_btn := UITheme.make_neutral_btn("MAP [M]", false, 13, 12, 5)
	map_btn.pressed.connect(open_roadtrip_map)
	nav_h.add_child(map_btn)

	var armory_btn := UITheme.make_primary_btn("ARMORY [C]", 13, 13, 5)
	armory_btn.pressed.connect(func(): open_forge(GameState.current_hub == "home"))
	nav_h.add_child(armory_btn)

	audio_btn = UITheme.make_neutral_btn("SOUND: ON", false, 12, 10, 5)
	audio_btn.pressed.connect(_toggle_all_audio)
	nav_h.add_child(audio_btn)

	# Auto-fading bottom controls hint
	var hint_bar := PanelContainer.new()
	hint_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint_bar.offset_top = -38
	hint_bar.offset_bottom = -8
	hint_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_bar.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.09, 0.075, 0.065, 0.88), UITheme.BORDER_SUBTLE, 1, 8, 16, 5))
	add_child(hint_bar)
	var hint_lbl := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	hint_lbl.text = "WASD: Walk   •   E / SPACE: Interact & Sabotage Cars   •   [C] Armory   •   [M] Road Map"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_bar.add_child(hint_lbl)
	var hint_tw := create_tween()
	hint_tw.tween_interval(5.5)
	hint_tw.tween_property(hint_bar, "modulate:a", 0.0, 1.0)
	hint_tw.tween_callback(func(): hint_bar.visible = false)

	# Found-Item Card
	_loot_card = _ComicLootCard.new()
	_loot_card.visible = false
	_loot_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loot_card.position = Vector2(18.0, 68.0)
	_loot_card.size = Vector2(400.0, 86.0)
	_loot_card.pivot_offset = Vector2(200.0, 43.0)
	add_child(_loot_card)

	# Right-Aligned Toast Pill (dark walnut surface with accent border — zero neon eye glare!)
	toast_box = PanelContainer.new()
	toast_box.visible = false
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toast_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	toast_box.offset_right = -18
	toast_box.offset_top = 68
	toast_box.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_GOLD, 2, 9, 14, 7))
	add_child(toast_box)
	toast_label = UITheme.style_label(Label.new(), 13, UITheme.TXT_PRIMARY, "bold")
	toast_box.add_child(toast_label)

func _toggle_all_audio() -> void:
	var mute_now: bool = not MusicEngine.music_muted
	MusicEngine.music_muted = mute_now
	AudioSynth.muted = mute_now
	audio_btn.text = "SOUND: OFF" if mute_now else "SOUND: ON"

func _on_loot_card_requested(item_data: Dictionary) -> void:
	_loot_card.item_tag = str(item_data.get("tag", "FOUND"))
	_loot_card.item_name = str(item_data.get("name", "90s Tinkering Stash"))
	_loot_card.scrap_gain = int(item_data.get("scrap_gained", item_data.get("scrap", 0)))
	_loot_card.cash_gain = int(item_data.get("cash_gained", item_data.get("cash", 0)))
	_loot_card.bomb_gain = int(item_data.get("grenade_gained", item_data.get("grenade", 0)))
	_loot_card.has_event = item_data.has("event")
	_loot_card.visible = true
	_loot_card.rotation_degrees = 0.0
	_loot_card.scale = Vector2(0.90, 0.90)
	_loot_card.modulate = Color.WHITE
	_loot_card_timer = _loot_card_max
	_loot_card.queue_redraw()

# ==============================================================================
# MODAL SHELL & KEYBOARD SHORTCUTS
# ==============================================================================

func _build_modal_shell() -> void:
	modal_backdrop = ColorRect.new()
	modal_backdrop.visible = false
	modal_backdrop.color = UITheme.BACKDROP
	modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.add_child(center)

	modal_panel = PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(680, 0)
	modal_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_SUBTLE, 2, 12, 20, 18))
	center.add_child(modal_panel)

	modal_content = VBoxContainer.new()
	modal_content.add_theme_constant_override("separation", 12)
	modal_panel.add_child(modal_content)

func _set_modal_frame_mode(full_custom_canvas: bool, min_w: float = 680.0) -> void:
	if full_custom_canvas:
		modal_panel.custom_minimum_size = Vector2.ZERO
		modal_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		modal_panel.custom_minimum_size = Vector2(min_w, 0)
		modal_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_SHELL, UITheme.BORDER_SUBTLE, 2, 12, 20, 18))

func _clear_modal() -> void:
	_arcade_open = false
	_arcade_spinning = false
	_arcade_bar_ctrl = null
	_arcade_action_btn = null
	_arcade_wallet_lbl = null
	_arcade_status_lbl = null
	for c in modal_content.get_children():
		c.queue_free()

func close_modal() -> void:
	_arcade_open = false
	_arcade_spinning = false
	_dialogue_lines.clear()
	modal_backdrop.visible = false
	GameState.set_modal_open(false)

func _on_room_loaded(room_id: String, title: String) -> void:
	if room_label:
		room_label.text = title
	var is_highway: bool = (room_id == "highway_leg")
	if is_highway and modal_backdrop and modal_backdrop.visible:
		close_modal()
	visible = not is_highway
	if not is_highway:
		MusicEngine.set_duck_muffle(0.0)
		MusicEngine.set_mode("EXPLORE", 0, false)
	if audio_btn:
		audio_btn.text = "SOUND: OFF" if MusicEngine.music_muted else "SOUND: ON"

func show_toast(text: String, color: Color) -> void:
	# Strip noisy emoji symbols so fallback font stays 100% clean
	toast_label.text = text.replace("🔧 ", "").replace("💵 ", "").replace("📻 ", "").replace("💣 ", "")
	toast_box.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_SHELL, color, 2, 9, 14, 7))
	toast_box.visible = true
	toast_timer = 2.4

func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_box.visible = false

	if _loot_card_timer > 0.0:
		_loot_card_timer -= delta
		var elapsed_card: float = _loot_card_max - _loot_card_timer
		if elapsed_card < 0.14:
			var s_in: float = lerpf(0.90, 1.0, elapsed_card / 0.14)
			_loot_card.scale = Vector2(s_in, s_in)
		else:
			_loot_card.scale = Vector2.ONE
		if _loot_card_timer <= 0.0:
			_loot_card.visible = false
		elif _loot_card_timer < 0.25:
			_loot_card.modulate.a = clampf(_loot_card_timer / 0.25, 0.0, 1.0)

	if patience_bar:
		var pct: float = (GameState.patience_timer / maxf(1.0, GameState.patience_max)) * 100.0
		patience_bar.value = pct
		var p_col: Color = UITheme.ACCENT_SAGE if pct > 45.0 else (UITheme.ACCENT_GOLD if pct > 18.0 else UITheme.ACCENT_RUST)
		patience_bar.add_theme_stylebox_override("fill", UITheme.make_box(p_col, Color.TRANSPARENT, 0, 4, 0, 0))
		patience_label.text = "DAD: %ds" % ceili(GameState.patience_timer)

	if _arcade_open and _arcade_spinning:
		_arcade_time += delta
		_arcade_cursor = 0.5 + 0.47 * sin(_arcade_time * 5.6)
		if _arcade_bar_ctrl != null:
			_arcade_bar_ctrl.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		if not modal_backdrop.visible:
			if k == KEY_M:
				open_roadtrip_map()
				get_viewport().set_input_as_handled()
				return
			elif k == KEY_C or k == KEY_TAB:
				open_forge(GameState.current_hub == "home")
				get_viewport().set_input_as_handled()
				return
		else:
			if k == KEY_M and modal_content.get_child_count() > 0 and modal_content.get_child(0) is CaliforniaMapView:
				close_modal()
				get_viewport().set_input_as_handled()
				return
			elif (k == KEY_C or k == KEY_TAB) and modal_content.get_child_count() > 0 and modal_content.get_child(0) is ArmoryWizardView:
				close_modal()
				get_viewport().set_input_as_handled()
				return

	if not modal_backdrop.visible:
		return
	if event.is_action_pressed("ui_cancel_custom") or event.is_action_pressed("ui_cancel"):
		close_modal()
		get_viewport().set_input_as_handled()
	elif _arcade_open and event.is_action_pressed("interact"):
		_on_arcade_action_pressed()
		get_viewport().set_input_as_handled()
	elif not _dialogue_lines.is_empty() and event.is_action_pressed("interact"):
		_advance_dialogue()
		get_viewport().set_input_as_handled()

func _refresh_hud() -> void:
	if room_label:
		room_label.text = GameState.current_room_title

	var h_str: String = ""
	for i in range(GameState.max_hearts):
		h_str += "♥" if i < GameState.hearts else "♡"
	hearts_label.text = h_str

	var t_info: Dictionary = GameState.THROWABLES.get(GameState.throwable_type, GameState.THROWABLES["fizz_bomb"])
	grenades_label.text = "%d/%d %s" % [GameState.grenades, GameState.max_grenades, str(t_info["short"])]

	scrap_badge_lbl.text = "%d SCRAP" % GameState.scrap
	cash_badge_lbl.text = "$%d" % GameState.cash

	if relic_pills_box != null:
		for c in relic_pills_box.get_children():
			c.queue_free()
		for r_id in GameState.owned_relics:
			if not GameState.RELICS.has(r_id):
				continue
			var rel: Dictionary = GameState.RELICS[r_id]
			var ic := _RelicCardIcon.new()
			ic.relic_id = r_id
			ic.framed = true
			ic.tooltip_text = "%s — %s" % [str(rel["name"]), str(rel["desc"])]
			ic.custom_minimum_size = Vector2(26, 26)
			relic_pills_box.add_child(ic)

# ==============================================================================
# 1. 2x4 ARMORY MODAL
# ==============================================================================

func open_forge(is_home: bool = true) -> void:
	_clear_modal()
	_dialogue_lines.clear()
	_set_modal_frame_mode(true)
	GameState.set_modal_open(true)
	modal_backdrop.visible = true

	var wizard := ArmoryWizardView.new()
	wizard.setup(is_home)
	wizard.close_requested.connect(close_modal)
	modal_content.add_child(wizard)

# ==============================================================================
# 2. CALIFORNIA ROAD-TRIP MAP MODAL
# ==============================================================================

func open_roadtrip_map() -> void:
	_clear_modal()
	_dialogue_lines.clear()
	_set_modal_frame_mode(true)
	GameState.set_modal_open(true)
	modal_backdrop.visible = true

	var ca_map := CaliforniaMapView.new()
	ca_map.close_requested.connect(close_modal)
	modal_content.add_child(ca_map)

# ==============================================================================
# 3. CHARACTER DIALOGUE MODAL
# ==============================================================================

func open_dialogue(speaker: String, lines: Array) -> void:
	_dialogue_speaker = speaker
	_dialogue_lines = lines.duplicate()
	if _dialogue_lines.is_empty():
		_dialogue_lines = ["..."]
	_dialogue_idx = 0
	GameState.set_modal_open(true)
	modal_backdrop.visible = true
	_render_dialogue()

func _render_dialogue() -> void:
	_clear_modal()
	_set_modal_frame_mode(false, 680.0)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 16)
	modal_content.add_child(top_h)

	var portrait := _PortraitBadgeCanvas.new()
	portrait.speaker_key = _dialogue_speaker
	portrait.custom_minimum_size = Vector2(96, 96)
	top_h.add_child(portrait)

	var speech_v := VBoxContainer.new()
	speech_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_v.add_theme_constant_override("separation", 8)
	top_h.add_child(speech_v)

	var name_row := HBoxContainer.new()
	speech_v.add_child(name_row)

	var head := UITheme.style_label(Label.new(), 19, UITheme.ACCENT_GOLD, "title")
	head.text = _dialogue_speaker.to_upper()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(head)

	var page_lbl := UITheme.style_label(Label.new(), 13, UITheme.TXT_DIM, "bold")
	page_lbl.text = "%d / %d" % [_dialogue_idx + 1, _dialogue_lines.size()]
	name_row.add_child(page_lbl)

	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_CARD, UITheme.BORDER_SUBTLE, 1, 9, 16, 14))
	speech_v.add_child(bubble)

	var body := UITheme.style_label(Label.new(), 17, UITheme.TXT_PRIMARY, "body")
	body.text = str(_dialogue_lines[_dialogue_idx])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.add_child(body)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	modal_content.add_child(footer)

	var is_last: bool = (_dialogue_idx >= _dialogue_lines.size() - 1)
	var btn := UITheme.make_primary_btn("DONE  [E / SPACE]" if is_last else "CONTINUE  ▶  [E / SPACE]", 14, 18, 9)
	btn.pressed.connect(_advance_dialogue)
	footer.add_child(btn)
	btn.call_deferred("grab_focus")

func _advance_dialogue() -> void:
	AudioSynth.play_voice(_dialogue_speaker.to_lower())
	_dialogue_idx += 1
	if _dialogue_idx >= _dialogue_lines.size():
		_dialogue_lines.clear()
		close_modal()
	else:
		_render_dialogue()

# ==============================================================================
# 4. ROADSIDE STOREFRONT VENDOR MODAL (RICK / FLO / RANGER GUS)
# ==============================================================================

func _format_offer_price(cost: Dictionary) -> String:
	var c_cash: int = int(cost.get("cash", 0))
	var c_scrap: int = int(cost.get("scrap", 0))
	var parts := PackedStringArray()
	if c_cash > 0:
		parts.append("$%d" % c_cash)
	if c_scrap > 0:
		parts.append("%d SCRAP" % c_scrap)
	return "FREE" if parts.is_empty() else " + ".join(parts)

func open_vendor(vendor_id: String, vendor_name: String = "", quote: String = "") -> void:
	_dialogue_lines.clear()
	var resolved_id: String = "ranger" if vendor_id == "gus" else vendor_id
	var resolved_name: String = vendor_name if vendor_name != "" else resolved_id.to_upper()
	var resolved_quote: String = quote if quote != "" else "Stock up for the California highway, kiddo!"
	GameState.set_modal_open(true)
	modal_backdrop.visible = true
	_render_vendor(resolved_id, resolved_name, resolved_quote)

func _render_vendor(vendor_id: String, vendor_name: String, quote: String) -> void:
	_clear_modal()
	_set_modal_frame_mode(false, 980.0)

	var shop_banner_title: String = "%s'S COUNTER" % vendor_name.to_upper()
	if vendor_id == "rick":
		shop_banner_title = "RICK'S 99c SURF-GAS & MART — MORRO BAY"
	elif vendor_id == "flo":
		shop_banner_title = "FLO'S CHROME STAR DINER — MONTEREY"
	elif vendor_id == "ranger":
		shop_banner_title = "RANGER GUS'S TRADING POST — HUMBOLDT REDWOODS"

	# Top Header Bar
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 14, 10))
	modal_content.add_child(header)

	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	header.add_child(bh)

	var b_title := UITheme.style_label(Label.new(), 18, UITheme.TXT_PRIMARY, "title")
	b_title.text = shop_banner_title
	b_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(b_title)

	if GameState.has_relic("road_atlas"):
		var dl := UITheme.style_label(Label.new(), 12, UITheme.ACCENT_SAGE, "bold")
		dl.text = "-$1 ATLAS DISCOUNT"
		bh.add_child(dl)

	var wcl := UITheme.style_label(Label.new(), 15, UITheme.ACCENT_SAGE, "bold")
	wcl.text = "$%d CASH" % GameState.cash
	bh.add_child(wcl)

	var wsl := UITheme.style_label(Label.new(), 15, UITheme.ACCENT_GOLD, "bold")
	wsl.text = "%d SCRAP" % GameState.scrap
	bh.add_child(wsl)

	var top_close := UITheme.make_close_btn("LEAVE [ESC]")
	top_close.pressed.connect(close_modal)
	bh.add_child(top_close)

	# Vendor Portrait & Greeting Strip
	var greet_h := HBoxContainer.new()
	greet_h.add_theme_constant_override("separation", 12)
	modal_content.add_child(greet_h)

	var port := _PortraitBadgeCanvas.new()
	port.speaker_key = vendor_id
	port.custom_minimum_size = Vector2(64, 64)
	greet_h.add_child(port)

	var q_panel := PanelContainer.new()
	q_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_panel.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_WELL, UITheme.BORDER_SUBTLE, 1, 8, 14, 10))
	greet_h.add_child(q_panel)
	var ql := UITheme.style_label(Label.new(), 14, UITheme.TXT_SECONDARY, "body")
	ql.text = "\"%s\"     •     HEARTS: %d/%d     •     BOMBS: %d/%d" % [quote, GameState.hearts, GameState.max_hearts, GameState.grenades, GameState.max_grenades]
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q_panel.add_child(ql)

	# Clean 2-Column Menu Grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	modal_content.add_child(grid)

	var offers: Array = GameState.get_vendor_offers(vendor_id)
	var first_btn: Button = null
	for raw_offer in offers:
		var offer: Dictionary = raw_offer
		var rem: int = int(offer["remaining"])
		var cost_dict: Dictionary = offer["cost"]
		var can_buy: bool = (rem > 0) and GameState.can_afford(cost_dict)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_box(
			UITheme.BG_CARD if rem > 0 else UITheme.BG_CARD_LOCKED,
			UITheme.BORDER_SUBTLE, 1, 9, 12, 10
		))
		grid.add_child(card)

		var ch := HBoxContainer.new()
		ch.add_theme_constant_override("separation", 12)
		card.add_child(ch)

		var icon_c := _VendorItemCanvas.new()
		icon_c.offer_kind = str(offer["kind"])
		icon_c.offer_id = str(offer["id"])
		icon_c.relic_id = str(offer.get("relic_id", ""))
		icon_c.custom_minimum_size = Vector2(68, 68)
		ch.add_child(icon_c)

		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 4)
		ch.add_child(cv)

		var nl := UITheme.style_label(Label.new(), 14, UITheme.TXT_PRIMARY if rem > 0 else UITheme.TXT_DIM, "bold")
		nl.text = str(offer["name"])
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(nl)

		var dl2 := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY if rem > 0 else UITheme.TXT_DIM, "body")
		dl2.text = str(offer["desc"])
		dl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(dl2)

		var act_col := VBoxContainer.new()
		act_col.alignment = BoxContainer.ALIGNMENT_CENTER
		act_col.add_theme_constant_override("separation", 4)
		ch.add_child(act_col)

		var price_txt: String = _format_offer_price(cost_dict)
		var buy_btn: Button
		if can_buy:
			buy_btn = UITheme.make_primary_btn("BUY  " + price_txt, 13, 14, 7)
		else:
			buy_btn = UITheme.make_neutral_btn(price_txt if rem > 0 else "SOLD OUT", false, 13, 14, 7)
		buy_btn.custom_minimum_size = Vector2(114, 0)
		buy_btn.disabled = not can_buy
		buy_btn.pressed.connect(func():
			if GameState.buy_vendor_offer(offer):
				_render_vendor(vendor_id, vendor_name, quote)
		)
		act_col.add_child(buy_btn)
		if first_btn == null and can_buy:
			first_btn = buy_btn

		var stock_l := UITheme.style_label(Label.new(), 11, UITheme.TXT_DIM, "body")
		stock_l.text = ("%d in stock" % rem) if rem > 0 else "Sold out"
		stock_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		act_col.add_child(stock_l)

	if first_btn != null:
		first_btn.call_deferred("grab_focus")
	else:
		top_close.call_deferred("grab_focus")

# ==============================================================================
# 5. TREEHOUSE HQ SECRET SHOEBOX RELIC PICKER
# ==============================================================================

func open_relic_picker() -> void:
	_dialogue_lines.clear()
	GameState.set_modal_open(true)
	modal_backdrop.visible = true
	_render_relic_picker()

func _render_relic_picker() -> void:
	_clear_modal()
	_set_modal_frame_mode(false, 920.0)

	var already_picked: bool = GameState.completed_events.has("treehouse_relic_picked")

	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.BG_HEADER, UITheme.BORDER_SUBTLE, 1, 9, 14, 10))
	modal_content.add_child(header)

	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 12)
	header.add_child(hh)

	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 2)
	hh.add_child(hv)

	var head := UITheme.style_label(Label.new(), 18, UITheme.TXT_PRIMARY, "title")
	head.text = "TREEHOUSE HQ — 1990s SECRET SHOEBOX RELICS"
	hv.add_child(head)

	var sub := UITheme.style_label(Label.new(), 13, UITheme.ACCENT_GOLD if not already_picked else UITheme.TXT_SECONDARY, "body")
	sub.text = "Choose 1 starting relic for permanent road-trip bonuses:" if not already_picked else "Active relics in your satchel grant their passive bonuses simultaneously."
	hv.add_child(sub)

	var close_btn := UITheme.make_close_btn("CLOSE [ESC]")
	close_btn.pressed.connect(close_modal)
	hh.add_child(close_btn)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	modal_content.add_child(grid)

	var show_ids: Array[String] = []
	if not already_picked:
		show_ids = STARTER_RELICS.duplicate()
	else:
		for rk in GameState.RELICS.keys():
			show_ids.append(str(rk))

	var first_btn: Button = null
	for r_id in show_ids:
		if not GameState.RELICS.has(r_id):
			continue
		var r_info: Dictionary = GameState.RELICS[r_id]
		var owned: bool = GameState.has_relic(r_id)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UITheme.make_box(
			UITheme.BG_CARD_SEL if owned else UITheme.BG_CARD,
			UITheme.BORDER_GOLD if owned else UITheme.BORDER_SUBTLE,
			2 if owned else 1, 9, 12, 10
		))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)

		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 10)
		cv.add_child(th)

		var ic := _RelicCardIcon.new()
		ic.relic_id = r_id
		ic.dimmed = (already_picked and not owned)
		ic.custom_minimum_size = Vector2(58, 58)
		th.add_child(ic)

		var nl := UITheme.style_label(Label.new(), 15, UITheme.TXT_PRIMARY, "bold")
		nl.text = str(r_info["name"])
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		th.add_child(nl)

		var dl := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
		dl.text = str(r_info["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(0, 42)
		cv.add_child(dl)

		if not already_picked:
			var pick_btn := UITheme.make_primary_btn("SELECT RELIC", 13, 10, 6)
			pick_btn.pressed.connect(func():
				GameState.completed_events["treehouse_relic_picked"] = true
				GameState.grant_relic(r_id)
				AudioSynth.play_pickup()
				_render_relic_picker()
			)
			cv.add_child(pick_btn)
			if first_btn == null:
				first_btn = pick_btn
		else:
			var status_lbl := UITheme.style_label(
				Label.new(), 12,
				UITheme.ACCENT_SAGE if owned else UITheme.TXT_DIM, "bold"
			)
			status_lbl.text = "EQUIPPED IN SATCHEL" if owned else "AVAILABLE AT COAST SHOPS"
			cv.add_child(status_lbl)

	if first_btn != null:
		first_btn.call_deferred("grab_focus")
	else:
		close_btn.call_deferred("grab_focus")

# ==============================================================================
# 6. 99c MART 'GALAXY FINGER '94' ARCADE CABINET
# ==============================================================================

func open_arcade_minigame() -> void:
	_dialogue_lines.clear()
	_clear_modal()
	_set_modal_frame_mode(false, 680.0)

	_arcade_open = true
	_arcade_spinning = false
	_arcade_time = 0.0
	_arcade_cursor = 0.5
	_arcade_last_msg = "PRESS START, THEN STOP THE CURSOR INSIDE THE GREEN ZONE"
	_arcade_last_col = UITheme.TXT_SECONDARY

	GameState.set_modal_open(true)
	modal_backdrop.visible = true

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 10)
	modal_content.add_child(top_h)

	var marquee := UITheme.style_label(Label.new(), 18, UITheme.ACCENT_GOLD, "title")
	marquee.text = "GALAXY FINGER '94 — REFLEX CABINET"
	marquee.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.add_child(marquee)

	_arcade_wallet_lbl = UITheme.style_label(Label.new(), 14, UITheme.ACCENT_SAGE, "bold")
	top_h.add_child(_arcade_wallet_lbl)

	var quit_btn := UITheme.make_close_btn("CLOSE [ESC]")
	quit_btn.pressed.connect(close_modal)
	top_h.add_child(quit_btn)

	var rules := UITheme.style_label(Label.new(), 13, UITheme.TXT_SECONDARY, "body")
	rules.text = "Jackpot: +$5 Cash & +5 Scrap   •   Near Hit: +2 Scrap"
	modal_content.add_child(rules)

	_arcade_bar_ctrl = _ArcadeReflexCanvas.new()
	_arcade_bar_ctrl.hud_ref = self
	_arcade_bar_ctrl.custom_minimum_size = Vector2(630, 96)
	modal_content.add_child(_arcade_bar_ctrl)

	_arcade_status_lbl = UITheme.style_label(Label.new(), 14, UITheme.TXT_PRIMARY, "bold")
	_arcade_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_content.add_child(_arcade_status_lbl)

	_arcade_action_btn = UITheme.make_primary_btn("START", 15, 18, 10)
	_arcade_action_btn.pressed.connect(_on_arcade_action_pressed)
	modal_content.add_child(_arcade_action_btn)

	_refresh_arcade_controls()
	_arcade_action_btn.call_deferred("grab_focus")

func _refresh_arcade_controls() -> void:
	if not _arcade_open:
		return
	var is_free_play: bool = not GameState.completed_events.has("arcade_played")
	if _arcade_wallet_lbl != null:
		_arcade_wallet_lbl.text = "$%d CASH  •  %d SCRAP" % [GameState.cash, GameState.scrap]

	if _arcade_spinning:
		_arcade_action_btn.text = "STOP CURSOR!  [SPACE / CLICK]"
		_arcade_action_btn.disabled = false
		_arcade_status_lbl.text = "Press SPACE when the gold cursor enters the green zone!"
	else:
		if is_free_play:
			_arcade_action_btn.text = "FREE 1ST PLAY  [SPACE / CLICK]"
			_arcade_action_btn.disabled = false
			_arcade_status_lbl.text = "Jammed coin slot — your first play is free!"
		else:
			var has_dollar: bool = GameState.can_afford_cash(1)
			_arcade_action_btn.text = "INSERT $1 TO PLAY  [SPACE / CLICK]" if has_dollar else "NEED $1 CASH TO PLAY"
			_arcade_action_btn.disabled = not has_dollar
			if not has_dollar:
				_arcade_status_lbl.text = "Scavenge couch cushions or roadside stands for allowance cash."

func _on_arcade_action_pressed() -> void:
	if not _arcade_open:
		return
	if not _arcade_spinning:
		var is_free: bool = not GameState.completed_events.has("arcade_played")
		if is_free:
			GameState.completed_events["arcade_played"] = true
		elif not GameState.spend_cash(1):
			AudioSynth.play_empty()
			_refresh_arcade_controls()
			return
		_arcade_spinning = true
		_arcade_time = randf() * TAU
		AudioSynth.play_reload(false)
		_refresh_arcade_controls()
		return

	_arcade_spinning = false
	var hit_pos: float = _arcade_cursor
	if hit_pos >= 0.40 and hit_pos <= 0.60:
		GameState.add_cash(5, "", true)
		GameState.add_scrap(5, "", true)
		AudioSynth.play_victory_fanfare()
		_arcade_last_msg = "JACKPOT! WON +$5 CASH & +5 SCRAP!"
		_arcade_last_col = UITheme.ACCENT_SAGE
		_arcade_status_lbl.text = "BULLSEYE!"
	elif hit_pos >= 0.28 and hit_pos <= 0.72:
		GameState.add_scrap(2, "", true)
		AudioSynth.play_pickup()
		_arcade_last_msg = "NEAR HIT! WON +2 SCRAP!"
		_arcade_last_col = UITheme.ACCENT_GOLD
		_arcade_status_lbl.text = "Close shot — +2 Scrap prize!"
	else:
		AudioSynth.play_damage()
		_arcade_last_msg = "MISSED TARGET — TRY AGAIN!"
		_arcade_last_col = UITheme.ACCENT_RUST
		_arcade_status_lbl.text = "Missed the green bullseye zone."

	if _arcade_bar_ctrl != null:
		_arcade_bar_ctrl.queue_redraw()
	_refresh_arcade_controls()
