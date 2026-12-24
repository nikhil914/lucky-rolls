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
	var b: ShapeBatch = ShapeBatch.new()
	b.line(Vector2(r, y), Vector2(size.x - r, y), 6.0, Ui.PANEL_HI)
	if cleared > 0:
		b.line(Vector2(r, y), Vector2(r + step * mini(cleared, total - 1), y), 6.0, Look.CHIPS)
	for i: int in total:
		var c: Vector2 = Vector2(r + step * i, y)
		if i < cleared:
			b.disc(c, r, Look.CHIPS)
			b.tick(c, r * 0.8, Ui.BG)
		elif i == cleared and playing:
			b.disc(c, r, accent)
			b.ring(c, r + 6.0, 4.0, Ui.TEXT)
		else:
			b.disc(c, r, Ui.BG)
			b.ring(c, r, 4.0, Ui.PANEL_HI.lightened(0.2))
	b.draw(self)
	if playing and cleared < total:
		var font_size: int = int(r * 1.3)
		draw_string(get_theme_default_font(), Vector2(step * cleared, y + font_size * 0.35), str(cleared + 1), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, font_size, Ui.BG)
