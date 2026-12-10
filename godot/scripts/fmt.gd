class_name Fmt
extends RefCounted

const UNITS: Array[String] = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]
const SHORT: Array[String] = ["", "K", "M", "B", "T"]

static func _sci(v: float) -> String:
	var e: int = floori(log(v) / log(10.0))
	var m: float = v / pow(10.0, e)
	return "%.2f" % m + "e" + str(e)

static func bytes(v: float) -> String:
	if not (v > 0.0):
		return "0 B"
	if is_inf(v):
		return "inf B"
	if v >= 1e27:
		return _sci(v) + " B"
	var e: int = clampi(floori(log(v) / log(1000.0)), 0, 8)
	var x: float = v / pow(1000.0, e)
	if e < 8 and x >= 999.995:
		e += 1
		x /= 1000.0
	if e == 0:
		if x == floorf(x):
			return str(int(x)) + " B"
		return "%.2f B" % x
	return "%.2f %s" % [x, UNITS[e]]

static func short(v: float) -> String:
	if not (v > 0.0):
		return "0"
	if v < 1000.0:
		return str(int(floorf(v)))
	if v >= 1e15:
		return _sci(v)
	var e: int = clampi(floori(log(v) / log(1000.0)), 1, 4)
	var x: float = v / pow(1000.0, e)
	if e < 4 and x >= 999.995:
		e += 1
		x /= 1000.0
	return "%.2f%s" % [x, SHORT[e]]

static func clock(sec: float) -> String:
	var s: int = maxi(0, ceili(sec))
	var m: int = floori(s / 60.0)
	var r: int = s - m * 60
	return "%d:%02d" % [m, r]

static func dur(sec: float) -> String:
	var s: int = maxi(0, floori(sec))
	var h: int = floori(s / 3600.0)
	var m: int = floori((s % 3600) / 60.0)
	var r: int = s % 60
	if h > 0:
		return "%dh %02dm" % [h, m]
	if m > 0:
		return "%dm %02ds" % [m, r]
	return "%ds" % r
