class_name BreakFx
extends Node2D
## Pooled pixel-scatter particles. One ring buffer, one _draw call, no node per particle.

const GRAVITY: float = 700.0

var _pos: PackedVector2Array = PackedVector2Array()
var _vel: PackedVector2Array = PackedVector2Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _size: PackedFloat32Array = PackedFloat32Array()
var _col: PackedColorArray = PackedColorArray()
var _next: int = 0
var _busy: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	var n: int = Balance.FX_MAX_PARTICLES
	_pos.resize(n)
	_vel.resize(n)
	_life.resize(n)
	_size.resize(n)
	_col.resize(n)


func burst(world_pos: Vector2, color: Color, count: int = Balance.FX_PER_BLOCK) -> void:
	for k in count:
		var i: int = _next
		_next = (_next + 1) % Balance.FX_MAX_PARTICLES
		_pos[i] = world_pos + Vector2(_rng.randf_range(-14, 14), _rng.randf_range(-14, 14))
		_vel[i] = Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(90.0, 340.0)
		_life[i] = _rng.randf_range(0.3, 0.6)
		_size[i] = _rng.randf_range(7.0, 15.0)
		_col[i] = color
	_busy = 0.7


func _process(delta: float) -> void:
	if _busy <= 0.0:
		return
	_busy -= delta
	for i in Balance.FX_MAX_PARTICLES:
		if _life[i] > 0.0:
			_life[i] -= delta
			_vel[i].y += GRAVITY * delta
			_pos[i] += _vel[i] * delta
	queue_redraw()


func _draw() -> void:
	for i in Balance.FX_MAX_PARTICLES:
		var l: float = _life[i]
		if l <= 0.0:
			continue
		var c: Color = _col[i]
		c.a = clampf(l / 0.25, 0.0, 1.0)
		var s: float = _size[i]
		draw_rect(Rect2(_pos[i] - Vector2(s, s) * 0.5, Vector2(s, s)), c)
