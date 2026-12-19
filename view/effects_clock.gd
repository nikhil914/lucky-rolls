class_name EffectsClock
extends RefCounted
## Time for game feel: real time held back by hit stop and stretched by slow motion.
## Stages read their animation time from here, so Engine.time_scale is never touched
## and menus and UI tweens keep running at real speed.

const MAX_STOP: float = 0.12

## Seconds of effect time since the clock started.
var time: float = 0.0
## Reduce motion: hit stop and slow motion do nothing.
var calm: bool = false

var _stop_left: float = 0.0
var _slow_left: float = 0.0
var _slow_factor: float = 1.0


## Freezes effect time for a moment, for big impacts only.
func hit_stop(seconds: float) -> void:
	if calm:
		return
	_stop_left = maxf(_stop_left, clampf(seconds, 0.0, MAX_STOP))


## Runs effect time at `factor` speed for `seconds` of real time.
func slow(factor: float, seconds: float) -> void:
	if calm:
		return
	_slow_factor = clampf(factor, 0.05, 1.0)
	_slow_left = maxf(_slow_left, seconds)


## Advances by real time and returns the effect time that passed.
func advance(real_delta: float) -> float:
	var d: float = maxf(real_delta, 0.0)
	if _stop_left > 0.0:
		var held: float = minf(_stop_left, d)
		_stop_left -= held
		d -= held
	if _slow_left > 0.0 and d > 0.0:
		var slowed: float = minf(_slow_left, d)
		_slow_left -= slowed
		d = slowed * _slow_factor + (d - slowed)
	time += d
	return d


func is_stopped() -> bool:
	return _stop_left > 0.0


## Drops any pending stop or slow motion, for a tap that skips an animation.
func skip() -> void:
	_stop_left = 0.0
	_slow_left = 0.0
