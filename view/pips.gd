class_name Pips
extends Control
## n of total discs, filled ones first. Used for hands left.

var filled: int = 0:
	set(v):
		filled = v
		queue_redraw()
var total: int = 4:
	set(v):
		total = v
		custom_minimum_size = Vector2(total * 44, 44)
		queue_redraw()
var color: Color = Ui.TEXT


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(total * 44, 44)


func _draw() -> void:
	for i: int in total:
		var c: Vector2 = Vector2(22 + i * 44, size.y * 0.5)
		if i < filled:
			draw_circle(c, 15.0, color)
		else:
			draw_arc(c, 13.0, 0, TAU, 24, Ui.MUTED, 4.0, true)
