extends Shell

var def: RunDef = load("res://data/run.tres")
## What the next start_game builds: "new", "continue", "daily" or "practice".
var _mode: String = "new"
## The date a practice run replays.
var _practice_key: String = ""
var _perf: Label


func app_title() -> String:
	return "Lucky Rolls"


func tagline() -> String:
	return "" if _opened_before() else "Roll, hold and score. Beat every table with the right charms."


## A brand new player goes straight to the first table; the title comes after.
func first_screen() -> void:
	_sync_perf()
	if not _opened_before() and _saved_run() == null:
		_mode = "new"
		start_game(0)
	else:
		show_title()


## True once a run has been finished, including on saves from before 1.2.
func _opened_before() -> bool:
	if bool(Save.get_value("first_run_done", false)) or int(Save.get_value("best_table", 0)) > 0:
		return true
	return not (Save.get_value("daily", {}) as Dictionary).is_empty() or Stats.saved_counters().has("runs")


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
	var today: String = Daily.key(Daily.today())
	var last: String = str(Save.get_value("last_open", ""))
	if last != "" and Streak.day_number(today) - Streak.day_number(last) >= 2:
		box.add_child(Ui.label(Str.WELCOME_BACK, Look.CAPTION, Ui.GOOD))
	if last != today:
		Save.set_value("last_open", today)


func title_buttons(box: VBoxContainer) -> void:
	var saved: RunState = _saved_run()
	if saved != null:
		var where: String = Str.SHOP_TITLE if saved.phase == RunState.Phase.SHOP else Str.TABLE_OF % [saved.table + 1, def.targets.size()]
		box.add_child(Ui.button(Str.CONTINUE % where, func() -> void:
			_mode = "continue"
			start_game(0)))
	if not _opened_before():
		return
	var p: Progress = Progress.live()
	var today: String = p.today
	var daily_text: String = Str.DAILY_RUN
	if p.streak.done_on(today) or _daily_result(today).size() > 0:
		daily_text = Str.DAILY_DONE_BTN
	elif p.streak.shown(today) > 0:
		daily_text = Str.DAILY_STREAK_BTN % p.streak.shown(today)
	box.add_child(_secondary(daily_text, show_daily))
	box.add_child(_secondary(Str.GOALS_BTN % [p.goals.done_count(), DailyGoals.COUNT], show_goals))


