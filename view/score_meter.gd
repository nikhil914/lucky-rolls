class_name ScoreMeter
extends Control
## Pill bar from 0 to the target, with a notch at the target that turns into a tick once the
## target is met. A bright edge leads the fill while it moves.

var target: int = 1:
	set(v):
		target = maxi(1, v)
		queue_redraw()
var shown: float = 0.0:
	set(v):
		shown = v
		queue_redraw()

## 1 while the fill surges, 0 at rest.
var surge: float = 0.0:
	set(v):
		surge = v
		queue_redraw()

var _tween: Tween


func _ready() -> void:
	custom_minimum_size = Vector2(0, 40)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_value(v: int, animate: bool) -> void:
	if _tween != null:
		_tween.kill()
	if not animate or Look.reduce_motion():
		shown = v
		surge = 0.0
		return
	surge = 1.0
	_tween = create_tween()
	_tween.tween_property(self, "shown", float(v), Look.SLOW).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "surge", 0.0, Look.BASE)


func is_met() -> bool:
	return shown >= float(target)


func _draw() -> void:
	var h: float = size.y
	draw_style_box(Ui.box(Ui.PANEL, int(h * 0.5)), Rect2(Vector2.ZERO, size))
	var k: float = clampf(shown / float(target), 0.0, 1.0)
	if k > 0.0:
		var w: float = maxf(h, size.x * k)
		draw_style_box(Ui.box(Look.CHIPS.lightened(surge * 0.25), int(h * 0.5)), Rect2(Vector2.ZERO, Vector2(w, h)))
		draw_style_box(Ui.box(Color(1.0, 1.0, 1.0, 0.28), int(h * 0.12)), Rect2(h * 0.4, h * 0.16, maxf(0.0, w - h * 0.8), h * 0.22))
		if surge > 0.0:
			draw_style_box(Ui.box(Color(1.0, 1.0, 1.0, surge * 0.8), int(h * 0.5)), Rect2(w - h, 0.0, h, h))
	var notch: Vector2 = Vector2(size.x - h * 0.5, h * 0.5)
	if is_met():
		draw_circle(notch, h * 0.72, Ui.GOOD, true, -1.0, true)
		Glyph.draw(self, "tick", notch, h * 0.5, Ui.BG)
	else:
		draw_line(notch + Vector2(0.0, -h * 0.65), notch + Vector2(0.0, h * 0.65), Ui.TEXT, 4.0)
