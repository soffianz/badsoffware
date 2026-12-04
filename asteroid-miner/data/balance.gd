class_name Balance
extends RefCounted
## All tunable numbers live here. Phase 0 only has the basics; later phases add more.

const GRID_COLS: int = 48
const GRID_ROWS: int = 72
const CLEAR_THRESHOLD: float = 0.85

const BLOCK_HP_BASE: float = 5.0
const BLOCK_HP_GROWTH: float = 1.55
const BLOCK_VALUE_BASE: float = 1.0
const BLOCK_VALUE_GROWTH: float = 1.42

const LEVEL_COST_GROWTH: float = 1.15
const MILESTONE_EVERY: int = 25

const AUTOSAVE_SECONDS: float = 30.0
const OFFLINE_CAP_HOURS: float = 8.0
const OFFLINE_RATE: float = 0.5
