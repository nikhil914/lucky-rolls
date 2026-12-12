class_name CharmDef
extends Resource

enum Kind { MULT_IF_RANK, CHIPS_PER_FACE, XMULT_IF_HAND, CHIPS_PER_EVEN, EXTRA_REROLL, FIRST_HAND_X, MULT_PER_HELD }

@export var id: String = ""
@export var title: String = ""
@export_multiline var text: String = ""
@export var kind: Kind = Kind.MULT_IF_RANK
@export var value: float = 0.0
## Lowest hand rank for MULT_IF_RANK.
@export var min_rank: int = 0
## Face for CHIPS_PER_FACE.
@export var face: int = 0
## Hand ranks for XMULT_IF_HAND.
@export var hands: PackedInt32Array = PackedInt32Array()
@export var price: int = 4
