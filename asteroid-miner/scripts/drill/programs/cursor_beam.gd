class_name CursorBeam
extends ProgramBase
## Program 1: a short laser line from the drill that rotates slowly.

var _angle: float = 0.0


func _run(delta: float) -> void:
	_angle += Balance.CURSOR_BEAM_ROT_SPEED * delta
	var a: Vector2 = drill.global_position
	var b: Vector2 = a + Vector2.from_angle(_angle) * drill.range_px
	drill.asteroid.damage_line(a, b, Balance.BEAM_HALF_WIDTH, dps() * delta * Balance.BEAM_HIT_SCALE)
	queue_redraw()


func _draw() -> void:
	var tip: Vector2 = Vector2.from_angle(_angle) * drill.range_px
	draw_line(Vector2.ZERO, tip, Color(Palette.HOT_PINK, 0.30), 16.0)
	draw_line(Vector2.ZERO, tip, Color(Palette.HOT_PINK, 0.75), 7.0)
	draw_line(Vector2.ZERO, tip, Color(1, 1, 1, 0.95), 3.0)
