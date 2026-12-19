class_name QualityWatch
extends RefCounted
## Watches frame times on the play screen and steps the Auto graphics level down when the
## phone struggles: High to Balanced to Saver, never back up in a session. If Saver still
## struggles it asks once to offer the simple board; it never switches to it alone.
## Frame times go into 1 ms buckets over a rolling window, so nothing is allocated per frame.

const LEVELS: Array[String] = ["high", "balanced", "saver"]
const WINDOW: int = 180
const BUCKETS: int = 100
const WARMUP: float = 2.0
const STEP_MS: float = 20.0
const STEP_HOLD: float = 3.0
const OFFER_MS: float = 33.0
const OFFER_HOLD: float = 5.0

var level: String = "high"
## Only Auto steps down; a level the player picked stays as picked.
var auto: bool = true
## The simple board was already offered (or answered), so it is not offered again.
var offered: bool = false

var _ring: PackedInt32Array = PackedInt32Array()
var _counts: PackedInt32Array = PackedInt32Array()
var _next: int = 0
var _filled: int = 0
var _warm: float = 0.0
var _slow_for: float = 0.0
var _offer_for: float = 0.0


func _init(start_level: String = "high", is_auto: bool = true, already_offered: bool = false) -> void:
	level = start_level if LEVELS.has(start_level) else "high"
	auto = is_auto
	offered = already_offered
	_ring.resize(WINDOW)
	_counts.resize(BUCKETS)
	reset()


## Call on every scene change: the first seconds after one are not counted.
func reset() -> void:
	_ring.fill(0)
	_counts.fill(0)
	_next = 0
	_filled = 0
	_warm = 0.0
	_slow_for = 0.0
	_offer_for = 0.0


## Records one frame. Returns "step" when the level just went down, "offer" when the
## simple board should be offered, else "".
func record(frame_ms: float) -> String:
	var dt: float = frame_ms / 1000.0
	_warm += dt
	if _warm < WARMUP:
		return ""
	var b: int = clampi(int(frame_ms), 0, BUCKETS - 1)
	if _filled == WINDOW:
		_counts[_ring[_next]] -= 1
	else:
		_filled += 1
	_ring[_next] = b
	_counts[b] += 1
	_next = (_next + 1) % WINDOW
	if _filled < 60:
		return ""
	var p90: float = percentile(0.9)
	if auto and level != "saver":
		_slow_for = _slow_for + dt if p90 > STEP_MS else 0.0
		if _slow_for >= STEP_HOLD:
			level = LEVELS[LEVELS.find(level) + 1]
			reset()
			return "step"
	if level == "saver" and not offered:
		_offer_for = _offer_for + dt if p90 > OFFER_MS else 0.0
		if _offer_for >= OFFER_HOLD:
			offered = true
			return "offer"
	return ""


## Frame time in ms at the given share of the window (0.9 for P90).
func percentile(share: float) -> float:
	if _filled == 0:
		return 0.0
	var want: int = int(ceil(_filled * share))
	var seen: int = 0
	for b: int in BUCKETS:
		seen += _counts[b]
		if seen >= want:
			return float(b) + 0.5
	return float(BUCKETS)
