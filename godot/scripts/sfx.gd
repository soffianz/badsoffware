extends Node
## Autoload "Sfx". Tiny generated tones, so there are no audio files to ship.

const RATE: int = 22050

var streams: Dictionary = {}
var players: Array = []
var idx: int = 0
var last_tick_ms: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(6):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	streams["tick"] = _tone([660.0], 0.05, 0.35)
	streams["buy"] = _tone([520.0, 780.0], 0.12, 0.5)
	streams["deny"] = _tone([180.0, 140.0], 0.14, 0.45)
	streams["ui"] = _tone([440.0], 0.04, 0.3)
	streams["boost"] = _tone([440.0, 660.0, 990.0], 0.3, 0.5)
	streams["reboot"] = _tone([900.0, 600.0, 300.0, 150.0], 0.6, 0.6)
	streams["welcome"] = _tone([392.0, 523.0, 659.0], 0.4, 0.5)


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
	if name == "tick":
		var n: int = Time.get_ticks_msec()
		if n - last_tick_ms < 90:
			return
		last_tick_ms = n
	var p: AudioStreamPlayer = players[idx]
	idx = (idx + 1) % players.size()
	p.stream = streams[name]
	p.volume_db = linear_to_db(vol)
	p.play()


func buzz(ms: int) -> void:
	if bool(Game.s.settings.haptics):
		Input.vibrate_handheld(ms)
