class_name DiceStage
extends Control
## What the table needs from any dice drawer: faces, rolls, holds, bumps and tap areas.
## The view owns the rules and calls these; the drawer only animates toward what it is told.

signal tapped(index: int)
signal landed(index: int)

## Marks held dice.
var accent: Color = Look.HOLD
var count: int = RunState.DICE


func show_face(_i: int, _f: int, _held: bool, _scoring: bool, _tumble: bool = false, _delay: float = 0.0) -> void:
	pass


## The six faces of die i, so a drawer can paint the sides it shows.
func set_die_faces(_i: int, _faces: PackedInt32Array) -> void:
	pass


func is_tumbling(_i: int) -> bool:
	return false


func any_tumbling() -> bool:
	for i: int in count:
		if is_tumbling(i):
			return true
	return false


func is_busy() -> bool:
	return any_tumbling()


## Ends every roll and slide now, landing each die on its face. A tap during a roll does
## this, so input is never blocked by an animation.
func finish_motion() -> void:
	pass


func face_of(_i: int) -> int:
	return 1


## A short hop with a floating label, used while a score counts up.
func bump(_i: int, _text: String) -> void:
	pass


## The dice that make the hand, once per scored hand, before they count one by one.
func score_started(_indices: Array[int]) -> void:
	pass


## The last hand of a table is up: a calm cue, no motion of its own.
func set_final_hand(_on: bool) -> void:
	pass


func set_disabled(_on: bool) -> void:
	pass


## Screen rect of die i in this stage's local coordinates, for taps and screen readers.
func die_rect(_i: int) -> Rect2:
	return Rect2()


## The die under a local point, or -1.
func die_at(pos: Vector2) -> int:
	for i: int in count:
		if die_rect(i).has_point(pos):
			return i
	return -1


func focus_die(_i: int) -> void:
	pass


func set_charms(_charms: Array[CharmDef]) -> void:
	pass


func charm_fired(_slot: int) -> void:
	pass


## Called once the total of a hand is shown. cleared: the hand beat the table's target.
func hand_scored(_total: int, _rank: int, _cleared: bool) -> void:
	pass


## Soft pulse on the dice while the first tip asks the player to tap one.
func set_hint(_on: bool) -> void:
	pass
