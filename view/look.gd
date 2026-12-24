class_name Look
extends RefCounted
## Design tokens for Lucky Rolls: colours, type sizes, motion.

const FELT: Color = Color("#1d3a37")
const FELT_EDGE: Color = Color("#14292a")
const FELT_LINE: Color = Color("#2b5550")
const IVORY: Color = Color("#f4f1ea")
## The lower lip of an ivory die and the edge of its pips.
const IVORY_SHADE: Color = Color("#c9bfa9")
const PIP: Color = Color("#2b2d3a")
const CHIPS: Color = Color(1.0, 0.8, 0.3)
const MULT: Color = Color("#b07cf0")
const XMULT: Color = Color("#ff8a65")
const REROLL: Color = Color("#4fd1c5")
## The ring, bezel and tag of a held die. Teal like the rerolls it is kept out of, and the
## one role colour no felt, rail or die shares.
const HOLD: Color = REROLL

const TITLE: int = 72
const HEADING: int = 56
const BODY: int = 46
const LABEL: int = 40
const CAPTION: int = 36

const FAST: float = 0.12
const BASE: float = 0.22
const SLOW: float = 0.4

const DIE_SIZE: float = 176.0
const TILE_H: float = 200.0
## Rising major pentatonic, used for the steps of a score.
const STEPS: Array[float] = [1.0, 1.125, 1.25, 1.5, 1.6667, 2.0, 2.25, 2.5, 3.0, 3.3333, 4.0]


static func reduce_motion() -> bool:
	return Save.reduce_motion()


## Scales a duration to zero when reduce motion is on.
static func dur(seconds: float) -> float:
	return 0.0 if reduce_motion() else seconds


static func step_pitch(k: int) -> float:
	return STEPS[clampi(k, 0, STEPS.size() - 1)]


## WCAG contrast ratio between two colours.
static func contrast(a: Color, b: Color) -> float:
	var la: float = _lum(a)
	var lb: float = _lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _lum(c: Color) -> float:
	var ch: Array[float] = []
	for v: float in [c.r, c.g, c.b]:
		ch.append(v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * ch[0] + 0.7152 * ch[1] + 0.0722 * ch[2]


static func role_color(kind: CharmDef.Kind) -> Color:
	match kind:
		CharmDef.Kind.CHIPS_PER_FACE, CharmDef.Kind.CHIPS_PER_EVEN:
			return CHIPS
		CharmDef.Kind.XMULT_IF_HAND, CharmDef.Kind.FIRST_HAND_X:
			return XMULT
		CharmDef.Kind.EXTRA_REROLL:
			return REROLL
	return MULT


static func role_icon(kind: CharmDef.Kind) -> String:
	match kind:
		CharmDef.Kind.CHIPS_PER_FACE, CharmDef.Kind.CHIPS_PER_EVEN:
			return "coin"
		CharmDef.Kind.XMULT_IF_HAND, CharmDef.Kind.FIRST_HAND_X:
			return "times"
		CharmDef.Kind.EXTRA_REROLL:
			return "loop"
	return "plus"
