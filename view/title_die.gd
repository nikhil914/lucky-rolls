class_name TitleDie
extends SubViewportContainer
## The title's small 3D scene: one die drops onto a round dice mat, bounces and lands on
## its star face, rests, then rolls again. Same die, felt and rail as the table. Renders only while visible.

const LOOP: float = 3.2
const ROLL: float = 0.9
const FACES: PackedInt32Array = [Scorer.STAR, 2, 3, 4, 5, 6]

var _vp: SubViewport
var _die: MeshInstance3D
var _blob: MeshInstance3D
var _t: float = 0.0


func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 300)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_2X
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_vp)
	var world: Node3D = Node3D.new()
	_vp.add_child(world)
	var env: Environment = DiceStage3D.parlour()
	env.background_mode = Environment.BG_CLEAR_COLOR
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	world.add_child(DiceStage3D.lamp())
	var cam: Camera3D = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 2.15
	cam.rotation_degrees = Vector3(-36.0, 0.0, 0.0)
	cam.position = Vector3(0.0, 0.34, 0.0) + cam.basis.z * 10.0
	cam.current = true
	world.add_child(cam)
	var style: Dictionary = LuckyView.table_style()
	var mat: ShaderMaterial = DiceStage3D.shader_material(DiceStage3D.DICE_SHADER)
	var body: Color = style["dice"]
	mat.set_shader_parameter("body", Vector3(body.r, body.g, body.b))
	_die = MeshInstance3D.new()
	_die.mesh = MeshKit.die(FACES, body, style["pips"], Look.CHIPS.darkened(0.1), float(style["grain"]))
	_die.material_override = mat
	world.add_child(_die)
	var mat_disc: MeshInstance3D = MeshInstance3D.new()
	mat_disc.mesh = _mat_mesh(style["felt"], style["rail"])
	var table: ShaderMaterial = DiceStage3D.shader_material(DiceStage3D.TABLE_SHADER)
	table.set_shader_parameter("pool", Vector2(1.7, 1.7))
	mat_disc.material_override = table
	world.add_child(mat_disc)
	_blob = MeshInstance3D.new()
	_blob.mesh = MeshKit.flat_quad(1.0, Color(0.0, 0.0, 0.0, 0.62))
	_blob.material_override = DiceStage3D.shader_material(DiceStage3D.BLOB_SHADER)
	world.add_child(_blob)
	_t = ROLL if Look.reduce_motion() else 0.0
	_pose()


## A round mat: a wooden rim, a brass ring and a felt middle.
static func _mat_mesh(felt: Color, rail: Color) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	MeshKit.mark(DiceStage3D.MARK_WOOD)
	MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.12, 0.0)), 1.08, 0.2, 0.05, rail, 48)
	MeshKit.mark(DiceStage3D.MARK_BRASS)
	MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.03, 0.0)), 0.97, 0.04, 0.01, DiceStage3D.BRASS, 48)
	MeshKit.mark(DiceStage3D.MARK_CLOTH)
	MeshKit.add_chamfer_cylinder(st, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.02, 0.0)), 0.92, 0.04, 0.01, felt, 48)
	MeshKit.mark()
	return st.commit()


func _process(delta: float) -> void:
	if not is_visible_in_tree() or Look.reduce_motion():
		return
	_t = fmod(_t + delta, LOOP)
	_pose()


## Drops in with three bounces and two and a half turns, ending star up.
func _pose() -> void:
	var k: float = clampf(_t / ROLL, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - k, 2.2)
	var x: float = lerpf(-0.7, 0.0, e)
	var y: float = 0.5 + absf(cos(k * PI * 2.5)) * 1.9 * pow(1.0 - k, 1.8)
	var spin: float = (1.0 - e) * TAU * 2.5
	var settle: Quaternion = Quaternion(Vector3.UP, 0.42)
	var q: Quaternion = settle * Quaternion(Vector3.BACK, spin)
	var breath: float = sin((_t - ROLL) * 2.2) * 0.015 if k >= 1.0 else 0.0
	_die.transform = Transform3D(Basis(q).scaled(Vector3(1.0 - breath, 1.0 + breath, 1.0 - breath)), Vector3(x, y, 0.0))
	var bs: float = 1.55 * clampf(1.0 - (y - 0.5) * 0.4, 0.4, 1.0)
	_blob.transform = Transform3D(Basis.from_scale(Vector3(bs, 1.0, bs)), Vector3(x + 0.05, 0.01, 0.07))
