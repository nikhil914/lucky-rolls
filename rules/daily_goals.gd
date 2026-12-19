class_name DailyGoals
extends RefCounted
## Three small play goals a day, picked from the date, with one free swap.
## Finishing all three gives one look point. Unfinished goals simply end at midnight.

const COUNT: int = 3
## event: what moves it. Optional filters: ranks, min_total, min_fired, min_table,
## min_hands_left, max_rerolls. need: how many matching events.
const POOL: Array[Dictionary] = [
	{"id": "full_house", "event": "hand", "ranks": [5], "need": 1},
	{"id": "straight", "event": "hand", "ranks": [4, 6], "need": 1},
	{"id": "three_plus", "event": "hand", "ranks": [3, 4, 5, 6, 7, 8], "need": 3},
	{"id": "hands_12", "event": "hand", "need": 12},
	{"id": "big_hand", "event": "hand", "min_total": 300, "need": 1},
	{"id": "two_charms", "event": "hand", "min_fired": 2, "need": 1},
	{"id": "table_4", "event": "table", "min_table": 4, "need": 1},
	{"id": "spare_hand", "event": "table", "min_hands_left": 1, "need": 1},
	{"id": "tables_5", "event": "table", "need": 5},
	{"id": "no_reroll", "event": "table", "max_rerolls": 0, "need": 1},
	{"id": "buy_2", "event": "buy_charm", "need": 2},
	{"id": "star_face", "event": "star_face", "need": 1},
	{"id": "daily", "event": "daily_done", "need": 1},
]

var day: String = ""
var ids: Array[String] = []
var progress: Dictionary = {}
var swapped: bool = false
var rewarded: bool = false


func _init(d: Dictionary = {}) -> void:
	day = str(d.get("day", ""))
	for id: Variant in d.get("ids", []):
		if not def(str(id)).is_empty():
			ids.append(str(id))
	progress = (d.get("progress", {}) as Dictionary).duplicate()
	swapped = bool(d.get("swapped", false))
	rewarded = bool(d.get("rewarded", false))


func to_dict() -> Dictionary:
	return {"day": day, "ids": ids.duplicate(), "progress": progress.duplicate(), "swapped": swapped, "rewarded": rewarded}


static func def(id: String) -> Dictionary:
	for g: Dictionary in POOL:
		if str(g["id"]) == id:
			return g
	return {}


## The pool in an order fixed by the date: the first three are the day's goals and the
## rest are what a swap brings in, in turn.
static func order_for(key: String) -> Array[String]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(hash("lucky-rolls-goals-" + key))
	var left: Array[String] = []
	for g: Dictionary in POOL:
		left.append(str(g["id"]))
	var out: Array[String] = []
	while not left.is_empty():
		out.append(left.pop_at(rng.randi_range(0, left.size() - 1)))
	return out


## Starts the day's goals when the date changed. Returns true when it did.
func ensure_day(key: String) -> bool:
	if day == key and ids.size() == COUNT:
		return false
	day = key
	ids = order_for(key).slice(0, COUNT)
	progress = {}
	swapped = false
	rewarded = false
	return true


func can_swap(index: int) -> bool:
	return not swapped and index >= 0 and index < ids.size() and not is_done(ids[index])


## Swaps one unfinished goal for the next one in the day's order. Once a day.
func swap(index: int) -> bool:
	if not can_swap(index):
		return false
	for id: String in order_for(day):
		if not ids.has(id):
			ids[index] = id
			progress.erase(id)
			swapped = true
			return true
	return false


func count_of(id: String) -> int:
	return int(progress.get(id, 0))


func is_done(id: String) -> bool:
	var g: Dictionary = def(id)
	return not g.is_empty() and count_of(id) >= int(g["need"])


func done_count() -> int:
	var n: int = 0
	for id: String in ids:
		if is_done(id):
			n += 1
	return n


func all_done() -> bool:
	return ids.size() == COUNT and done_count() == COUNT


## Moves the goals that match. data: rank, total, fired, table, hands_left, rerolls.
## Returns the ids finished by this event.
func on_event(event: String, data: Dictionary = {}) -> Array[String]:
	var finished: Array[String] = []
	for id: String in ids:
		var g: Dictionary = def(id)
		if str(g["event"]) != event or is_done(id) or not _matches(g, data):
			continue
		progress[id] = count_of(id) + 1
		if is_done(id):
			finished.append(id)
	return finished


static func _matches(g: Dictionary, data: Dictionary) -> bool:
	if g.has("ranks") and not (g["ranks"] as Array).has(int(data.get("rank", -1))):
		return false
	if g.has("min_total") and int(data.get("total", 0)) < int(g["min_total"]):
		return false
	if g.has("min_fired") and int(data.get("fired", 0)) < int(g["min_fired"]):
		return false
	if g.has("min_table") and int(data.get("table", 0)) < int(g["min_table"]):
		return false
	if g.has("min_hands_left") and int(data.get("hands_left", 0)) < int(g["min_hands_left"]):
		return false
	if g.has("max_rerolls") and int(data.get("rerolls", 99)) > int(g["max_rerolls"]):
		return false
	return true


## True once, when all three are done: the caller gives the look point.
func claim() -> bool:
	if rewarded or not all_done():
		return false
	rewarded = true
	return true
