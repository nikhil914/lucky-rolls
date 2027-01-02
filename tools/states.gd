extends Node
## Screenshots of set states, for docs and checks. Args after --: out.png state
## States: title, first, table, held, rolling, last, scoring, cleared, shop, results, settings, simple,
## and the sheets: daily, looks, stats, goals, awards, privacy.
## A store_ prefix (store_held) shows a later table with a longer play history.
## Environment: GFX sets the graphics level (high, balanced, saver, simple), CALM=1 turns
## reduce motion on, LOOK=dice,pips,felt,rail equips looks by id without their slot
## prefix (LOOK=maple,ruby,midnight,cherry), CUTOUT=1 pretends to be a phone with insets, WAIT sets the frames before a scoring shot.

var _store: bool = false


func _ready() -> void:
	var root: Window = get_tree().root
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out: String = args[0]
	var state: String = args[1].trim_prefix("store_")
	_store = args[1].begins_with("store_")
	Save.data = {"version": 1, "stars": {}, "sound": false, "haptics": false, "tip_step": 3}
	if state == "first":
		Save.data["tip_step"] = 0
	else:
		_seed_progress()
	if state == "simple":
		Save.data["graphics"] = "simple"
	if OS.get_environment("GFX") != "":
		Save.data["graphics"] = OS.get_environment("GFX")
	if OS.get_environment("CALM") == "1":
		Save.data["reduce_motion"] = true
	_equip(OS.get_environment("LOOK"))
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(main)
	await _frames(10)
	match state:
		"title", "first":
			pass
		"settings":
			main.call("show_settings")
		"looks", "stats", "goals", "awards", "daily", "privacy", "help":
			if main.has_method("show_" + state):
				main.call("show_" + state)
		_:
			await _table(main, state)
	if OS.get_environment("CUTOUT") == "1":
		# A 1080x2400 phone with a 110 px camera cutout and a 63 px gesture bar.
		main.call("set_safe_area", Vector2i(1080, 2400), Rect2i(0, 110, 1080, 2400 - 173), true)
	await _frames(12)
	root.get_texture().get_image().save_png(out)
	get_tree().quit()


func _table(main: Node, state: String) -> void:
	main.call("start_game", 0)
	await _frames(5)
	var view: Node = main.get("_game")
	var def: RunDef = load("res://data/run.tres")
	var run: RunState = RunState.new(def, 12345)
	run.charms.append(def.charms[0])
	run.charms.append(def.charms[2])
	run.charms.append(def.charms[1])
	for i: int in 5:
		run.faces[i] = [6, 6, 6, 6, 3][i]
	run.die_faces[4] = PackedInt32Array([Scorer.STAR, 2, 3, 4, 5, 6])
	if _store:
		run.table = 4
		# No charms with figures on them: Play reads those in a listing as meant for children.
		run.charms.assign([def.charms[10], def.charms[2], def.charms[1], def.charms[11]])
		run.table_score = int(run.target() * 0.45)
	if state == "last":
		run.hands_left = 1
	if state == "held" or state == "rolling":
		for i: int in 4:
			run.held[i] = true
	if state == "shop":
		run.coins = 9
		run.table = 4 if _store else 1
		run.phase = RunState.Phase.SHOP
		run.call("_fill_shop")
		if _store:
			run.offers.assign([def.charms[9], def.charms[6], def.charms[3]])
	if state == "cleared":
		run.table_score = run.target() - 10
	view.set("run", run)
	if state == "shop":
		view.call("_show_shop")
	else:
		view.call("_refresh_charms")
		view.call("_show_roll", false)
	await _frames(60)
	if state == "rolling":
		run.held[1] = false
		run.held[3] = false
		Engine.time_scale = 0.2
		view.call("_on_reroll")
		await _frames(14)
	if state == "scoring" or state == "cleared":
		# Slow time down so the shot lands mid-animation on a slow software renderer.
		Engine.time_scale = 0.25
		view.call("_on_play")
		var wait: String = OS.get_environment("WAIT")
		await _frames(int(wait) if wait != "" else (30 if state == "cleared" else 14))
	if state == "results":
		run.phase = RunState.Phase.OVER
		run.table = 3
		run.best_hand = 412
		view.call("_finish")
		await _frames(20)


## Wears the given looks, with the play history that unlocks them.
func _equip(ids: String) -> void:
	if ids == "":
		return
	var worn: Dictionary = {}
	var parts: PackedStringArray = ids.split(",")
	for k: int in mini(parts.size(), Looks.SLOTS.size()):
		worn[Looks.SLOTS[k]] = "%s_%s" % [Looks.SLOTS[k], parts[k]]
	Save.data["looks"] = worn
	var stats: Dictionary = Save.data.get("stats", {"n": {}})
	for it: Dictionary in Looks.ITEMS:
		if str(it["stat"]) != "":
			stats["n"][str(it["stat"])] = maxi(int(stats["n"].get(str(it["stat"]), 0)), int(it["need"]))
	Save.data["stats"] = stats


## Some play history, so sheets and the title show filled rows.
func _seed_progress() -> void:
	Save.data["stats"] = {"n": {"tables": 7, "hands": 31, "runs": 4, "runs_won": 0, "dailies": 2, "goal_points": 3}}
	Save.data["first_run_done"] = true
	Save.data["best_table"] = 4
	Save.data["best_hand"] = 412
	if not _store:
		return
	Save.data["stats"] = {"n": {"tables": 64, "hands": 260, "runs": 18, "runs_won": 3, "dailies": 9, "goal_points": 8, "days": 14,
		"best_streak": 9, "rank_4": 12, "rank_5": 14, "rank_6": 10, "rank_7": 20, "rank_8": 3, "best_hand": 4180, "star_hands": 40,
		"stars_bought": 15, "full_rack": 5, "charms_seen": 12, "triple_fires": 15, "no_reroll_tables": 15, "spare_tables": 15}}
	var past: Array[String] = DailyRecord.past_days(Daily.key(Daily.today()), 6)
	Save.data["streak"] = {"last": past[0], "current": 6, "best": 9, "total": 9, "freezes": 2}
	var daily: Dictionary = {}
	for i: int in past.size():
		daily[past[i]] = {"table": [5, 8, 4, 6, 3, 5][i], "hand": 900, "won": i == 1}
	Save.data["daily"] = daily
	var goals: DailyGoals = DailyGoals.new()
	goals.ensure_day(Daily.key(Daily.today()))
	for id: String in goals.ids:
		goals.progress[id] = int(DailyGoals.def(id)["need"])
	goals.rewarded = true
	Save.data["goals"] = goals.to_dict()
	Save.data["looks"] = {"dice": "dice_marble", "felt": "felt_wine"}
	Save.data["best_table"] = 8
	Save.data["best_hand"] = 4180


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame
