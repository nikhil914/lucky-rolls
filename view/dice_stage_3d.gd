class_name DiceStage3D
extends DiceStage
## The table in 3D: a felt dice table under a warm lamp, five chunky dice, a wooden rail at
## the front where held dice rest and a shelf of charm tokens at the back, seen through a
## fixed orthographic camera.
##
## Built for the GL Compatibility renderer: one lamp without shadow maps, blob shadows under
## the dice and shaded edges on the felt, so every quality level is lit the same; vertex colours so a few materials serve every
## piece, and pooled effects. The rules pick every face; the dice only tumble toward it.

const PITCH: float = 57.0
const SPACING: float = 1.34
const FREE_Z: float = -0.4
const HELD_Z: float = 1.26
const RAIL_TOP: float = 0.15
const RAIL_DEPTH: float = 1.2
const SHELF_Z: float = -2.42
const SHELF_TOP: float = 0.38
## The felt inside the frame, and the frame around it.
const FELT_HALF: Vector2 = Vector2(3.5, 1.96)
const FELT_MID_Z: float = 0.16
const FRAME_W: float = 0.4
const FRAME_TOP: float = 0.24
## Where the rail starts, seen from a die moving onto it.
const RAIL_EDGE: float = 0.9
const RING_SIZE: float = 1.56
const BRASS: Color = Color("#c79a4b")
const TOKEN_TILT: float = -0.6
## A roll is a toss off the felt and two shrinking bounces.
const TOSS: float = 1.3
const BOUNCE: float = 0.26
const ARCS: int = 3
const SLIDE_TIME: float = 0.17
const HOP_TIME: float = 0.24
const HOP: float = 0.38
const PULSE_HOP: float = 0.16
const FLOAT_TIME: float = 0.6
const PUSH_TIME: float = 0.45
const CHIPS: int = 48
const DUST: int = 30
const DUST_TIME: float = 0.38
const LABELS: int = 8
## Scene bounds used to fit the camera: table, frame and shelf.
const BOUNDS: AABB = AABB(Vector3(-3.95, -0.2, -2.78), Vector3(7.9, 1.4, 5.35))
## roll: seconds from toss to rest. sparks: share of the pool in a burst. dust: puffs per
## landing die. big: a big hand gets sparks even if the table goes on. shake: shake and
## camera push.
const LEVELS: Dictionary = {
	"high": {"msaa": Viewport.MSAA_2X, "scale": 1.0, "idle": true, "detail": 2, "roll": 0.6, "sparks": 1.0, "dust": 3, "big": true, "shake": true},
	"balanced": {"msaa": Viewport.MSAA_2X, "scale": 0.85, "idle": true, "detail": 1, "roll": 0.52, "sparks": 0.5, "dust": 1, "big": true, "shake": false},
	"saver": {"msaa": Viewport.MSAA_DISABLED, "scale": 0.7, "idle": false, "detail": 0, "roll": 0.42, "sparks": 0.25, "dust": 0, "big": false, "shake": false},
}

## What a piece of the table is made of, written into UV.x for the table shader.
const MARK_WOOD: float = 0.0
const MARK_CLOTH: float = 0.5
const MARK_BRASS: float = 1.0
const HIDDEN: Transform3D = Transform3D(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)

## The Compatibility renderer lights in display space, so vertex and instance colours are
## used as they are. Soft shadows are black instances, dust puffs are felt-coloured ones.
const BLOB_SHADER: String = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = COLOR.rgb;
	ALPHA = (1.0 - smoothstep(0.35, 1.0, r)) * COLOR.a;
}
"""

const GLOW_SHADER: String = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float a = 1.0 - smoothstep(0.0, 1.0, r);
	ALBEDO = COLOR.rgb * a * a * 0.8 * COLOR.a;
}
"""

## A crisp rounded-square bezel with a short soft edge, laid round the foot of a die.
const RING_SHADER: String = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	vec2 q = abs(UV - vec2(0.5)) * 2.0 - vec2(0.42);
	float d = length(max(q, vec2(0.0))) - 0.34;
	float line = 1.0 - smoothstep(0.045, 0.07, abs(d));
	float soft = (1.0 - smoothstep(0.0, 0.22, d)) * 0.45;
	ALBEDO = COLOR.rgb;
	ALPHA = max(line, soft) * COLOR.a;
}
"""

## Matte resin under a warm lamp. Shade comes from world height and facing, not from the
## mesh, so it stays put while a die turns: the top is warm and bright, the sides are cooler
## and darken toward the felt. Marks on faces that do not point up fade toward the body
## colour, so the face that counts is the one that reads.
const DICE_SHADER: String = """
shader_type spatial;
uniform vec3 body = vec3(0.95);
uniform float rough = 0.66;
uniform float spec = 0.3;
varying float height;
void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float up = smoothstep(0.55, 0.9, wn.y);
	vec3 c = mix(COLOR.rgb, body, UV.x * (1.0 - up) * 0.72);
	float skirt = mix(0.58, 1.0, smoothstep(0.0, 0.75, height));
	vec3 tint = mix(vec3(0.8, 0.84, 0.96) * skirt, vec3(1.0, 0.985, 0.95), smoothstep(0.05, 0.75, wn.y));
	ALBEDO = c * tint;
	ROUGHNESS = rough;
	SPECULAR = spec;
}
"""

## Baize, wood and brass in one material, told apart by UV.x. A pool of lamp light falls off
## toward the frame, `focus` tightens it for the last hand, and the felt darkens where it
## meets the wood. detail 0 leaves out the fibres and the grain.
const TABLE_SHADER: String = """
shader_type spatial;
uniform float detail = 1.0;
uniform float focus = 0.0;
uniform vec2 pool = vec2(4.6, 3.3);
uniform vec2 felt_half = vec2(100.0);
uniform float felt_mid = 0.0;
varying vec3 at;
float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x);
}
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 c = COLOR.rgb;
	float lamp = 1.0 - smoothstep(0.2, 1.1 - focus * 0.25, length((at.xz - vec2(0.0, -0.1)) / pool));
	c *= mix(0.62 - focus * 0.22, 1.3, lamp);
	if (UV.x > 0.75) {
		ROUGHNESS = 0.45;
		SPECULAR = 0.6;
	} else if (UV.x > 0.25) {
		if (detail > 0.5) {
			float nap = hash(floor(at.xz * 74.0)) * 0.6 + hash(floor(at.xz * vec2(24.0, 60.0))) * 0.4;
			c *= 0.9 + nap * 0.2;
		}
		vec2 q = felt_half - abs(at.xz - vec2(0.0, felt_mid));
		c *= mix(0.55, 1.0, smoothstep(0.0, 0.42, min(q.x, q.y)));
		// The printed line round the rolling area.
		vec2 l = abs(at.xz - vec2(0.0, felt_mid - 0.62)) - vec2(felt_half.x - 0.2, felt_half.y - 1.04);
		float ring = abs(length(max(l + 0.3, vec2(0.0))) + min(max(l.x + 0.3, l.y + 0.3), 0.0) - 0.3);
		c = mix(c, c * 1.75 + vec3(0.012), 1.0 - smoothstep(0.012, 0.03, ring));
		ROUGHNESS = 0.94;
		SPECULAR = 0.12;
	} else {
		if (detail > 0.5) {
			vec2 g = mix(at.xz, at.zx, UV.y);
			float wave = sin(g.y * 38.0 + sin(g.x * 1.1) * 2.4 + at.y * 21.0) * 0.5 + sin(g.y * 91.0 + sin(g.x * 2.3 + 1.0) * 1.7) * 0.3;
			c *= 0.96 + wave * 0.11;
		}
		ROUGHNESS = 0.68;
		SPECULAR = 0.3;
	}
	ALBEDO = c;
}
"""

const FLOOR_SHADER: String = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 lamp : source_color;
uniform vec3 dark : source_color;
void fragment() {
	float r = length(UV - vec2(0.5, 0.48)) * 2.0;
	ALBEDO = mix(lamp, dark, smoothstep(0.08, 0.62, r));
}
"""

