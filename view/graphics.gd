class_name Graphics
extends RefCounted
## The Graphics setting: Auto, High, Balanced, Saver or Simple board (the flat 2D table).

const CHOICES: Array[String] = ["auto", "high", "balanced", "saver", "simple"]
const LEVELS: Array[String] = ["high", "balanced", "saver"]


## The 3D level to draw at now. Auto starts where it settled last time.
static func level() -> String:
	var g: String = Save.graphics()
	if LEVELS.has(g):
		return g
	var auto: String = str(Save.get_value("auto_level", "high"))
	return auto if LEVELS.has(auto) else "high"


static func next_choice(current: String) -> String:
	var k: int = CHOICES.find(current)
	return CHOICES[(k + 1) % CHOICES.size()]


static func label(choice: String) -> String:
	match choice:
		"high":
			return Str.GFX_HIGH
		"balanced":
			return Str.GFX_BALANCED
		"saver":
			return Str.GFX_SAVER
		"simple":
			return Str.GFX_SIMPLE
	return Str.GFX_AUTO
