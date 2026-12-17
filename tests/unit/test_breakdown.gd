extends GutTest

var def: RunDef


func before_all() -> void:
	def = load("res://data/run.tres")


func _faces(f: Array) -> Array[int]:
	var out: Array[int] = []
	out.assign(f)
	return out


func _charm(id: String) -> CharmDef:
	for c: CharmDef in def.charms:
		if c.id == id:
			return c
	return null


func _check(faces: Array[int], charms: Array[CharmDef], ctx: Dictionary) -> Dictionary:
	var s: Dictionary = Breakdown.steps(faces, def, charms, ctx)
	var full: Dictionary = Scorer.score(faces, def, charms, ctx)
	assert_eq(int(s["total"]), int(full["total"]), "total matches the scorer")
	assert_eq(int(s["chips"]), int(full["chips"]))
	assert_almost_eq(float(s["mult"]), float(full["mult"]), 0.001)
	var plain: Dictionary = Scorer.score(faces, def, [] as Array[CharmDef], ctx)
	var chips: int = int(s["base_chips"])
	for d: Dictionary in s["dice"]:
		chips += int(d["chips"])
	assert_eq(chips, int(plain["chips"]), "base plus dice gives the plain chips")
	return s


func test_no_charms() -> void:
	var s: Dictionary = _check(_faces([3, 3, 1, 5, 6]), [] as Array[CharmDef], {})
	assert_eq(s["title"], "Pair")
	assert_eq((s["dice"] as Array).size(), 2)
	assert_eq((s["charms"] as Array).size(), 0)


func test_star_die_counts_star_pips() -> void:
	var s: Dictionary = _check(_faces([Scorer.STAR, 4, 4, 1, 2]), [] as Array[CharmDef], {})
	var star_step: Array = (s["dice"] as Array).filter(func(d: Dictionary) -> bool: return int(d["index"]) == 0)
	assert_eq(int(star_step[0]["chips"]), def.star_pips)


func test_only_charms_that_change_the_score_fire() -> void:
	var charms: Array[CharmDef] = [_charm("pair_pals"), _charm("ladder"), _charm("spare_hand"), _charm("sixth_sense")]
	var s: Dictionary = _check(_faces([6, 6, 1, 3, 4]), charms, {"hand_index": 1, "held": 0})
	var fired: Array = (s["charms"] as Array).map(func(c: Dictionary) -> int: return int(c["index"]))
	assert_eq(fired, [0, 3], "pair pals and sixth sense; ladder and spare hand do nothing on a pair")


func test_times_mult_charm() -> void:
	var charms: Array[CharmDef] = [_charm("opening_act"), _charm("steady_grip")]
	_check(_faces([2, 3, 4, 5, 1]), charms, {"hand_index": 0, "held": 2})
