class_name LuckyView
extends VBoxContainer
## The table: HUD, charm slots, felt with dice, readout and actions; the charm shop between tables.

signal finished(won: bool, stars: int, text: String)
signal title_changed(text: String)
signal help_requested
## Even the Saver level is slow on this phone: the shell may offer the simple board once.
signal simple_board_offered

const TIP_DONE: int = 3
## With reduce motion the whole score shows at once; it then stays this long to be read.
const READ_TIME: float = 1.1

var run: RunState
var accent: Color = Look.MULT
var daily_key: String = ""
## A daily already scored today, or a past daily: played for fun, the result is not kept.
var practice: bool = false
var progress: Progress
## Rerolls spent on the current table, for goals and awards about clean tables.
var rerolls_used: int = 0
## Filled when the run ends: won, table, tables, best_hand, charms, seed, new_best, daily.
var result: Dictionary = {}

var _track: TableTrack
var _score_l: Label
var _target_l: Label
var _meter: ScoreMeter
var _hands: Pips
var _rerolls_l: Label
var _coins_l: Label
var _charm_row: HBoxContainer
var _tiles: Array[CharmTile] = []
var _stage: VBoxContainer
var _board: DiceStage
var _coach: PanelContainer
var _coach_l: Label
var _banner: VBoxContainer
var _last_l: Label
var _readout: Button
var _counter_row: HBoxContainer
var _hand_l: Label
var _formula: HBoxContainer
var _chips_l: Label
var _mult_l: Label
var _total_l: Label
var _status_l: Label
var _reroll: Button
var _play: Button
var _busy: bool = false
var _tween: Tween
var _punches: Dictionary = {}
var _landing: int = 0
var _anim_chips: int = 0
var _anim_mult: float = 0.0
var _sell_pick: int = -1
var _shop_note: String = ""
var _earned: int = 0
## Everything earned this run (goals, looks, awards), for the results sheet.
var run_notes: Array[Dictionary] = []
var _seen_offers: Dictionary = {}
var _watch: QualityWatch
var _toast: PanelContainer


func setup(r: RunState, accent_colour: Color, daily: String = "", is_practice: bool = false) -> void:
	run = r
	accent = accent_colour
	daily_key = daily
	practice = is_practice and daily != ""
	progress = Progress.live()


func _ready() -> void:
	add_theme_constant_override("separation", 18)
	_track = TableTrack.new()
	_track.accent = accent
	add_child(_track)
	var score_row: HBoxContainer = Ui.hbox()
	_score_l = Ui.label("", Look.BODY, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	_score_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_l = Ui.label("", Look.BODY, Look.CHIPS, HORIZONTAL_ALIGNMENT_RIGHT)
	_target_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_row.add_child(_score_l)
	score_row.add_child(_target_l)
	add_child(score_row)
	_meter = ScoreMeter.new()
	add_child(_meter)
	_counter_row = _counters()
	add_child(_counter_row)
	_charm_row = Ui.hbox(14)
	add_child(_charm_row)
	_stage = Ui.vbox(Ui.GAP)
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_stage)
	if run.phase == RunState.Phase.SHOP:
		_show_shop()
	else:
		_show_roll(false)


func _counters() -> HBoxContainer:
	var row: HBoxContainer = Ui.hbox(12)
	_hands = Pips.new()
	_hands.total = run.def.hands_per_table
	_hands.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_hands)
	row.add_child(_tag(Str.HANDS, Look.CAPTION, Ui.MUTED))
	row.add_child(Ui.spacer())
	row.add_child(GlyphView.make("loop", Look.REROLL))
	_rerolls_l = _tag("", Look.LABEL, Ui.TEXT)
	_steady(_rerolls_l, "0", Look.LABEL)
	row.add_child(_rerolls_l)
	row.add_child(_tag(Str.REROLLS, Look.CAPTION, Ui.MUTED))
	row.add_child(Ui.spacer())
	row.add_child(GlyphView.make("coin", Look.CHIPS))
	_coins_l = _tag("", Look.LABEL, Ui.TEXT)
	row.add_child(_coins_l)
	row.add_child(_tag(Str.COINS, Look.CAPTION, Ui.MUTED))
	return row


## Holds a number's place at its widest, so its neighbours stay still while it changes.
func _steady(l: Label, text: String, font_size: int) -> void:
	l.custom_minimum_size.x = Ui.steady_width(get_theme_default_font(), text, font_size)


## Makes room for the numbers a hand will count up to.
func _steady_formula(chips: int, mult: float, total: int) -> void:
	_steady(_chips_l, str(chips), Look.HEADING)
	_steady(_mult_l, Str.num(mult), Look.HEADING)
	_steady(_total_l, str(total), Look.HEADING)


## A one-line label that never wraps, for numbers and short tags.
static func _tag(text: String, size: int, color: Color) -> Label:
	var l: Label = Ui.label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l


