class_name Streak
extends RefCounted
## A forgiving daily streak: days with a finished daily run, in a row.
## Up to two freezes cover missed days on their own, one comes back every 7 days played,
## and the best streak and total days stay however the current streak goes.

const MAX_FREEZES: int = 2
const REFILL_DAYS: int = 7

var last: String = ""
var current: int = 0
var best: int = 0
var total: int = 0
var freezes: int = MAX_FREEZES
var since_refill: int = 0


func _init(d: Dictionary = {}) -> void:
	last = str(d.get("last", ""))
	current = int(d.get("current", 0))
	best = int(d.get("best", 0))
	total = int(d.get("total", 0))
	freezes = clampi(int(d.get("freezes", MAX_FREEZES)), 0, MAX_FREEZES)
	since_refill = int(d.get("since_refill", 0))


func to_dict() -> Dictionary:
	return {"last": last, "current": current, "best": best, "total": total, "freezes": freezes, "since_refill": since_refill}


## Days since 1970 for a "YYYY-MM-DD" key, or -1 when the key does not parse.
static func day_number(key: String) -> int:
	var p: PackedStringArray = key.split("-")
	if p.size() != 3:
		return -1
	var t: int = Time.get_unix_time_from_datetime_dict({
		"year": int(p[0]), "month": int(p[1]), "day": int(p[2]), "hour": 12, "minute": 0, "second": 0,
	})
	return int(floor(t / 86400.0))


## Counts a finished daily on `key`. A second finish the same day, or a date before the last
## one (a clock moved back), changes nothing.
## Returns {"counted": bool, "froze": days covered by freezes, "restarted": bool}.
func record(key: String) -> Dictionary:
	var out: Dictionary = {"counted": false, "froze": 0, "restarted": false}
	var today: int = day_number(key)
	if today < 0:
		return out
	if last == "":
		current = 1
	else:
		var gap: int = today - day_number(last)
		if gap <= 0:
			return out
		if gap == 1:
			current += 1
		else:
			var missed: int = gap - 1
			if missed <= freezes:
				freezes -= missed
				current += 1
				out["froze"] = missed
			else:
				current = 1
				out["restarted"] = true
	out["counted"] = true
	last = key
	total += 1
	best = maxi(best, current)
	since_refill += 1
	if since_refill >= REFILL_DAYS:
		since_refill = 0
		freezes = mini(MAX_FREEZES, freezes + 1)
	return out


## The streak to show on `key` before today's daily is done: it stays while freezes can
## still cover the days missed, and reads 0 once they cannot.
func shown(key: String) -> int:
	if last == "":
		return 0
	var gap: int = day_number(key) - day_number(last)
	if gap <= 1:
		return current
	return current if gap - 1 <= freezes else 0


func done_on(key: String) -> bool:
	return last == key
