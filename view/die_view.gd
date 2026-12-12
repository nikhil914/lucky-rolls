class_name DieView
extends Control
## One die. Tap to hold. Face 7 draws as a star.

signal tapped(index: int)

const PIPS: Dictionary = {
	1: [Vector2(0, 0)],
	2: [Vector2(-1, -1), Vector2(1, 1)],
	3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
	4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)],
	5: [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 0), Vector2(-1, 1), Vector2(1, 1)],
	6: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)],
}
const SHAKE_TIME: float = 0.3

var index: int = 0
var face: int = 1
var held: bool = false
var scoring: bool = false
var accent: Color = Color.WHITE
var _shake: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func show_face(f: int, is_held: bool, is_scoring: bool, rolled: bool) -> void:
	face = f
	held = is_held
	scoring = is_scoring
	if rolled:
		_shake = SHAKE_TIME
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		tapped.emit(index)


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake -= delta
		queue_redraw()


func _draw() -> void:
	var s: float = minf(size.x, size.y) * 0.86
	var lift: float = -s * 0.12 if held else 0.0
	var jitter: Vector2 = Vector2(sin(_shake * 70.0), cos(_shake * 55.0)) * s * 0.06 * (_shake / SHAKE_TIME)
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.45 + lift) + jitter
	var r: Rect2 = Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s))
	draw_style_box(Ui.box(Color(0, 0, 0, 0.35), int(s * 0.18)), Rect2(r.position + Vector2(0, s * 0.08 - lift), r.size))
	var body: StyleBoxFlat = Ui.box(Color("#f4f1ea"), int(s * 0.18))
	if held:
		body.border_color = accent
		body.set_border_width_all(int(s * 0.06))
	draw_style_box(body, r)
	var ink: Color = Color("#d9435a") if scoring else Color("#2b2d3a")
	if face == Scorer.STAR:
		draw_colored_polygon(StarRow.star_points(c, s * 0.36), Ui.GOLD.darkened(0.1))
	else:
		for p: Vector2 in PIPS.get(face, []):
			draw_circle(c + p * s * 0.27, s * 0.085, ink)
	if held:
		draw_string(get_theme_default_font(), Vector2(0, size.y - 6), "HELD", HORIZONTAL_ALIGNMENT_CENTER, size.x, Ui.FONT_SMALL - 6, accent)
