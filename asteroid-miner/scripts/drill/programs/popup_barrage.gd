class_name PopupBarrage
extends ProgramBase
## Program 4: fake "Not Responding" windows drop onto blocks and explode (small AoE).

class ErrorWindow:
	var pos: Vector2 = Vector2.ZERO   # world target
	var state: int = 0                # 0 falling, 1 exploding
	var t: float = 0.0

var _popups: Array[ErrorWindow] = []
var _timer: float = 0.3
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

const FALL_TIME: float = 0.35
const BOOM_TIME: float = 0.3
const FALL_HEIGHT: float = 320.0
const MAX_POPUPS: int = 14


func _ready() -> void:
	_rng.randomize()


func _run(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = Balance.POPUP_INTERVAL
		_spawn()
	for i in range(_popups.size() - 1, -1, -1):
		var p: ErrorWindow = _popups[i]
		if p.state == 0:
			p.t += delta / FALL_TIME
			if p.t >= 1.0:
				p.state = 1
				p.t = 0.0
				drill.asteroid.damage_area(p.pos, Balance.POPUP_RADIUS,
					dps() * Balance.POPUP_INTERVAL * Balance.POPUP_HIT_SCALE)
		else:
			p.t += delta / BOOM_TIME
			if p.t >= 1.0:
				_popups.remove_at(i)
	queue_redraw()


func _spawn() -> void:
	if _popups.size() >= MAX_POPUPS:
		return
	var best: Vector2 = Vector2.INF
	var best_n: int = -1
	for k in 8:
		var p: Vector2 = drill.asteroid.random_solid_pos(_rng)
		if p == Vector2.INF:
			return
		if p.distance_to(drill.global_position) > Balance.POPUP_MAX_DIST:
			continue
		var n: int = drill.asteroid.count_blocks(p, Balance.POPUP_RADIUS)
		if n > best_n:
			best_n = n
			best = p
	if best == Vector2.INF:
		return
	var pop := ErrorWindow.new()
	pop.pos = best
	_popups.append(pop)


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for p in _popups:
		var c: Vector2 = to_local(p.pos)
		if p.state == 0:
			var e: float = p.t * p.t
			var off: float = -(1.0 - e) * FALL_HEIGHT
			var r := Rect2(c + Vector2(-42, off - 26), Vector2(84, 52))
			draw_rect(r, Palette.WINDOW_GREY)
			draw_rect(Rect2(r.position, Vector2(84, 14)), Color("#C0003A"))
			draw_rect(Rect2(r.position + Vector2(68, 2), Vector2(12, 10)), Palette.WINDOW_GREY)
			draw_string(font, r.position + Vector2(2, 11), "Error", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
			draw_string(font, r.position + Vector2(6, 38), "Not Responding", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.BLACK)
			draw_rect(r, Color.BLACK, false, 2.0)
		else:
			var rr: float = Balance.POPUP_RADIUS * (0.4 + 0.8 * p.t)
			var a: float = 1.0 - p.t
			draw_circle(c, rr, Color(Palette.PALE_YELLOW, 0.35 * a))
			draw_arc(c, rr, 0.0, TAU, 32, Color(Palette.HOT_PINK, a), 5.0)
