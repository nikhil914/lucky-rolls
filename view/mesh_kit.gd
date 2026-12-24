class_name MeshKit
extends RefCounted
## Chunky toy shapes built in code: rounded boxes, chamfered discs, dice with pips and
## charm tokens. Colours live in the vertex colour so one material serves many pieces.
## Every mesh is cached by its arguments and shared.

## Die faces by slot, so opposite slots add up to seven on a plain die:
## 1 up, 2 front, 3 right, 4 left, 5 back, 6 down.
const SLOT_NORMALS: Array[Vector3] = [
	Vector3.UP, Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN,
]
const PIP_SPREAD: float = 0.265
const PIP_RADIUS: float = 0.094
const DIE_BEVEL: float = 0.2
const BEVEL_STEPS: int = 3
## Per detail level (0 saver, 1 balanced, 2 high): bevel steps and pip segments of a die.
const DIE_STEPS: Array[int] = [1, 2, 3]
const PIP_SEGMENTS: Array[int] = [8, 9, 12]

static var _cache: Dictionary = {}
## Written into UV.x of every vertex: 1 on pips and stars, so the dice shader can soften
## the marks on faces that do not point up, and the top face reads first.
static var _mark: float = 0.0
## Written into UV.y: the table uses it to turn the wood grain along each plank.
static var _turn: float = 0.0


## A box of the given size with rounded edges of radius `bevel`. Lower faces are darkened
## a little in the vertex colour, which reads as soft contact shade.
static func rounded_box(size: Vector3, bevel: float, color: Color = Color.WHITE, steps: int = BEVEL_STEPS) -> ArrayMesh:
	var key: String = "box|%s|%s|%s|%d" % [size, bevel, color.to_html(), steps]
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	add_rounded_box(st, Transform3D.IDENTITY, size, bevel, color, steps)
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


static func add_rounded_box(st: SurfaceTool, xf: Transform3D, size: Vector3, bevel: float, color: Color, steps: int = BEVEL_STEPS, shade: bool = true) -> void:
	var h: Vector3 = size * 0.5
	var r: float = clampf(bevel, 0.001, minf(h.x, minf(h.y, h.z)) - 0.001)
	var inner: Vector3 = h - Vector3(r, r, r)
	var ax: PackedFloat32Array = _samples(h.x, r, steps)
	var ay: PackedFloat32Array = _samples(h.y, r, steps)
	var az: PackedFloat32Array = _samples(h.z, r, steps)
	for n: Vector3 in SLOT_NORMALS:
		var u_list: PackedFloat32Array
		var v_list: PackedFloat32Array
		var grid: Array[Vector3] = []
		var a: int = 0 if absf(n.x) < 0.5 else 1
		var b: int = 2 if absf(n.z) < 0.5 else 1
		var lists: Array[PackedFloat32Array] = [ax, ay, az]
		u_list = lists[a]
		v_list = lists[b]
		var fixed: int = 3 - a - b
		for vi: int in v_list.size():
			for ui: int in u_list.size():
				var p: Vector3 = Vector3.ZERO
				p[a] = u_list[ui]
				p[b] = v_list[vi]
				p[fixed] = h[fixed] * signf(n[fixed])
				grid.append(p)
		var w: int = u_list.size()
		for vi: int in v_list.size() - 1:
			for ui: int in w - 1:
				var q: Array[Vector3] = [grid[vi * w + ui], grid[vi * w + ui + 1], grid[(vi + 1) * w + ui + 1], grid[(vi + 1) * w + ui]]
				var pts: Array[Vector3] = []
				var nrm: Array[Vector3] = []
				for p: Vector3 in q:
					var c: Vector3 = p.clamp(-inner, inner)
					var d: Vector3 = p - c
					var nn: Vector3 = d.normalized() if d.length() > 0.00001 else n
					pts.append(c + nn * r)
					nrm.append(nn)
				_quad(st, xf, pts, nrm, color, shade)


## Axis samples for a rounded box: dense across the bevel, sparse across the flat middle.
static func _samples(h: float, r: float, steps: int) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for k: int in range(steps, -1, -1):
		out.append(-(h - r) - r * sin(float(k) / steps * PI * 0.5))
	for k: int in range(0, steps + 1):
		out.append((h - r) + r * sin(float(k) / steps * PI * 0.5))
	return out


