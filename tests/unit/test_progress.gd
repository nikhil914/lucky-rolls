extends GutTest


func _fresh() -> Dictionary:
	return {"version": 1, "stars": {}, "sound": true, "haptics": true}


func test_v110_save_keeps_its_bests_and_gets_defaults() -> void:
	var save: Dictionary = _fresh()
	save.merge({"best_table": 4, "best_hand": 412, "tip_step": 3, "daily": {"2026-12-18": {"table": 2, "hand": 90}}})
	var p: Progress = Progress.new(save, "2026-12-19")
	assert_eq(p.stats.count("furthest_run"), 4)
	assert_eq(p.stats.count("best_hand"), 412)
	assert_eq(p.streak.current, 0)
	assert_eq(p.goals.ids.size(), DailyGoals.COUNT)
	p.write(save)
	assert_eq(int(save["best_table"]), 4, "old keys untouched")
	assert_true(save.has("daily"))
	assert_true(save.has("streak") and save.has("goals") and save.has("stats"))


func test_goal_done_note_and_point_when_all_three_finish() -> void:
	var save: Dictionary = _fresh()
	var p: Progress = Progress.new(save, "2026-12-19")
	p.goals.ids = ["full_house", "buy_2", "star_face"] as Array[String]
	p.hand(Scorer.Rank.FULL_HOUSE, 200, 0, false)
	p.bought_charm(1)
	p.bought_charm(2)
	p.star_face()
	var kinds: Array[String] = []
	for n: Dictionary in p.take_notes():
		kinds.append(str(n["kind"]))
	assert_eq(kinds.count("goal"), 3)
	assert_true(kinds.has("goals_all"))
	assert_eq(p.stats.count("goal_points"), 1)
	assert_eq(p.take_notes().size(), 0)


func test_scored_daily_counts_for_streak_practice_does_not() -> void:
	var save: Dictionary = _fresh()
	var p: Progress = Progress.new(save, "2026-12-19")
	var r: Dictionary = p.run_finished({"table": 3, "daily": true, "practice": true, "date": "2026-12-19"})
	assert_false(r.has("streak"))
	assert_eq(p.streak.total, 0)
	r = p.run_finished({"table": 3, "daily": true, "date": "2026-12-19"})
	assert_true(bool((r["streak"] as Dictionary)["counted"]))
	assert_eq(p.streak.current, 1)
	assert_eq(p.stats.count("best_streak"), 1)


func test_new_look_and_award_notes() -> void:
	var save: Dictionary = _fresh()
	save["stats"] = {"n": {"tables": 4, "hands": 9}}
	var p: Progress = Progress.new(save, "2026-12-19")
	p.take_notes()
	p.table_beaten(1, 80, 0, 1)
	p.hand(Scorer.Rank.PAIR, 30, 0, false)
	var notes: Array[Dictionary] = p.take_notes()
	var looks: Array[String] = []
	var awards: Array[String] = []
	for n: Dictionary in notes:
		if n["kind"] == "look":
			looks.append(str(n["id"]))
		if n["kind"] == "award":
			awards.append(str(n["id"]))
	assert_true(looks.has("dice_bone"))
	assert_true(awards.has("tables") and awards.has("hands"))
