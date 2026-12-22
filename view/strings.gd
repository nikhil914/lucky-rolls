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
const PRACTICE_TABLE_OF: String = "Daily practice · table %d of %d"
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

const NOTE_GOAL: String = "Goal done: %s"
const NOTE_GOALS_ALL: String = "All three goals done. +1 look point"
const NOTE_LOOK: String = "New look: %s"
const NOTE_AWARD: String = "Award: %s, %s"
const NOTE_FREEZE: String = "Your streak was kept with a freeze"
const NOTE_FREEZES: String = "Your streak was kept with %d freezes"
const TIERS: Array[String] = ["", "bronze", "silver", "gold"]

const WELCOME_BACK: String = "Welcome back. Today's daily and goals are ready."
const DAILY_STREAK_BTN: String = "Daily run · streak %d"
const DAILY_DONE_BTN: String = "Daily run · done today"
const GOALS_BTN: String = "Today's goals · %d of %d"
const LOOKS: String = "Looks"
const STATS: String = "Stats"
const AWARDS: String = "Awards"
const HELP_SHORT: String = "Help"

const DAILY_TITLE: String = "Daily run"
const DAILY_BODY: String = "Everyone gets the same dice today. Your first finish counts; any run after that is practice."
const STREAK_LINE: String = "Streak %d · best %d · %d days played"
const FREEZES_READY: String = "Streak freezes ready: %d of 2. A missed day uses one on its own."
const PLAY_TODAY: String = "Play today's daily"
const PRACTICE_TODAY: String = "Practice today's daily"
const TODAY_RESULT: String = "Today: %d of %d tables"
const PAST_DAILIES: String = "Past dailies, as practice"
const DAY_RESULT: String = "%s · %d of %d"
const DAY_OPEN: String = "%s · not played"
const COPY_RESULT: String = "Copy result"
const COPIED: String = "Copied to the clipboard"
const COPIED_SHORT: String = "Copied"
const PLAY_SHORT: String = "Play"
const USE: String = "Use"
const LOOK_POINTS: String = "Look points: %d"
const SHARE_HEAD: String = "Lucky Rolls daily %s"
const SHARE_TABLES: String = "%d of %d tables"
const SHARE_WON: String = ", run won"
const SHARE_HAND: String = "Best hand %d"

const GOALS_TITLE: String = "Today's goals"
const GOALS_BODY: String = "Finish all three for a look point. New goals come at midnight, and nothing is lost."
const GOAL_PROGRESS: String = "%d of %d"
const GOAL_DONE: String = "Done"
const SWAP: String = "Swap"
const SWAP_USED: String = "You used today's swap"

const LOOKS_TITLE: String = "Looks"
const LOOKS_BODY: String = "Every look is earned by play. Tap one you have to use it."
const IN_USE: String = "In use"
const LOOK_LOCKED: String = "%s · %d of %d"
const SLOT_NAMES: Dictionary = {"dice": "Dice", "pips": "Pips", "felt": "Felt", "rail": "Rail"}
const UNLOCK: Dictionary = {
	"tables": "Beat %d tables", "hands": "Score %d hands", "runs_won": "Win %d runs",
	"dailies": "Finish %d daily runs", "goal_points": "Earn %d look points",
}

const STATS_TITLE: String = "Stats"
const STAT_ROWS: Array[Array] = [
	["Days played", "days"], ["Runs played", "runs"], ["Runs won", "runs_won"],
	["Tables beaten", "tables"], ["Furthest run", "furthest_run"], ["Best hand", "best_hand"],
	["Best daily", "best_daily"], ["Dailies finished", "dailies"], ["Hands scored", "hands"],
	["Look points", "goal_points"],
]
const STREAK_NOW: String = "Daily streak"
const STREAK_BEST: String = "Best streak"
const FAVOURITE: String = "Favourite charm"
const TABLE_BESTS: String = "Best score per table"
const RECENT_RUNS: String = "Recent runs"
const RUN_ROW: String = "%s · %d of %d%s · seed %s"
const RUN_WON_TAG: String = ", won"
const RUN_DAILY_TAG: String = ", daily"
const NO_RUNS: String = "No runs yet"
const CHARM_BOOK: String = "Charm book"
const BOOK_BODY: String = "Every charm you have seen in a shop, and how far it went with you."
const BOOK_UNSEEN: String = "Not seen yet"
const BOOK_ROW: String = "Seen %d · kept %d · best table %d"

const AWARDS_TITLE: String = "Awards · %d of %d"
const AWARD_ROW: String = "%s · %d of %d"
const AWARD_MAX: String = "All tiers done"

const RESULT_NEW_TABLE: String = "New best: %d tables"
const RESULT_NEW_HAND: String = "New best hand: %d"
const RESULT_NEW_DAILY: String = "New best daily: %d tables"
const RESULT_STREAK: String = "Daily streak %d · best %d"
const RESULT_PRACTICE: String = "Practice run. Today's daily result stays as it was."
const RESULT_NEXT_LOOK: String = "Next look: %s"
const RESULT_UNLOCKED: String = "The daily run, goals and looks are open now."

const SIMPLE_OFFER: String = "This phone may run smoother with the simple board."
const USE_SIMPLE: String = "Use simple board"
const KEEP_3D: String = "Keep 3D"
const PERF_LINE: String = "%d fps · %d draws · %d tris"

