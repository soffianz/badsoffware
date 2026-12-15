class_name NavItem
extends Button
## Flat glyph + label button used by the bottom bar and the top-right menu.

var glyph: IconView
var lab: Label
var selected: bool = false
var frame_col: Color = Color(0, 0, 0, 0)
var _sb: StyleBoxFlat = null
var _empty: StyleBoxEmpty = null


static func make(kind: String, text: String, col: Color, horizontal: bool, icon_px: float, font_px: int) -> NavItem:
	var b: NavItem = NavItem.new()
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for s in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(s, empty)
	b._empty = empty
	b._sb = StyleBoxFlat.new()
	b._sb.set_border_width_all(2)
	b._sb.set_corner_radius_all(10)
	b._sb.content_margin_left = 4
	b._sb.content_margin_right = 4
	var pressed: StyleBoxFlat = StyleBoxFlat.new()
	pressed.bg_color = Color(col, 0.12)
	b.add_theme_stylebox_override("pressed", pressed)
	var box: BoxContainer = HBoxContainer.new() if horizontal else VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 14 if horizontal else 6)
	b.add_child(box)
	b.glyph = IconView.make(kind, col, icon_px)
	if not horizontal:
		b.glyph.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(b.glyph)
	b.lab = UIKit.label(text, font_px, col, false, HORIZONTAL_ALIGNMENT_CENTER)
	b.lab.add_theme_font_override("font", UIKit.tracked(1.6))
	box.add_child(b.lab)
	return b


func set_label(text: String, col: Color) -> void:
	lab.text = text
	lab.add_theme_color_override("font_color", col)
	glyph.set_color(col)


## Brighter green frame while this button's menu is open.
func set_selected(v: bool) -> void:
	if v != selected:
		selected = v
		_restyle()


## Idle frame (used by the alarming Reboot button and the collapsed Expand button). Alpha 0 = none.
func set_frame(c: Color) -> void:
	frame_col = c
	_restyle()


func _restyle() -> void:
	var on: bool = selected or frame_col.a > 0.01
	if not on:
		add_theme_stylebox_override("normal", _empty)
		add_theme_stylebox_override("hover", _empty)
		return
	var c: Color = Palette.GREEN1 if selected else frame_col
	_sb.border_color = Color(c, 0.95 if selected else frame_col.a)
	_sb.bg_color = Color(c, 0.16 if selected else 0.08)
	_sb.shadow_color = Color(c, 0.35 if selected else 0.18)
	_sb.shadow_size = 8
	add_theme_stylebox_override("normal", _sb)
	add_theme_stylebox_override("hover", _sb)
