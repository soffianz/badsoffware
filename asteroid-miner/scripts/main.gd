extends Control
## Phase 1 main scene: background, asteroid, drill, break FX, tiny debug HUD.

var asteroid: AsteroidGrid
var fx: BreakFx
var drill: Drill
var _label: Label
var _buttons: Array[Button] = []
var _touch_id: int = -1
var _number: int = 1
var _panel: ColorRect
var _stars: Starfield
var _play_h: float = 1152.0


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.BG_DEEP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Placeholder for the Programs panel (Phase 2); also defines the play area.
	_panel = ColorRect.new()
	_panel.color = Palette.WINDOW_GREY
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	var plabel := Label.new()
	plabel.text = "PROGRAMS PANEL (Phase 2)"
	plabel.add_theme_color_override("font_color", Palette.BG_DEEP)
	plabel.add_theme_font_size_override("font_size", 40)
	plabel.position = Vector2(40, 40)
	_panel.add_child(plabel)

	_stars = Starfield.new()
	add_child(_stars)
	asteroid = AsteroidGrid.new()
	add_child(asteroid)
	fx = BreakFx.new()
	add_child(fx)
	drill = Drill.new()
	drill.asteroid = asteroid
	add_child(drill)
	var beam := CursorBeam.new()
	beam.drill = drill
	drill.add_child(beam)

	asteroid.block_broken.connect(_on_block_broken)

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 36)
	_label.add_theme_color_override("font_color", Palette.MINT)
	_label.position = Vector2(24, 130)
	add_child(_label)
	_add_button("RESET", Vector2(20, 20), _on_reset)
	_add_button("NEXT", Vector2(240, 20), _on_next)

	get_viewport().size_changed.connect(_layout)
	_layout()
	asteroid.load_asteroid(_number)
	_respawn_drill()


func _add_button(text: String, pos: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(200, 90)
	b.add_theme_font_size_override("font_size", 40)
	b.pressed.connect(cb)
	add_child(b)
	_buttons.append(b)


func _layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	var panel_h: float = vp.y * Balance.PANEL_RATIO
	var play_h: float = vp.y - panel_h
	_panel.position = Vector2(0, play_h)
	_panel.size = Vector2(vp.x, panel_h)
	var grid_h: float = Balance.GRID_ROWS * Balance.CELL_PX
	var s: float = clampf(play_h / grid_h, 0.5, 1.0)
	asteroid.scale = Vector2(s, s)
	var grid_size: Vector2 = Vector2(Balance.GRID_COLS, Balance.GRID_ROWS) * Balance.CELL_PX * s
	asteroid.position = Vector2((vp.x - grid_size.x) * 0.5, (play_h - grid_size.y) * 0.5)
	_play_h = play_h
	_stars.setup(Vector2(vp.x, play_h))
	if drill != null:
		drill.bounds = Rect2(20.0, 20.0, vp.x - 40.0, play_h - 40.0)


## The ship starts in open space above the rock.
func _respawn_drill() -> void:
	var vp: Vector2 = get_viewport_rect().size
	drill.bounds = Rect2(20.0, 20.0, vp.x - 40.0, _play_h - 40.0)
	drill.reset_state(Vector2(vp.x * 0.5, 70.0))


func _on_block_broken(world_pos: Vector2, type: int, _value: float) -> void:
	fx.burst(world_pos, BlockTypes.COLORS[type])


func _on_reset() -> void:
	asteroid.load_asteroid(_number)
	_respawn_drill()


func _on_next() -> void:
	_number += 1
	asteroid.load_asteroid(_number)
	_respawn_drill()


func _process(_delta: float) -> void:
	_label.text = "Asteroid #%d   %d / %d   (%d%%)   %d fps" % [
		_number, asteroid.broken_blocks, asteroid.total_blocks,
		int(asteroid.cleared_ratio() * 100.0), Engine.get_frames_per_second()]


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed:
			if _touch_id == -1 and _is_play_touch(t.position):
				_touch_id = t.index
				drill.start_drag(t.position)
		elif t.index == _touch_id:
			_touch_id = -1
			drill.end_drag()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event
		if d.index == _touch_id:
			drill.drag_to(d.position)


func _is_play_touch(pos: Vector2) -> bool:
	if pos.y >= _panel.position.y:
		return false
	for b in _buttons:
		if b.get_global_rect().has_point(pos):
			return false
	return true
