class_name DieView
extends Button
## One die on the table. Tap or press to hold. Face 7 draws as a star.

signal tapped(index: int)
signal landed(index: int)

const PIPS: Dictionary = {
	1: [Vector2(0, 0)],
	2: [Vector2(-1, -1), Vector2(1, 1)],
	3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
	4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)],
	5: [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 0), Vector2(-1, 1), Vector2(1, 1)],
	6: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)],
}
const TUMBLE_TIME: float = 0.3
const TUMBLE_STEP: float = 0.05
const FLOAT_TIME: float = 0.6

var index: int = 0
var face: int = 1
var held: bool = false
var scoring: bool = false
## Part of the hand being counted: a gold ring until the next hand.
var counting: bool = false
var accent: Color = Look.HOLD
## 0 on the table, 1 fully lifted.
var lift: float = 0.0:
	set(v):
		lift = v
		queue_redraw()
## Squash after landing or a score bump, 0 at rest.
var squash: float = 0.0:
	set(v):
		squash = v
		queue_redraw()

var _shown: int = 1
var _tumble: float = 0.0
var _tumble_next: float = 0.0
var _float_text: String = ""
var _float_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _lift_tween: Tween
var _squash_tween: Tween


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_rng.randomize()
	pressed.connect(func() -> void: tapped.emit(index))
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


## tumble: show a short roll before landing on f. delay staggers dice.
func show_face(f: int, is_held: bool, is_scoring: bool, tumble: bool = false, delay: float = 0.0) -> void:
	face = f
	scoring = is_scoring
	counting = false
	if Look.reduce_motion():
		_float_t = 0.0
	if is_held != held or _lift_tween == null:
		held = is_held
		_animate_lift()
	if tumble and not Look.reduce_motion():
		_tumble = TUMBLE_TIME + delay
		_tumble_next = 0.0
		_shown = _rng.randi_range(1, 6)
	else:
		_tumble = 0.0
		_shown = face
	accessibility_name = Str.die_a11y(index, face, held, scoring)
	queue_redraw()


## Lands a running roll at once.
func finish_tumble() -> void:
	if _tumble <= 0.0:
		return
	_tumble = 0.0
	_shown = face
	queue_redraw()
	landed.emit(index)


func is_tumbling() -> bool:
	return _tumble > 0.0


func count_in() -> void:
	counting = true
	if not Look.reduce_motion():
		_bounce(0.6, Look.FAST)
	queue_redraw()


## Bounce with a floating label, used while a score counts up.
func bump(text: String) -> void:
	_float_text = text
	_float_t = FLOAT_TIME
	if Look.reduce_motion():
		queue_redraw()
		return
	_bounce(1.0, Look.BASE)


