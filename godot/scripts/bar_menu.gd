class_name BarMenu
extends Control
## Shop, Boosts and Reboot. A framed panel that slides up out of the bottom bar.
## Sits in the area above the bar (clipped), so it appears to come out of the bar itself.

signal request_reboot
signal changed(name: String)

var cur: String = ""
var shop_tab: String = "upgrades"
var holder: Control
var panel: PanelContainer
var brackets: FrameBrackets
var title_l: Label
var scroll: ScrollContainer
var body: VBoxContainer
var tween: Tween = null
var boost_ui: Dictionary = {}
var launch: LaunchButton = null
var rb_run: Label = null
var rb_base: Label = null
var rb_mult: Label = null
var rb_gain: Label = null
var rb_gate: Label = null
var rb_next: Label = null
var rb_resets: Label = null


func _init() -> void:
	clip_contents = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder = Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb: StyleBoxFlat = UIKit.style(Palette.PANEL, Color(Palette.GREEN1, 0.6), 18, 2, 24)
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.border_width_bottom = 0
	panel.add_theme_stylebox_override("panel", sb)
	holder.add_child(panel)
	brackets = FrameBrackets.new()
	brackets.color = Color(Palette.GREEN1, 0.85)
	holder.add_child(brackets)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)
	title_l = UIKit.label("", 30, Palette.GREEN1, true)
	title_l.add_theme_font_override("font", UIKit.tracked(3.0))
	outer.add_child(title_l)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)
	resized.connect(func() -> void:
		if cur != "":
			_fit(false))


func is_open() -> bool:
	return cur != ""


func toggle(name: String) -> void:
	if cur == name:
		close()
	else:
		open(name)


func open(name: String, tab: String = "") -> void:
	if name == "shop" and tab != "":
		shop_tab = tab
	var fresh: bool = cur == "" or not visible
	cur = name
	_build()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	changed.emit(cur)
	call_deferred("_fit", fresh)


func close() -> void:
	if cur == "":
		return
	cur = ""
	if launch != null:
		launch.reset()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	changed.emit("")
	if tween != null:
		tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(holder, "position:y", size.y, Balance.EXT_SLIDE_SEC)
	tween.tween_callback(func() -> void:
		if cur == "":
			visible = false)


func refresh() -> void:
	_build()
	call_deferred("_fit", false)


func _gui_input(e: InputEvent) -> void:
	# a tap on the empty area above the panel closes it
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		close()
		accept_event()


func _fit(animate: bool) -> void:
	if cur == "":
		return
	var cap: float = get_viewport_rect().size.y * Balance.EXT_MAX_FRAC
	var content_h: float = body.get_combined_minimum_size().y
	scroll.custom_minimum_size = Vector2(0.0, minf(content_h, cap - 110.0))
	var h: float = minf(panel.get_combined_minimum_size().y, cap)
	holder.size = Vector2(size.x, h)
	var y: float = size.y - h
	if tween != null:
		tween.kill()
	if animate:
		holder.position = Vector2(0.0, size.y)
		tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(holder, "position:y", y, Balance.EXT_SLIDE_SEC)
	else:
		holder.position = Vector2(0.0, y)


# ----------------------------------------------------------------------
func _clear() -> void:
	boost_ui = {}
	launch = null
	rb_run = null
	for ch in body.get_children():
		body.remove_child(ch)
		ch.queue_free()


func _text(txt: String, size: int = 24, col: Color = Palette.TEXT) -> Label:
	var l: Label = UIKit.label(txt, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(l)
	return l


func _row_card(accent: Color) -> VBoxContainer:
	var pc: PanelContainer = PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.style(Color(accent, 0.05), Color(accent, 0.4), 12, 2, 18))
	body.add_child(pc)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	return vb


func _build() -> void:
	_clear()
	match cur:
		"shop":
			title_l.text = "SHOP"
			_build_shop()
		"boosts":
			title_l.text = "BOOSTS"
			_build_boosts()
		"reboot":
			title_l.text = "REBOOT"
			_build_reboot()


# ----------------------------------------------------------------------
# Shop: Upgrades (permanent) and Items
func _build_shop() -> void:
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	body.add_child(tabs)
	for t in [["upgrades", "UPGRADES"], ["items", "ITEMS"]]:
		var key: String = String(t[0])
		var on: bool = shop_tab == key
		var b: Button = UIKit.button(String(t[1]), Palette.GREEN1 if on else Palette.MUTED, 26, 68)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			shop_tab = key
			Sfx.play("ui")
			refresh())
		tabs.add_child(b)
	_text("Shards: " + Fmt.short(float(Game.s.shards)), 30, Palette.ORANGE1)
	if shop_tab == "upgrades":
		_build_upgrades()
	else:
		_build_items()


