class_name MiniDice
extends Control
## A row of small drawn dice, for the hand guide and the title.

var faces: Array[int] = []
var die_size: float = 64.0
var gap: float = 10.0
var tilt: bool = false


static func make(f: Array, s: float = 64.0) -> MiniDice:
	var m: MiniDice = MiniDice.new()
	m.faces.assign(f)
	m.die_size = s
	m.custom_minimum_size = Vector2(f.size() * (s + m.gap), s * 1.15)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return m


func _draw() -> void:
	var total: float = faces.size() * die_size + (faces.size() - 1) * gap
	var x: float = (size.x - total) * 0.5 + die_size * 0.5
	for i: int in faces.size():
		var c: Vector2 = Vector2(x + i * (die_size + gap), size.y * 0.46)
		if tilt:
			var a: float = (-0.18 if i % 2 == 0 else 0.14)
			draw_set_transform(c, a, Vector2.ONE)
			DieView.paint_die(self, Vector2.ZERO, die_size, faces[i])
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			DieView.paint_die(self, c, die_size, faces[i])
