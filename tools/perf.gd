extends Node
## Prints draw calls and triangles for three table states, against the 1.2.0 budget.
## Run under xvfb with OpenGL 3 (tools/perf.sh). Frame times on a software renderer mean
## nothing; the counts do.

const BUDGET_DRAWS: int = 90
const BUDGET_TRIS: int = 60000


func _ready() -> void:
	Save.data = {"version": 1, "stars": {}, "sound": false, "haptics": false, "tip_step": 3, "graphics": OS.get_environment("GFX") if OS.get_environment("GFX") != "" else "high"}
	var main: Node = load("res://main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await _frames(10)
	var def: RunDef = load("res://data/run.tres")
	var lines: Array[String] = []
	for state: String in ["table", "held", "busiest"]:
		main.call("start_game", 0)
		await _frames(5)
		var view: LuckyView = main.get("_game")
		var run: RunState = RunState.new(def, 777)
		for k: int in (5 if state == "busiest" else 2):
			run.charms.append(def.charms[k])
		for i: int in 5:
			run.faces[i] = 6 if state == "busiest" else [2, 3, 5, 5, 1][i]
			run.held[i] = state == "held" and i < 3
		view.run = run
		view.call("_refresh_charms")
		view.call("_show_roll", false)
		await _frames(50)
		if state == "busiest":
			Engine.time_scale = 0.2
			view.call("_on_play")
			await _frames(40)
		await _frames(3)
		var draws: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var tris: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var board: DiceStage3D = view.board() as DiceStage3D
		var nodes: String = "flat board" if board == null else "mesh nodes %d  materials %d" % [board.mesh_node_count(), board.material_count()]
		lines.append("%-8s draws %3d/%d  tris %6d/%d  %s" % [state, draws, BUDGET_DRAWS, tris, BUDGET_TRIS, nodes])
		Engine.time_scale = 1.0
	for l: String in lines:
		print(l)
	get_tree().quit()


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame
