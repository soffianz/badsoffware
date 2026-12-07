class_name Boomerang
extends ProgramBase
## Program 3: flies out in a looping arc toward a cluster, pierces everything, returns to the drill.

var _flying: bool = false
var _cool: float = 0.6
var _t: float = 0.0
var _rel: Vector2 = Vector2.ZERO
var _pos: Vector2 = Vector2.ZERO   # world position
var _spin: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func _run(delta: float) -> void:
	_spin += delta * 14.0
	if not _flying:
		_cool -= delta
		if _cool <= 0.0:
			_launch()
		return
	_t += delta / Balance.BOOMERANG_DURATION
	if _t >= 1.0:
		_flying = false
		_cool = Balance.BOOMERANG_COOLDOWN
		queue_redraw()
		return
	var d: float = _rel.length()
	var perp: Vector2 = _rel.orthogonal().normalized()
	_pos = drill.global_position + _rel * sin(PI * _t) + perp * d * 0.35 * sin(TAU * _t)
	drill.asteroid.damage_area(_pos, Balance.BOOMERANG_RADIUS, dps() * delta * Balance.BOOMERANG_HIT_SCALE)
	queue_redraw()


func _launch() -> void:
	var best: Vector2 = Vector2.INF
	var best_n: int = -1
	for k in 6:
		var p: Vector2 = drill.asteroid.random_solid_pos(_rng)
		if p == Vector2.INF:
			break
		var dist: float = p.distance_to(drill.global_position)
		if dist > Balance.BOOMERANG_MAX_DIST or dist < Balance.CELL_PX:
			continue
		var n: int = drill.asteroid.count_blocks(p, Balance.CELL_PX * 1.1)
		if n > best_n:
			best_n = n
			best = p
	if best == Vector2.INF:
		best = drill.global_position + Vector2.from_angle(_rng.randf() * TAU) * Balance.CELL_PX * 5.0
	_rel = best - drill.global_position
	_flying = true
	_t = 0.0


func _draw() -> void:
	if not _flying:
		return
	var tf := Transform2D(_spin, to_local(_pos))
	var pts := PackedVector2Array([
		Vector2(-26, -4), Vector2(0, -28), Vector2(26, -4), Vector2(13, 0), Vector2(0, -13), Vector2(-13, 0),
	])
	var out := PackedVector2Array()
	for v in pts:
		out.append(tf * v)
	draw_colored_polygon(out, Palette.PALE_YELLOW)
	out.append(out[0])
	draw_polyline(out, Palette.HOT_PINK, 3.0)
