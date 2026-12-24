class_name Shell
extends Control
## Base main scene: title, level grid, settings, game host, results and back handling.
## Each app extends this and overrides the hooks in the first block.

const LEVEL_COLUMNS: int = 4
const LEVEL_TILE: int = 210

var _root: MarginContainer
var _overlay: Control
var _screen: String = ""
var _level: int = 0
var _game: Control
var _title_label: Label


func app_title() -> String:
	return ""


func tagline() -> String:
	return ""


func accent() -> Color:
	return Ui.GOOD


func level_count() -> int:
	return 0


func level_name(level: int) -> String:
	return "Level %d" % (level + 1)


## Returns a Control with signal finished(won: bool, stars: int, text: String).
func make_game(_level_index: int) -> Control:
	return Control.new()


## Adds lines under the title, for example a best score.
func title_extras(_box: VBoxContainer) -> void:
	pass


func play_label() -> String:
	return "Play"


## Adds drawn art above the title.
func title_art(_box: VBoxContainer) -> void:
	pass


## Adds buttons above the play button, for example Continue.
func title_buttons(_box: VBoxContainer) -> void:
	pass


## Adds buttons under Settings on the title screen.
func title_more_buttons(_box: VBoxContainer) -> void:
	pass


## Called by the play button. Override to confirm before starting.
func on_play() -> void:
	if level_count() > 0:
		show_levels()
	else:
		start_game(0)


func game_title(level: int) -> String:
	return level_name(level) if level_count() > 0 else app_title()


## Returns a Control placed at the right of the game top bar, or null.
func top_bar_action() -> Control:
	return null


func settings_extras(_box: VBoxContainer) -> void:
	pass


func result_head(won: bool) -> String:
	return "Well played!" if won else "Out of luck"


## Adds the results body. Default: the finished text.
func result_body(box: VBoxContainer, _won: bool, text: String) -> void:
	if text != "":
		box.add_child(Ui.label(text, Ui.FONT, Ui.TEXT))


func again_label() -> String:
	return "Play again" if level_count() == 0 else "Retry"


## The first screen after launch. Override to open straight into play.
func first_screen() -> void:
	show_title()


## Called when the version label in Settings is tapped five times. Debug builds only.
func version_tapped() -> void:
	pass


func set_title(text: String) -> void:
	if _title_label != null:
		_title_label.text = text


func _ready() -> void:
	theme = Ui.theme(accent())
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = Ui.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_root = MarginContainer.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	_fit_safe_area()
	resized.connect(_fit_safe_area)
	first_screen()


## Keeps content clear of the camera cutout and the gesture bar.
func _fit_safe_area() -> void:
	set_safe_area(DisplayServer.window_get_size(), DisplayServer.get_display_safe_area(), OS.has_feature("mobile"))


func set_safe_area(window: Vector2i, safe: Rect2i, phone: bool) -> void:
	var m: Vector4 = Ui.safe_margins(get_viewport_rect().size, window, safe, phone)
	var k: int = 0
	for side: String in ["left", "top", "right", "bottom"]:
		_root.add_theme_constant_override("margin_" + side, ceili(m[k]))
		k += 1


func _notification(what: int) -> void:
	# Insets can change while the app is away, for example after a fold or a mode switch.
	if what == NOTIFICATION_APPLICATION_RESUMED and _root != null:
		_fit_safe_area()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		go_back()
		get_viewport().set_input_as_handled()


func go_back() -> void:
	if _overlay != null:
		var was_results: bool = _overlay.has_meta("results")
		_close_overlay()
		if was_results:
			_leave_game()
		return
	match _screen:
		"game":
			_leave_game()
		"levels", "settings":
			show_title()
		_:
			_ask_quit()


func show_title() -> void:
	_set_screen("title")
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(Ui.spacer())
	title_art(box)
	box.add_child(Ui.label(app_title(), Ui.FONT_HUGE, accent()))
	box.add_child(Ui.label(tagline(), Ui.FONT, Ui.MUTED))
	title_extras(box)
	box.add_child(Ui.spacer())
	title_buttons(box)
	var play: Button = Ui.button(play_label(), on_play)
	box.add_child(play)
	title_more_buttons(box)
	box.add_child(Ui.button("Settings", show_settings))
	box.add_child(Ui.spacer())
	_root.add_child(box)
	var first: Button = null
	for c: Node in box.get_children():
		if c is Button:
			first = c
			break
	first.grab_focus.call_deferred()


func show_levels() -> void:
	_set_screen("levels")
	var box: VBoxContainer = Ui.vbox()
	box.add_child(_top_bar("Levels", show_title))
	box.add_child(Ui.label("%d stars" % Save.total_stars(), Ui.FONT, Ui.GOLD))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grid: GridContainer = GridContainer.new()
	grid.columns = LEVEL_COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", Ui.GAP)
	grid.add_theme_constant_override("v_separation", Ui.GAP)
	var first_open: Button = null
	for i: int in level_count():
		var tile: Button = Button.new()
		tile.custom_minimum_size = Vector2(LEVEL_TILE, LEVEL_TILE)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var open: bool = Save.is_unlocked(i)
		tile.disabled = not open
		var inner: VBoxContainer = Ui.vbox(4)
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(Ui.label(str(i + 1) if open else "-", Ui.FONT_BIG, Ui.BG if open else Ui.MUTED))
		var stars: StarRow = Ui.stars(Save.stars(i), 40.0)
		stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inner.add_child(stars)
		for c: Node in inner.get_children():
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(inner)
		var idx: int = i
		tile.pressed.connect(func() -> void:
			Sfx.play("tap")
			start_game(idx))
		grid.add_child(tile)
		if open:
			first_open = tile
	scroll.add_child(grid)
	box.add_child(scroll)
	_root.add_child(box)
	if first_open != null:
		first_open.grab_focus.call_deferred()


