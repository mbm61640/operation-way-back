class_name ExplorationHUD
extends CanvasLayer

# OPERATION: WAY-BACK! — Overhauled V2 90s KND Exploration HUD & Modal Suite
# - Clean 66px Top Bar: Stage + Hearts + Active Throwable | Dad's Patience + Car Radio + Painted Relic Badges |
#   Simplified 2-Currency Satchel (🔧 SCRAP & 💵 CASH) | 🗺️ CA MAP, 🛠️ ARMORY, 🎵 MUSIC, 🔊 SFX
# - Animated Found-Item Index Card (2.8s on GameState.loot_card_requested) with painted Nano Banana icon
# - Full Modal Suite: ArmoryWizardView, CaliforniaMapView, 2-Column Painted Storefront Vendors,
#   Painted Character Portrait Dialogue, Treehouse Secret Shoebox Relic Picker, & 'GALAXY FINGER '94' Arcade Minigame!

const INK: Color = Color("#16110d")
const STARTER_RELICS: Array[String] = [
	"pog_slammer",
	"walkman_headphones",
	"wrist_slingshot",
	"spy_periscope",
	"lucky_skate_wheel",
	"road_atlas"
]
const RADIO_ORDER: Array[String] = ["surf_spy", "skate_punk", "synth_cruise"]

var room_label: Label
var hearts_label: Label
var grenades_label: Label
var patience_bar: ProgressBar
var patience_label: Label
var radio_pill_btn: Button
var relic_pills_box: HBoxContainer
var scrap_badge_lbl: Label
var cash_badge_lbl: Label
var music_btn: Button
var mute_btn: Button

var toast_box: PanelContainer
var toast_label: Label
var toast_timer: float = 0.0

var _loot_card: _ComicLootCard
var _loot_card_timer: float = 0.0
var _loot_card_max: float = 2.8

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
var _arcade_last_msg: String = "STOP THE LASER FINGER INSIDE THE GREEN BULLSEYE!"
var _arcade_last_col: Color = Color("#4cc9f0")
var _arcade_bar_ctrl: _ArcadeReflexCanvas = null
var _arcade_action_btn: Button = null
var _arcade_wallet_lbl: Label = null
var _arcade_status_lbl: Label = null

# ==============================================================================
# PAINTED SPRITE SUB-CONTROLS (LOOT CARD, PORTRAITS, VENDOR ICONS, RELICS, ARCADE)
# ==============================================================================

