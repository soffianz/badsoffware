class_name Hud
extends RefCounted
## Flat dark HUD style: thin bone-coloured borders, corner brackets, mono type.

static var _body: Font
static var _title: Font


static func body() -> Font:
	if _body == null:
		_body = load("res://fonts/SpaceMono-Regular.ttf")
	return _body


static func title() -> Font:
	if _title == null:
		_title = load("res://fonts/PressStart2P-Regular.ttf")
	return _title


## Filled rectangle with a thin border.
static func box(ci: CanvasItem, r: Rect2, border: Color = Palette.BONE, fill: Color = Palette.PANEL, bw: float = 2.0) -> void:
	ci.draw_rect(r, fill)
	ci.draw_rect(r.grow(-bw * 0.5), border, false, bw)


## L-shaped brackets on the top-left and bottom-right corners (sticking out a little).
static func brackets(ci: CanvasItem, r: Rect2, col: Color = Palette.BONE, arm: float = 20.0, w: float = 4.0) -> void:
	var tl: Vector2 = r.position + Vector2(-4, -4)
	var br: Vector2 = r.end + Vector2(4, 4)
	ci.draw_line(tl, tl + Vector2(arm, 0), col, w)
	ci.draw_line(tl, tl + Vector2(0, arm), col, w)
	ci.draw_line(br, br - Vector2(arm, 0), col, w)
	ci.draw_line(br, br - Vector2(0, arm), col, w)


static func _flat(bg: Color, border: Color, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	return sb


static func _apply_text(b: Button, size: int) -> void:
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Palette.BONE)
	b.add_theme_color_override("font_disabled_color", Palette.DIM)
	b.add_theme_font_size_override("font_size", size)


## Bordered toggle/push button (buy-amount toggle, debug buttons, icon buttons).
static func button(text: String, size: int = 28) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_stylebox_override("normal", _flat(Palette.PANEL, Palette.BONE))
	b.add_theme_stylebox_override("hover", _flat(Palette.PANEL, Palette.BONE))
	b.add_theme_stylebox_override("pressed", _flat(Palette.PANEL_HI, Palette.CYAN))
	b.add_theme_stylebox_override("hover_pressed", _flat(Palette.PANEL_HI, Palette.CYAN))
	b.add_theme_stylebox_override("disabled", _flat(Palette.PANEL, Palette.DIM))
	_apply_text(b, size)
	return b


## Invisible-until-pressed button laid over a box the parent draws itself.
static func overlay_button(size: int = 28) -> Button:
	var b := Button.new()
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	var press := StyleBoxFlat.new()
	press.bg_color = Color(1, 1, 1, 0.14)
	b.add_theme_stylebox_override("pressed", press)
	b.add_theme_stylebox_override("hover_pressed", press)
	_apply_text(b, size)
	return b
