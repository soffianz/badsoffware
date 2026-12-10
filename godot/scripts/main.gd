extends Control
## Home screen + game screen. All UI is built in code.

const STATUS: Array[String] = [
	"cycles nominal", "orbits stable", "bytes incoming", "cache warm", "kernel awake", "clock steady",
]

var bg: Background
var margin: MarginContainer
var host: WinHost
var toast_p: PanelContainer
var toast_l: Label
var toast_t: float = 0.0

# home
var home: Control
var status_l: Label
var sum_l: Label
var status_t: float = 0.0
var status_i: int = 0

# game
var game_ui: Control
var sv: SystemView
var shards_l: Label
var bytes_l: Label
var inc_l: Label
var rank_l: Label
var mini: MiniView
var rows: Array = []
var rows_box: VBoxContainer
var panel_box: PanelContainer
var orbit_btn: Button
var collapse_btn: Button
var reboot_btn: Button
var ui_acc: float = 0.0
var debug_taps: int = 0
var debug_t: float = 0.0
var reboot_t: float = -1.0
var reboot_applied: bool = false


func _ready() -> void:
	get_tree().quit_on_go_back = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.load_best()
	bg = Background.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	_build_home()
	_build_game()
	host = WinHost.new()
	add_child(host)
	host.request_reboot.connect(_begin_reboot)
	host.request_import.connect(_on_import)
	host.request_wipe.connect(_on_wipe)
	_build_toast()
	Game.toast_msg.connect(show_toast)
	Game.away_credited.connect(func(res: Dictionary) -> void: host.show_welcome(res))
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	_show_home()


func _apply_safe_area() -> void:
	var l: int = 0
	var t: int = 0
	var r: int = 0
	var b: int = 0
	if OS.has_feature("mobile"):
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var win: Vector2i = DisplayServer.window_get_size()
		var vp: Vector2 = get_viewport_rect().size
		if win.x > 0 and win.y > 0:
			var kx: float = vp.x / float(win.x)
			var ky: float = vp.y / float(win.y)
			l = maxi(0, int(float(safe.position.x) * kx))
			t = maxi(0, int(float(safe.position.y) * ky))
			r = maxi(0, int(float(win.x - safe.end.x) * kx))
			b = maxi(0, int(float(win.y - safe.end.y) * ky))
	margin.add_theme_constant_override("margin_left", l + 28)
	margin.add_theme_constant_override("margin_right", r + 28)
	margin.add_theme_constant_override("margin_top", t + 24)
	margin.add_theme_constant_override("margin_bottom", b + 24)


# ======================================================================
# Home
# ======================================================================
const HOME_W: float = 941.0
const HOME_H: float = 1672.0
var home_bg: TextureRect
var play_btn: TextureButton
var orb_outer: TextureRect
var orb_inner: TextureRect
var orb_t: float = 0.0
const ORB_CX: float = 471.5
const ORB_CY: float = 754.0
const ORB_R: float = 240.0


func _build_home() -> void:
	# full-screen (ignores safe-area margin) so the art bleeds to the edges
	home = Control.new()
	home.set_anchors_preset(Control.PRESET_FULL_RECT)
	home.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(home)
	move_child(home, margin.get_index())
	home_bg = TextureRect.new()
	home_bg.texture = load("res://icons/home_bg.png")
	home_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	home_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	home_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	home_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(home_bg)
	orb_outer = _orb_layer("res://icons/orbit_outer.png")
	orb_inner = _orb_layer("res://icons/orbit_inner.png")
	status_l = UIKit.label("", 30, Palette.TEXT, false, HORIZONTAL_ALIGNMENT_CENTER)
	home.add_child(status_l)
	play_btn = TextureButton.new()
	play_btn.texture_normal = load("res://icons/play_btn.png")
	play_btn.ignore_texture_size = true
	play_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	play_btn.focus_mode = Control.FOCUS_NONE
	play_btn.pressed.connect(_start_game)
	play_btn.button_down.connect(func() -> void: play_btn.scale = Vector2(0.96, 0.96))
	play_btn.button_up.connect(func() -> void: play_btn.scale = Vector2.ONE)
	home.add_child(play_btn)
	sum_l = UIKit.label("", 26, Palette.TEXT, false, HORIZONTAL_ALIGNMENT_CENTER)
	home.add_child(sum_l)
	home.resized.connect(_layout_home)
	_layout_home()