var clock: EffectsClock = EffectsClock.new()
var shake: Shake = Shake.new()
## Set by the view from the Graphics setting: high, balanced or saver.
var quality: String = "high"
var look_style: Dictionary = Looks.style(Looks.default_equipped())

var _container: SubViewportContainer
var _vp: SubViewport
var _world: Node3D
var _cam: Camera3D
var _env: Environment
var _overlay: Control
var _felt: MeshInstance3D
var _wood: MeshInstance3D
var _floor: MeshInstance3D
var _dice_mat: ShaderMaterial
var _table_mat: ShaderMaterial
var _floor_mat: ShaderMaterial
var _blob_mat: ShaderMaterial
var _glow_mat: ShaderMaterial
var _ring_mat: ShaderMaterial
## Soft shadows, one instance per die, drawn in one call.
var _blobs: MultiMesh
## Bezels round held and scoring dice.
var _rings: MultiMesh
var _halos: MultiMesh
var _dice: Array[Dictionary] = []
var _tokens: Array[Dictionary] = []
var _buttons: Array[Button] = []
var _chips: MultiMeshInstance3D
var _chip_state: Array[Dictionary] = []
var _labels: Array[Dictionary] = []
var _dust: Array[Dictionary] = []
var _next_dust: int = 0
var _dust_color: Color = Color.WHITE
## The lamp drawn in for the last hand: where it is and where it is going.
var _focus: float = 0.0
var _focus_to: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rolls: int = 0
var _disabled: bool = false
var _hint: bool = false
var _push_t: float = -1.0
var _push_amount: float = 0.0
var _cam_size: float = 10.0
var _cam_home: Vector3 = Vector3.ZERO
var _fitted: Vector2 = Vector2.ZERO


func _init() -> void:
	_rng.seed = 7
	for i: int in LABELS:
		_labels.append({"t": -1.0, "text": "", "die": 0})


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_container = SubViewportContainer.new()
	_container.stretch = true
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_container)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = false
	_vp.handle_input_locally = false
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_container.add_child(_vp)
	_world = Node3D.new()
	_vp.add_child(_world)
	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	_make_materials()
	_build_world()
	_build_dice()
	_build_tokens()
	_build_chips()
	for i: int in count:
		var b: Button = Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_ALL
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var idx: int = i
		b.pressed.connect(func() -> void: tapped.emit(idx))
		b.focus_entered.connect(_overlay.queue_redraw)
		b.focus_exited.connect(_overlay.queue_redraw)
		add_child(b)
		_buttons.append(b)
	apply_quality(quality)
	apply_look(look_style)
	resized.connect(_fit)
	_fit()


# Building the scene

func _make_materials() -> void:
	_dice_mat = shader_material(DICE_SHADER)
	_table_mat = shader_material(TABLE_SHADER)
	_table_mat.set_shader_parameter("felt_half", FELT_HALF)
	_table_mat.set_shader_parameter("felt_mid", FELT_MID_Z)
	_floor_mat = shader_material(FLOOR_SHADER)
	_blob_mat = shader_material(BLOB_SHADER)
	_blob_mat.render_priority = -1
	_glow_mat = shader_material(GLOW_SHADER)
	_ring_mat = shader_material(RING_SHADER)


## The parlour lamp: a warm key from above and to the left, over cool slate fill.
static func lamp() -> DirectionalLight3D:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-62.0, -32.0, 0.0)
	sun.light_color = Color("#ffe9cb")
	sun.light_energy = 0.98
	return sun


static func parlour() -> Environment:
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Ui.BG
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#aebbd6")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	return env


static func shader_material(code: String) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = code
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	return m


func _build_world() -> void:
	_env = parlour()
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = _env
	_world.add_child(we)
	_world.add_child(lamp())
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.keep_aspect = Camera3D.KEEP_WIDTH
	_cam.near = 0.05
	_cam.far = 80.0
	_cam.rotation_degrees = Vector3(-PITCH, 0.0, 0.0)
	_cam.current = true
	_world.add_child(_cam)
	_floor = MeshInstance3D.new()
	_floor.mesh = MeshKit.flat_quad(44.0)
	_floor.material_override = _floor_mat
	_floor.position = Vector3(0.0, -0.31, 0.0)
	_floor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_floor)
	_felt = MeshInstance3D.new()
	_felt.material_override = _table_mat
	_felt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_felt)
	_wood = MeshInstance3D.new()
	_wood.material_override = _table_mat
	_world.add_child(_wood)


