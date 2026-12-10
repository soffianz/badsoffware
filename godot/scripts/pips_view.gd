class_name PipsView
extends Control
## Five pips towards the next x2 milestone (one pip per 5 levels).

var filled: int = 0
var color: Color = Color.WHITE


func _init() -> void:
	custom_minimum_size = Vector2(150, 18)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_level(lv: int, c: Color) -> void:
	color = c
	var into: int = lv % Balance.MILESTONE_EVERY
	filled = floori(float(into) / float(Balance.MILESTONE_EVERY / Balance.PIPS_PER_TIER))
	queue_redraw()


func _draw() -> void:
	var n: int = Balance.PIPS_PER_TIER
	var gap: float = 8.0
	var w: float = (size.x - gap * float(n - 1)) / float(n)
	for i in range(n):
		var r: Rect2 = Rect2(float(i) * (w + gap), 3.0, w, size.y - 6.0)
		if i < filled:
			draw_rect(r, color)
		else:
			draw_rect(r, Color(color, 0.18))
