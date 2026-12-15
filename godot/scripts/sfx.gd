extends Node
## Autoload "Sfx". Tiny generated tones, so there are no audio files to ship.

const RATE: int = 22050

var streams: Dictionary = {}
var players: Array = []
var idx: int = 0
var last_tick_ms: Array = []

# A major pentatonic over two octaves, outer orbit = lowest note, inner orbit = highest.
const SCALE_STEPS: Array = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(6):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	streams["tick"] = _tone([660.0], 0.05, 0.35)
	for i in range(Balance.MAX_ORBITS):
		var semis: int = int(SCALE_STEPS[Balance.MAX_ORBITS - 1 - i])
		var f: float = 220.0 * pow(2.0, float(semis) / 12.0)
		streams["orbit%d" % i] = _tone([f], 0.06 + 0.012 * float(i), 0.33)
		last_tick_ms.append(0)
	streams["buy"] = _tone([520.0, 780.0], 0.12, 0.5)
	streams["deny"] = _tone([180.0, 140.0], 0.14, 0.45)
	streams["ui"] = _tone([440.0], 0.04, 0.3)
	streams["boost"] = _tone([440.0, 660.0, 990.0], 0.3, 0.5)
	streams["reboot"] = _tone([900.0, 600.0, 300.0, 150.0], 0.6, 0.6)
	streams["welcome"] = _tone([392.0, 523.0, 659.0], 0.4, 0.5)
	streams["click"] = _tone([1200.0, 700.0], 0.05, 0.4)
	streams["zen"] = _tone([523.0, 659.0, 784.0, 1047.0], 0.7, 0.45)


func _tone(freqs: Array, dur: float, vol: float) -> AudioStreamWAV:
	var n: int = int(float(RATE) * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(n * 2)
	var seg: int = maxi(1, n / freqs.size())
	var phase: float = 0.0
	for i in range(n):
		var k: int = mini(i / seg, freqs.size() - 1)
		var f: float = float(freqs[k])
		phase += TAU * f / float(RATE)
		var t: float = float(i) / float(n)
		var env: float = (1.0 - t) * minf(1.0, float(i) / 120.0)
		var smp: float = sin(phase) * env * vol
		data.encode_s16(i * 2, int(clampf(smp, -1.0, 1.0) * 32767.0))
	var w: AudioStreamWAV = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


func play(name: String) -> void:
	var vol: float = float(Game.s.settings.vol)
	if vol <= 0.01 or not streams.has(name):
		return
	var p: AudioStreamPlayer = players[idx]
	idx = (idx + 1) % players.size()
	p.stream = streams[name]
	p.volume_db = linear_to_db(vol)
	p.play()


func play_orbit(i: int) -> void:
	var n: int = Time.get_ticks_msec()
	if i < 0 or i >= last_tick_ms.size() or n - int(last_tick_ms[i]) < 90:
		return
	if not bool(Game.s.orbitBeepsOn[i]):
		return
	last_tick_ms[i] = n
	play("orbit%d" % i)


func buzz(ms: int) -> void:
	if bool(Game.s.settings.haptics):
		Input.vibrate_handheld(ms)