class _ComicLootCard extends Control:
	var item_tag: String = "SCAVENGED"
	var item_name: String = "Assorted 90s Junk"
	var scrap_gain: int = 0
	var cash_gain: int = 0
	var bomb_gain: int = 0
	var has_event: bool = false

	func _draw_pill(rect: Rect2, txt: String, bg: Color) -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = Color("#16110d")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		draw_style_box(sb, rect)
		var font: Font = ThemeDB.fallback_font
		var t_sz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 11)
		var tx: float = rect.position.x + (rect.size.x - t_sz.x) * 0.5
		var ty: float = rect.position.y + (rect.size.y + t_sz.y * 0.70) * 0.5
		draw_string(font, Vector2(tx, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#16110d"))

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var card_r := Rect2(2.0, 4.0, w - 4.0, h - 6.0)

		var sh_sb := StyleBoxFlat.new()
		sh_sb.bg_color = Color(0.05, 0.04, 0.03, 0.42)
		sh_sb.set_corner_radius_all(9)
		draw_style_box(sh_sb, Rect2(card_r.position + Vector2(4.0, 5.0), card_r.size))

		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color("#fff8e4")
		card_sb.border_color = Color("#16110d")
		card_sb.set_border_width_all(3)
		card_sb.set_corner_radius_all(9)
		draw_style_box(card_sb, card_r)

		# Ruled 90s index-card lines
		draw_line(Vector2(76.0, 31.0), Vector2(w - 12.0, 31.0), Color(0.85, 0.32, 0.32, 0.36), 1.5)
		draw_line(Vector2(76.0, 54.0), Vector2(w - 12.0, 54.0), Color(0.28, 0.56, 0.85, 0.24), 1.2)

		# Painted Nano Banana loot icon on left of index card
		var icon_key: String = "shop_scrap_crate"
		if bomb_gain > 0 and scrap_gain <= 0:
			icon_key = "throw_fizz_bomb"
		var loot_tex: Texture2D = PropSpriteLoader.get_ui_icon(icon_key)
		WeaponRenderer._draw_fitted_tex(self, loot_tex, Rect2(12.0, 14.0, 56.0, 62.0))

		var font: Font = ThemeDB.fallback_font
		var head_txt: String = "[%s] FOUND:" % item_tag
		draw_string(font, Vector2(76.0, 24.0), head_txt, HORIZONTAL_ALIGNMENT_LEFT, w - 88.0, 11, Color("#b8332a"))
		draw_string(font, Vector2(76.0, 45.0), item_name + "!", HORIZONTAL_ALIGNMENT_LEFT, w - 88.0, 13, Color("#16110d"))

		var px: float = 76.0
		var py: float = 59.0
		if scrap_gain > 0:
			_draw_pill(Rect2(px, py, 92.0, 20.0), "+%d 🔧 SCRAP" % scrap_gain, Color("#ffd23f"))
			px += 98.0
		if cash_gain > 0:
			_draw_pill(Rect2(px, py, 82.0, 20.0), "+$%d CASH" % cash_gain, Color("#52e068"))
			px += 88.0
		if bomb_gain > 0:
			_draw_pill(Rect2(px, py, 82.0, 20.0), "+%d 💣 BOMB" % bomb_gain, Color("#ff9f1c"))
			px += 88.0
		if has_event and px + 76.0 <= w - 6.0:
			_draw_pill(Rect2(px, py, 78.0, 20.0), "🔑 KEY!", Color("#4cc9f0"))

class _PortraitBadgeCanvas extends Control:
	var speaker_key: String = "dad"

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var key: String = speaker_key.to_lower()

		var sprite_name: String = "char_kid_idle_0"
		var bg_col := Color("#ffe082")
		var head_u: float = 0.50

		if key.contains("dad"):
			sprite_name = "char_dad"
			bg_col = Color("#ffd23f")
			head_u = 0.50
		elif key.contains("mom"):
			sprite_name = "char_mom"
			bg_col = Color("#ffb76b")
			head_u = 0.68
		elif key.contains("rick"):
			sprite_name = "char_rick"
			bg_col = Color("#ff8fab")
			head_u = 0.54
		elif key.contains("flo"):
			sprite_name = "char_flo"
			bg_col = Color("#7bdff2")
			head_u = 0.63
		elif key.contains("ranger") or key.contains("gus"):
			sprite_name = "char_ranger"
			bg_col = Color("#74c69d")
			head_u = 0.55

		var bg_sb := StyleBoxFlat.new()
		bg_sb.bg_color = bg_col
		bg_sb.border_color = Color("#16110d")
		bg_sb.set_border_width_all(3)
		bg_sb.set_corner_radius_all(10)
		draw_style_box(bg_sb, r)

		var tex: Texture2D = PropSpriteLoader.get_side_sprite(sprite_name)
		if tex == null:
			tex = PropSpriteLoader.get_side_sprite("char_kid_idle_0")

		if tex != null:
			var tw: float = maxf(1.0, float(tex.get_width()))
			var th: float = maxf(1.0, float(tex.get_height()))
			# Crop top 42% of painted character sprite for crisp head & shoulders portrait
			var src_h: float = th * 0.42
			var src_w: float = minf(tw, src_h * 1.10)
			var src_x: float = clampf(tw * head_u - src_w * 0.5, 0.0, maxf(0.0, tw - src_w))
			var src_rect := Rect2(src_x, 0.0, src_w, src_h)

			var inner := Rect2(3.0, 3.0, maxf(4.0, size.x - 6.0), maxf(4.0, size.y - 6.0))
			var fit: float = minf(
				inner.size.x / maxf(1.0, src_rect.size.x),
				inner.size.y / maxf(1.0, src_rect.size.y)
			)
			var dst_sz := src_rect.size * fit
			var dst_pos := Vector2(
				inner.position.x + (inner.size.x - dst_sz.x) * 0.5,
				inner.end.y - dst_sz.y
			)
			draw_texture_rect_region(tex, Rect2(dst_pos, dst_sz), src_rect)

		# Re-stroke outer dark-ink frame cleanly on top of cropped portrait edge
		var frame_sb := StyleBoxFlat.new()
		frame_sb.bg_color = Color(0, 0, 0, 0)
		frame_sb.border_color = Color("#16110d")
		frame_sb.set_border_width_all(3)
		frame_sb.set_corner_radius_all(10)
		draw_style_box(frame_sb, r)

class _VendorItemCanvas extends Control:
	var offer_kind: String = "heal"
	var offer_id: String = ""
	var relic_id: String = ""

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var box_sb := StyleBoxFlat.new()
		box_sb.bg_color = Color("#fff8e8")
		box_sb.border_color = Color("#16110d")
		box_sb.set_border_width_all(2)
		box_sb.set_corner_radius_all(8)
		draw_style_box(box_sb, r)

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
		WeaponRenderer._draw_fitted_tex(self, tex, Rect2(5.0, 5.0, size.x - 10.0, size.y - 10.0))

class _RelicCardIcon extends Control:
	var relic_id: String = "pog_slammer"
	var dimmed: bool = false
	var framed: bool = true

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if framed:
			var bg_sb := StyleBoxFlat.new()
			bg_sb.bg_color = Color("#241b15") if not dimmed else Color("#3a342e")
			bg_sb.border_color = Color("#16110d")
			bg_sb.set_border_width_all(2)
			bg_sb.set_corner_radius_all(6)
			draw_style_box(bg_sb, r)

		var pad: float = 6.0 if framed else 1.0
		var fit_s: float = maxf(0.25, (minf(size.x, size.y) - pad) / 48.0)
		WeaponRenderer.draw_part_icon(self, size * 0.5, "relic", relic_id, fit_s)

		if dimmed and framed:
			var dim_sb := StyleBoxFlat.new()
			dim_sb.bg_color = Color(0.08, 0.06, 0.05, 0.55)
			dim_sb.border_color = Color("#16110d")
			dim_sb.set_border_width_all(2)
			dim_sb.set_corner_radius_all(6)
			draw_style_box(dim_sb, r)

class _ArcadeReflexCanvas extends Control:
	var hud_ref: ExplorationHUD = null

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		# Retro 1994 CRT Space Screen
		draw_rect(r, Color("#0d061a"), true)

		# CRT horizontal scanlines
		var sy: float = 4.0
		while sy < size.y:
			draw_line(Vector2(0.0, sy), Vector2(size.x, sy), Color(0.35, 0.85, 1.0, 0.06), 1.0)
			sy += 4.0

		var pad_x: float = 28.0
		var track_w: float = size.x - pad_x * 2.0
		var track_y: float = 28.0
		var track_h: float = 34.0

		# Outer consolation track
		draw_rect(Rect2(pad_x, track_y, track_w, track_h), Color("#24173d"), true)
		# Near-hit amber ring (0.28 .. 0.72)
		draw_rect(Rect2(pad_x + track_w * 0.28, track_y + 2.0, track_w * 0.44, track_h - 4.0), Color("#7a4419"), true)
		# GREEN JACKPOT BULLSEYE ZONE (0.40 .. 0.60)
		var bull_x: float = pad_x + track_w * 0.40
		var bull_w: float = track_w * 0.20
		draw_rect(Rect2(bull_x, track_y, bull_w, track_h), Color("#2dc653"), true)
		draw_rect(Rect2(bull_x, track_y, bull_w, 8.0), Color(0.75, 1.0, 0.82, 0.45), true)
		draw_rect(Rect2(bull_x, track_y, bull_w, track_h), Color("#ffd23f"), false, 2.5)

		draw_rect(Rect2(pad_x, track_y, track_w, track_h), Color("#4cc9f0"), false, 2.8)
		draw_string(
			ThemeDB.fallback_font,
			Vector2(bull_x + bull_w * 0.5 - 32.0, track_y - 7.0),
			"★ JACKPOT ★",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			11,
			Color("#52e068")
		)

		# Oscillating Laser-Finger Reticle (zero polygons!)
		var cur_u: float = hud_ref._arcade_cursor if hud_ref != null else 0.5
		var cx: float = pad_x + track_w * clampf(cur_u, 0.0, 1.0)
		var cy: float = track_y + track_h * 0.5

		draw_line(Vector2(cx, track_y - 8.0), Vector2(cx, track_y + track_h + 8.0), Color("#ff477e"), 4.5)
		draw_circle(Vector2(cx, cy), 11.0, Color("#16110d"))
		draw_circle(Vector2(cx, cy), 8.5, Color("#ffd23f"))
		draw_circle(Vector2(cx, cy), 3.8, Color.WHITE)

		if hud_ref != null:
			draw_string(
				ThemeDB.fallback_font,
				Vector2(pad_x, size.y - 8.0),
				hud_ref._arcade_last_msg,
				HORIZONTAL_ALIGNMENT_CENTER,
				track_w,
				12,
				hud_ref._arcade_last_col
			)

		draw_rect(r, Color("#9b5de5"), false, 3.0)

# ==============================================================================
# LIFECYCLE & TOP HUD BAR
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

func _make_style(bg: Color, border: Color = INK, bw: int = 3, radius: int = 10, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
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

func _make_btn(text: String, bg: Color = Color("#ffd23f"), fg: Color = INK, fsize: int = 14, pad_h: int = 10, pad_v: int = 6) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", Color("#585048"))
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_stylebox_override("normal", _make_style(bg, INK, 3, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.12), INK, 3, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.10), INK, 3, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("disabled", _make_style(Color("#9e9486"), Color("#4a4036"), 2, 8, pad_h, pad_v))
	return b

func _build_hud() -> void:
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 66
	top_bar.add_theme_stylebox_override("panel", _make_style(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 6))
	add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	top_bar.add_child(hbox)

	# 1. Left Card: Stage Title + ♥ Hearts + 💣 Active Throwable
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(250, 0)
	left_card.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 3, 8, 9, 4))
	hbox.add_child(left_card)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 2)
	left_card.add_child(lv)

	room_label = Label.new()
	room_label.text = GameState.current_room_title
	room_label.clip_text = true
	room_label.add_theme_color_override("font_color", INK)
	room_label.add_theme_font_size_override("font_size", 12)
	lv.add_child(room_label)

	var stats_h := HBoxContainer.new()
	stats_h.add_theme_constant_override("separation", 10)
	lv.add_child(stats_h)

	hearts_label = Label.new()
	hearts_label.add_theme_color_override("font_color", Color("#d92638"))
	hearts_label.add_theme_font_size_override("font_size", 13)
	stats_h.add_child(hearts_label)

	grenades_label = Label.new()
	grenades_label.add_theme_color_override("font_color", Color("#c85a08"))
	grenades_label.add_theme_font_size_override("font_size", 12)
	stats_h.add_child(grenades_label)

	# 2. Center Card: Dad's Patience Gauge + Car Radio Mixtape Pill + Painted Relic Mini-Pills
	var mid_card := PanelContainer.new()
	mid_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_card.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 3, 8, 9, 4))
	hbox.add_child(mid_card)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 3)
	mid_card.add_child(mv)

	var mid_top := HBoxContainer.new()
	mid_top.add_theme_constant_override("separation", 6)
	mv.add_child(mid_top)

	patience_label = Label.new()
	patience_label.text = "DAD'S PATIENCE: 105s"
	patience_label.add_theme_color_override("font_color", INK)
	patience_label.add_theme_font_size_override("font_size", 12)
	mid_top.add_child(patience_label)

	radio_pill_btn = _make_btn("📻 99.1 SURF-SPY FM", Color("#4cc9f0"), INK, 10, 6, 1)
	radio_pill_btn.pressed.connect(_cycle_car_radio)
	mid_top.add_child(radio_pill_btn)

	relic_pills_box = HBoxContainer.new()
	relic_pills_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relic_pills_box.alignment = BoxContainer.ALIGNMENT_END
	relic_pills_box.add_theme_constant_override("separation", 4)
	mid_top.add_child(relic_pills_box)

	patience_bar = ProgressBar.new()
	patience_bar.max_value = 100.0
	patience_bar.value = 100.0
	patience_bar.show_percentage = false
	patience_bar.custom_minimum_size = Vector2(140, 14)
	patience_bar.add_theme_stylebox_override("background", _make_style(Color("#d9ccb2"), INK, 2, 4, 0, 0))
	patience_bar.add_theme_stylebox_override("fill", _make_style(Color("#52e068"), INK, 2, 4, 0, 0))
	mv.add_child(patience_bar)

	# 3. Simplified 2-Currency Satchel Card (🔧 SCRAP & 💵 CASH ONLY!)
	var sat_card := PanelContainer.new()
	sat_card.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 3, 8, 7, 5))
	hbox.add_child(sat_card)

	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 6)
	sat_card.add_child(sh)

	var scrap_pill := PanelContainer.new()
	scrap_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	scrap_pill.tooltip_text = "2x4 SCRAP: Universal tinkering currency for forging guns, upgrades & Gun-Tape!"
	scrap_pill.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 2, 6, 8, 3))
	sh.add_child(scrap_pill)
	scrap_badge_lbl = Label.new()
	scrap_badge_lbl.add_theme_color_override("font_color", INK)
	scrap_badge_lbl.add_theme_font_size_override("font_size", 14)
	scrap_pill.add_child(scrap_badge_lbl)

	var cash_pill := PanelContainer.new()
	cash_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	cash_pill.tooltip_text = "ALLOWANCE CASH: Spend at 99¢ Mart, Arcade, Chrome Diner & Redwood Trading Post!"
	cash_pill.add_theme_stylebox_override("panel", _make_style(Color("#52e068"), INK, 2, 6, 8, 3))
	sh.add_child(cash_pill)
	cash_badge_lbl = Label.new()
	cash_badge_lbl.add_theme_color_override("font_color", INK)
	cash_badge_lbl.add_theme_font_size_override("font_size", 14)
	cash_pill.add_child(cash_badge_lbl)

	# 4. Right Buttons: 🗺️ CA MAP, 🛠️ ARMORY, 🎵 MUSIC, 🔊 SFX
	var map_btn := _make_btn("🗺️ CA MAP", Color("#4cc9f0"), INK, 13, 9, 5)
	map_btn.pressed.connect(open_roadtrip_map)
	hbox.add_child(map_btn)

	var armory_btn := _make_btn("🛠️ ARMORY", Color("#ff9f1c"), INK, 13, 9, 5)
	armory_btn.pressed.connect(func(): open_forge(GameState.current_hub == "home"))
	hbox.add_child(armory_btn)

	music_btn = _make_btn("🎵 OFF" if MusicEngine.music_muted else "🎵 MUSIC", Color("#52e068"), INK, 13, 8, 5)
	music_btn.pressed.connect(func():
		var is_muted: bool = MusicEngine.toggle_music()
		music_btn.text = "🎵 OFF" if is_muted else "🎵 MUSIC"
	)
	hbox.add_child(music_btn)

	mute_btn = _make_btn("🔊 OFF" if AudioSynth.muted else "🔊 SFX", Color("#ffd23f"), INK, 13, 8, 5)
	mute_btn.pressed.connect(func():
		AudioSynth.muted = not AudioSynth.muted
		mute_btn.text = "🔊 OFF" if AudioSynth.muted else "🔊 SFX"
	)
	hbox.add_child(mute_btn)

	# Compact auto-fading controls pill (disappears smoothly after 6s so 3D foreground stays 100% unobstructed!)
	var hint_bar := PanelContainer.new()
	hint_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint_bar.offset_top = -38
	hint_bar.offset_bottom = -8
	hint_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_bar.add_theme_stylebox_override("panel", _make_style(Color(0.11, 0.08, 0.06, 0.84), INK, 2, 8, 14, 4))
	add_child(hint_bar)
	var hint_lbl := Label.new()
	hint_lbl.text = "WASD: Walk 3D Diorama  |  E / SPACE: Rummage, Prank & Sabotage Rival Cars  |  CA MAP / ARMORY"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_color_override("font_color", Color("#f6eed8"))
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_bar.add_child(hint_lbl)
	var hint_tw := create_tween()
	hint_tw.tween_interval(6.0)
	hint_tw.tween_property(hint_bar, "modulate:a", 0.0, 1.0)
	hint_tw.tween_callback(func(): hint_bar.visible = false)

	# Animated Found-Item Index Card (below top bar on left, 2.8s!)
	_loot_card = _ComicLootCard.new()
	_loot_card.visible = false
	_loot_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loot_card.position = Vector2(20.0, 76.0)
	_loot_card.size = Vector2(420.0, 90.0)
	_loot_card.pivot_offset = Vector2(210.0, 45.0)
	add_child(_loot_card)

	# Floating Toast Banner (auto-sizing pill right of center — zero text clipping, zero overlap with Found-Item Card!)
	toast_box = PanelContainer.new()
	toast_box.visible = false
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toast_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	toast_box.offset_right = -22
	toast_box.offset_top = 78
	toast_box.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 3, 10, 14, 7))
	add_child(toast_box)
	toast_label = Label.new()
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_color_override("font_color", INK)
	toast_label.add_theme_font_size_override("font_size", 13)
	toast_box.add_child(toast_label)

