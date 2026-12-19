class_name Shake
extends RefCounted
## Trauma camera shake, scaled for a puzzle table: each event adds trauma, trauma fades
## at a steady rate, and the shake is trauma squared, so small events barely move.

const DECAY: float = 0.5
const MAX_OFFSET: float = 0.06
const MAX_ROLL: float = 1.5

var trauma: float = 0.0
## 0 off, 0.5 low, 1 full. Reduce motion sets it to 0.
var strength: float = 1.0

var _t: float = 0.0


func add(amount: float) -> void:
	if strength <= 0.0:
		return
	trauma = clampf(trauma + amount, 0.0, 1.0)


func advance(delta: float) -> void:
	_t += delta
	trauma = maxf(0.0, trauma - DECAY * delta)


func amount() -> float:
	return trauma * trauma * strength


## Smooth offset in board units.
func offset() -> Vector2:
	var a: float = amount()
	return Vector2(_wave(_t, 1.0), _wave(_t, 2.3)) * MAX_OFFSET * a


## Roll in degrees.
func roll() -> float:
	return _wave(_t, 3.7) * MAX_ROLL * amount()


## Smooth noise in -1..1 from a few out-of-step sines.
static func _wave(t: float, seed_value: float) -> float:
	return (sin(t * 23.0 + seed_value) * 0.5 + sin(t * 37.0 + seed_value * 2.1) * 0.3 + sin(t * 53.0 + seed_value * 3.3) * 0.2)
