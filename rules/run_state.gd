class_name RunState
extends RefCounted
## One run: tables with score targets, hands and rerolls, coins and a charm shop between tables.

enum Phase { ROLL, SHOP, WON, OVER }

const DICE: int = 5

var def: RunDef
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seed: int = 0
var phase: Phase = Phase.ROLL
var table: int = 0
var table_score: int = 0
var hands_left: int = 0
var hand_index: int = 0
var rerolls_left: int = 0
var coins: int = 0
var charms: Array[CharmDef] = []
var offers: Array[CharmDef] = []
var faces: Array[int] = []
var held: Array[bool] = []
## Six faces per die. Stars can replace faces.
var die_faces: Array[PackedInt32Array] = []
var best_hand: int = 0
var last: Dictionary = {}


func _init(run_def: RunDef, run_seed: int) -> void:
	def = run_def
	seed = run_seed
	rng.seed = run_seed
	coins = def.start_coins
	for i: int in DICE:
		die_faces.append(PackedInt32Array([1, 2, 3, 4, 5, 6]))
		faces.append(1)
		held.append(false)
	_begin_table()


func target() -> int:
	return def.targets[mini(table, def.targets.size() - 1)]


func _begin_table() -> void:
	phase = Phase.ROLL
	table_score = 0
	hand_index = 0
	hands_left = def.hands_per_table
	_new_hand()


func _new_hand() -> void:
	rerolls_left = def.rerolls_per_hand + _count(CharmDef.Kind.EXTRA_REROLL)
	for i: int in DICE:
		held[i] = false
	_roll()


func _count(kind: CharmDef.Kind) -> int:
	var n: int = 0
	for c: CharmDef in charms:
		if c.kind == kind:
			n += int(c.value)
	return n


func _roll() -> void:
	for i: int in DICE:
		if not held[i]:
			faces[i] = die_faces[i][rng.randi_range(0, 5)]


func toggle_hold(i: int) -> void:
	if phase == Phase.ROLL and i >= 0 and i < DICE:
		held[i] = not held[i]


func held_count() -> int:
	return held.count(true)


func reroll() -> bool:
	if phase != Phase.ROLL or rerolls_left <= 0 or held_count() == DICE:
		return false
	rerolls_left -= 1
	_roll()
	return true


func preview() -> Dictionary:
	return Scorer.score(faces, def, charms, {"hand_index": hand_index, "held": held_count()})


## Scores the current dice. Returns the score result.
func play_hand() -> Dictionary:
	if phase != Phase.ROLL:
		return {}
	last = preview()
	table_score += int(last["total"])
	best_hand = maxi(best_hand, int(last["total"]))
	hands_left -= 1
	hand_index += 1
	if table_score >= target():
		coins += def.coin_base + def.coin_per_hand_left * hands_left
		table += 1
		if table >= def.targets.size():
			phase = Phase.WON
		else:
			phase = Phase.SHOP
			_fill_shop()
	elif hands_left <= 0:
		phase = Phase.OVER
	else:
		_new_hand()
	return last


func _fill_shop() -> void:
	offers.clear()
	var pool: Array[CharmDef] = []
	for c: CharmDef in def.charms:
		if not charms.has(c):
			pool.append(c)
	for i: int in mini(def.shop_size, pool.size()):
		var k: int = rng.randi_range(0, pool.size() - 1)
		offers.append(pool[k])
		pool.remove_at(k)


func buy(i: int) -> bool:
	if phase != Phase.SHOP or i < 0 or i >= offers.size():
		return false
	var c: CharmDef = offers[i]
	if coins < c.price or charms.size() >= def.max_charms:
		return false
	coins -= c.price
	charms.append(c)
	offers.remove_at(i)
	return true


func sell(i: int) -> bool:
	if phase != Phase.SHOP or i < 0 or i >= charms.size():
		return false
	coins += charms[i].price / 2
	charms.remove_at(i)
	return true


func reroll_shop() -> bool:
	if phase != Phase.SHOP or coins < def.shop_reroll_price:
		return false
	coins -= def.shop_reroll_price
	_fill_shop()
	return true


## Turns the lowest plain face on the die with the fewest stars into a star.
func buy_star_face() -> int:
	if phase != Phase.SHOP or coins < def.star_face_price:
		return -1
	var pick: int = -1
	var fewest: int = 99
	for d: int in DICE:
		var stars: int = Array(die_faces[d]).count(Scorer.STAR)
		if stars < fewest and stars < 6:
			fewest = stars
			pick = d
	if pick < 0:
		return -1
	var faces_d: PackedInt32Array = die_faces[pick]
	var low: int = -1
	for f: int in faces_d.size():
		if faces_d[f] != Scorer.STAR and (low < 0 or faces_d[f] < faces_d[low]):
			low = f
	faces_d[low] = Scorer.STAR
	die_faces[pick] = faces_d
	coins -= def.star_face_price
	return pick


func leave_shop() -> void:
	if phase == Phase.SHOP:
		_begin_table()