func _build_upgrades() -> void:
	_text("Permanent. They survive every reboot. Earn shards by rebooting.", 22, Palette.MUTED)
	var defs: Array = [
		["orbit", "New Orbit", "Opens the next ring for a new process.", Palette.GREEN1],
		["clock", "Clock Speed", "+10% cycle speed per level.", Palette.BLUE1],
		["thru", "Throughput", "+30% payout per level.", Palette.ORANGE1],
		["yield", "Shard Yield", "+25% shards from every reboot, per level.", Palette.GREEN1],
		["cache", "Cache", "+15 min offline cap per level.", Palette.PROCS[8]],
	]
	for d in defs:
		var k: String = d[0]
		var col: Color = d[3]
		var vb: VBoxContainer = _row_card(col)
		var lvtxt: String = ""
		match k:
			"orbit": lvtxt = "%d / %d" % [int(Game.s.orbits), Balance.MAX_ORBITS]
			"clock": lvtxt = "Lv %d" % int(Game.s.upg.clock)
			"thru": lvtxt = "Lv %d" % int(Game.s.upg.thru)
			"yield": lvtxt = "Lv %d" % int(Game.s.upg["yield"])
			"cache": lvtxt = "Lv %d" % int(Game.s.upg.cache)
		var h: HBoxContainer = HBoxContainer.new()
		vb.add_child(h)
		var nl: Label = UIKit.label(String(d[1]), 30, col, true)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(nl)
		h.add_child(UIKit.label(lvtxt, 28, Palette.TEXT, true))
		var dl: Label = UIKit.label(String(d[2]), 22, Palette.MUTED)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		var b: Button
		if Game.upg_maxed(k):
			b = UIKit.button("MAXED", Palette.MUTED, 26, 72)
			b.disabled = true
		else:
			var cost: float = Game.upg_cost(k)
			var can: bool = float(Game.s.shards) >= cost
			b = UIKit.button("BUY  ·  %s shards" % Fmt.short(cost), col if can else Palette.BAD, 26, 72)
			b.pressed.connect(func() -> void:
				if Game.buy_upgrade(k):
					Sfx.play("buy")
				else:
					Sfx.play("deny")
				refresh())
		vb.add_child(b)


func _build_items() -> void:
	_text("Spend shards on short-term perks. Shards come from rebooting.", 22, Palette.MUTED)
	var defs: Array = [
		["overclock", "Overclock", "x2 payout for %d min." % int(Balance.SHOP_OVERCLOCK_MIN), Balance.SHOP_OVERCLOCK_COST],
		["timeskip", "Time Skip", "Instantly gain %d hour of income." % int(Balance.SHOP_TIMESKIP_HOURS), Balance.SHOP_TIMESKIP_COST],
		["patch", "Quick Patch", "+%d levels on your lowest process." % Balance.SHOP_PATCH_LEVELS, Balance.SHOP_PATCH_COST],
	]
	for d in defs:
		var k: String = d[0]
		var cost: float = float(d[3])
		var can: bool = float(Game.s.shards) >= cost
		var vb: VBoxContainer = _row_card(Palette.ORANGE1)
		vb.add_child(UIKit.label(String(d[1]), 30, Palette.ORANGE1, true))
		var dl: Label = UIKit.label(String(d[2]), 22, Palette.MUTED)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		var b: Button = UIKit.button("BUY  ·  %s shards" % Fmt.short(cost), Palette.ORANGE1 if can else Palette.BAD, 26, 72)
		b.pressed.connect(func() -> void:
			var msg: String = Game.shop_buy(k)
			if msg != "":
				Sfx.play("buy")
				Game.toast_msg.emit(msg)
			else:
				Sfx.play("deny")
			refresh())
		vb.add_child(b)


