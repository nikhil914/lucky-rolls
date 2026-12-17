class_name ScoreMeter
extends Control
## Pill bar from 0 to the target, with a notch at the target.

var target: int = 1:
	set(v):
		target = maxi(1, v)
		queue_redraw()
var shown: float = 0.0:
	set(v):
		shown = v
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
		return
	_tween = create_tween()
	_tween.tween_property(self, "shown", float(v), Look.SLOW).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var h: float = size.y
	draw_style_box(Ui.box(Ui.PANEL, int(h * 0.5)), Rect2(Vector2.ZERO, size))
	var k: float = clampf(shown / float(target), 0.0, 1.0)
	if k > 0.0:
		var w: float = maxf(h, size.x * k)
		draw_style_box(Ui.box(Look.CHIPS, int(h * 0.5)), Rect2(Vector2.ZERO, Vector2(w, h)))
	draw_line(Vector2(size.x - h * 0.5, -6), Vector2(size.x - h * 0.5, h + 6), Ui.TEXT, 4.0)
