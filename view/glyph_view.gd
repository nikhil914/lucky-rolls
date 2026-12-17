class_name GlyphView
extends Control
## A single drawn icon as a Control.

var kind: String = "coin"
var color: Color = Look.CHIPS


static func make(k: String, c: Color, s: float = 44.0) -> GlyphView:
	var g: GlyphView = GlyphView.new()
	g.kind = k
	g.color = c
	g.custom_minimum_size = Vector2(s, s)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g


func _draw() -> void:
	Glyph.draw(self, kind, size * 0.5, minf(size.x, size.y) * 0.45, color)