## A flat disc standing on its face, with chamfered rims, centred on the origin, axis Y.
static func chamfer_cylinder(radius: float, height: float, chamfer: float, color: Color, sides: int = 24) -> ArrayMesh:
	var key: String = "cyl|%s|%s|%s|%s|%d" % [radius, height, chamfer, color.to_html(), sides]
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	add_chamfer_cylinder(st, Transform3D.IDENTITY, radius, height, chamfer, color, sides)
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


static func add_chamfer_cylinder(st: SurfaceTool, xf: Transform3D, radius: float, height: float, chamfer: float, color: Color, sides: int = 24) -> void:
	var hh: float = height * 0.5
	var c: float = minf(chamfer, minf(radius * 0.5, hh))
	# Profile from the top centre round to the bottom centre: (radius, y, normal in r-y).
	var prof: Array[Vector3] = [
		Vector3(0.0, hh, 0.0), Vector3(radius - c, hh, 0.0),
		Vector3(radius - c * 0.3, hh - c * 0.3, 0.0), Vector3(radius, hh - c, 0.0),
		Vector3(radius, -hh + c, 0.0), Vector3(radius - c * 0.3, -hh + c * 0.3, 0.0),
		Vector3(radius - c, -hh, 0.0), Vector3(0.0, -hh, 0.0),
	]
	var pn: Array[Vector2] = [
		Vector2(0, 1), Vector2(0, 1), Vector2(0.7, 0.7), Vector2(1, 0),
		Vector2(1, 0), Vector2(0.7, -0.7), Vector2(0, -1), Vector2(0, -1),
	]
	for s: int in sides:
		var a0: float = TAU * s / sides
		var a1: float = TAU * (s + 1) / sides
		for k: int in prof.size() - 1:
			var pts: Array[Vector3] = [
				_ring(prof[k], a0), _ring(prof[k], a1), _ring(prof[k + 1], a1), _ring(prof[k + 1], a0),
			]
			var nk0: Vector2 = pn[k]
			var nk1: Vector2 = pn[k + 1]
			if k == 0 or k == 6:
				nk1 = nk0
			var nrm: Array[Vector3] = [
				_ring_n(nk0, a0), _ring_n(nk0, a1), _ring_n(nk1, a1), _ring_n(nk1, a0),
			]
			_quad(st, xf, pts, nrm, color, true)


static func _ring(p: Vector3, a: float) -> Vector3:
	return Vector3(cos(a) * p.x, p.y, sin(a) * p.x)


static func _ring_n(n: Vector2, a: float) -> Vector3:
	return Vector3(cos(a) * n.x, n.y, sin(a) * n.x).normalized()


## A unit quad on the XZ plane facing up, for soft blob shadows and glows.
static func flat_quad(size: float = 1.0, color: Color = Color.WHITE) -> ArrayMesh:
	var key: String = "quad|%s|%s" % [size, color.to_html()]
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	var h: float = size * 0.5
	var pts: Array[Vector3] = [Vector3(-h, 0, -h), Vector3(h, 0, -h), Vector3(h, 0, h), Vector3(-h, 0, h)]
	var uvs: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for idx: Array in [[0, 1, 2], [0, 2, 3]]:
		var tri: Array[int] = [int(idx[0]), int(idx[1]), int(idx[2])]
		if (pts[tri[1]] - pts[tri[0]]).cross(pts[tri[2]] - pts[tri[0]]).dot(Vector3.UP) > 0.0:
			tri = [tri[0], tri[2], tri[1]]
		for i: int in tri:
			st.set_normal(Vector3.UP)
			st.set_color(color)
			st.set_uv(uvs[i])
			st.add_vertex(pts[i])
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


## The quad a soft blob shadow is drawn on.
static func blob_shadow_quad() -> ArrayMesh:
	return flat_quad(1.0)


## Marks what the next pieces are made of, for the shader that draws them.
static func mark(material: float = 0.0, turn: float = 0.0) -> void:
	_mark = material
	_turn = turn