func show_settings() -> void:
	_set_screen("settings")
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.add_child(_top_bar("Settings", show_title))
	box.add_child(toggle("Sound", "sound"))
	box.add_child(toggle("Vibration", "haptics"))
	settings_extras(box)
	box.add_child(Ui.spacer())
	var version: String = str(ProjectSettings.get_setting("application/config/version", ""))
	var version_l: Label = Ui.label("%s %s" % [app_title(), version], Ui.FONT_SMALL, Ui.MUTED)
	if OS.is_debug_build():
		var taps: Array[int] = [0]
		version_l.mouse_filter = Control.MOUSE_FILTER_STOP
		version_l.gui_input.connect(func(event: InputEvent) -> void:
			var press: InputEventMouseButton = event as InputEventMouseButton
			if press != null and press.pressed:
				taps[0] += 1
				if taps[0] % 5 == 0:
					version_tapped())
	box.add_child(version_l)
	_root.add_child(box)


func start_game(level: int) -> void:
	_set_screen("game")
	_level = level
	var box: VBoxContainer = Ui.vbox()
	box.add_child(_top_bar(game_title(level), _leave_game, top_bar_action()))
	_game = make_game(level)
	_game.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_game.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_game.connect("finished", _on_finished)
	if _game.has_signal("title_changed"):
		_game.connect("title_changed", set_title)
	box.add_child(_game)
	_root.add_child(box)


func _leave_game() -> void:
	if level_count() > 0:
		show_levels()
	else:
		show_title()


func _on_finished(won: bool, stars: int, text: String) -> void:
	if won and level_count() > 0:
		Save.set_stars(_level, stars)
	Sfx.play("win" if won else "lose")
	Sfx.haptic("success" if won else "thud")
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.add_child(Ui.label(result_head(won), Ui.FONT_BIG, Ui.GOOD if won else Ui.BAD))
	if won and stars > 0:
		var row: StarRow = Ui.stars(stars, 110.0)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(row)
	result_body(box, won, text)
	var has_next: bool = won and level_count() > 0 and _level + 1 < level_count()
	var focus: Button = null
	if has_next:
		focus = Ui.button("Next", func() -> void:
			_close_overlay()
			start_game(_level + 1))
		box.add_child(focus)
	var again: Button = Ui.button(again_label(), func() -> void:
		_close_overlay()
		start_game(_level))
	box.add_child(again)
	box.add_child(Ui.button("Menu", func() -> void:
		_close_overlay()
		_leave_game()))
	_show_overlay(box).set_meta("results", true)
	Engine.max_fps = 30
	(focus if focus != null else again).grab_focus.call_deferred()


func _ask_quit() -> void:
	var box: VBoxContainer = Ui.vbox(Ui.GAP * 2)
	box.add_child(Ui.label("Quit %s?" % app_title(), Ui.FONT_BIG))
	var stay: Button = Ui.button("Keep playing", _close_overlay)
	box.add_child(stay)
	box.add_child(Ui.button("Quit", func() -> void: get_tree().quit()))
	_show_overlay(box)
	stay.grab_focus.call_deferred()


## Shows a centred sheet over the screen. Back or the shade closes it.
func show_sheet(content: Control) -> Control:
	return _show_overlay(content)


func close_sheet() -> void:
	_close_overlay()


func _show_overlay(content: Control) -> Control:
	_close_overlay()
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var panel: PanelContainer = Ui.panel()
	panel.custom_minimum_size = Vector2(820, 0)
	panel.add_child(Ui.margin(content))
	center.add_child(panel)
	shade.add_child(center)
	add_child(shade)
	_overlay = shade
	if not Save.reduce_motion():
		panel.scale = Vector2(0.9, 0.9)
		panel.pivot_offset = Vector2(410, 300)
		create_tween().tween_property(panel, "scale", Vector2.ONE, 0.15)
	return shade


func _close_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null


func _set_screen(name: String) -> void:
	_close_overlay()
	_screen = name
	# Menus are still pictures; only play needs the full frame rate.
	Engine.max_fps = 60 if name == "game" else 30
	_game = null
	_title_label = null
	Ui.clear(_root)
	_fit_safe_area()


func _top_bar(title: String, on_back: Callable, action: Control = null) -> HBoxContainer:
	var bar: HBoxContainer = Ui.hbox()
	bar.add_child(IconButton.make("back", "Back", on_back))
	var l: Label = Ui.label(title, Ui.FONT_BIG - 8, Ui.TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bar.add_child(l)
	_title_label = l
	if action != null:
		bar.add_child(action)
	else:
		var pad: Control = Control.new()
		pad.custom_minimum_size = Vector2(Ui.BUTTON_H, 0)
		bar.add_child(pad)
	return bar


func toggle(text: String, key: String, fallback: bool = true) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(0, Ui.BUTTON_H)
	b.toggle_mode = true
	b.add_theme_stylebox_override("normal", Ui.box(Ui.PANEL_HI))
	b.add_theme_stylebox_override("hover", Ui.box(Ui.PANEL_HI.lightened(0.08)))
	for colour: String in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(colour, Ui.TEXT)
	var refresh: Callable = func() -> void:
		var on: bool = bool(Save.get_value(key, fallback))
		b.text = "%s: %s" % [text, "On" if on else "Off"]
		b.set_pressed_no_signal(on)
	refresh.call()
	b.pressed.connect(func() -> void:
		Save.set_value(key, not bool(Save.get_value(key, fallback)))
		refresh.call()
		Sfx.play("tap"))
	return b