func _orb_layer(path: String) -> TextureRect:
	var t: TextureRect = TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(t)
	return t


## Places the overlay on the "cover" fitted background, in background-image pixels.
func _layout_home() -> void:
	if home == null or play_btn == null:
		return
	var vs: Vector2 = home.size
	if vs.x < 1.0 or vs.y < 1.0:
		return
	var sc: float = maxf(vs.x / HOME_W, vs.y / HOME_H)
	var off: Vector2 = (vs - Vector2(HOME_W, HOME_H) * sc) * 0.5
	for o in [orb_outer, orb_inner]:
		var d: float = ORB_R * 2.0 * sc
		o.size = Vector2(d, d)
		o.pivot_offset = Vector2(d, d) * 0.5
		o.position = off + Vector2(ORB_CX - ORB_R, ORB_CY - ORB_R) * sc
	status_l.position = off + Vector2(0.0, 1262.0) * sc
	status_l.size = Vector2(vs.x, 40.0 * sc)
	status_l.position.x = 0.0
	var bw: float = minf(900.0 * sc, vs.x * 0.96)
	var bh: float = bw * 256.0 / 880.0
	play_btn.size = Vector2(bw, bh)
	play_btn.pivot_offset = play_btn.size * 0.5
	play_btn.position = Vector2(vs.x * 0.5 - bw * 0.5, (off.y + 1409.0 * sc) - bh * 0.5)
	sum_l.position = Vector2(0.0, (off.y + 1409.0 * sc) + bh * 0.37)
	sum_l.size = Vector2(vs.x, 40.0 * sc)


func _show_home() -> void:
	home.visible = true
	game_ui.visible = false
	var s: String = Game.peek_summary()
	sum_l.text = s if s != "" else "A CPU core. Ten orbits. Bytes."
	_set_status()


func _set_status() -> void:
	status_l.text = "[ " + STATUS[status_i % STATUS.size()] + " ]"


func _start_game() -> void:
	Sfx.play("ui")
	home.visible = false
	game_ui.visible = true
	var res: Dictionary = Game.begin_session()
	_refresh_all()
	if not res.is_empty():
		host.show_welcome(res)


# ======================================================================
# Game screen
# ======================================================================
func _build_game() -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	game_ui = root
	margin.add_child(root)
	# HUD
	var hud: HBoxContainer = HBoxContainer.new()
	hud.add_theme_constant_override("separation", 14)
	root.add_child(hud)
	var left: VBoxContainer = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 2)
	hud.add_child(left)
	shards_l = UIKit.label("", 30, Palette.ORANGE1, true)
	left.add_child(shards_l)
	bytes_l = UIKit.label("", 46, Palette.GREEN1, true)
	bytes_l.mouse_filter = Control.MOUSE_FILTER_STOP
	bytes_l.gui_input.connect(_on_bytes_input)
	left.add_child(bytes_l)
	inc_l = UIKit.label("", 22, Palette.MUTED)
	left.add_child(inc_l)
	mini = MiniView.new()
	hud.add_child(mini)
	var right: VBoxContainer = VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	hud.add_child(right)
	var up: Button = UIKit.button("UPGRADES", Palette.GREEN1, 22, 56)
	up.custom_minimum_size = Vector2(210, 56)
	up.pressed.connect(func() -> void:
		Sfx.play("ui")
		host.show_upgrades())
	right.add_child(up)
	var se: Button = UIKit.button("SETTINGS", Palette.MUTED, 22, 56)
	se.pressed.connect(func() -> void:
		Sfx.play("ui")
		host.show_settings())
	right.add_child(se)
	rank_l = UIKit.label("", 22, Palette.MUTED)
	root.add_child(rank_l)
	# system view
	sv = SystemView.new()
	sv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.custom_minimum_size = Vector2(0, 420)
	root.add_child(sv)
	# process panel
	panel_box = PanelContainer.new()
	panel_box.custom_minimum_size = Vector2(0, 640)
	panel_box.add_theme_stylebox_override("panel", UIKit.style(Color(Palette.PANEL, 0.92), Palette.LINE, 14, 2, 12))
	root.add_child(panel_box)
	var pv: VBoxContainer = VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	panel_box.add_child(pv)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pv.add_child(sc)
	rows_box = VBoxContainer.new()
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_box.add_theme_constant_override("separation", 8)
	sc.add_child(rows_box)
	rows.resize(Balance.MAX_ORBITS)
	for i in range(Balance.MAX_ORBITS - 1, -1, -1):
		var row: ProcRow = ProcRow.new()
		row.setup(i)
		rows_box.add_child(row)
		rows[i] = row
	orbit_btn = UIKit.button("", Palette.GREEN1, 24, 90)
	orbit_btn.pressed.connect(_on_orbit_btn)
	pv.add_child(orbit_btn)
	# bottom bar
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	root.add_child(bar)
	collapse_btn = _bar_btn(bar, "COLLAPSE", Palette.MUTED, _on_collapse)
	_bar_btn(bar, "SHOP", Palette.ORANGE1, func() -> void: host.show_shop())
	_bar_btn(bar, "BOOSTS", Palette.BLUE1, func() -> void: host.show_boosts())
	reboot_btn = _bar_btn(bar, "REBOOT", Palette.ORANGE2, func() -> void: host.show_reboot())