func _build_wood(rail: Color, felt: Color) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box: Callable = func(size: Vector3, at: Vector3, color: Color, bevel: float, steps: int = 2) -> void:
		MeshKit.add_rounded_box(st, Transform3D(Basis.IDENTITY, at), size, bevel, color, steps)
	var out: Vector2 = FELT_HALF + Vector2.ONE * FRAME_W * 0.5
	var tall: float = FRAME_TOP + 0.3
	var mid_y: float = FRAME_TOP - tall * 0.5
	var frame: Color = rail.darkened(0.12)
	for side: float in [-1.0, 1.0]:
		MeshKit.mark(MARK_WOOD, 0.0)
		box.call(Vector3(out.x * 2.0 + FRAME_W, tall, FRAME_W), Vector3(0.0, mid_y, FELT_MID_Z + out.y * side), frame, 0.13)
		MeshKit.mark(MARK_WOOD, 1.0)
		box.call(Vector3(FRAME_W, tall, out.y * 2.0), Vector3(out.x * side, mid_y, FELT_MID_Z), frame, 0.13)
		# A brass line let into the frame, and a stud on each corner.
		MeshKit.mark(MARK_BRASS)
		box.call(Vector3(out.x * 2.0 - 0.3, 0.03, 0.055), Vector3(0.0, FRAME_TOP, FELT_MID_Z + out.y * side), BRASS, 0.012, 1)
		box.call(Vector3(0.055, 0.03, out.y * 2.0 - 0.3), Vector3(out.x * side, FRAME_TOP, FELT_MID_Z), BRASS, 0.012, 1)
		for front: float in [-1.0, 1.0]:
			MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(out.x * side, FRAME_TOP, FELT_MID_Z + out.y * front)), 0.13, 0.08, 0.035, BRASS, 12)
	# The rail: a raised tray with one felt-lined seat per held die and a brass front edge.
	MeshKit.mark(MARK_WOOD, 0.0)
	box.call(Vector3(FELT_HALF.x * 2.0 - 0.12, RAIL_TOP + 0.1, RAIL_DEPTH), Vector3(0.0, RAIL_TOP - (RAIL_TOP + 0.1) * 0.5, HELD_Z), rail, 0.06)
	MeshKit.mark(MARK_CLOTH)
	for i: int in count:
		box.call(Vector3(1.14, 0.02, 1.02), Vector3(_seat_x(i), RAIL_TOP - 0.006, HELD_Z), felt.darkened(0.15), 0.009, 1)
	# The charm shelf behind the table.
	MeshKit.mark(MARK_WOOD, 0.0)
	box.call(Vector3(7.3, 0.7, 0.62), Vector3(0.0, SHELF_TOP - 0.35, SHELF_Z), rail.darkened(0.06), 0.1)
	MeshKit.mark(MARK_BRASS)
	box.call(Vector3(7.0, 0.05, 0.03), Vector3(0.0, SHELF_TOP - 0.13, SHELF_Z + 0.31), BRASS, 0.012, 1)
	for i: int in 5:
		MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(_seat_x(i), SHELF_TOP, SHELF_Z)), 0.24, 0.04, 0.015, BRASS.darkened(0.25), 16)
		MeshKit.mark(MARK_CLOTH)
		MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(_seat_x(i), SHELF_TOP + 0.012, SHELF_Z)), 0.18, 0.03, 0.01, rail.darkened(0.7), 14)
		MeshKit.mark(MARK_BRASS)
	MeshKit.mark()
	return st.commit()


## Seats on the rail and the shelf line up with the dice columns.
func _seat_x(i: int) -> float:
	return (i - 2) * SPACING


## Many flat quads drawn in one call, each with its own place, size and colour.
func _quads(n: int, mat: Material) -> MultiMesh:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = MeshKit.flat_quad(1.0)
	mm.instance_count = n
	for k: int in n:
		mm.set_instance_transform(k, HIDDEN)
		mm.set_instance_color(k, Color.WHITE)
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-6, -1, -6), Vector3(12, 6, 12))
	_world.add_child(node)
	return mm


func _build_dice() -> void:
	# The dust puffs share the shadows' draw call, after the dice's own instances.
	_blobs = _quads(count + DUST, _blob_mat)
	for k: int in DUST:
		_dust.append({"t": -1.0, "p": Vector3.ZERO, "v": Vector3.ZERO})
	_rings = _quads(count, _ring_mat)
	for i: int in count:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.material_override = _dice_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(mi)
		var rest: Vector3 = _rest(i, false)
		_dice.append({
			"mi": mi, "rot_from": Quaternion.IDENTITY, "rot_to": Quaternion.IDENTITY,
			"faces": PackedInt32Array([1, 2, 3, 4, 5, 6]), "face": 1, "shown": 0,
			"held": false, "scoring": false,
			"pos": rest, "rot": Quaternion.IDENTITY,
			"tumble": -1.0, "delay": 0.0, "from": rest, "to": rest, "from_q": Quaternion.IDENTITY,
			"to_q": Quaternion.IDENTITY, "axis": Vector3.RIGHT, "spins": 2.0, "toss": TOSS, "sway": 0.0,
			"bounced": 0, "slide": -1.0, "slide_from": rest, "hop": -1.0, "hop_h": HOP, "squash": 0.0,
			"lit": 0.0, "counting": false,
		})
		_set_mesh(i)


func _build_tokens() -> void:
	_halos = _quads(5, _glow_mat)
	for i: int in 5:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.material_override = _dice_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(mi)
		_tokens.append({"mi": mi, "fire": -1.0, "empty": true})
	set_charms([] as Array[CharmDef])


func _build_chips() -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = MeshKit.gem(0.17)
	mm.instance_count = CHIPS
	mm.visible_instance_count = 0
	_chips = MultiMeshInstance3D.new()
	_chips.multimesh = mm
	_chips.material_override = _dice_mat
	_chips.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_chips)
	for k: int in CHIPS:
		_chip_state.append({"t": -1.0, "p": Vector3.ZERO, "v": Vector3.ZERO, "spin": Vector3.ZERO, "r": Basis.IDENTITY})


