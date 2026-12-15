class_name Palette
extends RefCounted
## Colours. Every static var is swapped at runtime by apply(), so UI is rebuilt after a change.

const IDS: Array[String] = ["default", "cyan", "violet", "amber", "rose", "html", "matrix", "ethereal", "ink"]
const LABELS: Dictionary = {
	"default": "Default", "cyan": "Mono Cyan", "violet": "Mono Violet", "amber": "Mono Amber", "rose": "Mono Rose",
	"html": "HTML", "matrix": "Matrix", "ethereal": "Ethereal", "ink": "Ink & Paper",
}

static var current: String = "default"
static var BG: Color = Color.html("#0A0C0B")
static var SKY: Color = Color.BLACK
static var GRID: Color = Color.html("#141917")
static var PANEL: Color = Color.html("#0F1312")
static var NAV: Color = Color(0.01, 0.045, 0.06, 0.96)
static var GREEN1: Color = Color.html("#00E58F")
static var GREEN2: Color = Color.html("#00A86B")
static var BLUE1: Color = Color.html("#4FB3FF")
static var BLUE2: Color = Color.html("#1F5BFF")
static var ORANGE1: Color = Color.html("#FFC15E")
static var ORANGE2: Color = Color.html("#FF6A1F")
static var TEXT: Color = Color.html("#E6F2EC")
static var MUTED: Color = Color.html("#7D8B85")
static var BAD: Color = Color.html("#FF4D5E")
static var LINE: Color = Color.html("#1F4435")
static var ACCENT: Color = Color.html("#19E6F5")
static var CORE_A: Color = Color(0.05, 0.62, 0.78)
static var CORE_B: Color = Color(0.25, 0.9, 1.0)
static var CORE_C: Color = Color(0.92, 1.0, 1.0)
static var GLOW: float = 1.0
static var LIGHT: bool = false
static var STARS: Array[Color] = [
	Color(0.10, 0.90, 0.96), Color(0.70, 0.30, 1.0), Color(1.0, 0.64, 0.10), Color(0.18, 0.55, 1.0), Color(1.0, 0.25, 0.82),
]

## One hue per orbit, inner to outer.
static var PROCS: Array[Color] = [
	Color.html("#19E6F5"), Color.html("#B44CFF"), Color.html("#FFA31A"), Color.html("#2F8CFF"), Color.html("#FF3FD0"),
	Color.html("#2CF59B"), Color.html("#FF5C5C"), Color.html("#C4F03A"), Color.html("#66D9FF"), Color.html("#7C7CFF")
]


static func _mono(h: float) -> Dictionary:
	var procs: Array[Color] = []
	for i in range(10):
		var u: float = float(i) / 9.0
		procs.append(Color.from_hsv(h + (u - 0.5) * 0.03, lerpf(0.95, 0.4, u), lerpf(0.62, 1.0, u)))
	var stars: Array[Color] = [Color.from_hsv(h, 0.7, 1.0), Color.from_hsv(h, 0.4, 1.0), Color.from_hsv(h, 0.9, 0.8), Color.from_hsv(h, 0.25, 1.0), Color.from_hsv(h, 0.6, 0.9)]
	return {
		"sky": Color.from_hsv(h, 0.5, 0.03), "panel": Color.from_hsv(h, 0.35, 0.07), "nav": Color(Color.from_hsv(h, 0.6, 0.07), 0.96),
		"text": Color.from_hsv(h, 0.08, 0.96), "muted": Color.from_hsv(h, 0.22, 0.55), "line": Color.from_hsv(h, 0.6, 0.32),
		"accent": Color.from_hsv(h, 0.8, 1.0), "g1": Color.from_hsv(h, 0.75, 1.0), "g2": Color.from_hsv(h, 0.9, 0.65),
		"b1": Color.from_hsv(h, 0.5, 1.0), "b2": Color.from_hsv(h, 0.9, 0.8), "o1": Color.from_hsv(h, 0.35, 1.0),
		"o2": Color.from_hsv(h, 1.0, 0.9), "bad": Color.from_hsv(h, 0.2, 0.6),
		"core_a": Color.from_hsv(h, 0.9, 0.6), "core_b": Color.from_hsv(h, 0.6, 1.0), "core_c": Color.from_hsv(h, 0.1, 1.0),
		"procs": procs, "stars": stars, "glow": 1.0, "light": false,
	}


