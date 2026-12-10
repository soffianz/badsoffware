class_name WinHost
extends Control
## Modal windows. Only one is open at a time. Content is rebuilt with show_*().

signal request_reboot
signal request_import(state: Dictionary)
signal request_wipe
signal closed

var dim: ColorRect
var panel: PanelContainer
var body: VBoxContainer
var title_l: Label
var cur: String = ""
var boost_ui: Dictionary = {}
var reboot_btn: Button = null
var rb_run: Label = null
var rb_gain: Label = null
var rb_gate: Label = null
var rb_next: Label = null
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
	boost_ui = {}
	reboot_btn = null
	for ch in body.get_children():
		body.remove_child(ch)
		ch.queue_free()
	title_l.text = title
	# thumb-friendly: purchase screens sit at the bottom, text-entry and alerts stay centred
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER if name in ["welcome", "confirm", "export", "import", "debug"] else BoxContainer.ALIGNMENT_END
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
func show_upgrades() -> void:
	_begin("upgrades", "UPGRADES")
	_text("Shards: " + Fmt.short(float(Game.s.shards)), 30, Palette.ORANGE1)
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
				show_upgrades())
		vb.add_child(b)


func show_shop() -> void:
	_begin("shop", "SHOP")
	_text("Shards: " + Fmt.short(float(Game.s.shards)), 30, Palette.ORANGE1)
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
			show_shop())
		vb.add_child(b)


func show_boosts() -> void:
	_begin("boosts", "BOOSTS")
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


func _process(_d: float) -> void:
	if not visible:
		return
	if cur == "boosts":
		_tick_boosts()
	elif cur == "reboot" and reboot_btn != null:
		_tick_reboot_panel()


func _tick_reboot_panel() -> void:
	var gain: int = Game.reboot_total()
	var cyc: int = Game.reboot_cycles()
	var need: int = Balance.REBOOT_OUTER_CYCLES
	rb_run.text = "This run: " + Fmt.bytes(float(Game.s.runBytes))
	rb_gain.text = "Shards on reboot: %d" % gain
	rb_next.text = "Next shard in " + Fmt.bytes(Game.bytes_to_next_shard())
	rb_gate.text = "Outer orbit cycles: %d / %d" % [mini(cyc, need), need]
	var ok: bool = Game.can_reboot()
	reboot_btn.disabled = not ok
	reboot_btn.text = "REBOOT  ·  +%d shards" % gain
	UIKit.set_accent(reboot_btn, Palette.ORANGE1 if ok else Palette.MUTED)


func show_reboot() -> void:
	_begin("reboot", "REBOOT")
	var cyc: int = Game.reboot_cycles()
	var need: int = Balance.REBOOT_OUTER_CYCLES
	var gain: int = Game.reboot_total()
	_text("Reboot wipes your Bytes and process levels and pays Kernel Shards. Orbits, upgrades and shards stay.", 24)
	var vb: VBoxContainer = _row_card(Palette.ORANGE1)
	rb_run = UIKit.label("This run: " + Fmt.bytes(float(Game.s.runBytes)), 26, Palette.TEXT)
	vb.add_child(rb_run)
	rb_gain = UIKit.label("Shards on reboot: %d" % gain, 34, Palette.ORANGE1, true)
	vb.add_child(rb_gain)
	rb_next = UIKit.label("Next shard in " + Fmt.bytes(Game.bytes_to_next_shard()), 22, Palette.MUTED)
	vb.add_child(rb_next)
	if int(Game.s.upg["yield"]) > 0:
		vb.add_child(UIKit.label("Shard Yield bonus: x%.2f" % Game.yield_mult(), 22, Palette.GREEN1))
	var gate: Label = UIKit.label("Outer orbit cycles: %d / %d" % [mini(cyc, need), need], 24, Palette.GREEN1 if cyc >= need else Palette.BAD)
	rb_gate = gate
	vb.add_child(gate)
	if cyc < need:
		_text("Let your outermost orbit finish %d cycles first. Reboot unlocks after that." % need, 22, Palette.MUTED)
	elif gain < 1:
		_text("Earn a bit more first. You need at least 1 shard from the run.", 22, Palette.MUTED)
	var b: Button = UIKit.button("REBOOT  ·  +%d shards" % gain, Palette.ORANGE1 if Game.can_reboot() else Palette.MUTED, 30, 90)
	b.disabled = not Game.can_reboot()
	b.pressed.connect(func() -> void:
		close()
		request_reboot.emit())
	body.add_child(b)
	reboot_btn = b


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
	_text("Data Cycle  ·  v1.0", 20, Palette.MUTED)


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
	var ids: Array = ["bytes", "shards", "skip", "cycles", "cd", "speed"]
	var names: Array = [
		"+1M Bytes", "+100 Shards", "Skip 1 hour", "Outer cycles +3", "Reset cooldowns",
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
		"speed":
			Game.time_scale = 1.0 if Game.time_scale > 1.0 else Balance.DEBUG_TIME_SCALE