## A die of side 1 centred on the origin. faces: the six values by slot (7 is a star).
## The body carries no baked shade: a die turns, so a shade baked into its underside would
## darken whichever face lands up. The dice shader shades by world height instead.
static func die(faces: PackedInt32Array, body: Color, pip: Color, star: Color, grain: float = 0.0, detail: int = 2) -> ArrayMesh:
	var key: String = "die|%s|%s|%s|%s|%s|%d" % [faces, body.to_html(), pip.to_html(), star.to_html(), grain, detail]
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	add_rounded_box(st, Transform3D.IDENTITY, Vector3.ONE, DIE_BEVEL, body, DIE_STEPS[detail], false)
	if grain > 0.0:
		_add_grain(st, body, grain)
	_mark = 1.0
	for slot: int in 6:
		var n: Vector3 = SLOT_NORMALS[slot]
		var u: Vector3 = _face_u(n)
		var v: Vector3 = n.cross(u)
		var f: int = faces[slot] if slot < faces.size() else slot + 1
		var origin: Vector3 = n * 0.5
		if f == Scorer.STAR:
			_add_star(st, origin, n, u, v, 0.37, 0.005, pip)
			_add_star(st, origin, n, u, v, 0.29, 0.012, star)
			continue
		var spots: Array = DieView.PIPS.get(f, [])
		for p: Vector2 in spots:
			var c: Vector3 = origin + u * p.x * PIP_SPREAD + v * p.y * PIP_SPREAD
			_add_pip(st, c, n, u, v, PIP_RADIUS, pip, body, detail)
	_mark = 0.0
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


## Two in-face axes per face, so pips line up the same way the 2D dice draw them.
static func _face_u(n: Vector3) -> Vector3:
	if absf(n.y) > 0.5:
		return Vector3.RIGHT
	if absf(n.x) > 0.5:
		return Vector3.BACK
	return Vector3.RIGHT


## A drilled pip: a shaded lip, a dark wall and an inked floor. The wall normals lean
## toward the middle, so light falls on it as on a hollow. Every ring follows the bevel.
static func _add_pip(st: SurfaceTool, c: Vector3, n: Vector3, u: Vector3, v: Vector3, r: float, ink: Color, body: Color, detail: int) -> void:
	var seg: int = PIP_SEGMENTS[detail]
	var wall: Color = ink.darkened(0.35)
	var lip: Color = body.lerp(ink, 0.45)
	for k: int in seg:
		var a0: float = TAU * k / seg
		var a1: float = TAU * (k + 1) / seg
		var d0: Vector3 = u * cos(a0) + v * sin(a0)
		var d1: Vector3 = u * cos(a1) + v * sin(a1)
		var floor_r: float = r if detail == 0 else r * 0.62
		_tri(st, Transform3D.IDENTITY, [_on_die(c, 0.004), _on_die(c + d0 * floor_r, 0.004), _on_die(c + d1 * floor_r, 0.004)], [n, n, n], ink, n)
		if detail == 0:
			continue
		var in0: Vector3 = (n - d0 * 0.9).normalized()
		var in1: Vector3 = (n - d1 * 0.9).normalized()
		_ring_quad(st, [_on_die(c + d0 * floor_r, 0.004), _on_die(c + d0 * r, 0.004), _on_die(c + d1 * r, 0.004), _on_die(c + d1 * floor_r, 0.004)], [n, in0, in1, n], ink, wall, n)
		_ring_quad(st, [_on_die(c + d0 * r, 0.004), _on_die(c + d0 * r * 1.22, 0.002), _on_die(c + d1 * r * 1.22, 0.002), _on_die(c + d1 * r, 0.004)], [n, n, n, n], lip, body, n)


## A ring segment: corners 0 and 3 are on the inner edge, 1 and 2 on the outer one.
static func _ring_quad(st: SurfaceTool, p: Array[Vector3], n: Array[Vector3], inner: Color, outer: Color, facing: Vector3) -> void:
	_tri_c(st, Transform3D.IDENTITY, [p[0], p[1], p[2]], [n[0], n[1], n[2]], [inner, outer, outer], facing)
	_tri_c(st, Transform3D.IDENTITY, [p[0], p[2], p[3]], [n[0], n[2], n[3]], [inner, outer, inner], facing)


