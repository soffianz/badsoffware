extends Control
## Phase 0: pink screen proving the project installs and runs on the phone.

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.HOT_PINK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var label := Label.new()
	label.text = "BSW: ASTEROID MINER\nPhase 0 OK"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 64)
	label.add_theme_color_override("font_color", Palette.BG_DEEP)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(label)
