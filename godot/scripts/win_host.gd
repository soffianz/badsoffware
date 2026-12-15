class_name WinHost
extends Control
## Modal windows. Only one is open at a time. Content is rebuilt with show_*().

signal request_import(state: Dictionary)
signal request_wipe
signal request_scheme(id: String)
signal request_undo
signal closed

var dim: ColorRect
var panel: PanelContainer
var body: VBoxContainer
var title_l: Label
var cur: String = ""
var scroll: ScrollContainer
var wrap: VBoxContainer


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	wrap = VBoxContainer.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.alignment = BoxContainer.ALIGNMENT_END
	wrap.add_theme_constant_override("separation", 0)
	add_child(wrap)
	panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.custom_minimum_size = Vector2(940, 0)
	panel.add_theme_stylebox_override("panel", UIKit.style(Palette.PANEL, Palette.LINE, 16, 2, 28))
	wrap.add_child(panel)
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 36)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(pad)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	panel.add_child(outer)
	var head: HBoxContainer = HBoxContainer.new()
	outer.add_child(head)
	title_l = UIKit.label("", 34, Palette.GREEN1, true)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_l)
	var x: Button = UIKit.button("X", Palette.MUTED, 28, 64)
	x.custom_minimum_size = Vector2(80, 64)
	x.pressed.connect(close)
	head.add_child(x)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	scroll.add_child(body)


func is_open() -> bool:
	return visible


func close() -> void:
	if not visible:
		return
	visible = false
	cur = ""
	Sfx.play("ui")
	closed.emit()


func _begin(name: String, title: String, max_h: int = 1300) -> VBoxContainer:
	cur = name
	for ch in body.get_children():
		body.remove_child(ch)
		ch.queue_free()
	title_l.text = title
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll.custom_minimum_size = Vector2(0, 0)
	visible = true
	call_deferred("_fit")
	return body


func _fit() -> void:
	var h: float = body.get_combined_minimum_size().y
	scroll.custom_minimum_size = Vector2(0, minf(h, size.y * 0.78))


