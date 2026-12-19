class_name DailyRecord
extends RefCounted
## Scored daily results by date, {"YYYY-MM-DD": {"table", "hand", "won"}}, kept for 60 days.

const KEEP: int = 60


static func trim(all: Dictionary) -> Dictionary:
	var keys: Array = all.keys()
	keys.sort()
	var out: Dictionary = {}
	for k: int in range(maxi(0, keys.size() - KEEP), keys.size()):
		out[keys[k]] = all[keys[k]]
	return out


## The last `n` dates before `today_key`, newest first.
static func past_days(today_key: String, n: int) -> Array[String]:
	var out: Array[String] = []
	var day: int = Streak.day_number(today_key)
	for k: int in range(1, n + 1):
		var d: Dictionary = Time.get_date_dict_from_unix_time((day - k) * 86400 + 43200)
		out.append(Daily.key(d))
	return out

