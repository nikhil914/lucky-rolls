extends GutTest

var def: RunDef


func before_all() -> void:
	def = load("res://data/run.tres")


func test_text_colours_are_readable() -> void:
	var pairs: Array = [
		[Ui.TEXT, Ui.BG], [Ui.MUTED, Ui.BG], [Ui.TEXT, Ui.PANEL], [Ui.MUTED, Ui.PANEL],
		[Look.CHIPS, Ui.BG], [Look.MULT, Ui.BG], [Look.XMULT, Ui.BG],
		[Look.PIP, Look.IVORY], [Ui.BG, Look.IVORY], [Ui.BG, Look.MULT], [Ui.TEXT, Ui.PANEL_HI],
	]
	for p: Array in pairs:
		var a: Color = p[0]
		var b: Color = p[1]
		assert_gt(Look.contrast(a, b), 4.5, "%s on %s" % [a.to_html(false), b.to_html(false)])


func test_contrast_is_symmetric_and_bounded() -> void:
	assert_almost_eq(Look.contrast(Color.BLACK, Color.WHITE), 21.0, 0.01)
	assert_almost_eq(Look.contrast(Ui.BG, Ui.TEXT), Look.contrast(Ui.TEXT, Ui.BG), 0.0001)


func test_every_charm_has_a_short_label_and_role() -> void:
	for c: CharmDef in def.charms:
		var short: String = Str.charm_short(c)
		assert_ne(short, "", c.id)
		assert_lt(short.length(), 14, c.id)
		assert_ne(Look.role_icon(c.kind), "", c.id)


func test_font_has_the_symbols_the_ui_prints() -> void:
	var font: Font = load("res://kit/Fredoka.ttf")
	for ch: String in ["×", "·", "+", "="]:
		assert_true(font.has_char(ch.unicode_at(0)), ch)


func test_die_names_are_spoken() -> void:
	var text: String = Str.die_a11y(0, 6, true, true)
	assert_string_contains(text, "six")
	assert_string_contains(text, Str.HELD)
	assert_string_contains(Str.die_a11y(2, Scorer.STAR, false, false), Str.STAR_A11Y)


func test_pentatonic_steps_rise() -> void:
	for k: int in range(1, 8):
		assert_gt(Look.step_pitch(k), Look.step_pitch(k - 1))


func test_role_colours_are_legible_on_every_dark_surface() -> void:
	var surfaces: Array[Color] = [Ui.BG, Ui.PANEL, Ui.PANEL_HI, Look.FELT, Look.FELT_EDGE]
	for role: Color in [Look.CHIPS, Look.MULT, Look.XMULT, Look.REROLL, Look.HOLD]:
		for s: Color in surfaces:
			assert_gt(Look.contrast(role, s), 3.0, "icon %s on %s" % [role.to_html(false), s.to_html(false)])
		assert_gt(Look.contrast(Ui.BG, role), 4.5, "ink on %s" % role.to_html(false))
	for role: Color in [Look.CHIPS, Look.XMULT, Look.REROLL]:
		for s: Color in surfaces:
			assert_gt(Look.contrast(role, s), 4.5, "text %s on %s" % [role.to_html(false), s.to_html(false)])
	# Violet text only ever sits on the background or a plain panel.
	assert_gt(Look.contrast(Look.MULT, Ui.PANEL), 4.5)


func test_text_roles_are_readable_on_every_dark_surface() -> void:
	for text: Color in [Ui.TEXT, Ui.MUTED, Ui.GOOD]:
		for s: Color in [Ui.BG, Ui.PANEL, Ui.PANEL_HI, Look.FELT, Look.FELT_EDGE]:
			assert_gt(Look.contrast(text, s), 4.5, "%s on %s" % [text.to_html(false), s.to_html(false)])


func test_pips_read_on_every_die() -> void:
	for die: Dictionary in Looks.in_slot("dice"):
		for pips: Dictionary in Looks.in_slot("pips"):
			assert_gt(Look.contrast(Color(str(die["color"])), Color(str(pips["color"]))), 4.5, "%s with %s" % [die["id"], pips["id"]])


func test_dice_stand_out_from_every_felt() -> void:
	for die: Dictionary in Looks.in_slot("dice"):
		for felt: Dictionary in Looks.in_slot("felt"):
			assert_gt(Look.contrast(Color(str(die["color"])), Color(str(felt["color"]))), 4.5, "%s on %s" % [die["id"], felt["id"]])