# Settings

func apply_quality(level: String) -> void:
	quality = level if LEVELS.has(level) else "high"
	if _vp == null:
		return
	var q: Dictionary = LEVELS[quality]
	for i: int in _dice.size():
		_set_mesh(i)
	_vp.msaa_3d = q["msaa"]
	# Compatibility in 4.6 honours scaling_3d_scale with the bilinear mode.
	_table_mat.set_shader_parameter("detail", 0.0 if quality == "saver" else 1.0)
	_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	_vp.scaling_3d_scale = float(q["scale"])


func apply_look(style: Dictionary) -> void:
	look_style = style
	if _felt == null:
		return
	var felt: Color = style.get("felt", Color("#1f4a42"))
	var cloth: SurfaceTool = SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	MeshKit.mark(MARK_CLOTH)
	MeshKit.add_rounded_box(cloth, Transform3D.IDENTITY, Vector3(FELT_HALF.x * 2.0 + 0.1, 0.2, FELT_HALF.y * 2.0 + 0.1), 0.02, felt, 1)
	MeshKit.mark()
	_felt.mesh = cloth.commit()
	_felt.position = Vector3(0.0, -0.1, FELT_MID_Z)
	_wood.mesh = _build_wood(style.get("rail", Color("#8f5f33")), felt)
	var gloss: bool = bool(style.get("gloss", false))
	_dice_mat.set_shader_parameter("rough", 0.46 if gloss else 0.66)
	_dice_mat.set_shader_parameter("spec", 0.5 if gloss else 0.3)
	var body: Color = style.get("dice", Look.IVORY)
	_dust_color = felt.lightened(0.45)
	_dice_mat.set_shader_parameter("body", Vector3(body.r, body.g, body.b))
	_floor_mat.set_shader_parameter("lamp", felt.darkened(0.45).lerp(Color("#3a2f22"), 0.35))
	_floor_mat.set_shader_parameter("dark", Ui.BG)
	for i: int in _dice.size():
		_set_mesh(i)


func _set_mesh(i: int) -> void:
	var d: Dictionary = _dice[i]
	var mi: MeshInstance3D = d["mi"]
	var body: Color = look_style.get("dice", Look.IVORY)
	var pip: Color = look_style.get("pips", Look.PIP)
	mi.mesh = MeshKit.die(d["faces"], body, pip, Look.CHIPS.darkened(0.1), float(look_style.get("grain", 0.0)), int(LEVELS[quality]["detail"]))


# The stage interface

func set_die_faces(i: int, faces: PackedInt32Array) -> void:
	var d: Dictionary = _dice[i]
	if d["faces"] != faces:
		d["faces"] = faces.duplicate()
		_set_mesh(i)


func show_face(i: int, f: int, held: bool, scoring: bool, tumble: bool = false, delay: float = 0.0) -> void:
	var d: Dictionary = _dice[i]
	var was_held: bool = d["held"]
	d["face"] = f
	d["scoring"] = scoring
	d["held"] = held
	d["counting"] = false
	var calm: bool = Look.reduce_motion()
	if held != was_held:
		# A held die squares up in its seat; a freed one goes back to lying a little askew.
		d["rot_from"] = d["rot"]
		d["rot_to"] = _lie(i, f, held)
		if calm:
			d["pos"] = _rest(i, held)
			d["rot"] = d["rot_to"]
			d["lit"] = 1.0 if held else 0.0
			d["slide"] = -1.0
		elif float(d["tumble"]) < 0.0:
			d["slide_from"] = d["pos"]
			d["slide"] = 0.0
	if tumble and not calm:
		_rolls += 1
		_rng.seed = hash([i, f, _rolls])
		d["jitter"] = Vector3(_rng.randf_range(-0.07, 0.07), 0.0, _rng.randf_range(-0.08, 0.08))
		var to: Vector3 = _rest(i, held) + (d["jitter"] as Vector3)
		d["from"] = d["pos"]
		d["to"] = to
		d["from_q"] = d["rot"]
		d["to_q"] = MeshKit.face_up(MeshKit.slot_of(d["faces"], f), _rng.randf_range(-0.15, 0.15))
		d["axis"] = Vector3(_rng.randf_range(0.5, 1.0) * (-1.0 if _rng.randf() < 0.5 else 1.0), _rng.randf_range(-0.4, 0.4), _rng.randf_range(-0.8, 0.8)).normalized()
		d["spins"] = float(_rng.randi_range(1, 2))
		d["toss"] = TOSS * _rng.randf_range(0.85, 1.1)
		# Neighbours swing apart in the air, so tumbling corners do not cut into each other.
		d["sway"] = -0.45 if i % 2 == 1 else 0.2
		d["bounced"] = 0
		d["tumble"] = 0.0
		d["delay"] = delay
		d["shown"] = f
		d["slide"] = -1.0
	elif float(d["tumble"]) < 0.0 and int(d["shown"]) != f:
		d["rot"] = _lie(i, f, held)
		d["rot_from"] = d["rot"]
		d["rot_to"] = d["rot"]
		d["shown"] = f
		if float(d["slide"]) < 0.0:
			d["pos"] = _rest(i, held)
	elif tumble and calm:
		d["tumble"] = -1.0
		d["pos"] = _rest(i, held)
	elif float(d["tumble"]) >= 0.0:
		# Told something new mid-tumble: keep tumbling, but toward the new spot and face.
		d["to"] = _rest(i, held) + (Vector3.ZERO if held else d.get("jitter", Vector3.ZERO) as Vector3)
		if int(d["shown"]) != f or held != was_held:
			d["to_q"] = _lie(i, f, held)
			d["shown"] = f
	_buttons_a11y(i)
	_place_die(i)
	_overlay.queue_redraw()


