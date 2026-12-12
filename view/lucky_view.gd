class_name LuckyView
extends VBoxContainer
## Roll, hold, score and shop screens around a RunState.

signal finished(won: bool, stars: int, text: String)

const DIE_SIZE: float = 190.0

var run: RunState
var accent: Color = Color.WHITE
var _table: Label
var _score: Label
var _bar: ProgressBar
var _stats: Label
var _charms: HFlowContainer
var _stage: VBoxContainer
var _dice: Array[DieView] = []
var _preview: Label
var _note: Label
var _reroll: Button
var _play: Button


func setup(def: RunDef, seed: int, accent_colour: Color) -> void:
	run = RunState.new(def, seed)
	accent = accent_colour


func _ready() -> void:
	add_theme_constant_override("separation", Ui.GAP)
	var top: HBoxContainer = Ui.hbox()
	_table = Ui.label("", Ui.FONT, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	_table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_score = Ui.label("", Ui.FONT, Ui.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	_score.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_table)
	top.add_child(_score)
	add_child(top)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 28)
	_bar.add_theme_stylebox_override("background", Ui.box(Ui.PANEL, 14))
	_bar.add_theme_stylebox_override("fill", Ui.box(accent, 14))
	add_child(_bar)
	_stats = Ui.label("", Ui.FONT_SMALL, Ui.MUTED)
	add_child(_stats)
	_charms = HFlowContainer.new()
	_charms.add_theme_constant_override("h_separation", 12)
	_charms.add_theme_constant_override("v_separation", 12)
	add_child(_charms)
	_stage = Ui.vbox(Ui.GAP * 2)
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_stage)
	_show_roll(false)


