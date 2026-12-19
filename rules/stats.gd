class_name Stats
extends RefCounted
## Local play stats: counters, personal bests, recent runs and the charm book.
## Kept in the save under "stats"; nothing leaves the phone.

const HISTORY: int = 20
const TABLES: int = 8

var data: Dictionary = {}


func _init(d: Dictionary = {}) -> void:
	data = d
	if not data.has("n"):
		data["n"] = {}
	if not data.has("table_best"):
		data["table_best"] = []
	if not data.has("charms"):
		data["charms"] = {}
	if not data.has("history"):
		data["history"] = []


func count(name: String) -> int:
	return int((data["n"] as Dictionary).get(name, 0))


func add(name: String, amount: int = 1) -> void:
	var n: Dictionary = data["n"]
	n[name] = int(n.get(name, 0)) + amount


## Keeps the larger value. Returns true when `value` is a new best.
func best(name: String, value: int) -> bool:
	if value > count(name):
		(data["n"] as Dictionary)[name] = value
		return true
	return false


func counters() -> Dictionary:
	return data["n"]


func record_hand(rank: int, total: int, fired: int, used_star: bool) -> void:
	add("hands")
	add("rank_%d" % rank)
	best("best_hand", total)
	if used_star:
		add("star_hands")
	if fired >= 3:
		add("triple_fires")


## table: the table just beaten, from 1. score: its final table score.
func record_table(table: int, score: int, hands_left: int, rerolls_used: int) -> bool:
	add("tables")
	best("furthest", table)
	if hands_left >= 3:
		add("spare_tables")
	if rerolls_used == 0:
		add("no_reroll_tables")
	var tb: Array = data["table_best"]
	while tb.size() < maxi(table, TABLES):
		tb.append(0)
	var idx: int = table - 1
	if score > int(tb[idx]):
		tb[idx] = score
		return true
	return false


func table_best(table: int) -> int:
	var tb: Array = data["table_best"]
	return int(tb[table - 1]) if table >= 1 and table <= tb.size() else 0


func see_charm(id: String) -> void:
	var book: Dictionary = data["charms"]
	var e: Dictionary = book.get(id, {})
	e["seen"] = int(e.get("seen", 0)) + 1
	book[id] = e
	best("charms_seen", book.size())


func charm(id: String) -> Dictionary:
	return (data["charms"] as Dictionary).get(id, {})


## The charm kept to the end of the most runs, or "".
func favourite_charm() -> String:
	var pick: String = ""
	var most: int = 0
	var book: Dictionary = data["charms"]
	for id: Variant in book:
		var owned: int = int((book[id] as Dictionary).get("owned", 0))
		if owned > most:
			most = owned
			pick = str(id)
	return pick


## Marks a day with play, for days played.
func mark_day(key: String) -> void:
	if str(data.get("last_day", "")) != key:
		data["last_day"] = key
		add("days")


## run: {"table", "won", "daily", "practice", "seed", "date", "best_hand", "charms": [ids]}.
## Returns {"new_table", "new_daily"}.
func record_run(run: Dictionary) -> Dictionary:
	var table: int = int(run.get("table", 0))
	add("runs")
	if bool(run.get("won", false)):
		add("runs_won")
	var out: Dictionary = {"new_table": best("furthest_run", table), "new_daily": false}
	if bool(run.get("daily", false)) and not bool(run.get("practice", false)):
		add("dailies")
		out["new_daily"] = best("best_daily", table)
	var book: Dictionary = data["charms"]
	for id: Variant in run.get("charms", []):
		var e: Dictionary = book.get(str(id), {})
		e["owned"] = int(e.get("owned", 0)) + 1
		e["best"] = maxi(int(e.get("best", 0)), table)
		book[str(id)] = e
	best("charms_seen", book.size())
	var hist: Array = data["history"]
	hist.push_front({
		"date": str(run.get("date", "")), "seed": str(run.get("seed", 0)), "table": table,
		"won": bool(run.get("won", false)), "daily": bool(run.get("daily", false)),
		"hand": int(run.get("best_hand", 0)),
	})
	while hist.size() > HISTORY:
		hist.pop_back()
	return out


func history() -> Array:
	return data["history"]


## Counters from the save, for looks and achievements.
static func counters_in(save_data: Dictionary) -> Dictionary:
	var d: Dictionary = save_data.get("stats", {})
	return d.get("n", {})


static func saved_counters() -> Dictionary:
	return counters_in(Save.data)