const GOAL_TEXT: Dictionary = {
	"full_house": "Score a full house",
	"straight": "Score a straight",
	"three_plus": "Score three hands of three of a kind or better",
	"hands_12": "Score 12 hands",
	"big_hand": "Score 300 or more in one hand",
	"two_charms": "Have 2 charms fire on one hand",
	"table_4": "Beat table 4",
	"spare_hand": "Win a table with a hand to spare",
	"tables_5": "Beat 5 tables",
	"no_reroll": "Beat a table without a reroll",
	"buy_2": "Buy 2 charms",
	"star_face": "Add a star face to a die",
	"daily": "Finish today's daily run",
}
## Award id: [title, text with a count, text when the count is one].
const AWARD_TEXT: Dictionary = {
	"hands": ["Hand after hand", "Score %d hands", "Score 1 hands"],
	"tables": ["Table hopper", "Beat %d tables", "Beat 1 tables"],
	"runs_won": ["High roller", "Win %d runs", "Win your first run"],
	"dailies": ["Regular", "Finish %d daily runs", "Finish a daily run"],
	"streak": ["On a roll", "Reach a daily streak of %d", "Reach a daily streak of 1"],
	"full_house": ["Full house", "Score %d full houses", "Score a full house"],
	"small_straight": ["Four in a row", "Score %d small straights", "Score a small straight"],
	"large_straight": ["Five in a row", "Score %d large straights", "Score a large straight"],
	"four_kind": ["Four of a kind", "Score %d fours of a kind", "Score four of a kind"],
	"five_kind": ["Five of a kind", "Score %d fives of a kind", "Score five of a kind"],
	"big_hand": ["Big hand", "Score %d in one hand", "Score 1 in one hand"],
	"star_hands": ["Wild card", "Score %d hands with a star face", "Score a hand with a star face"],
	"stars_bought": ["Stargazer", "Add %d star faces", "Add a star face"],
	"full_rack": ["Full rack", "Hold %d charms at once", "Hold 1 charms at once"],
	"charm_book": ["Collector", "See %d different charms", "See 1 different charms"],
	"triple_fires": ["Charm stack", "Have three charms fire on one hand %d times", "Have three charms fire on one hand"],
	"no_reroll": ["Steady hand", "Beat %d tables without a reroll", "Beat a table without a reroll"],
	"spare": ["Room to spare", "Beat %d tables with 3 hands left", "Beat a table with 3 hands left"],
}
const LOOK_NAMES: Dictionary = {
	"dice_ivory": "Ivory dice",
	"dice_bone": "Bone dice",
	"dice_glass": "Glass dice",
	"dice_maple": "Maple dice",
	"dice_marble": "Marble dice",
	"pips_ink": "Ink pips",
	"pips_ruby": "Ruby pips",
	"pips_bronze": "Bronze pips",
	"felt_green": "Green felt",
	"felt_wine": "Wine felt",
	"felt_midnight": "Midnight felt",
	"rail_oak": "Oak rail",
	"rail_cherry": "Cherry rail",
	"rail_ebony": "Ebony rail",
}
const UNLOCK_ONE: Dictionary = {"runs_won": "Win a run", "dailies": "Finish a daily run", "goal_points": "Earn a look point", "tables": "Beat a table", "hands": "Score a hand"}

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

const PRIVACY: String = "Privacy and credits"
const PRIVACY_TEXT: String = "Lucky Rolls works fully offline. It has no ads, no accounts and no tracking, and it never uses the network. Your progress and settings are saved only on this device."
const PRIVACY_LINK: String = "Open the privacy policy"
const PRIVACY_URL: String = "https://nikhil914.github.io/lucky-rolls/privacy/"
const CREDITS: String = "Credits"
const CREDITS_TEXT: String = "Made with Godot Engine, MIT licence. Font: Fredoka by The Fredoka Project Authors, SIL Open Font License 1.1."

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


static func note_line(n: Dictionary) -> String:
	match str(n.get("kind", "")):
		"goal":
			return NOTE_GOAL % str(GOAL_TEXT.get(str(n["id"]), ""))
		"goals_all":
			return NOTE_GOALS_ALL
		"look":
			return NOTE_LOOK % look_name(str(n["id"]))
		"award":
			return NOTE_AWARD % [award_title(str(n["id"])), TIERS[clampi(int(n["tier"]), 0, 3)]]
		"freeze":
			return NOTE_FREEZE if int(n["days"]) == 1 else NOTE_FREEZES % int(n["days"])
	return ""


static func unlock_text(it: Dictionary) -> String:
	var stat: String = str(it.get("stat", ""))
	var need: int = int(it.get("need", 0))
	if need == 1 and UNLOCK_ONE.has(stat):
		return str(UNLOCK_ONE[stat])
	return str(UNLOCK.get(stat, "%d")) % need


static func look_name(id: String) -> String:
	return str(LOOK_NAMES.get(id, id))


static func award_title(id: String) -> String:
	return str((AWARD_TEXT.get(id, [id, "", ""]) as Array)[0])


## What the award asks for next, in words.
static func award_text(id: String, need: int) -> String:
	var t: Array = AWARD_TEXT.get(id, [id, "%d", "%d"])
	return str(t[2]) if need == 1 else str(t[1]) % need


## The text a player can paste to share a daily: no answer and no link.
static func share_text(key: String, table: int, tables: int, best_hand: int, won: bool) -> String:
	var squares: String = ""
	for k: int in tables:
		squares += "🟩" if k < table else "⬛"
	var line: String = SHARE_TABLES % [table, tables]
	if won:
		line += SHARE_WON
	return "%s\n%s %s\n%s" % [SHARE_HEAD % key, squares, line, SHARE_HAND % best_hand]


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
