extends Shell

var def: RunDef = load("res://data/run.tres")


func app_title() -> String:
	return "Lucky Rolls"


func tagline() -> String:
	return "Roll, hold and score. Beat every table with the right charms."


func accent() -> Color:
	return Color("#b07cf0")


func play_label() -> String:
	return "New run"


func title_extras(box: VBoxContainer) -> void:
	var best: int = int(Save.get_value("best_table", 0))
	if best > 0:
		box.add_child(Ui.label("Best: %d tables, top hand %d" % [best, int(Save.get_value("best_hand", 0))], Ui.FONT, Ui.GOLD))


func make_game(_level: int) -> Control:
	var view: LuckyView = LuckyView.new()
	view.setup(def, int(Time.get_unix_time_from_system() * 1000.0) % 1000000007, accent())
	return view
