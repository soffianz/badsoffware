class_name Programs
extends RefCounted
## Program definitions as data. Index = program id everywhere.

const COUNT: int = 5
const NAMES: Array[String] = ["Cursor Beam", "Loading Ring", "Ctrl+Z Boomerang", "Popup Barrage", "Blue Screen Nova"]
const UNLOCK_COST: Array[float] = [0.0, 150.0, 2000.0, 40000.0, 900000.0]
const BASE_DPS: Array[float] = [3.0, 15.0, 70.0, 400.0, 2500.0]
const COLORS: Array[Color] = [
	Color("#FF71CE"), Color("#05FFA1"), Color("#FFFB96"), Color("#FF6B6B"), Color("#3A5BFF"),
]


## Cost of the NEXT level for a program currently at `level` (level 0 = unlock cost).
static func level_cost(i: int, level: int) -> float:
	var base: float = UNLOCK_COST[i]
	if i == 0:
		base = Balance.CURSOR_BEAM_LEVEL_COST
	return base * pow(Balance.LEVEL_COST_GROWTH, level)


static func milestone_mult(level: int) -> float:
	return pow(2.0, floori(level / float(Balance.MILESTONE_EVERY)))


static func dps(i: int, level: int) -> float:
	if level <= 0:
		return 0.0
	return BASE_DPS[i] * level * milestone_mult(level)


## Pips filled toward the next x2 (5 pips, one per 5 levels).
@warning_ignore("integer_division")
static func pips(level: int) -> int:
	return (level % Balance.MILESTONE_EVERY) / (Balance.MILESTONE_EVERY / 5)
