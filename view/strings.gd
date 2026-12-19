class_name Str
extends RefCounted
## Every player-facing line of Lucky Rolls in one place.

const NEW_RUN: String = "New run"
const DAILY_RUN: String = "Daily run"
const HOW_TO_PLAY: String = "How to play"
const CONTINUE: String = "Continue · %s"
const START_OVER_Q: String = "Start a new run?"
const START_OVER_BODY: String = "Your saved run at %s ends."
const START_OVER: String = "Start over"
const KEEP_RUN: String = "Keep my run"
const BEST: String = "Best: %d of %d tables · top hand %d"
const DAILY_BEST: String = "Today's daily: %d of %d tables"
const TABLE_OF: String = "Table %d of %d"
const DAILY_TABLE_OF: String = "Daily · table %d of %d"
const SHOP_TITLE: String = "Charm shop"
const TARGET: String = "Target %d"
const NEXT_TARGET: String = "Next target %d"
const SCORE: String = "Score %d"
const HANDS: String = "hands"
const REROLLS: String = "rerolls"
const COINS: String = "coins"
const REROLL_BTN: String = "Reroll · %d"
const SCORE_BTN: String = "Score hand"
const MORE_TO_CLEAR: String = "%d more to clear the table"
const CLEARS: String = "This hand clears the table"
const LAST_HAND: String = "Last hand. %d more to clear"
const LAST_RESULT: String = "Last hand: %s for %d"
const ALL_HELD: String = "All dice held. Tap one to release it"
const NO_REROLLS: String = "No rerolls left. Score the hand"
const TABLE_CLEARED: String = "Table cleared"
const COINS_EARNED: String = "+%d coins"
const FOR_SALE: String = "Charms for sale"
const YOUR_CHARMS: String = "Your charms %d of %d"
const EXTRAS: String = "Extras"
const BUY: String = "Buy · %d"
const NEED: String = "Need %d"
const SLOTS_FULL: String = "Slots full"
const SELL: String = "Sell %s for %d"
const TAP_TO_SELL: String = "Tap a charm to sell it"
const NEW_CHARMS: String = "New charms · %d"
const STAR_FACE: String = "Star face · %d"
const STAR_FACE_TEXT: String = "Turns your lowest face into a star. A star counts as any number and scores %d."
const STAR_ADDED: String = "Die %d got a star face"
const NEXT_TABLE: String = "Next table · target %d"
const EMPTY_SLOT: String = "Empty charm slot"
const RUN_WON: String = "Run won!"
const RUN_OVER: String = "Run over at table %d"
const CLEARED_OF: String = "%d of %d tables cleared"
const BEST_HAND: String = "Best hand %d"
const CHARMS_HELD: String = "Charms: %s"
const NO_CHARMS: String = "No charms"
const SEED: String = "Seed %d"
const NEW_BEST: String = "New best!"
const MENU: String = "Menu"

const TIP_HOLD: String = "Tap a die to hold it."
const TIP_REROLL: String = "Reroll swaps every die you did not hold."
const TIP_SCORE: String = "Score the hand. Beat the target within %d hands."
const TIP_CLOSE: String = "Got it"

const REDUCE_MOTION: String = "Reduce motion"
const GRAPHICS: String = "Graphics: %s"
const GFX_AUTO: String = "Auto"
const GFX_HIGH: String = "High"
const GFX_BALANCED: String = "Balanced"
const GFX_SAVER: String = "Saver"
const GFX_SIMPLE: String = "Simple board"
const SHAKE: String = "Shake: %s"
const SHAKE_NAMES: Dictionary = {"off": "Off", "low": "Low", "full": "Full"}
const SHOW_TIPS: String = "Show tips again"
const TIPS_RESET: String = "Tips will show on your next roll"

const HELP_TITLE: String = "How to play"
const HELP_INTRO: String = "Roll five dice. Tap dice to hold them and reroll the rest. Score a hand to add to the table. Beat the target before your hands run out."
const HELP_FORMULA: String = "Score = (hand chips + pips of the scoring dice) × mult. Charms add chips, add mult or multiply it."
const HELP_HANDS: String = "Hands"
const HELP_CHARMS: String = "Charms"
const HELP_STAR: String = "Star face"
const HELP_KEYS: String = "Keys: 1 to 5 hold, R reroll, S score, H help, Esc back."
const HELP_ROW: String = "%d chips × %d mult"
const CLOSE: String = "Close"

const DIE_NAMES: Array[String] = ["", "one", "two", "three", "four", "five", "six", "star"]
const DIE_A11Y: String = "Die %d, %s"
const HELD: String = "held"
const HELD_TAG: String = "HELD"
const SCORING: String = "scoring"
const STAR_A11Y: String = "star, counts as any number"


static func charm_short(c: CharmDef) -> String:
	match c.kind:
		CharmDef.Kind.MULT_IF_RANK:
			return "+%d mult" % int(c.value)
		CharmDef.Kind.CHIPS_PER_FACE:
			return "+%d on %ds" % [int(c.value), c.face]
		CharmDef.Kind.XMULT_IF_HAND:
			return "×%s" % num(c.value)
		CharmDef.Kind.CHIPS_PER_EVEN:
			return "+%d on evens" % int(c.value)
		CharmDef.Kind.EXTRA_REROLL:
			return "+%d reroll" % int(c.value)
		CharmDef.Kind.FIRST_HAND_X:
			return "×%s first" % num(c.value)
		CharmDef.Kind.MULT_PER_HELD:
			return "+%d per hold" % int(c.value)
	return c.title


static func num(x: float) -> String:
	return str(int(x)) if is_equal_approx(x, floorf(x)) else ("%.2f" % x).trim_suffix("0")


static func die_a11y(index: int, face: int, held: bool, scoring: bool) -> String:
	var name: String = STAR_A11Y if face == Scorer.STAR else DIE_NAMES[clampi(face, 0, 7)]
	var text: String = DIE_A11Y % [index + 1, name]
	if held:
		text += ", " + HELD
	if scoring:
		text += ", " + SCORING
	return text
