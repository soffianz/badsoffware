class_name SystemView
extends Control
## The orbit scene: rings, orbiting processes, glowing core, floating payouts.
## decor = true draws a self-running show system for the home screen (no game state).

var decor: bool = false
var rf: float = 1.0          # radius factor, used by the reboot animation
var flicker: float = 0.0     # 0..1 reboot flicker
var flash: float = 0.0       # white flash on reboot
var t: float = 0.0
var pulse: Array = []        # per orbit pulse after a cycle
var floaters: Array = []     # {text, pos(Vector2), age, col, orbit}
var glow_tex: GradientTexture2D = null
var glow_layer: Layer = null
var touch_glow: Array = []   # per orbit 0..1, lit by touching the ring
var touch_hold: int = -1     # ring currently held down
var window_id: String = "game"   # "game" or "clock": which window this view belongs to (mute is per window)
var ring_vis: float = 1.0        # 0 in the collapsed view: rings and halos hide, orbs and core stay
var hold_t: float = -1.0         # >= 0 while holding the core (zen window switch)
var hold_start: Vector2 = Vector2.ZERO
var arm_flash: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
	for i in range(Balance.MAX_ORBITS):
		pulse.append(0.0)
		touch_glow.append(0.0)
	var g: Gradient = Gradient.new()
	# smooth, gaussian-ish falloff so the glow melts into the dark instead of showing a hard edge
	g.offsets = PackedFloat32Array([0.0, 0.12, 0.28, 0.45, 0.65, 0.85, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.62), Color(1, 1, 1, 0.30), Color(1, 1, 1, 0.12),
		Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.008), Color(1, 1, 1, 0.0)])
	glow_tex = GradientTexture2D.new()
	glow_tex.gradient = g
	glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(0.5, 0.5)
	glow_tex.fill_to = Vector2(1.0, 0.5)
	glow_tex.width = 256
	glow_tex.height = 256
	glow_layer = Layer.new()
	glow_layer.view = self
	glow_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(glow_layer)


func _ready() -> void:
	if not decor:
		Game.cycle_fired.connect(_on_cycle)


## Nearest ring to a touch point, or -1 if the touch is not close to any ring.
func _ring_at(p: Vector2) -> int:
	if ring_vis < 0.4:
		return -1
	var d: float = p.distance_to(_centre())
	var best: int = -1
	var best_gap: float = 46.0
	for i in range(_count()):
		var gap: float = absf(d - ring_radius(i))
		if gap < best_gap:
			best_gap = gap
			best = i
	return best


func _gui_input(e: InputEvent) -> void:
	if decor:
		return
	if e is InputEventMouseButton:
		var mb: InputEventMouseButton = e as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if not mb.pressed:
			hold_t = -1.0
		elif bool(Game.s.zenUnlocked) and mb.position.distance_to(_centre()) < 72.0 * rf:
			hold_t = 0.0
			hold_start = mb.position
			touch_hold = -1
			return
		touch_hold = _ring_at(mb.position) if mb.pressed else -1
		if touch_hold >= 0:
			touch_glow[touch_hold] = 1.0
	elif e is InputEventMouseMotion and hold_t >= 0.0:
		# moving away before the hold completes is a swipe, not a hold
		if hold_t < Balance.ZEN_HOLD_SEC and (e as InputEventMouseMotion).position.distance_to(hold_start) > 60.0:
			hold_t = -1.0
	elif e is InputEventMouseMotion and touch_hold >= 0:
		var mm: InputEventMouseMotion = e as InputEventMouseMotion
		var r: int = _ring_at(mm.position)
		if r >= 0:
			touch_hold = r
			touch_glow[r] = 1.0


func _on_cycle(i: int, amt: float) -> void:
	pulse[i] = 1.0
	if not Game.window_muted(window_id) and (window_id == "game" or bool(Game.s.zenUnlocked)):
		Sfx.play_orbit(i)
	if not bool(Game.s.settings.floaty):
		return
	var pos: Vector2 = _body_pos(i)
	for f in floaters:
		if int(f.orbit) == i and float(f.age) < Balance.FLOAT_MERGE_SEC:
			f["amt"] = float(f.amt) + amt
			f["text"] = "+" + Fmt.short(float(f.amt))
			return
	if floaters.size() >= Balance.MAX_FLOATERS:
		floaters.pop_front()
	floaters.append({"text": "+" + Fmt.short(amt), "amt": amt, "pos": pos, "age": 0.0, "orbit": i})