static func _def(id: String) -> Dictionary:
	match id:
		"cyan":
			return _mono(0.5)
		"violet":
			return _mono(0.75)
		"amber":
			return _mono(0.1)
		"rose":
			return _mono(0.93)
		"html":
			var hp: Array[Color] = [
				Color.html("#0000EE"), Color.html("#800080"), Color.html("#CC6600"), Color.html("#006400"), Color.html("#CC0000"),
				Color.html("#008080"), Color.html("#000080"), Color.html("#808000"), Color.html("#551A8B"), Color.html("#333333")]
			var hs: Array[Color] = [Color.html("#9999CC"), Color.html("#CC99CC"), Color.html("#CCAA88"), Color.html("#99BB99"), Color.html("#CC9999")]
			return {
				"sky": Color.html("#F4F4F4"), "panel": Color.html("#FFFFFF"), "nav": Color(0.92, 0.92, 0.92, 0.98),
				"text": Color.html("#111111"), "muted": Color.html("#666666"), "line": Color.html("#999999"),
				"accent": Color.html("#0000EE"), "g1": Color.html("#0000EE"), "g2": Color.html("#000099"),
				"b1": Color.html("#0066CC"), "b2": Color.html("#003399"), "o1": Color.html("#B35900"),
				"o2": Color.html("#CC3300"), "bad": Color.html("#CC0000"),
				"core_a": Color.html("#0000EE"), "core_b": Color.html("#6666FF"), "core_c": Color.html("#FFFFFF"),
				"procs": hp, "stars": hs, "glow": 0.0, "light": true,
			}
		"matrix":
			var mp: Array[Color] = []
			for i in range(10):
				var u: float = float(i) / 9.0
				mp.append(Color.from_hsv(lerpf(0.34, 0.4, u), lerpf(0.95, 0.5, u), lerpf(0.6, 1.0, u)))
			var ms: Array[Color] = [Color(0.0, 1.0, 0.25), Color(0.4, 1.0, 0.5), Color(0.0, 0.7, 0.2), Color(0.7, 1.0, 0.8), Color(0.0, 0.5, 0.15)]
			return {
				"sky": Color.html("#000A02"), "panel": Color.html("#03120A"), "nav": Color(0.0, 0.06, 0.02, 0.96),
				"text": Color.html("#B8FFC8"), "muted": Color.html("#3E8F55"), "line": Color.html("#0F5A25"),
				"accent": Color.html("#00FF41"), "g1": Color.html("#00FF41"), "g2": Color.html("#008F11"),
				"b1": Color.html("#6BFF9A"), "b2": Color.html("#00B32C"), "o1": Color.html("#B8FF6B"),
				"o2": Color.html("#7DDB00"), "bad": Color.html("#FF5A5A"),
				"core_a": Color.html("#007A1C"), "core_b": Color.html("#00FF41"), "core_c": Color.html("#E6FFEA"),
				"procs": mp, "stars": ms, "glow": 1.0, "light": false,
			}
		"ethereal":
			var ep: Array[Color] = [
				Color.html("#BFA8FF"), Color.html("#A8D8FF"), Color.html("#FFC2E6"), Color.html("#B8F5D8"), Color.html("#FFD9B8"),
				Color.html("#D6C2FF"), Color.html("#9CC7FF"), Color.html("#F5B8D8"), Color.html("#A8F0E6"), Color.html("#E6D2FF")]
			var es: Array[Color] = [Color.html("#D9CCFF"), Color.html("#BFE3FF"), Color.html("#FFD6EE"), Color.html("#CFFAEA"), Color.html("#FFF0D6")]
			return {
				"sky": Color.html("#120E26"), "panel": Color.html("#1A1536"), "nav": Color(0.09, 0.07, 0.2, 0.94),
				"text": Color.html("#EDE8FF"), "muted": Color.html("#9A90C8"), "line": Color.html("#4A3F7F"),
				"accent": Color.html("#BFA8FF"), "g1": Color.html("#B8F5D8"), "g2": Color.html("#7FD9B5"),
				"b1": Color.html("#A8D8FF"), "b2": Color.html("#7FA8FF"), "o1": Color.html("#FFD9B8"),
				"o2": Color.html("#FFB3A0"), "bad": Color.html("#FF9DB0"),
				"core_a": Color.html("#8F7BE0"), "core_b": Color.html("#D2C4FF"), "core_c": Color.html("#FFFFFF"),
				"procs": ep, "stars": es, "glow": 0.8, "light": false,
			}
		"ink":
			var ip: Array[Color] = [
				Color.html("#14141A"), Color.html("#1F3A5F"), Color.html("#6B1E1E"), Color.html("#1F4D2B"), Color.html("#4A2A63"),
				Color.html("#5A4020"), Color.html("#22505A"), Color.html("#3A3A3A"), Color.html("#7A2E3E"), Color.html("#2A2A55")]
			var isr: Array[Color] = [Color.html("#8B8472"), Color.html("#A39C88"), Color.html("#7A7462"), Color.html("#B5AE9A"), Color.html("#6E6858")]
			return {
				"sky": Color.html("#F3EEDD"), "panel": Color.html("#ECE5D0"), "nav": Color(0.93, 0.9, 0.8, 0.98),
				"text": Color.html("#1A1A1A"), "muted": Color.html("#6B6552"), "line": Color.html("#3A3A3A"),
				"accent": Color.html("#1A1A1A"), "g1": Color.html("#1F4D2B"), "g2": Color.html("#2E6B40"),
				"b1": Color.html("#1F3A5F"), "b2": Color.html("#2A4F80"), "o1": Color.html("#7A4A10"),
				"o2": Color.html("#9A3A10"), "bad": Color.html("#8A1F1F"),
				"core_a": Color.html("#1A1A1A"), "core_b": Color.html("#3A3A3A"), "core_c": Color.html("#F3EEDD"),
				"procs": ip, "stars": isr, "glow": 0.0, "light": true,
			}
	# default
	return {
		"sky": Color.BLACK, "panel": Color.html("#0F1312"), "nav": Color(0.01, 0.045, 0.06, 0.96),
		"text": Color.html("#E6F2EC"), "muted": Color.html("#7D8B85"), "line": Color.html("#1F4435"),
		"accent": Color.html("#19E6F5"), "g1": Color.html("#00E58F"), "g2": Color.html("#00A86B"),
		"b1": Color.html("#4FB3FF"), "b2": Color.html("#1F5BFF"), "o1": Color.html("#FFC15E"),
		"o2": Color.html("#FF6A1F"), "bad": Color.html("#FF4D5E"),
		"core_a": Color(0.05, 0.62, 0.78), "core_b": Color(0.25, 0.9, 1.0), "core_c": Color(0.92, 1.0, 1.0),
		"procs": [
			Color.html("#19E6F5"), Color.html("#B44CFF"), Color.html("#FFA31A"), Color.html("#2F8CFF"), Color.html("#FF3FD0"),
			Color.html("#2CF59B"), Color.html("#FF5C5C"), Color.html("#C4F03A"), Color.html("#66D9FF"), Color.html("#7C7CFF")],
		"stars": [Color(0.10, 0.90, 0.96), Color(0.70, 0.30, 1.0), Color(1.0, 0.64, 0.10), Color(0.18, 0.55, 1.0), Color(1.0, 0.25, 0.82)],
		"glow": 1.0, "light": false,
	}


