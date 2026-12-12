extends SceneTree
## Writes res://data/run.tres. Run: godot --headless --path apps/lucky_rolls -s res://tools/make_data.gd

const HANDS: Array = [
	["High die", 5, 1], ["Pair", 10, 2], ["Two pair", 20, 2], ["Three of a kind", 30, 3],
	["Small straight", 30, 4], ["Full house", 40, 4], ["Large straight", 40, 5],
	["Four of a kind", 60, 7], ["Five of a kind", 100, 10],
]

## id, title, text, kind, value, min_rank, face, hands, price
const CHARMS: Array = [
	["pair_pals", "Pair Pals", "+4 mult on a pair or better", CharmDef.Kind.MULT_IF_RANK, 4.0, 1, 0, [], 4],
	["sixth_sense", "Sixth Sense", "Each scoring 6 gives +12 chips", CharmDef.Kind.CHIPS_PER_FACE, 12.0, 0, 6, [], 4],
	["ladder", "Ladder", "x1.5 mult on straights", CharmDef.Kind.XMULT_IF_HAND, 1.5, 0, 0, [4, 6], 6],
	["even_keel", "Even Keel", "Each scoring even die gives +4 chips", CharmDef.Kind.CHIPS_PER_EVEN, 4.0, 0, 0, [], 4],
	["spare_hand", "Spare Hand", "+1 reroll every hand", CharmDef.Kind.EXTRA_REROLL, 1.0, 0, 0, [], 5],
	["opening_act", "Opening Act", "x2 mult on the first hand of a table", CharmDef.Kind.FIRST_HAND_X, 2.0, 0, 0, [], 6],
	["steady_grip", "Steady Grip", "+2 mult for each held die", CharmDef.Kind.MULT_PER_HELD, 2.0, 0, 0, [], 5],
	["big_house", "Big House", "x2 mult on a full house", CharmDef.Kind.XMULT_IF_HAND, 2.0, 0, 0, [5], 5],
	["crowd", "Crowd", "+8 mult on three of a kind or better", CharmDef.Kind.MULT_IF_RANK, 8.0, 3, 0, [], 6],
	["lucky_ones", "Lucky Ones", "Each scoring 1 gives +20 chips", CharmDef.Kind.CHIPS_PER_FACE, 20.0, 0, 1, [], 3],
	["pile_on", "Pile On", "+3 mult on two pair or better", CharmDef.Kind.MULT_IF_RANK, 3.0, 2, 0, [], 5],
	["quad_squad", "Quad Squad", "x3 mult on four or five of a kind", CharmDef.Kind.XMULT_IF_HAND, 3.0, 0, 0, [7, 8], 7],
]


func _init() -> void:
	var def: RunDef = RunDef.new()
	def.targets = PackedInt32Array([60, 140, 260, 420, 650, 950, 1350, 1900])
	for h: Array in HANDS:
		var hd: HandDef = HandDef.new()
		hd.title = h[0]
		hd.chips = h[1]
		hd.mult = h[2]
		def.hands.append(hd)
	for c: Array in CHARMS:
		var cd: CharmDef = CharmDef.new()
		cd.id = c[0]
		cd.title = c[1]
		cd.text = c[2]
		cd.kind = c[3]
		cd.value = c[4]
		cd.min_rank = c[5]
		cd.face = c[6]
		cd.hands = PackedInt32Array(c[7])
		cd.price = c[8]
		def.charms.append(cd)
	print("err %d" % ResourceSaver.save(def, "res://data/run.tres"))
	quit()
