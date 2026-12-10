class_name MiniView
extends Control
## Thumbnail of the whole system for the HUD.


func _init() -> void:
	custom_minimum_size = Vector2(96, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var half: float = minf(size.x, size.y) * 0.46
	var n: int = int(Game.s.orbits)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(Vector2.ZERO, size), Palette.LINE, false, 2.0)
	for i in range(n):
		var u: float = 1.0 if n <= 1 else float(i) / float(n - 1)
		var r: float = half * (0.26 + 0.74 * u)
		var col: Color = Palette.PROCS[i]
		var on: bool = int(Game.s.lv[i]) > 0
		draw_arc(c, r, 0.0, TAU, 48, Color(col, 0.35 if on else 0.12), 1.2, true)
		if on:
			var th: float = -PI * 0.5 - float(Game.s.p[i]) * TAU
			draw_circle(c + Vector2(cos(th), sin(th)) * r, 3.0, col)
	draw_circle(c, 5.0, Palette.GREEN1)
