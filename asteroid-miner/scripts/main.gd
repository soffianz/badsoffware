extends Control
## Main scene. World (stars, asteroid, ship, FX) is drawn through a Camera2D that follows the ship.
## All UI lives on a CanvasLayer so the camera never moves it.

var asteroid: AsteroidGrid
var fx: BreakFx
var drill: Drill
var camera: Camera2D
var ui: CanvasLayer
var top_bar: TopBar
var panel: ProgramsPanel
var drive_window: DriveWindow
var skill_bar: SkillBar
var jump_btn: HudIconButton
var auto_btn: HudIconButton

var _stars: Starfield
var _floating: FloatingText
var _flash: ColorRect
var _hud: Label
var _toast_label: Label
var _toast_tween: Tween
var _buttons: Array[Button] = []       # debug buttons
var _ui_blockers: Array[Control] = []  # anything that must not start a drag
var _touch_id: int = -1
var _view_h: float = 1152.0
var _top_inset: float = 0.0
var _bottom_inset: float = 0.0
var _cam: Vector2 = Vector2.ZERO
var _snap_cam: bool = true
var _auto_jump_t: float = 0.0
var _pulse: float = 0.0
var _box: MysteryBox
var _box_timer: float = Balance.MYSTERY_FIRST_SECONDS


func _ready() -> void:
	RenderingServer.set_default_clear_color(Palette.BG_BLACK)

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
	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()

	ui = CanvasLayer.new()
	add_child(ui)
	top_bar = TopBar.new()
	ui.add_child(top_bar)
	var shards := ShardCounter.new()
	shards.position = Vector2(20, 14)
	ui.add_child(shards)
	panel = ProgramsPanel.new()
	panel.collapse_toggled.connect(_layout)
	ui.add_child(panel)
	skill_bar = SkillBar.new()
	skill_bar.skill_pressed.connect(func(_i: int) -> void: _toast("Skills arrive in Phase 4"))
	ui.add_child(skill_bar)
	drive_window = DriveWindow.new()
	drive_window.asteroid = asteroid
	drive_window.drill = drill
	ui.add_child(drive_window)

	_add_icon("gear", Palette.CYAN, "Settings arrive in Phase 7")
	_add_icon("clip", Palette.CYAN, "Stats arrive in Phase 7")
	_add_icon("power", Palette.HOT_PINK, "Reboot.exe unlocks at drive L:\\ (Phase 6)")
	jump_btn = _make_side_button("jump", Palette.MINT)
	jump_btn.pressed.connect(_try_jump)
	auto_btn = _make_side_button("auto", Palette.HOT_PINK)
	auto_btn.toggle_mode = true
	auto_btn.toggled.connect(func(on: bool) -> void: GameState.auto_jump = on)

	_hud = Label.new()
	_hud.add_theme_font_size_override("font_size", 22)
	_hud.add_theme_color_override("font_color", Palette.DIM)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_hud)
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
	ui.add_child(_toast_label)

	_flash = ColorRect.new()
	_flash.color = Color(Palette.CYAN, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_flash)

	asteroid.block_broken.connect(_on_block_broken)
	GameState.glitch_burst.connect(_glitch_flash)
	get_viewport().size_changed.connect(_layout)

	asteroid.load_asteroid(GameState.asteroid_number)
	var world: Rect2 = _world_rect()
	drill.bounds = world
	_stars.setup(world)
	_layout()
	_respawn_drill()


func _world_rect() -> Rect2:
	return asteroid.grid_rect().grow(Balance.WORLD_MARGIN)


func _add_icon(kind: String, accent: Color, msg: String) -> void:
	var b := HudIconButton.new()
	b.kind = kind
	b.accent = accent
	b.dim = kind == "power"
	b.pressed.connect(func() -> void: _toast(msg))
	ui.add_child(b)
	_ui_blockers.append(b)
	if kind == "gear":
		b.set_meta("slot", 0)
	_icons.append(b)


var _icons: Array[HudIconButton] = []


func _make_side_button(kind: String, accent: Color) -> HudIconButton:
	var b := HudIconButton.new()
	b.kind = kind
	b.accent = accent
	ui.add_child(b)
	_ui_blockers.append(b)
	return b


func _add_button(text: String, cb: Callable) -> void:
	var b := Hud.button(text, 24)
	b.size = Vector2(160, 60)
	b.pressed.connect(cb)
	ui.add_child(b)
	_buttons.append(b)
	_ui_blockers.append(b)


func _toast(msg: String) -> void:
	_toast_label.text = msg
	_toast_label.modulate.a = 1.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(_toast_label, "modulate:a", 0.0, 0.4)