func _cycle_car_radio() -> void:
	var cur_idx: int = RADIO_ORDER.find(GameState.car_radio_id)
	var next_idx: int = (cur_idx + 1) % RADIO_ORDER.size()
	GameState.car_radio_id = RADIO_ORDER[next_idx]
	var r_info: Dictionary = GameState.CAR_RADIOS[GameState.car_radio_id]
	AudioSynth.play_reload(false)
	show_toast("📻 %s (%s)" % [str(r_info["name"]), str(r_info["desc"])], r_info["color"] as Color)
	_refresh_hud()

func _on_loot_card_requested(item_data: Dictionary) -> void:
	_loot_card.item_tag = str(item_data.get("tag", "FOUND"))
	_loot_card.item_name = str(item_data.get("name", "90s Tinkering Stash"))
	_loot_card.scrap_gain = int(item_data.get("scrap_gained", item_data.get("scrap", 0)))
	_loot_card.cash_gain = int(item_data.get("cash_gained", item_data.get("cash", 0)))
	_loot_card.bomb_gain = int(item_data.get("grenade_gained", item_data.get("grenade", 0)))
	_loot_card.has_event = item_data.has("event")
	_loot_card.visible = true
	_loot_card.rotation_degrees = -1.2
	_loot_card.scale = Vector2(0.84, 0.84)
	_loot_card.modulate = Color.WHITE
	_loot_card_timer = _loot_card_max
	_loot_card.queue_redraw()