# --- board ----------------------------------------------------------------

func _make_board() -> DiceStage:
	var b: DiceStage
	if Save.simple_board():
		b = DiceStage2D.new()
		_watch = null
	else:
		_watch = QualityWatch.new(Graphics.level(), Save.graphics() == "auto", Save.get_value("simple_offer", "") != "")
		var b3: DiceStage3D = DiceStage3D.new()
		b3.quality = Graphics.level()
		b3.look_style = table_style()
		b = b3
	b.accent = Look.HOLD
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.tapped.connect(_on_die)
	b.landed.connect(_on_landed)
	return b


func _process(delta: float) -> void:
	if _watch == null or not (_board is DiceStage3D) or not _board.is_visible_in_tree():
		return
	match _watch.record(delta * 1000.0):
		"step":
			Save.set_value("auto_level", _watch.level)
			(_board as DiceStage3D).apply_quality(_watch.level)
		"offer":
			simple_board_offered.emit()


## The equipped looks, as colours for the 3D table.
static func table_style() -> Dictionary:
	return Looks.style(Looks.sanitize(Save.get_value("looks", {}), Stats.saved_counters()))


## Takes the board out of the screen being cleared, so it survives between hands.
func _detach_board() -> void:
	if _board != null and is_instance_valid(_board) and _board.get_parent() != null:
		_board.get_parent().remove_child(_board)


## Rebuilds the board after the Graphics setting changed, keeping the run as it is.
func rebuild_board() -> void:
	if _board != null and is_instance_valid(_board):
		_detach_board()
		_board.free()
	_board = null
	if run.phase == RunState.Phase.ROLL and not _busy:
		_show_roll(false, false)


## The board in use, for tests and tools.
func board() -> DiceStage:
	return _board


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _board != null and is_instance_valid(_board) and _board.get_parent() == null:
		_board.free()


# --- head ---------------------------------------------------------------

func _refresh_head(animate_meter: bool = false) -> void:
	var n: int = run.def.targets.size()
	_track.total = n
	_track.playing = run.phase == RunState.Phase.ROLL
	_track.cleared = run.table
	_meter.target = run.target()
	if run.phase == RunState.Phase.SHOP:
		_score_l.text = Str.TABLE_CLEARED
		_target_l.text = Str.NEXT_TARGET % run.target()
		_meter.set_value(0, false)
		title_changed.emit(Str.SHOP_TITLE)
	else:
		_score_l.text = Str.SCORE % run.table_score
		_target_l.text = Str.TARGET % run.target()
		_meter.set_value(run.table_score, animate_meter)
		var t: int = mini(run.table + 1, n)
		var fmt: String = Str.TABLE_OF
		if daily_key != "":
			fmt = Str.PRACTICE_TABLE_OF if practice else Str.DAILY_TABLE_OF
		title_changed.emit(fmt % [t, n])
	_hands.total = run.def.hands_per_table
	_hands.filled = run.hands_left
	_hands.accessibility_name = "%d %s" % [run.hands_left, Str.HANDS]
	_rerolls_l.text = str(run.rerolls_left)
	_coins_l.text = str(run.coins)
	_steady(_coins_l, _coins_l.text, Look.LABEL)


func _refresh_charms() -> void:
	Ui.clear(_charm_row)
	_tiles.clear()
	if _board != null:
		_board.set_charms(run.charms)
	for i: int in run.def.max_charms:
		var c: CharmDef = run.charms[i] if i < run.charms.size() else null
		var tile: CharmTile = CharmTile.make(c)
		if c != null:
			tile.pressed.connect(func() -> void:
				Sfx.play("tap")
				_flash_status("%s: %s" % [c.title, c.text]))
		_charm_row.add_child(tile)
		_tiles.append(tile)


# --- roll ---------------------------------------------------------------