func title_more_buttons(box: VBoxContainer) -> void:
	if not _opened_before():
		box.add_child(_secondary(Str.HOW_TO_PLAY, show_help))
		return
	var row: HBoxContainer = Ui.hbox(Ui.GAP / 2)
	for pair: Array in [[Str.LOOKS, show_looks], [Str.STATS, show_stats], [Str.AWARDS, show_awards], [Str.HELP_SHORT, show_help]]:
		var b: Button = _secondary(str(pair[0]), pair[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", Look.CAPTION)
		b.add_theme_stylebox_override("normal", _tight(Ui.PANEL_HI))
		b.add_theme_stylebox_override("hover", _tight(Ui.PANEL_HI.lightened(0.08)))
		row.add_child(b)
	box.add_child(row)


static func _tight(color: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = Ui.box(color)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	return sb


func _daily_result(key: String) -> Dictionary:
	return (Save.get_value("daily", {}) as Dictionary).get(key, {})


func on_play() -> void:
	_confirm_then("new")


## Starts a run of the given kind, first asking before a saved run is dropped.
func _confirm_then(mode: String, practice_key: String = "") -> void:
	_practice_key = practice_key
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
	var practice: bool = false
	if mode == "continue":
		var saved_run: Dictionary = Save.get_value("run", {})
		practice = bool(saved_run.get("practice", false))
		view.rerolls_used = int(saved_run.get("rerolls_used", 0))
	if run == null and mode == "daily":
		var date: Dictionary = Daily.today()
		daily = Daily.key(date)
		run = RunState.new(def, Daily.seed_for(date))
		practice = not _daily_result(daily).is_empty()
	if run == null and mode == "practice":
		daily = _practice_key
		run = RunState.new(def, Daily.seed_for(_date_of(daily)))
		practice = true
	if run == null:
		daily = ""
		run = RunState.new(def, int(Time.get_unix_time_from_system() * 1000.0) % 1000000007)
	view.setup(run, accent(), daily, practice)
	view.help_requested.connect(show_help)
	view.simple_board_offered.connect(_offer_simple_board)
	return view


static func _date_of(key: String) -> Dictionary:
	var p: PackedStringArray = key.split("-")
	return {"year": int(p[0]), "month": int(p[1]), "day": int(p[2])}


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
	box.add_child(_secondary(Str.PRIVACY, show_privacy))
	box.add_child(note)


func show_help() -> void:
	show_sheet(HelpSheet.build(def, close_sheet))


func show_privacy() -> void:
	var rows: Array[Control] = [
		Ui.label(Str.PRIVACY_TEXT, Look.CAPTION, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT),
		_secondary(Str.PRIVACY_LINK, func() -> void: OS.shell_open(Str.PRIVACY_URL)),
		Ui.label(Str.CREDITS, Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT),
		Ui.label(Str.CREDITS_TEXT, Look.CAPTION, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT),
		Ui.label(Engine.get_license_text(), Look.CAPTION - 8, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT),
	]
	_sheet(Str.PRIVACY, rows, "", 1000.0)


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
	if bool(r.get("new_table", false)):
		box.add_child(Ui.label(Str.RESULT_NEW_TABLE % int(r["table"]), Look.LABEL, Ui.GOOD))
	if bool(r.get("new_daily", false)):
		box.add_child(Ui.label(Str.RESULT_NEW_DAILY % int(r["table"]), Look.LABEL, Ui.GOOD))
	var streak: Dictionary = r.get("streak", {})
	if bool(streak.get("counted", false)):
		var s: Streak = Streak.new(Save.get_value("streak", {}))
		box.add_child(Ui.label(Str.RESULT_STREAK % [s.current, s.best], Look.LABEL, Look.CHIPS))
	if bool(r.get("practice", false)):
		box.add_child(Ui.label(Str.RESULT_PRACTICE, Look.CAPTION, Ui.MUTED))
	var lines: Array[String] = []
	for n: Dictionary in r.get("notes", []):
		var line: String = Str.note_line(n)
		if line != "" and not lines.has(line):
			lines.append(line)
	if bool(r.get("first_run", false)):
		lines.append(Str.RESULT_UNLOCKED)
	for line: String in lines.slice(0, 5):
		box.add_child(Ui.label(line, Look.CAPTION, Ui.GOOD))
	var next: Dictionary = Looks.next_unlock(Stats.saved_counters())
	if not next.is_empty():
		var have: int = int(Stats.saved_counters().get(str(next["stat"]), 0))
		box.add_child(Ui.label(Str.RESULT_NEXT_LOOK % Str.look_name(str(next["id"])), Look.CAPTION, Ui.MUTED))
		var bar: ScoreMeter = ScoreMeter.new()
		bar.target = int(next["need"])
		bar.set_value(mini(have, int(next["need"])), false)
		bar.accessibility_name = Str.LOOK_LOCKED % [Str.unlock_text(next), have, int(next["need"])]
		box.add_child(bar)
	var charms: String = str(r["charms"])
	box.add_child(Ui.label(Str.CHARMS_HELD % (charms if charms != "" else Str.NO_CHARMS), Look.CAPTION, Ui.MUTED))
	box.add_child(Ui.label(Str.SEED % int(r["seed"]), Look.CAPTION, Ui.MUTED))
	if bool(r.get("scored_daily", false)):
		box.add_child(_copy_button(str(r["daily_key"]), int(r["table"]), int(r["tables"]), int(r["best_hand"]), won))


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


# --- sheets ----------------------------------------------------------------

## A sheet with a heading, rows that scroll when they are many, and a Close button.
func _sheet(title: String, rows: Array[Control], intro: String = "", tall: float = 0.0) -> void:
	var box: VBoxContainer = Ui.vbox(Ui.GAP)
	box.add_child(Ui.label(title, Ui.FONT_BIG - 8, Ui.TEXT))
	if intro != "":
		box.add_child(Ui.label(intro, Look.CAPTION, Ui.MUTED))
	var list: VBoxContainer = Ui.vbox(14)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for r: Control in rows:
		list.add_child(r)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(740, tall if tall > 0.0 else minf(1150.0, 150.0 * rows.size()))
	scroll.add_child(list)
	box.add_child(scroll)
	var close: Button = Ui.button(Str.CLOSE, close_sheet)
	box.add_child(close)
	show_sheet(box)
	var first: Control = close
	for r: Control in rows:
		var b: Button = r as Button
		if b == null:
			b = r.find_child("*", true, false) as Button
		if b != null and not b.disabled:
			first = b
			break
	first.grab_focus.call_deferred()


## A card row: an optional picture or colour swatch, bold line, muted line, an optional
## button on the right.
func _row(head: String, sub: String, head_color: Color = Ui.TEXT, action: Button = null, swatch: Color = Color(0, 0, 0, 0), picture: Texture2D = null) -> PanelContainer:
	var p: PanelContainer = Ui.panel(Ui.PANEL_HI)
	var h: HBoxContainer = Ui.hbox(18)
	if picture != null:
		h.add_child(Art.view(picture, 88.0))
	elif swatch.a > 0.0:
		var sw: Panel = Panel.new()
		sw.custom_minimum_size = Vector2(64, 64)
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var sb: StyleBoxFlat = Ui.box(swatch, 16)
		sb.border_color = Ui.MUTED
		sb.set_border_width_all(2)
		sw.add_theme_stylebox_override("panel", sb)
		h.add_child(sw)
	var v: VBoxContainer = Ui.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(Ui.label(head, Look.LABEL, head_color, HORIZONTAL_ALIGNMENT_LEFT))
	if sub != "":
		v.add_child(Ui.label(sub, Look.CAPTION - 2, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	if action != null:
		action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(action)
	p.add_child(h)
	return p


func _small_button(text: String, on_press: Callable) -> Button:
	var b: Button = Ui.button(text, on_press)
	b.custom_minimum_size = Vector2(180, 96)
	b.add_theme_font_size_override("font_size", Look.CAPTION)
	return b


func show_daily() -> void:
	var p: Progress = Progress.live()
	var today: String = p.today
	var rows: Array[Control] = []
	var shown: int = p.streak.shown(today)
	rows.append(_row(Str.STREAK_LINE % [shown, p.streak.best, p.stats.count("days")], Str.FREEZES_READY % p.streak.freezes, Look.CHIPS))
	var res: Dictionary = _daily_result(today)
	if res.is_empty():
		rows.append(Ui.button(Str.PLAY_TODAY, func() -> void:
			close_sheet()
			_confirm_then("daily")))
	else:
		rows.append(_row(Str.TODAY_RESULT % [int(res.get("table", 0)), def.targets.size()], Str.BEST_HAND % int(res.get("hand", 0)), Ui.GOOD,
			_copy_button(today, int(res.get("table", 0)), def.targets.size(), int(res.get("hand", 0)), bool(res.get("won", false)))))
		rows.append(_secondary(Str.PRACTICE_TODAY, func() -> void:
			close_sheet()
			_confirm_then("daily")))
	rows.append(Ui.label(Str.PAST_DAILIES, Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	for key: String in DailyRecord.past_days(today, 7):
		var r: Dictionary = _daily_result(key)
		var text: String = Str.DAY_RESULT % [key, int(r.get("table", 0)), def.targets.size()] if not r.is_empty() else Str.DAY_OPEN % key
		var k: String = key
		rows.append(_row(text, "", Ui.TEXT, _small_button(Str.PLAY_SHORT, func() -> void:
			close_sheet()
			_confirm_then("practice", k))))
	_sheet(Str.DAILY_TITLE, rows, Str.DAILY_BODY)


func _copy_button(key: String, table: int, tables: int, hand: int, won: bool) -> Button:
	var b: Button = _small_button(Str.COPY_RESULT, func() -> void: pass)
	b.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(Str.share_text(key, table, tables, hand, won))
		b.text = Str.COPIED_SHORT
		b.accessibility_name = Str.COPIED)
	return b


func show_goals() -> void:
	var p: Progress = Progress.live()
	var rows: Array[Control] = []
	for k: int in p.goals.ids.size():
		var id: String = p.goals.ids[k]
		var g: Dictionary = DailyGoals.def(id)
		var done: bool = p.goals.is_done(id)
		var sub: String = Str.GOAL_DONE if done else Str.GOAL_PROGRESS % [p.goals.count_of(id), int(g["need"])]
		var swap: Button = null
		if p.goals.can_swap(k):
			var idx: int = k
			swap = _small_button(Str.SWAP, func() -> void:
				var q: Progress = Progress.live()
				if q.goals.swap(idx):
					q.store()
				show_goals())
		rows.append(_row(str(Str.GOAL_TEXT.get(id, id)), sub, Ui.GOOD if done else Ui.TEXT, swap))
	if p.goals.swapped:
		rows.append(Ui.label(Str.SWAP_USED, Look.CAPTION, Ui.MUTED))
	p.store()
	_sheet(Str.GOALS_TITLE, rows, Str.GOALS_BODY, 600.0)


func show_looks() -> void:
	var counters: Dictionary = Stats.saved_counters()
	var equipped: Dictionary = Looks.sanitize(Save.get_value("looks", {}), counters)
	var rows: Array[Control] = []
	rows.append(Ui.label(Str.LOOK_POINTS % int(counters.get("goal_points", 0)), Look.LABEL, Look.CHIPS, HORIZONTAL_ALIGNMENT_LEFT))
	for slot: String in Looks.SLOTS:
		rows.append(Ui.label(str(Str.SLOT_NAMES[slot]), Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
		for it: Dictionary in Looks.in_slot(slot):
			var id: String = str(it["id"])
			var open: bool = Looks.is_unlocked(id, counters)
			var action: Button = null
			var sub: String = ""
			if not open:
				var have: int = mini(int(counters.get(str(it["stat"]), 0)), int(it["need"]))
				sub = Str.LOOK_LOCKED % [Str.unlock_text(it), have, int(it["need"])]
			elif str(equipped[slot]) == id:
				sub = Str.IN_USE
			else:
				var pick: String = id
				var s: String = slot
				action = _small_button(Str.USE, func() -> void:
					var eq: Dictionary = Looks.sanitize(Save.get_value("looks", {}), Stats.saved_counters())
					eq[s] = pick
					Save.set_value("looks", eq)
					show_looks())
			# Locked looks show as a grey silhouette until earned.
			var swatch: Color = Color(str(it["color"])) if open else Ui.PANEL
			rows.append(_row(Str.look_name(id), sub, Ui.TEXT if open else Ui.MUTED, action, swatch))
	_sheet(Str.LOOKS_TITLE, rows, Str.LOOKS_BODY)


func show_stats() -> void:
	var p: Progress = Progress.live()
	var rows: Array[Control] = []
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 8)
	var add: Callable = func(name: String, value: String) -> void:
		var l: Label = Ui.label(name, Look.CAPTION, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(l)
		var v: Label = Ui.label(value, Look.LABEL, Ui.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		v.autowrap_mode = TextServer.AUTOWRAP_OFF
		grid.add_child(v)
	add.call(Str.STREAK_NOW, str(p.streak.shown(p.today)))
	add.call(Str.STREAK_BEST, str(p.streak.best))
	for pair: Array in Str.STAT_ROWS:
		add.call(str(pair[0]), str(p.stats.count(str(pair[1]))))
	var fav: String = p.stats.favourite_charm()
	add.call(Str.FAVOURITE, _charm_title(fav) if fav != "" else "-")
	rows.append(grid)
	rows.append(Ui.label(Str.TABLE_BESTS, Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	var bests: Array[String] = []
	for t: int in range(1, def.targets.size() + 1):
		bests.append("%d: %d" % [t, p.stats.table_best(t)])
	rows.append(Ui.label("   ".join(bests), Look.CAPTION, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	rows.append(_secondary(Str.CHARM_BOOK, show_charm_book))
	rows.append(Ui.label(Str.RECENT_RUNS, Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	var hist: Array = p.stats.history()
	if hist.is_empty():
		rows.append(Ui.label(Str.NO_RUNS, Look.CAPTION, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	for h: Dictionary in hist:
		var tags: String = (Str.RUN_WON_TAG if bool(h.get("won", false)) else "") + (Str.RUN_DAILY_TAG if bool(h.get("daily", false)) else "")
		rows.append(Ui.label(Str.RUN_ROW % [str(h.get("date", "")), int(h.get("table", 0)), def.targets.size(), tags, str(h.get("seed", ""))], Look.CAPTION - 2, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	_sheet(Str.STATS_TITLE, rows, "", 1150.0)


func _charm_title(id: String) -> String:
	for c: CharmDef in def.charms:
		if c.id == id:
			return c.title
	return id


func show_charm_book() -> void:
	var p: Progress = Progress.live()
	var rows: Array[Control] = []
	for c: CharmDef in def.charms:
		var e: Dictionary = p.stats.charm(c.id)
		if e.is_empty():
			rows.append(_row(Str.BOOK_UNSEEN, "", Ui.MUTED, null, Ui.PANEL))
		else:
			rows.append(_row(c.title, "%s\n%s" % [c.text, Str.BOOK_ROW % [int(e.get("seen", 0)), int(e.get("owned", 0)), int(e.get("best", 0))]], Ui.TEXT, null, Color(0, 0, 0, 0), Art.charm(c.id)))
	_sheet(Str.CHARM_BOOK, rows, Str.BOOK_BODY)


func show_awards() -> void:
	var counters: Dictionary = Stats.saved_counters()
	var rows: Array[Control] = []
	for a: Dictionary in Achievements.LIST:
		var t: int = Achievements.tier(a, counters)
		var tiers: int = (a["tiers"] as Array).size()
		var have: int = int(counters.get(str(a["stat"]), 0))
		var head: String = Str.award_title(str(a["id"]))
		if t > 0:
			head += " · " + Str.TIERS[t]
		var sub: String = Str.AWARD_MAX if t >= tiers else Str.AWARD_ROW % [Str.award_text(str(a["id"]), Achievements.next_need(a, counters)), mini(have, Achievements.next_need(a, counters)), Achievements.next_need(a, counters)]
		rows.append(_row(head, sub, Look.CHIPS if t > 0 else Ui.TEXT, null, Color(0, 0, 0, 0), Art.medal(t)))
	_sheet(Str.AWARDS_TITLE % [Achievements.earned_tiers(counters), Achievements.total_tiers()], rows)


# --- graphics ---------------------------------------------------------------

## Asked once, when even the Saver level stays slow: offer the flat table, never switch alone.
func _offer_simple_board() -> void:
	Save.set_value("simple_offer", "asked")
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.add_child(Ui.label(Str.SIMPLE_OFFER, Ui.FONT, Ui.TEXT))
	var use: Button = Ui.button(Str.USE_SIMPLE, func() -> void:
		Save.set_value("graphics", "simple")
		Save.set_value("simple_offer", "yes")
		close_sheet()
		var view: LuckyView = _game as LuckyView
		if view != null:
			view.rebuild_board())
	box.add_child(use)
	box.add_child(_secondary(Str.KEEP_3D, func() -> void:
		Save.set_value("simple_offer", "no")
		close_sheet()))
	show_sheet(box)
	use.grab_focus.call_deferred()


func version_tapped() -> void:
	Save.set_value("perf_overlay", not bool(Save.get_value("perf_overlay", false)))
	_sync_perf()


func _sync_perf() -> void:
	var on: bool = OS.is_debug_build() and bool(Save.get_value("perf_overlay", false))
	if on and _perf == null:
		var layer: CanvasLayer = CanvasLayer.new()
		layer.layer = 50
		add_child(layer)
		_perf = Ui.label("", Look.CAPTION - 8, Ui.GOOD, HORIZONTAL_ALIGNMENT_LEFT)
		_perf.position = Vector2(16, 8)
		_perf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_perf)
	if _perf != null:
		_perf.get_parent().visible = on


func _process(_delta: float) -> void:
	if _perf != null and _perf.get_parent().visible and Engine.get_process_frames() % 15 == 0:
		_perf.text = Str.PERF_LINE % [
			int(Engine.get_frames_per_second()),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		]
