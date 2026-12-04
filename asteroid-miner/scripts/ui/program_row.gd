class_name ProgramRow
extends Control
## One Program: name, level, DPS, milestone pips + bar, and a bracketed buy box.

const ROW_H: float = 156.0
const BUY_W: float = 312.0

var index: int = 0
var _buy: Button


func _ready() -> void:
	custom_minimum_size.y = ROW_H
	_buy = Hud.overlay_button(30)
	_buy.pressed.connect(func() -> void: GameState.buy(index))
	add_child(_buy)
	resized.connect(_place)
	_place()
	refresh()


func _buy_rect() -> Rect2:
	return Rect2(size.x - BUY_W - 18.0, 20.0, BUY_W, ROW_H - 40.0)


func _place() -> void:
	var r: Rect2 = _buy_rect()
	_buy.position = r.position
	_buy.size = r.size


func refresh() -> void:
	visible = GameState.program_visible(index)
	if not visible:
		return
	var p: Dictionary = GameState.preview(index)
	var locked: bool = GameState.program_levels[index] == 0
	var cost_txt: String = NumFmt.fmt(p["cost"])
	var cnt: int = p["count"]
	if locked:
		_buy.text = "UNLOCK\n" + cost_txt
	elif cnt > 1:
		_buy.text = "UPGRADE x%d\n%s" % [cnt, cost_txt]
	else:
		_buy.text = "UPGRADE\n" + cost_txt
	_buy.disabled = not p["can"]
	queue_redraw()


func _draw() -> void:
	var lvl: int = GameState.program_levels[index]
	var locked: bool = lvl == 0
	var font: Font = Hud.body()
	var border: Color = Palette.DIM if locked else Palette.BONE
	var accent: Color = Programs.COLORS[index]
	Hud.box(self, Rect2(Vector2.ZERO, size), border)
	var br: Rect2 = _buy_rect()
	var can: bool = not _buy.disabled
	Hud.box(self, br, border if not can else accent, Palette.PANEL)
	Hud.brackets(self, br, border if not can else accent)
	var left_w: float = br.position.x - 24.0 - 20.0
	if locked:
		draw_string(font, Vector2(26, 62), Programs.NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Palette.DIM)
		draw_string(font, Vector2(26, 108), "(Locked)", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Palette.DIM)
		return
	draw_string(font, Vector2(26, 62), Programs.NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Palette.BONE)
	draw_string(font, Vector2(26, 108), "Lv. %d" % lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Palette.BONE)
	draw_string(font, Vector2(24, 62), "DPS %s/s" % NumFmt.fmt_short(GameState.program_dps(index)),
		HORIZONTAL_ALIGNMENT_RIGHT, left_w, 34, Palette.MINT)
	# milestone pips (5 per x2)
	var filled: int = Programs.pips(lvl)
	for k in 5:
		var pr := Rect2(br.position.x - 24.0 - (5 - k) * 30.0, 84.0, 22.0, 22.0)
		draw_rect(pr, accent if k < filled else Palette.PANEL_HI)
		draw_rect(pr, Palette.DIM, false, 2.0)
	# milestone progress bar toward the next x2
	var bar := Rect2(26, 124, br.position.x - 26.0 - 24.0, 14.0)
	draw_rect(bar, Palette.PANEL_HI)
	var frac: float = float(lvl % Balance.MILESTONE_EVERY) / float(Balance.MILESTONE_EVERY)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), accent)
	draw_rect(bar, Palette.DIM, false, 2.0)
