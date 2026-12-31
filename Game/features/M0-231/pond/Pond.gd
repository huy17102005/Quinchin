extends Node2D

const PERIOD := 12.0
const SIZE := Vector2i(320, 96)
const PADS := [
	Vector3i(42, 47, 6), Vector3i(60, 51, 10), Vector3i(79, 47, 7),
	Vector3i(49, 58, 8), Vector3i(71, 60, 5), Vector3i(95, 55, 4),
	Vector3i(228, 69, 7), Vector3i(249, 65, 10), Vector3i(268, 61, 6),
	Vector3i(239, 76, 6), Vector3i(259, 73, 8), Vector3i(281, 56, 4),
	Vector3i(198, 25, 5), Vector3i(210, 27, 6), Vector3i(219, 24, 3)
]
const BLOOM := [
	".....p.....", "..p..wp.p..", "..wp.wwpw..", "p.wwpwwwp.p",
	"pwppwyypwwp", ".pwwyyywwp.", "...ppppp..."
]
const RINGS := [Vector2i(110, 38), Vector2i(204, 56), Vector2i(145, 75), Vector2i(271, 36)]

@export var seed_value: int = 231:
	set(value):
		seed_value = value
		if is_node_ready():
			_prepare()
			set_time(_seconds)

var _seconds := 0.0
var _water := Image.create(320, 96, false, Image.FORMAT_RGBA8)
var _frame := Image.create(320, 96, false, Image.FORMAT_RGBA8)
var _texture: ImageTexture
var _lights: Array[Vector3] = []


func _ready() -> void:
	_prepare()
	set_time(_seconds)


func _process(delta: float) -> void:
	set_time(_seconds + delta)


func set_time(seconds: float) -> void:
	_seconds = fposmod(seconds, PERIOD)
	if not is_inside_tree():
		return
	# Normalize only the sampled time. Keep the autoplay clock at full precision.
	# Otherwise t and t + PERIOD can round to opposite sides of a pixel boundary.
	var sample_time := fposmod(roundf(_seconds * 1000000.0) / 1000000.0, PERIOD)
	var phase := TAU * sample_time / PERIOD
	_frame.blit_rect(_water, Rect2i(Vector2i.ZERO, SIZE), Vector2i.ZERO)
	# Distort only the interior so the silhouette never slides against the bank.
	for y in range(16, 43):
		var shift := roundi(1.6 * sin(phase * 2 + y * 0.62) + sin(phase + y * 1.7))
		var margin := 80 - y
		_frame.blit_rect(_water, Rect2i(margin + shift, y, 320 - 2 * margin, 1), Vector2i(margin, y))
	for i in RINGS.size():
		var age := fposmod(sample_time - 2.9 * i, PERIOD)
		for lag in [0.0, 0.72]:
			var u: float = (age - lag) / 3.6
			if u > 0.0 and u < 1.0:
				_ring(RINGS[i], u)
	for light in _lights:
		var glow := pow(0.5 + 0.5 * sin(phase * 2 + light.z), 3)
		var x := roundi(light.x + 2.0 * sin(phase + light.y))
		var y := int(light.y)
		var length := roundi(glow * 4)
		for dx in range(-length, length + 1):
			_tint(x + dx, y, glow * (1.0 - 0.12 * abs(dx)))
		if glow > 0.75:
			for dy in [-1, 1]:
				_tint(x, y + dy, (glow - 0.75) * 3)
	for pad in PADS:
		_leaf(pad, phase)
	if _texture == null:
		_texture = ImageTexture.create_from_image(_frame)
	else:
		_texture.update(_frame)
	queue_redraw()


func _draw() -> void:
	if _texture:
		draw_texture(_texture, Vector2.ZERO)