func _bar_btn(parent: Control, text: String, col: Color, cb: Callable) -> Button:
	var b: Button = UIKit.button(text, col, 24, 88)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void:
		Sfx.play("ui")
		cb.call())
	parent.add_child(b)
	return b


func _on_collapse() -> void:
	panel_box.visible = not panel_box.visible
	collapse_btn.text = "COLLAPSE" if panel_box.visible else "EXPAND"


func _on_orbit_btn() -> void:
	if int(Game.s.orbits) >= Balance.MAX_ORBITS:
		return
	if Game.buy_upgrade("orbit"):
		Sfx.play("buy")
		Sfx.buzz(25)
		_refresh_all()
	else:
		Sfx.play("deny")
		host.show_reboot()


func _on_bytes_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		debug_taps += 1
		debug_t = 3.0
		if debug_taps >= 7:
			debug_taps = 0
			host.show_debug()


func _refresh_all() -> void:
	var n: int = int(Game.s.orbits)
	var reach: int = Game.outer_idx() + 1
	for i in range(Balance.MAX_ORBITS):
		var row: ProcRow = rows[i]
		row.visible = i < n and i <= reach
		if row.visible:
			row.refresh()
	shards_l.text = "%s SHARDS" % Fmt.short(float(Game.s.shards))
	bytes_l.text = Fmt.bytes(float(Game.s.bytes))
	var inc: String = "+%s / s" % Fmt.bytes(Game.income_per_sec(false))
	if Game.boost_active("burst"):
		inc += "   BURST"
	if Game.boost_active("write"):
		inc += "   x2"
	if Game.overclock_active():
		inc += "   OC"
	inc_l.text = inc
	rank_l.text = "YOUR SYSTEM   ·   RANK %d" % Game.rank_for(float(Game.s.lifetime))
	if n >= Balance.MAX_ORBITS:
		orbit_btn.visible = false
	else:
		orbit_btn.visible = true
		var cost: float = Game.upg_cost("orbit")
		var can: bool = float(Game.s.shards) >= cost
		orbit_btn.text = "NEW ORBIT  ·  %s shards" % Fmt.short(cost)
		if not can:
			orbit_btn.text += "\nYou have %s. Earn shards by rebooting." % Fmt.short(float(Game.s.shards))
		UIKit.set_accent(orbit_btn, Palette.GREEN1 if can else Palette.MUTED)
	if Game.can_reboot():
		reboot_btn.text = "REBOOT +%d" % Game.reboot_total()
		UIKit.set_accent(reboot_btn, Palette.ORANGE1)
	else:
		reboot_btn.text = "REBOOT"
		UIKit.set_accent(reboot_btn, Palette.ORANGE2 if Game.reboot_unlocked() else Palette.MUTED)


