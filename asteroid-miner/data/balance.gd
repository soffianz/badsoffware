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

# --- Layout (Phase 1) ---
const VIEW_W: float = 1080.0
const PANEL_RATIO: float = 0.4          # bottom UI panel share of screen height
const CELL_PX: float = 12.0             # 48 x 12 = 576 px wide, 72 x 12 = 864 px tall (space around it)

# --- Asteroid shape ---
const ASTEROID_RADIUS: float = 0.88     # of half-grid; 1.0 = touches grid edge
const ASTEROID_NOISE: float = 0.24      # lumpiness
const HOLE_THRESHOLD: float = 0.55      # higher = fewer holes

# --- Block spawn chances (per cell, after depth gating) ---
const CHANCE_JPG: float = 0.26
const CHANCE_MP3_BASE: float = 0.03
const CHANCE_MP3_CLUSTER: float = 0.55  # inside a cluster zone
const CHANCE_EXE: float = 0.07          # depth > 0.45
const CHANCE_SYS: float = 0.03          # depth > 0.75 (core only)
const CHANCE_ZIP: float = 0.012
const CHANCE_CORRUPT: float = 0.01

# --- Drill ---
const DRILL_RANGE: float = 120.0        # px, ring radius and beam length
const DRILL_SPEED: float = 240.0        # px/s
const DRAG_HOLD_SECONDS: float = 2.0
const DRILL_RETARGET_SECONDS: float = 2.5
const DRILL_SAMPLES: int = 14
const DRILL_BODY_RADIUS: float = 14.0   # ship collision radius, it cannot enter solid blocks
const DRILL_MIN_LOCAL_BLOCKS: int = 6   # fewer blocks than this in range = go find more
const STAR_COUNT: int = 70

# --- Cursor Beam ---
const CURSOR_BEAM_BASE_DPS: float = 3.0
const CURSOR_BEAM_ROT_SPEED: float = 2.0   # rad/s
const BEAM_HALF_WIDTH: float = 12.0        # px
# Phase 1 only: no economy yet, so crank damage to see the asteroid get eaten.
# Remove (set to 1.0) in Phase 2.
const PHASE1_TEST_DPS_MULT: float = 15.0

# --- Break particles ---
const FX_MAX_PARTICLES: int = 700
const FX_PER_BLOCK: int = 3
