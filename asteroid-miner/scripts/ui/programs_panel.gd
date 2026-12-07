class_name ProgramsPanel
extends Control
## Bottom panel: scrollable Programs list and a "Hide/Show Programs" bar.

signal collapse_toggled

const BAR_H: float = 76.0
const PAD: float = 14.0

var collapsed: bool = false

var _scroll: ScrollContainer
var _list: VBoxContainer
var _rows: Array[ProgramRow] = []
var _bar: Button
var _dirty: bool = true
var _refresh_t: float = 0.0


func _ready() -> void:
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 10)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	for i in Programs.COUNT:
		var row := ProgramRow.new()
		row.index = i
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_list.add_child(row)
		_rows.append(row)

	_bar = Hud.overlay_button(30)
	_bar.pressed.connect(_toggle)
	add_child(_bar)

	GameState.bytes_changed.connect(_mark_dirty)
	GameState.programs_changed.connect(_mark_dirty)
	GameState.buy_mode_changed.connect(_mark_dirty)


func _toggle() -> void:
	collapsed = not collapsed
	collapse_toggled.emit()


func _mark_dirty() -> void:
	_dirty = true


func _bar_rect() -> Rect2:
	return Rect2(PAD, size.y - _bottom_inset - BAR_H - PAD, size.x - PAD * 2.0, BAR_H)


var _bottom_inset: float = 0.0


func layout(pos: Vector2, sz: Vector2, bottom_inset: float) -> void:
	position = pos
	size = sz
	_bottom_inset = bottom_inset
	var br: Rect2 = _bar_rect()
	_bar.position = br.position
	_bar.size = br.size
	_scroll.visible = not collapsed
	_scroll.position = Vector2(0, PAD)
	_scroll.size = Vector2(sz.x, maxf(0.0, br.position.y - PAD * 2.0))
	for row in _rows:
		row.custom_minimum_size.x = sz.x - PAD * 2.0
	queue_redraw()


func _process(delta: float) -> void:
	_refresh_t += delta
	if _dirty and _refresh_t >= 0.1:
		_dirty = false
		_refresh_t = 0.0
		for row in _rows:
			row.refresh()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.PANEL)
	draw_line(Vector2.ZERO, Vector2(size.x, 0), Palette.CYAN, 4.0)
	var br: Rect2 = _bar_rect()
	Hud.box(self, br, Palette.BONE, Palette.PANEL)
	Hud.brackets(self, br, Palette.CYAN)
	draw_string(Hud.body(), Vector2(br.position.x, br.position.y + BAR_H * 0.5 + 12.0),
		"SHOW PROGRAMS" if collapsed else "HIDE PROGRAMS", HORIZONTAL_ALIGNMENT_CENTER, br.size.x, 32, Palette.BONE)
