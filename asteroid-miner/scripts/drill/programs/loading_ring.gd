class_name LoadingRing
extends ProgramBase
## Program 2: three orbs spin around the drill and damage whatever they touch.

var _angle: float = 0.0


func _orb_local(k: int) -> Vector2:
	var a: float = _angle + TAU * k / Balance.RING_ORBS
	return Vector2.from_angle(a) * drill.range_px * Balance.RING_RADIUS_FRAC


func _run(delta: float) -> void:
	_angle += Balance.RING_SPEED * delta
	var amount: float = dps() * delta * Balance.RING_HIT_SCALE
	for k in Balance.RING_ORBS:
		drill.asteroid.damage_area(drill.global_position + _orb_local(k), Balance.RING_ORB_RADIUS, amount)
	queue_redraw()


func _draw() -> void:
	var r: float = drill.range_px * Balance.RING_RADIUS_FRAC
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(Palette.MINT, 0.18), 3.0)
	for k in Balance.RING_ORBS:
		var p: Vector2 = _orb_local(k)
		draw_circle(p, Balance.RING_ORB_RADIUS, Color(Palette.MINT, 0.22))
		draw_circle(p, Balance.RING_ORB_RADIUS * 0.6, Color(Palette.MINT, 0.85))
		draw_circle(p, Balance.RING_ORB_RADIUS * 0.28, Color.WHITE)
