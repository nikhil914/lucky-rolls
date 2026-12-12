extends GutTest

var def: RunDef


func before_all() -> void:
	def = load("res://data/run.tres")


func _rank(f: Array) -> int:
	var faces: Array[int] = []
	faces.assign(f)
	return int(Scorer.detect(faces)["rank"])


func _charm(id: String) -> CharmDef:
	for c: CharmDef in def.charms:
		if c.id == id:
			return c
	return null


func _score(f: Array, charm_ids: Array = [], ctx: Dictionary = {"hand_index": 1, "held": 0}) -> Dictionary:
	var faces: Array[int] = []
	faces.assign(f)
	var cs: Array[CharmDef] = []
	for id: String in charm_ids:
		cs.append(_charm(id))
	return Scorer.score(faces, def, cs, ctx)


func test_every_pattern() -> void:
	assert_eq(_rank([1, 3, 5, 2, 6]), Scorer.Rank.HIGH)
	assert_eq(_rank([2, 2, 5, 1, 6]), Scorer.Rank.PAIR)
	assert_eq(_rank([2, 2, 5, 5, 6]), Scorer.Rank.TWO_PAIR)
	assert_eq(_rank([4, 4, 4, 1, 6]), Scorer.Rank.THREE)
	assert_eq(_rank([1, 2, 3, 4, 6]), Scorer.Rank.SMALL_STRAIGHT)
	assert_eq(_rank([3, 3, 4, 5, 6]), Scorer.Rank.SMALL_STRAIGHT)
	assert_eq(_rank([3, 3, 3, 6, 6]), Scorer.Rank.FULL_HOUSE)
	assert_eq(_rank([2, 3, 4, 5, 6]), Scorer.Rank.LARGE_STRAIGHT)
	assert_eq(_rank([5, 5, 5, 5, 1]), Scorer.Rank.FOUR)
	assert_eq(_rank([6, 6, 6, 6, 6]), Scorer.Rank.FIVE)


func test_star_is_wild() -> void:
	assert_eq(_rank([6, 6, 6, 6, 7]), Scorer.Rank.FIVE)
	assert_eq(_rank([1, 2, 3, 7, 5]), Scorer.Rank.LARGE_STRAIGHT)
	assert_eq(_rank([7, 7, 1, 3, 5]), Scorer.Rank.LARGE_STRAIGHT)
	assert_eq(_rank([7, 7, 3, 3, 5]), Scorer.Rank.FOUR)


func test_base_score_counts_scoring_dice_only() -> void:
	var r: Dictionary = _score([2, 2, 5, 1, 6])
	assert_eq(r["chips"], 10 + 4)
	assert_eq(r["total"], (10 + 4) * 2)


func test_star_scores_seven_pips() -> void:
	var r: Dictionary = _score([6, 6, 6, 6, 7])
	assert_eq(r["chips"], 100 + 24 + 7)


func test_mult_if_rank() -> void:
	assert_eq(_score([2, 2, 5, 1, 6], ["pair_pals"])["total"], 14 * 6)
	assert_eq(_score([1, 3, 5, 2, 6], ["pair_pals"])["total"], 11 * 1)


func test_chips_per_face_only_scoring_dice() -> void:
	assert_eq(_score([6, 6, 5, 1, 2], ["sixth_sense"])["chips"], 10 + 12 + 24)
	assert_eq(_score([2, 2, 5, 1, 6], ["sixth_sense"])["chips"], 14)


func test_xmult_on_straights() -> void:
	var r: Dictionary = _score([2, 3, 4, 5, 6], ["ladder"])
	assert_eq(r["total"], int(floor((40 + 20) * 5 * 1.5)))


func test_even_dice_chips() -> void:
	assert_eq(_score([2, 2, 4, 4, 1], ["even_keel"])["chips"], 20 + 12 + 16)


func test_first_hand_doubles() -> void:
	var first: Dictionary = _score([2, 2, 5, 1, 6], ["opening_act"], {"hand_index": 0, "held": 0})
	assert_eq(first["total"], 14 * 2 * 2)
	assert_eq(_score([2, 2, 5, 1, 6], ["opening_act"])["total"], 14 * 2)


func test_mult_per_held() -> void:
	assert_eq(_score([2, 2, 5, 1, 6], ["steady_grip"], {"hand_index": 1, "held": 2})["total"], 14 * 6)