## Moves a point on a face plane down onto the rounded surface of the die, plus a little.
static func _on_die(p: Vector3, lift: float) -> Vector3:
	var inner: float = 0.5 - DIE_BEVEL
	var c: Vector3 = p.clamp(Vector3.ONE * -inner, Vector3.ONE * inner)
	return c + (p - c).normalized() * (DIE_BEVEL + lift)


## A five-point star, barely raised: from the side a thick one shows as a stray sliver.
static func _add_star(st: SurfaceTool, c: Vector3, n: Vector3, u: Vector3, v: Vector3, r: float, height: float, color: Color) -> void:
	var ring: Array[Vector3] = []
	for k: int in 10:
		var a: float = -PI * 0.5 + TAU * k / 10.0
		var rr: float = r if k % 2 == 0 else r * 0.45
		ring.append(c + (u * cos(a) + v * sin(a)) * rr)
	var top: Vector3 = n * height
	for k: int in 10:
		var a: Vector3 = ring[k]
		var b: Vector3 = ring[(k + 1) % 10]
		_tri(st, Transform3D.IDENTITY, [c + top, a + top, b + top], [n, n, n], color.lightened(0.1), n)
		var side: Vector3 = (b - a).cross(n).normalized()
		if side.dot((a + b) * 0.5 - c) < 0.0:
			side = -side
		_quad(st, Transform3D.IDENTITY, [a, b, b + top, a + top], [side, side, side, side], color.darkened(0.15), false, side)


## Faint darker streaks across the body, for wood and marble looks.
static func _add_grain(st: SurfaceTool, body: Color, amount: float) -> void:
	var ink: Color = body.darkened(amount)
	for slot: int in 6:
		var n: Vector3 = SLOT_NORMALS[slot]
		var u: Vector3 = _face_u(n)
		var v: Vector3 = n.cross(u)
		for k: int in 3:
			var off: float = -0.24 + k * 0.24 + 0.05 * sin(slot * 1.7 + k)
			var a: Vector3 = n * 0.5015 + u * -0.32 + v * off
			var b: Vector3 = n * 0.5015 + u * 0.32 + v * (off + 0.06 * cos(slot + k))
			var w: Vector3 = v * 0.012
			_quad(st, Transform3D.IDENTITY, [a - w, b - w, b + w, a + w], [n, n, n, n], ink, false, n)


## An eight-sided spark, longer than it is wide.
static func gem(r: float) -> ArrayMesh:
	var key: String = "gem|%s" % r
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	for sy: float in [-1.0, 1.0]:
		for k: int in 4:
			var a: Vector3 = Vector3(cos(k * PI * 0.5), 0.0, sin(k * PI * 0.5)) * r * 0.6
			var b: Vector3 = Vector3(cos((k + 1) * PI * 0.5), 0.0, sin((k + 1) * PI * 0.5)) * r * 0.6
			var tip: Vector3 = Vector3(0.0, sy * r, 0.0)
			var n: Vector3 = (a + b + tip).normalized()
			_tri(st, Transform3D.IDENTITY, [a, b, tip], [n, n, n], Color.WHITE, n)
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


## A charm token: a chunky coin with a raised glyph on its face, the face pointing +Z.
static func token(kind: String, color: Color) -> ArrayMesh:
	var key: String = "token|%s|%s" % [kind, color.to_html()]
	if _cache.has(key):
		return _cache[key]
	var st: SurfaceTool = _begin()
	var face: Transform3D = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
	add_chamfer_cylinder(st, face, 0.42, 0.16, 0.05, color, 28)
	add_chamfer_cylinder(st, face.translated_local(Vector3(0, 0.07, 0)), 0.33, 0.04, 0.015, color.darkened(0.2), 28)
	var ink: Color = Color("#20222c")
	var z: float = 0.1
	match kind:
		"plus":
			_glyph_bar(st, Vector3(0, 0, z), 0.36, 0.08, 0.0, ink)
			_glyph_bar(st, Vector3(0, 0, z), 0.36, 0.08, PI * 0.5, ink)
		"times":
			_glyph_bar(st, Vector3(0, 0, z), 0.38, 0.08, PI * 0.25, ink)
			_glyph_bar(st, Vector3(0, 0, z), 0.38, 0.08, -PI * 0.25, ink)
		"loop":
			for k: int in 9:
				var a: float = -PI * 0.3 + k * PI * 1.6 / 9.0
				var p: Vector3 = Vector3(cos(a), sin(a), 0) * 0.16 + Vector3(0, 0, z)
				_glyph_bar(st, p, 0.09, 0.065, a + PI * 0.5, ink)
		_:
			for k: int in 8:
				var a: float = k * TAU / 8.0
				var p: Vector3 = Vector3(cos(a), sin(a), 0) * 0.15 + Vector3(0, 0, z)
				_glyph_bar(st, p, 0.13, 0.065, a + PI * 0.5, ink)
	var m: ArrayMesh = st.commit()
	_cache[key] = m
	return m


static func _glyph_bar(st: SurfaceTool, c: Vector3, length: float, width: float, angle: float, color: Color) -> void:
	var xf: Transform3D = Transform3D(Basis(Vector3.BACK, angle), c)
	add_rounded_box(st, xf, Vector3(length, width, 0.05), 0.02, color, 1)


static func _begin() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## Adds a quad, splitting it into two triangles that face outward along `facing`
## (or along the vertex normals when facing is zero). shade: darken by how much a face points down.
static func _quad(st: SurfaceTool, xf: Transform3D, p: Array[Vector3], n: Array[Vector3], color: Color, shade: bool, facing: Vector3 = Vector3.ZERO) -> void:
	var cols: Array[Color] = []
	for nn: Vector3 in n:
		cols.append(_shaded(color, nn) if shade else color)
	var f: Vector3 = facing if facing != Vector3.ZERO else (n[0] + n[1] + n[2] + n[3])
	_tri_c(st, xf, [p[0], p[1], p[2]], [n[0], n[1], n[2]], [cols[0], cols[1], cols[2]], f)
	_tri_c(st, xf, [p[0], p[2], p[3]], [n[0], n[2], n[3]], [cols[0], cols[2], cols[3]], f)


static func _tri(st: SurfaceTool, xf: Transform3D, p: Array[Vector3], n: Array[Vector3], color: Color, facing: Vector3) -> void:
	_tri_c(st, xf, p, n, [color, color, color], facing)


static func _tri_c(st: SurfaceTool, xf: Transform3D, p: Array[Vector3], n: Array[Vector3], c: Array[Color], facing: Vector3) -> void:
	var order: Array[int] = [0, 1, 2]
	# Godot treats clockwise triangles as front faces.
	if (p[1] - p[0]).cross(p[2] - p[0]).dot(facing) > 0.0:
		order = [0, 2, 1]
	for i: int in order:
		st.set_normal((xf.basis * n[i]).normalized())
		st.set_color(c[i])
		st.set_uv(Vector2(_mark, _turn))
		st.add_vertex(xf * p[i])


## Fake ambient occlusion: faces that point down get darker.
static func _shaded(color: Color, n: Vector3) -> Color:
	var k: float = lerpf(0.7, 1.0, clampf(n.y * 0.5 + 0.5, 0.0, 1.0))
	return Color(color.r * k, color.g * k, color.b * k, color.a)


## Turns a die so the given slot faces up, then yaws it.
static func face_up(slot: int, yaw: float = 0.0) -> Quaternion:
	var n: Vector3 = SLOT_NORMALS[clampi(slot, 0, 5)]
	var q: Quaternion
	if n.is_equal_approx(Vector3.UP):
		q = Quaternion.IDENTITY
	elif n.is_equal_approx(Vector3.DOWN):
		q = Quaternion(Vector3.RIGHT, PI)
	else:
		q = Quaternion(n, Vector3.UP)
	return Quaternion(Vector3.UP, yaw) * q


## The slot that shows value f on a die with these faces, or the first slot.
static func slot_of(faces: PackedInt32Array, f: int) -> int:
	for k: int in faces.size():
		if faces[k] == f:
			return k
	return 0


static func clear_cache() -> void:
	_cache.clear()
