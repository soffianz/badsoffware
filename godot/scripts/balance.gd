class_name Balance
extends RefCounted
## All tunable numbers live here (mirrors BALANCE in the HTML prototype).

const MAX_ORBITS: int = 10
const START_ORBITS: int = 1

const CYCLE_BASE: float = 2.0        # T(n) = CYCLE_BASE * CYCLE_GROWTH^(n-1) seconds
const CYCLE_GROWTH: float = 1.55
const PAY_BASE: float = 1.0          # P(n) = PAY_BASE * PAY_GROWTH^(n-1) Bytes
const PAY_GROWTH: float = 5.5
const LEVEL_GROWTH: float = 1.12     # level cost = unlock cost * growth^level
const LEVEL_SOFT_AT: int = 35        # past this level the growth eases to LEVEL_GROWTH_LATE
const LEVEL_GROWTH_LATE: float = 1.095
const MILESTONE_EVERY: int = 25      # every N levels doubles payout
const PIPS_PER_TIER: int = 5

# Upgrades (Kernel Shards)
const UPG_ORBIT_BASE: float = 5.0
const UPG_ORBIT_GROWTH: float = 2.2      # first step; each later step eases down by UPG_ORBIT_EASE
const UPG_ORBIT_EASE: float = 0.07
const UPG_ORBIT_STEP_MIN: float = 1.7
const UPG_SOFT_AT: int = 10              # past this upgrade level the growth eases (the *_LATE values)
const UPG_CLOCK_BASE: float = 3.0
const UPG_CLOCK_GROWTH: float = 1.6
const UPG_CLOCK_LATE: float = 1.45
const UPG_CLOCK_PER_LEVEL: float = 0.10
const UPG_THRU_BASE: float = 2.0
const UPG_THRU_GROWTH: float = 1.55
const UPG_THRU_LATE: float = 1.42
const UPG_THRU_PER_LEVEL: float = 0.30
const UPG_CACHE_BASE: float = 1.0
const UPG_CACHE_GROWTH: float = 1.45
const UPG_CACHE_LATE: float = 1.34
const UPG_CACHE_BASE_MIN: float = 120.0
const UPG_CACHE_PER_LEVEL_MIN: float = 15.0

const UPG_YIELD_BASE: float = 4.0
const UPG_YIELD_GROWTH: float = 1.7
const UPG_YIELD_LATE: float = 1.55
const UPG_YIELD_PER_LEVEL: float = 0.25   # +25% shards per reboot, per level

# Reboot
const REBOOT_DIVISOR: float = 2500.0   # floor(sqrt(runBytes / divisor)) * mult
const REBOOT_MULT: float = 1.0
const REBOOT_OUTER_CYCLES: int = 3     # outermost open orbit must complete this many cycles

# Offline
const OFFLINE_WINDOW_AFTER_SEC: float = 60.0
const OFFLINE_RATE: float = 1.0

# Shop
const SHOP_OVERCLOCK_COST: float = 20.0
const SHOP_OVERCLOCK_MIN: float = 15.0
const SHOP_OVERCLOCK_MULT: float = 2.0
const SHOP_TIMESKIP_COST: float = 60.0
const SHOP_TIMESKIP_HOURS: float = 1.0
const SHOP_PATCH_COST: float = 25.0
const SHOP_PATCH_LEVELS: int = 10

# Boosts
const BURST_DUR: float = 30.0
const BURST_CD: float = 300.0
const BURST_MULT: float = 2.0
const WRITE_DUR: float = 60.0
const WRITE_CD: float = 600.0
const WRITE_MULT: float = 2.0
const DEFRAG_CD: float = 1200.0
const DEFRAG_MULT: float = 10.0
const SURGE_DUR: float = 10.0
const SURGE_CD: float = 900.0
const SURGE_MULT: float = 5.0
const TURBO_DUR: float = 20.0
const TURBO_CD: float = 1200.0
const TURBO_MULT: float = 3.0
const FLUSH_CD: float = 600.0
const FLUSH_MINUTES: float = 5.0

# Rank flavour stat
const RANK_BASE: float = 10.0
const RANK_STEP: float = 2.5

# Layout of the system view
const ORBIT_INNER: float = 0.10
const ORBIT_OUTER: float = 0.36
const ORBIT_FIT: float = 0.82

# Orbit sync: outer lap never slower than SYNC_MASTER_CAP, inner laps never faster than SYNC_MIN_LAP
const SYNC_MASTER_CAP: float = 48.0
const SYNC_MIN_LAP: float = 1.0

# Zen mode
const ZEN_ROOT_CYCLES: int = 10
const ZEN_HOLD_SEC: float = 2.0
const ZEN_ARM_SEC: float = 3.0
const COLLAPSE_SEC: float = 0.36
const EXT_SLIDE_SEC: float = 0.25
const EXT_MAX_FRAC: float = 0.60
const COVER_AUTO_CLOSE_SEC: float = 5.0

const AUTOSAVE_SEC: float = 30.0
const FLOAT_MERGE_SEC: float = 0.5
const MAX_FLOATERS: int = 48
const REBOOT_ANIM_SEC: float = 1.5

const DEBUG_BYTES: float = 1e6
const DEBUG_SHARDS: float = 100.0
const DEBUG_TIME_SCALE: float = 10.0
