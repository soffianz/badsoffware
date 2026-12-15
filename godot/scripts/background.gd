class_name Background
extends Control
## Sparse twinkling pixels. `rich` (0..1) fades in many more glowing, drifting stars for the collapsed view.

var stars: Array = []
var rich_stars: Array = []   # x, y, phase, size, colour idx, speed, vx, vy
var t: float = 0.0
var rich: float = 0.0
var glow_tex: GradientTexture2D = null
var rain: Array = []         # matrix scheme: x, y, speed, glyph seed
const RICH_COUNT: int = 520


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	for i in range(110):
		# x, y, phase, size, colour, speed, cycle index
		stars.append([rng.randf(), rng.randf(), rng.randf() * TAU, 2.0 + rng.randf() * 1.5, rng.randi() % 5, 0.25 + rng.randf() * 0.6, -1])
	for i in range(RICH_COUNT):
		var a: float = rng.randf() * TAU
		var sp: float = 0.002 + rng.randf() * 0.006
		rich_stars.append([rng.randf(), rng.randf(), rng.randf() * TAU, 1.5 + rng.randf() * 3.0, rng.randi() % 5, 0.4 + rng.randf() * 1.2, cos(a) * sp, sin(a) * sp])
	for i in range(16):
		rain.append([rng.randf(), rng.randf(), 0.08 + rng.randf() * 0.14, rng.randi()])
	# pre-rendered soft sprite, so a glow costs one textured quad and no blur
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.2, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.0)])
	glow_tex = GradientTexture2D.new()
	glow_tex.gradient = g
	glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(0.5, 0.5)
	glow_tex.fill_to = Vector2(1.0, 0.5)
	glow_tex.width = 64
	glow_tex.height = 64


func _process(delta: float) -> void:
	t += delta
	var cols: int = Palette.STARS.size()
	# when a star has fully faded, respawn it somewhere else with a new colour
	for st in stars:
		var cyc: int = floori((t * float(st[5]) + float(st[2])) / TAU)
		if cyc != int(st[6]):
			st[6] = cyc
			st[0] = randf()
			st[1] = randf()
			st[4] = randi() % cols
	if rich > 0.01:
		for rs in rich_stars:
			rs[0] = fposmod(float(rs[0]) + float(rs[6]) * delta, 1.0)
			rs[1] = fposmod(float(rs[1]) + float(rs[7]) * delta, 1.0)
	if Palette.current == "matrix":
		for r in rain:
			r[1] = float(r[1]) + float(r[2]) * delta
			if float(r[1]) > 1.3:
				r[1] = -0.3
				r[0] = randf()
				r[3] = randi()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.SKY)
	var cols: Array[Color] = Palette.STARS
	if Palette.current == "matrix":
		_draw_rain()
	for st in stars:
		var wave: float = sin(t * float(st[5]) + float(st[2]))
		var a: float = pow(maxf(0.0, wave), 2.0) * 0.9
		if a < 0.02:
			continue
		var p: Vector2 = Vector2(float(st[0]) * size.x, float(st[1]) * size.y)
		var s: float = float(st[3])
		draw_rect(Rect2(p, Vector2(s, s)), Color(cols[int(st[4]) % cols.size()], a))
	if rich > 0.01 and not Palette.LIGHT:
		for rs in rich_stars:
			var w: float = 0.5 + 0.5 * sin(t * float(rs[5]) + float(rs[2]))
			var a2: float = (0.25 + 0.75 * w) * rich
			var p2: Vector2 = Vector2(float(rs[0]) * size.x, float(rs[1]) * size.y)
			var s2: float = float(rs[3])
			var c2: Color = cols[int(rs[4]) % cols.size()]
			draw_texture_rect(glow_tex, Rect2(p2 - Vector2(s2 * 3.0, s2 * 3.0), Vector2(s2 * 6.0, s2 * 6.0)), false, Color(c2, a2 * 0.55))
			draw_rect(Rect2(p2 - Vector2(s2 * 0.4, s2 * 0.4), Vector2(s2 * 0.8, s2 * 0.8)), Color(c2.lerp(Color.WHITE, 0.6), a2))
	elif rich > 0.01:
		# on a light scheme the extra stars become fine ink specks
		for rs in rich_stars:
			var p3: Vector2 = Vector2(float(rs[0]) * size.x, float(rs[1]) * size.y)
			var w3: float = 0.5 + 0.5 * sin(t * float(rs[5]) + float(rs[2]))
			draw_rect(Rect2(p3, Vector2(2, 2)), Color(cols[int(rs[4]) % cols.size()], 0.5 * w3 * rich))


func _draw_rain() -> void:
	var f: Font = UIKit.font()
	for r in rain:
		var x: float = float(r[0]) * size.x
		var y: float = float(r[1]) * size.y
		for k in range(12):
			var a: float = (1.0 - float(k) / 12.0) * 0.28
			var ch: String = "01"[(int(r[3]) + k) % 2]
			draw_string(f, Vector2(x, y - float(k) * 30.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color(Palette.ACCENT, a))
