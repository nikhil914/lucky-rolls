extends GutTest

var def: RunDef


func before_each() -> void:
	def = load("res://data/run.tres").duplicate(true)


func test_same_seed_same_rolls() -> void:
	var a: RunState = RunState.new(def, 5)
	var b: RunState = RunState.new(def, 5)
	assert_eq(a.faces, b.faces)
	a.reroll()
	b.reroll()
	assert_eq(a.faces, b.faces)


func test_held_dice_keep_their_face() -> void:
	var r: RunState = RunState.new(def, 9)
	r.toggle_hold(0)
	var f: int = r.faces[0]
	for i: int in 2:
		r.reroll()
		assert_eq(r.faces[0], f)
	assert_false(r.reroll(), "out of rerolls")


func test_beating_target_pays_and_opens_shop() -> void:
	def.targets = PackedInt32Array([1, 10000])
	var r: RunState = RunState.new(def, 1)
	var coins: int = r.coins
	r.play_hand()
	assert_eq(r.phase, RunState.Phase.SHOP)
	assert_eq(r.coins, coins + def.coin_base + def.coin_per_hand_left * (def.hands_per_table - 1))
	assert_eq(r.offers.size(), def.shop_size)


func test_missing_target_ends_run() -> void:
	def.targets = PackedInt32Array([1000000])
	var r: RunState = RunState.new(def, 1)
	for i: int in def.hands_per_table:
		r.play_hand()
	assert_eq(r.phase, RunState.Phase.OVER)


func test_last_table_wins_run() -> void:
	def.targets = PackedInt32Array([1])
	var r: RunState = RunState.new(def, 1)
	r.play_hand()
	assert_eq(r.phase, RunState.Phase.WON)


func test_shop_buy_sell_and_cap() -> void:
	def.targets = PackedInt32Array([1, 10000])
	def.max_charms = 1
	var r: RunState = RunState.new(def, 2)
	r.play_hand()
	r.coins = 100
	var price: int = r.offers[0].price
	assert_true(r.buy(0))
	assert_eq(r.coins, 100 - price)
	assert_false(r.buy(0), "charm cap")
	assert_true(r.sell(0))
	assert_eq(r.coins, 100 - price + price / 2)


func test_shop_never_offers_owned_charm() -> void:
	def.targets = PackedInt32Array([1, 10000])
	var r: RunState = RunState.new(def, 3)
	r.play_hand()
	r.coins = 1000
	var owned: CharmDef = r.offers[0]
	r.buy(0)
	for i: int in 20:
		r.reroll_shop()
		assert_false(r.offers.has(owned))


func test_extra_reroll_charm() -> void:
	def.targets = PackedInt32Array([1, 10000])
	var r: RunState = RunState.new(def, 4)
	r.play_hand()
	for c: CharmDef in def.charms:
		if c.kind == CharmDef.Kind.EXTRA_REROLL:
			r.charms.append(c)
	r.leave_shop()
	assert_eq(r.rerolls_left, def.rerolls_per_hand + 1)


func test_star_face_replaces_lowest_face() -> void:
	def.targets = PackedInt32Array([1, 10000])
	var r: RunState = RunState.new(def, 4)
	r.play_hand()
	r.coins = def.star_face_price
	var d: int = r.buy_star_face()
	assert_eq(d, 0)
	assert_eq(r.die_faces[0][0], Scorer.STAR)
	assert_eq(r.coins, 0)


func test_simple_bot_clears_early_tables() -> void:
	var cleared: int = 0
	for s: int in 40:
		var r: RunState = RunState.new(def, s)
		while r.phase == RunState.Phase.ROLL and r.table < 2:
			while r.rerolls_left > 0:
				var counts: Dictionary = {}
				for f: int in r.faces:
					counts[f] = int(counts.get(f, 0)) + 1
				var best: int = r.faces[0]
				for f: int in counts:
					if int(counts[f]) > int(counts[best]):
						best = f
				for i: int in RunState.DICE:
					r.held[i] = r.faces[i] == best
				if not r.reroll():
					break
			r.play_hand()
			if r.phase == RunState.Phase.SHOP:
				r.leave_shop()
		cleared += r.table
	assert_gt(cleared, 40, "average bot clears more than one table")
