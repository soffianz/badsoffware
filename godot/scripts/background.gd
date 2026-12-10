class_name Background
extends Control
## Pure black with a few sparse, faintly twinkling coloured pixels.

var stars: Array = []
var t: float = 0.0
const COLS: Array = [
	Color(0.10, 0.90, 0.96), Color(0.70, 0.30, 1.0), Color(1.0, 0.64, 0.10),
	Color(0.18, 0.55, 1.0), Color(1.0, 0.25, 0.82),
]


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	for i in range(26):
		stars.append([rng.randf(), rng.randf(), rng.randf() * TAU, 2.0 + rng.randf() * 1.5, rng.randi() % COLS.size()])


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	for st in stars:
		var a: float = 0.35 + 0.35 * sin(t * 0.7 + float(st[2]))
		var p: Vector2 = Vector2(float(st[0]) * size.x, float(st[1]) * size.y)
		var s: float = float(st[3])
		draw_rect(Rect2(p, Vector2(s, s)), Color(COLS[int(st[4])], a))
