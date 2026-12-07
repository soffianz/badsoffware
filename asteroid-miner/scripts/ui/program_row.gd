class_name ProgramRow
extends Control
## One Program. Owned: name, level, DPS, pips + milestone bar, bracketed buy box.
## Next-to-unlock: a single wide "UNLOCK <name> <cost>" row.

const ROW_H: float = 156.0
const LOCKED_H: float = 118.0
const BUY_W: float = 312.0

var index: int = 0
var _buy: Button


func _ready() -> void:
	custom_minimum_size.y = ROW_H
	_buy = Hud.overlay_button(30)
	_buy.pressed.connect(func() -> void: GameState.buy(index))
	add_child(_buy)
	resized.connect(_place)
	refresh()


func _is_locked() -> bool:
	return GameState.program_levels[index] == 0


func _buy_rect() -> Rect2:
	if _is_locked():
		return Rect2(Vector2.ZERO, size)
	return Rect2(size.x - BUY_W - 18.0, 20.0, BUY_W, ROW_H - 40.0)


func _place() -> void:
	var r: Rect2 = _buy_rect()
	_buy.position = r.position
	_buy.size = r.size


func refresh() -> void:
	visible = GameState.program_visible(index)
	if not visible:
		return
	var locked: bool = _is_locked()
	custom_minimum_size.y = LOCKED_H if locked else ROW_H
	var p: Dictionary = GameState.preview(index)
	var cost_txt: String = NumFmt.fmt(p["cost"])
	var cnt: int = p["count"]
	if locked:
		_buy.text = ""
	elif cnt > 1:
		_buy.text = "UPGRADE x%d\n%s" % [cnt, cost_txt]
	else:
		_buy.text = "UPGRADE\n" + cost_txt
	_buy.disabled = not p["can"]
	_place()
	queue_redraw()


func _draw() -> void:
	var lvl: int = GameState.program_levels[index]
	var font: Font = Hud.body()
	var accent: Color = Programs.COLORS[index]
	if lvl == 0:
		var can: bool = not _buy.disabled
		var col: Color = Palette.MINT if can else Color("#FF4D6D")
		Hud.box(self, Rect2(Vector2.ZERO, size), Palette.DIM if not can else Palette.MINT)
		Hud.brackets(self, Rect2(Vector2.ZERO, size), Palette.DIM if not can else Palette.MINT)
		var cost: float = GameState.preview(index)["cost"]
		draw_string(font, Vector2(0, size.y * 0.5 + 12.0), "UNLOCK %s  %s" % [Programs.NAMES[index].to_upper(), NumFmt.fmt(cost)],
			HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, col)
		return
	Hud.box(self, Rect2(Vector2.ZERO, size), Palette.CYAN)
	var br: Rect2 = _buy_rect()
	var can_buy: bool = not _buy.disabled
	Hud.box(self, br, accent if can_buy else Palette.DIM, Palette.PANEL)
	Hud.brackets(self, br, accent if can_buy else Palette.DIM)
	var left_w: float = br.position.x - 24.0 - 20.0
	draw_string(font, Vector2(26, 62), Programs.NAMES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Palette.BONE)
	draw_string(font, Vector2(26, 108), "Lv. %d" % lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Palette.BONE)
	draw_string(font, Vector2(24, 62), "DPS %s/s" % NumFmt.fmt_short(GameState.program_dps(index)),
		HORIZONTAL_ALIGNMENT_RIGHT, left_w, 34, Palette.BONE)
	var filled: int = Programs.pips(lvl)
	for k in 5:
		var pr := Rect2(br.position.x - 24.0 - (5 - k) * 30.0, 84.0, 22.0, 22.0)
		draw_rect(pr, accent if k < filled else Palette.PANEL_HI)
	var bar := Rect2(26, 124, br.position.x - 26.0 - 24.0, 14.0)
	draw_rect(bar, Palette.PANEL_HI)
	var frac: float = float(lvl % Balance.MILESTONE_EVERY) / float(Balance.MILESTONE_EVERY)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), accent)