## How a resting die lies: the face up, square in a seat, slightly turned on the felt.
func _lie(i: int, f: int, held: bool) -> Quaternion:
	_rng.seed = hash([i, f, _rolls, 1])
	var yaw: float = 0.0 if held else _rng.randf_range(-0.13, 0.13)
	return MeshKit.face_up(MeshKit.slot_of(_dice[i]["faces"], f), yaw)


func _buttons_a11y(i: int) -> void:
	if i < _buttons.size():
		var d: Dictionary = _dice[i]
		_buttons[i].accessibility_name = Str.die_a11y(i, int(d["face"]), bool(d["held"]), bool(d["scoring"]))


func is_tumbling(i: int) -> bool:
	return float(_dice[i]["tumble"]) >= 0.0


func is_busy() -> bool:
	for d: Dictionary in _dice:
		if float(d["tumble"]) >= 0.0 or float(d["slide"]) >= 0.0:
			return true
	return false


func face_of(i: int) -> int:
	return int(_dice[i]["face"])


func bump(i: int, text: String) -> void:
	var d: Dictionary = _dice[i]
	if not Look.reduce_motion():
		d["hop"] = 0.0
		d["hop_h"] = HOP
	for l: Dictionary in _labels:
		if float(l["t"]) < 0.0:
			l["t"] = 0.0
			l["text"] = text
			l["die"] = i
			break


## The scoring dice lift together and keep a gold ring while the score counts up.
func score_started(indices: Array[int]) -> void:
	var calm: bool = Look.reduce_motion()
	for i: int in indices:
		var d: Dictionary = _dice[i]
		d["counting"] = true
		if calm:
			d["lit"] = 1.0
		else:
			d["hop"] = 0.0
			d["hop_h"] = PULSE_HOP


## Draws the lamp in around the dice for the last hand of a table.
func set_final_hand(on: bool) -> void:
	_focus_to = 1.0 if on else 0.0


func set_disabled(on: bool) -> void:
	_disabled = on
	for b: Button in _buttons:
		b.disabled = on


func die_rect(i: int) -> Rect2:
	if _cam == null or not _cam.is_inside_tree() or size.x < 2.0:
		return Rect2()
	var d: Dictionary = _dice[i]
	var xf: Transform3D = Transform3D(Basis(d["rot"]), d["pos"])
	var r: Rect2 = Rect2()
	var first: bool = true
	for x: float in [-0.5, 0.5]:
		for y: float in [-0.5, 0.5]:
			for z: float in [-0.5, 0.5]:
				var p: Vector2 = _to_local(_cam.unproject_position(xf * Vector3(x, y, z)))
				if first:
					r = Rect2(p, Vector2.ZERO)
					first = false
				else:
					r = r.expand(p)
	return r


## The screen point of a world point, in this stage's local coordinates.
func world_to_local(p: Vector3) -> Vector2:
	if _cam == null or not _cam.is_inside_tree():
		return Vector2.ZERO
	return _to_local(_cam.unproject_position(p))


func _to_local(vp_point: Vector2) -> Vector2:
	var vs: Vector2 = Vector2(_vp.size)
	if vs.x < 1.0 or vs.y < 1.0:
		return vp_point
	return vp_point * size / vs


func focus_die(i: int) -> void:
	_buttons[i].grab_focus()


func set_charms(charms: Array[CharmDef]) -> void:
	for l: Dictionary in _labels:
		l["t"] = -1.0
	for i: int in _tokens.size():
		var t: Dictionary = _tokens[i]
		var mi: MeshInstance3D = t["mi"]
		mi.visible = i < charms.size()
		if mi.visible:
			var c: CharmDef = charms[i]
			mi.mesh = MeshKit.token(Look.role_icon(c.kind), Look.role_color(c.kind))
			_halos.set_instance_color(i, Look.role_color(c.kind))
		t["empty"] = not mi.visible
		t["fire"] = -1.0
		_halos.set_instance_transform(i, HIDDEN)
		_place_token(i)


func charm_fired(slot: int) -> void:
	if slot >= 0 and slot < _tokens.size() and not bool(_tokens[slot]["empty"]):
		_tokens[slot]["fire"] = 0.0
		Sfx.haptic("tick")


func hand_scored(_total: int, rank: int, cleared: bool) -> void:
	if Look.reduce_motion():
		return
	var q: Dictionary = LEVELS[quality]
	var big: bool = rank >= Scorer.Rank.FOUR and bool(q["big"])
	if big and bool(q["shake"]):
		_push_t = 0.0
		_push_amount = 0.06 if rank == Scorer.Rank.FIVE else 0.04
		shake.add(0.4)
	if cleared:
		clock.hit_stop(0.07)
		if bool(q["shake"]):
			shake.add(0.3)
	if cleared or big:
		_sparkle(1.0 if cleared else 0.4)


func set_hint(on: bool) -> void:
	_hint = on
	_overlay.queue_redraw()


func finish_motion() -> void:
	for i: int in _dice.size():
		var d: Dictionary = _dice[i]
		var held_moved: bool = float(d["slide"]) >= 0.0
		d["slide"] = -1.0
		if float(d["tumble"]) >= 0.0:
			d["tumble"] = -1.0
			d["pos"] = d["to"]
			d["rot"] = d["to_q"]
			landed.emit(i)
		else:
			d["pos"] = _rest(i, bool(d["held"]))
			if held_moved:
				d["rot"] = d["rot_to"]
		_place_die(i)


## Skips running effects to their end state, for a tap that fast-forwards scoring.
func skip_effects() -> void:
	clock.skip()
	for d: Dictionary in _dice:
		d["hop"] = -1.0


# Placing the camera

func _fit() -> void:
	if _cam == null or size.x < 2.0 or size.y < 2.0:
		return
	var b: Basis = _cam.basis
	var lo: Vector2 = Vector2(INF, INF)
	var hi: Vector2 = Vector2(-INF, -INF)
	for k: int in 8:
		var c: Vector3 = BOUNDS.get_endpoint(k)
		var v: Vector2 = Vector2(c.dot(b.x), c.dot(b.y))
		lo = lo.min(v)
		hi = hi.max(v)
	var span: Vector2 = hi - lo
	var aspect: float = size.x / size.y
	_cam_size = maxf(span.x * 1.02, span.y * 1.04 * aspect)
	var mid: Vector2 = (lo + hi) * 0.5
	_cam_home = b.x * mid.x + b.y * mid.y + b.z * 20.0
	_cam.size = _cam_size
	_cam.position = _cam_home
	_fitted = size
	_place_all()