func _show_roll(after_score: bool, roll_in: bool = true) -> void:
	_detach_board()
	Ui.clear(_stage)
	if _board == null:
		_board = _make_board()
	var flat: bool = _board is DiceStage2D
	_charm_row.visible = true
	_counter_row.visible = true
	_refresh_charms()
	var felt: PanelContainer = PanelContainer.new()
	var felt_box: StyleBoxFlat = Ui.box(Look.FELT, 44)
	felt_box.border_color = Look.FELT_EDGE
	felt_box.set_border_width_all(10)
	if not flat:
		felt_box = Ui.box(Ui.BG, 44)
		felt_box.set_content_margin_all(0)
		felt.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	felt.add_theme_stylebox_override("panel", felt_box)
	felt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var inside: VBoxContainer = Ui.vbox(12)
	inside.alignment = BoxContainer.ALIGNMENT_CENTER
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach = PanelContainer.new()
	var bubble: StyleBoxFlat = Ui.box(Look.IVORY, 28)
	bubble.content_margin_top = 10
	bubble.content_margin_bottom = 10
	bubble.content_margin_left = 28
	bubble.content_margin_right = 14
	_coach.add_theme_stylebox_override("panel", bubble)
	_coach.size_flags_horizontal = Control.SIZE_FILL
	var coach_row: HBoxContainer = Ui.hbox(16)
	_coach_l = Ui.label("", Look.CAPTION + 2, Ui.BG)
	_coach_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coach_row.add_child(_coach_l)
	var got_it: Button = Button.new()
	got_it.text = Str.TIP_CLOSE
	got_it.add_theme_font_size_override("font_size", Look.CAPTION)
	got_it.custom_minimum_size = Vector2(0, 96)
	got_it.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	got_it.pressed.connect(func() -> void:
		Sfx.play("tap")
		Save.set_value("tip_step", TIP_DONE)
		_update_coach())
	coach_row.add_child(got_it)
	_coach.add_child(coach_row)
	inside.add_child(_coach)
	if flat:
		inside.add_child(_board)
	else:
		felt.add_child(_board)
		inside.alignment = BoxContainer.ALIGNMENT_BEGIN
		var gap: Control = Ui.spacer()
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(gap)
	_last_l = Ui.label("", Look.CAPTION, Ui.MUTED if flat else Ui.TEXT)
	_last_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(_last_l)
	var pad: MarginContainer = Ui.margin(inside, 24)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	felt.add_child(pad)
	_banner = Ui.vbox(8)
	_banner.alignment = BoxContainer.ALIGNMENT_CENTER
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	felt.add_child(_banner)
	_stage.add_child(felt)
	_stage.add_child(_make_readout())
	var buttons: HBoxContainer = Ui.hbox()
	_reroll = Ui.button("", _on_reroll)
	_reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Ui.raise_button(_reroll, Ui.PANEL_HI, Ui.TEXT)
	_play = _action(Str.SCORE_BTN, _on_play)
	_play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(_reroll)
	buttons.add_child(_play)
	_stage.add_child(buttons)
	if after_score and not run.last.is_empty():
		_last_l.text = Str.LAST_RESULT % [run.last["title"], run.last["total"]]
	_refresh_head()
	_board.set_final_hand(run.hands_left == 1)
	_hands.color = Look.XMULT if run.hands_left == 1 else Ui.TEXT
	_hands.queue_redraw()
	_show_dice(roll_in, roll_in)
	_update_coach()
	if _watch != null:
		_watch.reset()


## A raised button in the accent colour, for play and the shop.
func _action(text: String, on_press: Callable, min_w: float = 0.0) -> Button:
	return Ui.raise_button(Ui.button(text, on_press, min_w), accent, Ui.BG)


func _make_readout() -> Button:
	_punches.clear()
	_readout = Button.new()
	_readout.flat = true
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		_readout.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var focus: StyleBoxFlat = Ui.box(Color(0, 0, 0, 0))
	focus.border_color = Ui.TEXT
	focus.set_border_width_all(4)
	_readout.add_theme_stylebox_override("focus", focus)
	_readout.custom_minimum_size = Vector2(0, 250)
	_readout.accessibility_live = DisplayServer.LIVE_POLITE
	_readout.pressed.connect(func() -> void: help_requested.emit())
	var box: VBoxContainer = Ui.vbox(4)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand_l = Ui.label("", Look.TITLE, Ui.TEXT)
	box.add_child(_hand_l)
	var formula: HBoxContainer = Ui.hbox(14)
	_formula = formula
	formula.alignment = BoxContainer.ALIGNMENT_CENTER
	_chips_l = _tag("", Look.HEADING, Look.CHIPS)
	_mult_l = _tag("", Look.HEADING, Look.MULT)
	_total_l = _tag("", Look.HEADING, Ui.TEXT)
	_chips_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_total_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	formula.add_child(_chips_l)
	formula.add_child(_tag("×", Look.HEADING, Ui.MUTED))
	formula.add_child(_mult_l)
	formula.add_child(_tag("=", Look.HEADING, Ui.MUTED))
	formula.add_child(_total_l)
	box.add_child(formula)
	_status_l = Ui.label("", Look.CAPTION + 4, Ui.MUTED)
	box.add_child(_status_l)
	for c: Node in box.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c: Node in formula.get_children():
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_readout.add_child(box)
	return _readout


## Shows the run's dice. tumble_free rolls every die that is not held.
func _show_dice(tumble_free: bool, stagger: bool) -> void:
	var p: Dictionary = run.preview()
	var scoring: Array[int] = p["dice"]
	_landing = 0
	var k: int = 0
	for i: int in RunState.DICE:
		var roll: bool = tumble_free and not run.held[i]
		_board.set_die_faces(i, run.die_faces[i])
		_board.show_face(i, run.faces[i], run.held[i], scoring.has(i), roll, 0.05 * k if stagger else 0.0)
		if _board.is_tumbling(i):
			_landing += 1
			k += 1
	if _landing == 0:
		_update_readout()
	else:
		_hide_readout()
	_refresh_buttons()