# ==============================================================================
# MODAL SHELL & RUNTIME LOOP
# ==============================================================================

func _build_modal_shell() -> void:
	modal_backdrop = ColorRect.new()
	modal_backdrop.visible = false
	modal_backdrop.color = Color(0.06, 0.04, 0.03, 0.72)
	modal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(modal_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_backdrop.add_child(center)

	modal_panel = PanelContainer.new()
	modal_panel.custom_minimum_size = Vector2(680, 0)
	modal_panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 4, 14, 16, 14))
	center.add_child(modal_panel)

	modal_content = VBoxContainer.new()
	modal_content.add_theme_constant_override("separation", 10)
	modal_panel.add_child(modal_content)

func _set_modal_frame_mode(full_custom_canvas: bool, min_w: float = 680.0) -> void:
	if full_custom_canvas:
		modal_panel.custom_minimum_size = Vector2.ZERO
		modal_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		modal_panel.custom_minimum_size = Vector2(min_w, 0)
		modal_panel.add_theme_stylebox_override("panel", _make_style(Color("#f6eed8"), INK, 4, 14, 16, 14))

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
	if music_btn:
		music_btn.text = "🎵 OFF" if MusicEngine.music_muted else "🎵 MUSIC"
	if mute_btn:
		mute_btn.text = "🔊 OFF" if AudioSynth.muted else "🔊 SFX"

