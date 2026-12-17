class_name RunSnapshot
extends RefCounted
## Saves a RunState to a JSON-safe Dictionary and restores it, so a run survives the app closing.

const VERSION: int = 1


static func to_dict(run: RunState) -> Dictionary:
	var dice_faces: Array = []
	for f: PackedInt32Array in run.die_faces:
		dice_faces.append(Array(f))
	var last: Dictionary = {}
	if not run.last.is_empty():
		last = {
			"rank": int(run.last["rank"]), "title": str(run.last["title"]),
			"chips": int(run.last["chips"]), "mult": float(run.last["mult"]),
			"total": int(run.last["total"]), "dice": Array(run.last["dice"]),
		}
	return {
		"v": VERSION,
		# 64-bit values do not survive JSON numbers, so they travel as text.
		"seed": str(run.seed),
		"rng": str(run.rng.state),
		"phase": int(run.phase),
		"table": run.table,
		"table_score": run.table_score,
		"hands_left": run.hands_left,
		"hand_index": run.hand_index,
		"rerolls_left": run.rerolls_left,
		"coins": run.coins,
		"charms": _ids(run.charms),
		"offers": _ids(run.offers),
		"faces": Array(run.faces),
		"held": Array(run.held),
		"die_faces": dice_faces,
		"best_hand": run.best_hand,
		"last": last,
	}


## Returns null when the data is missing pieces or from another version.
static func from_dict(def: RunDef, d: Dictionary) -> RunState:
	if int(d.get("v", 0)) != VERSION:
		return null
	for key: String in ["seed", "rng", "phase", "faces", "held", "die_faces"]:
		if not d.has(key):
			return null
	var faces: Array = d["faces"]
	var held: Array = d["held"]
	var dice_faces: Array = d["die_faces"]
	if faces.size() != RunState.DICE or held.size() != RunState.DICE or dice_faces.size() != RunState.DICE:
		return null
	var run: RunState = RunState.new(def, int(str(d["seed"])))
	run.rng.state = int(str(d["rng"]))
	run.phase = clampi(int(d["phase"]), 0, RunState.Phase.size() - 1) as RunState.Phase
	run.table = int(d.get("table", 0))
	run.table_score = int(d.get("table_score", 0))
	run.hands_left = int(d.get("hands_left", def.hands_per_table))
	run.hand_index = int(d.get("hand_index", 0))
	run.rerolls_left = int(d.get("rerolls_left", 0))
	run.coins = int(d.get("coins", 0))
	run.best_hand = int(d.get("best_hand", 0))
	run.charms = _charms(def, d.get("charms", []))
	run.offers = _charms(def, d.get("offers", []))
	for i: int in RunState.DICE:
		run.faces[i] = int(faces[i])
		run.held[i] = bool(held[i])
		run.die_faces[i] = PackedInt32Array(dice_faces[i] as Array)
	var last: Dictionary = d.get("last", {})
	run.last = {}
	if not last.is_empty():
		var dice: Array[int] = []
		for i: Variant in last.get("dice", []):
			dice.append(int(i))
		run.last = {
			"rank": int(last.get("rank", 0)), "title": str(last.get("title", "")),
			"chips": int(last.get("chips", 0)), "mult": float(last.get("mult", 0.0)),
			"total": int(last.get("total", 0)), "dice": dice,
		}
	return run


static func _ids(list: Array[CharmDef]) -> Array:
	var out: Array = []
	for c: CharmDef in list:
		out.append(c.id)
	return out


static func _charms(def: RunDef, ids: Array) -> Array[CharmDef]:
	var out: Array[CharmDef] = []
	for id: Variant in ids:
		for c: CharmDef in def.charms:
			if c.id == str(id):
				out.append(c)
				break
	return out