func _process(delta: float) -> void:
	t += delta
	for i in range(pulse.size()):
		pulse[i] = maxf(0.0, float(pulse[i]) - delta * 3.0)
	arm_flash = maxf(0.0, arm_flash - delta * 2.5)
	if hold_t >= 0.0 and hold_t < Balance.ZEN_HOLD_SEC:
		hold_t += delta
		if hold_t >= Balance.ZEN_HOLD_SEC:
			hold_t = Balance.ZEN_HOLD_SEC + 0.001
			Game.zen_armed_until = Game.now_ms() + Balance.ZEN_ARM_SEC * 1000.0
			arm_flash = 1.0
			Input.vibrate_handheld(40)   # regardless of the haptics setting
			Sfx.play("click")
	for i in range(touch_glow.size()):
		if i == touch_hold:
			touch_glow[i] = 1.0
		else:
			touch_glow[i] = maxf(0.0, float(touch_glow[i]) - delta * 1.4)
	for f in floaters:
		f["age"] = float(f.age) + delta
	floaters = floaters.filter(func(f: Dictionary) -> bool: return float(f.age) < 1.1)
	flash = maxf(0.0, flash - delta * 1.8)
	queue_redraw()
	glow_layer.queue_redraw()


# --- geometry
func _centre() -> Vector2:
	return size * 0.5


func _count() -> int:
	return 5 if decor else int(Game.s.orbits)


func ring_radius(i: int) -> float:
	var half: float = minf(size.x, size.y) * 0.5 * Balance.ORBIT_FIT
	var n: int = _count()
	var u: float = 1.0 if n <= 1 else float(i) / float(n - 1)
	return half * (0.26 + 0.74 * u) * rf


func _phase(i: int) -> float:
	if decor:
		return fposmod(t / (5.0 + float(i) * 2.2) + float(i) * 0.19, 1.0)
	return float(Game.s.p[i])


func _installed(i: int) -> bool:
	return decor or int(Game.s.lv[i]) > 0


## Even orbits (counting from the inside) run counter-clockwise, odd ones clockwise.
func _dir(i: int) -> float:
	if decor:
		return 1.0
	match String(Game.s.settings.get("spin", "alt")):
		"cw":
			return -1.0
		"ccw":
			return 1.0
	return 1.0 if i % 2 == 0 else -1.0


func _body_pos(i: int) -> Vector2:
	var th: float = -PI * 0.5 - _dir(i) * _phase(i) * TAU
	return _centre() + Vector2(cos(th), sin(th)) * ring_radius(i)


func _col(i: int) -> Color:
	return Palette.PROCS[i]


# --- drawing
func _draw() -> void:
	var c: Vector2 = _centre()
	var n: int = _count()
	var next_i: int = -1
	if not decor:
		next_i = -1
	for i in range(n):
		var r: float = ring_radius(i)
		var col: Color = _col(i)
		var tg: float = float(touch_glow[i])
		if tg > 0.0:
			draw_arc(c, r, 0.0, TAU, 160, Color(col.lerp(Color.WHITE, 0.5), 0.9 * tg * ring_vis), 3.0 + 3.0 * tg, true)
		if _installed(i):
			if ring_vis > 0.01:
				draw_arc(c, r, 0.0, TAU, 160, Color(col, (0.85 + 0.15 * float(pulse[i])) * ring_vis), 2.0, true)
			# trail behind the body (the body travels counter-clockwise)
			var th: float = -PI * 0.5 - _dir(i) * _phase(i) * TAU
			var steps: int = 36
			var span: float = clampf(300.0 / maxf(r, 1.0), 0.45, 1.7)
			var da: float = span / float(steps)
			for k in range(steps):
				var f0: float = float(k) / float(steps)
				var a0: float = th + _dir(i) * float(k) * da
				var a1: float = th + _dir(i) * float(k + 1) * da
				var al: float = 0.85 * pow(1.0 - f0, 1.6)
				draw_arc(c, r, minf(a0, a1), maxf(a0, a1) + 0.003, 3, Color(col.lerp(Color.WHITE, 0.25 * (1.0 - f0)), al), lerpf(6.0, 1.5, f0), true)
		elif ring_vis > 0.01:
			draw_arc(c, r, 0.0, TAU, 160, Color(col, 0.32 * ring_vis), 1.5, true)
	# bodies
	for i in range(n):
		if not _installed(i):
			continue
		var pos: Vector2 = _body_pos(i)
		var rad: float = (11.0 + 4.0 * float(pulse[i])) * (1.0 if n > 6 else 1.2)
		draw_circle(pos, rad * 1.5, Color(_col(i), 0.22))
		draw_circle(pos, rad, _col(i))
		draw_circle(pos, rad * 0.5, Palette.CORE_C if Palette.LIGHT else Color(1, 1, 1, 0.95))
	# core
	var half: float = minf(size.x, size.y) * 0.5 * Balance.ORBIT_FIT
	if ring_vis > 0.01:
		draw_arc(c, half * 0.15 * rf, 0.0, TAU, 96, Color(Palette.CORE_A, 0.7 * ring_vis), 1.5, true)
	var core_r: float = 27.0 * rf * (1.0 + 0.07 * sin(t * 2.1))
	draw_circle(c, core_r, Palette.CORE_A)
	draw_circle(c, core_r * 0.72, Palette.CORE_B)
	draw_circle(c, core_r * 0.34, Palette.CORE_C)
	if hold_t > 0.0:
		var fr: float = clampf(hold_t / Balance.ZEN_HOLD_SEC, 0.0, 1.0)
		draw_arc(c, 46.0 * rf, 0.0, TAU, 48, Color(Palette.ACCENT, 0.2), 4.0, true)
		draw_arc(c, 46.0 * rf, -PI * 0.5, -PI * 0.5 + TAU * fr, 48, Palette.ACCENT, 5.0, true)
	if arm_flash > 0.0:
		draw_circle(c, core_r * (1.0 + 1.6 * (1.0 - arm_flash)), Color(Palette.CORE_C, 0.6 * arm_flash))
	# floaters
	for f in (floaters if ring_vis > 0.5 else []):
		var age: float = float(f.age)
		var p: Vector2 = Vector2(f.pos) + Vector2(0, -age * 46.0)
		var a: float = clampf(1.0 - age / 1.1, 0.0, 1.0)
		var col2: Color = _col(int(f.orbit))
		draw_string(UIKit.bold_font(), p + Vector2(-40, 0), String(f.text), HORIZONTAL_ALIGNMENT_CENTER, 80.0, 26, Color(col2.lerp(Color.WHITE, 0.4), a))
	if flicker > 0.0 and fmod(t * 24.0, 2.0) < 1.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.08 * flicker))
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, flash * 0.8))


