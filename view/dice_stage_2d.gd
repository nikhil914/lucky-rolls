class_name DiceStage2D
extends DiceStage
## The flat dice of 1.1.0: a centred row of drawn dice. Used by the Simple board setting.

const POP_TIME: float = 0.5
const SPARKS: int = 14

var _row: HBoxContainer
var _dice: Array[DieView] = []
## Drawn over the dice: a short burst of sparks when a table is cleared.
var _over: Control
var _pop: float = -1.0


func _init() -> void:
	_row = Ui.hbox(4)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.minimum_size_changed.connect(update_minimum_size)
	add_child(_row)
	for i: int in count:
		var d: DieView = DieView.new()
		d.index = i
		d.custom_minimum_size = Vector2(Look.DIE_SIZE, Look.DIE_SIZE * 1.3)
		d.tapped.connect(func(k: int) -> void: tapped.emit(k))
		d.landed.connect(func(k: int) -> void: landed.emit(k))
		_row.add_child(d)
		_dice.append(d)
	_over = Control.new()
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over.draw.connect(_draw_pop)
	add_child(_over)


func _ready() -> void:
	for d: DieView in _dice:
		d.accent = accent


func _get_minimum_size() -> Vector2:
	return _row.get_combined_minimum_size()


func show_face(i: int, f: int, held: bool, scoring: bool, tumble: bool = false, delay: float = 0.0) -> void:
	_dice[i].show_face(f, held, scoring, tumble, delay)


func is_tumbling(i: int) -> bool:
	return _dice[i].is_tumbling()


func finish_motion() -> void:
	for d: DieView in _dice:
		d.finish_tumble()


func face_of(i: int) -> int:
	return _dice[i].face


func bump(i: int, text: String) -> void:
	_dice[i].bump(text)


func set_disabled(on: bool) -> void:
	for d: DieView in _dice:
		d.disabled = on


func die_rect(i: int) -> Rect2:
	var d: DieView = _dice[i]
	return Rect2(d.position + _row.position, d.size)


func focus_die(i: int) -> void:
	_dice[i].grab_focus()


func score_started(indices: Array[int]) -> void:
	for i: int in indices:
		_dice[i].count_in()


func hand_scored(_total: int, _rank: int, cleared: bool) -> void:
	if cleared and not Look.reduce_motion():
		_pop = 0.0


func _process(delta: float) -> void:
	if _pop < 0.0:
		return
	_pop += delta
	if _pop > POP_TIME:
		_pop = -1.0
	_over.queue_redraw()


func _draw_pop() -> void:
	if _pop < 0.0:
		return
	var k: float = _pop / POP_TIME
	var out: float = 1.0 - pow(1.0 - k, 3.0)
	for i: int in SPARKS:
		var a: float = TAU * i / SPARKS
		var reach: Vector2 = Vector2(size.x * 0.46, Look.DIE_SIZE * 1.1) * (0.8 + 0.2 * (i % 3) / 2.0)
		var at: Vector2 = size * 0.5 + Vector2(cos(a), sin(a)) * reach * lerpf(0.5, 1.0, out)
		_over.draw_circle(at, 12.0 * (1.0 - k), Look.CHIPS)
