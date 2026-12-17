class_name IconButton
extends Button
## Square button with a drawn icon. The name is read by screen readers.

var icon_kind: String = "back"
var icon_color: Color = Ui.TEXT


static func make(kind: String, name_text: String, on_press: Callable) -> IconButton:
	var b: IconButton = IconButton.new()
	b.icon_kind = kind
	b.accessibility_name = name_text
	b.tooltip_text = name_text
	b.custom_minimum_size = Vector2(Ui.BUTTON_H, Ui.BUTTON_H)
	b.add_theme_stylebox_override("normal", Ui.box(Ui.PANEL, Ui.BUTTON_H / 2))
	b.add_theme_stylebox_override("hover", Ui.box(Ui.PANEL_HI, Ui.BUTTON_H / 2))
	b.add_theme_stylebox_override("pressed", Ui.box(Ui.PANEL_HI.darkened(0.2), Ui.BUTTON_H / 2))
	b.pressed.connect(func() -> void:
		Sfx.play("tap")
		on_press.call())
	return b


func _draw() -> void:
	Glyph.draw(self, icon_kind, size * 0.5, minf(size.x, size.y) * 0.26, icon_color)