func _text(txt: String, size: int = 26, col: Color = Palette.TEXT) -> Label:
	var l: Label = UIKit.label(txt, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(860, 0)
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


# ======================================================================
func show_confirm(title: String, msg: String, ok_text: String, cb: Callable) -> void:
	_begin("confirm", title)
	_text(msg, 26)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	body.add_child(h)
	var c: Button = UIKit.button("CANCEL", Palette.MUTED, 26, 80)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.pressed.connect(close)
	h.add_child(c)
	var o: Button = UIKit.button(ok_text, Palette.BAD, 26, 80)
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	o.pressed.connect(func() -> void:
		close()
		cb.call())
	h.add_child(o)


func show_welcome(res: Dictionary) -> void:
	_begin("welcome", "WELCOME BACK")
	Sfx.play("welcome")
	var vb: VBoxContainer = _row_card(Palette.GREEN1)
	vb.add_child(UIKit.label("Away for " + Fmt.dur(float(res.away)), 28, Palette.TEXT))
	var capped: bool = float(res.away) > float(res.cap)
	vb.add_child(UIKit.label("Counted: " + Fmt.dur(float(res.used)) + (" (cache cap)" if capped else ""), 24, Palette.MUTED))
	vb.add_child(UIKit.label("+" + Fmt.bytes(float(res.gain)), 40, Palette.GREEN1, true))
	if bool(res.get("zen", false)):
		vb.add_child(UIKit.label("Zen mode unlocked while you were away", 26, Palette.ORANGE1, true))
	var b: Button = UIKit.button("COLLECT", Palette.GREEN1, 30, 90)
	b.pressed.connect(close)
	body.add_child(b)


func show_settings() -> void:
	_begin("settings", "SETTINGS")
	var st: Dictionary = Game.s.settings
	# volume
	body.add_child(UIKit.label("Volume", 26, Palette.TEXT))
	var sl: HSlider = HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = float(st.vol)
	sl.custom_minimum_size = Vector2(0, 50)
	sl.value_changed.connect(func(v: float) -> void:
		Game.s["settings"]["vol"] = v)
	sl.drag_ended.connect(func(_c: bool) -> void: Sfx.play("buy"))
	body.add_child(sl)
	_toggle("Haptics", "haptics")
	_toggle("Floating numbers", "floaty")
	var g: Button = UIKit.button("Glow: " + String(st.glow).to_upper(), Palette.BLUE1, 26, 72)
	g.pressed.connect(func() -> void:
		Game.s["settings"]["glow"] = "low" if String(Game.s.settings.glow) == "high" else "high"
		show_settings())
	body.add_child(g)
	var sp: String = String(st.get("spin", "alt"))
	var sp_names: Dictionary = {"alt": "ALTERNATING", "cw": "CLOCKWISE", "ccw": "COUNTER-CLOCKWISE"}
	var spb: Button = UIKit.button("Orbit spin: " + String(sp_names[sp]), Palette.BLUE1, 26, 72)
	spb.pressed.connect(func() -> void:
		var order: Array = ["alt", "cw", "ccw"]
		var nxt: String = String(order[(order.find(String(Game.s.settings.get("spin", "alt"))) + 1) % 3])
		Game.s["settings"]["spin"] = nxt
		show_settings())
	body.add_child(spb)
	_section("ZEN")
	_zen_section()
	_section("UNDO REBOOT")
	_undo_section()
	_section("SAVE")
	var stt: Dictionary = Game.s.stats
	_text("Reboots %d   Cycles %s   Played %s\nBest run %s   Lifetime %s" % [
		int(stt.reboots), Fmt.short(float(stt.cycles)), Fmt.dur(float(stt.playSec)),
		Fmt.bytes(float(stt.bestRun)), Fmt.bytes(float(Game.s.lifetime))], 22, Palette.MUTED)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	body.add_child(h)
	var ex: Button = UIKit.button("EXPORT", Palette.GREEN1, 26, 76)
	ex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ex.pressed.connect(show_export)
	h.add_child(ex)
	var im: Button = UIKit.button("IMPORT", Palette.BLUE1, 26, 76)
	im.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	im.pressed.connect(show_import)
	h.add_child(im)
	var w: Button = UIKit.button("WIPE SAVE", Palette.BAD, 26, 76)
	w.pressed.connect(func() -> void:
		show_confirm("WIPE SAVE", "This deletes everything, including shards and upgrades. No undo.", "WIPE", func() -> void: request_wipe.emit()))
	body.add_child(w)
	_text("Data Cycle  ·  v0.2", 20, Palette.MUTED)


func _section(title: String) -> void:
	var l: Label = UIKit.label(title, 24, Palette.GREEN1, true)
	l.add_theme_font_override("font", UIKit.tracked(3.0))
	body.add_child(UIKit.spacer(8))
	body.add_child(l)
	var line: ColorRect = ColorRect.new()
	line.color = Color(Palette.GREEN1, 0.35)
	line.custom_minimum_size = Vector2(0, 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(line)


func _zen_section() -> void:
	if not bool(Game.s.zenUnlocked):
		if int(Game.s.orbits) < Balance.MAX_ORBITS:
			_text("Open orbit 10 to begin.", 24, Palette.MUTED)
		else:
			_text("Zen mode: root cycles %d / %d" % [mini(int(Game.s.rootCyclesThisRun), Balance.ZEN_ROOT_CYCLES), Balance.ZEN_ROOT_CYCLES], 24, Palette.MUTED)
		_text("Let the root orbit finish %d cycles in one run. Offline time counts." % Balance.ZEN_ROOT_CYCLES, 20, Palette.MUTED)
		return
	_text("Orbit beeps. Off only silences the beep, the orbit keeps earning.", 22, Palette.MUTED)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	body.add_child(grid)
	for i in range(int(Game.s.orbits)):
		var idx: int = i
		var on: bool = bool(Game.s.orbitBeepsOn[i])
		var col: Color = Palette.PROCS[i]
		var b: Button = UIKit.button("%02d %s  %s" % [i + 1, Processes.NAMES[i], "ON" if on else "OFF"], col if on else Palette.MUTED, 22, 64)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			Game.s["orbitBeepsOn"][idx] = not bool(Game.s.orbitBeepsOn[idx])
			Sfx.play("ui")
			show_settings())
		grid.add_child(b)
	_text("Colour scheme", 24, Palette.TEXT)
	for id in Palette.IDS:
		var sid: String = id
		var sel: bool = Game.scheme_id() == sid
		var pv: Array[Color] = Palette.preview(sid)
		var b2: Button = UIKit.button("   " + String(Palette.LABELS[sid]) + ("  ✓" if sel else ""), Palette.GREEN1 if sel else Palette.TEXT, 24, 72)
		b2.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var sw: HBoxContainer = HBoxContainer.new()
		sw.set_anchors_preset(Control.PRESET_FULL_RECT)
		sw.alignment = BoxContainer.ALIGNMENT_END
		sw.offset_right = -18
		sw.add_theme_constant_override("separation", 8)
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for c in pv:
			var r: ColorRect = ColorRect.new()
			r.color = c
			r.custom_minimum_size = Vector2(38, 38)
			r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sw.add_child(r)
		b2.add_child(sw)
		b2.pressed.connect(func() -> void:
			Sfx.play("ui")
			request_scheme.emit(sid))
		body.add_child(b2)
	var ck: Dictionary = Game.s.clockSettings
	var h24: Button = UIKit.button("Clock: %s" % ("24 HOUR" if bool(ck.h24) else "12 HOUR"), Palette.BLUE1, 26, 72)
	h24.pressed.connect(func() -> void:
		Game.s["clockSettings"]["h24"] = not bool(Game.s.clockSettings.h24)
		show_settings())
	body.add_child(h24)
	var sec: Button = UIKit.button("Clock seconds: %s" % ("ON" if bool(ck.showSeconds) else "OFF"), Palette.BLUE1, 26, 72)
	sec.pressed.connect(func() -> void:
		Game.s["clockSettings"]["showSeconds"] = not bool(Game.s.clockSettings.showSeconds)
		show_settings())
	body.add_child(sec)
	_text("Hold the core for 2 seconds until the phone buzzes, then swipe sideways to switch between the game and the clock.", 20, Palette.MUTED)


func _undo_section() -> void:
	var st: String = Game.undo_status()
	var b: Button = UIKit.button("UNDO REBOOT", Palette.ORANGE1 if st == "available" else Palette.MUTED, 26, 76)
	b.disabled = st != "available"
	b.pressed.connect(func() -> void:
		show_confirm("UNDO REBOOT", "This reverts your last Reboot. Any Bytes earned since will be lost. You can only do this once.", "UNDO REBOOT", func() -> void: request_undo.emit()))
	body.add_child(b)
	var msg: String = ""
	match st:
		"available": msg = "One-time only. Reverts your last Reboot."
		"closed": msg = "Available again after your next Reboot."
		"used": msg = "Already used."
		_: msg = "Reboot first."
	_text(msg, 22, Palette.MUTED)


func _toggle(label: String, key: String) -> void:
	var on: bool = bool(Game.s.settings[key])
	var b: Button = UIKit.button("%s: %s" % [label, "ON" if on else "OFF"], Palette.GREEN1 if on else Palette.MUTED, 26, 72)
	b.pressed.connect(func() -> void:
		Game.s["settings"][key] = not bool(Game.s.settings[key])
		show_settings())
	body.add_child(b)


func show_export() -> void:
	_begin("export", "EXPORT SAVE")
	_text("Copy this code somewhere safe. You can import it on any device, including the web version.", 22, Palette.MUTED)
	var te: TextEdit = TextEdit.new()
	te.text = Game.export_code()
	te.editable = false
	te.custom_minimum_size = Vector2(0, 320)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_override("font", UIKit.font())
	te.add_theme_font_size_override("font_size", 20)
	body.add_child(te)
	var b: Button = UIKit.button("COPY CODE", Palette.GREEN1, 28, 84)
	b.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(te.text)
		Game.toast_msg.emit("Copied")
		Sfx.play("buy"))
	body.add_child(b)


