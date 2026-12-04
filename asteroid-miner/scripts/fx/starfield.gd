class_name Starfield
extends Node2D
## Cheap drifting pixel stars so the rock reads as floating in space.

var area: Vector2 = Vector2(1080, 1152)
var _stars: PackedVector2Array = PackedVector2Array()
var _phase: PackedFloat32Array = PackedFloat32Array()
var _t: float = 0.0


func setup(new_area: Vector2) -> void:
	area = new_area
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	_stars.resize(Balance.STAR_COUNT)
	_phase.resize(Balance.STAR_COUNT)
	for i in Balance.STAR_COUNT:
		_stars[i] = Vector2(rng.randf() * area.x, rng.randf() * area.y)
		_phase[i] = rng.randf() * TAU


func _process(delta: float) -> void:
	_t += delta
	for i in _stars.size():
		var p: Vector2 = _stars[i]
		p.y += delta * (6.0 + (i % 4) * 4.0)
		if p.y > area.y:
			p.y -= area.y
		_stars[i] = p
	queue_redraw()


func _draw() -> void:
	var step: float = 96.0
	var gc := Color(Palette.GRID, 0.5)
	for gx in range(0, int(area.x) + 1, int(step)):
		draw_line(Vector2(gx, 0), Vector2(gx, area.y), gc, 2.0)
	for gy in range(0, int(area.y) + 1, int(step)):
		draw_line(Vector2(0, gy), Vector2(area.x, gy), gc, 2.0)
	for i in _stars.size():
		var tw: float = 0.5 + 0.5 * sin(_t * 2.0 + _phase[i])
		var col: Color = Palette.CYAN if i % 3 == 0 else (Palette.HOT_PINK if i % 3 == 1 else Palette.PALE_YELLOW)
		col.a = 0.25 + 0.6 * tw
		var s: float = 3.0 if i % 5 == 0 else 2.0
		draw_rect(Rect2(_stars[i], Vector2(s, s)), col)
