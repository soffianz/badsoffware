class_name UIKit
extends RefCounted
## Small helpers so the UI code stays short.

static var _font: Font = null
static var _bold: Font = null


static func font() -> Font:
	if _font == null:
		var path: String = "res://fonts/JetBrainsMono-Regular.ttf"
		if ResourceLoader.exists(path):
			_font = load(path)
		else:
			var sf: SystemFont = SystemFont.new()
			sf.font_names = PackedStringArray(["Rajdhani", "Inter", "Roboto", "Noto Sans", "sans-serif"])
			_font = sf
	return _font


static func tracked(spacing: float) -> Font:
	var fv: FontVariation = FontVariation.new()
	fv.base_font = font()
	fv.spacing_glyph = int(spacing)
	return fv


static func bold_font() -> Font:
	if _bold == null:
		var fv: FontVariation = FontVariation.new()
		fv.base_font = font()
		fv.variation_embolden = 0.6
		_bold = fv
	return _bold


static func label(text: String, size: int, color: Color, bold: bool = false, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.horizontal_alignment = align as HorizontalAlignment
	l.add_theme_font_override("font", bold_font() if bold else font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func style(bg: Color, border: Color, radius: int = 10, bw: int = 2, pad: int = 12) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad * 0.6
	sb.content_margin_bottom = pad * 0.6
	return sb


static func button(text: String, accent: Color, size: int = 30, min_h: int = 84) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, min_h)
	b.add_theme_font_override("font", bold_font())
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", accent)
	b.add_theme_color_override("font_hover_color", accent)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(accent, 0.35))
	b.add_theme_stylebox_override("normal", style(Color(accent, 0.08), Color(accent, 0.7)))
	b.add_theme_stylebox_override("hover", style(Color(accent, 0.14), accent))
	b.add_theme_stylebox_override("pressed", style(Color(accent, 0.35), accent))
	b.add_theme_stylebox_override("disabled", style(Color(accent, 0.03), Color(accent, 0.2)))
	return b


static func set_accent(b: Button, accent: Color) -> void:
	b.add_theme_color_override("font_color", accent)
	b.add_theme_color_override("font_hover_color", accent)
	b.add_theme_color_override("font_disabled_color", Color(accent, 0.35))
	b.add_theme_stylebox_override("normal", style(Color(accent, 0.08), Color(accent, 0.7)))
	b.add_theme_stylebox_override("hover", style(Color(accent, 0.14), accent))
	b.add_theme_stylebox_override("pressed", style(Color(accent, 0.35), accent))
	b.add_theme_stylebox_override("disabled", style(Color(accent, 0.03), Color(accent, 0.2)))


static func spacer(h: int) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
