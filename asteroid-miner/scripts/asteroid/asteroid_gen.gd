class_name AsteroidGen
extends RefCounted
## Deterministic asteroid generator: same number gives the same rock every time.

## `depth_out` is filled with 0..255 per cell (255 = deepest core), used for shading.
static func generate(n: int, depth_out: PackedByteArray) -> PackedByteArray:
	var cols: int = Balance.GRID_COLS
	var rows: int = Balance.GRID_ROWS
	var types := PackedByteArray()
	types.resize(cols * rows)
	depth_out.resize(cols * rows)
	depth_out.fill(0)

	var shape := FastNoiseLite.new()
	shape.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	shape.seed = n * 7919 + 1
	shape.frequency = 0.045
	var holes := FastNoiseLite.new()
	holes.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	holes.seed = n * 7919 + 2
	holes.frequency = 0.11
	var clusters := FastNoiseLite.new()
	clusters.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	clusters.seed = n * 7919 + 3
	clusters.frequency = 0.09

	var rng := RandomNumberGenerator.new()
	rng.seed = n * 104729 + 13

	var hx: float = cols * 0.5
	var hy: float = rows * 0.5
	for y in rows:
		for x in cols:
			var dx: float = (x + 0.5 - hx) / hx
			var dy: float = (y + 0.5 - hy) / hy
			var d: float = sqrt(dx * dx + dy * dy)
			var edge: float = d + shape.get_noise_2d(x, y) * Balance.ASTEROID_NOISE
			if edge > Balance.ASTEROID_RADIUS:
				continue
			if d < 0.7 and holes.get_noise_2d(x, y) > Balance.HOLE_THRESHOLD:
				continue
			var depth: float = clampf(1.0 - edge / Balance.ASTEROID_RADIUS, 0.0, 1.0)
			var in_cluster: bool = clusters.get_noise_2d(x, y) > 0.3
			depth_out[y * cols + x] = int(depth * 255.0)
			types[y * cols + x] = _pick(rng, depth, in_cluster)
	return types

static func _pick(rng: RandomNumberGenerator, depth: float, in_cluster: bool) -> int:
	var r: float = rng.randf()
	if depth > 0.75 and r < Balance.CHANCE_SYS:
		return BlockTypes.T.SYS
	r = rng.randf()
	if r < Balance.CHANCE_CORRUPT:
		return BlockTypes.T.CORRUPT
	if r < Balance.CHANCE_CORRUPT + Balance.CHANCE_ZIP:
		return BlockTypes.T.ZIP
	r = rng.randf()
	if depth > 0.45 and r < Balance.CHANCE_EXE:
		return BlockTypes.T.EXE
	r = rng.randf()
	var mp3_chance: float = Balance.CHANCE_MP3_CLUSTER if in_cluster else Balance.CHANCE_MP3_BASE
	if r < mp3_chance:
		return BlockTypes.T.MP3
	if depth > 0.12 and rng.randf() < Balance.CHANCE_JPG:
		return BlockTypes.T.JPG
	return BlockTypes.T.TXT