func show_toast(text: String, color: Color) -> void:
	toast_label.text = text
	toast_box.add_theme_stylebox_override("panel", _make_style(color, INK, 3, 10, 12, 6))
	toast_box.visible = true
	toast_timer = 2.2

func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_box.visible = false

	if _loot_card_timer > 0.0:
		_loot_card_timer -= delta
		var elapsed_card: float = _loot_card_max - _loot_card_timer
		if elapsed_card < 0.16:
			var s_in: float = lerpf(0.84, 1.02, elapsed_card / 0.16)
			_loot_card.scale = Vector2(s_in, s_in)
		else:
			_loot_card.scale = Vector2.ONE
		if _loot_card_timer <= 0.0:
			_loot_card.visible = false
		elif _loot_card_timer < 0.28:
			_loot_card.modulate.a = clampf(_loot_card_timer / 0.28, 0.0, 1.0)

	if patience_bar:
		var pct: float = (GameState.patience_timer / maxf(1.0, GameState.patience_max)) * 100.0
		patience_bar.value = pct
		var p_col: Color = Color("#52e068") if pct > 45.0 else (Color("#ff9f1c") if pct > 18.0 else Color("#ff3b30"))
		patience_bar.add_theme_stylebox_override("fill", _make_style(p_col, INK, 2, 4, 0, 0))
		var tag: String = " (PAUSED)" if GameState.modal_open else ""
		patience_label.text = "DAD'S PATIENCE: %ds%s" % [ceili(GameState.patience_timer), tag]

	if _arcade_open and _arcade_spinning:
		_arcade_time += delta
		_arcade_cursor = 0.5 + 0.47 * sin(_arcade_time * 5.6)
		if _arcade_bar_ctrl != null:
			_arcade_bar_ctrl.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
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
	grenades_label.text = "💣 %d/%d %s" % [GameState.grenades, GameState.max_grenades, str(t_info["short"])]

	scrap_badge_lbl.text = "🔧 SCRAP: %d" % GameState.scrap
	cash_badge_lbl.text = "💵 CASH: $%d" % GameState.cash

	if radio_pill_btn != null and GameState.CAR_RADIOS.has(GameState.car_radio_id):
		var r_data: Dictionary = GameState.CAR_RADIOS[GameState.car_radio_id]
		var r_col: Color = r_data["color"] as Color
		radio_pill_btn.text = "📻 " + str(r_data["name"])
		radio_pill_btn.tooltip_text = "%s — %s (Click to cycle mixtape!)" % [str(r_data["name"]), str(r_data["desc"])]
		radio_pill_btn.add_theme_stylebox_override("normal", _make_style(r_col, INK, 2, 6, 6, 1))
		radio_pill_btn.add_theme_stylebox_override("hover", _make_style(r_col.lightened(0.14), INK, 2, 6, 6, 1))

	if relic_pills_box != null:
		for c in relic_pills_box.get_children():
			c.queue_free()
		for r_id in GameState.owned_relics:
			if not GameState.RELICS.has(r_id):
				continue
			var rel: Dictionary = GameState.RELICS[r_id]
			var rel_col: Color = rel["color"] as Color
			var pill := PanelContainer.new()
			pill.mouse_filter = Control.MOUSE_FILTER_STOP
			pill.tooltip_text = "%s\n%s" % [str(rel["name"]), str(rel["desc"])]
			pill.add_theme_stylebox_override("panel", _make_style(rel_col, INK, 2, 5, 4, 1))

			var ph := HBoxContainer.new()
			ph.add_theme_constant_override("separation", 3)
			pill.add_child(ph)

			var ri := _RelicCardIcon.new()
			ri.relic_id = r_id
			ri.framed = false
			ri.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ri.custom_minimum_size = Vector2(18, 18)
			ph.add_child(ri)

			var rl := Label.new()
			rl.text = str(rel["icon"])
			rl.add_theme_color_override("font_color", INK)
			rl.add_theme_font_size_override("font_size", 10)
			ph.add_child(rl)

			relic_pills_box.add_child(pill)

# ==============================================================================
# 1. MODULAR 2x4 ARMORY & WEAPON WIZARD MODAL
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
# 2. ILLUSTRATED CALIFORNIA COAST ROAD-TRIP MAP MODAL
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
# 3. COMIC PORTRAIT DIALOGUE MODAL (PAINTED CHARACTER HEAD PORTRAITS!)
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
	_set_modal_frame_mode(false, 660.0)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	modal_content.add_child(top_h)

	var portrait := _PortraitBadgeCanvas.new()
	portrait.speaker_key = _dialogue_speaker
	portrait.custom_minimum_size = Vector2(92, 92)
	top_h.add_child(portrait)

	var speech_v := VBoxContainer.new()
	speech_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_v.add_theme_constant_override("separation", 6)
	top_h.add_child(speech_v)

	var name_row := HBoxContainer.new()
	speech_v.add_child(name_row)

	var head := Label.new()
	head.text = _dialogue_speaker.to_upper()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_color_override("font_color", Color("#d93829"))
	head.add_theme_font_size_override("font_size", 22)
	name_row.add_child(head)

	var page_lbl := Label.new()
	page_lbl.text = "%d / %d" % [_dialogue_idx + 1, _dialogue_lines.size()]
	page_lbl.add_theme_color_override("font_color", Color("#6e5d4f"))
	page_lbl.add_theme_font_size_override("font_size", 13)
	name_row.add_child(page_lbl)

	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _make_style(Color("#fffdf5"), INK, 3, 10, 14, 12))
	speech_v.add_child(bubble)

	var body := Label.new()
	body.text = str(_dialogue_lines[_dialogue_idx])
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_color_override("font_color", INK)
	body.add_theme_font_size_override("font_size", 17)
	bubble.add_child(body)

	var is_last: bool = (_dialogue_idx >= _dialogue_lines.size() - 1)
	var btn := _make_btn("GOT IT! [E / SPACE]" if is_last else "NEXT ▶ [E / SPACE]", Color("#ffd23f"), INK, 15, 14, 8)
	btn.pressed.connect(_advance_dialogue)
	modal_content.add_child(btn)

