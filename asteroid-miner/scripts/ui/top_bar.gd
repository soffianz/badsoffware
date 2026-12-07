class_name TopBar
extends Control
## Centre top: total Bytes (big), multiplier, income and CORRUPT buff under it.

var _bytes: Label
var _mult: Label
var _rate: Label
var _buffs: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bytes = _label(Hud.title(), 40, Color.WHITE, 20.0)
	_mult = _label(Hud.title(), 28, Palette.HOT_PINK, 100.0)
	_rate = _label(Hud.body(), 30, Palette.MINT, 156.0)
	_buffs = _label(Hud.body(), 26, Palette.PALE_YELLOW, 196.0)
	resized.connect(_fit)


func _fit() -> void:
	for l in [_bytes, _mult, _rate, _buffs]:
		l.size.x = size.x


func _label(font: Font, sz: int, col: Color, y: float) -> Label:
	var l := Label.new()
	l.position = Vector2(0, y)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Palette.BG_BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _process(_delta: float) -> void:
	_bytes.text = NumFmt.fmt(GameState.bytes)
	_mult.text = "x%.2f" % GameState.shard_mult
	var s: String = "+%s/s" % NumFmt.fmt(GameState.income_per_sec(10))
	if GameState.corrupt_left > 0.0:
		s += "  CORRUPT x%d %ds" % [int(Balance.CORRUPT_INCOME_MULT), ceili(GameState.corrupt_left)]
	_rate.text = s
	var parts: Array[String] = []
	if GameState.buff_dps_left > 0.0:
		parts.append("DPS x%d %ds" % [int(Balance.POWERUP_DPS_MULT), ceili(GameState.buff_dps_left)])
	if GameState.buff_income_left > 0.0:
		parts.append("BYTES x%d %ds" % [int(Balance.POWERUP_INCOME_MULT), ceili(GameState.buff_income_left)])
	if GameState.buff_speed_left > 0.0:
		parts.append("SPEED x%.1f %ds" % [Balance.POWERUP_SPEED_MULT, ceili(GameState.buff_speed_left)])
	_buffs.text = "  ".join(parts)
