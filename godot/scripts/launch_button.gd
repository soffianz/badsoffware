class_name LaunchButton
extends Control
## Reboot CTA styled as a hazard-striped launch switch under a hinged cover.
## First tap lifts the cover, a second tap on the button fires. The cover drops after a few seconds.

signal fired

var enabled: bool = false
var open: float = 0.0
var target: float = 0.0
var left: float = 0.0
var btn_sb: StyleBoxFlat = StyleBoxFlat.new()
var plate_sb: StyleBoxFlat = StyleBoxFlat.new()
var pressed_t: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(0, 230)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	btn_sb.set_corner_radius_all(16)
	btn_sb.set_border_width_all(4)
	plate_sb.set_corner_radius_all(10)
	plate_sb.set_border_width_all(3)
	plate_sb.bg_color = Color(0.05, 0.02, 0.02, 0.96)


func reset() -> void:
	target = 0.0
	open = 0.0
	left = 0.0
	queue_redraw()


func _plate() -> Rect2:
	return Rect2(26.0, 22.0, size.x - 52.0, size.y - 44.0)


func _button_rect() -> Rect2:
	var p: Rect2 = _plate()
	return Rect2(p.position + Vector2(34.0, 24.0), p.size - Vector2(68.0, 48.0))


func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = e as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	if not enabled:
		Sfx.play("deny")
		return
	if target < 0.5:
		target = 1.0
		left = Balance.COVER_AUTO_CLOSE_SEC
		Sfx.play("click")
		Sfx.buzz(12)
	elif open > 0.85 and _button_rect().has_point(mb.position):
		pressed_t = 0.25
		target = 0.0
		fired.emit()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var changed: bool = false
	if target > 0.5:
		left -= delta
		if left <= 0.0:
			target = 0.0
			Sfx.play("click")
	if not is_equal_approx(open, target):
		open = move_toward(open, target, delta * 5.0)
		changed = true
	if pressed_t > 0.0:
		pressed_t -= delta
		changed = true
	# the pulse only runs while the switch is live
	if enabled:
		changed = true
	if changed:
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var hot: Color = Color.html("#FF2A2A") if enabled else Color(0.35, 0.35, 0.37)
	var dark: Color = Color(0.07, 0.03, 0.03) if enabled else Color(0.08, 0.08, 0.09)
	# hazard stripes
	draw_rect(Rect2(0.0, 0.0, w, h), dark)
	var step: float = 38.0
	var x: float = -h
	while x < w:
		var poly: PackedVector2Array = PackedVector2Array([
			Vector2(x, h), Vector2(x + step, h), Vector2(x + step + h, 0.0), Vector2(x + h, 0.0)])
		draw_colored_polygon(poly, Color(hot, 0.85 if enabled else 0.4))
		x += step * 2.0
	# plate
	var pl: Rect2 = _plate()
	plate_sb.border_color = Color(hot, 0.9)
	draw_style_box(plate_sb, pl)
	# the button
	var br: Rect2 = _button_rect()
	var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 2.4)
	var press: float = clampf(pressed_t / 0.25, 0.0, 1.0)
	if enabled:
		btn_sb.bg_color = Color(0.85 - 0.25 * press, 0.05, 0.05)
		btn_sb.border_color = Color(1.0, 0.45, 0.4)
		btn_sb.shadow_color = Color(1.0, 0.1, 0.1, 0.25 + 0.35 * open * (0.6 + 0.4 * pulse))
		btn_sb.shadow_size = int(10.0 + 22.0 * open)
	else:
		btn_sb.bg_color = Color(0.2, 0.2, 0.22)
		btn_sb.border_color = Color(0.4, 0.4, 0.42)
		btn_sb.shadow_color = Color(0, 0, 0, 0)
		btn_sb.shadow_size = 0
	draw_style_box(btn_sb, br)
	draw_rect(Rect2(br.position + Vector2(12.0, 8.0), Vector2(br.size.x - 24.0, br.size.y * 0.28)), Color(1, 1, 1, 0.12 if enabled else 0.05))
	draw_string(UIKit.bold_font(), Vector2(br.position.x, br.position.y + br.size.y * 0.5 + 16.0), "REBOOT", HORIZONTAL_ALIGNMENT_CENTER, br.size.x, 46,
		Color(1, 0.93, 0.9) if enabled else Color(0.55, 0.55, 0.58))
	# translucent hinged cover, hinge on the top edge, foreshortens as it flips up
	var cv: Rect2 = br.grow(14.0)
	var ang: float = open * 1.5
	var ch: float = cv.size.y * cos(ang)
	if ch > 2.0:
		var tint: Color = Color(1.0, 0.35, 0.3, 0.26) if enabled else Color(0.7, 0.7, 0.75, 0.16)
		draw_rect(Rect2(cv.position, Vector2(cv.size.x, ch)), tint)
		draw_rect(Rect2(cv.position, Vector2(cv.size.x, ch)), Color(1, 0.75, 0.7, 0.8 if enabled else 0.4), false, 3.0)
		draw_rect(Rect2(cv.position + Vector2(10.0, 8.0), Vector2(cv.size.x * 0.35, maxf(0.0, ch * 0.18))), Color(1, 1, 1, 0.1))
	draw_rect(Rect2(cv.position + Vector2(cv.size.x * 0.12, -9.0), Vector2(cv.size.x * 0.76, 9.0)), Color(0.55, 0.55, 0.58))
