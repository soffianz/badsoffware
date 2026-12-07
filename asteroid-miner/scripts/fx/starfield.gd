class_name Starfield
extends Node2D
## World-space backdrop: faint grid plus twinkling pixel stars over the whole flyable area.

var area: Rect2 = Rect2(0, 0, 1080, 1152)
var _stars: PackedVector2Array = PackedVector2Array()
var _phase: PackedFloat32Array = PackedFloat32Array()
var _t: float = 0.0
var _redraw_t: float = 0.0

const GRID_STEP: int = 108


func setup(new_area: Rect2) -> void:
	area = new_area
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	_stars.resize(Balance.STAR_COUNT)
	_phase.resize(Balance.STAR_COUNT)
	for i in Balance.STAR_COUNT:
		_stars[i] = area.position + Vector2(rng.randf() * area.size.x, rng.randf() * area.size.y)
		_phase[i] = rng.randf() * TAU
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	_redraw_t += delta
	if _redraw_t >= 0.12:
		_redraw_t = 0.0
		queue_redraw()


func _draw() -> void:
	var gc := Color(Palette.GRID, 0.4)
	var x0: int = int(floor(area.position.x / GRID_STEP)) * GRID_STEP
	var y0: int = int(floor(area.position.y / GRID_STEP)) * GRID_STEP
	for gx in range(x0, int(area.end.x) + 1, GRID_STEP):
		draw_line(Vector2(gx, area.position.y), Vector2(gx, area.end.y), gc, 2.0)
	for gy in range(y0, int(area.end.y) + 1, GRID_STEP):
		draw_line(Vector2(area.position.x, gy), Vector2(area.end.x, gy), gc, 2.0)
	for i in _stars.size():
		var tw: float = 0.5 + 0.5 * sin(_t * 2.0 + _phase[i])
		var col: Color = Palette.CYAN if i % 3 == 0 else (Palette.HOT_PINK if i % 3 == 1 else Palette.PALE_YELLOW)
		col.a = 0.25 + 0.6 * tw
		var s: float = 4.0 if i % 5 == 0 else 3.0
		draw_rect(Rect2(_stars[i], Vector2(s, s)), col)
