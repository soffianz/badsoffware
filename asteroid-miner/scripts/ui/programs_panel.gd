class_name ProgramsPanel
extends Control
## Bottom panel: buy-amount toggle + scrollable list of Program windows.

const HEADER_H: float = 84.0
const MARGIN: float = 16.0

var _scroll: ScrollContainer
var _list: VBoxContainer
var _rows: Array[ProgramRow] = []
var _mode_btns: Array[Button] = []
var _dirty: bool = true
var _refresh_t: float = 0.0
var _bottom_inset: float = 0.0


func _ready() -> void:
	var title := Label.new()
	title.text = "C:\\PROGRAMS"
	title.position = Vector2(MARGIN + 6, 18)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color.BLACK)
	add_child(title)

	var group := ButtonGroup.new()
	var labels: Array[String] = ["x1", "x10", "Max"]
	for k in 3:
		var b := Win95.make_button(labels[k], 30)
		b.toggle_mode = true
		b.button_group = group
		b.size = Vector2(120, 64)
		b.set_meta("slot", k)
		b.pressed.connect(func() -> void: GameState.set_buy_mode(k))
		add_child(b)
		_mode_btns.append(b)
	_mode_btns[GameState.buy_mode].set_pressed_no_signal(true)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	for i in Programs.COUNT:
		var row := ProgramRow.new()
		row.index = i
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_list.add_child(row)
		_rows.append(row)

	GameState.bytes_changed.connect(_mark_dirty)
	GameState.programs_changed.connect(_mark_dirty)
	GameState.buy_mode_changed.connect(_mark_dirty)


func _mark_dirty() -> void:
	_dirty = true


func layout(pos: Vector2, sz: Vector2, bottom_inset: float) -> void:
	position = pos
	size = sz
	_bottom_inset = bottom_inset
	for k in 3:
		_mode_btns[k].position = Vector2(sz.x - MARGIN - (3 - k) * 126.0 + 6.0, 10.0)
	_scroll.position = Vector2(0, HEADER_H)
	_scroll.size = Vector2(sz.x, sz.y - HEADER_H - bottom_inset)
	for row in _rows:
		row.custom_minimum_size.x = sz.x - MARGIN * 2.0
	queue_redraw()


func _process(delta: float) -> void:
	_refresh_t += delta
	if _dirty and _refresh_t >= 0.1:
		_dirty = false
		_refresh_t = 0.0
		for row in _rows:
			row.refresh()
		_mode_btns[GameState.buy_mode].set_pressed_no_signal(true)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Win95.GREY)
	draw_line(Vector2.ZERO, Vector2(size.x, 0), Win95.WHITE, 4.0)
	draw_line(Vector2(0, 4), Vector2(size.x, 4), Win95.DARK, 2.0)