func show_import() -> void:
	_begin("import", "IMPORT SAVE")
	_text("Paste a BSWDC1 code. This replaces your current progress.", 22, Palette.MUTED)
	var te: TextEdit = TextEdit.new()
	te.placeholder_text = "BSWDC1:..."
	te.custom_minimum_size = Vector2(0, 280)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_override("font", UIKit.font())
	te.add_theme_font_size_override("font_size", 20)
	body.add_child(te)
	var msg: Label = UIKit.label("", 22, Palette.BAD)
	body.add_child(msg)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	body.add_child(h)
	var p: Button = UIKit.button("PASTE", Palette.BLUE1, 26, 80)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.pressed.connect(func() -> void: te.text = DisplayServer.clipboard_get())
	h.add_child(p)
	var go: Button = UIKit.button("IMPORT", Palette.GREEN1, 26, 80)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.pressed.connect(func() -> void:
		var st: Dictionary = Game.parse_save(Game.decode_code(te.text))
		if st.is_empty():
			msg.text = "That code did not work."
			Sfx.play("deny")
			return
		close()
		request_import.emit(st))
	h.add_child(go)


func show_debug() -> void:
	_begin("debug", "DEBUG")
	var ids: Array = ["bytes", "shards", "skip", "cycles", "cd", "zen", "root", "undo", "scheme", "speed"]
	var names: Array = [
		"+1M Bytes", "+100 Shards", "Skip 1 hour", "Outer cycles +3", "Reset cooldowns",
		"Unlock Zen", "Add 10 root cycles", "Reset Undo Reboot", "Cycle colour scheme",
		"Speed x%d: %s" % [int(Balance.DEBUG_TIME_SCALE), "ON" if Game.time_scale > 1.0 else "OFF"]]
	for n in range(ids.size()):
		var id: String = ids[n]
		var b: Button = UIKit.button(String(names[n]), Palette.BLUE1, 26, 72)
		b.pressed.connect(func() -> void:
			_debug_do(id)
			Sfx.play("ui")
			show_debug())
		body.add_child(b)


