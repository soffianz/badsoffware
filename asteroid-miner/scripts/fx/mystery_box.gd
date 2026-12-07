class_name MysteryBox
extends Node2D
## A floating "?" box with sparkles. Tap it for coins or a random power-up.

signal expired

const SIZE: float = 76.0
const HIT_RADIUS: float = 90.0

var life: float = Balance.MYSTERY_LIFE
var _t: float = 0.0
var _vel: Vector2 = Vector2.ZERO


func _ready() -> void:
	_vel = Vector2.from_angle(randf() * TAU) * 16.0
	z_index = 5


func hit(world_pos: Vector2) -> bool:
	return global_position.distance_to(world_pos) <= HIT_RADIUS


func _process(delta: float) -> void:
	_t += delta
	life -= delta
	global_position += _vel * delta
	if life <= 0.0:
		expired.emit()
		queue_free()
		return
	queue_redraw()


func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 8:
		var a: float = TAU * k / 8.0
		var rr: float = r if k % 2 == 0 else r * 0.28
		pts.append(c + Vector2.from_angle(a) * rr)
	draw_colored_polygon(pts, col)


func _draw() -> void:
	var fade: float = 1.0 if life > 4.0 else (0.45 + 0.55 * absf(sin(_t * 9.0)))
	var bob: float = sin(_t * 3.0) * 7.0
	var r := Rect2(Vector2(-SIZE, -SIZE) * 0.5 + Vector2(0, bob), Vector2(SIZE, SIZE))
	draw_circle(r.get_center(), SIZE * 0.95, Color(Palette.PALE_YELLOW, 0.10 * fade))
	draw_rect(r, Color(Palette.PANEL, fade))
	draw_rect(r.grow(-2.0), Color(Palette.PALE_YELLOW, fade), false, 4.0)
	draw_string(Hud.title(), r.position + Vector2(0, SIZE * 0.68), "?", HORIZONTAL_ALIGNMENT_CENTER, SIZE, 44, Color(Palette.PALE_YELLOW, fade))
	for k in 7:
		var a: float = _t * (0.6 + 0.1 * k) + k * 0.9
		var rad: float = 78.0 + 16.0 * sin(_t * 2.0 + k)
		var tw: float = 0.4 + 0.6 * absf(sin(_t * 4.0 + k * 1.7))
		_star(Vector2.from_angle(a) * rad + Vector2(0, bob), 8.0 + 4.0 * (k % 3), Color(Palette.PALE_YELLOW, tw * fade))
