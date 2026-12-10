class_name BarView
extends Control
## Progress bar for one process cycle.

var frac: float = 0.0
var color: Color = Color.WHITE


func _init() -> void:
	custom_minimum_size = Vector2(0, 18)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_frac(f: float) -> void:
	frac = f
	queue_redraw()


func _draw() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(1, 1, 1, 0.06))
	var w: float = size.x * clampf(frac, 0.0, 1.0)
	if w > 0.0:
		draw_rect(Rect2(0, 0, w, size.y), Color(color, 0.85))
		draw_rect(Rect2(0, 0, w, size.y * 0.35), Color(1, 1, 1, 0.18))
	draw_rect(r, Color(color, 0.4), false, 1.5)
