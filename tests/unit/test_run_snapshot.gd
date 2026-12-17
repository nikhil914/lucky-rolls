extends GutTest

var def: RunDef


func before_each() -> void:
	def = load("res://data/run.tres")


func _through_json(run: RunState) -> RunState:
	var text: String = JSON.stringify(RunSnapshot.to_dict(run))
	return RunSnapshot.from_dict(def, JSON.parse_string(text))


func test_round_trip_keeps_state() -> void:
	var a: RunState = RunState.new(def, 4242)
	a.toggle_hold(1)
	a.reroll()
	a.play_hand()
	var b: RunState = _through_json(a)
	assert_not_null(b)
	assert_eq(b.seed, a.seed)
	assert_eq(b.phase, a.phase)
	assert_eq(b.table_score, a.table_score)
	assert_eq(b.hands_left, a.hands_left)
	assert_eq(b.rerolls_left, a.rerolls_left)
	assert_eq(b.coins, a.coins)
	assert_eq(b.faces, a.faces)
	assert_eq(b.held, a.held)
	assert_eq(b.best_hand, a.best_hand)
	assert_eq(int(b.last["total"]), int(a.last["total"]))


func test_restored_run_rolls_the_same_dice() -> void:
	var a: RunState = RunState.new(def, 99)
	a.reroll()
	var b: RunState = _through_json(a)
	for i: int in 3:
		a.play_hand()
		b.play_hand()
		assert_eq(b.faces, a.faces)
		assert_eq(b.table_score, a.table_score)


func test_shop_state_survives() -> void:
	var tdef: RunDef = def.duplicate(true)
	tdef.targets = PackedInt32Array([1, 10000])
	var a: RunState = RunState.new(tdef, 7)
	a.play_hand()
	a.coins = 50
	a.buy(0)
	a.buy_star_face()
	var b: RunState = RunSnapshot.from_dict(tdef, JSON.parse_string(JSON.stringify(RunSnapshot.to_dict(a))))
	assert_eq(b.phase, RunState.Phase.SHOP)
	assert_eq(b.charms.size(), 1)
	assert_eq(b.charms[0].id, a.charms[0].id)
	assert_eq(b.offers.size(), a.offers.size())
	assert_eq(b.die_faces, a.die_faces)
	a.leave_shop()
	b.leave_shop()
	assert_eq(b.faces, a.faces, "same rolls after the shop")


func test_bad_data_gives_null() -> void:
	assert_null(RunSnapshot.from_dict(def, {}))
	assert_null(RunSnapshot.from_dict(def, {"v": 999}))
	var d: Dictionary = RunSnapshot.to_dict(RunState.new(def, 1))
	d["faces"] = [1, 2]
	assert_null(RunSnapshot.from_dict(def, d))
