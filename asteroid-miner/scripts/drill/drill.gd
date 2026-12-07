class_name Drill
extends Node2D
## The ship (a glowing orb). It flies in open space AROUND the asteroid and can never enter the rock's
## area (the remaining blocks with small bays and craters filled in). It slides along the rim; as the rock shrinks, it follows.
## AUTO: picks clusters itself. DRAG: follows the finger. After release it HOLDs, then AUTO.

enum Mode { AUTO, DRAG, HOLD }

var asteroid: AsteroidGrid
var range_px: float = Balance.DRILL_RANGE
var speed_mult: float = 1.0
var mode: Mode = Mode.AUTO
var bounds: Rect2 = Rect2(0, 0, 1080, 1152)   # open space the ship may fly in

var _vel: Vector2 = Vector2.ZERO
var _target: Vector2 = Vector2.INF
var _think_t: float = 0.0
var _pick_age: float = 0.0
var _stuck_t: float = 0.0
var _detour_left: float = 0.0
var _last_pos: Vector2 = Vector2.ZERO
var _drag_target: Vector2 = Vector2.ZERO
var _hold_left: float = 0.0
var _ring_angle: float = 0.0
var _pulse_t: float = 0.0
var _trail: Line2D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()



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
	var progs: Array[ProgramBase] = [
		CursorBeam.new(), LoadingRing.new(), Boomerang.new(), PopupBarrage.new(), BlueScreenNova.new(),
	]
	for i in progs.size():
		progs[i].drill = self
		progs[i].index = i
		add_child(progs[i])


func reset_state(spawn: Vector2) -> void:
	global_position = spawn
	_last_pos = spawn
	_vel = Vector2.ZERO
	_target = Vector2.INF
	_stuck_t = 0.0
	_detour_left = 0.0
	mode = Mode.AUTO
	_trail.clear_points()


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
	_pulse_t += delta
	match mode:
		Mode.AUTO:
			_auto_move(delta)
		Mode.DRAG:
			var want: Vector2 = global_position.lerp(_drag_target, 1.0 - exp(-12.0 * delta))
			_move(want - global_position)
		Mode.HOLD:
			_hold_left -= delta
			if _hold_left <= 0.0:
				mode = Mode.AUTO
				_target = Vector2.INF
	_update_trail()
	queue_redraw()


func _auto_move(delta: float) -> void:
	_think_t -= delta
	if _think_t <= 0.0:
		_think_t = 0.4
		_think()
	if _target == Vector2.INF:
		_vel = _vel.lerp(Vector2.ZERO, 1.0 - exp(-4.0 * delta))
		return
	var dir: Vector2 = (_target - global_position).normalized()
	_vel = _vel.lerp(dir * Balance.DRILL_SPEED * speed_mult * GameState.speed_buff_mult(), 1.0 - exp(-3.0 * delta))
	_move(_vel * delta)


## Decide what to do every 0.4s: keep drilling here, find a new cluster, or detour round the rock.
func _think() -> void:
	var moved: float = global_position.distance_to(_last_pos)
	_last_pos = global_position
	_pick_age += 0.4
	var local: int = asteroid.count_blocks(global_position, range_px * 0.9)
	if _detour_left > 0.0:
		_detour_left -= 0.4
		if _detour_left <= 0.0 or global_position.distance_to(_target) < 40.0:
			_detour_left = 0.0
			_target = Vector2.INF
		else:
			return
	if local >= Balance.DRILL_MIN_LOCAL_BLOCKS:
		_stuck_t = 0.0
		if _target == Vector2.INF:
			_pick_target()
		return
	# Nothing much in range here: move on.
	_stuck_t = _stuck_t + 0.4 if moved < 8.0 else 0.0
	if _stuck_t >= 1.2:
		_start_detour()
	elif _target == Vector2.INF or _pick_age >= 1.2 or global_position.distance_to(_target) < 40.0:
		_pick_target()


## Sample a few random remaining blocks, head for the one with the most blocks around it.
func _pick_target() -> void:
	_pick_age = 0.0
	var best: Vector2 = Vector2.INF
	var best_score: float = -INF
	for k in Balance.DRILL_SAMPLES:
		var p: Vector2 = asteroid.random_solid_pos(_rng)
		if p == Vector2.INF:
			break
		var score: float = float(asteroid.count_blocks(p, range_px * 0.9)) - global_position.distance_to(p) * 0.02
		if score > best_score:
			best_score = score
			best = p
	_target = best


## Stuck behind rock: fly to a random open point in space, then pick again.
func _start_detour() -> void:
	_stuck_t = 0.0
	for k in 30:
		var p: Vector2 = Vector2(
			_rng.randf_range(bounds.position.x, bounds.end.x),
			_rng.randf_range(bounds.position.y, bounds.end.y))
		if not _blocked(p):
			_target = p
			_detour_left = 3.0
			return
	_target = Vector2.INF


func _blocked(p: Vector2) -> bool:
	return asteroid.in_field(p, Balance.HULL_CLEARANCE) or asteroid.count_blocks(p, Balance.DRILL_BODY_RADIUS) > 0


## Can we slide along the hull outline instead of stopping dead?
func _slide_ok(p: Vector2, sub: Vector2) -> bool:
	var n: Vector2 = asteroid.field_outward(p)
	if n == Vector2.ZERO:
		return false
	return not _blocked(p + sub - n * minf(0.0, sub.dot(n)))


## Move by `step`, sliding along solid blocks instead of entering them, and stay in bounds.
func _move(step: Vector2) -> void:
	var n: int = maxi(1, ceili(step.length() / 5.0))
	var sub: Vector2 = step / float(n)
	var p: Vector2 = global_position
	for k in n:
		var np: Vector2 = p + sub
		if not _blocked(np):
			p = np
		elif _slide_ok(p, sub):
			var nrm: Vector2 = asteroid.field_outward(p)
			p += sub - nrm * minf(0.0, sub.dot(nrm))
			_vel -= nrm * minf(0.0, _vel.dot(nrm))
		elif not _blocked(Vector2(p.x + sub.x, p.y)):
			p.x += sub.x
			_vel.y = 0.0
		elif not _blocked(Vector2(p.x, p.y + sub.y)):
			p.y += sub.y
			_vel.x = 0.0
		else:
			_vel = Vector2.ZERO
			break
	p.x = clampf(p.x, bounds.position.x, bounds.end.x)
	p.y = clampf(p.y, bounds.position.y, bounds.end.y)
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
	# pulsing glowing orb
	var pulse: float = 0.5 + 0.5 * sin(_pulse_t * 4.0)
	var r: float = Balance.DRILL_BODY_RADIUS
	draw_circle(Vector2.ZERO, r * (3.2 + 0.5 * pulse), Color(Palette.HOT_PINK, 0.07))
	draw_circle(Vector2.ZERO, r * (2.3 + 0.35 * pulse), Color(Palette.HOT_PINK, 0.14))
	draw_circle(Vector2.ZERO, r * (1.5 + 0.2 * pulse), Color(Palette.HOT_PINK, 0.35))
	draw_circle(Vector2.ZERO, r * (1.0 + 0.08 * pulse), Color(1.0, 0.82, 0.95, 0.95))
	draw_circle(Vector2.ZERO, r * 0.55, Color.WHITE)
