extends GutTest


func test_first_day_starts_at_one() -> void:
	var s: Streak = Streak.new()
	assert_true(bool(s.record("2026-12-19")["counted"]))
	assert_eq(s.current, 1)
	assert_eq(s.best, 1)
	assert_eq(s.total, 1)


func test_next_days_count_up_and_same_day_once() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-20")
	assert_false(bool(s.record("2026-12-20")["counted"]))
	s.record("2026-12-21")
	assert_eq(s.current, 3)
	assert_eq(s.total, 3)


func test_month_and_year_ends_are_one_day() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-31")
	s.record("2027-01-01")
	assert_eq(s.current, 2)
	var t: Streak = Streak.new()
	t.record("2028-02-28")
	t.record("2028-02-29")
	t.record("2028-03-01")
	assert_eq(t.current, 3)


func test_a_missed_day_uses_a_freeze_and_keeps_the_streak() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-20")
	var r: Dictionary = s.record("2026-12-22")
	assert_eq(int(r["froze"]), 1)
	assert_eq(s.current, 3)
	assert_eq(s.freezes, 1)


func test_more_missed_days_than_freezes_restart_but_keep_best_and_total() -> void:
	var s: Streak = Streak.new()
	for d: String in ["2026-12-01", "2026-12-02", "2026-12-03", "2026-12-04"]:
		s.record(d)
	var r: Dictionary = s.record("2026-12-10")
	assert_true(bool(r["restarted"]))
	assert_eq(s.current, 1)
	assert_eq(s.best, 4)
	assert_eq(s.total, 5)
	assert_eq(s.freezes, Streak.MAX_FREEZES)


func test_clock_moved_back_neither_grants_nor_punishes() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-20")
	var r: Dictionary = s.record("2026-12-18")
	assert_false(bool(r["counted"]))
	assert_eq(s.current, 2)
	assert_eq(s.total, 2)
	assert_eq(s.last, "2026-12-20")


func test_time_zone_jump_forward_counts_as_next_day() -> void:
	# Flying east can skip a local date; one skipped date is covered by a freeze.
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-21")
	assert_eq(s.current, 2)


func test_freeze_refills_every_seven_days_up_to_two() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-01")
	s.record("2026-12-03")
	assert_eq(s.freezes, 1)
	for d: int in range(4, 9):
		s.record("2026-12-%02d" % d)
	assert_eq(s.total, 7)
	assert_eq(s.freezes, 2)
	for d: int in range(9, 16):
		s.record("2026-12-%02d" % d)
	assert_eq(s.freezes, 2, "never more than two")


func test_shown_streak_stays_while_freezes_cover_it() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-20")
	assert_eq(s.shown("2026-12-21"), 2)
	assert_eq(s.shown("2026-12-23"), 2)
	assert_eq(s.shown("2026-12-24"), 0)


func test_round_trip() -> void:
	var s: Streak = Streak.new()
	s.record("2026-12-19")
	s.record("2026-12-21")
	var t: Streak = Streak.new(s.to_dict())
	assert_eq(t.to_dict(), s.to_dict())
