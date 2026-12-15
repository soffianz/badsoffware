extends Node
## Game state, maths and saving. Autoload "Game". No UI code in here.
## State keys and save format match the HTML prototype, so a save code exported from
## the artifact can be imported here and the other way round.

signal cycle_fired(i: int, amt: float)
signal away_credited(res: Dictionary)
signal saved
signal toast_msg(msg: String)
signal zen_unlocked

const SAVE_VERSION: int = 2
const SAVE_PATH: String = "user://save.json"
const BAK_PATH: String = "user://backup.json"

var s: Dictionary = {}
var time_scale: float = 1.0
var started: bool = false        # true while the game screen is running
var frozen: bool = false         # true during the reboot animation
var loaded: bool = false
var last_json: String = ""
var last_backup_ms: float = 0.0
var save_acc: float = 0.0
var _lay: Dictionary = {}
var zen_armed_until: float = 0.0   # ms; the hold-on-core gesture arms window switching


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	s = new_state()


# ======================================================================
# State
# ======================================================================
func now_ms() -> float:
	return Time.get_unix_time_from_system() * 1000.0


func new_state() -> Dictionary:
	var n: int = Balance.MAX_ORBITS
	var lv: Array = []
	var p: Array = []
	var cyc: Array = []
	var a0: Array = []
	var df: Array = []
	for i in range(n):
		lv.append(0)
		p.append(0.0)
		cyc.append(0)
		a0.append(randf() * TAU)
		df.append(false)
	lv[0] = 1
	return {
		"version": SAVE_VERSION, "savedAt": 0.0, "lastSeen": 0.0,
		"bytes": 0.0, "shards": 0.0, "runBytes": 0.0, "lifetime": 0.0,
		"orbits": Balance.START_ORBITS,
		"lv": lv, "p": p, "cyc": cyc, "a0": a0,
		"mc": 0.0, "layN": 1,
		"upg": {"clock": 0, "thru": 0, "cache": 0, "yield": 0},
		"boost": {"burst": {"end": 0.0, "cd": 0.0}, "write": {"end": 0.0, "cd": 0.0}, "defrag": {"cd": 0.0},
			"surge": {"end": 0.0, "cd": 0.0}, "turbo": {"end": 0.0, "cd": 0.0}, "flush": {"cd": 0.0}},
		"fx": {"overclock": 0.0},
		"defrag": df,
		"rank": 100,
		"stats": {"reboots": 0, "cycles": 0, "playSec": 0.0, "created": now_ms(), "bestRun": 0.0},
		"settings": {"vol": 0.6, "haptics": true, "floaty": true, "glow": "high", "buy": 0, "spin": "alt"},
		"zenUnlocked": false, "rootCyclesThisRun": 0, "colourScheme": "default",
		"orbitBeepsOn": [true, true, true, true, true, true, true, true, true, true],
		"clockSettings": {"h24": true, "showSeconds": false},
		"windowMute": {"game": false, "clock": false},
		"activeWindow": "game",
		"undoSnapshot": null, "undoUsed": false, "undoWindowOpen": false
	}


# ======================================================================
# Maths
# ======================================================================
func cycle_time(i: int) -> float:
	return Balance.CYCLE_BASE * pow(Balance.CYCLE_GROWTH, i)


func base_pay(i: int) -> float:
	return Balance.PAY_BASE * pow(Balance.PAY_GROWTH, i)


func milestones(lv: int) -> int:
	return floori(float(lv) / float(Balance.MILESTONE_EVERY))


func boost_active(k: String) -> bool:
	return float(s.boost[k].end) > now_ms()


func overclock_active() -> bool:
	return float(s.fx.overclock) > now_ms()


func speed_mult(perm_only: bool) -> float:
	var m: float = 1.0 + Balance.UPG_CLOCK_PER_LEVEL * float(s.upg.clock)
	if not perm_only:
		if boost_active("burst"):
			m *= Balance.BURST_MULT
		if boost_active("turbo"):
			m *= Balance.TURBO_MULT
	return m


