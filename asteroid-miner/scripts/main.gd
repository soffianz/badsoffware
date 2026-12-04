extends Control
## Main scene: space, asteroid, ship, FX, top bar, programs panel, debug buttons.

var asteroid: AsteroidGrid
var fx: BreakFx
var drill: Drill
var top_bar: TopBar
var panel: ProgramsPanel
var _stars: Starfield
var _floating: FloatingText
var _flash: ColorRect
var _hud: Label
var drive_window: DriveWindow
var _icons: Array[HudIconButton] = []
var _toast_label: Label
var _toast_tween: Tween
var _buttons: Array[Button] = []
var _touch_id: int = -1
var _play_h: float = 1152.0
var _top_inset: float = 0.0


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.BG_BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_stars = Starfield.new()
	add_child(_stars)
	asteroid = AsteroidGrid.new()
	add_child(asteroid)
	fx = BreakFx.new()
	add_child(fx)
	drill = Drill.new()
	drill.asteroid = asteroid
	add_child(drill)
	_floating = FloatingText.new()
	add_child(_floating)

	top_bar = TopBar.new()
	add_child(top_bar)
	panel = ProgramsPanel.new()
	add_child(panel)
	drive_window = DriveWindow.new()
	drive_window.asteroid = asteroid
	drive_window.drill = drill
	add_child(drive_window)
	_add_icon("gear", "Settings arrive in Phase 7", false)
	_add_icon("stats", "Stats arrive in Phase 7", false)
	_add_icon("power", "Reboot.exe unlocks at drive J:\\ (Phase 6)", true)

	_hud = Label.new()
	_hud.add_theme_font_size_override("font_size", 24)
	_hud.add_theme_color_override("font_color", Palette.DIM)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud)
	_add_button("RESET", _on_reset)
	_add_button("NEXT", _on_next)
	_add_button("+100KB", _on_cash)

	_toast_label = Label.new()
	_toast_label.add_theme_font_size_override("font_size", 30)
	_toast_label.add_theme_color_override("font_color", Palette.BONE)
	_toast_label.add_theme_color_override("font_outline_color", Palette.BG_BLACK)
	_toast_label.add_theme_constant_override("outline_size", 8)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.modulate.a = 0.0
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast_label)

	_flash = ColorRect.new()
	_flash.color = Color(Palette.CYAN, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)

	asteroid.block_broken.connect(_on_block_broken)
	GameState.glitch_burst.connect(_glitch_flash)
	get_viewport().size_changed.connect(_layout)
	_layout()
	asteroid.load_asteroid(GameState.asteroid_number)
	_respawn_drill()


func _add_icon(kind: String, msg: String, dim: bool) -> void:
	var b := HudIconButton.new()
	b.kind = kind
	b.dim = dim
	b.pressed.connect(func() -> void: _toast(msg))
	add_child(b)
	_icons.append(b)


func _toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_label.modulate.a = 1.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(_toast_label, "modulate:a", 0.0, 0.4)


func _add_button(text: String, cb: Callable) -> void:
	var b := Hud.button(text, 26)
	b.size = Vector2(170, 64)
	b.pressed.connect(cb)
	add_child(b)
	_buttons.append(b)


func _layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	_compute_insets(vp)
	var panel_h: float = vp.y * Balance.PANEL_RATIO
	var play_h: float = vp.y - panel_h
	_play_h = play_h
	panel.layout(Vector2(0, play_h), Vector2(vp.x, panel_h), _bottom_inset)
	var dw: float = 236.0
	drive_window.position = Vector2(vp.x - 24.0 - dw, _top_inset + 24.0)
	drive_window.size = Vector2(dw, dw + 104.0)
	top_bar.position = Vector2(130.0, _top_inset + 20.0)
	top_bar.size = Vector2(vp.x - 130.0 - dw - 40.0, 200)
	for k in _icons.size():
		_icons[k].position = Vector2(24.0, _top_inset + 28.0 + k * 100.0)
	_hud.position = Vector2(20, play_h - 130.0)
	_toast_label.position = Vector2(0, play_h - 190.0)
	_toast_label.size = Vector2(vp.x, 50)
	for k in _buttons.size():
		_buttons[k].position = Vector2(20 + k * 180.0, play_h - 80.0)
	var grid_h: float = Balance.GRID_ROWS * Balance.CELL_PX
	var s: float = clampf(play_h / grid_h, 0.5, 1.0)
	asteroid.scale = Vector2(s, s)
	var grid_size: Vector2 = Vector2(Balance.GRID_COLS, Balance.GRID_ROWS) * Balance.CELL_PX * s
	asteroid.position = Vector2((vp.x - grid_size.x) * 0.5, (play_h - grid_size.y) * 0.5)
	_stars.setup(Vector2(vp.x, play_h))
	drill.bounds = Rect2(20.0, 20.0, vp.x - 40.0, play_h - 40.0)


var _bottom_inset: float = 0.0


## Respect notches / gesture bars on phones.
func _compute_insets(vp: Vector2) -> void:
	_top_inset = 0.0
	_bottom_inset = 0.0
	if OS.has_feature("android") or OS.has_feature("ios"):
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var win: Vector2i = DisplayServer.window_get_size()
		if win.x > 0 and win.y > 0:
			var k: float = vp.x / float(win.x)
			_top_inset = maxf(0.0, safe.position.y * k)
			_bottom_inset = maxf(0.0, (win.y - safe.end.y) * k)


## The ship starts in open space above the rock.
func _respawn_drill() -> void:
	var vp: Vector2 = get_viewport_rect().size
	drill.bounds = Rect2(20.0, 20.0, vp.x - 40.0, _play_h - 40.0)
	drill.reset_state(Vector2(vp.x * 0.5, 70.0 + _top_inset))


func _on_block_broken(world_pos: Vector2, type: int, value: float) -> void:
	fx.burst(world_pos, BlockTypes.COLORS[type])
	match type:
		BlockTypes.T.ZIP:
			GameState.add_bytes(GameState.zip_bonus(), world_pos, false)
			fx.burst(world_pos, Color.WHITE, 14)
		BlockTypes.T.CORRUPT:
			GameState.start_corrupt_buff()
			GameState.add_bytes(value, world_pos)
		_:
			GameState.add_bytes(value, world_pos)


func _glitch_flash() -> void:
	_flash.color = Color(Palette.CYAN, 0.35)
	var tw: Tween = create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.25)


func _load_asteroid(n: int) -> void:
	GameState.asteroid_number = n
	asteroid.load_asteroid(n)
	_respawn_drill()


func _on_reset() -> void:
	_load_asteroid(GameState.asteroid_number)


func _on_next() -> void:
	_load_asteroid(GameState.asteroid_number + 1)


func _on_cash() -> void:
	GameState.bytes += 1.0e5
	GameState.bytes_changed.emit()


func _process(_delta: float) -> void:
	_hud.text = "Asteroid #%d   %s / %s  (%d%%)   %d fps" % [
		GameState.asteroid_number, NumFmt.fmt_short(asteroid.broken_blocks), NumFmt.fmt_short(asteroid.total_blocks),
		int(asteroid.cleared_ratio() * 100.0), Engine.get_frames_per_second()]
	if Balance.PHASE2_AUTO_NEXT and asteroid.cleared_ratio() >= Balance.CLEAR_THRESHOLD:
		_on_next()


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
	if pos.y >= _play_h:
		return false
	for b in _buttons:
		if b.get_global_rect().has_point(pos):
			return false
	return true
