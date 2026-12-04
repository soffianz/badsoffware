class_name Win95
extends RefCounted
## Win95-style chrome: bevelled boxes, pink gradient title bars, chunky buttons.

const WHITE := Color("#FFFFFF")
const LIGHT := Color("#DFDFDF")
const GREY := Color("#C0C0C0")
const DARK := Color("#808080")
const BLACK := Color("#000000")

static var _up: StyleBoxTexture
static var _down: StyleBoxTexture


static func style(pressed: bool) -> StyleBoxTexture:
	if pressed:
		if _down == null:
			_down = _make(true)
		return _down
	if _up == null:
		_up = _make(false)
	return _up


static func _make(pressed: bool) -> StyleBoxTexture:
	var n: int = 16
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var o_tl: Color = DARK if pressed else WHITE
	var o_br: Color = WHITE if pressed else BLACK
	var i_tl: Color = BLACK if pressed else LIGHT
	var i_br: Color = LIGHT if pressed else DARK
	for y in n:
		for x in n:
			var dists: Array[int] = [y, x, n - 1 - y, n - 1 - x]   # top, left, bottom, right
			var m: int = 99
			var side: int = 0
			for k in 4:
				if dists[k] <= m:
					m = dists[k]
					side = k
			var c: Color = GREY
			if m < 3:
				c = o_tl if side < 2 else o_br
			elif m < 6:
				c = i_tl if side < 2 else i_br
			img.set_pixel(x, y, c)
	var sb := StyleBoxTexture.new()
	sb.texture = ImageTexture.create_from_image(img)
	sb.texture_margin_left = 6
	sb.texture_margin_right = 6
	sb.texture_margin_top = 6
	sb.texture_margin_bottom = 6
	return sb


static func make_button(text: String, font_size: int = 28) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_stylebox_override("normal", style(false))
	b.add_theme_stylebox_override("hover", style(false))
	b.add_theme_stylebox_override("pressed", style(true))
	b.add_theme_stylebox_override("hover_pressed", style(true))
	b.add_theme_stylebox_override("disabled", style(false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, BLACK)
	b.add_theme_color_override("font_disabled_color", DARK)
	b.add_theme_font_size_override("font_size", font_size)
	return b


## Draw a whole window frame + gradient title bar + fake _ [] X buttons into `ci` (call from its _draw).
static func draw_window(ci: CanvasItem, rect: Rect2, title: String, enabled: bool = true) -> void:
	ci.draw_style_box(style(false), rect)
	var tb := Rect2(rect.position + Vector2(8, 8), Vector2(rect.size.x - 16.0, 34.0))
	var a: Color = Palette.TITLE_A if enabled else Color("#8A8A8A")
	var b: Color = Palette.TITLE_B if enabled else Color("#B4B4B4")
	ci.draw_polygon(
		PackedVector2Array([tb.position, Vector2(tb.end.x, tb.position.y), tb.end, Vector2(tb.position.x, tb.end.y)]),
		PackedColorArray([a, b, b, a]))
	var font: Font = ThemeDB.fallback_font
	ci.draw_string(font, tb.position + Vector2(10, 25), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, WHITE)
	for k in 3:
		var br := Rect2(Vector2(tb.end.x - 4.0 - (3 - k) * 32.0, tb.position.y + 4.0), Vector2(28, 26))
		ci.draw_style_box(style(false), br)
		var c: Vector2 = br.get_center()
		if k == 0:
			ci.draw_line(c + Vector2(-6, 6), c + Vector2(4, 6), BLACK, 3.0)
		elif k == 1:
			ci.draw_rect(Rect2(c - Vector2(6, 6), Vector2(12, 11)), BLACK, false, 2.0)
		else:
			ci.draw_line(c + Vector2(-6, -6), c + Vector2(6, 6), BLACK, 3.0)
			ci.draw_line(c + Vector2(-6, 6), c + Vector2(6, -6), BLACK, 3.0)


## Little pixel icon per program.
static func draw_program_icon(ci: CanvasItem, i: int, r: Rect2, dim: bool) -> void:
	var col: Color = Programs.COLORS[i]
	var bg: Color = Palette.BG_DEEP
	if dim:
		col = Color("#6A6A6A")
		bg = Color("#3A3A3A")
	ci.draw_rect(r, bg)
	ci.draw_rect(r, DARK, false, 3.0)
	var c: Vector2 = r.get_center()
	var s: float = r.size.x * 0.5
	match i:
		0:
			ci.draw_line(c + Vector2(-s * 0.6, s * 0.6), c + Vector2(s * 0.6, -s * 0.6), col, 8.0)
			ci.draw_line(c + Vector2(-s * 0.6, s * 0.6), c + Vector2(s * 0.6, -s * 0.6), Color.WHITE, 3.0)
		1:
			ci.draw_arc(c, s * 0.5, 0.0, TAU, 24, col, 3.0)
			for k in 3:
				ci.draw_circle(c + Vector2.from_angle(TAU * k / 3.0) * s * 0.5, 7.0, col)
		2:
			ci.draw_polyline(PackedVector2Array([c + Vector2(-s * 0.6, -s * 0.1), c + Vector2(0, -s * 0.7), c + Vector2(s * 0.6, -s * 0.1)]), col, 8.0)
		3:
			ci.draw_rect(Rect2(c - Vector2(s * 0.6, s * 0.45), Vector2(s * 1.2, s * 0.9)), Palette.WINDOW_GREY if not dim else col)
			ci.draw_rect(Rect2(c - Vector2(s * 0.6, s * 0.45), Vector2(s * 1.2, s * 0.3)), col)
		4:
			ci.draw_circle(c, s * 0.7, Color(col, 0.35))
			ci.draw_arc(c, s * 0.7, 0.0, TAU, 24, col, 4.0)
			ci.draw_arc(c, s * 0.35, 0.0, TAU, 24, Color.WHITE if not dim else col, 3.0)


static func draw_padlock(ci: CanvasItem, c: Vector2, s: float) -> void:
	ci.draw_arc(c + Vector2(0, -s * 0.15), s * 0.28, PI, TAU, 12, DARK, 6.0)
	ci.draw_rect(Rect2(c + Vector2(-s * 0.4, -s * 0.1), Vector2(s * 0.8, s * 0.6)), DARK)
	ci.draw_circle(c + Vector2(0, s * 0.2), s * 0.07, Color("#3A3A3A"))