func _rest(i: int, held: bool) -> Vector3:
	return Vector3((i - (count - 1) * 0.5) * SPACING, 0.5 + (RAIL_TOP if held else 0.0), HELD_Z if held else FREE_Z)


# Each frame

func _process(delta: float) -> void:
	clock.calm = Look.reduce_motion()
	shake.strength = 0.0 if clock.calm else _shake_strength()
	var dt: float = clock.advance(delta)
	shake.advance(delta)
	var busy: bool = false
	for i: int in _dice.size():
		busy = _advance_die(i, dt) or busy
		_place_die(i)
	var idle: bool = bool(LEVELS[quality]["idle"]) and not clock.calm
	for i: int in _tokens.size():
		_advance_token(i, dt, idle)
	_advance_sparks(dt)
	_advance_dust(dt)
	if _focus != _focus_to:
		_focus = _focus_to if clock.calm else move_toward(_focus, _focus_to, dt * 3.0)
		_table_mat.set_shader_parameter("focus", _focus)
	for l: Dictionary in _labels:
		# With reduce motion the labels stay put until the next hand is dealt.
		if float(l["t"]) >= 0.0 and not clock.calm:
			l["t"] = float(l["t"]) + dt
			if float(l["t"]) > FLOAT_TIME:
				l["t"] = -1.0
	_advance_camera(dt)
	_place_buttons()
	_overlay.queue_redraw()


func _shake_strength() -> float:
	match str(Save.get_value("shake", "full")):
		"off":
			return 0.0
		"low":
			return 0.5
	return 1.0


func _advance_die(i: int, dt: float) -> bool:
	var d: Dictionary = _dice[i]
	var moving: bool = false
	if float(d["tumble"]) >= 0.0:
		moving = true
		if float(d["delay"]) > 0.0:
			d["delay"] = float(d["delay"]) - dt
		else:
			d["tumble"] = float(d["tumble"]) + dt
			var k: float = clampf(float(d["tumble"]) / float(LEVELS[quality]["roll"]), 0.0, 1.0)
			_tumble_pose(d, k)
			if k >= 1.0:
				d["tumble"] = -1.0
				d["pos"] = d["to"]
				d["rot"] = d["to_q"]
				d["squash"] = 0.6
				landed.emit(i)
	if float(d["slide"]) >= 0.0:
		moving = true
		d["slide"] = float(d["slide"]) + dt
		var k2: float = clampf(float(d["slide"]) / SLIDE_TIME, 0.0, 1.0)
		var e: float = 1.0 - pow(1.0 - k2, 3.0)
		var to: Vector3 = _rest(i, bool(d["held"]))
		var p: Vector3 = (d["slide_from"] as Vector3).lerp(to, e)
		p.y += sin(k2 * PI) * 0.22
		d["pos"] = p
		d["rot"] = (d["rot_from"] as Quaternion).slerp(d["rot_to"], e)
		if k2 >= 1.0:
			d["slide"] = -1.0
			d["pos"] = to
			d["squash"] = 0.35
	if float(d["hop"]) >= 0.0:
		d["hop"] = float(d["hop"]) + dt
		if float(d["hop"]) > HOP_TIME:
			d["hop"] = -1.0
			d["squash"] = 0.5
	d["squash"] = maxf(0.0, float(d["squash"]) - dt * 4.0)
	var target_lit: float = 1.0 if bool(d["held"]) or bool(d["counting"]) else 0.0
	d["lit"] = move_toward(float(d["lit"]), target_lit, dt * 9.0)
	return moving


## Scripted tumble: up off the felt, down on it and two smaller bounces, spinning down to
## exactly the orientation that shows the rolled face.
func _tumble_pose(d: Dictionary, k: float) -> void:
	var from: Vector3 = d["from"]
	var to: Vector3 = d["to"]
	var e: float = 1.0 - pow(1.0 - k, 2.2)
	var p: Vector3 = from.lerp(to, e)
	# Arc j has BOUNCE^j of the toss height, and lasts as long as gravity says it should.
	var step: float = sqrt(BOUNCE)
	var total: float = (1.0 - pow(step, ARCS)) / (1.0 - step)
	var acc: float = 0.0
	for j: int in ARCS:
		var span: float = pow(step, j) / total
		if k <= acc + span or j == ARCS - 1:
			var u: float = clampf((k - acc) / span, 0.0, 1.0)
			p.y += float(d["toss"]) * pow(BOUNCE, j) * 4.0 * u * (1.0 - u)
			if j > int(d["bounced"]):
				d["bounced"] = j
				d["squash"] = 1.0 * pow(0.55, j - 1)
				Sfx.play("knock", randf_range(0.92, 1.08) * (0.9 + j * 0.1))
				if j == 1:
					_puff(Vector3(p.x, 0.0, p.z))
			break
		acc += span
	p.z += sin(minf(1.0, k * 1.4) * PI) * float(d["sway"])
	d["pos"] = p
	var turn: float = (1.0 - e) * float(d["spins"]) * TAU
	d["rot"] = (d["from_q"] as Quaternion).slerp(d["to_q"], e) * Quaternion(d["axis"], turn)


## Felt dust kicked out from under a landing die, from the fixed pool.
func _puff(at: Vector3) -> void:
	for k: int in int(LEVELS[quality]["dust"]):
		var c: Dictionary = _dust[_next_dust]
		_next_dust = (_next_dust + 1) % DUST
		var a: float = _rng.randf() * TAU
		var out: Vector3 = Vector3(cos(a), 0.0, absf(sin(a)))
		c["t"] = 0.0
		c["p"] = at + out * 0.45 + Vector3(0.0, 0.03, 0.0)
		c["v"] = out * _rng.randf_range(0.7, 1.3)