# ----------------------------------------------------------------------
# Boosts
func _build_boosts() -> void:
	_text("Free. Each one has a cooldown.", 22, Palette.MUTED)
	var defs: Array = [
		["burst", "Burst", "x%d cycle speed for %d s." % [int(Balance.BURST_MULT), int(Balance.BURST_DUR)], Palette.BLUE1],
		["write", "Double Write", "x%d payout for %d s." % [int(Balance.WRITE_MULT), int(Balance.WRITE_DUR)], Palette.GREEN1],
		["defrag", "Defrag", "Next cycle of every process pays x%d." % int(Balance.DEFRAG_MULT), Palette.ORANGE1],
		["surge", "Surge", "x%d payout for %d s. Cooldown %d min." % [int(Balance.SURGE_MULT), int(Balance.SURGE_DUR), int(Balance.SURGE_CD / 60.0)], Palette.PROCS[3]],
		["turbo", "Turbo", "x%d cycle speed for %d s. Cooldown %d min." % [int(Balance.TURBO_MULT), int(Balance.TURBO_DUR), int(Balance.TURBO_CD / 60.0)], Palette.PROCS[5]],
		["flush", "Cache Flush", "Instantly pays %d minutes of income. Cooldown %d min." % [int(Balance.FLUSH_MINUTES), int(Balance.FLUSH_CD / 60.0)], Palette.PROCS[7]],
	]
	for d in defs:
		var k: String = d[0]
		var col: Color = d[3]
		var vb: VBoxContainer = _row_card(col)
		vb.add_child(UIKit.label(String(d[1]), 30, col, true))
		var dl: Label = UIKit.label(String(d[2]), 22, Palette.MUTED)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(dl)
		var b: Button = UIKit.button("", col, 26, 72)
		b.pressed.connect(func() -> void:
			if Game.activate_boost(k):
				Sfx.play("boost")
				Sfx.buzz(30)
			else:
				Sfx.play("deny"))
		vb.add_child(b)
		boost_ui[k] = {"btn": b, "col": col}
	_tick_boosts()


func _tick_boosts() -> void:
	for k in boost_ui.keys():
		var b: Button = boost_ui[k].btn
		var col: Color = boost_ui[k].col
		var on: float = Game.boost_on_left(k)
		var cd: float = Game.boost_cd_left(k)
		if on > 0.0:
			b.text = "ACTIVE  " + Fmt.clock(on)
			UIKit.set_accent(b, col)
		elif cd > 0.0:
			b.text = "COOLDOWN  " + Fmt.clock(cd)
			UIKit.set_accent(b, Palette.MUTED)
		elif k == "defrag" and Game.any_defrag():
			b.text = "ARMED"
			UIKit.set_accent(b, col)
		else:
			b.text = "ACTIVATE"
			UIKit.set_accent(b, col)


# ----------------------------------------------------------------------
# Reboot
func _resets_text() -> String:
	var lines: Array[String] = ["Bytes and processes start over."]
	if bool(Game.s.zenUnlocked) or int(Game.s.rootCyclesThisRun) > 0:
		lines.append("Zen mode locks again (root cycles back to 0).")
	if String(Game.s.colourScheme) != "default":
		lines.append("Colour scheme returns to Default.")
	lines.append("Your orbits and upgrades stay.")
	return "\n".join(lines)


func _build_reboot() -> void:
	var vb: VBoxContainer = _row_card(Palette.ORANGE1)
	rb_run = UIKit.label("", 26, Palette.TEXT)
	vb.add_child(rb_run)
	rb_base = UIKit.label("", 24, Palette.MUTED)
	vb.add_child(rb_base)
	rb_mult = UIKit.label("", 24, Palette.MUTED)
	vb.add_child(rb_mult)
	rb_gain = UIKit.label("", 34, Palette.ORANGE1, true)
	vb.add_child(rb_gain)
	rb_next = UIKit.label("", 22, Palette.MUTED)
	vb.add_child(rb_next)
	rb_gate = UIKit.label("", 24, Palette.GREEN1)
	vb.add_child(rb_gate)
	rb_resets = _text("", 22, Palette.TEXT)
	launch = LaunchButton.new()
	launch.fired.connect(func() -> void:
		close()
		request_reboot.emit())
	body.add_child(launch)
	_tick_reboot()


func _tick_reboot() -> void:
	if rb_run == null:
		return
	var cyc: int = Game.reboot_cycles()
	var need: int = Balance.REBOOT_OUTER_CYCLES
	var gain: int = Game.reboot_total()
	rb_run.text = "Bytes this run: " + Fmt.bytes(float(Game.s.runBytes))
	rb_base.text = "Base reward: %d shards" % Game.reboot_base()
	rb_mult.text = "Multiplier: x%.2f" % (Balance.REBOOT_MULT * Game.yield_mult())
	rb_gain.text = "Total reward: %d shards" % gain
	rb_next.text = "Next shard in " + Fmt.bytes(Game.bytes_to_next_shard())
	rb_gate.text = "Outer orbit cycles: %d / %d" % [mini(cyc, need), need]
	rb_gate.add_theme_color_override("font_color", Palette.GREEN1 if cyc >= need else Palette.BAD)
	rb_resets.text = _resets_text()
	var ok: bool = Game.can_reboot()
	if not ok and launch.enabled:
		launch.reset()
	if launch.enabled != ok:
		launch.enabled = ok
		launch.queue_redraw()


func _process(_d: float) -> void:
	if cur == "boosts":
		_tick_boosts()
	elif cur == "reboot":
		_tick_reboot()
