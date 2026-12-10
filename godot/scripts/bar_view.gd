class_name BarView
extends Control
## Progress bar for one process cycle.

var frac: float = 0.0
var color: Color = Color.WHITE
var thick: float = 8.0


func _init() -> void:
	custom_minimum_size = Vector2(0, 18)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_frac(f: float) -> void:
	frac = f
	queue_redraw()


func _draw() -> void:
	var y: float = (size.y - thick) * 0.5
	var r: Rect2 = Rect2(0.0, y, size.x, thick)
	draw_rect(r, Color(color, 0.16))
	var w: float = size.x * clampf(frac, 0.0, 1.0)
	if w > 0.0:
		draw_rect(Rect2(0.0, y - 2.0, w, thick + 4.0), Color(color, 0.12))
		draw_rect(Rect2(0.0, y, w, thick), color)
	draw_rect(r, Color(color, 0.45), false, 1.0)