func _on_landed(_i: int) -> void:
	Sfx.play("tick", randf_range(0.9, 1.15))
	_landing -= 1
	if _landing <= 0:
		_landing = 0
		_update_readout()
		_refresh_buttons()


func _hide_readout() -> void:
	# The sum goes blank but keeps its place, so nothing jumps when the dice land.
	_hand_l.text = "…"
	_formula.modulate.a = 0.0
	_set_status(" ", Ui.MUTED)


func _update_readout() -> void:
	if _hand_l == null:
		return
	var p: Dictionary = run.preview()
	_hand_l.text = str(p["title"])
	_chips_l.text = str(p["chips"])
	_mult_l.text = Str.num(float(p["mult"]))
	_total_l.text = str(p["total"])
	_formula.modulate.a = 1.0
	_steady_formula(int(p["chips"]), float(p["mult"]), int(p["total"]))
	var remaining: int = maxi(0, run.target() - run.table_score)
	var total: int = int(p["total"])
	if total >= remaining:
		_set_status(Str.CLEARS, Ui.GOOD)
	elif run.held_count() == RunState.DICE and run.rerolls_left > 0:
		_set_status(Str.ALL_HELD, Ui.MUTED)
	elif run.hands_left == 1:
		_set_status(Str.LAST_HAND % remaining, Look.XMULT)
	else:
		_set_status(Str.MORE_TO_CLEAR % remaining, Ui.MUTED)
	_readout.accessibility_name = "%s, %d × %s = %d. %s" % [p["title"], p["chips"], Str.num(float(p["mult"])), total, _status_l.text]
	var scoring: Array[int] = p["dice"]
	for i: int in RunState.DICE:
		if not _board.is_tumbling(i):
			_board.show_face(i, run.faces[i], run.held[i], scoring.has(i))


func _set_status(text: String, color: Color) -> void:
	_status_l.text = text
	_status_l.add_theme_color_override("font_color", color)


func _flash_status(text: String) -> void:
	if _status_l == null or not is_instance_valid(_status_l):
		return
	_set_status(text, Ui.TEXT)
	var label: Label = _status_l
	get_tree().create_timer(2.5).timeout.connect(func() -> void:
		if is_instance_valid(label) and label.text == text and not _busy:
			_update_readout())


func _refresh_buttons() -> void:
	if _reroll == null:
		return
	_reroll.text = Str.REROLL_BTN % run.rerolls_left
	_reroll.disabled = _busy or not _can_reroll()
	_play.disabled = _busy
	if _board != null:
		_board.set_disabled(_busy)


func _can_reroll() -> bool:
	return run.phase == RunState.Phase.ROLL and run.rerolls_left > 0 and run.held_count() < RunState.DICE


func _on_die(i: int) -> void:
	if _busy or run.phase != RunState.Phase.ROLL:
		return
	run.toggle_hold(i)
	Sfx.play("hold" if run.held[i] else "release")
	Sfx.haptic("select")
	_advance_tip(0)
	_save()
	_update_readout()
	_refresh_buttons()


func _on_reroll() -> void:
	if _busy:
		return
	_land_now()
	if not _can_reroll():
		_reject(_reroll)
		return
	run.reroll()
	rerolls_used += 1
	Sfx.haptic("tick")
	_advance_tip(1)
	_save()
	_refresh_head()
	_show_dice(true, true)


## Lands any dice still rolling, so a tap during a roll acts at once instead of waiting.
func _land_now() -> void:
	if _landing > 0 and _board != null:
		_board.finish_motion()
	_landing = 0


func _reject(target: Control) -> void:
	Sfx.play("bonk")
	Sfx.haptic("error")
	if target == null or Look.reduce_motion():
		return
	var x: float = target.position.x
	var t: Tween = create_tween()
	for k: int in 3:
		t.tween_property(target, "position:x", x + 12.0, 0.03)
		t.tween_property(target, "position:x", x - 12.0, 0.03)
	t.tween_property(target, "position:x", x, 0.03)


# --- scoring --------------------------------------------------------------

func _on_play() -> void:
	if _busy or run.phase != RunState.Phase.ROLL:
		return
	_land_now()
	var faces: Array[int] = run.faces.duplicate()
	var steps: Dictionary = Breakdown.steps(faces, run.def, run.charms, {"hand_index": run.hand_index, "held": run.held_count()})
	var score_before: int = run.table_score
	var target: int = run.target()
	var coins_before: int = run.coins
	run.play_hand()
	_earned = run.coins - coins_before
	_advance_tip(2)
	var used_star: bool = false
	for d: Dictionary in steps["dice"]:
		if faces[int(d["index"])] == Scorer.STAR:
			used_star = true
	progress.hand(int(steps["rank"]), int(steps["total"]), (steps["charms"] as Array).size(), used_star)
	if run.phase == RunState.Phase.SHOP or run.phase == RunState.Phase.WON:
		progress.table_beaten(run.table, run.table_score, run.hands_left, rerolls_used)
	progress.store()
	if run.phase == RunState.Phase.WON or run.phase == RunState.Phase.OVER:
		Save.clear_value("run")
	else:
		_save()
	_busy = true
	_refresh_buttons()
	_animate_score(steps, score_before, target)