func out_mult(perm_only: bool) -> float:
	var m: float = 1.0 + Balance.UPG_THRU_PER_LEVEL * float(s.upg.thru)
	if not perm_only:
		if overclock_active():
			m *= Balance.SHOP_OVERCLOCK_MULT
		if boost_active("write"):
			m *= Balance.WRITE_MULT
		if boost_active("surge"):
			m *= Balance.SURGE_MULT
	return m * Balance.REBOOT_MULT


## Index of the outermost installed process.
func outer_idx() -> int:
	var k: int = 0
	for i in range(int(s.orbits)):
		if int(s.lv[i]) > 0:
			k = i
	return k


## Sync layout. The outermost installed orbit does 1 lap per master cycle, inner orbits do a
## strictly larger whole number of laps, so every orb is at 12 o'clock together at the end of
## each master cycle. Payout per cycle is scaled by (actual period / spec period) so income
## per second matches the spec formula exactly.
func lay() -> Dictionary:
	var big_n: int = outer_idx() + 1
	if not _lay.is_empty() and int(_lay.N) == big_n:
		return _lay
	var tn: float = cycle_time(big_n - 1)
	var m0: float = minf(tn, Balance.SYNC_MASTER_CAP)
	var f: float = m0 / tn
	var n: Array = []
	for j in range(Balance.MAX_ORBITS):
		n.append(1)
	for j in range(big_n - 2, -1, -1):
		var ideal: float = m0 / maxf(Balance.SYNC_MIN_LAP, cycle_time(j) * f)
		n[j] = maxi(int(n[j + 1]) + 1, roundi(ideal))
	_lay = {"N": big_n, "M0": m0, "n": n}
	return _lay


func payout(i: int, perm_only: bool = false) -> float:
	var lv: int = int(s.lv[i])
	if lv <= 0:
		return 0.0
	var l: Dictionary = lay()
	var ns: Array = l.n
	return base_pay(i) * float(lv) * pow(2.0, float(milestones(lv))) * out_mult(perm_only) * (float(l.M0) / float(ns[i])) / cycle_time(i)


func income_per_sec(perm_only: bool) -> float:
	var sp: float = speed_mult(perm_only)
	var l: Dictionary = lay()
	var ns: Array = l.n
	var total: float = 0.0
	for i in range(int(s.orbits)):
		if int(s.lv[i]) > 0:
			total += payout(i, perm_only) / ((float(l.M0) / float(ns[i])) / sp)
	return total


func earn(x: float) -> void:
	s["bytes"] = float(s.bytes) + x
	s["runBytes"] = float(s.runBytes) + x
	s["lifetime"] = float(s.lifetime) + x
	if float(s.runBytes) > float(s.stats.bestRun):
		s["stats"]["bestRun"] = float(s.runBytes)


func rank_for(lifetime: float) -> int:
	if lifetime <= Balance.RANK_BASE:
		return 100
	var steps: int = floori(log(lifetime / Balance.RANK_BASE) / log(Balance.RANK_STEP))
	return clampi(100 - steps, 1, 100)


# --- process levels
func level_cost(i: int, lv: int) -> float:
	var soft: int = Balance.LEVEL_SOFT_AT
	var e: float = float(mini(lv, soft)) * log(Balance.LEVEL_GROWTH) + float(maxi(0, lv - soft)) * log(Balance.LEVEL_GROWTH_LATE)
	return Processes.COSTS[i] * exp(e)


## Cost of buying the next k levels of process i.
func cost_for(i: int, k: int) -> float:
	var total: float = 0.0
	var lv: int = int(s.lv[i])
	for j in range(k):
		total += level_cost(i, lv + j)
	return total


func buy_process(i: int) -> bool:
	if frozen or i >= int(s.orbits):
		return false
	var cost: float = cost_for(i, 1)
	if cost > float(s.bytes):
		return false
	s["undoWindowOpen"] = false   # first orbit upgrade after a reboot closes the undo window
	s["bytes"] = float(s.bytes) - cost
	if int(s.lv[i]) == 0:
		s["a0"][i] = randf() * TAU
	s["lv"][i] = int(s.lv[i]) + 1
	return true


