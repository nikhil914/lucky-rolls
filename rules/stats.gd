class_name Stats
extends RefCounted
## Local play stats: counters, personal bests and the charm book. Nothing leaves the phone.

var data: Dictionary = {}


func _init(d: Dictionary = {}) -> void:
	data = d
	if not data.has("n"):
		data["n"] = {}


func count(name: String) -> int:
	return int((data["n"] as Dictionary).get(name, 0))


func add(name: String, amount: int = 1) -> void:
	var n: Dictionary = data["n"]
	n[name] = int(n.get(name, 0)) + amount


## Counters from the save, for looks and achievements.
static func counters() -> Dictionary:
	var d: Dictionary = Save.get_value("stats", {})
	return d.get("n", {})
