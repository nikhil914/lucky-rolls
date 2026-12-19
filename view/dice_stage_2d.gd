class_name DiceStage2D
extends DiceStage
## The flat dice of 1.1.0: a centred row of drawn dice. Used by the Simple board setting.

var _row: HBoxContainer
var _dice: Array[DieView] = []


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