# --- permanent upgrades
func _soft_pow(early: float, late: float, lv: int) -> float:
	var soft: int = Balance.UPG_SOFT_AT
	return pow(early, float(mini(lv, soft))) * pow(late, float(maxi(0, lv - soft)))


func upg_cost(k: String) -> float:
	match k:
		"orbit":
			var c: float = Balance.UPG_ORBIT_BASE
			for j in range(1, int(s.orbits)):
				c *= maxf(Balance.UPG_ORBIT_STEP_MIN, Balance.UPG_ORBIT_GROWTH - Balance.UPG_ORBIT_EASE * float(j - 1))
			return ceilf(c)
		"clock":
			return ceilf(Balance.UPG_CLOCK_BASE * _soft_pow(Balance.UPG_CLOCK_GROWTH, Balance.UPG_CLOCK_LATE, int(s.upg.clock)))
		"thru":
			return ceilf(Balance.UPG_THRU_BASE * _soft_pow(Balance.UPG_THRU_GROWTH, Balance.UPG_THRU_LATE, int(s.upg.thru)))
		"yield":
			return ceilf(Balance.UPG_YIELD_BASE * _soft_pow(Balance.UPG_YIELD_GROWTH, Balance.UPG_YIELD_LATE, int(s.upg["yield"])))
		"cache":
			return ceilf(Balance.UPG_CACHE_BASE * _soft_pow(Balance.UPG_CACHE_GROWTH, Balance.UPG_CACHE_LATE, int(s.upg.cache)))
	return 1e300


func upg_maxed(k: String) -> bool:
	return k == "orbit" and int(s.orbits) >= Balance.MAX_ORBITS


func buy_upgrade(k: String) -> bool:
	if upg_maxed(k):
		return false
	var c: float = upg_cost(k)
	if float(s.shards) < c:
		return false
	s["shards"] = float(s.shards) - c
	s["undoWindowOpen"] = false
	if k == "orbit":
		s["orbits"] = int(s.orbits) + 1
	else:
		s["upg"][k] = int(s.upg[k]) + 1
	return true


func cache_cap_sec() -> float:
	return (Balance.UPG_CACHE_BASE_MIN + Balance.UPG_CACHE_PER_LEVEL_MIN * float(s.upg.cache)) * 60.0


# --- reboot
func reboot_base() -> int:
	return floori(sqrt(maxf(0.0, float(s.runBytes)) / Balance.REBOOT_DIVISOR))


func reboot_total() -> int:
	# continuous (no inner floor), so it agrees with bytes_for_shards() and never stalls
	return floori(sqrt(maxf(0.0, float(s.runBytes)) / Balance.REBOOT_DIVISOR) * Balance.REBOOT_MULT * yield_mult() + 0.000001)


## runBytes needed for the run to be worth `shards` shards in total.
func bytes_for_shards(shards: int) -> float:
	if shards <= 0:
		return 0.0
	var base: float = float(shards) / (Balance.REBOOT_MULT * yield_mult())
	return Balance.REBOOT_DIVISOR * base * base


## Run bytes still to earn before the next shard is added to a reboot.
func bytes_to_next_shard() -> float:
	var total: int = reboot_total()
	var nxt: int = total + 1
	# float rounding can leave floor() one short, so nudge until the target really pays out
	while floori(sqrt(bytes_for_shards(nxt) / Balance.REBOOT_DIVISOR) * Balance.REBOOT_MULT * yield_mult() + 0.000001) < nxt:
		nxt += 1
	return maxf(0.0, bytes_for_shards(nxt) - float(s.runBytes))


func next_shard_frac() -> float:
	var total: int = reboot_total()
	var lo: float = bytes_for_shards(total)
	var hi: float = bytes_for_shards(total + 1)
	if hi <= lo:
		return 0.0
	return clampf((float(s.runBytes) - lo) / (hi - lo), 0.0, 1.0)


func yield_mult() -> float:
	return 1.0 + Balance.UPG_YIELD_PER_LEVEL * float(s.upg["yield"])


