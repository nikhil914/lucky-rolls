class_name Breakdown
extends RefCounted
## Splits a score into the steps the view counts up: hand base, each scoring die, each charm that changed the result.
## Charm steps come from scoring with one more charm at a time, so the numbers always match Scorer.


## Returns {"rank", "title", "base_chips", "base_mult", "dice": [{"index", "chips"}],
## "charms": [{"index", "chips", "mult"}] (running totals after that charm), "chips", "mult", "total"}.
static func steps(faces: Array[int], def: RunDef, charms: Array[CharmDef], ctx: Dictionary) -> Dictionary:
	var plain: Dictionary = Scorer.score(faces, def, [] as Array[CharmDef], ctx)
	var hand: HandDef = def.hands[int(plain["rank"])]
	var dice: Array = []
	for i: int in plain["dice"] as Array[int]:
		dice.append({"index": i, "chips": def.star_pips if faces[i] == Scorer.STAR else faces[i]})
	var fired: Array = []
	var prev: Dictionary = plain
	var used: Array[CharmDef] = []
	for k: int in charms.size():
		used.append(charms[k])
		var now: Dictionary = Scorer.score(faces, def, used, ctx)
		if int(now["chips"]) != int(prev["chips"]) or not is_equal_approx(float(now["mult"]), float(prev["mult"])):
			fired.append({"index": k, "chips": int(now["chips"]), "mult": float(now["mult"])})
		prev = now
	return {
		"rank": int(plain["rank"]), "title": str(plain["title"]),
		"base_chips": hand.chips, "base_mult": float(hand.mult),
		"dice": dice, "charms": fired,
		"chips": int(prev["chips"]), "mult": float(prev["mult"]), "total": int(prev["total"]),
	}
