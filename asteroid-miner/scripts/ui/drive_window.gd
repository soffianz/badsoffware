class_name DriveWindow
extends Control
## Top-right mini window: live mini map of the asteroid, drive name, blocks broken / total, progress bar.

var asteroid: AsteroidGrid
var drill: Drill
var view_rect: Rect2 = Rect2()   # world rectangle the camera currently shows
var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.1:
		_t = 0.0
		queue_redraw()


func _draw() -> void:
	if asteroid == null:
		return
	var w: float = size.x
	Hud.box(self, Rect2(Vector2.ZERO, size))
	var area := Rect2(10, 10, w - 20, w - 20)
	draw_rect(area, Palette.BG_BLACK)
	draw_rect(area, Palette.GRID, false, 2.0)
	var h: float = area.size.y - 8.0
	var map := Rect2(area.position + Vector2((area.size.x - h * 2.0 / 3.0) * 0.5, 4.0), Vector2(h * 2.0 / 3.0, h))
	draw_texture_rect(asteroid.preview_texture(), map, false)
	var g: Rect2 = asteroid.grid_rect()
	if drill != null:
		var dp: Vector2 = map.position + (drill.global_position - g.position) / g.size * map.size
		dp = dp.clamp(area.position + Vector2(5, 5), area.end - Vector2(5, 5))
		draw_rect(Rect2(dp - Vector2(5, 5), Vector2(10, 10)), Palette.MINT)
	if view_rect.size.x > 0.0:
		var vp0: Vector2 = map.position + (view_rect.position - g.position) / g.size * map.size
		var vr := Rect2(vp0, view_rect.size / g.size * map.size).intersection(area)
		if vr.size.x > 0.0:
			draw_rect(vr, Color(1, 1, 1, 0.6), false, 2.0)
	var font: Font = Hud.body()
	draw_string(font, Vector2(12, w + 30), DriveName.of(GameState.asteroid_number), HORIZONTAL_ALIGNMENT_RIGHT, w - 24.0, 34, Palette.BONE)
	draw_string(font, Vector2(12, w + 62), "%s/%s" % [NumFmt.fmt_short(asteroid.broken_blocks), NumFmt.fmt_short(asteroid.total_blocks)],
		HORIZONTAL_ALIGNMENT_RIGHT, w - 24.0, 26, Palette.BONE)
	var bar := Rect2(12, w + 76, w - 24, 14)
	draw_rect(bar, Palette.PANEL_HI)
	var frac: float = clampf(asteroid.cleared_ratio() / Balance.CLEAR_THRESHOLD, 0.0, 1.0)
	var done: bool = asteroid.cleared_ratio() >= Balance.CLEAR_THRESHOLD
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), Palette.MINT if done else Palette.HOT_PINK)
	draw_rect(bar, Palette.DIM, false, 2.0)