func reboot_cycles() -> int:
	return int(s.cyc[int(s.orbits) - 1])


func reboot_unlocked() -> bool:
	return reboot_cycles() >= Balance.REBOOT_OUTER_CYCLES


func can_reboot() -> bool:
	return reboot_unlocked() and reboot_total() >= 1


func do_reboot() -> int:
	var gain: int = reboot_total()
	if not bool(s.undoUsed):
		var snap: Dictionary = s.duplicate(true)
		snap["undoSnapshot"] = null
		s["undoSnapshot"] = snap
		s["undoWindowOpen"] = true
	s["zenUnlocked"] = false
	s["rootCyclesThisRun"] = 0
	s["colourScheme"] = "default"
	s["shards"] = float(s.shards) + float(gain)
	s["bytes"] = 0.0
	s["runBytes"] = 0.0
	for i in range(Balance.MAX_ORBITS):
		s["lv"][i] = 0
		s["p"][i] = 0.0
		s["cyc"][i] = 0
		s["a0"][i] = randf() * TAU
		s["defrag"][i] = false
	s["lv"][0] = 1
	s["mc"] = 0.0
	s["layN"] = 1
	s["fx"]["overclock"] = 0.0
	s["stats"]["reboots"] = int(s.stats.reboots) + 1
	return gain


# --- undo reboot
## "none" (no reboot yet), "available", "closed" (window shut this run), "used"
func undo_status() -> String:
	if bool(s.undoUsed):
		return "used"
	if s.undoSnapshot == null:
		return "none"
	return "available" if bool(s.undoWindowOpen) else "closed"


func do_undo() -> bool:
	if undo_status() != "available":
		return false
	var snap: Dictionary = (s.undoSnapshot as Dictionary).duplicate(true)
	# preferences are not run state, so they stay as they are now
	for k in ["settings", "orbitBeepsOn", "clockSettings", "windowMute"]:
		snap[k] = s[k]
	snap["activeWindow"] = "game"
	snap["undoUsed"] = true
	snap["undoWindowOpen"] = false
	snap["undoSnapshot"] = null
	snap["lastSeen"] = now_ms()
	s = snap
	_lay = {}
	zen_armed_until = 0.0
	return true


# --- zen mode
func check_zen() -> bool:
	if bool(s.zenUnlocked):
		return false
	if int(s.rootCyclesThisRun) >= Balance.ZEN_ROOT_CYCLES and int(s.lv[Balance.MAX_ORBITS - 1]) > 0:
		force_zen()
		return true
	return false


func force_zen() -> void:
	s["zenUnlocked"] = true
	s["undoWindowOpen"] = false
	zen_unlocked.emit()


func window_muted(w: String) -> bool:
	return bool(s.zenUnlocked) and bool(s.windowMute[w])


## Colour scheme id actually in force (schemes only apply once Zen is unlocked).
func scheme_id() -> String:
	return String(s.colourScheme) if bool(s.zenUnlocked) else "default"


## Returns true if the palette changed (the UI then needs a rebuild).
func apply_scheme() -> bool:
	return Palette.apply(scheme_id())


# --- shop (returns a message on success, "" on failure)
func shop_buy(k: String) -> String:
	var shards_before: float = float(s.shards)
	var msg: String = _shop_buy(k)
	if msg != "" and float(s.shards) < shards_before:
		s["undoWindowOpen"] = false
	return msg


