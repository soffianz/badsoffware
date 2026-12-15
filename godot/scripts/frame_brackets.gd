class_name FrameBrackets
extends Control
## Corner brackets drawn over a framed panel.

var color: Color = Color.WHITE
var arm: float = 26.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var m: float = 4.0
	var th: float = 3.0
	for corner in range(4):
		var sx: float = 1.0 if corner % 2 == 0 else -1.0
		var sy: float = 1.0 if corner < 2 else -1.0
		var o: Vector2 = Vector2(m if sx > 0.0 else w - m, m if sy > 0.0 else h - m)
		draw_line(o, o + Vector2(arm * sx, 0.0), color, th, true)
		draw_line(o, o + Vector2(0.0, arm * sy), color, th, true)
