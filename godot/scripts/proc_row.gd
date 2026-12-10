class_name ProcRow
extends PanelContainer
## One compact orbit row: dot, number, name, progress, level, multiplier, pips, buy.

var idx: int = 0
var dot: IconView
var num_l: Label
var name_l: Label
var lvl_l: Label
var bar: BarView
var pips: PipsView
var buy: Button
var mult_l: Label
var last_can: int = -1
var last_state: int = -2


func setup(i: int) -> void:
	idx = i
	var col: Color = Palette.PROCS[i]
	custom_minimum_size = Vector2(0, 76)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Color(1, 1, 1, 0.07)
	sb.border_width_bottom = 1
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	add_theme_stylebox_override("panel", sb)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(hb)
	dot = IconView.make("dot", col, 26.0)
	hb.add_child(dot)
	num_l = UIKit.label("%02d" % (i + 1), 24, Palette.TEXT)
	num_l.custom_minimum_size = Vector2(34, 0)
	hb.add_child(num_l)
	name_l = UIKit.label(Processes.NAMES[i], 26, Palette.TEXT)
	name_l.custom_minimum_size = Vector2(96, 0)
	hb.add_child(name_l)
	bar = BarView.new()
	bar.color = col
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(40, 28)
	hb.add_child(bar)
	lvl_l = UIKit.label("", 30, Palette.TEXT)
	lvl_l.custom_minimum_size = Vector2(104, 0)
	hb.add_child(lvl_l)
	mult_l = UIKit.label("", 30, Palette.ORANGE1)
	mult_l.custom_minimum_size = Vector2(66, 0)
	hb.add_child(mult_l)
	pips = PipsView.new()
	hb.add_child(pips)
	buy = UIKit.button("BUY", col, 25, 56)
	buy.custom_minimum_size = Vector2(250, 56)
	buy.pressed.connect(_on_buy)
	hb.add_child(buy)


func _on_buy() -> void:
	if Game.buy_process(idx):
		Sfx.play("buy")
		Sfx.buzz(15)
	else:
		Sfx.play("deny")


## state: -1 = orbit not opened / not reachable, 0 = open but not installed, 1 = running
func refresh() -> void:
	var col: Color = Palette.PROCS[idx]
	var n: int = int(Game.s.orbits)
	var reach: int = Game.outer_idx() + 1
	var lv: int = int(Game.s.lv[idx])
	var state: int = -1
	if idx < n and idx <= reach:
		state = 1 if lv > 0 else 0
	if state != last_state:
		last_state = state
		var live: bool = state >= 0
		dot.set_filled(state == 1)
		name_l.add_theme_color_override("font_color", Palette.TEXT if state == 1 else Palette.MUTED)
		num_l.add_theme_color_override("font_color", Palette.TEXT if live else Palette.MUTED)
		buy.modulate.a = 1.0 if live else 0.0
		buy.disabled = not live
		if state != 1:
			bar.set_frac(0.0)
			lvl_l.text = "Lv –"
			mult_l.text = "x–"
			pips.set_level(0, col)
		name_l.text = Processes.NAMES[idx] if live else "–"
	visible = idx < n
	if state < 0:
		return
	var cost: float = Game.cost_for(idx, 1)
	var can: bool = cost <= float(Game.s.bytes)
	if state == 1:
		lvl_l.text = "Lv %d" % lv
		var m: int = Game.milestones(lv)
		mult_l.text = ("x%s" % Fmt.short(pow(2.0, float(m)))) if m > 0 else "x1"
		pips.set_level(lv, col)
		buy.text = "BUY  " + Fmt.bytes(cost)
	else:
		buy.text = "INSTALL  " + Fmt.bytes(cost)
	var cn: int = 1 if can else 0
	if cn != last_can:
		last_can = cn
		UIKit.set_accent(buy, col if can else Palette.MUTED)
