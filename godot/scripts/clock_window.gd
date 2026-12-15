class_name ClockWindow
extends Control
## Zen window 2. Landscape split screen: live orbits on the left, a big clock on the right.
## The app stays locked to portrait, so this is drawn rotated 90 degrees clockwise: it reads upright
## when the phone is turned with its top pointing left.

var rot: Control
var sv: SystemView
var time_l: Label
var sub_l: Label
var mute_btn: Button
var mute_icon: IconView
var acc: float = 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	rot = Control.new()
	rot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rot)
	sv = SystemView.new()
	sv.window_id = "clock"
	sv.clip_contents = false   # clipping does not follow a rotated parent reliably
	sv.mouse_filter = Control.MOUSE_FILTER_PASS
	rot.add_child(sv)
	time_l = UIKit.label("", 250, Palette.TEXT, true, HORIZONTAL_ALIGNMENT_CENTER)
	time_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rot.add_child(time_l)
	sub_l = UIKit.label("", 54, Palette.MUTED, false, HORIZONTAL_ALIGNMENT_CENTER)
	rot.add_child(sub_l)
	mute_btn = Button.new()
	mute_btn.flat = true
	mute_btn.focus_mode = Control.FOCUS_NONE
	mute_btn.custom_minimum_size = Vector2(110, 110)
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		mute_btn.add_theme_stylebox_override(st, empty)
	mute_btn.pressed.connect(_on_mute)
	rot.add_child(mute_btn)
	mute_icon = IconView.make("speaker", Palette.MUTED, 56.0)
	mute_icon.set_anchors_preset(Control.PRESET_CENTER)
	mute_icon.position = Vector2(27, 27)
	mute_icon.size = Vector2(56, 56)
	mute_btn.add_child(mute_icon)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 1.0 or h < 1.0:
		return
	# local space is landscape: width = screen height, height = screen width
	rot.size = Vector2(h, w)
	rot.position = Vector2(w, 0.0)
	rot.rotation = PI * 0.5
	sv.position = Vector2.ZERO
	sv.size = Vector2(h * 0.5, w)
	time_l.position = Vector2(h * 0.5, w * 0.5 - 190.0)
	time_l.size = Vector2(h * 0.5, 280.0)
	sub_l.position = Vector2(h * 0.5, w * 0.5 + 80.0)
	sub_l.size = Vector2(h * 0.5, 80.0)
	mute_btn.position = Vector2(h - 130.0, w - 130.0)
	mute_btn.size = Vector2(110.0, 110.0)


func _on_mute() -> void:
	Game.s["windowMute"]["clock"] = not bool(Game.s.windowMute.clock)
	Sfx.play("ui")
	_update_mute()


func _update_mute() -> void:
	var m: bool = bool(Game.s.windowMute.clock)
	mute_icon.kind = "speaker_off" if m else "speaker"
	mute_icon.set_color(Palette.MUTED)
	mute_icon.queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	acc += delta
	if acc < 0.2:
		return
	acc = 0.0
	var d: Dictionary = Time.get_datetime_dict_from_system()   # device local time
	var ck: Dictionary = Game.s.clockSettings
	var hr: int = int(d.hour)
	var suffix: String = ""
	if not bool(ck.h24):
		suffix = "PM" if hr >= 12 else "AM"
		hr = hr % 12
		if hr == 0:
			hr = 12
	time_l.text = ("%02d:%02d" % [hr, int(d.minute)]) if bool(ck.h24) else ("%d:%02d" % [hr, int(d.minute)])
	var parts: Array[String] = []
	if bool(ck.showSeconds):
		parts.append(":%02d" % int(d.second))
	if suffix != "":
		parts.append(suffix)
	sub_l.text = "  ".join(parts)
	_update_mute()
