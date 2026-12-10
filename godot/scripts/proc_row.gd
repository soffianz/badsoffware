class_name ProcRow
extends PanelContainer
## One process row: name, level, progress bar, pips, buy button.

var idx: int = 0
var name_l: Label
var lvl_l: Label
var info_l: Label
var bar: BarView
var pips: PipsView
var buy: Button
var mult_l: Label
var last_can: int = -1


func setup(i: int) -> void:
	idx = i
	var col: Color = Palette.PROCS[i]
	add_theme_stylebox_override("panel", UIKit.style(Color(col, 0.05), Color(col, 0.35), 10, 2, 14))
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	add_child(hb)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	hb.add_child(vb)
	var top: HBoxContainer = HBoxContainer.new()
	vb.add_child(top)
	name_l = UIKit.label(Processes.NAMES[i], 28, col, true)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_l)
	lvl_l = UIKit.label("", 26, Palette.TEXT, true, HORIZONTAL_ALIGNMENT_RIGHT)
	top.add_child(lvl_l)
	bar = BarView.new()
	bar.color = col
	vb.add_child(bar)
	var bot: HBoxContainer = HBoxContainer.new()
	vb.add_child(bot)
	info_l = UIKit.label("", 22, Palette.MUTED)
	info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot.add_child(info_l)
	mult_l = UIKit.label("", 20, Palette.ORANGE1, true)
	bot.add_child(mult_l)
	pips = PipsView.new()
	bot.add_child(pips)
	buy = UIKit.button("BUY", col, 24, 96)
	buy.custom_minimum_size = Vector2(230, 96)
	buy.pressed.connect(_on_buy)
	hb.add_child(buy)


func _on_buy() -> void:
	if Game.buy_process(idx):
		Sfx.play("buy")
		Sfx.buzz(15)
	else:
		Sfx.play("deny")


func refresh() -> void:
	var lv: int = int(Game.s.lv[idx])
	var cost: float = Game.cost_for(idx, 1)
	var can: bool = cost <= float(Game.s.bytes)
	var col: Color = Palette.PROCS[idx]
	if lv <= 0:
		lvl_l.text = "LOCKED"
		info_l.text = "Install to start earning"
		bar.set_frac(0.0)
		mult_l.text = ""
		pips.visible = false
		buy.text = "INSTALL\n" + Fmt.bytes(cost)
	else:
		pips.visible = true
		lvl_l.text = "Lv %d" % lv
		info_l.text = "+%s / cycle" % Fmt.short(Game.payout(idx))
		bar.set_frac(float(Game.s.p[idx]))
		var m: int = Game.milestones(lv)
		mult_l.text = "x%s" % Fmt.short(pow(2.0, float(m))) if m > 0 else ""
		pips.set_level(lv, col)
		buy.text = "BUY\n" + Fmt.bytes(cost)
	var cn: int = 1 if can else 0
	if cn != last_can:
		last_can = cn
		UIKit.set_accent(buy, col if can else Palette.BAD)