func _shop_buy(k: String) -> String:
	match k:
		"overclock":
			if float(s.shards) < Balance.SHOP_OVERCLOCK_COST:
				return ""
			s["shards"] = float(s.shards) - Balance.SHOP_OVERCLOCK_COST
			s["fx"]["overclock"] = maxf(now_ms(), float(s.fx.overclock)) + Balance.SHOP_OVERCLOCK_MIN * 60000.0
			return "Overclock on for %d min" % int(Balance.SHOP_OVERCLOCK_MIN)
		"timeskip":
			if float(s.shards) < Balance.SHOP_TIMESKIP_COST:
				return ""
			s["shards"] = float(s.shards) - Balance.SHOP_TIMESKIP_COST
			var gain: float = income_per_sec(false) * 3600.0 * Balance.SHOP_TIMESKIP_HOURS
			earn(gain)
			return "Time Skip: +" + Fmt.bytes(gain)
		"patch":
			if float(s.shards) < Balance.SHOP_PATCH_COST:
				return ""
			var best: int = -1
			for i in range(int(s.orbits)):
				if int(s.lv[i]) > 0 and (best < 0 or int(s.lv[i]) < int(s.lv[best])):
					best = i
			if best < 0:
				return ""
			s["shards"] = float(s.shards) - Balance.SHOP_PATCH_COST
			s["lv"][best] = int(s.lv[best]) + Balance.SHOP_PATCH_LEVELS
			return "%s +%d levels" % [Processes.NAMES[best], Balance.SHOP_PATCH_LEVELS]
	return ""


# --- boosts
func boost_cd_left(k: String) -> float:
	return maxf(0.0, (float(s.boost[k].cd) - now_ms()) / 1000.0)


func boost_on_left(k: String) -> float:
	if k == "defrag" or k == "flush":
		return 0.0
	return maxf(0.0, (float(s.boost[k].end) - now_ms()) / 1000.0)


func activate_boost(k: String) -> bool:
	if boost_cd_left(k) > 0.0:
		return false
	var n: float = now_ms()
	match k:
		"burst":
			s["boost"]["burst"]["cd"] = n + Balance.BURST_CD * 1000.0
			s["boost"]["burst"]["end"] = n + Balance.BURST_DUR * 1000.0
		"write":
			s["boost"]["write"]["cd"] = n + Balance.WRITE_CD * 1000.0
			s["boost"]["write"]["end"] = n + Balance.WRITE_DUR * 1000.0
		"defrag":
			s["boost"]["defrag"]["cd"] = n + Balance.DEFRAG_CD * 1000.0
			for i in range(int(s.orbits)):
				if int(s.lv[i]) > 0:
					s["defrag"][i] = true
		"surge":
			s["boost"]["surge"]["cd"] = n + Balance.SURGE_CD * 1000.0
			s["boost"]["surge"]["end"] = n + Balance.SURGE_DUR * 1000.0
		"turbo":
			s["boost"]["turbo"]["cd"] = n + Balance.TURBO_CD * 1000.0
			s["boost"]["turbo"]["end"] = n + Balance.TURBO_DUR * 1000.0
		"flush":
			s["boost"]["flush"]["cd"] = n + Balance.FLUSH_CD * 1000.0
			var gain: float = income_per_sec(true) * Balance.FLUSH_MINUTES * 60.0
			earn(gain)
			toast_msg.emit("Cache Flush: +" + Fmt.bytes(gain))
	return true


func any_defrag() -> bool:
	for v in s.defrag:
		if v:
			return true
	return false


# ======================================================================
# Simulation
# ======================================================================
func _process(delta: float) -> void:
	if not started or frozen:
		return
	if delta > 5.0:
		_credit_gap(delta)
		return
	sim_step(delta * time_scale)
	save_acc += delta
	if save_acc >= Balance.AUTOSAVE_SEC:
		save_acc = 0.0
		save_game()


func sim_step(dt: float) -> void:
	var l: Dictionary = lay()
	var big_n: int = int(l.N)
	if int(s.layN) != big_n:
		s["layN"] = big_n
		s["mc"] = 0.0   # layout changed: everyone back to the top together
	var ns: Array = l.n
	var prev: float = float(s.mc)
	var nxt: float = prev + dt * speed_mult(false) / float(l.M0)
	for i in range(big_n):
		if int(s.lv[i]) <= 0:
			continue
		var c: int = floori(float(ns[i]) * nxt) - floori(float(ns[i]) * prev)
		if c > 0:
			var pay: float = payout(i, false)
			var amt: float = pay * float(c)
			if s.defrag[i]:
				amt += pay * (Balance.DEFRAG_MULT - 1.0)
				s["defrag"][i] = false
			earn(amt)
			s["stats"]["cycles"] = int(s.stats.cycles) + c
			s["cyc"][i] = int(s.cyc[i]) + c
			if i == Balance.MAX_ORBITS - 1:
				s["rootCyclesThisRun"] = int(s.rootCyclesThisRun) + c
				check_zen()
			cycle_fired.emit(i, amt)
	s["mc"] = nxt - floorf(nxt)
	for i in range(big_n):
		var x: float = float(ns[i]) * float(s.mc)
		s["p"][i] = x - floorf(x)
	s["stats"]["playSec"] = float(s.stats.playSec) + dt


