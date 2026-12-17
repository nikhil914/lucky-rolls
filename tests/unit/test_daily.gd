extends GutTest


func test_same_date_same_seed() -> void:
	var d: Dictionary = {"year": 2026, "month": 12, "day": 17}
	assert_eq(Daily.seed_for(d), Daily.seed_for(d.duplicate()))
	assert_eq(Daily.key(d), "2026-12-17")


func test_next_day_differs() -> void:
	var a: int = Daily.seed_for({"year": 2026, "month": 12, "day": 17})
	var b: int = Daily.seed_for({"year": 2026, "month": 12, "day": 18})
	assert_ne(a, b)
	assert_true(a >= 0 and b >= 0)
