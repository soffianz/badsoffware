class_name BlockTypes
extends RefCounted
## File-type blocks. Index with the T enum.

enum T { NONE, TXT, JPG, MP3, EXE, SYS, ZIP, CORRUPT }

const NAMES: Array[String] = ["", ".txt", ".jpg", ".mp3", ".exe", ".sys", ".zip", "CORRUPT"]
const HP_MULT: Array[float] = [0.0, 1.0, 2.0, 4.0, 8.0, 20.0, 3.0, 5.0]
# .zip pays a lump sum (30s of income) in Phase 2, so its value mult is 0 here.
const VALUE_MULT: Array[float] = [0.0, 1.0, 2.5, 6.0, 15.0, 40.0, 0.0, 10.0]
const COLORS: Array[Color] = [
	Color(0, 0, 0, 0),
	Color("#CDBBF5"),   # txt: pale violet
	Color("#01CDFE"),   # jpg: cyan
	Color("#FF71CE"),   # mp3: pink
	Color("#05FFA1"),   # exe: mint
	Color("#FFFB96"),   # sys: yellow
	Color("#FFFFFF"),   # zip: white (striped)
	Color("#B967FF"),   # corrupt: base violet, flickers
]
const GLITCH_COLORS: Array[Color] = [
	Color("#FF71CE"), Color("#01CDFE"), Color("#05FFA1"), Color("#FFFFFF"), Color("#1A0B2E"), Color("#B967FF"),
]

# How much of the file-type colour shows through the green rock gradient (txt = pure gradient).
const TYPE_MIX: Array[float] = [0.0, 0.0, 0.55, 0.6, 0.85, 0.75, 0.9, 0.9]