func _refresh_head() -> void:
	_table.text = "Table %d/%d" % [mini(run.table + 1, run.def.targets.size()), run.def.targets.size()]
	_score.text = "%d / %d" % [run.table_score, run.target()]
	_bar.max_value = run.target()
	_bar.value = mini(run.table_score, run.target())
	if run.phase == RunState.Phase.SHOP:
		_table.text = "Table %d cleared" % run.table
		_score.text = "Next: %d" % run.target()
		_bar.value = 0
	_stats.text = "Hands %d   Rerolls %d   Coins %d" % [run.hands_left, run.rerolls_left, run.coins]
	Ui.clear(_charms)
	for c: CharmDef in run.charms:
		var p: PanelContainer = Ui.panel(Ui.PANEL_HI)
		var l: Label = Ui.label("%s: %s" % [c.title, c.text], Ui.FONT_SMALL - 8, Ui.TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		p.add_child(l)
		_charms.add_child(p)


func _show_roll(after_score: bool) -> void:
	Ui.clear(_stage)
	_dice.clear()
	_stage.add_child(Ui.spacer())
	var row: HBoxContainer = Ui.hbox(8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i: int in RunState.DICE:
		var d: DieView = DieView.new()
		d.index = i
		d.accent = accent
		d.custom_minimum_size = Vector2(DIE_SIZE, DIE_SIZE * 1.25)
		d.tapped.connect(_on_die)
		row.add_child(d)
		_dice.append(d)
	_stage.add_child(row)
	_stage.add_child(Ui.label("Tap dice to hold them, then reroll the rest.", Ui.FONT_SMALL, Ui.MUTED))
	_preview = Ui.label("", Ui.FONT_BIG, Ui.TEXT)
	_stage.add_child(_preview)
	_note = Ui.label("", Ui.FONT_SMALL, Ui.GOOD)
	_stage.add_child(_note)
	_stage.add_child(Ui.spacer())
	var buttons: HBoxContainer = Ui.hbox()
	_reroll = Ui.button("", _on_reroll)
	_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_play = Ui.button("Score hand", _on_play)
	_play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_reroll)
	buttons.add_child(_play)
	_stage.add_child(buttons)
	if after_score and not run.last.is_empty():
		_note.text = "Last hand: %s for %d" % [run.last["title"], run.last["total"]]
	_refresh_roll(true)


func _refresh_roll(rolled: bool) -> void:
	_refresh_head()
	var p: Dictionary = run.preview()
	var dice: Array[int] = p["dice"]
	for i: int in _dice.size():
		_dice[i].show_face(run.faces[i], run.held[i], dice.has(i), rolled and not run.held[i])
	_preview.text = "%s  %d x %s = %d" % [p["title"], p["chips"], _num(float(p["mult"])), p["total"]]
	_reroll.text = "Reroll (%d)" % run.rerolls_left
	_reroll.disabled = run.rerolls_left <= 0 or run.held_count() == RunState.DICE


func _num(x: float) -> String:
	return str(int(x)) if is_equal_approx(x, floorf(x)) else "%.2f" % x


func _on_die(i: int) -> void:
	run.toggle_hold(i)
	Sfx.play("tap")
	_refresh_roll(false)


func _on_reroll() -> void:
	if run.reroll():
		Sfx.buzz()
		_refresh_roll(true)


func _on_play() -> void:
	var res: Dictionary = run.play_hand()
	Sfx.play("good" if int(res.get("total", 0)) > 0 else "tap")
	match run.phase:
		RunState.Phase.ROLL:
			_show_roll(true)
		RunState.Phase.SHOP:
			Sfx.play("coin")
			_show_shop(res)
		_:
			_finish()


func _finish() -> void:
	var won: bool = run.phase == RunState.Phase.WON
	var cleared: int = run.table
	if cleared > int(Save.get_value("best_table", 0)):
		Save.set_value("best_table", cleared)
	if run.best_hand > int(Save.get_value("best_hand", 0)):
		Save.set_value("best_hand", run.best_hand)
	var stars: int = 3 if won else 0
	var text: String = "Tables cleared: %d of %d\nBest hand: %d\nSeed %d" % [cleared, run.def.targets.size(), run.best_hand, run.seed]
	finished.emit(won, stars, text)


func _show_shop(res: Dictionary) -> void:
	Ui.clear(_stage)
	_refresh_head()
	_stage.add_child(Ui.label("Table cleared with %s for %d" % [res.get("title", ""), res.get("total", 0)], Ui.FONT, Ui.GOOD))
	_stage.add_child(Ui.label("Charm shop", Ui.FONT_BIG, accent))
	for i: int in run.offers.size():
		var c: CharmDef = run.offers[i]
		var idx: int = i
		_stage.add_child(_card(c, "Buy %d" % c.price, func() -> void:
			if run.buy(idx):
				Sfx.play("coin")
			else:
				Sfx.play("bad")
			_show_shop(res), run.coins < c.price or run.charms.size() >= run.def.max_charms))
	if not run.charms.is_empty():
		_stage.add_child(Ui.label("Your charms (%d/%d)" % [run.charms.size(), run.def.max_charms], Ui.FONT_SMALL, Ui.MUTED))
		for i: int in run.charms.size():
			var c: CharmDef = run.charms[i]
			var idx: int = i
			_stage.add_child(_card(c, "Sell %d" % (c.price / 2), func() -> void:
				run.sell(idx)
				_show_shop(res), false))
	_stage.add_child(Ui.spacer())
	var row: HBoxContainer = Ui.hbox()
	var reroll: Button = Ui.button("New charms (%d)" % run.def.shop_reroll_price, func() -> void:
		run.reroll_shop()
		_show_shop(res))
	reroll.disabled = run.coins < run.def.shop_reroll_price
	reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var star: Button = Ui.button("Star face (%d)" % run.def.star_face_price, func() -> void:
		var d: int = run.buy_star_face()
		if d >= 0:
			Sfx.play("coin")
		_show_shop(res))
	star.disabled = run.coins < run.def.star_face_price
	star.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(reroll)
	row.add_child(star)
	_stage.add_child(row)
	_stage.add_child(Ui.button("Next table: %d" % run.def.targets[run.table], func() -> void:
		run.leave_shop()
		_show_roll(false)))


func _card(c: CharmDef, action: String, on_press: Callable, disabled: bool) -> PanelContainer:
	var p: PanelContainer = Ui.panel()
	var row: HBoxContainer = Ui.hbox()
	var text: VBoxContainer = Ui.vbox(4)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_child(Ui.label(c.title, Ui.FONT, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(Ui.label(c.text, Ui.FONT_SMALL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(text)
	var b: Button = Ui.button(action, on_press, 240)
	b.disabled = disabled
	row.add_child(b)
	p.add_child(row)
	return p
