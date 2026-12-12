class_name Scorer
extends RefCounted
## Finds the best hand in five dice and scores it. Face 7 is a star: any value for patterns, 7 pips for chips.

enum Rank { HIGH, PAIR, TWO_PAIR, THREE, SMALL_STRAIGHT, FULL_HOUSE, LARGE_STRAIGHT, FOUR, FIVE }

const STAR: int = 7


## Returns {"rank": Rank, "dice": Array[int] of scoring dice indices}.
static func detect(faces: Array[int]) -> Dictionary:
	var wild: Array[int] = []
	for i: int in faces.size():
		if faces[i] == STAR:
			wild.append(i)
	if wild.is_empty():
		return _detect_plain(faces)
	var best: Dictionary = {}
	var combos: int = int(pow(6, wild.size()))
	for k: int in combos:
		var trial: Array[int] = faces.duplicate()
		var n: int = k
		for w: int in wild:
			trial[w] = n % 6 + 1
			n /= 6
		var res: Dictionary = _detect_plain(trial)
		if best.is_empty() or int(res["rank"]) > int(best["rank"]):
			best = res
	return best


static func _detect_plain(faces: Array[int]) -> Dictionary:
	var by_value: Dictionary = {}
	for i: int in faces.size():
		var v: int = faces[i]
		if not by_value.has(v):
			by_value[v] = [] as Array[int]
		(by_value[v] as Array[int]).append(i)
	var groups: Array = by_value.values()
	groups.sort_custom(func(a: Array, b: Array) -> bool:
		return a.size() > b.size() or (a.size() == b.size() and faces[a[0]] > faces[b[0]]))
	var top: Array[int] = groups[0]
	if top.size() >= 5:
		return _res(Rank.FIVE, top)
	if top.size() == 4:
		return _res(Rank.FOUR, top)
	var run5: Array[int] = _run(faces, by_value, 5)
	if not run5.is_empty():
		return _res(Rank.LARGE_STRAIGHT, run5)
	if top.size() == 3 and groups.size() > 1 and (groups[1] as Array).size() == 2:
		return _res(Rank.FULL_HOUSE, _join(top, groups[1]))
	var run4: Array[int] = _run(faces, by_value, 4)
	if not run4.is_empty():
		return _res(Rank.SMALL_STRAIGHT, run4)
	if top.size() == 3:
		return _res(Rank.THREE, top)
	if top.size() == 2 and groups.size() > 1 and (groups[1] as Array).size() == 2:
		return _res(Rank.TWO_PAIR, _join(top, groups[1]))
	if top.size() == 2:
		return _res(Rank.PAIR, top)
	var hi: int = 0
	for i: int in faces.size():
		if faces[i] > faces[hi]:
			hi = i
	return _res(Rank.HIGH, [hi] as Array[int])


static func _run(faces: Array[int], by_value: Dictionary, length: int) -> Array[int]:
	for start: int in range(7 - length, 0, -1):
		var picked: Array[int] = []
		for v: int in range(start, start + length):
			if not by_value.has(v):
				break
			picked.append((by_value[v] as Array[int])[0])
		if picked.size() == length:
			return picked
	return []


static func _join(a: Array[int], b: Array[int]) -> Array[int]:
	var out: Array[int] = a.duplicate()
	out.append_array(b)
	return out


static func _res(rank: Rank, dice: Array[int]) -> Dictionary:
	return {"rank": rank, "dice": dice}


## ctx: {"hand_index": int, "held": int}
static func score(faces: Array[int], def: RunDef, charms: Array[CharmDef], ctx: Dictionary) -> Dictionary:
	var found: Dictionary = detect(faces)
	var rank: int = found["rank"]
	var dice: Array[int] = found["dice"]
	var hand: HandDef = def.hands[rank]
	var chips: float = hand.chips
	var mult: float = hand.mult
	var xmult: float = 1.0
	for i: int in dice:
		chips += def.star_pips if faces[i] == STAR else faces[i]
	for c: CharmDef in charms:
		match c.kind:
			CharmDef.Kind.MULT_IF_RANK:
				if rank >= c.min_rank:
					mult += c.value
			CharmDef.Kind.CHIPS_PER_FACE:
				for i: int in dice:
					if faces[i] == c.face:
						chips += c.value
			CharmDef.Kind.XMULT_IF_HAND:
				if c.hands.has(rank):
					xmult *= c.value
			CharmDef.Kind.CHIPS_PER_EVEN:
				for i: int in dice:
					if faces[i] != STAR and faces[i] % 2 == 0:
						chips += c.value
			CharmDef.Kind.FIRST_HAND_X:
				if int(ctx.get("hand_index", 0)) == 0:
					xmult *= c.value
			CharmDef.Kind.MULT_PER_HELD:
				mult += c.value * int(ctx.get("held", 0))
	return {
		"rank": rank, "dice": dice, "title": hand.title,
		"chips": int(chips), "mult": snappedf(mult * xmult, 0.01),
		"total": int(floor(chips * mult * xmult)),
	}
