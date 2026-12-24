extends GutTest
## Screen margins, touch sizes and steady numbers around the table.

const VIEW: Vector2 = Vector2(1080, 2400)


func test_desktop_and_bad_reports_fall_back_to_plain_padding() -> void:
	var plain: Vector4 = Ui.safe_margins(VIEW, Vector2i(1080, 2400), Rect2i(0, 200, 1080, 2000), false)
	assert_eq(plain, Vector4(Ui.PAD, Ui.PAD * 1.5, Ui.PAD, Ui.PAD))
	for bad: Rect2i in [Rect2i(), Rect2i(0, 0, 0, 0), Rect2i(0, 0, 100, 100)]:
		var m: Vector4 = Ui.safe_margins(VIEW, Vector2i(1080, 2400), bad, true)
		assert_eq(m.y, Ui.PAD * 1.5)
		assert_eq(m.w, float(Ui.GESTURE_PAD), "phones always keep the swipe zone clear")
	assert_eq(Ui.safe_margins(VIEW, Vector2i.ZERO, Rect2i(0, 0, 10, 10), true).x, float(Ui.PAD))


func test_cutout_and_gesture_bar_are_scaled_to_the_viewport() -> void:
	# A 1440 px wide phone draws a 1080 unit viewport, so insets shrink to three quarters.
	var m: Vector4 = Ui.safe_margins(VIEW, Vector2i(1440, 3200), Rect2i(0, 160, 1440, 2880), true)
	assert_almost_eq(m.y, 160.0 * 0.75 + Ui.PAD * 0.5, 0.01)
	assert_almost_eq(m.w, 160.0 * 0.75 + Ui.PAD * 0.5, 0.01)
	assert_eq(m.x, float(Ui.PAD))


func test_play_buttons_are_full_touch_targets_with_a_focus_border() -> void:
	assert_gte(Ui.TOUCH_H, 144)
	var b: Button = Ui.raise_button(Ui.button("Score", func() -> void: pass), Look.MULT, Ui.BG)
	autofree(b)
	assert_gte(b.custom_minimum_size.y, 144.0)
	assert_false(b.has_theme_stylebox_override("focus"), "keeps the theme's focus border")
	var up: StyleBoxFlat = Ui.lip_box(Look.MULT)
	var down: StyleBoxFlat = Ui.lip_box(Look.MULT, true)
	assert_gt(up.border_width_bottom, down.border_width_bottom)
	assert_almost_eq(up.content_margin_top + up.content_margin_bottom, down.content_margin_top + down.content_margin_bottom, 0.01, "same height pressed")


func test_numbers_keep_their_width_while_they_count() -> void:
	var font: Font = load("res://kit/Fredoka.ttf")
	var room: float = Ui.steady_width(font, "000", Look.HEADING)
	for n: int in [111, 222, 408, 999]:
		assert_eq(Ui.steady_width(font, str(n), Look.HEADING), room)
		assert_lte(font.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, Look.HEADING).x, room)
