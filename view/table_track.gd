class_name TableTrack
extends Control
## The tables of a run as joined nodes: cleared, current, ahead.

var total: int = 8:
	set(v):
		total = v
		queue_redraw()
var cleared: int = 0:
	set(v):
		cleared = v
		_update_name()
		queue_redraw()
## True when the run is still on the current table.
var playing: bool = true
var accent: Color = Look.MULT


func _ready() -> void:
	custom_minimum_size = Vector2(0, 72)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_name()


func _update_name() -> void:
	accessibility_name = Str.CLEARED_OF % [cleared, total]


func _draw() -> void:
	if total <= 0:
		return
	var r: float = minf(size.y * 0.32, size.x / (total * 3.0))
	var step: float = (size.x - r * 2.0) / maxf(1.0, total - 1.0)
	var y: float = size.y * 0.5
	draw_line(Vector2(r, y), Vector2(size.x - r, y), Ui.PANEL_HI, 6.0)
	if cleared > 0:
		draw_line(Vector2(r, y), Vector2(r + step * mini(cleared, total - 1), y), Look.CHIPS, 6.0)
	for i: int in total:
		var c: Vector2 = Vector2(r + step * i, y)
		if i < cleared:
			draw_circle(c, r, Look.CHIPS)
			Glyph.draw(self, "tick", c, r * 0.8, Ui.BG)
		elif i == cleared and playing:
			draw_circle(c, r, accent)
			draw_arc(c, r + 6.0, 0, TAU, 32, Ui.TEXT, 3.0, true)
			draw_string(get_theme_default_font(), c + Vector2(-r, r * 0.4), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, int(r * 1.1), Ui.BG)
		else:
			draw_circle(c, r, Ui.BG)
			draw_arc(c, r, 0, TAU, 32, Ui.PANEL_HI, 4.0, true)
