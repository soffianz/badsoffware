extends Node
## Global game state: Bytes, Program levels, multipliers, income tracking.

signal bytes_changed
signal bytes_earned(amount: float, world_pos: Vector2)
signal programs_changed
signal buy_mode_changed
signal glitch_burst

enum BuyMode { X1, X10, MAX }

var bytes: float = 0.0
var total_bytes_earned: float = 0.0
var program_levels: Array[int] = [1, 0, 0, 0, 0]
var buy_mode: int = BuyMode.X1
var asteroid_number: int = 1
var best_asteroid: int = 1
var auto_jump: bool = false
var show_damage_numbers: bool = true
var shards: int = 0                 # Kernel Shards (Phase 6)

# Multipliers (later phases drive these)
var shard_mult: float = 1.0        # Reboot
var dps_skill_mult: float = 1.0    # Overclock
var income_skill_mult: float = 1.0 # Ctrl+A
var corrupt_left: float = 0.0      # CORRUPT block buff timer
var buff_dps_left: float = 0.0     # mystery box power-ups
var buff_income_left: float = 0.0
var buff_speed_left: float = 0.0

var _buckets: PackedFloat64Array = PackedFloat64Array()
var _bucket_idx: int = 0
var _bucket_t: float = 0.0


func _ready() -> void:
	_buckets.resize(60)


func _process(delta: float) -> void:
	if corrupt_left > 0.0:
		corrupt_left = maxf(0.0, corrupt_left - delta)
	buff_dps_left = maxf(0.0, buff_dps_left - delta)
	buff_income_left = maxf(0.0, buff_income_left - delta)
	buff_speed_left = maxf(0.0, buff_speed_left - delta)
	_bucket_t += delta
	while _bucket_t >= 1.0:
		_bucket_t -= 1.0
		_bucket_idx = (_bucket_idx + 1) % 60
		_buckets[_bucket_idx] = 0.0


func income_mult() -> float:
	var m: float = shard_mult * income_skill_mult
	if corrupt_left > 0.0:
		m *= Balance.CORRUPT_INCOME_MULT
	if buff_income_left > 0.0:
		m *= Balance.POWERUP_INCOME_MULT
	return m


func global_dps_mult() -> float:
	var m: float = shard_mult * dps_skill_mult
	if buff_dps_left > 0.0:
		m *= Balance.POWERUP_DPS_MULT
	return m


func speed_buff_mult() -> float:
	return Balance.POWERUP_SPEED_MULT if buff_speed_left > 0.0 else 1.0


func program_dps(i: int) -> float:
	return Programs.dps(i, program_levels[i]) * global_dps_mult()


## Add Bytes. `apply_mult` false for lump sums that already include multipliers (.zip).
func add_bytes(base_amount: float, world_pos: Vector2 = Vector2.ZERO, apply_mult: bool = true) -> void:
	var amount: float = base_amount * (income_mult() if apply_mult else 1.0)
	if amount <= 0.0:
		return
	bytes += amount
	total_bytes_earned += amount
	if apply_mult:
		_buckets[_bucket_idx] += amount   # lump sums (.zip) must not feed the income rate
	bytes_earned.emit(amount, world_pos)
	bytes_changed.emit()


## Average Bytes per second over the last `window` seconds.
func income_per_sec(window: int = 10) -> float:
	var sum: float = 0.0
	for k in window:
		sum += _buckets[(_bucket_idx - k + 60) % 60]
	var seconds: float = float(window - 1) + _bucket_t
	return sum / maxf(seconds, 0.25)


func zip_bonus() -> float:
	var floor_amt: float = Balance.BLOCK_VALUE_BASE * pow(Balance.BLOCK_VALUE_GROWTH, asteroid_number - 1) * Balance.ZIP_MIN_BLOCKS
	return maxf(income_per_sec(10) * Balance.ZIP_BONUS_SECONDS, floor_amt)


func start_corrupt_buff() -> void:
	corrupt_left = Balance.CORRUPT_BUFF_SECONDS
	glitch_burst.emit()


func set_buy_mode(m: int) -> void:
	buy_mode = m
	buy_mode_changed.emit()


## Is this program's window shown? Unlocked ones, plus only the NEXT locked one.
func program_visible(i: int) -> bool:
	return program_levels[i] > 0 or (i > 0 and program_levels[i - 1] > 0)


## What a purchase would do right now: {count, cost, can}.
func preview(i: int) -> Dictionary:
	var lvl: int = program_levels[i]
	var c0: float = Programs.level_cost(i, lvl)
	var n: int = 1
	if lvl > 0:
		if buy_mode == BuyMode.X10:
			n = 10
		elif buy_mode == BuyMode.MAX:
			n = _max_affordable(c0)
	n = maxi(n, 1)
	var cost: float = _sum_cost(c0, n)
	return {"count": n, "cost": cost, "can": bytes >= cost}


func buy(i: int) -> bool:
	var p: Dictionary = preview(i)
	if not p["can"]:
		return false
	var cost: float = p["cost"]
	var cnt: int = p["count"]
	bytes -= cost
	program_levels[i] += cnt
	programs_changed.emit()
	bytes_changed.emit()
	return true


func _sum_cost(c0: float, n: int) -> float:
	var r: float = Balance.LEVEL_COST_GROWTH
	return c0 * (pow(r, n) - 1.0) / (r - 1.0)


func _max_affordable(c0: float) -> int:
	var r: float = Balance.LEVEL_COST_GROWTH
	var n: int = maxi(0, floori(log(1.0 + bytes * (r - 1.0) / c0) / log(r)))
	n = mini(n, 10000)
	while n < 10000 and _sum_cost(c0, n + 1) <= bytes:
		n += 1
	while n > 0 and _sum_cost(c0, n) > bytes:
		n -= 1
	return n


## Mystery box reward: coins (Bytes for upgrades) or a timed power-up. Returns text to show.
func grant_mystery(world_pos: Vector2) -> String:
	var r: float = randf()
	if r < 0.4:
		var floor_amt: float = Balance.BLOCK_VALUE_BASE * pow(Balance.BLOCK_VALUE_GROWTH, asteroid_number - 1) * Balance.MYSTERY_COIN_MIN_BLOCKS
		var amt: float = maxf(income_per_sec(30) * Balance.MYSTERY_COIN_SECONDS, floor_amt)
		add_bytes(amt, world_pos, false)
		return "MYSTERY BOX: +%s" % NumFmt.fmt(amt)
	if r < 0.6:
		buff_dps_left = Balance.POWERUP_SECONDS
		return "POWER-UP: x%d DPS for %ds" % [int(Balance.POWERUP_DPS_MULT), int(Balance.POWERUP_SECONDS)]
	if r < 0.8:
		buff_income_left = Balance.POWERUP_SECONDS
		return "POWER-UP: x%d Bytes for %ds" % [int(Balance.POWERUP_INCOME_MULT), int(Balance.POWERUP_SECONDS)]
	buff_speed_left = Balance.POWERUP_SECONDS
	return "POWER-UP: ship speed x%.1f for %ds" % [Balance.POWERUP_SPEED_MULT, int(Balance.POWERUP_SECONDS)]
