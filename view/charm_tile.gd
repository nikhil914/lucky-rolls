class_name CharmTile
extends Button
## A charm slot: role band, picture, short effect, name. Empty slots draw a dashed outline.

## The darker lower edge of a charm card, which it sinks onto when pressed.
const LIP: float = 8.0
## The role coloured strip along the top edge.
const BAND: float = 20.0
## Height of the picture on a card that also shows text.
const PICTURE: float = 84.0
const PICTURE_GAP: float = 4.0
const TEXT_TOP: float = BAND + PICTURE + PICTURE_GAP - 2.0

var charm: CharmDef
var selected: bool = false:
	set(v):
		selected = v
		queue_redraw()
var pulse_amount: float = 0.0:
	set(v):
		pulse_amount = v
		pivot_offset = size * 0.5
		scale = Vector2.ONE * (1.0 + v * 0.09)
		queue_redraw()
## Set once the charm changed the hand being scored. It stays lit until the next hand, so
## the cue also reads with reduce motion on.
var fired: bool = false:
	set(v):
		fired = v
		queue_redraw()

## Picture only, for places that print the name and the effect beside the tile.
var compact: bool = false
var _picture: Texture2D
var _effect: Label
var _name: Label
var _tween: Tween
var _box: VBoxContainer


static func make(c: CharmDef, h: float = Look.TILE_H) -> CharmTile:
	var t: CharmTile = CharmTile.new()
	t.charm = c
	t.custom_minimum_size = Vector2(0, h)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return t


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL if charm != null else Control.FOCUS_NONE
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	clip_contents = false
	var box: VBoxContainer = Ui.vbox(2)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_top = TEXT_TOP
	box.offset_left = 8
	box.offset_right = -8
	box.offset_bottom = -8 - LIP
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_box = box
	button_down.connect(_sink.bind(LIP * 0.75))
	button_up.connect(_sink.bind(0.0))
	_effect = Ui.label("", Look.LABEL, Ui.TEXT)
	_name = Ui.label("", Look.CAPTION, Ui.MUTED)
	_effect.add_theme_constant_override("line_spacing", -10)
	_name.add_theme_constant_override("line_spacing", -12)
	for l: Label in [_effect, _name]:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.max_lines_visible = 2
		box.add_child(l)
	if charm != null:
		_effect.text = Str.charm_short(charm)
		_name.text = charm.title
		box.visible = not compact
		_picture = Art.charm(charm.id)
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		accessibility_name = "%s: %s" % [charm.title, charm.text]
	else:
		accessibility_name = Str.EMPTY_SLOT
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _sink(depth: float) -> void:
	_box.offset_top = TEXT_TOP + depth
	_box.offset_bottom = -8 - LIP + depth
	queue_redraw()


func pulse() -> void:
	fired = true
	if Look.reduce_motion():
		return
	if _tween != null:
		_tween.kill()
	pulse_amount = 1.0
	_tween = create_tween()
	_tween.tween_property(self, "pulse_amount", 0.0, Look.SLOW).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	if charm == null:
		var dash: StyleBoxFlat = Ui.box(Color(0, 0, 0, 0), 24)
		dash.border_color = Ui.PANEL_HI
		dash.set_border_width_all(4)
		draw_style_box(dash, r)
		draw_circle(size * 0.5, 10.0, Ui.PANEL_HI)
		return
	var role: Color = Look.role_color(charm.kind)
	var sink: float = LIP * 0.75 if is_pressed() else 0.0
	var card: StyleBoxFlat = Ui.box(Ui.PANEL_HI, 24)
	card.border_color = Ui.PANEL_HI.darkened(0.4)
	card.border_width_bottom = int(LIP - sink)
	if fired:
		card.shadow_color = Color(role, 0.45)
		card.shadow_size = int(8.0 + maxf(0.0, pulse_amount) * 14.0)
	draw_style_box(card, Rect2(0.0, sink, r.size.x, r.size.y - sink))
	r = Rect2(0.0, sink, r.size.x, r.size.y - LIP)
	var band: Rect2 = Rect2(r.position, Vector2(r.size.x, BAND))
	var band_box: StyleBoxFlat = Ui.box(role, 22)
	band_box.corner_radius_bottom_left = 0
	band_box.corner_radius_bottom_right = 0
	draw_style_box(band_box, band)
	var side: float = r.size.y - BAND - PICTURE_GAP * 2.0 if compact else PICTURE
	side = minf(side, r.size.x - 12.0)
	draw_texture_rect(_picture, Rect2((r.size.x - side) * 0.5, r.position.y + BAND + PICTURE_GAP, side, side), false)
	if fired or selected or has_focus():
		var edge: StyleBoxFlat = Ui.box(Color(0, 0, 0, 0), 24)
		edge.border_color = Ui.TEXT if selected or has_focus() else role
		edge.set_border_width_all(6)
		draw_style_box(edge, r)
