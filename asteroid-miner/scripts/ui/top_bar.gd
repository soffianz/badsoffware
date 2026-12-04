class_name TopBar
extends Control
## Total Bytes (big), multiplier + income under it, CORRUPT buff indicator.

var _bytes: Label
var _mult: Label
var _rate: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bytes = _label(72, Color.WHITE, Vector2(24, 0))
	_mult = _label(36, Palette.HOT_PINK, Vector2(28, 84))
	_rate = _label(32, Palette.MINT, Vector2(28, 130))


func _label(sz: int, col: Color, pos: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Palette.BG_DEEP)
	l.add_theme_constant_override("outline_size", 10)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _process(_delta: float) -> void:
	_bytes.text = NumFmt.fmt(GameState.bytes)
	_mult.text = "x%.2f" % GameState.shard_mult
	var s: String = "+%s/s" % NumFmt.fmt(GameState.income_per_sec(10))
	if GameState.corrupt_left > 0.0:
		s += "   CORRUPT x%d  %ds" % [int(Balance.CORRUPT_INCOME_MULT), ceili(GameState.corrupt_left)]
	_rate.text = s
