class_name Background
extends Control
## Dark grid plus a few twinkling stars.

var stars: Array = []
var t: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(70):
		stars.append([rng.randf(), rng.randf(), rng.randf() * TAU, 0.5 + rng.randf() * 1.5])


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.BG)
	var step: float = 60.0
	var x: float = 0.0
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), Palette.GRID, 1.0)
		x += step
	var y: float = 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), Palette.GRID, 1.0)
		y += step
	for st in stars:
		var a: float = 0.25 + 0.25 * sin(t * 0.8 + float(st[2]))
		draw_circle(Vector2(float(st[0]) * size.x, float(st[1]) * size.y), float(st[3]), Color(0.7, 1.0, 0.9, a))
