class_name ShapeBatch
extends RefCounted
## Discs, rings and lines gathered into one triangle list, so a row of small shapes costs
## one draw call instead of one each. Edges fade over a pixel or so to stay smooth.

const FEATHER: float = 1.5
const SIDES: int = 28

var _points: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()
var _indices: PackedInt32Array = PackedInt32Array()


func disc(c: Vector2, r: float, color: Color) -> void:
	_bands(c, [0.0, r - FEATHER * 0.5, r + FEATHER * 0.5], [color, color, Color(color, 0.0)])


## A circle outline of width w, centred on radius r.
func ring(c: Vector2, r: float, w: float, color: Color) -> void:
	var clear: Color = Color(color, 0.0)
	var h: float = w * 0.5
	_bands(c, [r - h - FEATHER * 0.5, r - h + FEATHER * 0.5, r + h - FEATHER * 0.5, r + h + FEATHER * 0.5], [clear, color, color, clear])


func line(a: Vector2, b: Vector2, w: float, color: Color) -> void:
	var side: Vector2 = (b - a).orthogonal().normalized()
	var clear: Color = Color(color, 0.0)
	var h: float = w * 0.5
	var first: int = _points.size()
	for at: Vector2 in [a, b]:
		for off: Array in [[-h - FEATHER * 0.5, clear], [-h + FEATHER * 0.5, color], [h - FEATHER * 0.5, color], [h + FEATHER * 0.5, clear]]:
			_points.append(at + side * float(off[0]))
			_colors.append(off[1])
	for k: int in 3:
		_quad(first + k, first + k + 1, first + k + 5, first + k + 4)


func tick(c: Vector2, r: float, color: Color) -> void:
	var w: float = maxf(3.0, r * 0.26)
	var low: Vector2 = c + Vector2(-r * 0.12, r * 0.4)
	line(c + Vector2(-r * 0.5, 0.0), low, w, color)
	line(low, c + Vector2(r * 0.55, -r * 0.45), w, color)
	disc(low, w * 0.5, color)


func draw(ci: CanvasItem) -> void:
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _indices, _points, _colors)


## Joined circles from the inside out, each with its own colour.
func _bands(c: Vector2, radii: Array[float], colors: Array[Color]) -> void:
	var first: int = _points.size()
	for b: int in radii.size():
		for k: int in SIDES:
			_points.append(c + Vector2.from_angle(TAU * k / SIDES) * radii[b])
			_colors.append(colors[b])
	for b: int in radii.size() - 1:
		for k: int in SIDES:
			var n: int = (k + 1) % SIDES
			_quad(first + b * SIDES + k, first + b * SIDES + n, first + (b + 1) * SIDES + n, first + (b + 1) * SIDES + k)


func _quad(a: int, b: int, c: int, d: int) -> void:
	_indices.append_array(PackedInt32Array([a, b, c, a, c, d]))
