extends Control
## Debug scene: open scenes/debug/num_fmt_test.tscn and press Play. Shows pass/fail per case.

const CASES: Array = [
	[0.0, "0 B"], [1.0, "1 B"], [12.4, "12.4 B"], [999.0, "999 B"], [999.6, "1.00 KB"],
	[1000.0, "1.00 KB"], [18100.0, "18.1 KB"], [271000.0, "271 KB"], [6.78e6, "6.78 MB"],
	[1.0e9, "1.00 GB"], [4.5e12, "4.50 TB"], [1.0e24, "1.00 YB"], [999.0e24, "999 YB"],
	[1.23e27, "1.23e27 B"], [1.0e300, "1.00e300 B"], [-5.0, "0 B"],
]
const SHORT_CASES: Array = [
	[3.0, "3"], [41.3, "41.3"], [271.0, "271"], [3310.0, "3.31K"], [1.5e6, "1.5M"],
]


static func run_all() -> PackedStringArray:
	var out := PackedStringArray()
	for c in CASES:
		var got: String = NumFmt.fmt(c[0])
		out.append(("PASS " if got == c[1] else "FAIL ") + "fmt(%s) = '%s' (want '%s')" % [c[0], got, c[1]])
	for c in SHORT_CASES:
		var got: String = NumFmt.fmt_short(c[0])
		out.append(("PASS " if got == c[1] else "FAIL ") + "short(%s) = '%s' (want '%s')" % [c[0], got, c[1]])
	return out


func _ready() -> void:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 26)
	l.text = "\n".join(run_all())
	l.position = Vector2(20, 20)
	add_child(l)
