class_name Daily
extends RefCounted
## One shared run per calendar day.


## date: {"year", "month", "day"} as from Time.get_date_dict_from_system().
static func key(date: Dictionary) -> String:
	return "%04d-%02d-%02d" % [int(date["year"]), int(date["month"]), int(date["day"])]


static func seed_for(date: Dictionary) -> int:
	return absi(hash("lucky-rolls-daily-" + key(date))) % 1000000007


static func today() -> Dictionary:
	return Time.get_date_dict_from_system()
