class_name SkillBar
extends Control
## Row above the Programs panel: three skill buttons (Phase 4 makes them work) and the buy-amount toggle.

signal skill_pressed(index: int)

const BOX: float = 104.0
const GAP: float = 18.0
const NAMES: Array[String] = ["Overclock", "Format C:", "Ctrl+A"]
const UNLOCK_AT: Array[int] = [2, 4, 6]

var _btns: Array[Button] = []
var _buy_btn: Button


func _ready() -> void:
	for k in 3:
		var b := Hud.overlay_button(24)
		b.pressed.connect(func() -> void: skill_pressed.emit(k))
		add_child(b)
		_btns.append(b)
	_buy_btn = Hud.overlay_button(24)
	_buy_btn.pressed.connect(func() -> void: GameState.set_buy_mode((GameState.buy_mode + 1) % 3))
	add_child(_buy_btn)
	GameState.buy_mode_changed.connect(queue_redraw)
	resized.connect(_place)
	_place()


func _box_rect(k: int) -> Rect2:
	return Rect2(12.0 + k * (BOX + GAP), 6.0, BOX, BOX)


func _buy_rect() -> Rect2:
	return Rect2(size.x - 12.0 - 170.0, 6.0, 170.0, BOX)


func _place() -> void:
	for k in 3:
		var r: Rect2 = _box_rect(k)
		_btns[k].position = r.position
		_btns[k].size = r.size
	var br: Rect2 = _buy_rect()
	_buy_btn.position = br.position
	_buy_btn.size = br.size
	queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var font: Font = Hud.body()
	for k in 3:
		var r: Rect2 = _box_rect(k)
		var unlocked: bool = GameState.best_asteroid >= UNLOCK_AT[k]
		var col: Color = Palette.MINT if unlocked else Palette.DIM
		Hud.box(self, r, col, Palette.PANEL)
		_glyph(k, r.get_center(), col)
		if not unlocked:
			var bc: Vector2 = r.position + Vector2(r.size.x - 6.0, 4.0)
			draw_circle(bc, 24.0, Palette.CYAN)
			draw_string(font, bc + Vector2(-24, 10), str(UNLOCK_AT[k]), HORIZONTAL_ALIGNMENT_CENTER, 48.0, 30, Palette.BG_BLACK)
	var br: Rect2 = _buy_rect()
	Hud.box(self, br, Palette.BONE, Palette.PANEL)
	Hud.brackets(self, br, Palette.CYAN)
	var labels: Array[String] = ["x1", "x10", "MAX"]
	draw_string(font, Vector2(br.position.x, br.position.y + 38), "BUY", HORIZONTAL_ALIGNMENT_CENTER, br.size.x, 26, Palette.DIM)
	draw_string(font, Vector2(br.position.x, br.position.y + 82), labels[GameState.buy_mode], HORIZONTAL_ALIGNMENT_CENTER, br.size.x, 42, Palette.BONE)


func _glyph(k: int, c: Vector2, col: Color) -> void:
	var s: float = 30.0
	match k:
		0:  # lightning bolt
			draw_colored_polygon(PackedVector2Array([c + Vector2(6, -s), c + Vector2(-14, 4), c + Vector2(-1, 4), c + Vector2(-7, s), c + Vector2(15, -6), c + Vector2(2, -6)]), col)
		1:  # circle with X
			draw_arc(c, s * 0.9, 0.0, TAU, 24, col, 5.0)
			draw_line(c + Vector2(-s * 0.5, -s * 0.5), c + Vector2(s * 0.5, s * 0.5), col, 5.0)
			draw_line(c + Vector2(-s * 0.5, s * 0.5), c + Vector2(s * 0.5, -s * 0.5), col, 5.0)
		2:  # select-all box
			draw_rect(Rect2(c - Vector2(s * 0.85, s * 0.85), Vector2(s * 1.7, s * 1.7)), col, false, 4.0)
			draw_rect(Rect2(c - Vector2(s * 0.4, s * 0.4), Vector2(s * 0.8, s * 0.8)), col)