## Four swatch colours for the picker: background, accent, two orbit colours.
static func preview(id: String) -> Array[Color]:
	var d: Dictionary = _def(id)
	var pr: Array = d["procs"]
	var out: Array[Color] = []
	out.append(d["sky"] as Color)
	out.append(d["accent"] as Color)
	out.append(pr[1] as Color)
	out.append(pr[4] as Color)
	return out


## Returns true if the scheme actually changed.
static func apply(id: String) -> bool:
	if id == current:
		return false
	var d: Dictionary = _def(id)
	current = id
	SKY = d["sky"]
	BG = SKY
	PANEL = d["panel"]
	NAV = d["nav"]
	GRID = d["line"]
	TEXT = d["text"]
	MUTED = d["muted"]
	LINE = d["line"]
	ACCENT = d["accent"]
	GREEN1 = d["g1"]
	GREEN2 = d["g2"]
	BLUE1 = d["b1"]
	BLUE2 = d["b2"]
	ORANGE1 = d["o1"]
	ORANGE2 = d["o2"]
	BAD = d["bad"]
	CORE_A = d["core_a"]
	CORE_B = d["core_b"]
	CORE_C = d["core_c"]
	GLOW = float(d["glow"])
	LIGHT = bool(d["light"])
	var pr: Array = d["procs"]
	var ps: Array[Color] = []
	for c in pr:
		ps.append(c as Color)
	PROCS = ps
	var sr: Array = d["stars"]
	var ss: Array[Color] = []
	for c2 in sr:
		ss.append(c2 as Color)
	STARS = ss
	return true
