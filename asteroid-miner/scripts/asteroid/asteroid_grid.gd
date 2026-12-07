class_name AsteroidGrid
extends Node2D
## The asteroid: per-cell HP and type arrays, rendered as ONE small Image scaled up.
## No node per block, no physics. Damage is done with maths on the grid.

signal block_broken(world_pos: Vector2, type: int, value: float)

var cols: int = Balance.GRID_COLS
var rows: int = Balance.GRID_ROWS
var cell_px: float = Balance.CELL_PX
var number: int = 1
var types: PackedByteArray = PackedByteArray()
var hp: PackedFloat32Array = PackedFloat32Array()
var _depth: PackedByteArray = PackedByteArray()
var total_blocks: int = 0
var broken_blocks: int = 0

const GREEN_RIM: Color = Color("#86FFC8")
const GREEN_CORE: Color = Color("#04271C")

var _base_hp: float = 5.0
var _base_value: float = 1.0
var _image: Image
var _texture: ImageTexture
var _sprite: Sprite2D
var _dirty: PackedInt32Array = PackedInt32Array()
var _dirty_flag: PackedByteArray = PackedByteArray()
var _stamp: PackedInt32Array = PackedInt32Array()
var _stamp_id: int = 0
var _corrupt_cells: PackedInt32Array = PackedInt32Array()
var _flicker_t: float = 0.0
var field: PackedByteArray = PackedByteArray()   # 1 = 'asteroid area' the ship may not enter (rock with small bays filled in)
var _hull_dirty: bool = true
var _hull_t: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	var count: int = cols * rows
	_image = Image.create(cols, rows, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.texture = _texture
	_sprite.scale = Vector2(cell_px, cell_px)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/rock.gdshader")
	mat.set_shader_parameter("cell_px", cell_px)
	_sprite.material = mat
	add_child(_sprite)
	_dirty_flag.resize(count)
	_stamp.resize(count)


func load_asteroid(n: int) -> void:
	number = n
	_base_hp = Balance.BLOCK_HP_BASE * pow(Balance.BLOCK_HP_GROWTH, n - 1)
	_base_value = Balance.BLOCK_VALUE_BASE * pow(Balance.BLOCK_VALUE_GROWTH, n - 1)
	types = AsteroidGen.generate(n, _depth)
	var count: int = cols * rows
	hp.resize(count)
	total_blocks = 0
	broken_blocks = 0
	_corrupt_cells.clear()
	_dirty.clear()
	_dirty_flag.fill(0)
	_image.fill(Color(0, 0, 0, 0))
	for i in count:
		var t: int = types[i]
		if t == 0:
			hp[i] = 0.0
			continue
		hp[i] = _cell_max_hp(t)
		total_blocks += 1
		if t == BlockTypes.T.CORRUPT:
			_corrupt_cells.append(i)
		_image.set_pixel(i % cols, _row(i), _cell_color(i))
	_texture.update(_image)


## Live texture of the asteroid (used by the mini map in the drive window).
func preview_texture() -> Texture2D:
	return _texture


func cleared_ratio() -> float:
	if total_blocks <= 0:
		return 1.0
	return float(broken_blocks) / float(total_blocks)


func remaining_blocks() -> int:
	return total_blocks - broken_blocks


## Rectangle the asteroid grid occupies, in world (canvas) coordinates.
func grid_rect() -> Rect2:
	return Rect2(global_position, Vector2(cols, rows) * _wpx())


## Damage every block whose centre is inside the circle. `amount` is per block.
func damage_area(center_world: Vector2, radius: float, amount: float) -> void:
	var c: Vector2 = to_local(center_world) / cell_px
	var r: float = radius / _wpx()
	var r2: float = r * r
	var x0: int = maxi(0, floori(c.x - r))
	var x1: int = mini(cols - 1, ceili(c.x + r))
	var y0: int = maxi(0, floori(c.y - r))
	var y1: int = mini(rows - 1, ceili(c.y + r))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx: float = x + 0.5 - c.x
			var dy: float = y + 0.5 - c.y
			if dx * dx + dy * dy <= r2:
				_damage_cell(y * cols + x, amount)


## Damage every block within half_width of the segment a to b (each block hit once).
func damage_line(a_world: Vector2, b_world: Vector2, half_width: float, amount: float) -> void:
	var s: float = _wpx()
	var a: Vector2 = to_local(a_world) / cell_px
	var b: Vector2 = to_local(b_world) / cell_px
	var hw: float = half_width / s
	var hw2: float = hw * hw
	var seg_len: float = a.distance_to(b)
	var steps: int = maxi(1, ceili(seg_len / 0.5))
	_stamp_id += 1
	for k in range(steps + 1):
		var p: Vector2 = a.lerp(b, float(k) / float(steps))
		var x0: int = maxi(0, floori(p.x - hw))
		var x1: int = mini(cols - 1, ceili(p.x + hw))
		var y0: int = maxi(0, floori(p.y - hw))
		var y1: int = mini(rows - 1, ceili(p.y + hw))
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var dx: float = x + 0.5 - p.x
				var dy: float = y + 0.5 - p.y
				if dx * dx + dy * dy > hw2:
					continue
				var idx: int = y * cols + x
				if _stamp[idx] == _stamp_id:
					continue
				_stamp[idx] = _stamp_id
				_damage_cell(idx, amount)


## How many solid blocks are inside the circle (used by the drill's auto-steering).
func count_blocks(center_world: Vector2, radius: float) -> int:
	var c: Vector2 = to_local(center_world) / cell_px
	var r: float = radius / _wpx()
	var r2: float = r * r
	var x0: int = maxi(0, floori(c.x - r))
	var x1: int = mini(cols - 1, ceili(c.x + r))
	var y0: int = maxi(0, floori(c.y - r))
	var y1: int = mini(rows - 1, ceili(c.y + r))
	var n: int = 0
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx: float = x + 0.5 - c.x
			var dy: float = y + 0.5 - c.y
			if dx * dx + dy * dy <= r2 and types[y * cols + x] != 0:
				n += 1
	return n


## World position of a random remaining block, or Vector2.INF if none left.
func random_solid_pos(rng: RandomNumberGenerator) -> Vector2:
	if remaining_blocks() <= 0:
		return Vector2.INF
	var count: int = cols * rows
	for k in 40:
		var i: int = rng.randi() % count
		if types[i] != 0:
			return _cell_world_center(i)
	var start: int = rng.randi() % count
	for k in count:
		var j: int = (start + k) % count
		if types[j] != 0:
			return _cell_world_center(j)
	return Vector2.INF


func _process(delta: float) -> void:
	_hull_t += delta
	if _hull_dirty and _hull_t >= Balance.HULL_REBUILD_SECONDS:
		rebuild_field()
	_flicker_t += delta
	if _flicker_t >= 0.12:
		_flicker_t = 0.0
		for i in _corrupt_cells:
			if types[i] == BlockTypes.T.CORRUPT:
				_mark_dirty(i)
	if _dirty.is_empty():
		return
	for i in _dirty:
		_image.set_pixel(i % cols, _row(i), _cell_color(i))
		_dirty_flag[i] = 0
	_dirty.clear()
	_texture.update(_image)


func _damage_cell(i: int, amount: float) -> void:
	if types[i] == 0:
		return
	hp[i] -= amount
	if hp[i] <= 0.0:
		_break(i)
	else:
		_mark_dirty(i)


func _break(i: int) -> void:
	var t: int = types[i]
	var value: float = _base_value * BlockTypes.VALUE_MULT[t]
	types[i] = 0
	hp[i] = 0.0
	broken_blocks += 1
	_hull_dirty = true
	_mark_dirty(i)
	block_broken.emit(_cell_world_center(i), t, value)


func _mark_dirty(i: int) -> void:
	if _dirty_flag[i] == 0:
		_dirty_flag[i] = 1
		_dirty.append(i)


func _cell_max_hp(t: int) -> float:
	return _base_hp * BlockTypes.HP_MULT[t]


func _cell_color(i: int) -> Color:
	var t: int = types[i]
	if t == 0:
		return Color(0, 0, 0, 0)
	var x: int = i % cols
	var y: int = _row(i)
	var base: Color = BlockTypes.COLORS[t]
	if t == BlockTypes.T.CORRUPT:
		base = BlockTypes.GLITCH_COLORS[_rng.randi() % BlockTypes.GLITCH_COLORS.size()]
	elif t == BlockTypes.T.ZIP:
		base = Color.WHITE if (x + y) % 4 < 2 else Color("#9A8FB8")
	var h: int = ((x * 73856093) ^ (y * 19349663)) & 255
	var d: float = float(_depth[i]) / 255.0
	var vary: float = 0.92 + float(h) / 255.0 * 0.16
	# Green gradient: bright mint rim fading to a deep green core, lit from the top.
	var g: Color = GREEN_RIM.lerp(GREEN_CORE, pow(d, 0.7))
	var light: float = 1.12 - 0.3 * float(y) / float(rows)
	g = Color(g.r * light, g.g * light, g.b * light, 1.0)
	var ore_shade: float = 0.6 + 0.4 * (1.0 - d)
	var ore: Color = Color(base.r * ore_shade, base.g * ore_shade, base.b * ore_shade, 1.0)
	var c: Color = g.lerp(ore, BlockTypes.TYPE_MIX[t])
	c = Color(minf(c.r * vary, 1.0), minf(c.g * vary, 1.0), minf(c.b * vary, 1.0), 1.0)
	var frac: float = clampf(hp[i] / _cell_max_hp(t), 0.0, 1.0)
	return c.lerp(Palette.BG_DEEP, (1.0 - frac) * 0.6)


func _cell_world_center(i: int) -> Vector2:
	return to_global(Vector2(i % cols + 0.5, _row(i) + 0.5) * cell_px)


func _wpx() -> float:
	return cell_px * global_scale.x


@warning_ignore("integer_division")
func _row(i: int) -> int:
	return i / cols


## Rebuild the off-limits "asteroid area": remaining blocks with narrow bays, craters and holes
## filled in (morphological closing with a square of radius CLOSE_RADIUS_CELLS).
func rebuild_field() -> void:
	_hull_dirty = false
	_hull_t = 0.0
	var k: int = Balance.CLOSE_RADIUS_CELLS
	var pw: int = cols + 2 * k
	var ph: int = rows + 2 * k
	var src := PackedByteArray()
	src.resize(pw * ph)
	for y in rows:
		for x in cols:
			if types[y * cols + x] != 0:
				src[(y + k) * pw + x + k] = 1
	var d: PackedByteArray = _dilate(_dilate(src, pw, ph, k, true), pw, ph, k, false)
	# erosion = dilation of the complement
	var inv := PackedByteArray()
	inv.resize(pw * ph)
	for i in pw * ph:
		inv[i] = 1 - d[i]
	var e2: PackedByteArray = _dilate(_dilate(inv, pw, ph, k, true), pw, ph, k, false)
	field.resize(cols * rows)
	for y in rows:
		for x in cols:
			var i: int = y * cols + x
			var pi: int = (y + k) * pw + x + k
			field[i] = 1 if (e2[pi] == 0 or types[i] != 0) else 0


## 1D dilation along one axis (two sweeps): out[i] = 1 if any src==1 within k cells on that axis.
func _dilate(src: PackedByteArray, pw: int, ph: int, k: int, horizontal: bool) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(pw * ph)
	var lines: int = ph if horizontal else pw
	var length: int = pw if horizontal else ph
	var step: int = 1 if horizontal else pw
	var fwd := PackedInt32Array()
	fwd.resize(length)
	for line in lines:
		var base: int = line * pw if horizontal else line
		var dist: int = 1000000
		for i in length:
			if src[base + i * step] == 1:
				dist = 0
			else:
				dist += 1
			fwd[i] = dist
		dist = 1000000
		for i in range(length - 1, -1, -1):
			if src[base + i * step] == 1:
				dist = 0
			else:
				dist += 1
			out[base + i * step] = 1 if mini(fwd[i], dist) <= k else 0
	return out


## Is p inside the off-limits area, or closer than `clearance` to it?
func in_field(p: Vector2, clearance: float) -> bool:
	if field.is_empty():
		return false
	var c: Vector2 = to_local(p) / cell_px
	var r: float = clearance / _wpx()
	var r2: float = r * r
	var x0: int = maxi(0, floori(c.x - r))
	var x1: int = mini(cols - 1, ceili(c.x + r))
	var y0: int = maxi(0, floori(c.y - r))
	var y1: int = mini(rows - 1, ceili(c.y + r))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if field[y * cols + x] == 1:
				var dx: float = x + 0.5 - c.x
				var dy: float = y + 0.5 - c.y
				if dx * dx + dy * dy <= r2:
					return true
	return false


## Direction pointing away from the nearest off-limits cell (for sliding along the edge).
func field_outward(p: Vector2) -> Vector2:
	if field.is_empty():
		return Vector2.ZERO
	var c: Vector2 = to_local(p) / cell_px
	var r: float = Balance.HULL_CLEARANCE * 1.6 / _wpx()
	var x0: int = maxi(0, floori(c.x - r))
	var x1: int = mini(cols - 1, ceili(c.x + r))
	var y0: int = maxi(0, floori(c.y - r))
	var y1: int = mini(rows - 1, ceili(c.y + r))
	var best: Vector2 = Vector2.ZERO
	var best_d: float = INF
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if field[y * cols + x] == 1:
				var dv := Vector2(c.x - (x + 0.5), c.y - (y + 0.5))
				var d2: float = dv.length_squared()
				if d2 < best_d:
					best_d = d2
					best = dv
	return best.normalized() if best_d < INF and best_d > 0.0001 else Vector2.ZERO
