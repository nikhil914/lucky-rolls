class_name Looks
extends RefCounted
## Cosmetic table styles: dice, pips, felt and rail. Every look is earned by play and says
## exactly how; none is bought or dropped at random. Unlocks are worked out from the
## player's stats each time, so nothing can be lost.

const SLOTS: Array[String] = ["dice", "pips", "felt", "rail"]

## stat: the Stats counter that unlocks it ("" = owned from the start). need: how many.
const ITEMS: Array[Dictionary] = [
	{"id": "dice_ivory", "slot": "dice", "name": "Ivory dice", "color": "#f4f1ea", "grain": 0.0, "stat": "", "need": 0},
	{"id": "dice_bone", "slot": "dice", "name": "Bone dice", "color": "#e9dcc0", "grain": 0.07, "stat": "tables", "need": 5},
	{"id": "dice_glass", "slot": "dice", "name": "Glass dice", "color": "#cfe9f3", "grain": 0.0, "stat": "goal_points", "need": 5, "gloss": true},
	{"id": "dice_maple", "slot": "dice", "name": "Maple dice", "color": "#ecca8e", "grain": 0.12, "stat": "tables", "need": 25},
	{"id": "dice_marble", "slot": "dice", "name": "Marble dice", "color": "#ebeae6", "grain": 0.2, "stat": "runs_won", "need": 1, "gloss": true},
	{"id": "pips_ink", "slot": "pips", "name": "Ink pips", "color": "#2b2d3a", "stat": "", "need": 0},
	{"id": "pips_ruby", "slot": "pips", "name": "Ruby pips", "color": "#8e1b2a", "stat": "hands", "need": 50},
	{"id": "pips_bronze", "slot": "pips", "name": "Bronze pips", "color": "#5a3c10", "stat": "goal_points", "need": 15},
	{"id": "felt_green", "slot": "felt", "name": "Green felt", "color": "#1f4a42", "stat": "", "need": 0},
	{"id": "felt_wine", "slot": "felt", "name": "Wine felt", "color": "#5a2232", "stat": "dailies", "need": 3},
	{"id": "felt_midnight", "slot": "felt", "name": "Midnight felt", "color": "#1d2a52", "stat": "runs_won", "need": 3},
	{"id": "rail_oak", "slot": "rail", "name": "Oak rail", "color": "#8f5f33", "stat": "", "need": 0},
	{"id": "rail_cherry", "slot": "rail", "name": "Cherry rail", "color": "#7e3424", "stat": "goal_points", "need": 3},
	{"id": "rail_ebony", "slot": "rail", "name": "Ebony rail", "color": "#4a362b", "stat": "tables", "need": 60},
]


static func item(id: String) -> Dictionary:
	for it: Dictionary in ITEMS:
		if str(it["id"]) == id:
			return it
	return {}


static func in_slot(slot: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for it: Dictionary in ITEMS:
		if str(it["slot"]) == slot:
			out.append(it)
	return out


static func is_starter(it: Dictionary) -> bool:
	return str(it.get("stat", "")) == ""


## counters: Stats counters, for example {"tables": 12, "runs_won": 1}.
static func is_unlocked(id: String, counters: Dictionary) -> bool:
	var it: Dictionary = item(id)
	if it.is_empty():
		return false
	return is_starter(it) or int(counters.get(str(it["stat"]), 0)) >= int(it["need"])


static func progress(id: String, counters: Dictionary) -> float:
	var it: Dictionary = item(id)
	if it.is_empty() or is_starter(it):
		return 1.0
	return clampf(float(counters.get(str(it["stat"]), 0)) / float(it["need"]), 0.0, 1.0)


## Ids of the looks unlocked with these counters, starters left out.
static func earned(counters: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for it: Dictionary in ITEMS:
		if not is_starter(it) and is_unlocked(str(it["id"]), counters):
			out.append(str(it["id"]))
	return out


## The locked look closest to unlocking, or {} when all are earned.
static func next_unlock(counters: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_k: float = -1.0
	for it: Dictionary in ITEMS:
		var id: String = str(it["id"])
		if is_unlocked(id, counters):
			continue
		var k: float = progress(id, counters)
		if k > best_k:
			best_k = k
			best = it
	return best


static func default_equipped() -> Dictionary:
	return {"dice": "dice_ivory", "pips": "pips_ink", "felt": "felt_green", "rail": "rail_oak"}


## Keeps only equipped looks that exist, are in the right slot and are unlocked.
static func sanitize(equipped: Dictionary, counters: Dictionary) -> Dictionary:
	var out: Dictionary = default_equipped()
	for slot: String in SLOTS:
		var id: String = str(equipped.get(slot, ""))
		var it: Dictionary = item(id)
		if not it.is_empty() and str(it["slot"]) == slot and is_unlocked(id, counters):
			out[slot] = id
	return out


## The colours a drawer needs: dice, pips, felt, rail as Colors, plus grain and gloss.
static func style(equipped: Dictionary) -> Dictionary:
	var dice: Dictionary = item(str(equipped.get("dice", "dice_ivory")))
	if dice.is_empty():
		dice = item("dice_ivory")
	var out: Dictionary = {
		"dice": Color(str(dice["color"])),
		"grain": float(dice.get("grain", 0.0)),
		"gloss": bool(dice.get("gloss", false)),
	}
	for slot: String in ["pips", "felt", "rail"]:
		var it: Dictionary = item(str(equipped.get(slot, "")))
		if it.is_empty():
			it = item(str(default_equipped()[slot]))
		out[slot] = Color(str(it["color"]))
	return out
