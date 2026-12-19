class_name Progress
extends RefCounted
## Keeps the books for everything outside one run: stats, the daily streak, the daily goals,
## looks and awards. The table reports what happened; this records it and collects short
## notes worth telling the player, such as a finished goal or a new look.
## Notes: {"kind": "goal", "id"}, {"kind": "goals_all"}, {"kind": "look", "id"},
## {"kind": "award", "id", "tier"}, {"kind": "freeze", "days"}.

var stats: Stats
var streak: Streak
var goals: DailyGoals
var today: String
var notes: Array[Dictionary] = []

var _before: Dictionary = {}


func _init(save_data: Dictionary, today_key: String) -> void:
	today = today_key
	stats = Stats.new((save_data.get("stats", {}) as Dictionary).duplicate(true))
	# Saves from 1.1 only had the two bests; carry them over so nothing starts from zero.
	stats.best("furthest_run", int(save_data.get("best_table", 0)))
	stats.best("best_hand", int(save_data.get("best_hand", 0)))
	streak = Streak.new(save_data.get("streak", {}))
	goals = DailyGoals.new(save_data.get("goals", {}))
	goals.ensure_day(today)
	stats.best("best_streak", streak.best)


static func live() -> Progress:
	return Progress.new(Save.data, Daily.key(Daily.today()))


func write(save_data: Dictionary) -> void:
	save_data["stats"] = stats.data
	save_data["streak"] = streak.to_dict()
	save_data["goals"] = goals.to_dict()


func store() -> void:
	write(Save.data)
	Save.flush()


func hand(rank: int, total: int, fired: int, used_star: bool) -> void:
	_begin()
	stats.record_hand(rank, total, fired, used_star)
	_goals("hand", {"rank": rank, "total": total, "fired": fired})
	_end()


## table: the table just beaten, from 1. Returns true for a new best score on that table.
func table_beaten(table: int, score: int, hands_left: int, rerolls_used: int) -> bool:
	_begin()
	var new_best: bool = stats.record_table(table, score, hands_left, rerolls_used)
	_goals("table", {"table": table, "hands_left": hands_left, "rerolls": rerolls_used})
	_end()
	return new_best


func bought_charm(held: int) -> void:
	_begin()
	stats.best("full_rack", held)
	_goals("buy_charm")
	_end()


func star_face() -> void:
	_begin()
	stats.add("stars_bought")
	_goals("star_face")
	_end()


func saw_charms(ids: Array[String]) -> void:
	_begin()
	for id: String in ids:
		stats.see_charm(id)
	_end()


## run: as Stats.record_run takes it. Returns its result plus "streak" for a scored daily.
func run_finished(run: Dictionary) -> Dictionary:
	_begin()
	stats.mark_day(today)
	var out: Dictionary = stats.record_run(run)
	if bool(run.get("daily", false)) and not bool(run.get("practice", false)):
		var s: Dictionary = streak.record(str(run.get("date", today)))
		out["streak"] = s
		stats.best("best_streak", streak.best)
		if int(s["froze"]) > 0:
			notes.append({"kind": "freeze", "days": int(s["froze"])})
		if str(run.get("date", "")) == today:
			_goals("daily_done")
	_end()
	return out


func take_notes() -> Array[Dictionary]:
	var out: Array[Dictionary] = notes
	notes = []
	return out


func _goals(event: String, data: Dictionary = {}) -> void:
	goals.ensure_day(today)
	for id: String in goals.on_event(event, data):
		notes.append({"kind": "goal", "id": id})
	if goals.claim():
		stats.add("goal_points")
		notes.append({"kind": "goals_all"})


func _begin() -> void:
	_before = stats.counters().duplicate()


func _end() -> void:
	var after: Dictionary = stats.counters()
	var had: Array[String] = Looks.earned(_before)
	for id: String in Looks.earned(after):
		if not had.has(id):
			notes.append({"kind": "look", "id": id})
	for a: Dictionary in Achievements.newly(_before, after):
		notes.append({"kind": "award", "id": a["id"], "tier": a["tier"]})
