class_name FloatingText
extends Node2D
## Pooled floating "+18.1 KB" numbers. Many hits in one area get merged into one number per 0.25s.

const MAX: int = 32
const BUCKET: float = 110.0
const FLUSH: float = 0.25
const LIFE: float = 0.9

var _buckets: Dictionary = {}
var _flush_t: float = 0.0
var _pos: PackedVector2Array = PackedVector2Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _text: PackedStringArray = PackedStringArray()
var _next: int = 0
var _busy: float = 0.0


func _ready() -> void:
	_pos.resize(MAX)
	_life.resize(MAX)
	_text.resize(MAX)
	GameState.bytes_earned.connect(_on_earned)


func _on_earned(amount: float, world_pos: Vector2) -> void:
	if not GameState.show_damage_numbers:
		return
	var key := Vector2i(floori(world_pos.x / BUCKET), floori(world_pos.y / BUCKET))
	if _buckets.has(key):
		var e: Array = _buckets[key]
		e[0] = float(e[0]) + amount
		e[1] = Vector2(e[1]) + world_pos
		e[2] = float(e[2]) + 1.0
	else:
		_buckets[key] = [amount, world_pos, 1.0]


func _process(delta: float) -> void:
	_flush_t += delta
	if _flush_t >= FLUSH:
		_flush_t = 0.0
		for key in _buckets:
			var e: Array = _buckets[key]
			var sum: float = e[0]
			var p: Vector2 = Vector2(e[1]) / float(e[2])
			var i: int = _next
			_next = (_next + 1) % MAX
			_pos[i] = p
			_life[i] = LIFE
			_text[i] = "+" + NumFmt.fmt(sum)
			_busy = LIFE
		_buckets.clear()
	if _busy <= 0.0:
		return
	_busy -= delta
	for i in MAX:
		if _life[i] > 0.0:
			_life[i] -= delta
			_pos[i].y -= 55.0 * delta
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for i in MAX:
		var l: float = _life[i]
		if l <= 0.0:
			continue
		var a: float = clampf(l / 0.4, 0.0, 1.0)
		var p: Vector2 = _pos[i] + Vector2(-120, 0)
		draw_string_outline(font, p, _text[i], HORIZONTAL_ALIGNMENT_CENTER, 240, 30, 8, Color(Palette.BG_DEEP, a))
		draw_string(font, p, _text[i], HORIZONTAL_ALIGNMENT_CENTER, 240, 30, Color(Palette.MINT, a))
