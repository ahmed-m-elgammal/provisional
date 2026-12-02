class_name UI
extends RefCounted
## Palette, fonts and small widget builders. Four inks only: navy, cream, olive, alarm red.
const NAVY := Color("13203a")
const NAVY2 := Color("1f3157")
const NAVY3 := Color("2c4170")
const CREAM := Color("efe6cf")
const PAPER := Color("e6dcc0")
const OLIVE := Color("6f7d47")
const OLIVE_D := Color("3a4527")
const RED := Color("d9412f")
const INK := Color("0e1730")
static var _head: Font
static var _body: Font
static var _bold: Font
static var arabic := false
static var _head_ar: Font
static var _body_ar: Font
static var _bold_ar: Font

static func _cairo(w: float) -> Font:
	var fv := FontVariation.new()
	fv.base_font = load("res://assets/fonts/Cairo-Var.ttf")
	fv.variation_opentype = {"wght": int(w)}
	return fv

static func head() -> Font:
	if arabic:
		if _head_ar == null: _head_ar = _cairo(800.0)
		return _head_ar
	if _head == null: _head = load("res://assets/fonts/BebasNeue-Regular.ttf")
	return _head
static func body() -> Font:
	if arabic:
		if _body_ar == null: _body_ar = _cairo(400.0)
		return _body_ar
	if _body == null: _body = load("res://assets/fonts/CourierPrime-Regular.ttf")
	return _body
static func bold() -> Font:
	if arabic:
		if _bold_ar == null: _bold_ar = _cairo(700.0)
		return _bold_ar
	if _bold == null: _bold = load("res://assets/fonts/CourierPrime-Bold.ttf")
	return _bold

## Flip container-arranged text for Arabic. Absolutely positioned layout stays put,
## and documents opt back out with DocView's own LTR direction.
static func rtl(root: Control) -> void:
	root.layout_direction = Control.LAYOUT_DIRECTION_RTL if arabic else Control.LAYOUT_DIRECTION_LTR

static func box(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, pad: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_content_margin_all(pad)
	return s

static func lbl(text: String, size: int = 24, color: Color = CREAM, font: Font = null, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font != null else head())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func btn(text: String, size: int = 34, accent: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", head())
	b.add_theme_font_size_override("font_size", size)
	var base := RED if accent else NAVY2
	b.add_theme_stylebox_override("normal", box(base, CREAM, 3, 10))
	b.add_theme_stylebox_override("hover", box(CREAM, base, 3, 10))
	b.add_theme_stylebox_override("pressed", box(OLIVE, CREAM, 3, 10))
	b.add_theme_stylebox_override("disabled", box(NAVY, NAVY3, 3, 10))
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", CREAM)
	b.add_theme_color_override("font_disabled_color", NAVY3)
	b.custom_minimum_size = Vector2(0, size + 26)
	return b

static func full(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0; c.offset_top = 0; c.offset_right = 0; c.offset_bottom = 0

static func rect(parent: Node, color: Color, pos: Vector2, size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.position = pos
	r.size = size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

## Small stamp-like tag, rotated.
static func tag(text: String, size: int, color: Color, rot_deg: float = -6.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0, 0, 0, 0), color, 4, 6))
	p.add_child(lbl(text, size, color))
	p.rotation_degrees = rot_deg
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p
