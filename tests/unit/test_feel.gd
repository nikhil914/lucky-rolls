extends GutTest


func test_hit_stop_holds_effect_time_then_releases() -> void:
	var c: EffectsClock = EffectsClock.new()
	c.hit_stop(0.08)
	assert_almost_eq(c.advance(0.05), 0.0, 0.0001)
	assert_true(c.is_stopped())
	assert_almost_eq(c.advance(0.05), 0.02, 0.0001)
	assert_almost_eq(c.advance(0.05), 0.05, 0.0001)


func test_hit_stop_is_capped_and_slow_motion_scales() -> void:
	var c: EffectsClock = EffectsClock.new()
	c.hit_stop(5.0)
	c.advance(0.2)
	assert_false(c.is_stopped(), "never longer than %s s" % EffectsClock.MAX_STOP)
	c.slow(0.5, 0.1)
	assert_almost_eq(c.advance(0.1), 0.05, 0.0001)


func test_reduce_motion_means_no_stop_no_slow() -> void:
	var c: EffectsClock = EffectsClock.new()
	c.calm = true
	c.hit_stop(0.1)
	c.slow(0.2, 1.0)
	assert_almost_eq(c.advance(0.05), 0.05, 0.0001)


func test_trauma_shake_is_squared_decays_and_can_be_off() -> void:
	var s: Shake = Shake.new()
	s.add(0.5)
	assert_almost_eq(s.amount(), 0.25, 0.0001)
	s.advance(1.0)
	assert_almost_eq(s.trauma, 0.0, 0.0001)
	s.add(2.0)
	assert_eq(s.trauma, 1.0)
	assert_lte(s.offset().length(), Shake.MAX_OFFSET * 1.5)
	assert_lte(absf(s.roll()), Shake.MAX_ROLL)
	var off: Shake = Shake.new()
	off.strength = 0.0
	off.add(1.0)
	assert_eq(off.amount(), 0.0)


func test_quality_steps_down_once_after_three_slow_seconds() -> void:
	var w: QualityWatch = QualityWatch.new("high", true)
	for k: int in 120:
		assert_eq(w.record(25.0), "", "the first 2 s are ignored")
	var steps: int = 0
	for k: int in 400:
		if w.record(25.0) == "step":
			steps += 1
			break
	assert_eq(steps, 1)
	assert_eq(w.level, "balanced")


func test_quality_never_steps_when_fast_or_picked_by_hand() -> void:
	var w: QualityWatch = QualityWatch.new("high", true)
	for k: int in 1200:
		assert_eq(w.record(14.0), "")
	var fixed: QualityWatch = QualityWatch.new("high", false)
	for k: int in 1200:
		assert_ne(fixed.record(40.0), "step")
	assert_eq(fixed.level, "high")


func test_saver_offers_simple_board_once() -> void:
	var w: QualityWatch = QualityWatch.new("saver", true)
	var offers: int = 0
	for k: int in 2000:
		if w.record(45.0) == "offer":
			offers += 1
	assert_eq(offers, 1)
	var asked: QualityWatch = QualityWatch.new("saver", true, true)
	for k: int in 2000:
		assert_ne(asked.record(45.0), "offer")


func test_percentile_reads_the_window() -> void:
	var w: QualityWatch = QualityWatch.new("high", false)
	for k: int in 200:
		w.record(10.0 if k % 10 != 0 else 50.0)
	assert_almost_eq(w.percentile(0.5), 10.5, 0.01)
	assert_gt(w.percentile(0.95), 40.0)
