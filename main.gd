extends Shell

var def: RunDef = load("res://data/run.tres")
## What the next start_game builds: "new", "continue" or "daily".
var _mode: String = "new"


func app_title() -> String:
	return "Lucky Rolls"


func tagline() -> String:
	return "Roll, hold and score. Beat every table with the right charms."


func accent() -> Color:
	return Look.MULT


func play_label() -> String:
	return Str.NEW_RUN


func title_art(box: VBoxContainer) -> void:
	if not Save.simple_board():
		box.add_child(TitleDie.new())
		return
	var dice: MiniDice = MiniDice.make([5, Scorer.STAR, 6], 150.0)
	dice.gap = 30.0
	dice.tilt = true
	dice.custom_minimum_size = Vector2(0, 190)
	box.add_child(dice)


func title_extras(box: VBoxContainer) -> void:
	var best: int = int(Save.get_value("best_table", 0))
	if best > 0:
		box.add_child(Ui.label(Str.BEST % [best, def.targets.size(), int(Save.get_value("best_hand", 0))], Look.LABEL, Look.CHIPS))
	var days: Dictionary = Save.get_value("daily", {})
	var today: Dictionary = days.get(Daily.key(Daily.today()), {})
	if not today.is_empty():
		box.add_child(Ui.label(Str.DAILY_BEST % [int(today.get("table", 0)), def.targets.size()], Look.CAPTION, Ui.MUTED))


func title_buttons(box: VBoxContainer) -> void:
	var saved: RunState = _saved_run()
	if saved == null:
		return
	var where: String = Str.SHOP_TITLE if saved.phase == RunState.Phase.SHOP else Str.TABLE_OF % [saved.table + 1, def.targets.size()]
	box.add_child(Ui.button(Str.CONTINUE % where, func() -> void:
		_mode = "continue"
		start_game(0)))


func title_more_buttons(box: VBoxContainer) -> void:
	box.add_child(_secondary(Str.DAILY_RUN, func() -> void: _confirm_then("daily")))
	box.add_child(_secondary(Str.HOW_TO_PLAY, show_help))


func on_play() -> void:
	_confirm_then("new")


## Starts a run of the given kind, first asking before a saved run is dropped.
func _confirm_then(mode: String) -> void:
	var saved: RunState = _saved_run()
	if saved == null:
		_mode = mode
		start_game(0)
		return
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.add_child(Ui.label(Str.START_OVER_Q, Ui.FONT_BIG))
	box.add_child(Ui.label(Str.START_OVER_BODY % (Str.TABLE_OF % [saved.table + 1, def.targets.size()]), Look.BODY, Ui.MUTED))
	var keep: Button = Ui.button(Str.KEEP_RUN, close_sheet)
	box.add_child(keep)
	box.add_child(_secondary(Str.START_OVER, func() -> void:
		close_sheet()
		Save.clear_value("run")
		_mode = mode
		start_game(0)))
	show_sheet(box)
	keep.grab_focus.call_deferred()


func game_title(_level: int) -> String:
	return Str.TABLE_OF % [1, def.targets.size()]


func top_bar_action() -> Control:
	return IconButton.make("help", Str.HOW_TO_PLAY, show_help)


func make_game(_level: int) -> Control:
	var view: LuckyView = LuckyView.new()
	var mode: String = _mode
	_mode = "new"
	var run: RunState = null
	var daily: String = ""
	if mode == "continue":
		run = _saved_run()
		var saved: Dictionary = Save.get_value("run", {})
		daily = str(saved.get("daily", ""))
	if run == null and mode == "daily":
		var date: Dictionary = Daily.today()
		daily = Daily.key(date)
		run = RunState.new(def, Daily.seed_for(date))
	if run == null:
		daily = ""
		run = RunState.new(def, int(Time.get_unix_time_from_system() * 1000.0) % 1000000007)
	view.setup(run, accent(), daily)
	view.help_requested.connect(show_help)
	return view


func settings_extras(box: VBoxContainer) -> void:
	box.add_child(toggle(Str.REDUCE_MOTION, "reduce_motion", false))
	box.add_child(choice_row(Str.GRAPHICS, func() -> String: return Graphics.label(Save.graphics()), func() -> void:
		Save.set_value("graphics", Graphics.next_choice(Save.graphics()))))
	box.add_child(choice_row(Str.SHAKE, func() -> String: return str(Str.SHAKE_NAMES.get(_shake(), "")), func() -> void:
		var order: Array[String] = ["full", "low", "off"]
		Save.set_value("shake", order[(order.find(_shake()) + 1) % order.size()])))
	var note: Label = Ui.label("", Look.CAPTION, Ui.GOOD)
	box.add_child(_secondary(Str.SHOW_TIPS, func() -> void:
		Save.set_value("tip_step", 0)
		note.text = Str.TIPS_RESET))
	box.add_child(_secondary(Str.HOW_TO_PLAY, show_help))
	box.add_child(note)


func show_help() -> void:
	show_sheet(HelpSheet.build(def, close_sheet))


func result_head(won: bool) -> String:
	if won:
		return Str.RUN_WON
	var view: LuckyView = _game as LuckyView
	var table: int = int(view.result.get("table", 0)) if view != null else 0
	return Str.RUN_OVER % (table + 1)


func result_body(box: VBoxContainer, won: bool, text: String) -> void:
	var view: LuckyView = _game as LuckyView
	if view == null or view.result.is_empty():
		super.result_body(box, won, text)
		return
	var r: Dictionary = view.result
	var track: TableTrack = TableTrack.new()
	track.total = int(r["tables"])
	track.playing = false
	track.cleared = int(r["table"])
	box.add_child(track)
	box.add_child(Ui.label(Str.CLEARED_OF % [int(r["table"]), int(r["tables"])], Look.BODY, Ui.TEXT))
	box.add_child(Ui.label(Str.BEST_HAND % int(r["best_hand"]), Look.BODY, Look.CHIPS))
	if bool(r["new_best"]):
		box.add_child(Ui.label(Str.NEW_BEST, Look.LABEL, Ui.GOOD))
	var charms: String = str(r["charms"])
	box.add_child(Ui.label(Str.CHARMS_HELD % (charms if charms != "" else Str.NO_CHARMS), Look.CAPTION, Ui.MUTED))
	box.add_child(Ui.label(Str.SEED % int(r["seed"]), Look.CAPTION, Ui.MUTED))


func again_label() -> String:
	return Str.NEW_RUN


func _saved_run() -> RunState:
	var saved: Dictionary = Save.get_value("run", {})
	if not saved.has("snap"):
		return null
	var run: RunState = RunSnapshot.from_dict(def, saved["snap"])
	if run == null or run.phase == RunState.Phase.WON or run.phase == RunState.Phase.OVER:
		return null
	return run


func _shake() -> String:
	return str(Save.get_value("shake", "full"))


## A settings row that steps through choices on each press. label: the current choice.
func choice_row(text: String, label: Callable, step: Callable) -> Button:
	var b: Button = _secondary("", func() -> void: pass)
	var refresh: Callable = func() -> void:
		b.text = text % str(label.call())
	refresh.call()
	b.pressed.connect(func() -> void:
		step.call()
		refresh.call())
	return b


func _secondary(text: String, on_press: Callable) -> Button:
	var b: Button = Ui.button(text, on_press)
	b.add_theme_stylebox_override("normal", Ui.box(Ui.PANEL_HI))
	b.add_theme_stylebox_override("hover", Ui.box(Ui.PANEL_HI.lightened(0.08)))
	for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(key, Ui.TEXT)
	return b