func _advance_dust(dt: float) -> void:
	for k: int in DUST:
		var c: Dictionary = _dust[k]
		if float(c["t"]) < 0.0:
			continue
		c["t"] = float(c["t"]) + dt
		var u: float = float(c["t"]) / DUST_TIME
		if u >= 1.0:
			c["t"] = -1.0
			_blobs.set_instance_transform(count + k, HIDDEN)
			continue
		c["p"] = (c["p"] as Vector3) + (c["v"] as Vector3) * dt * (1.0 - u)
		var w: float = lerpf(0.3, 0.75, sqrt(u))
		_blobs.set_instance_color(count + k, Color(_dust_color, 0.3 * (1.0 - u)))
		_blobs.set_instance_transform(count + k, Transform3D(Basis.from_scale(Vector3(w, 1.0, w)), c["p"]))


func _place_die(i: int) -> void:
	var d: Dictionary = _dice[i]
	var mi: MeshInstance3D = d["mi"]
	var pos: Vector3 = d["pos"]
	var hop_y: float = 0.0
	var sq: float = float(d["squash"])
	if float(d["hop"]) >= 0.0:
		var hk: float = clampf(float(d["hop"]) / HOP_TIME, 0.0, 1.0)
		hop_y = sin(hk * PI) * float(d["hop_h"])
		sq = -0.25 * sin(hk * PI)
	var pulse: float = 1.0
	if _hint and not Look.reduce_motion() and float(d["tumble"]) < 0.0:
		pulse = 1.0 + 0.035 * sin(clock.time * 5.0 + i * 0.6)
	# Squash keeps the volume: wider and lower on landing, taller and thinner in the air.
	var s: Vector3 = Vector3(1.0 + sq * 0.12, 1.0 - sq * 0.15, 1.0 + sq * 0.12) * pulse
	var basis: Basis = Basis(d["rot"])
	mi.transform = Transform3D(Basis.from_scale(s) * basis, pos + Vector3(0.0, hop_y - (1.0 - s.y) * 0.5, 0.0))
	# 0 on the felt, 1 on the rail: a die in its seat sits on a smaller, darker shadow.
	var seated: float = smoothstep(RAIL_EDGE - 0.5, RAIL_EDGE, pos.z)
	var ground: float = RAIL_TOP * roundf(seated)
	var height: float = maxf(0.0, pos.y + hop_y - 0.5 - ground)
	var near: float = clampf(1.0 - height * 0.4, 0.35, 1.0)
	var bs: float = lerpf(1.62, 1.3, seated) * near
	_blobs.set_instance_color(i, Color(0.0, 0.0, 0.0, lerpf(0.62, 0.8, seated) * near))
	_blobs.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(bs, 1.0, bs)), Vector3(pos.x + 0.06, ground + 0.008, pos.z + 0.08)))
	var lit: float = float(d["lit"])
	var ring: float = lerpf(2.1, RING_SIZE, lit) if lit > 0.01 else 0.0
	_rings.set_instance_color(i, Color(Look.CHIPS if bool(d["counting"]) else accent, lit))
	_rings.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(ring, 1.0, ring)), Vector3(pos.x, ground + 0.02, pos.z)))


func _place_all() -> void:
	for i: int in _dice.size():
		_place_die(i)
	for i: int in _tokens.size():
		_place_token(i)
	_place_buttons()


func _token_home(i: int) -> Vector3:
	return Vector3(_seat_x(i), SHELF_TOP + 0.42, SHELF_Z + 0.04)


func _place_token(i: int) -> void:
	var t: Dictionary = _tokens[i]
	var mi: MeshInstance3D = t["mi"]
	mi.transform = Transform3D(Basis(Vector3.RIGHT, TOKEN_TILT), _token_home(i))


func _advance_token(i: int, dt: float, idle: bool) -> void:
	var t: Dictionary = _tokens[i]
	if bool(t["empty"]):
		return
	var mi: MeshInstance3D = t["mi"]
	var home: Vector3 = _token_home(i)
	var yaw: float = sin(clock.time * 0.9 + i * 1.3) * 0.12 if idle else 0.0
	var lift: float = 0.0
	var spin: float = 0.0
	if float(t["fire"]) >= 0.0:
		var k: float = 0.5
		# With reduce motion the halo stays lit until the next hand is dealt.
		if not Look.reduce_motion():
			t["fire"] = float(t["fire"]) + dt
			k = clampf(float(t["fire"]) / 0.5, 0.0, 1.0)
			lift = sin(k * PI) * 0.35
			spin = (1.0 - pow(1.0 - k, 3.0)) * TAU
		var hs: float = 2.4 * sin(k * PI)
		_halos.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, TOKEN_TILT + PI * 0.5) * Basis.from_scale(Vector3(hs, 1.0, hs)), home + Vector3(0, lift, -0.12)))
		if k >= 1.0:
			t["fire"] = -1.0
			_halos.set_instance_transform(i, HIDDEN)
	mi.transform = Transform3D(Basis(Vector3.UP, yaw + spin) * Basis(Vector3.RIGHT, TOKEN_TILT), home + Vector3(0.0, lift, 0.0))


## A burst of gold sparks out of the scoring dice, from the fixed pool.
func _sparkle(share: float) -> void:
	var from: Array[Vector3] = []
	for d: Dictionary in _dice:
		if bool(d["counting"]):
			from.append(d["pos"])
	if from.is_empty():
		from.append(_rest(count / 2, false))
	var n: int = int(CHIPS * float(LEVELS[quality]["sparks"]) * share)
	var colors: Array[Color] = [Look.CHIPS, Look.CHIPS.lightened(0.45), Look.CHIPS, Look.IVORY]
	var mm: MultiMesh = _chips.multimesh
	for k: int in n:
		var c: Dictionary = _chip_state[k]
		var a: float = _rng.randf() * TAU
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		c["t"] = 0.0
		c["p"] = from[k % from.size()] + out * 0.3 + Vector3(0.0, 0.5, 0.0)
		c["v"] = out * _rng.randf_range(0.6, 2.2) + Vector3(0.0, _rng.randf_range(2.6, 5.2), 0.0)
		c["spin"] = Vector3(_rng.randf_range(-9.0, 9.0), _rng.randf_range(-4.0, 4.0), _rng.randf_range(-9.0, 9.0))
		c["r"] = Basis(Vector3(_rng.randf(), 1.0, _rng.randf()).normalized(), _rng.randf() * TAU)
		mm.set_instance_color(k, colors[k % colors.size()])
	mm.visible_instance_count = maxi(mm.visible_instance_count, n)


func _advance_sparks(dt: float) -> void:
	var mm: MultiMesh = _chips.multimesh
	var live: int = 0
	for k: int in mm.visible_instance_count:
		var c: Dictionary = _chip_state[k]
		if float(c["t"]) < 0.0:
			mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		c["t"] = float(c["t"]) + dt
		var v: Vector3 = c["v"]
		v.y -= 9.0 * dt
		var p: Vector3 = (c["p"] as Vector3) + v * dt
		if p.y < 0.08:
			p.y = 0.08
			v = Vector3(v.x * 0.5, absf(v.y) * 0.35, v.z * 0.5)
		c["v"] = v
		c["p"] = p
		var spin: Vector3 = c["spin"]
		var r: Basis = (c["r"] as Basis).rotated(spin.normalized(), spin.length() * dt)
		c["r"] = r
		var life: float = float(c["t"])
		var s: float = 1.0 if life < 0.65 else clampf(1.0 - (life - 0.65) / 0.25, 0.0, 1.0)
		if life > 0.9:
			c["t"] = -1.0
			s = 0.0
		else:
			live += 1
		mm.set_instance_transform(k, Transform3D(r.scaled(Vector3(s, s, s)), p))
	if live == 0:
		mm.visible_instance_count = 0


func _advance_camera(dt: float) -> void:
	var size_k: float = 1.0
	if _push_t >= 0.0:
		_push_t += dt
		var k: float = clampf(_push_t / PUSH_TIME, 0.0, 1.0)
		size_k = 1.0 - _push_amount * sin(k * PI)
		if k >= 1.0:
			_push_t = -1.0
	_cam.size = _cam_size * size_k
	var off: Vector2 = shake.offset()
	_cam.h_offset = off.x * _cam_size * 0.12
	_cam.v_offset = off.y * _cam_size * 0.12
	_cam.rotation_degrees = Vector3(-PITCH, 0.0, shake.roll())
	_cam.position = _cam_home


func _place_buttons() -> void:
	var min_w: float = 96.0
	for i: int in _buttons.size():
		var r: Rect2 = die_rect(i)
		if r.size.x < 1.0:
			continue
		var grow: Vector2 = Vector2(maxf(0.0, (min_w - r.size.x) * 0.5), maxf(0.0, (min_w - r.size.y) * 0.5))
		r = r.grow_individual(grow.x + 6.0, grow.y + 6.0, grow.x + 6.0, grow.y + 30.0)
		_buttons[i].position = r.position
		_buttons[i].size = r.size


# Labels drawn over the 3D view

func _draw_overlay() -> void:
	var font: Font = get_theme_default_font()
	for i: int in _dice.size():
		var d: Dictionary = _dice[i]
		var r: Rect2 = die_rect(i)
		if r.size.x < 1.0:
			continue
		var s: float = r.size.x
		var tumbling: bool = float(d["tumble"]) >= 0.0
		if bool(d["scoring"]) and not tumbling:
			var bar: Rect2 = Rect2(Vector2(r.get_center().x - s * 0.28, r.end.y + s * 0.05), Vector2(s * 0.56, maxf(7.0, s * 0.07)))
			_overlay.draw_style_box(Ui.box(Look.CHIPS, int(bar.size.y * 0.5)), bar)
		if bool(d["held"]) and not tumbling:
			var tab_w: float = s * 0.84
			var tab: Rect2 = Rect2(Vector2(r.get_center().x - tab_w * 0.5, r.end.y + s * 0.15), Vector2(tab_w, s * 0.29))
			_overlay.draw_style_box(Ui.box(accent, int(tab.size.y * 0.5)), tab)
			_overlay.draw_string(font, Vector2(tab.position.x, tab.position.y + tab.size.y * 0.78), Str.HELD_TAG, HORIZONTAL_ALIGNMENT_CENTER, tab.size.x, Look.CAPTION - 4, Ui.BG)
		if i < _buttons.size() and _buttons[i].has_focus():
			_overlay.draw_arc(r.get_center(), s * 0.68, 0, TAU, 48, Ui.TEXT, 4.0, true)
	if _hint and not _disabled:
		var r0: Rect2 = die_rect(0)
		if r0.size.x > 1.0:
			var bob: float = 0.0 if Look.reduce_motion() else sin(clock.time * 5.0) * 8.0
			var tip: Vector2 = Vector2(r0.get_center().x, r0.position.y - 10.0 + bob)
			var w: float = r0.size.x * 0.18
			_overlay.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-w, -w * 1.1), tip + Vector2(w, -w * 1.1)]), Look.IVORY)
	for l: Dictionary in _labels:
		var t: float = float(l["t"])
		if t < 0.0:
			continue
		var r: Rect2 = die_rect(int(l["die"]))
		var k: float = t / FLOAT_TIME
		var col: Color = Look.CHIPS
		col.a = 1.0 - k * k
		var y: float = r.position.y - 10.0 - k * r.size.y * 0.22
		_overlay.draw_string_outline(font, Vector2(r.position.x - 40.0, y), str(l["text"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 80.0, Look.HEADING, 8, Color(0, 0, 0, col.a * 0.6))
		_overlay.draw_string(font, Vector2(r.position.x - 40.0, y), str(l["text"]), HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 80.0, Look.HEADING, col)


# For tests and the perf tool

func mesh_node_count() -> int:
	var n: int = 0
	for c: Node in _world.find_children("*", "", true, false):
		if c is MeshInstance3D or c is MultiMeshInstance3D:
			n += 1
	return n


func material_count() -> int:
	var seen: Dictionary = {}
	for c: Node in _world.find_children("*", "", true, false):
		var g: GeometryInstance3D = c as GeometryInstance3D
		if g != null and g.material_override != null:
			seen[g.material_override] = true
	return seen.size()


func camera() -> Camera3D:
	return _cam


func viewport() -> SubViewport:
	return _vp