func credit_away(away_sec: float) -> Dictionary:
	var cap: float = cache_cap_sec()
	var used: float = minf(maxf(0.0, away_sec), cap)
	var gain: float = income_per_sec(true) * used * Balance.OFFLINE_RATE
	if gain > 0.0:
		earn(gain)
	var oi: int = int(s.orbits) - 1
	if int(s.lv[oi]) > 0:
		s["cyc"][oi] = int(s.cyc[oi]) + floori(used * speed_mult(true) / float(lay().M0))
	var zen_now: bool = false
	var ri: int = Balance.MAX_ORBITS - 1
	if int(s.lv[ri]) > 0 and not bool(s.zenUnlocked):
		var laps: int = floori(used * speed_mult(true) / float(lay().M0) * float((lay().n as Array)[ri]))
		s["rootCyclesThisRun"] = int(s.rootCyclesThisRun) + laps
		zen_now = check_zen()
	return {"away": away_sec, "cap": cap, "used": used, "gain": gain, "zen": zen_now}


func _credit_gap(gap_sec: float) -> void:
	var r: Dictionary = credit_away(gap_sec)
	s["lastSeen"] = now_ms()
	if gap_sec >= Balance.OFFLINE_WINDOW_AFTER_SEC and (float(r.gain) > 0.0 or bool(r.zen)):
		away_credited.emit(r)


## Called when the game screen opens: pays offline earnings since the save.
func begin_session() -> Dictionary:
	started = true
	save_acc = 0.0
	var now: float = now_ms()
	var res: Dictionary = {}
	var away: float = 0.0
	if float(s.lastSeen) > 0.0:
		away = (now - float(s.lastSeen)) / 1000.0
	if away > 5.0:
		res = credit_away(away)
		if away < Balance.OFFLINE_WINDOW_AFTER_SEC or (float(res.gain) <= 0.0 and not bool(res.zen)):
			res = {}
	s["lastSeen"] = now
	save_game()
	return res


func end_session() -> void:
	save_game()
	started = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if started:
			s["lastSeen"] = now_ms()
			save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		if started:
			var away: float = (now_ms() - float(s.lastSeen)) / 1000.0
			if away > 2.0:
				_credit_gap(away)
			s["lastSeen"] = now_ms()


# ======================================================================
# Saving
# ======================================================================
func _num(v: Variant, d: float) -> float:
	if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
		var f: float = float(v)
		if is_nan(f) or is_inf(f):
			return d
		return f
	return d


func serialize() -> String:
	s["savedAt"] = now_ms()
	s["lastSeen"] = s["savedAt"]
	s["rank"] = rank_for(float(s.lifetime))
	return JSON.stringify(s)


