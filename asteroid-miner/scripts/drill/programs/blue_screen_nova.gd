class_name BlueScreenNova
extends ProgramBase
## Program 5: every few seconds a blue shockwave hits everything in a large radius.

const WAVE_TIME: float = 0.5

var _timer: float = 2.0
var _wave: float = -1.0       # 0..1 while expanding, -1 idle
var _center: Vector2 = Vector2.ZERO


func _run(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = Balance.NOVA_PERIOD
		_center = drill.global_position
		_wave = 0.0
		drill.asteroid.damage_area(_center, Balance.NOVA_RADIUS, dps() * Balance.NOVA_PERIOD * Balance.NOVA_HIT_SCALE)
	if _wave >= 0.0:
		_wave += delta / WAVE_TIME
		if _wave >= 1.0:
			_wave = -1.0
		queue_redraw()


func _draw() -> void:
	if _wave < 0.0:
		return
	var c: Vector2 = to_local(_center)
	var r: float = Balance.NOVA_RADIUS * (1.0 - pow(1.0 - _wave, 3.0))
	var a: float = 1.0 - _wave
	draw_circle(c, r, Color(0.0, 0.0, 0.67, 0.40 * a))
	draw_arc(c, r, 0.0, TAU, 64, Color(1, 1, 1, a), 8.0)
	draw_arc(c, r * 0.94, 0.0, TAU, 64, Color(Palette.CYAN, a * 0.8), 4.0)
