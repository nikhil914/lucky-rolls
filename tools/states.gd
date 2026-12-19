extends Node
## Screenshots of set states, for docs and checks. Args after --: out.png state
## States: title, first, table, held, scoring, cleared, shop, results, settings, simple,
## and the sheets: daily, looks, stats, goals, awards.

func _ready() -> void:
	var root: Window = get_tree().root
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out: String = args[0]
	var state: String = args[1]
	Save.data = {"version": 1, "stars": {}, "sound": false, "haptics": false, "tip_step": 3}
	if state == "first":
		Save.data["tip_step"] = 0
	else:
		_seed_progress()
	if state == "simple":
		Save.data["graphics"] = "simple"
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(main)
	await _frames(10)
	match state:
		"title", "first":
			pass
		"settings":
			main.call("show_settings")
		"looks", "stats", "goals", "awards", "daily":
			if main.has_method("show_" + state):
				main.call("show_" + state)
		_:
			await _table(main, state)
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
	if state == "held":
		for i: int in 4:
			run.held[i] = true
	if state == "shop":
		run.coins = 9
		run.table = 1
		run.phase = RunState.Phase.SHOP
		run.call("_fill_shop")
	if state == "cleared":
		run.table_score = run.target() - 10
	view.set("run", run)
	if state == "shop":
		view.call("_show_shop")
	else:
		view.call("_refresh_charms")
		view.call("_show_roll", false)
	await _frames(60)
	if state == "scoring" or state == "cleared":
		# Slow time down so the shot lands mid-animation on a slow software renderer.
		Engine.time_scale = 0.25
		view.call("_on_play")
		await _frames(30 if state == "cleared" else 14)
	if state == "results":
		run.phase = RunState.Phase.OVER
		run.table = 3
		run.best_hand = 412
		view.call("_finish")
		await _frames(20)


## Some play history, so sheets and the title show filled rows.
func _seed_progress() -> void:
	Save.data["stats"] = {"n": {"tables": 7, "hands": 31, "runs": 4, "runs_won": 0, "dailies": 2, "goal_points": 3}}
	Save.data["first_run_done"] = true
	Save.data["best_table"] = 4
	Save.data["best_hand"] = 412


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame
