class_name IconView
extends Control
## Tiny line icons drawn in code (24 unit grid), so there are no image assets to ship.

var kind: String = "dot"
var color: Color = Color.WHITE
var filled: bool = false


static func make(k: String, c: Color, px: float = 34.0) -> IconView:
	var v: IconView = IconView.new()
	v.kind = k
	v.color = c
	v.custom_minimum_size = Vector2(px, px)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func set_color(c: Color) -> void:
	if c != color:
		color = c
		queue_redraw()


func set_filled(f: bool) -> void:
	if f != filled:
		filled = f
		queue_redraw()


func _draw() -> void:
	var u: float = minf(size.x, size.y) / 24.0
	var o: Vector2 = (size - Vector2(24, 24) * u) * 0.5
	var w: float = maxf(1.6, 1.7 * u)
	var p: Callable = func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * u
	match kind:
		"dot":
			var c: Vector2 = p.call(12.0, 12.0)
			if filled:
				draw_circle(c, 6.0 * u, Color(color, 0.25))
				draw_circle(c, 4.2 * u, color)
				draw_circle(c, 1.6 * u, Color(1, 1, 1, 0.9))
			else:
				draw_arc(c, 5.0 * u, 0.0, TAU, 28, Color(color, 0.45), w * 0.8, true)
		"cube":
			var pts: PackedVector2Array = PackedVector2Array([
				p.call(12.0, 2.5), p.call(20.5, 7.2), p.call(20.5, 16.8), p.call(12.0, 21.5),
				p.call(3.5, 16.8), p.call(3.5, 7.2), p.call(12.0, 2.5)])
			draw_polyline(pts, color, w, true)
			draw_polyline(PackedVector2Array([p.call(3.5, 7.2), p.call(12.0, 12.0), p.call(20.5, 7.2)]), color, w * 0.8, true)
			draw_line(p.call(12.0, 12.0), p.call(12.0, 21.5), color, w * 0.8, true)
		"bars":
			for k in range(4):
				var x: float = 5.0 + float(k) * 4.6
				var h: Array = [8.0, 15.0, 11.0, 17.0]
				draw_line(p.call(x, 20.0), p.call(x, 20.0 - float(h[k])), color, w, true)
		"gear":
			var c2: Vector2 = p.call(12.0, 12.0)
			draw_arc(c2, 3.6 * u, 0.0, TAU, 24, color, w, true)
			draw_arc(c2, 7.4 * u, 0.0, TAU, 32, color, w, true)
			for k in range(8):
				var a: float = TAU * float(k) / 8.0
				draw_line(c2 + Vector2(cos(a), sin(a)) * 7.4 * u, c2 + Vector2(cos(a), sin(a)) * 10.2 * u, color, w * 1.4, true)
		"chev":
			draw_polyline(PackedVector2Array([p.call(5.0, 6.0), p.call(12.0, 12.5), p.call(19.0, 6.0)]), color, w, true)
			draw_polyline(PackedVector2Array([p.call(5.0, 12.5), p.call(12.0, 19.0), p.call(19.0, 12.5)]), color, w, true)
		"chev_up":
			draw_polyline(PackedVector2Array([p.call(5.0, 18.0), p.call(12.0, 11.5), p.call(19.0, 18.0)]), color, w, true)
			draw_polyline(PackedVector2Array([p.call(5.0, 11.5), p.call(12.0, 5.0), p.call(19.0, 11.5)]), color, w, true)
		"cart":
			draw_polyline(PackedVector2Array([p.call(2.0, 4.0), p.call(5.0, 4.0), p.call(8.0, 16.0), p.call(19.0, 16.0), p.call(21.0, 7.0), p.call(5.8, 7.0)]), color, w, true)
			draw_arc(p.call(9.5, 20.0), 1.6 * u, 0.0, TAU, 14, color, w, true)
			draw_arc(p.call(17.5, 20.0), 1.6 * u, 0.0, TAU, 14, color, w, true)
		"bolt":
			draw_polyline(PackedVector2Array([p.call(13.5, 2.0), p.call(5.0, 13.5), p.call(11.0, 13.5), p.call(10.0, 22.0), p.call(19.0, 10.0), p.call(13.0, 10.0), p.call(13.5, 2.0)]), color, w, true)
		"reboot":
			var c3: Vector2 = p.call(12.0, 12.5)
			draw_arc(c3, 8.0 * u, -PI * 0.15, PI * 1.45, 36, color, w, true)
			var tip: Vector2 = c3 + Vector2(cos(-PI * 0.15), sin(-PI * 0.15)) * 8.0 * u
			draw_line(tip, tip + Vector2(-1.0, -5.0) * u, color, w, true)
			draw_line(tip, tip + Vector2(5.0, 1.5) * u, color, w, true)
		"speaker", "speaker_off":
			draw_polyline(PackedVector2Array([p.call(3.0, 9.0), p.call(8.0, 9.0), p.call(13.0, 4.5), p.call(13.0, 19.5), p.call(8.0, 15.0), p.call(3.0, 15.0), p.call(3.0, 9.0)]), color, w, true)
			if kind == "speaker":
				draw_arc(p.call(13.5, 12.0), 4.0 * u, -PI * 0.35, PI * 0.35, 12, color, w, true)
				draw_arc(p.call(13.5, 12.0), 8.0 * u, -PI * 0.35, PI * 0.35, 12, color, w, true)
			else:
				draw_line(p.call(16.0, 8.5), p.call(22.0, 15.5), color, w, true)
				draw_line(p.call(22.0, 8.5), p.call(16.0, 15.5), color, w, true)
		"rate":
			draw_polyline(PackedVector2Array([p.call(6.0, 13.0), p.call(12.0, 6.5), p.call(18.0, 13.0)]), color, w, true)
			draw_line(p.call(12.0, 6.5), p.call(12.0, 19.0), color, w, true)