func _advance_dialogue() -> void:
	AudioSynth.play_voice(_dialogue_speaker.to_lower())
	_dialogue_idx += 1
	if _dialogue_idx >= _dialogue_lines.size():
		_dialogue_lines.clear()
		close_modal()
	else:
		_render_dialogue()

# ==============================================================================
# 4. OVERHAULED 2-COLUMN ILLUSTRATED STOREFRONT VENDOR MODAL (RICK / FLO / RANGER GUS)
# ==============================================================================

func _format_offer_price(cost: Dictionary) -> String:
	var c_cash: int = int(cost.get("cash", 0))
	var c_scrap: int = int(cost.get("scrap", 0))
	var parts := PackedStringArray()
	if c_cash > 0:
		parts.append("💵 $%d CASH" % c_cash)
	if c_scrap > 0:
		parts.append("🔧 %d SCRAP" % c_scrap)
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
	_set_modal_frame_mode(false, 900.0)

	var theme_col := Color("#d93b34")
	var shop_banner_title: String = "%s'S ROADSIDE COUNTER" % vendor_name.to_upper()
	if vendor_id == "rick":
		theme_col = Color("#d93b34")
		shop_banner_title = "⛽ RICK'S 99¢ SURF-GAS & NEON COUNTER — MORRO BAY"
	elif vendor_id == "flo":
		theme_col = Color("#1b9aaa")
		shop_banner_title = "🍔 FLO'S CHROME STAR BOARDWALK DINER — MONTEREY"
	elif vendor_id == "ranger":
		theme_col = Color("#2d6a4f")
		shop_banner_title = "🌲 RANGER GUS'S REDWOOD TRADING POST — HUMBOLDT"

	# Storefront Marquee Banner
	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _make_style(theme_col, INK, 3, 10, 12, 8))
	modal_content.add_child(banner)

	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 10)
	banner.add_child(bh)

	var b_title := Label.new()
	b_title.text = shop_banner_title
	b_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_title.add_theme_color_override("font_color", Color.WHITE)
	b_title.add_theme_font_size_override("font_size", 17)
	bh.add_child(b_title)

	if GameState.has_relic("road_atlas"):
		var disc_pill := PanelContainer.new()
		disc_pill.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 2, 6, 7, 2))
		bh.add_child(disc_pill)
		var dl := Label.new()
		dl.text = "🗺️ -$1 ATLAS DISCOUNT!"
		dl.add_theme_color_override("font_color", INK)
		dl.add_theme_font_size_override("font_size", 11)
		disc_pill.add_child(dl)

	var w_cash := PanelContainer.new()
	w_cash.add_theme_stylebox_override("panel", _make_style(Color("#52e068"), INK, 2, 6, 8, 2))
	bh.add_child(w_cash)
	var wcl := Label.new()
	wcl.text = "💵 CASH: $%d" % GameState.cash
	wcl.add_theme_color_override("font_color", INK)
	wcl.add_theme_font_size_override("font_size", 13)
	w_cash.add_child(wcl)

	var w_scrap := PanelContainer.new()
	w_scrap.add_theme_stylebox_override("panel", _make_style(Color("#ffd23f"), INK, 2, 6, 8, 2))
	bh.add_child(w_scrap)
	var wsl := Label.new()
	wsl.text = "🔧 SCRAP: %d" % GameState.scrap
	wsl.add_theme_color_override("font_color", INK)
	wsl.add_theme_font_size_override("font_size", 13)
	w_scrap.add_child(wsl)

	# Vendor Painted Portrait & Quote Strip
	var greet_h := HBoxContainer.new()
	greet_h.add_theme_constant_override("separation", 10)
	modal_content.add_child(greet_h)

	var port := _PortraitBadgeCanvas.new()
	port.speaker_key = vendor_id
	port.custom_minimum_size = Vector2(68, 68)
	greet_h.add_child(port)

	var q_panel := PanelContainer.new()
	q_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_panel.add_theme_stylebox_override("panel", _make_style(Color("#fffdf5"), INK, 2, 8, 12, 8))
	greet_h.add_child(q_panel)
	var ql := Label.new()
	ql.text = "\"%s\"   (HP: %d/%d ♥  •  POUCH: %d/%d 💣)" % [quote, GameState.hearts, GameState.max_hearts, GameState.grenades, GameState.max_grenades]
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ql.add_theme_color_override("font_color", Color("#3d2c1e"))
	ql.add_theme_font_size_override("font_size", 13)
	q_panel.add_child(ql)

	# 2-Column Painted Storefront Menu Cards!
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	modal_content.add_child(grid)

	var offers: Array = GameState.get_vendor_offers(vendor_id)
	for raw_offer in offers:
		var offer: Dictionary = raw_offer
		var rem: int = int(offer["remaining"])
		var cost_dict: Dictionary = offer["cost"]
		var can_buy: bool = (rem > 0) and GameState.can_afford(cost_dict)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_style(
			Color("#fffdf7") if rem > 0 else Color("#d9d0be"),
			INK, 3, 9, 10, 8
		))
		grid.add_child(card)

		var ch := HBoxContainer.new()
		ch.add_theme_constant_override("separation", 10)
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

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		cv.add_child(top_r)

		var nl := Label.new()
		nl.text = str(offer["name"])
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		nl.add_theme_color_override("font_color", INK)
		nl.add_theme_font_size_override("font_size", 13)
		top_r.add_child(nl)

		var stock_l := Label.new()
		stock_l.text = ("%d LEFT" % rem) if rem > 0 else "SOLD OUT"
		stock_l.add_theme_color_override("font_color", Color("#1b6ca8") if rem > 0 else Color("#b8252f"))
		stock_l.add_theme_font_size_override("font_size", 11)
		top_r.add_child(stock_l)

		var dl2 := Label.new()
		dl2.text = str(offer["desc"])
		dl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl2.add_theme_color_override("font_color", Color("#4a3828"))
		dl2.add_theme_font_size_override("font_size", 11)
		cv.add_child(dl2)

		var price_txt: String = _format_offer_price(cost_dict)
		var buy_col: Color = Color("#ffd23f") if cost_dict.has("scrap") else Color("#52e068")
		var buy_btn := _make_btn(
			("BUY — " + price_txt) if rem > 0 else "SOLD OUT",
			buy_col, INK, 12, 10, 4
		)
		buy_btn.disabled = not can_buy
		buy_btn.pressed.connect(func():
			if GameState.buy_vendor_offer(offer):
				_render_vendor(vendor_id, vendor_name, quote)
		)
		cv.add_child(buy_btn)

	var close_btn := _make_btn("LEAVE COUNTER [ESC]", Color("#ffd23f"), INK, 14, 14, 7)
	close_btn.pressed.connect(close_modal)
	modal_content.add_child(close_btn)