func _animate_score(steps: Dictionary, score_before: int, target: int) -> void:
	var quiet: bool = Look.reduce_motion()
	var cleared: bool = score_before + int(steps["total"]) >= target
	_anim_chips = int(steps["base_chips"])
	_anim_mult = float(steps["base_mult"])
	_hand_l.text = str(steps["title"])
	_total_l.text = "…"
	_formula.modulate.a = 1.0
	_steady_formula(int(steps["chips"]), float(steps["mult"]), int(steps["total"]))
	_show_anim_numbers()
	for i: int in RunState.DICE:
		var is_scoring: bool = (steps["dice"] as Array).any(func(d: Dictionary) -> bool: return int(d["index"]) == i)
		_board.show_face(i, _board.face_of(i), false, is_scoring)
	var counted: Array[int] = []
	for d: Dictionary in steps["dice"]:
		counted.append(int(d["index"]))
	_board.score_started(counted)
	if not quiet:
		Sfx.play("step", Look.step_pitch(0))
	_tween = create_tween()
	_tween.tween_interval(Look.dur(0.14))
	var k: int = 1
	for d: Dictionary in steps["dice"]:
		var pitch: float = Look.step_pitch(k)
		_tween.tween_interval(Look.dur(0.11))
		_tween.tween_callback(func() -> void:
			_anim_chips += int(d["chips"])
			_board.bump(int(d["index"]), "+%d" % int(d["chips"]))
			_show_anim_numbers()
			_punch(_chips_l, 1.12)
			if not quiet:
				Sfx.play("step", pitch)
			Sfx.haptic("tick"))
		k += 1
	for c: Dictionary in steps["charms"]:
		var pitch: float = Look.step_pitch(k)
		_tween.tween_interval(Look.dur(0.15))
		_tween.tween_callback(func() -> void:
			var idx: int = int(c["index"])
			if idx < _tiles.size():
				_tiles[idx].pulse()
			_board.charm_fired(idx)
			var chips_moved: bool = _anim_chips != int(c["chips"])
			_anim_chips = int(c["chips"])
			_anim_mult = float(c["mult"])
			_show_anim_numbers()
			if chips_moved:
				_punch(_chips_l, 1.22)
			else:
				# The number takes the colour of the charm that moved it last.
				if idx < run.charms.size():
					_mult_l.add_theme_color_override("font_color", Look.role_color(run.charms[idx].kind))
				_punch(_mult_l, 1.22)
			if not quiet:
				Sfx.play("step", pitch)
			Sfx.haptic("tick"))
		k += 1
	var chord_root: float = Look.step_pitch(mini(k, 5)) * 0.5
	_tween.tween_interval(Look.dur(0.12))
	_tween.tween_callback(func() -> void:
		_anim_chips = int(steps["chips"])
		_anim_mult = float(steps["mult"])
		_show_anim_numbers()
		_total_l.text = str(steps["total"])
		_total_l.add_theme_color_override("font_color", Ui.GOOD if cleared else Ui.TEXT)
		_punch(_total_l, 1.35)
		Sfx.chord(chord_root)
		Sfx.haptic("success" if cleared else "thud")
		_board.hand_scored(int(steps["total"]), int(steps["rank"]), cleared)
		_score_l.text = Str.SCORE % (score_before + int(steps["total"]))
		_meter.set_value(mini(score_before + int(steps["total"]), target), true)
		_readout.accessibility_name = "%s, %d" % [steps["title"], steps["total"]])
	_tween.tween_interval(READ_TIME if quiet else 0.5)
	_tween.tween_callback(_after_score)