func _debug_do(id: String) -> void:
	match id:
		"bytes":
			Game.earn(Balance.DEBUG_BYTES)
		"shards":
			Game.s["shards"] = float(Game.s.shards) + Balance.DEBUG_SHARDS
		"skip":
			Game.credit_away(3600.0)
		"cycles":
			var oi: int = int(Game.s.orbits) - 1
			Game.s["cyc"][oi] = int(Game.s.cyc[oi]) + 3
		"cd":
			Game.s["boost"]["burst"]["cd"] = 0.0
			Game.s["boost"]["write"]["cd"] = 0.0
			Game.s["boost"]["defrag"]["cd"] = 0.0
			for bk in ["surge", "turbo", "flush"]:
				Game.s["boost"][bk]["cd"] = 0.0
		"zen":
			if not bool(Game.s.zenUnlocked):
				Game.s["rootCyclesThisRun"] = maxi(int(Game.s.rootCyclesThisRun), Balance.ZEN_ROOT_CYCLES)
				Game.force_zen()
		"root":
			Game.s["rootCyclesThisRun"] = int(Game.s.rootCyclesThisRun) + 10
			Game.check_zen()
		"undo":
			Game.s["undoUsed"] = false
			Game.toast_msg.emit("Undo Reboot reset. Reboot to arm it.")
		"scheme":
			if bool(Game.s.zenUnlocked):
				var i: int = (Palette.IDS.find(Game.scheme_id()) + 1) % Palette.IDS.size()
				request_scheme.emit(String(Palette.IDS[i]))
			else:
				Game.toast_msg.emit("Unlock Zen first.")
		"speed":
			Game.time_scale = 1.0 if Game.time_scale > 1.0 else Balance.DEBUG_TIME_SCALE
