class_name NavItem
extends Button
## Flat glyph + label button used by the bottom bar and the top-right menu.

var glyph: IconView
var lab: Label


static func make(kind: String, text: String, col: Color, horizontal: bool, icon_px: float, font_px: int) -> NavItem:
	var b: NavItem = NavItem.new()
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for s in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(s, empty)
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