# ======================================================================
# Reboot animation
# ======================================================================
func _begin_reboot() -> void:
	if reboot_t >= 0.0 or not Game.can_reboot():
		return
	Game.frozen = true
	reboot_t = 0.0
	reboot_applied = false
	Sfx.play("reboot")
	Sfx.buzz(80)


func _tick_reboot(delta: float) -> void:
	reboot_t += delta
	var t: float = reboot_t
	if t < 0.6:
		var u: float = t / 0.6
		sv.rf = 1.0 - u * u
		sv.flicker = u
	else:
		if not reboot_applied:
			reboot_applied = true
			var gain: int = Game.do_reboot()
			Game.frozen = false
			Game.save_game()
			Game.frozen = true
			sv.flash = 1.0
			show_toast("Rebooted. +%d shards" % gain)
			_refresh_all()
		sv.flicker = 0.0
		sv.rf = smoothstep(0.0, 1.0, clampf((t - 0.6) / 0.6, 0.0, 1.0))
	if t >= Balance.REBOOT_ANIM_SEC:
		reboot_t = -1.0
		sv.rf = 1.0
		sv.flicker = 0.0
		Game.frozen = false


# ======================================================================
# Windows callbacks
# ======================================================================
func _on_import(st: Dictionary) -> void:
	Game.replace_state(st)
	Game.save_game()
	_refresh_all()
	show_toast("Save imported")


func _on_wipe() -> void:
	host.close()
	Game.wipe_save()
	_show_home()
	show_toast("Save wiped")


# ======================================================================
# Toast
# ======================================================================
func _build_toast() -> void:
	toast_p = PanelContainer.new()
	toast_p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	toast_p.offset_left = -380
	toast_p.offset_right = 380
	toast_p.offset_top = -330
	toast_p.offset_bottom = -250
	toast_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_p.add_theme_stylebox_override("panel", UIKit.style(Color(0.02, 0.07, 0.05, 0.95), Palette.GREEN1, 12, 2, 16))
	toast_l = UIKit.label("", 26, Palette.TEXT, true, HORIZONTAL_ALIGNMENT_CENTER)
	toast_p.add_child(toast_l)
	toast_p.visible = false
	add_child(toast_p)


func show_toast(msg: String) -> void:
	toast_l.text = msg
	toast_p.visible = true
	toast_p.modulate.a = 1.0
	toast_t = 2.4


# ======================================================================
# Loop and input
# ======================================================================
func _process(delta: float) -> void:
	if toast_t > 0.0:
		toast_t -= delta
		toast_p.modulate.a = clampf(toast_t / 0.5, 0.0, 1.0)
		if toast_t <= 0.0:
			toast_p.visible = false
	if home.visible:
		orb_t += delta
		orb_outer.rotation_degrees = orb_t * 2.4
		orb_inner.rotation_degrees = -orb_t * 6.0
		var gi: float = 0.93 + 0.07 * sin(orb_t * 1.7)
		orb_inner.modulate = Color(gi, gi, gi, 1.0)
		var gp: float = 0.94 + 0.06 * sin(orb_t * 2.2)
		play_btn.modulate = Color(gp, gp, gp, 1.0)
		status_t += delta
		if status_t > 2.4:
			status_t = 0.0
			status_i += 1
			_set_status()
		return
	if debug_t > 0.0:
		debug_t -= delta
		if debug_t <= 0.0:
			debug_taps = 0
	if reboot_t >= 0.0:
		_tick_reboot(delta)
	for i in range(Balance.MAX_ORBITS):
		var row: ProcRow = rows[i]
		if row.visible:
			row.bar.set_frac(float(Game.s.p[i]))
	ui_acc += delta
	if ui_acc >= 0.08:
		ui_acc = 0.0
		_refresh_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		_go_back()


func _go_back() -> void:
	if host.is_open():
		host.close()
	elif game_ui.visible:
		Game.end_session()
		_show_home()
	else:
		get_tree().quit()
