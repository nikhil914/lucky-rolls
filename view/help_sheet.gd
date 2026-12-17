class_name HelpSheet
extends RefCounted
## Content of the How to play sheet: hands with drawn examples, the star face, charms, keys.

## One example per hand rank, scoring dice only.
const EXAMPLES: Array = [[6], [4, 4], [3, 3, 5, 5], [2, 2, 2], [1, 2, 3, 4], [6, 6, 6, 2, 2], [2, 3, 4, 5, 6], [5, 5, 5, 5], [3, 3, 3, 3, 3]]
const HEIGHT: float = 1320.0


static func build(def: RunDef, on_close: Callable) -> Control:
	var outer: VBoxContainer = Ui.vbox(Ui.GAP)
	outer.add_child(Ui.label(Str.HELP_TITLE, Look.TITLE, Look.MULT))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box: VBoxContainer = Ui.vbox(Ui.GAP)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_para(Str.HELP_INTRO))
	box.add_child(_para(Str.HELP_FORMULA))
	box.add_child(_heading(Str.HELP_HANDS))
	for rank: int in def.hands.size():
		box.add_child(_hand_row(def.hands[rank], EXAMPLES[mini(rank, EXAMPLES.size() - 1)]))
	box.add_child(_heading(Str.HELP_STAR))
	var star_row: HBoxContainer = Ui.hbox()
	star_row.add_child(MiniDice.make([Scorer.STAR], 72.0))
	var star_text: Label = _para(Str.STAR_FACE_TEXT % def.star_pips)
	star_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	star_row.add_child(star_text)
	box.add_child(star_row)
	box.add_child(_heading(Str.HELP_CHARMS))
	for c: CharmDef in def.charms:
		box.add_child(_charm_row(c))
	box.add_child(_para(Str.HELP_KEYS))
	scroll.add_child(box)
	outer.add_child(scroll)
	var close: Button = Ui.button(Str.CLOSE, on_close)
	outer.add_child(close)
	close.grab_focus.call_deferred()
	return outer


static func _para(text: String) -> Label:
	var l: Label = Ui.label(text, Look.CAPTION + 4, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	l.custom_minimum_size = Vector2(600, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func _heading(text: String) -> Label:
	return Ui.label(text, Look.HEADING, Look.CHIPS, HORIZONTAL_ALIGNMENT_LEFT)


static func _hand_row(h: HandDef, example: Array) -> Control:
	var p: PanelContainer = Ui.panel(Ui.PANEL_HI)
	var row: HBoxContainer = Ui.hbox(16)
	var dice: MiniDice = MiniDice.make(example, 52.0)
	dice.custom_minimum_size.x = 5 * 62.0
	row.add_child(dice)
	var text: VBoxContainer = Ui.vbox(0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_child(Ui.label(h.title, Look.LABEL, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	text.add_child(Ui.label(Str.HELP_ROW % [h.chips, h.mult], Look.CAPTION, Ui.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(text)
	p.add_child(row)
	p.accessibility_name = "%s, %s" % [h.title, Str.HELP_ROW % [h.chips, h.mult]]
	return p


static func _charm_row(c: CharmDef) -> Control:
	var row: HBoxContainer = Ui.hbox(16)
	var g: GlyphView = GlyphView.make(Look.role_icon(c.kind), Look.role_color(c.kind), 48.0)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(g)
	var l: Label = Ui.label("%s: %s" % [c.title, c.text], Look.CAPTION, Ui.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	return row