func _layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	_compute_insets(vp)
	var panel_h: float
	if panel.collapsed:
		panel_h = ProgramsPanel.BAR_H + ProgramsPanel.PAD * 2.0 + _bottom_inset
	else:
		panel_h = vp.y * Balance.PANEL_RATIO_EXPANDED
	panel.layout(Vector2(0, vp.y - panel_h), Vector2(vp.x, panel_h), _bottom_inset)
	skill_bar.position = Vector2(0, vp.y - panel_h - Balance.SKILL_ROW_H)
	skill_bar.size = Vector2(vp.x, Balance.SKILL_ROW_H)
	_view_h = vp.y - panel_h - Balance.SKILL_ROW_H

	var dw: float = 236.0
	var ti: float = _top_inset
	drive_window.position = Vector2(vp.x - 24.0 - dw, ti + 24.0)
	drive_window.size = Vector2(dw, dw + 104.0)
	top_bar.position = Vector2(130.0, ti + 20.0)
	top_bar.size = Vector2(vp.x - 130.0 - dw - 40.0, 200)
	for k in _icons.size():
		_icons[k].position = Vector2(24.0, ti + 100.0 + k * 100.0)
	var side_x: float = vp.x - 24.0 - 84.0
	var side_y: float = ti + 24.0 + dw + 104.0 + 16.0
	jump_btn.position = Vector2(side_x, side_y)
	auto_btn.position = Vector2(side_x, side_y + 100.0)
	_hud.position = Vector2(20, _view_h - 140.0)
	_toast_label.position = Vector2(0, _view_h - 200.0)
	_toast_label.size = Vector2(vp.x, 50)
	for k in _buttons.size():
		_buttons[k].position = Vector2(20 + k * 170.0, _view_h - 76.0)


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
	var g: Rect2 = asteroid.grid_rect()
	drill.reset_state(Vector2(g.get_center().x, g.position.y - 220.0))
	_snap_cam = true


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
	_flash.color = Color(Palette.CYAN, 0.30)
	var tw: Tween = create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.25)


func _can_jump() -> bool:
	return asteroid.cleared_ratio() >= Balance.CLEAR_THRESHOLD


func _try_jump() -> void:
	if _can_jump():
		_load_asteroid(GameState.asteroid_number + 1)


func _load_asteroid(n: int) -> void:
	GameState.asteroid_number = n
	GameState.best_asteroid = maxi(GameState.best_asteroid, n)
	asteroid.load_asteroid(n)
	_auto_jump_t = 0.0
	_respawn_drill()


func _on_reset() -> void:
	_load_asteroid(GameState.asteroid_number)


func _on_next() -> void:
	_load_asteroid(GameState.asteroid_number + 1)


func _on_cash() -> void:
	GameState.bytes += 1.0e5
	GameState.bytes_changed.emit()


func _process(delta: float) -> void:
	_update_camera(delta)
	_update_mystery(delta)
	_hud.text = "%d fps" % Engine.get_frames_per_second()
	var ready: bool = _can_jump()
	jump_btn.disabled = not ready
	jump_btn.set_dim(not ready)
	_pulse += delta * 5.0
	jump_btn.modulate = Color(1, 1, 1, 0.75 + 0.25 * sin(_pulse)) if ready else Color.WHITE
	if ready and GameState.auto_jump:
		_auto_jump_t += delta
		if _auto_jump_t >= 0.8:
			_try_jump()
	else:
		_auto_jump_t = 0.0


func _update_mystery(delta: float) -> void:
	if is_instance_valid(_box):
		return
	_box_timer -= delta
	if _box_timer > 0.0:
		return
	# spawn somewhere visible, in open space (not on the rock)
	var vr: Rect2 = drive_window.view_rect
	var view := Rect2(vr.position + Vector2(130.0, 280.0), vr.size - Vector2(260.0, 280.0 + 130.0))   # clear of the HUD
	if view.size.x <= 0.0 or view.size.y <= 0.0:
		return
	for k in 25:
		var p := Vector2(randf_range(view.position.x, view.end.x), randf_range(view.position.y, view.end.y))
		if asteroid.count_blocks(p, 80.0) == 0:
			_box = MysteryBox.new()
			add_child(_box)
			_box.global_position = p
			_box.expired.connect(_on_box_expired)
			return
	_box_timer = 2.0   # no free spot in view right now, try again shortly


func _on_box_expired() -> void:
	_box_timer = randf_range(Balance.MYSTERY_MIN_SECONDS, Balance.MYSTERY_MAX_SECONDS)


func _collect_box() -> void:
	var pos: Vector2 = _box.global_position
	_toast(GameState.grant_mystery(pos))
	fx.burst(pos, Palette.PALE_YELLOW, 40)
	_box.queue_free()
	_on_box_expired()


func _update_camera(delta: float) -> void:
	var vp: Vector2 = get_viewport_rect().size
	var half := Vector2(vp.x * 0.5, _view_h * 0.5)
	var b: Rect2 = drill.bounds
	var t: Vector2 = drill.global_position
	t.x = clampf(t.x, b.position.x + half.x, b.end.x - half.x)
	t.y = clampf(t.y, b.position.y + half.y, b.end.y - half.y)
	if _snap_cam:
		_cam = t
		_snap_cam = false
	else:
		_cam = _cam.lerp(t, 1.0 - exp(-Balance.CAMERA_FOLLOW * delta))
	camera.position = _cam
	camera.offset = Vector2(0.0, vp.y * 0.5 - _view_h * 0.5)
	drive_window.view_rect = Rect2(_cam - half, Vector2(vp.x, _view_h))


func _to_world(screen_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * screen_pos


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed:
			if is_instance_valid(_box) and _is_play_touch(t.position) and _box.hit(_to_world(t.position)):
				_collect_box()
				return
			if _touch_id == -1 and _is_play_touch(t.position):
				_touch_id = t.index
				drill.start_drag(_to_world(t.position))
		elif t.index == _touch_id:
			_touch_id = -1
			drill.end_drag()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event
		if d.index == _touch_id:
			drill.drag_to(_to_world(d.position))


func _is_play_touch(pos: Vector2) -> bool:
	if pos.y >= _view_h:
		return false
	if drive_window.get_global_rect().has_point(pos):
		return false
	for b in _ui_blockers:
		if b.get_global_rect().has_point(pos):
			return false
	return true
