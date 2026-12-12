class_name RunDef
extends Resource

@export var targets: PackedInt32Array = PackedInt32Array()
@export var hands_per_table: int = 4
@export var rerolls_per_hand: int = 2
@export var start_coins: int = 4
@export var coin_base: int = 4
@export var coin_per_hand_left: int = 1
@export var shop_size: int = 3
@export var shop_reroll_price: int = 2
@export var max_charms: int = 5
@export var star_face_price: int = 6
@export var star_pips: int = 7
@export var hands: Array[HandDef] = []
@export var charms: Array[CharmDef] = []