## Returns an empty Dictionary if the text is not a valid save.
func parse_save(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var o: Dictionary = parsed
	if not o.has("version"):
		return {}
	var st: Dictionary = new_state()
	var n: int = Balance.MAX_ORBITS
	st["savedAt"] = _num(o.get("savedAt"), 0.0)
	st["lastSeen"] = _num(o.get("lastSeen"), float(st.savedAt))
	st["bytes"] = maxf(0.0, _num(o.get("bytes"), 0.0))
	st["shards"] = maxf(0.0, _num(o.get("shards"), 0.0))
	st["runBytes"] = maxf(0.0, _num(o.get("runBytes"), float(st.bytes)))
	st["lifetime"] = maxf(float(st.runBytes), _num(o.get("lifetime"), 0.0))
	st["orbits"] = clampi(floori(_num(o.get("orbits"), 1.0)), 1, n)
	var lva: Array = o.get("lv", []) if typeof(o.get("lv")) == TYPE_ARRAY else []
	var pa: Array = o.get("p", []) if typeof(o.get("p")) == TYPE_ARRAY else []
	var ca: Array = o.get("cyc", []) if typeof(o.get("cyc")) == TYPE_ARRAY else []
	var aa: Array = o.get("a0", []) if typeof(o.get("a0")) == TYPE_ARRAY else []
	var da: Array = o.get("defrag", []) if typeof(o.get("defrag")) == TYPE_ARRAY else []
	for i in range(n):
		if i < lva.size():
			st["lv"][i] = maxi(0, floori(_num(lva[i], float(st.lv[i]))))
		if i < pa.size():
			st["p"][i] = clampf(_num(pa[i], 0.0), 0.0, 0.99999)
		if i < ca.size():
			st["cyc"][i] = maxi(0, floori(_num(ca[i], 0.0)))
		if i < aa.size():
			st["a0"][i] = _num(aa[i], float(st.a0[i]))
		if i < da.size():
			st["defrag"][i] = bool(da[i])
	if int(st.lv[0]) < 1:
		st["lv"][0] = 1
	st["mc"] = clampf(_num(o.get("mc"), 0.0), 0.0, 0.999999)
	st["layN"] = maxi(1, floori(_num(o.get("layN"), 1.0)))
	var up: Dictionary = o.get("upg", {}) if typeof(o.get("upg")) == TYPE_DICTIONARY else {}
	for k in ["clock", "thru", "cache", "yield"]:
		st["upg"][k] = maxi(0, floori(_num(up.get(k), 0.0)))
	var bo: Dictionary = o.get("boost", {}) if typeof(o.get("boost")) == TYPE_DICTIONARY else {}
	for k in ["burst", "write", "defrag", "surge", "turbo", "flush"]:
		var b: Dictionary = bo.get(k, {}) if typeof(bo.get(k)) == TYPE_DICTIONARY else {}
		st["boost"][k]["cd"] = _num(b.get("cd"), 0.0)
		if k != "defrag" and k != "flush":
			st["boost"][k]["end"] = _num(b.get("end"), 0.0)
	var fxd: Dictionary = o.get("fx", {}) if typeof(o.get("fx")) == TYPE_DICTIONARY else {}
	st["fx"]["overclock"] = _num(fxd.get("overclock"), 0.0)
	var sd: Dictionary = o.get("stats", {}) if typeof(o.get("stats")) == TYPE_DICTIONARY else {}
	st["stats"]["reboots"] = maxi(0, floori(_num(sd.get("reboots"), 0.0)))
	st["stats"]["cycles"] = maxi(0, floori(_num(sd.get("cycles"), 0.0)))
	st["stats"]["playSec"] = _num(sd.get("playSec"), 0.0)
	st["stats"]["created"] = _num(sd.get("created"), now_ms())
	st["stats"]["bestRun"] = _num(sd.get("bestRun"), 0.0)
	var se: Dictionary = o.get("settings", {}) if typeof(o.get("settings")) == TYPE_DICTIONARY else {}
	st["settings"]["vol"] = clampf(_num(se.get("vol"), 0.6), 0.0, 1.0)
	st["settings"]["haptics"] = se.get("haptics", true) != false
	st["settings"]["floaty"] = se.get("floaty", true) != false
	st["settings"]["glow"] = "low" if se.get("glow", "high") == "low" else "high"
	st["settings"]["spin"] = String(se.get("spin", "alt")) if String(se.get("spin", "alt")) in ["alt", "cw", "ccw"] else "alt"
	st["zenUnlocked"] = o.get("zenUnlocked", false) == true
	st["rootCyclesThisRun"] = maxi(0, floori(_num(o.get("rootCyclesThisRun"), 0.0)))
	var cs: String = String(o.get("colourScheme", "default"))
	st["colourScheme"] = cs if cs in Palette.IDS else "default"
	var ob: Array = o.get("orbitBeepsOn", []) if typeof(o.get("orbitBeepsOn")) == TYPE_ARRAY else []
	for i in range(n):
		if i < ob.size():
			st["orbitBeepsOn"][i] = ob[i] != false
	var cl: Dictionary = o.get("clockSettings", {}) if typeof(o.get("clockSettings")) == TYPE_DICTIONARY else {}
	st["clockSettings"]["h24"] = cl.get("h24", true) != false
	st["clockSettings"]["showSeconds"] = cl.get("showSeconds", false) == true
	var wm: Dictionary = o.get("windowMute", {}) if typeof(o.get("windowMute")) == TYPE_DICTIONARY else {}
	st["windowMute"]["game"] = wm.get("game", false) == true
	st["windowMute"]["clock"] = wm.get("clock", false) == true
	st["activeWindow"] = "clock" if o.get("activeWindow", "game") == "clock" and st.zenUnlocked else "game"
	st["undoUsed"] = o.get("undoUsed", false) == true
	st["undoWindowOpen"] = o.get("undoWindowOpen", false) == true and not st.undoUsed
	var snap_raw: Variant = o.get("undoSnapshot")
	if typeof(snap_raw) == TYPE_DICTIONARY and not st.undoUsed:
		var sub_st: Dictionary = parse_save(JSON.stringify(snap_raw))
		if not sub_st.is_empty():
			sub_st["undoSnapshot"] = null
			st["undoSnapshot"] = sub_st
	if st.undoSnapshot == null:
		st["undoWindowOpen"] = false
	st["rank"] = rank_for(float(st.lifetime))
	return st


func export_code() -> String:
	return "BSWDC1:" + Marshalls.utf8_to_base64(serialize())


func decode_code(code: String) -> String:
	var c: String = code.strip_edges().replace("\n", "").replace(" ", "").replace("\r", "")
	if c.begins_with("BSWDC1:"):
		c = c.substr(7)
	if c.is_empty():
		return ""
	return Marshalls.base64_to_utf8(c)


func _read(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


func _write(path: String, text: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()


## Loads the newest valid save (falls back to the backup, then to a fresh game).
func load_best() -> void:
	var main_txt: String = _read(SAVE_PATH)
	var bak_txt: String = _read(BAK_PATH)
	var best: Dictionary = parse_save(main_txt) if main_txt != "" else {}
	var used_backup: bool = false
	if best.is_empty() and bak_txt != "":
		best = parse_save(bak_txt)
		used_backup = not best.is_empty()
	if not best.is_empty():
		s = best
		last_json = bak_txt if used_backup else main_txt
		if used_backup:
			toast_msg.emit("Main save was damaged. Restored backup.")
	else:
		s = new_state()
		last_json = ""
		if main_txt != "" or bak_txt != "":
			toast_msg.emit("Save unreadable. Started fresh.")
	_lay = {}
	loaded = true
	apply_scheme()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func peek_summary() -> String:
	var txt: String = _read(SAVE_PATH)
	if txt == "":
		return ""
	var st: Dictionary = parse_save(txt)
	if st.is_empty():
		return ""
	return "Rank %d  ·  %d reboots  ·  %s shards" % [rank_for(float(st.lifetime)), int(st.stats.reboots), Fmt.short(float(st.shards))]


func save_game() -> void:
	if not started:
		return
	var json: String = serialize()
	var n: float = now_ms()
	if last_json != "" and n - last_backup_ms > 300000.0:
		last_backup_ms = n
		_write(BAK_PATH, last_json)
	last_json = json
	_write(SAVE_PATH, json)
	saved.emit()


func replace_state(st: Dictionary) -> void:
	s = st
	s["lastSeen"] = now_ms()
	_lay = {}
	apply_scheme()


func wipe_save() -> void:
	for p in [SAVE_PATH, BAK_PATH]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	last_json = ""
	s = new_state()
	_lay = {}
	loaded = true
	started = false
	apply_scheme()
