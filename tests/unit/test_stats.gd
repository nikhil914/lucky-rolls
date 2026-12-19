extends GutTest


func test_hands_tables_and_bests() -> void:
	var s: Stats = Stats.new()
	s.record_hand(Scorer.Rank.FULL_HOUSE, 240, 3, true)
	s.record_hand(Scorer.Rank.PAIR, 40, 0, false)
	assert_eq(s.count("hands"), 2)
	assert_eq(s.count("rank_5"), 1)
	assert_eq(s.count("best_hand"), 240)
	assert_eq(s.count("star_hands"), 1)
	assert_eq(s.count("triple_fires"), 1)
	assert_true(s.record_table(1, 90, 3, 0))
	assert_false(s.record_table(1, 70, 0, 2))
	assert_eq(s.table_best(1), 90)
	assert_eq(s.count("spare_tables"), 1)
	assert_eq(s.count("no_reroll_tables"), 1)
	assert_eq(s.count("furthest"), 1)


func test_runs_history_is_capped_and_newest_first() -> void:
	var s: Stats = Stats.new()
	for k: int in 25:
		s.record_run({"table": k % 8, "won": false, "seed": k, "date": "2026-12-19", "best_hand": k, "charms": []})
	assert_eq(s.history().size(), Stats.HISTORY)
	assert_eq(str((s.history()[0] as Dictionary)["seed"]), "24")
	assert_eq(s.count("runs"), 25)


func test_charm_book_and_favourite() -> void:
	var s: Stats = Stats.new()
	s.see_charm("ladder")
	s.see_charm("pair_pals")
	s.record_run({"table": 3, "charms": ["ladder"]})
	s.record_run({"table": 5, "charms": ["ladder", "pair_pals"]})
	assert_eq(int(s.charm("ladder")["owned"]), 2)
	assert_eq(int(s.charm("ladder")["best"]), 5)
	assert_eq(s.favourite_charm(), "ladder")
	assert_eq(s.count("charms_seen"), 2)


func test_practice_dailies_do_not_count_as_dailies() -> void:
	var s: Stats = Stats.new()
	s.record_run({"table": 2, "daily": true, "practice": true})
	assert_eq(s.count("dailies"), 0)
	s.record_run({"table": 2, "daily": true})
	assert_eq(s.count("dailies"), 1)
	assert_eq(s.count("best_daily"), 2)


func test_days_played_counts_each_date_once() -> void:
	var s: Stats = Stats.new()
	s.mark_day("2026-12-19")
	s.mark_day("2026-12-19")
	s.mark_day("2026-12-20")
	assert_eq(s.count("days"), 2)