## A quick swell of one number in the readout. Restarts cleanly when it is hit again.
func _punch(l: Label, amount: float) -> void:
	if Look.reduce_motion():
		return
	var old: Tween = _punches.get(l)
	if old != null:
		old.kill()
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2.ONE * amount
	var t: Tween = l.create_tween()
	t.tween_property(l, "scale", Vector2.ONE, Look.BASE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_punches[l] = t


func _show_anim_numbers() -> void:
	_chips_l.text = str(_anim_chips)
	_mult_l.text = Str.num(_anim_mult)


func _after_score() -> void:
	_tween = null
	# Only now: a toast during the count would cover the charms that are firing.
	_show_notes()
	match run.phase:
		RunState.Phase.ROLL:
			_busy = false
			_show_roll(true)
		RunState.Phase.SHOP:
			_show_cleared_banner()
		_:
			_busy = false
			_finish()


func _show_cleared_banner() -> void:
	Sfx.play("coin")
	_track.cleared = run.table
	Ui.clear(_banner)
	var plate: PanelContainer = Ui.panel(Look.FELT_EDGE)
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: VBoxContainer = Ui.vbox(4)
	# Wrapping labels need a width here, or a shrunk column breaks them after every letter.
	col.custom_minimum_size = Vector2(620, 0)
	col.add_child(Ui.label(Str.TABLE_CLEARED, Look.TITLE, Ui.GOOD))
	col.add_child(Ui.label(Str.COINS_EARNED % _earned, Look.HEADING, Look.CHIPS))
	plate.add_child(Ui.margin(col, 24))
	_banner.add_child(plate)
	_banner.visible = true
	_tween = create_tween()
	if not Look.reduce_motion():
		plate.pivot_offset = plate.get_combined_minimum_size() * 0.5
		plate.scale = Vector2(0.7, 0.7)
		_tween.tween_property(plate, "scale", Vector2.ONE, Look.BASE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(READ_TIME if Look.reduce_motion() else 0.9)
	_tween.tween_callback(func() -> void:
		_tween = null
		_busy = false
		_show_shop())


func _input(event: InputEvent) -> void:
	if not _busy or _tween == null:
		return
	var press: bool = false
	if event is InputEventMouseButton:
		press = (event as InputEventMouseButton).pressed
	elif event is InputEventScreenTouch:
		press = (event as InputEventScreenTouch).pressed
	elif event is InputEventKey:
		press = (event as InputEventKey).pressed and not (event as InputEventKey).echo
	if press:
		get_viewport().set_input_as_handled()
		if _board is DiceStage3D:
			(_board as DiceStage3D).skip_effects()
		# A step may start the next tween, so keep skipping until nothing is left.
		for guard: int in 4:
			if _tween == null or not _tween.is_valid():
				break
			_tween.custom_step(30.0)


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo or _busy:
		return
	if key.keycode == KEY_H or key.keycode == KEY_QUESTION:
		help_requested.emit()
	elif run.phase == RunState.Phase.ROLL and _board != null and key.keycode >= KEY_1 and key.keycode <= KEY_5:
		_on_die(key.keycode - KEY_1)
	elif run.phase == RunState.Phase.ROLL and _board != null and key.keycode == KEY_R:
		_on_reroll()
	elif run.phase == RunState.Phase.ROLL and _board != null and key.keycode == KEY_S:
		_on_play()
	else:
		return
	get_viewport().set_input_as_handled()


# --- coach ---------------------------------------------------------------

func _update_coach() -> void:
	if _coach == null:
		return
	var step: int = int(Save.get_value("tip_step", 0))
	_coach.visible = step < TIP_DONE and run.phase == RunState.Phase.ROLL
	if _board != null:
		_board.set_hint(_coach.visible and step == 0)
	match step:
		0:
			_coach_l.text = Str.TIP_HOLD
		1:
			_coach_l.text = Str.TIP_REROLL
		2:
			_coach_l.text = Str.TIP_SCORE % run.def.hands_per_table
	if _coach.visible and not Look.reduce_motion():
		var target: Control = _reroll if step == 1 else (_play if step == 2 else null)
		if target != null:
			var t: Tween = create_tween()
			t.tween_property(target, "modulate", Color(1.3, 1.3, 1.3), Look.BASE)
			t.tween_property(target, "modulate", Color.WHITE, Look.BASE)


## Moves the coach past step `from` once the player has done it.
func _advance_tip(from: int) -> void:
	var step: int = int(Save.get_value("tip_step", 0))
	if step >= TIP_DONE:
		return
	if step <= from:
		Save.set_value("tip_step", from + 1)
		_update_coach()


# --- shop ---------------------------------------------------------------

func _show_shop() -> void:
	_detach_board()
	Ui.clear(_stage)
	var fresh: Array[String] = []
	for c: CharmDef in run.offers:
		if not _seen_offers.has(c.id):
			_seen_offers[c.id] = true
			fresh.append(c.id)
	if not fresh.is_empty():
		progress.saw_charms(fresh)
		progress.store()
	_reroll = null
	_play = null
	_hand_l = null
	_status_l = null
	_coach = null
	_charm_row.visible = false
	_counter_row.visible = false
	_refresh_head()
	var header: HBoxContainer = Ui.hbox()
	var earned: Label = _tag(Str.COINS_EARNED % _earned if _earned > 0 else Str.SHOP_TITLE, Look.LABEL, Look.CHIPS if _earned > 0 else Ui.MUTED)
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	earned.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(earned)
	var wallet: PanelContainer = Ui.panel(Ui.PANEL_HI)
	var wallet_row: HBoxContainer = Ui.hbox(12)
	wallet_row.add_child(GlyphView.make("coin", Look.CHIPS, 52.0))
	var wallet_l: Label = _tag(str(run.coins), Look.HEADING, Ui.TEXT)
	_steady(wallet_l, wallet_l.text, Look.HEADING)
	wallet_row.add_child(wallet_l)
	wallet.add_child(wallet_row)
	wallet.accessibility_name = "%d %s" % [run.coins, Str.COINS]
	wallet.focus_mode = Control.FOCUS_NONE
	wallet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(wallet)
	_stage.add_child(header)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list: VBoxContainer = Ui.vbox(18)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(_section(Str.FOR_SALE))
	var first_buy: Button = null
	for i: int in run.offers.size():
		var b: Button = _offer_card(list, i)
		if first_buy == null and not b.disabled:
			first_buy = b
	list.add_child(_section(Str.YOUR_CHARMS % [run.charms.size(), run.def.max_charms]))
	list.add_child(_owned_row())
	if _sell_pick >= 0 and _sell_pick < run.charms.size():
		var c: CharmDef = run.charms[_sell_pick]
		var sell: Button = _action(Str.SELL % [c.title, c.price / 2], func() -> void:
			run.sell(_sell_pick)
			_sell_pick = -1
			Sfx.play("coin")
			_save()
			_show_shop())
		list.add_child(sell)
	elif not run.charms.is_empty():
		list.add_child(Ui.label(Str.TAP_TO_SELL, Look.CAPTION, Ui.MUTED))
	list.add_child(_section(Str.EXTRAS))
	var extras: HBoxContainer = Ui.hbox()
	var reroll: Button = _action(Str.NEW_CHARMS % run.def.shop_reroll_price, func() -> void:
		if run.reroll_shop():
			Sfx.play("coin")
			_shop_note = ""
			_save()
		else:
			Sfx.play("bonk")
		_show_shop())
	reroll.disabled = run.coins < run.def.shop_reroll_price
	reroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var star: Button = _action(Str.STAR_FACE % run.def.star_face_price, func() -> void:
		var d: int = run.buy_star_face()
		if d >= 0:
			progress.star_face()
			progress.store()
			_show_notes()
			Sfx.play("coin")
			_shop_note = Str.STAR_ADDED % (d + 1)
			_save()
		else:
			Sfx.play("bonk")
		_show_shop())
	star.disabled = run.coins < run.def.star_face_price
	star.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	extras.add_child(reroll)
	extras.add_child(star)
	list.add_child(extras)
	var star_row: HBoxContainer = Ui.hbox(16)
	star_row.add_child(MiniDice.make([Scorer.STAR], 64.0))
	var star_text: Label = Ui.label(Str.STAR_FACE_TEXT % run.def.star_pips, Look.CAPTION, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	star_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	star_row.add_child(star_text)
	list.add_child(star_row)
	if _shop_note != "":
		list.add_child(Ui.label(_shop_note, Look.LABEL, Ui.GOOD))
	scroll.add_child(list)
	_stage.add_child(scroll)
	var next: Button = _action(Str.NEXT_TABLE % run.target(), func() -> void:
		run.leave_shop()
		rerolls_used = 0
		_seen_offers.clear()
		_shop_note = ""
		_sell_pick = -1
		_save()
		_show_roll(false))
	_stage.add_child(next)
	(first_buy if first_buy != null else next).grab_focus.call_deferred()


func _section(text: String) -> Label:
	return Ui.label(text, Look.LABEL, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT)


func _offer_card(list: VBoxContainer, i: int) -> Button:
	var c: CharmDef = run.offers[i]
	var p: PanelContainer = Ui.panel()
	var row: HBoxContainer = Ui.hbox()
	var tile: CharmTile = CharmTile.make(c, 150.0)
	tile.compact = true
	tile.custom_minimum_size = Vector2(150, 150)
	tile.size_flags_horizontal = Control.SIZE_FILL
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tile)
	var text: VBoxContainer = Ui.vbox(4)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_child(Ui.label(c.title, Look.BODY, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(Ui.label(c.text, Look.CAPTION, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(text)
	var full: bool = run.charms.size() >= run.def.max_charms
	var label: String = Str.BUY % c.price
	if full:
		label = Str.SLOTS_FULL
	elif run.coins < c.price:
		label = Str.NEED % c.price
	var idx: int = i
	var b: Button = _action(label, func() -> void:
		if run.buy(idx):
			progress.bought_charm(run.charms.size())
			progress.store()
			_show_notes()
			Sfx.play("coin")
			Sfx.haptic("thud")
			_shop_note = ""
			_save()
		else:
			Sfx.play("bonk")
		_show_shop(), 250)
	b.disabled = full or run.coins < c.price
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.accessibility_name = "%s, %s. %s" % [c.title, c.text, label]
	row.add_child(b)
	p.add_child(row)
	list.add_child(p)
	return b


func _owned_row() -> HBoxContainer:
	var row: HBoxContainer = Ui.hbox(14)
	for i: int in run.def.max_charms:
		var c: CharmDef = run.charms[i] if i < run.charms.size() else null
		var tile: CharmTile = CharmTile.make(c)
		tile.selected = i == _sell_pick
		if c != null:
			var idx: int = i
			tile.pressed.connect(func() -> void:
				Sfx.play("tap")
				_sell_pick = -1 if _sell_pick == idx else idx
				_show_shop())
		row.add_child(tile)
	return row


# --- end -----------------------------------------------------------------

func _save() -> void:
	Save.set_value("run", {"snap": RunSnapshot.to_dict(run), "daily": daily_key, "practice": practice, "rerolls_used": rerolls_used})


## Shows what play just earned (a finished goal, a new look, an award) in a short toast.
func _show_notes() -> void:
	var notes: Array[Dictionary] = progress.take_notes()
	if notes.is_empty():
		return
	run_notes.append_array(notes)
	var lines: Array[String] = []
	for n: Dictionary in notes:
		lines.append(Str.note_line(n))
	Sfx.play("good")
	_show_toast("\n".join(lines))


func _show_toast(text: String) -> void:
	if _toast != null and is_instance_valid(_toast):
		_toast.queue_free()
	_toast = Ui.panel(Ui.PANEL_HI)
	_toast.top_level = true
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w: float = minf(size.x, 900.0)
	var l: Label = Ui.label(text, Look.CAPTION, Ui.GOOD)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A top-level panel gets no width from a parent, so the label needs its own.
	l.custom_minimum_size = Vector2(w - Ui.PAD * 1.5, 0)
	_toast.add_child(l)
	_toast.accessibility_live = DisplayServer.LIVE_POLITE
	add_child(_toast)
	_toast.custom_minimum_size = Vector2(w, 0)
	_toast.reset_size()
	_toast.global_position = global_position + Vector2((size.x - w) * 0.5, 4.0)
	var toast: PanelContainer = _toast
	var t: Tween = create_tween()
	if not Look.reduce_motion():
		toast.modulate.a = 0.0
		t.tween_property(toast, "modulate:a", 1.0, Look.FAST)
	t.tween_interval(2.6)
	t.tween_property(toast, "modulate:a", 0.0, Look.BASE)
	t.tween_callback(toast.queue_free)


func _finish() -> void:
	var won: bool = run.phase == RunState.Phase.WON
	var cleared: int = run.table
	var best_table: int = int(Save.get_value("best_table", 0))
	var best_hand: int = int(Save.get_value("best_hand", 0))
	var new_best: bool = cleared > best_table or run.best_hand > best_hand
	if cleared > best_table:
		Save.set_value("best_table", cleared)
	if run.best_hand > best_hand:
		Save.set_value("best_hand", run.best_hand)
	var scored_daily: bool = daily_key != "" and not practice
	if scored_daily:
		var all: Dictionary = (Save.get_value("daily", {}) as Dictionary).duplicate()
		if all.has(daily_key):
			scored_daily = false
		else:
			all[daily_key] = {"table": cleared, "hand": run.best_hand, "won": won}
			Save.set_value("daily", DailyRecord.trim(all))
	Save.clear_value("run")
	var names: Array[String] = []
	var ids: Array[String] = []
	for c: CharmDef in run.charms:
		names.append(c.title)
		ids.append(c.id)
	var first_run: bool = not bool(Save.get_value("first_run_done", false))
	var looks_before: Dictionary = Looks.next_unlock(progress.stats.counters())
	var books: Dictionary = progress.run_finished({
		"table": cleared, "won": won, "daily": daily_key != "", "practice": not scored_daily,
		"seed": run.seed, "date": daily_key if daily_key != "" else progress.today,
		"best_hand": run.best_hand, "charms": ids,
	})
	progress.store()
	run_notes.append_array(progress.take_notes())
	Save.set_value("first_run_done", true)
	result = {
		"won": won, "table": cleared, "tables": run.def.targets.size(), "best_hand": run.best_hand,
		"charms": ", ".join(names), "seed": run.seed, "new_best": new_best, "daily": daily_key != "",
		"daily_key": daily_key, "scored_daily": scored_daily, "practice": daily_key != "" and not scored_daily,
		"new_table": bool(books.get("new_table", false)), "new_hand": run.best_hand > best_hand,
		"new_daily": bool(books.get("new_daily", false)), "streak": books.get("streak", {}),
		"first_run": first_run, "notes": run_notes.duplicate(), "next_look": looks_before,
	}
	var text: String = "%s\n%s" % [Str.CLEARED_OF % [cleared, run.def.targets.size()], Str.BEST_HAND % run.best_hand]
	finished.emit(won, 0, text)
