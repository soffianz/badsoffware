class_name HudIconButton
extends Button
## Square bordered icon button with a drawn glyph: "gear", "stats", "power".

var kind: String = "gear"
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
			"stats":
				for k in 3:
					var h: float = s * (0.5 + 0.3 * k)
					draw_rect(Rect2(c.x - s * 0.6 + k * s * 0.45, c.y + s * 0.5 - h, s * 0.3, h), col)
			"power":
				draw_arc(c + Vector2(0, s * 0.05), s * 0.5, -PI * 0.3, PI * 1.3 + 0.0, 24, col, 5.0)
				draw_line(c + Vector2(0, -s * 0.7), c + Vector2(0, -s * 0.05), col, 5.0)


func _ready() -> void:
	custom_minimum_size = Vector2(84, 84)
	size = Vector2(84, 84)
	var style: StyleBoxFlat = Hud._flat(Palette.PANEL, Palette.BONE)
	add_theme_stylebox_override("normal", style)
	add_theme_stylebox_override("hover", style)
	add_theme_stylebox_override("pressed", Hud._flat(Palette.PANEL_HI, Palette.CYAN))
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
