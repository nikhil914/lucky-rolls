class_name Achievements
extends RefCounted
## Local awards, each with up to three tiers read from a Stats counter. None are for
## opening the app or for time spent; all come from play.

const LIST: Array[Dictionary] = [
	{"id": "hands", "stat": "hands", "tiers": [10, 50, 200]},
	{"id": "tables", "stat": "tables", "tiers": [5, 25, 100]},
	{"id": "runs_won", "stat": "runs_won", "tiers": [1, 5, 20]},
	{"id": "dailies", "stat": "dailies", "tiers": [1, 7, 30]},
	{"id": "streak", "stat": "best_streak", "tiers": [3, 7, 30]},
	{"id": "full_house", "stat": "rank_5", "tiers": [1, 10, 30]},
	{"id": "small_straight", "stat": "rank_4", "tiers": [1, 10, 30]},
	{"id": "large_straight", "stat": "rank_6", "tiers": [1, 10, 30]},
	{"id": "four_kind", "stat": "rank_7", "tiers": [1, 5, 20]},
	{"id": "five_kind", "stat": "rank_8", "tiers": [1, 3, 10]},
	{"id": "big_hand", "stat": "best_hand", "tiers": [500, 1000, 2500]},
	{"id": "star_hands", "stat": "star_hands", "tiers": [1, 10, 40]},
	{"id": "stars_bought", "stat": "stars_bought", "tiers": [1, 5, 15]},
	{"id": "full_rack", "stat": "full_rack", "tiers": [5]},
	{"id": "charm_book", "stat": "charms_seen", "tiers": [6, 12]},
	{"id": "triple_fires", "stat": "triple_fires", "tiers": [1, 5, 15]},
	{"id": "no_reroll", "stat": "no_reroll_tables", "tiers": [1, 5, 15]},
	{"id": "spare", "stat": "spare_tables", "tiers": [1, 5, 15]},
]


static func find(id: String) -> Dictionary:
	for a: Dictionary in LIST:
		if str(a["id"]) == id:
			return a
	return {}


## Tiers reached, 0 to the number of tiers.
static func tier(a: Dictionary, counters: Dictionary) -> int:
	var v: int = int(counters.get(str(a["stat"]), 0))
	var t: int = 0
	for need: Variant in a["tiers"]:
		if v >= int(need):
			t += 1
	return t


## The next goal for an award, or the last tier once all are reached.
static func next_need(a: Dictionary, counters: Dictionary) -> int:
	var tiers: Array = a["tiers"]
	return int(tiers[mini(tier(a, counters), tiers.size() - 1)])


## Awards that moved up a tier between two sets of counters: [{"id", "tier"}].
static func newly(before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for a: Dictionary in LIST:
		var t: int = tier(a, after)
		if t > tier(a, before):
			out.append({"id": str(a["id"]), "tier": t})
	return out


static func earned_tiers(counters: Dictionary) -> int:
	var n: int = 0
	for a: Dictionary in LIST:
		n += tier(a, counters)
	return n


static func total_tiers() -> int:
	var n: int = 0
	for a: Dictionary in LIST:
		n += (a["tiers"] as Array).size()
	return n
