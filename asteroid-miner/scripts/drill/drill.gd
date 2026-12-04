class_name Drill
extends Node2D
## The probe. AUTO: wanders toward dense clusters. DRAG: follows the finger.
## After release it HOLDs for a couple of seconds, then goes back to AUTO.

enum Mode { AUTO, DRAG, HOLD }

var asteroid: AsteroidGrid
var range_px: float = Balance.DRILL_RANGE
var speed_mult: float = 1.0
var mode: Mode = Mode.AUTO

var _vel: Vector2 = Vector2.ZERO
var _target: Vector2 = Vector2.INF
var _retarget_t: float = 0.0
var _drag_target: Vector2 = Vector2.ZERO
var _hold_left: float = 0.0
var _ring_angle: float = 0.0
var _trail: Line2D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

const ARROW: PackedVector2Array = [
	Vector2(0, 0), Vector2(0, 40), Vector2(11, 30), Vector2(19, 46),
	Vector2(27, 42), Vector2(19, 27), Vector2(33, 27),
]


func _ready() -> void:
	_rng.randomize()
	_trail = Line2D.new()
	_trail.top_level = true
	_trail.z_index = -1
	_trail.width = 16.0
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.0))
	curve.add_point(Vector2(1.0, 1.0))
	_trail.width_curve = curve
	var grad := Gradient.new()
	grad.set_color(0, Color(Palette.HOT_PINK, 0.0))
	grad.set_color(1, Color(Palette.HOT_PINK, 0.8))
	_trail.gradient = grad
	add_child(_trail)


func start_drag(pos: Vector2) -> void:
	mode = Mode.DRAG
	_drag_target = pos
	_vel = Vector2.ZERO


func drag_to(pos: Vector2) -> void:
	_drag_target = pos


func end_drag() -> void:
	if mode == Mode.DRAG:
		mode = Mode.HOLD
		_hold_left = Balance.DRAG_HOLD_SECONDS


func _process(delta: float) -> void:
	_ring_angle += delta * 1.2
	match mode:
		Mode.AUTO:
			_auto_move(delta)
		Mode.DRAG:
			global_position = global_position.lerp(_drag_target, 1.0 - exp(-12.0 * delta))
		Mode.HOLD:
			_hold_left -= delta
			if _hold_left <= 0.0:
				mode = Mode.AUTO
				_target = Vector2.INF
	_keep_inside()
	_update_trail()
	queue_redraw()


func _auto_move(delta: float) -> void:
	_retarget_t -= delta
	if _target == Vector2.INF or global_position.distance_to(_target) < 24.0 or _retarget_t <= 0.0:
		_pick_target()
		_retarget_t = Balance.DRILL_RETARGET_SECONDS
	if _target == Vector2.INF:
		return
	var dir: Vector2 = (_target - global_position).normalized()
	_vel = _vel.lerp(dir * Balance.DRILL_SPEED * speed_mult, 1.0 - exp(-3.0 * delta))
	global_position += _vel * delta


## Sample a few random spots, steer to the one with the most blocks in range.
func _pick_target() -> void:
	var best: Vector2 = Vector2.INF
	var best_score: float = -INF
	for k in Balance.DRILL_SAMPLES:
		var p: Vector2 = asteroid.random_solid_pos(_rng)
		if p == Vector2.INF:
			break
		var score: float = float(asteroid.count_blocks(p, range_px * 0.9)) - global_position.distance_to(p) * 0.01
		if score > best_score:
			best_score = score
			best = p
	_target = best


func _keep_inside() -> void:
	var r: Rect2 = asteroid.grid_rect()
	var p: Vector2 = global_position
	if p.x < r.position.x:
		p.x = r.position.x
		_vel.x = absf(_vel.x)
	elif p.x > r.end.x:
		p.x = r.end.x
		_vel.x = -absf(_vel.x)
	if p.y < r.position.y:
		p.y = r.position.y
		_vel.y = absf(_vel.y)
	elif p.y > r.end.y:
		p.y = r.end.y
		_vel.y = -absf(_vel.y)
	global_position = p


func _update_trail() -> void:
	_trail.add_point(global_position)
	while _trail.get_point_count() > 18:
		_trail.remove_point(0)


func _draw() -> void:
	# dashed rotating range ring
	var dashes: int = 24
	var step: float = TAU / dashes
	for k in dashes:
		var a0: float = _ring_angle + k * step
		draw_arc(Vector2.ZERO, range_px, a0, a0 + step * 0.55, 6, Color(Palette.CYAN, 0.7), 3.0)
	# cursor arrow with a pink offset shadow
	var shadow := PackedVector2Array()
	for v in ARROW:
		shadow.append(v + Vector2(3, 3))
	draw_colored_polygon(shadow, Palette.HOT_PINK)
	draw_colored_polygon(ARROW, Palette.BG_DEEP)
	var outline := ARROW.duplicate()
	outline.append(ARROW[0])
	draw_polyline(outline, Palette.CYAN, 3.0)
