class_name Glyph
extends RefCounted
## Small drawn icons, so no font needs symbol glyphs.


static func draw(ci: CanvasItem, kind: String, c: Vector2, r: float, color: Color) -> void:
	var w: float = maxf(3.0, r * 0.22)
	match kind:
		"back":
			ci.draw_polyline(PackedVector2Array([c + Vector2(r * 0.35, -r * 0.7), c + Vector2(-r * 0.35, 0), c + Vector2(r * 0.35, r * 0.7)]), color, w, true)
		"help":
			ci.draw_arc(c, r * 0.9, 0, TAU, 40, color, w * 0.6, true)
			ci.draw_arc(c + Vector2(0, -r * 0.2), r * 0.3, PI, TAU + PI * 0.5, 16, color, w * 0.8, true)
			ci.draw_line(c + Vector2(0, r * 0.1), c + Vector2(0, r * 0.3), color, w * 0.8)
			ci.draw_circle(c + Vector2(0, r * 0.55), w * 0.55, color)
		"gear":
			for k: int in 8:
				var a: float = k * TAU / 8.0
				ci.draw_line(c + Vector2.from_angle(a) * r * 0.55, c + Vector2.from_angle(a) * r * 0.95, color, w * 1.3)
			ci.draw_arc(c, r * 0.58, 0, TAU, 32, color, w, true)
			ci.draw_circle(c, r * 0.2, color)
		"coin":
			ci.draw_circle(c, r, color)
			ci.draw_arc(c, r * 0.68, 0, TAU, 24, color.darkened(0.35), maxf(2.0, r * 0.14), true)
		"loop":
			ci.draw_arc(c, r * 0.75, -PI * 0.35, PI * 1.45, 28, color, w, true)
			var tip: Vector2 = c + Vector2.from_angle(-PI * 0.35) * r * 0.75
			ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(r * 0.4, -r * 0.05), tip + Vector2(-r * 0.15, -r * 0.4), tip + Vector2(-r * 0.05, r * 0.3)]), color)
		"plus":
			ci.draw_line(c + Vector2(-r * 0.7, 0), c + Vector2(r * 0.7, 0), color, w * 1.2)
			ci.draw_line(c + Vector2(0, -r * 0.7), c + Vector2(0, r * 0.7), color, w * 1.2)
		"times":
			ci.draw_line(c + Vector2(-r * 0.55, -r * 0.55), c + Vector2(r * 0.55, r * 0.55), color, w * 1.2)
			ci.draw_line(c + Vector2(-r * 0.55, r * 0.55), c + Vector2(r * 0.55, -r * 0.55), color, w * 1.2)
		"tick":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-r * 0.5, 0), c + Vector2(-r * 0.12, r * 0.4), c + Vector2(r * 0.55, -r * 0.45)]), color, w, true)
		"star":
			ci.draw_colored_polygon(StarRow.star_points(c, r), color)