func _bounce(amount: float, seconds: float) -> void:
	if _squash_tween != null:
		_squash_tween.kill()
	squash = amount
	_squash_tween = create_tween()
	_squash_tween.tween_property(self, "squash", 0.0, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _animate_lift() -> void:
	if _lift_tween != null:
		_lift_tween.kill()
	var to: float = 1.0 if held else 0.0
	if Look.reduce_motion():
		lift = to
		_lift_tween = create_tween()
		return
	_lift_tween = create_tween()
	_lift_tween.tween_property(self, "lift", to, Look.FAST).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if _tumble > 0.0:
		_tumble -= delta
		_tumble_next -= delta
		if _tumble <= 0.0:
			_shown = face
			_bounce(0.8, Look.BASE)
			landed.emit(index)
		elif _tumble_next <= 0.0 and _tumble < TUMBLE_TIME:
			_tumble_next = TUMBLE_STEP
			var f: int = _rng.randi_range(1, 6)
			_shown = f if f != _shown else f % 6 + 1
		queue_redraw()
	# With reduce motion the label stays put until the next hand is dealt.
	if _float_t > 0.0 and not Look.reduce_motion():
		_float_t -= delta
		queue_redraw()


func _draw() -> void:
	var s: float = minf(size.x, size.y * 0.8) * 0.86
	var up: float = -s * 0.12 * lift
	var tumbling: bool = _tumble > 0.0 and _tumble < TUMBLE_TIME
	var wobble: float = sin(_tumble * 40.0) * 0.12 if tumbling else 0.0
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.42 + up)
	var sq: Vector2 = Vector2(1.0 + squash * 0.08, 1.0 - squash * 0.08)
	draw_set_transform(c, wobble, sq)
	var r: Rect2 = Rect2(-Vector2(s, s) * 0.5, Vector2(s, s))
	var radius: int = int(s * 0.2)
	draw_style_box(Ui.box(Color(0, 0, 0, 0.35), radius), Rect2(r.position + Vector2(0, s * 0.07 - up), r.size))
	paint_body(self, r, radius)
	if held or counting:
		var ring: StyleBoxFlat = Ui.box(Color(0, 0, 0, 0), radius + int(s * 0.05))
		ring.border_color = Look.CHIPS if counting else accent
		ring.set_border_width_all(int(s * 0.055))
		draw_style_box(ring, r.grow(s * 0.05))
	paint_face(self, Vector2.ZERO, s, _shown, Look.PIP)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font: Font = get_theme_default_font()
	var base_y: float = size.y * 0.42 + s * 0.5
	if scoring and not tumbling:
		var bar: Rect2 = Rect2(Vector2(size.x * 0.5 - s * 0.3, base_y + s * 0.14), Vector2(s * 0.6, s * 0.06))
		draw_style_box(Ui.box(Look.CHIPS, int(s * 0.03)), bar)
	if held:
		var tab_w: float = s * 0.82
		var tab: Rect2 = Rect2(Vector2(size.x * 0.5 - tab_w * 0.5, base_y + s * 0.24), Vector2(tab_w, s * 0.26))
		draw_style_box(Ui.box(accent, int(s * 0.13)), tab)
		draw_string(font, Vector2(tab.position.x, tab.position.y + tab.size.y * 0.78), Str.HELD_TAG, HORIZONTAL_ALIGNMENT_CENTER, tab.size.x, Look.CAPTION - 6, Ui.BG)
	if has_focus():
		draw_arc(Vector2(size.x * 0.5, size.y * 0.42 + up), s * 0.74, 0, TAU, 48, Ui.TEXT, 4.0, true)
	if _float_t > 0.0 and _float_text != "":
		var k: float = 1.0 - _float_t / FLOAT_TIME
		var y: float = size.y * 0.42 + up - s * 0.55 - k * s * 0.35
		var col: Color = Look.CHIPS
		col.a = 1.0 - k * k
		draw_string(font, Vector2(0, y), _float_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, Look.HEADING, col)


## The body of a die: an ivory top over a darker lower lip, like the chamfer of the 3D die.
static func paint_body(ci: CanvasItem, r: Rect2, radius: int) -> void:
	ci.draw_style_box(Ui.box(Look.IVORY_SHADE, radius), r)
	var top: Rect2 = r
	top.size.y -= r.size.y * 0.07
	ci.draw_style_box(Ui.box(Look.IVORY, radius), top)


## Draws the face of a die of side s centred at c, pips or star.
static func paint_face(ci: CanvasItem, c: Vector2, s: float, f: int, ink: Color) -> void:
	if f == Scorer.STAR:
		ci.draw_colored_polygon(StarRow.star_points(c, s * 0.4), ink)
		ci.draw_colored_polygon(StarRow.star_points(c, s * 0.31), Look.CHIPS)
		return
	var b: ShapeBatch = ShapeBatch.new()
	for p: Vector2 in PIPS.get(f, []):
		var at: Vector2 = c + p * s * 0.265 - Vector2(0.0, s * 0.02)
		b.disc(at + Vector2(0.0, s * 0.012), s * 0.1, Look.IVORY_SHADE)
		b.disc(at, s * 0.09, ink)
	b.draw(ci)


## Draws a whole small die, for guides and the title.
static func paint_die(ci: CanvasItem, c: Vector2, s: float, f: int, outline: Color = Color(0, 0, 0, 0)) -> void:
	var r: Rect2 = Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s))
	ci.draw_style_box(Ui.box(Color(0, 0, 0, 0.3), int(s * 0.2)), Rect2(r.position + Vector2(0, s * 0.06), r.size))
	paint_body(ci, r, int(s * 0.2))
	if outline.a > 0.0:
		var ring: StyleBoxFlat = Ui.box(Color(0, 0, 0, 0), int(s * 0.2))
		ring.border_color = outline
		ring.set_border_width_all(maxi(2, int(s * 0.05)))
		ci.draw_style_box(ring, r)
	paint_face(ci, c, s, f, Look.PIP)
