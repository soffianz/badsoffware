class_name ProgramRow
extends Control
## One Program window: icon, name, level, DPS, milestone pips, Buy button.

const ROW_H: float = 150.0

var index: int = 0
var _buy: Button


func _ready() -> void:
	custom_minimum_size.y = ROW_H
	_buy = Win95.make_button("", 26)
	_buy.size = Vector2(300, 84)
	_buy.pressed.connect(func() -> void: GameState.buy(index))
	add_child(_buy)
	resized.connect(_place)
	_place()
	refresh()


func _place() -> void:
	_buy.position = Vector2(size.x - 322.0, 56.0)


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
	var font: Font = ThemeDB.fallback_font
	var title: String = Programs.NAMES[index] + ".exe"
	Win95.draw_window(self, Rect2(Vector2.ZERO, size), title, not locked)
	Win95.draw_program_icon(self, index, Rect2(24, 56, 84, 84), locked)
	if locked:
		Win95.draw_padlock(self, Vector2(66, 98), 70.0)
		draw_string(font, Vector2(128, 96), "LOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Win95.DARK)
		draw_string(font, Vector2(128, 132), "Next program", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Win95.DARK)
		return
	draw_string(font, Vector2(128, 96), "Lv.%d" % lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color.BLACK)
	draw_string(font, Vector2(128, 132), "DPS %s/s" % NumFmt.fmt_short(GameState.program_dps(index)),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#00695C"))
	# milestone pips: 5 pips fill toward the next x2
	var filled: int = Programs.pips(lvl)
	var px: float = size.x - 322.0 - 5.0 * 32.0 - 24.0
	for k in 5:
		var r := Rect2(px + k * 32.0, 66.0, 24.0, 24.0)
		draw_rect(r, Palette.HOT_PINK if k < filled else Win95.LIGHT)
		draw_rect(r, Win95.DARK, false, 2.0)
	var next_x2: int = (lvl / Balance.MILESTONE_EVERY + 1) * Balance.MILESTONE_EVERY
	draw_string(font, Vector2(px, 124), "x2 at Lv.%d" % next_x2, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#404040"))
