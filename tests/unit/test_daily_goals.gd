extends GutTest


func test_same_date_same_three_distinct_goals() -> void:
	var a: DailyGoals = DailyGoals.new()
	a.ensure_day("2026-12-19")
	var b: DailyGoals = DailyGoals.new()
	b.ensure_day("2026-12-19")
	assert_eq(a.ids, b.ids)
	assert_eq(a.ids.size(), DailyGoals.COUNT)
	var seen: Dictionary = {}
	for id: String in a.ids:
		seen[id] = true
	assert_eq(seen.size(), DailyGoals.COUNT)


func test_goals_vary_over_a_month() -> void:
	var kinds: Dictionary = {}
	for d: int in range(1, 29):
		var g: DailyGoals = DailyGoals.new()
		g.ensure_day("2027-02-%02d" % d)
		for id: String in g.ids:
			kinds[id] = true
	assert_gt(kinds.size(), 8)


func test_new_day_resets_and_old_goals_vanish() -> void:
	var g: DailyGoals = DailyGoals.new()
	g.ensure_day("2026-12-19")
	g.progress[g.ids[0]] = 5
	assert_true(g.ensure_day("2026-12-20"))
	assert_eq(g.progress.size(), 0)
	assert_false(g.ensure_day("2026-12-20"))


func test_events_count_only_matching_goals() -> void:
	var g: DailyGoals = DailyGoals.new()
	g.day = "x"
	g.ids = ["full_house", "spare_hand", "big_hand"] as Array[String]
	assert_eq(g.on_event("hand", {"rank": Scorer.Rank.PAIR, "total": 50}).size(), 0)
	assert_eq(g.on_event("hand", {"rank": Scorer.Rank.FULL_HOUSE, "total": 320}), ["full_house", "big_hand"] as Array[String])
	assert_eq(g.on_event("table", {"table": 1, "hands_left": 0}).size(), 0)
	assert_eq(g.on_event("table", {"table": 2, "hands_left": 2}), ["spare_hand"] as Array[String])
	assert_true(g.all_done())
	assert_true(g.claim())
	assert_false(g.claim(), "the point is given once")


func test_one_free_swap_a_day_and_never_for_a_done_goal() -> void:
	var g: DailyGoals = DailyGoals.new()
	g.ensure_day("2026-12-19")
	var before: Array[String] = g.ids.duplicate()
	g.progress[g.ids[1]] = 99
	assert_false(g.can_swap(1))
	assert_true(g.swap(0))
	assert_ne(g.ids[0], before[0])
	assert_false(before.has(g.ids[0]))
	assert_false(g.swap(2), "one swap a day")


func test_every_goal_has_text_and_a_known_event() -> void:
	var events: Array[String] = ["hand", "table", "buy_charm", "star_face", "daily_done"]
	for d: Dictionary in DailyGoals.POOL:
		assert_ne(str(Str.GOAL_TEXT.get(str(d["id"]), "")), "", str(d["id"]))
		assert_true(events.has(str(d["event"])), str(d["id"]))
		assert_lte(int(d["need"]), 12, "goals stay small")


func test_round_trip() -> void:
	var g: DailyGoals = DailyGoals.new()
	g.ensure_day("2026-12-19")
	g.swap(0)
	g.on_event("hand", {"rank": 3, "total": 10})
	var h: DailyGoals = DailyGoals.new(g.to_dict())
	assert_eq(h.to_dict(), g.to_dict())
