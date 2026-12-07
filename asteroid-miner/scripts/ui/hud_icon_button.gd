class_name HudIconButton
extends Button
## Square bordered icon button with a drawn glyph.
## kinds: gear, clip, power, jump, auto

var kind: String = "gear"
var accent: Color = Palette.CYAN
var dim: bool = false
var _glyph: Glyph


class Glyph extends Control:
	var kind: String = "gear"
	var col: Color = Palette.BONE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var s: float = minf(size.x, size.y) * 0.5
		match kind:
			"gear":
				draw_arc(c, s * 0.42, 0.0, TAU, 24, col, 5.0)
				for k in 8:
					var d: Vector2 = Vector2.from_angle(TAU * k / 8.0)
					draw_line(c + d * s * 0.5, c + d * s * 0.72, col, 7.0)
				draw_circle(c, s * 0.14, col)
			"clip":
				draw_rect(Rect2(c + Vector2(-s * 0.5, -s * 0.55), Vector2(s, s * 1.2)), col, false, 5.0)
				draw_rect(Rect2(c + Vector2(-s * 0.22, -s * 0.7), Vector2(s * 0.44, s * 0.28)), col)
				for k in 3:
					draw_line(c + Vector2(-s * 0.3, -s * 0.12 + k * s * 0.32), c + Vector2(s * 0.3, -s * 0.12 + k * s * 0.32), col, 4.0)
			"power":
				draw_arc(c + Vector2(0, s * 0.05), s * 0.5, -PI * 0.3, PI * 1.3, 24, col, 5.0)
				draw_line(c + Vector2(0, -s * 0.7), c + Vector2(0, -s * 0.05), col, 5.0)
			"jump":
				for k in 2:
					var o: float = k * s * 0.5
					draw_polyline(PackedVector2Array([
						c + Vector2(-s * 0.5, -s * 0.5 + o), c + Vector2(0, -s * 0.05 + o), c + Vector2(s * 0.5, -s * 0.5 + o)]), col, 6.0)
			"auto":
				draw_arc(c, s * 0.5, 0.6, TAU - 0.3, 24, col, 5.0)
				var tip: Vector2 = c + Vector2.from_angle(0.6) * s * 0.5
				draw_colored_polygon(PackedVector2Array([tip + Vector2(-s * 0.3, -s * 0.05), tip + Vector2(s * 0.28, -s * 0.12), tip + Vector2(0, s * 0.35)]), col)


func _ready() -> void:
	custom_minimum_size = Vector2(84, 84)
	size = Vector2(84, 84)
	add_theme_stylebox_override("normal", Hud._flat(Palette.PANEL, accent))
	add_theme_stylebox_override("hover", Hud._flat(Palette.PANEL, accent))
	add_theme_stylebox_override("pressed", Hud._flat(Palette.PANEL_HI, Palette.CYAN))
	add_theme_stylebox_override("hover_pressed", Hud._flat(Palette.PANEL_HI, Palette.CYAN))
	add_theme_stylebox_override("disabled", Hud._flat(Palette.PANEL, Palette.DIM))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_glyph = Glyph.new()
	_glyph.kind = kind
	_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_glyph)
	set_dim(dim)


func set_dim(v: bool) -> void:
	dim = v
	if _glyph != null:
		_glyph.col = Palette.DIM if v else Palette.BONE
		_glyph.queue_redraw()
