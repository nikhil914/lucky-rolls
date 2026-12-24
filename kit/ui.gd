class_name Ui
extends RefCounted
## Theme and widget helpers shared by every screen.

const BG: Color = Color(0.09, 0.1, 0.14)
const PANEL: Color = Color(0.15, 0.17, 0.23)
const PANEL_HI: Color = Color(0.21, 0.24, 0.32)
const TEXT: Color = Color(0.95, 0.95, 0.97)
const MUTED: Color = Color(0.65, 0.68, 0.76)
const GOOD: Color = Color(0.4, 0.85, 0.5)
const BAD: Color = Color(0.95, 0.4, 0.4)
const GOLD: Color = Color(1.0, 0.8, 0.3)
const FONT: int = 44
const FONT_BIG: int = 72
const FONT_HUGE: int = 110
const FONT_SMALL: int = 36
const BUTTON_H: int = 132
## 48 dp at 360 dp across: the Android minimum for a touch target.
const TOUCH_H: int = 144
## Depth of the lower edge of a raised button.
const LIP: int = 10
## Kept clear at the bottom of a phone, where the system reads swipes even when its bar is
## hidden and reports no inset. 24 dp.
const GESTURE_PAD: int = 72
const RADIUS: int = 28
const GAP: int = 24
const PAD: int = 40


static func theme(accent: Color) -> Theme:
	var t: Theme = Theme.new()
	t.default_font = load("res://kit/Fredoka.ttf")
	t.default_font_size = FONT
	t.set_color("font_color", "Label", TEXT)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb: StyleBoxFlat = box(accent if state != "disabled" else PANEL_HI)
		if state == "pressed":
			sb.bg_color = accent.darkened(0.25)
		elif state == "hover":
			sb.bg_color = accent.lightened(0.08)
		elif state == "focus":
			sb.bg_color = Color(0, 0, 0, 0)
			sb.border_color = TEXT
			sb.set_border_width_all(4)
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", BG)
	t.set_color("font_pressed_color", "Button", BG)
	t.set_color("font_hover_color", "Button", BG)
	t.set_color("font_focus_color", "Button", BG)
	t.set_color("font_disabled_color", "Button", MUTED)
	t.set_stylebox("panel", "PanelContainer", box(PANEL))
	return t


static func box(color: Color, radius: int = RADIUS) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = PAD * 0.75
	sb.content_margin_right = PAD * 0.75
	sb.content_margin_top = PAD * 0.4
	sb.content_margin_bottom = PAD * 0.4
	return sb


## A face on a darker lower lip. Pressed, the face sinks onto the lip.
static func lip_box(color: Color, pressed: bool = false) -> StyleBoxFlat:
	var sb: StyleBoxFlat = box(color.darkened(0.1) if pressed else color)
	var sink: int = LIP - 3 if pressed else 0
	sb.border_color = color.darkened(0.38)
	sb.border_width_bottom = LIP - sink
	sb.expand_margin_top = -sink
	sb.content_margin_top += sink
	sb.content_margin_bottom += LIP - sink
	return sb


## Gives a button the raised look, a clear disabled state and a full touch height. The
## focus border from the theme stays.
static func raise_button(b: Button, color: Color, text_color: Color) -> Button:
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, TOUCH_H)
	b.add_theme_stylebox_override("normal", lip_box(color))
	b.add_theme_stylebox_override("hover", lip_box(color.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", lip_box(color, true))
	b.add_theme_stylebox_override("hover_pressed", lip_box(color, true))
	var off: StyleBoxFlat = box(PANEL)
	off.border_color = PANEL_HI
	off.set_border_width_all(4)
	b.add_theme_stylebox_override("disabled", off)
	for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(key, text_color)
	return b


## Width that `text` needs at most, whatever its digits are, so a counting number never
## pushes its neighbours about. The font has no fixed-width digits.
static func steady_width(font: Font, text: String, size: int) -> float:
	var widest: String = "0"
	for d: String in "123456789":
		if font.get_string_size(d, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > font.get_string_size(widest, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x:
			widest = d
	var sample: String = ""
	for ch: String in text:
		sample += widest if ch.is_valid_int() else ch
	return ceilf(font.get_string_size(sample, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)


## Screen margins in viewport units as (left, top, right, bottom). window and safe are in
## pixels, from DisplayServer. Without a usable safe area (desktop, headless, a bad report)
## only the plain padding is kept.
static func safe_margins(view: Vector2, window: Vector2i, safe: Rect2i, phone: bool) -> Vector4:
	var top: float = PAD * 1.5
	var bottom: float = GESTURE_PAD if phone else PAD
	var plain: Vector4 = Vector4(PAD, top, PAD, bottom)
	if not phone or window.x <= 0 or window.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return plain
	if safe.size.x < window.x / 2 or safe.size.y < window.y / 2:
		return plain
	var scale: Vector2 = view / Vector2(window)
	return Vector4(
		maxf(PAD, safe.position.x * scale.x + PAD * 0.5),
		maxf(top, safe.position.y * scale.y + PAD * 0.5),
		maxf(PAD, (window.x - safe.end.x) * scale.x + PAD * 0.5),
		maxf(bottom, (window.y - safe.end.y) * scale.y + PAD * 0.5))


static func button(text: String, on_press: Callable, min_w: float = 0.0) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, BUTTON_H)
	b.pressed.connect(func() -> void:
		Sfx.play("tap")
		on_press.call())
	return b


static func label(text: String, size: int = FONT, color: Color = TEXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func panel(color: Color = PANEL) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(color))
	return p


static func vbox(gap: int = GAP) -> VBoxContainer:
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func hbox(gap: int = GAP) -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h


static func margin(child: Control, pad: int = PAD) -> MarginContainer:
	var m: MarginContainer = MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, pad)
	m.add_child(child)
	return m


static func spacer() -> Control:
	var c: Control = Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func stars(n: int, size: float = 56.0, of: int = 3) -> StarRow:
	var row: StarRow = StarRow.new()
	row.filled = n
	row.total = of
	row.star_size = size
	row.custom_minimum_size = Vector2(size * of * 1.15, size)
	return row


static func clear(node: Node) -> void:
	for c: Node in node.get_children():
		node.remove_child(c)
		c.queue_free()
