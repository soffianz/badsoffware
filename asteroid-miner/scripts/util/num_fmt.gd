class_name NumFmt
extends RefCounted
## Idle-game number formatting. Bytes: B KB MB GB TB PB EB ZB YB, then scientific.

const UNITS: Array[String] = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]
const SHORT: Array[String] = ["", "K", "M", "G", "T", "P", "E", "Z", "Y"]


## "6.78 MB", "18.1 KB", "271 KB", "1.23e27 B"
static func fmt(v: float) -> String:
	return _scaled(v, UNITS, " B")


## Unit-less: "3.31K", "271", "41.3". For counts and DPS.
static func fmt_short(v: float) -> String:
	return _scaled(v, SHORT, "")


static func _scaled(v: float, units: Array[String], zero_unit: String) -> String:
	if is_nan(v) or v <= 0.0:
		return "0" + zero_unit
	if is_inf(v):
		return "INF"
	if v >= 1.0e27:
		return _sci(v) + zero_unit
	var x: float = v
	var idx: int = 0
	while x >= 1000.0 and idx < units.size() - 1:
		x /= 1000.0
		idx += 1
	var s: String = _digits(x)
	if s.to_float() >= 1000.0 and idx < units.size() - 1:
		x /= 1000.0
		idx += 1
		s = _digits(x)
	if idx == 0:
		s = _trim(s)
	elif units == SHORT:
		s = _trim(s)
	var unit: String = units[idx]
	if units == UNITS:
		return s + " " + unit
	return s + unit


static func _digits(x: float) -> String:
	if x < 10.0:
		return "%.2f" % x
	if x < 100.0:
		return "%.1f" % x
	return "%.0f" % x


static func _trim(s: String) -> String:
	if not s.contains("."):
		return s
	var t: String = s
	while t.ends_with("0"):
		t = t.substr(0, t.length() - 1)
	if t.ends_with("."):
		t = t.substr(0, t.length() - 1)
	return t


static func _sci(v: float) -> String:
	var e: int = floori(log(v) / log(10.0))
	var m: float = v / pow(10.0, e)
	if m >= 10.0:
		m /= 10.0
		e += 1
	elif m < 1.0:
		m *= 10.0
		e -= 1
	if "%.2f" % m == "10.00":
		m = 1.0
		e += 1
	return "%.2fe%d" % [m, e]
