class_name UITheme
extends RefCounted

# OPERATION: WAY-BACK! — Unified Dark-Walnut & Antique-Gold UI Design System (Godot 4.8)
# Replaces glaring white sheets, rainbow candy buttons, tiny 10px text, and broken Unicode emojis
# with a calm, high-contrast 3-surface dark palette, emboldened FontVariation hierarchy, and keyboard focus.

const BACKDROP := Color(0.04, 0.035, 0.03, 0.82)

# 3-Tier Surface Hierarchy
const BG_SHELL       := Color("#1c1714")
const BG_HEADER      := Color("#130f0d")
const BG_WELL        := Color("#120e0c")
const BG_CARD        := Color("#27201b")
const BG_CARD_HOVER  := Color("#312821")
const BG_CARD_SEL    := Color("#362b1e")
const BG_CARD_LOCKED := Color("#191512")

# Borders
const BORDER_DARK    := Color("#0e0b09")
const BORDER_SUBTLE  := Color("#43372d")
const BORDER_HOVER   := Color("#6e5a47")
const BORDER_GOLD    := Color("#e0aa3e")

# Text Hierarchy (>11:1 primary contrast, zero pure-white glare)
const TXT_PRIMARY    := Color("#f2eadc")
const TXT_SECONDARY  := Color("#b9aa96")
const TXT_DIM        := Color("#7d6f60")
const TXT_DARK_INK   := Color("#17120e")

# Semantic Role Accents (used sparingly & consistently!)
const ACCENT_GOLD    := Color("#dfa83c") # Primary CTA, Selection, Scrap
const ACCENT_SAGE    := Color("#5cb874") # Cash, Positive Upgrades, Safe Patience
const ACCENT_RUST    := Color("#cf534a") # Hearts, Warnings, Danger
const ACCENT_STEEL   := Color("#65a2c7") # Blueprint / Route Shield Info

static var _font_title: FontVariation = null
static var _font_bold: FontVariation = null
static var _font_body: FontVariation = null

static func font_title() -> Font:
	if _font_title == null:
		_font_title = FontVariation.new()
		_font_title.base_font = ThemeDB.fallback_font
		_font_title.variation_embolden = 0.48
		_font_title.spacing_glyph = 1
	return _font_title

static func font_bold() -> Font:
	if _font_bold == null:
		_font_bold = FontVariation.new()
		_font_bold.base_font = ThemeDB.fallback_font
		_font_bold.variation_embolden = 0.32
	return _font_bold

static func font_body() -> Font:
	if _font_body == null:
		_font_body = FontVariation.new()
		_font_body.base_font = ThemeDB.fallback_font
		_font_body.variation_embolden = 0.08
	return _font_body

static func make_box(
	bg: Color,
	border: Color = BORDER_SUBTLE,
	bw: int = 2,
	radius: int = 8,
	pad_h: int = 12,
	pad_v: int = 8
) -> StyleBoxFlat:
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

static func style_label(
	lbl: Label,
	fsize: int = 14,
	col: Color = TXT_PRIMARY,
	weight: String = "body"
) -> Label:
	if weight == "title":
		lbl.add_theme_font_override("font", font_title())
	elif weight == "bold":
		lbl.add_theme_font_override("font", font_bold())
	else:
		lbl.add_theme_font_override("font", font_body())
	lbl.add_theme_font_size_override("font_size", fsize)
	lbl.add_theme_color_override("font_color", col)
	return lbl

static func make_primary_btn(txt: String, fsize: int = 15, pad_h: int = 16, pad_v: int = 9) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font_bold())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_color_override("font_color", TXT_DARK_INK)
	b.add_theme_color_override("font_hover_color", TXT_DARK_INK)
	b.add_theme_color_override("font_focus_color", TXT_DARK_INK)
	b.add_theme_color_override("font_pressed_color", TXT_DARK_INK)
	b.add_theme_color_override("font_disabled_color", TXT_DIM)
	b.add_theme_stylebox_override("normal", make_box(ACCENT_GOLD, BORDER_DARK, 2, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", make_box(ACCENT_GOLD.lightened(0.12), BORDER_DARK, 2, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("focus", make_box(ACCENT_GOLD.lightened(0.12), TXT_PRIMARY, 2, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", make_box(ACCENT_GOLD.darkened(0.10), BORDER_DARK, 2, 8, pad_h, pad_v))
	b.add_theme_stylebox_override("disabled", make_box(Color("#25201c"), Color("#362e28"), 2, 8, pad_h, pad_v))
	return b

static func make_neutral_btn(
	txt: String,
	active: bool = false,
	fsize: int = 13,
	pad_h: int = 12,
	pad_v: int = 7
) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font_bold() if active else font_body())
	b.add_theme_font_size_override("font_size", fsize)
	var fg: Color = ACCENT_GOLD if active else TXT_PRIMARY
	var bg: Color = BG_CARD_SEL if active else Color("#2e2620")
	var br: Color = BORDER_GOLD if active else BORDER_SUBTLE
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", TXT_PRIMARY)
	b.add_theme_color_override("font_focus_color", TXT_PRIMARY)
	b.add_theme_color_override("font_pressed_color", ACCENT_GOLD)
	b.add_theme_color_override("font_disabled_color", TXT_DIM)
	b.add_theme_stylebox_override("normal", make_box(bg, br, 2, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("hover", make_box(BG_CARD_HOVER, BORDER_GOLD if active else BORDER_HOVER, 2, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("focus", make_box(BG_CARD_HOVER, BORDER_GOLD, 2, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("pressed", make_box(bg.darkened(0.10), BORDER_GOLD, 2, 7, pad_h, pad_v))
	b.add_theme_stylebox_override("disabled", make_box(Color("#201b17"), Color("#302822"), 1, 7, pad_h, pad_v))
	return b

static func make_close_btn(txt: String = "CLOSE [ESC]") -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font_bold())
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", TXT_SECONDARY)
	b.add_theme_color_override("font_hover_color", TXT_PRIMARY)
	b.add_theme_color_override("font_focus_color", TXT_PRIMARY)
	b.add_theme_color_override("font_pressed_color", TXT_PRIMARY)
	b.add_theme_stylebox_override("normal", make_box(Color("#29211c"), BORDER_SUBTLE, 2, 7, 11, 5))
	b.add_theme_stylebox_override("hover", make_box(ACCENT_RUST.darkened(0.15), ACCENT_RUST.lightened(0.15), 2, 7, 11, 5))
	b.add_theme_stylebox_override("focus", make_box(ACCENT_RUST.darkened(0.15), TXT_PRIMARY, 2, 7, 11, 5))
	b.add_theme_stylebox_override("pressed", make_box(ACCENT_RUST.darkened(0.28), BORDER_DARK, 2, 7, 11, 5))
	return b