# ==============================================================================
# 5. TREEHOUSE HQ SECRET SHOEBOX RELIC PICKER & COLLECTION MODAL
# ==============================================================================

func open_relic_picker() -> void:
	_dialogue_lines.clear()
	GameState.set_modal_open(true)
	modal_backdrop.visible = true
	_render_relic_picker()

func _render_relic_picker() -> void:
	_clear_modal()
	_set_modal_frame_mode(false, 900.0)

	var already_picked: bool = GameState.completed_events.has("treehouse_relic_picked")

	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", _make_style(Color("#2a1d15"), INK, 3, 10, 12, 8))
	modal_content.add_child(banner)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	banner.add_child(bv)

	var head := Label.new()
	head.text = "🌳 TREEHOUSE HQ — SECRET 1990s SHOEBOX RELIC STASH!"
	head.add_theme_color_override("font_color", Color("#ffd23f"))
	head.add_theme_font_size_override("font_size", 18)
	bv.add_child(head)

	var sub := Label.new()
	if not already_picked:
		sub.text = "PICK 1 FREE STARTING 90s KID RELIC FOR YOUR CALIFORNIA ROAD TRIP (PERMANENT PASSIVE BUFF!):"
		sub.add_theme_color_override("font_color", Color("#52e068"))
	else:
		sub.text = "SHOEBOX STASH CLAIMED! ALL OWNED RELICS GRANT THEIR PASSIVE BONUSES SIMULTANEOUSLY:"
		sub.add_theme_color_override("font_color", Color("#b8ecff"))
	sub.add_theme_font_size_override("font_size", 12)
	bv.add_child(sub)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	modal_content.add_child(grid)

	var show_ids: Array[String] = []
	if not already_picked:
		show_ids = STARTER_RELICS.duplicate()
	else:
		for rk in GameState.RELICS.keys():
			show_ids.append(str(rk))

	for r_id in show_ids:
		if not GameState.RELICS.has(r_id):
			continue
		var r_info: Dictionary = GameState.RELICS[r_id]
		var owned: bool = GameState.has_relic(r_id)
		var r_col: Color = r_info["color"] as Color

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_style(
			Color("#fff5c8") if owned else Color("#faf4e4"),
			r_col if owned else INK,
			4 if owned else 2, 9, 9, 8
		))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		card.add_child(cv)

		var th := HBoxContainer.new()
		th.add_theme_constant_override("separation", 8)
		cv.add_child(th)

		var ic := _RelicCardIcon.new()
		ic.relic_id = r_id
		ic.dimmed = (already_picked and not owned)
		ic.custom_minimum_size = Vector2(60, 60)
		th.add_child(ic)

		var nl := Label.new()
		nl.text = str(r_info["name"])
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.add_theme_color_override("font_color", INK)
		nl.add_theme_font_size_override("font_size", 13)
		th.add_child(nl)

		var dl := Label.new()
		dl.text = str(r_info["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(0, 36)
		dl.add_theme_color_override("font_color", Color("#3d2c1e"))
		dl.add_theme_font_size_override("font_size", 11)
		cv.add_child(dl)

		if not already_picked:
			var pick_btn := _make_btn("★ CLAIM FREE RELIC!", r_col, INK, 12, 8, 5)
			pick_btn.pressed.connect(func():
				GameState.completed_events["treehouse_relic_picked"] = true
				GameState.grant_relic(r_id)
				AudioSynth.play_pickup()
				_render_relic_picker()
			)
			cv.add_child(pick_btn)
		else:
			var status_lbl := Label.new()
			status_lbl.text = "✓ EQUIPPED IN SATCHEL" if owned else "🔒 FIND AT COAST SHOPS / STOPS"
			status_lbl.add_theme_color_override("font_color", Color("#157a34") if owned else Color("#7d7265"))
			status_lbl.add_theme_font_size_override("font_size", 11)
			cv.add_child(status_lbl)

	var close_btn := _make_btn("CLOSE SHOEBOX STASH [ESC]", Color("#ffd23f"), INK, 14, 14, 7)
	close_btn.pressed.connect(close_modal)
	modal_content.add_child(close_btn)

# ==============================================================================
# 6. 99¢ MART 'GALAXY FINGER '94' ARCADE REFLEX CHALLENGE MODAL
# ==============================================================================

func open_arcade_minigame() -> void:
	_dialogue_lines.clear()
	_clear_modal()
	_set_modal_frame_mode(false, 700.0)
	modal_panel.add_theme_stylebox_override("panel", _make_style(Color("#1f1036"), Color("#ff477e"), 4, 14, 18, 16))

	_arcade_open = true
	_arcade_spinning = false
	_arcade_time = 0.0
	_arcade_cursor = 0.5
	_arcade_last_msg = "PRESS START TO LAUNCH THE LASER CURSOR — HIT THE GREEN ZONE!"
	_arcade_last_col = Color("#4cc9f0")

	GameState.set_modal_open(true)
	modal_backdrop.visible = true

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 10)
	modal_content.add_child(top_h)

	var marquee := Label.new()
	marquee.text = "🕹️ GALAXY FINGER '94 — 99¢ MART TURBO REFLEX CABINET!"
	marquee.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marquee.add_theme_color_override("font_color", Color("#ffd23f"))
	marquee.add_theme_font_size_override("font_size", 18)
	top_h.add_child(marquee)

	_arcade_wallet_lbl = Label.new()
	_arcade_wallet_lbl.add_theme_color_override("font_color", Color("#52e068"))
	_arcade_wallet_lbl.add_theme_font_size_override("font_size", 14)
	top_h.add_child(_arcade_wallet_lbl)

	var rules := Label.new()
	rules.text = "BULLSEYE JACKPOT: +$5 CASH & +5 🔧 SCRAP!   •   NEAR MISS CONSOLATION: +2 🔧 SCRAP!"
	rules.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rules.add_theme_color_override("font_color", Color("#e0c3fc"))
	rules.add_theme_font_size_override("font_size", 12)
	modal_content.add_child(rules)

	_arcade_bar_ctrl = _ArcadeReflexCanvas.new()
	_arcade_bar_ctrl.hud_ref = self
	_arcade_bar_ctrl.custom_minimum_size = Vector2(640, 96)
	modal_content.add_child(_arcade_bar_ctrl)

	_arcade_status_lbl = Label.new()
	_arcade_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arcade_status_lbl.add_theme_color_override("font_color", Color("#4cc9f0"))
	_arcade_status_lbl.add_theme_font_size_override("font_size", 14)
	modal_content.add_child(_arcade_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	modal_content.add_child(btn_row)

	_arcade_action_btn = _make_btn("START", Color("#52e068"), INK, 16, 16, 10)
	_arcade_action_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_arcade_action_btn.pressed.connect(_on_arcade_action_pressed)
	btn_row.add_child(_arcade_action_btn)

	var quit_btn := _make_btn("STEP AWAY [ESC]", Color("#ffd23f"), INK, 14, 14, 10)
	quit_btn.pressed.connect(close_modal)
	btn_row.add_child(quit_btn)

	_refresh_arcade_controls()

func _refresh_arcade_controls() -> void:
	if not _arcade_open:
		return
	var is_free_play: bool = not GameState.completed_events.has("arcade_played")
	if _arcade_wallet_lbl != null:
		_arcade_wallet_lbl.text = "💵 $%d  |  🔧 %d" % [GameState.cash, GameState.scrap]

	if _arcade_spinning:
		var hot_col := Color("#ff477e")
		_arcade_action_btn.text = "⚡ HIT JACKPOT! [SPACE / CLICK] ⚡"
		_arcade_action_btn.disabled = false
		_arcade_action_btn.add_theme_stylebox_override("normal", _make_style(hot_col, INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_stylebox_override("hover", _make_style(hot_col.lightened(0.12), INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_stylebox_override("pressed", _make_style(hot_col.darkened(0.10), INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_color_override("font_color", Color.WHITE)
		_arcade_action_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		_arcade_action_btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		_arcade_status_lbl.text = "LOCK ON WHEN THE LASER CROSSES THE GREEN BULLSEYE!"
	else:
		if is_free_play:
			_arcade_action_btn.text = "🪙 INSERT FREE 1ST-PLAY TOKEN! [SPACE / CLICK]"
			_arcade_action_btn.disabled = false
			_arcade_status_lbl.text = "JAMMED COIN SLOT — YOUR FIRST PLAY IS ON THE HOUSE!"
		else:
			var has_dollar: bool = GameState.can_afford_cash(1)
			_arcade_action_btn.text = "🪙 SPEND $1 CASH TO PLAY! [SPACE / CLICK]" if has_dollar else "NEED $1 ALLOWANCE TO PLAY!"
			_arcade_action_btn.disabled = not has_dollar
			_arcade_status_lbl.text = "INSERT $1 QUARTER CREDIT FOR ANOTHER SHOT AT THE $5 + 5🔧 JACKPOT!"
		var go_col := Color("#52e068")
		_arcade_action_btn.add_theme_stylebox_override("normal", _make_style(go_col, INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_stylebox_override("hover", _make_style(go_col.lightened(0.12), INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_stylebox_override("pressed", _make_style(go_col.darkened(0.10), INK, 3, 8, 16, 10))
		_arcade_action_btn.add_theme_color_override("font_color", INK)
		_arcade_action_btn.add_theme_color_override("font_hover_color", INK)
		_arcade_action_btn.add_theme_color_override("font_pressed_color", INK)

	if _arcade_bar_ctrl != null:
		_arcade_bar_ctrl.queue_redraw()

func _on_arcade_action_pressed() -> void:
	if not _arcade_open:
		return
	if _arcade_spinning:
		_trigger_arcade_stop()
		return

	var is_free_play: bool = not GameState.completed_events.has("arcade_played")
	if not is_free_play:
		if not GameState.spend_cash(1):
			AudioSynth.play_empty()
			return
	else:
		GameState.completed_events["arcade_played"] = true

	_arcade_spinning = true
	_arcade_time = randf_range(0.0, TAU)
	_arcade_last_msg = "AIM FOR THE GREEN CENTER ZONE!"
	_arcade_last_col = Color("#ffd23f")
	AudioSynth.play_finger_pew(2)
	_refresh_arcade_controls()

func _trigger_arcade_stop() -> void:
	_arcade_spinning = false
	var in_bullseye: bool = (_arcade_cursor >= 0.40 and _arcade_cursor <= 0.60)
	if in_bullseye:
		GameState.add_cash(5, "GALAXY FINGER JACKPOT!", true)
		GameState.add_scrap(5, "JACKPOT TICKETS!", true)
		_arcade_last_msg = "★ BULLSEYE JACKPOT!! WON +$5 CASH & +5 🔧 SCRAP! ★"
		_arcade_last_col = Color("#52e068")
		AudioSynth.play_charge_ready()
		show_toast("🕹️ JACKPOT! +$5 CASH & +5 🔧 SCRAP!", Color("#52e068"))
	else:
		GameState.add_scrap(2, "ARCADE TICKETS", true)
		_arcade_last_msg = "SO CLOSE! CONSOLATION TICKETS: +2 🔧 SCRAP!"
		_arcade_last_col = Color("#ff9f1c")
		AudioSynth.play_pickup()
		show_toast("🕹️ CONSOLATION PRIZE: +2 🔧 SCRAP!", Color("#ff9f1c"))
	_refresh_arcade_controls()