func _dashed_ring(c: Vector2, r: float, col: Color) -> void:
	var segs: int = 48
	for k in range(segs):
		if k % 2 == 0:
			var a0: float = TAU * float(k) / float(segs)
			var a1: float = TAU * float(k + 1) / float(segs)
			draw_arc(c, r, a0, a1, 4, col, 1.5, true)


func paint_glow(layer: Control) -> void:
	var c: Vector2 = _centre()
	var hi: bool = decor or String(Game.s.settings.glow) == "high"
	var k: float = (1.0 if hi else 0.55) * Palette.GLOW
	if k <= 0.001:
		return
	var breathe: float = 0.88 + 0.12 * sin(t * 1.6)
	# soft halo hugging each live ring
	for i in range(_count()):
		if not _installed(i):
			continue
		var col: Color = _col(i)
		var r: float = ring_radius(i)
		var boost: float = 0.5 * float(pulse[i])
		layer.draw_arc(c, r, 0.0, TAU, 160, Color(col, (0.05 + boost * 0.12) * k * ring_vis), 22.0, true)
		layer.draw_arc(c, r, 0.0, TAU, 160, Color(col, (0.09 + boost * 0.2) * k * ring_vis), 9.0, true)
	for i in range(_count()):
		var tg2: float = float(touch_glow[i])
		if tg2 > 0.0:
			var rr: float = ring_radius(i)
			layer.draw_arc(c, rr, 0.0, TAU, 160, Color(_col(i), 0.18 * tg2 * ring_vis), 54.0, true)
			layer.draw_arc(c, rr, 0.0, TAU, 160, Color(_col(i), 0.35 * tg2 * ring_vis), 26.0, true)
			layer.draw_arc(c, rr, 0.0, TAU, 160, Color(_col(i).lerp(Color.WHITE, 0.5), 0.6 * tg2 * ring_vis), 10.0, true)
	# core: wide teal bloom, mid green, hot white centre
	_glow(layer, c, 240.0 * rf, Color(Palette.CORE_A, 0.2 * k * breathe))
	_glow(layer, c, 130.0 * rf, Color(Palette.CORE_B, 0.36 * k * breathe))
	_glow(layer, c, 66.0 * rf, Color(Palette.CORE_B.lerp(Color.WHITE, 0.4), 0.6 * k))
	_glow(layer, c, 38.0 * rf, Color(Palette.CORE_C, 0.55 * k))
	# bodies: layered halo, flares on payout
	for i in range(_count()):
		if not _installed(i):
			continue
		var pos: Vector2 = _body_pos(i)
		var col2: Color = _col(i)
		var p: float = float(pulse[i])
		var kk: float = 0.7 + 0.3 * k
		_glow(layer, pos, (120.0 + 70.0 * p) * kk, Color(col2, 0.26 + 0.2 * p))
		_glow(layer, pos, (56.0 + 30.0 * p) * kk, Color(col2, 0.55 + 0.2 * p))
		_glow(layer, pos, (24.0 + 12.0 * p) * kk, Color(col2.lerp(Color.WHITE, 0.5), 0.95))
		# soft neon wash along the trail
		var r2: float = ring_radius(i)
		var th2: float = -PI * 0.5 - _dir(i) * _phase(i) * TAU
		var span2: float = clampf(300.0 / maxf(r2, 1.0), 0.45, 1.7)
		for q in range(12):
			var f1: float = float(q) / 12.0
			var b0: float = th2 + _dir(i) * span2 * f1
			var b1: float = th2 + _dir(i) * span2 * (f1 + 1.0 / 12.0)
			layer.draw_arc(c, r2, minf(b0, b1), maxf(b0, b1) + 0.004, 4, Color(col2, 0.22 * pow(1.0 - f1, 1.5) * k), 16.0, true)


func _glow(layer: Control, pos: Vector2, r: float, col: Color) -> void:
	layer.draw_texture_rect(glow_tex, Rect2(pos - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), false, col)
