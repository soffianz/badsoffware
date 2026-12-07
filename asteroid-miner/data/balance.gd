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
const CELL_PX: float = 43.2             # chunky zoomed-in blocks; the rock is bigger than the screen, camera follows the ship
const WORLD_MARGIN: float = 420.0       # open space around the rock the ship can fly in
const CAMERA_FOLLOW: float = 4.0
const SKILL_ROW_H: float = 116.0
const PANEL_RATIO_EXPANDED: float = 0.38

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
const DRILL_RANGE: float = 6.5 * CELL_PX   # ring radius and beam length
const DRILL_SPEED: float = 9.0 * CELL_PX   # px/s
const DRAG_HOLD_SECONDS: float = 2.0
const DRILL_RETARGET_SECONDS: float = 2.5
const DRILL_SAMPLES: int = 14
const DRILL_BODY_RADIUS: float = 24.0   # orb size (visual and collision)
const HULL_CLEARANCE: float = DRILL_BODY_RADIUS + 0.5 * CELL_PX   # how close the ship may get to the rock's outline
const HULL_REBUILD_SECONDS: float = 0.4
const CLOSE_RADIUS_CELLS: int = 9      # bays/craters narrower than ~2x this are part of the 'asteroid area' (off limits to the ship)
const DRILL_MIN_LOCAL_BLOCKS: int = 4   # fewer blocks than this in range = go find more
const STAR_COUNT: int = 220

# --- Economy ---
const ZIP_BONUS_SECONDS: float = 30.0     # .zip pays this many seconds of current income
const ZIP_MIN_BLOCKS: float = 10.0        # ...but never less than this many base blocks
const CORRUPT_BUFF_SECONDS: float = 10.0
const CORRUPT_INCOME_MULT: float = 2.0
const CURSOR_BEAM_LEVEL_COST: float = 10.0   # Cursor Beam is free at Lv.1, this is its upgrade cost base
const PHASE2_AUTO_NEXT: bool = true          # temporary: Phase 3 replaces this with the jump button

# --- Programs ---
# "DPS" = damage per second dealt to EACH block the program is touching.
# HIT_SCALE = how much of that DPS really lands on a typical block (coverage, overlap, uptime).
# These five numbers set the whole pace of the game. Tuned with a bot: drive 10 in about 15 min (bot), 25-40 min (human).
const CURSOR_BEAM_ROT_SPEED: float = 1.6   # rad/s
const BEAM_HALF_WIDTH: float = 0.55 * CELL_PX
const BEAM_HIT_SCALE: float = 2.8

const RING_ORBS: int = 3
const RING_RADIUS_FRAC: float = 0.62       # of drill range
const RING_SPEED: float = 2.6              # rad/s
const RING_ORB_RADIUS: float = 0.8 * CELL_PX
const RING_HIT_SCALE: float = 0.6

const BOOMERANG_COOLDOWN: float = 0.5
const BOOMERANG_DURATION: float = 1.7
const BOOMERANG_MAX_DIST: float = 8.0 * CELL_PX
const BOOMERANG_RADIUS: float = 1.2 * CELL_PX
const BOOMERANG_HIT_SCALE: float = 0.48

const POPUP_INTERVAL: float = 0.7
const POPUP_RADIUS: float = 1.8 * CELL_PX
const POPUP_MAX_DIST: float = 7.0 * CELL_PX
const POPUP_HIT_SCALE: float = 0.21         # each blast deals dps * interval * this

const NOVA_PERIOD: float = 4.0
const NOVA_RADIUS: float = 9.0 * CELL_PX
const NOVA_HIT_SCALE: float = 0.056          # each pulse deals dps * period * this

# --- Break particles ---
const FX_MAX_PARTICLES: int = 700
const FX_PER_BLOCK: int = 3

# --- Mystery box (tap it): random coins or a timed power-up ---
const MYSTERY_FIRST_SECONDS: float = 25.0
const MYSTERY_MIN_SECONDS: float = 50.0
const MYSTERY_MAX_SECONDS: float = 80.0
const MYSTERY_LIFE: float = 30.0
const MYSTERY_COIN_SECONDS: float = 60.0    # coins = this many seconds of income...
const MYSTERY_COIN_MIN_BLOCKS: float = 30.0 # ...but never less than this many base blocks
const POWERUP_SECONDS: float = 20.0
const POWERUP_DPS_MULT: float = 2.0
const POWERUP_INCOME_MULT: float = 2.0
const POWERUP_SPEED_MULT: float = 1.5