func _prepare() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_water.fill(Color.TRANSPARENT)
	_lights.clear()
	for x in SIZE.x:
		var d := (x - 159.5) / 157.0
		if absf(d) >= 1.0:
			continue
		var depth := sqrt(1.0 - d * d)
		var top := roundi(48 - 43 * depth + 2 * sin(x * 0.07) + sin(x * 0.24))
		var bottom := roundi(48 + 44 * depth + 2 * sin(x * 0.09) + sin(x * 0.27))
		var canopy := 12 + 14 * absf(d) + 6 * sin(x * 0.08) + 3 * sin(x * 0.31)
		for y in range(top, bottom):
			var edge := mini(y - top, bottom - y - 1)
			var stripe := sin(y * 1.8 + x * 0.08) + sin(y * 0.57 - x * 0.03)
			var sun := exp(-pow((x - 153 + 7 * stripe) / 57.0, 2))
			var c := Color("349798").lerp(Color("82d6bd"), 0.45 + stripe * 0.055 + sun * 0.28)
			c = c.lerp(Color("ffe39a"), sun * 0.43 * (1 - y / 116.0))
			if y - top < canopy + stripe * 2:
				c = c.lerp(Color("265f65"), 0.48 + stripe * 0.09)
				if y - top < canopy * 0.56 + stripe:
					c = c.lerp(Color("285754"), 0.5)
			if edge < 4:
				c = c.lerp(Color("205c60"), 0.75 - edge * 0.16)
			if edge == 1 and stripe > 0.3:
				c = Color("b4d78b")
			_water.set_pixel(x, y, c)
	for i in 210:
		var x := rng.randi_range(8, 306)
		var y := rng.randi_range(9, 88)
		var tint := Color("fff8bf") if i % 3 else Color("175966")
		for dx in rng.randi_range(2, 12):
			var c := _water.get_pixel(x + dx, y)
			if c.a > 0:
				_water.set_pixel(x + dx, y, c.lerp(tint, 0.18))
	for center in [Vector2(150, 23), Vector2(172, 43), Vector2(133, 57), Vector2(100, 67), Vector2(234, 39)]:
		for i in 8:
			_lights.append(Vector3(center.x + rng.randi_range(-18, 18),
				center.y + rng.randi_range(-6, 6), rng.randf_range(0, TAU)))


func _tint(x: int, y: int, amount: float) -> void:
	var c := _frame.get_pixel(x, y)
	if c.a > 0:
		_frame.set_pixel(x, y, c.lerp(Color("fffacb"), amount))


func _ring(center: Vector2i, u: float) -> void:
	var radius := 3.0 + 16.0 * u
	for dx in range(-floori(radius), floori(radius) + 1):
		var dy := roundi(0.3 * sqrt(radius * radius - dx * dx))
		var opacity := sin(PI * u) * (0.47 + 0.23 * cos(dx * 0.5))
		_tint(center.x + dx, center.y + dy, opacity)
		if dy > 0:
			_tint(center.x + dx, center.y - dy, opacity * 0.7)


func _leaf(pad: Vector3i, phase: float) -> void:
	var x := pad.x + roundi(0.8 * sin(phase + pad.y * 0.11))
	var y := pad.y + roundi(0.6 * sin(phase * 2 + pad.x * 0.07))
	var r := pad.z
	var h := roundi(r * 0.43)
	for dy in range(-h, h + 1):
		var w := roundi(r * sqrt(1.0 - pow(dy / (h + 0.3), 2)))
		for dx in range(-w, w + 1):
			if dx > 0 and dy >= 0 and dy * 4 < dx:
				continue
			var c := Color("73ae57") if dy < 1 else Color("468558")
			if dy == -h or dx == -w:
				c = Color("d6df77")
			elif dy == 0 and dx <= 0:
				c = Color("a4cf60")
			_frame.set_pixel(x + dx, y + dy + 2, Color("235f60"))
			_frame.set_pixel(x + dx, y + dy, c)
	if r == 10 or pad.x == 210:
		for row in BLOOM.size():
			for col in 11:
				var pixel: String = BLOOM[row][col]
				if pixel != ".":
					var c := Color("ef8c98") if pixel == "p" else Color("fff4df")
					_frame.set_pixel(x + col - 5, y + row - 7, Color("ffc451") if pixel == "y" else c)
