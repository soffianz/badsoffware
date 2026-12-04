class_name CursorBeam
extends Node2D
## Program 1: a short laser line from the drill that rotates slowly.

var drill: Drill
var level: int = 1
var _angle: float = 0.0


func dps() -> float:
	return Balance.CURSOR_BEAM_BASE_DPS * level * Balance.PHASE1_TEST_DPS_MULT


func _process(delta: float) -> void:
	_angle += Balance.CURSOR_BEAM_ROT_SPEED * delta
	var a: Vector2 = drill.global_position
	var b: Vector2 = a + Vector2.from_angle(_angle) * drill.range_px
	drill.asteroid.damage_line(a, b, Balance.BEAM_HALF_WIDTH, dps() * delta)
	queue_redraw()


func _draw() -> void:
	var tip: Vector2 = Vector2.from_angle(_angle) * drill.range_px
	draw_line(Vector2.ZERO, tip, Color(Palette.HOT_PINK, 0.35), 26.0)
	draw_line(Vector2.ZERO, tip, Color(Palette.HOT_PINK, 0.8), 12.0)
	draw_line(Vector2.ZERO, tip, Color(1, 1, 1, 0.95), 4.0)
