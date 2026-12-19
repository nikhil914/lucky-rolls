extends GutTest


func test_award_count_and_ids_are_unique() -> void:
	assert_between(Achievements.LIST.size(), 12, 20)
	var ids: Dictionary = {}
	for a: Dictionary in Achievements.LIST:
		ids[a["id"]] = true
		assert_ne(str(a["stat"]), "days", "no award for showing up")
		var last: int = 0
		for t: Variant in a["tiers"]:
			assert_gt(int(t), last, "tiers rise")
			last = int(t)
	assert_eq(ids.size(), Achievements.LIST.size())


func test_tiers_and_newly() -> void:
	var a: Dictionary = Achievements.find("hands")
	assert_eq(Achievements.tier(a, {"hands": 9}), 0)
	assert_eq(Achievements.tier(a, {"hands": 50}), 2)
	assert_eq(Str.award_text("hands", Achievements.next_need(a, {"hands": 12})), "Score 50 hands")
	assert_eq(Str.award_text("runs_won", 1), "Win your first run")
	for x: Dictionary in Achievements.LIST:
		assert_true(Str.AWARD_TEXT.has(str(x["id"])), str(x["id"]))
	for it: Dictionary in Looks.ITEMS:
		assert_true(Str.LOOK_NAMES.has(str(it["id"])), str(it["id"]))
	assert_eq(Str.unlock_text(Looks.item("dice_marble")), "Win a run")
	var moved: Array[Dictionary] = Achievements.newly({"hands": 9}, {"hands": 10})
	assert_eq(moved.size(), 1)
	assert_eq(str(moved[0]["id"]), "hands")


func test_ten_looks_to_earn_each_with_a_stated_condition() -> void:
	var earnable: int = 0
	for it: Dictionary in Looks.ITEMS:
		if Looks.is_starter(it):
			continue
		earnable += 1
		assert_gt(int(it["need"]), 0)
		assert_false(str(it["stat"]) in ["days", "streak"], "earned by play, not by showing up")
	assert_eq(earnable, 10)
	for slot: String in Looks.SLOTS:
		var starters: int = 0
		for it: Dictionary in Looks.in_slot(slot):
			if Looks.is_starter(it):
				starters += 1
		assert_eq(starters, 1, slot)


func test_unlocks_follow_counters_and_equip_is_checked() -> void:
	assert_false(Looks.is_unlocked("dice_bone", {"tables": 4}))
	assert_true(Looks.is_unlocked("dice_bone", {"tables": 5}))
	var eq: Dictionary = Looks.sanitize({"dice": "dice_marble", "felt": "pips_ruby", "pips": "nope"}, {})
	assert_eq(eq, Looks.default_equipped())
	var next: Dictionary = Looks.next_unlock({"tables": 4})
	assert_eq(str(next["id"]), "dice_bone")


func test_every_style_keeps_pips_and_dice_readable() -> void:
	for d: Dictionary in Looks.in_slot("dice"):
		var body: Color = Color(str(d["color"]))
		for p: Dictionary in Looks.in_slot("pips"):
			assert_gte(Look.contrast(Color(str(p["color"])), body), 3.0, "%s on %s" % [p["id"], d["id"]])
		assert_gte(Look.contrast(Look.CHIPS.darkened(0.1), body.darkened(0.5)), 1.0)
		for f: Dictionary in Looks.in_slot("felt"):
			var felt: Color = Color(str(f["color"]))
			assert_gte(Look.contrast(body, felt), 3.0, "%s on %s" % [d["id"], f["id"]])
	for f: Dictionary in Looks.in_slot("felt"):
		var felt: Color = Color(str(f["color"]))
		assert_gte(Look.contrast(Look.MULT, felt), 3.0, "held mark on %s" % f["id"])
		assert_gte(Look.contrast(Ui.TEXT, felt), 4.5, "text on %s" % f["id"])
