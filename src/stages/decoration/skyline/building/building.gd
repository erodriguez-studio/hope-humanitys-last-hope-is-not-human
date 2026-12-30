class_name Building
## A block of the city behind the route, as the backdrops paint them: window bays between pilasters,
## floor bands, pipes and roof gear, some with a torn corner. Local Y is 0 at its base.

const WALL := Color(0.095, 0.12, 0.23)
const TRIM := Color(0.13, 0.165, 0.3)
const RECESS := Color(0.035, 0.045, 0.1)
const METAL := Color(0.06, 0.075, 0.15)
const AMBER := Color(1.0, 0.66, 0.25)
const GREEN := Color(0.6, 0.95, 0.68)
const DEPTH := 1.5
const FRONT := DEPTH / 2.0
const STOREY := 1.05
## The walls reach far below the base so they never float over pits.
const SINK := 20.0
## Lowest storey that gets windows, under the base: what a pit can show.
const LOWEST := -7.0


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	var torn := random.randf() < 0.35
	var bite := Vector2(width * random.randf_range(0.28, 0.45), minf(height * 0.6, random.randf_range(0.9, 1.6))) if torn else Vector2.ZERO
	shell(piece, width, height, bite, random)
	if torn:
		_tear(piece, width, height, bite, random)
	_roof(piece, width, height, bite, random)
	_drainpipe(piece, width, height, random)
	piece.commit(root, root.position.y)


## The solid part: walls, floor bands, pilasters, windows and parapet. `bite` is what is missing from
## the top right corner.
static func shell(piece: Sculpt, width: float, height: float, bite: Vector2, random: RandomNumberGenerator) -> void:
	var half := width / 2.0
	var points := PackedVector2Array([Vector2(-half, -SINK), Vector2(-half, height)])
	if bite == Vector2.ZERO:
		points.append(Vector2(half, height))
	else:
		points.append(Vector2(half - bite.x, height))
		for step in range(1, 6):
			var t := step / 6.0
			points.append(Vector2(half - bite.x * (1.0 - t) + random.randf_range(-0.14, 0.14), height - bite.y * t + random.randf_range(-0.12, 0.2) * (1.0 - t)))
		points.append(Vector2(half, height - bite.y))
	points.append(Vector2(half, -SINK))
	piece.slab(WALL, points, DEPTH, Vector3.ZERO, Vector3.ZERO, 0.035)

	var full := height - bite.y
	for side: float in [-1.0, 1.0]:
		var top := height if side < 0.0 else full
		piece.box(TRIM, Vector3(0.14, top + SINK, 0.1), Vector3(side * (half - 0.09), (top - SINK) / 2.0, FRONT + 0.03))
	var y := height - 0.62
	while y > LOWEST:
		var right := half - (bite.x if y + 0.35 > full else 0.0)
		piece.box(TRIM, Vector3(right + half + 0.06, 0.07, 0.07), Vector3((right - half) / 2.0, y - 0.48, FRONT + 0.02))
		_storey(piece, -half + 0.22, right - 0.22, y, random)
		y -= STOREY
	# Parapet, stopping where the corner is gone.
	var edge := half - bite.x
	piece.box(TRIM, Vector3(edge + half + 0.16, 0.13, DEPTH + 0.16), Vector3((edge - half) / 2.0, height + 0.03, 0))
	piece.box(WALL, Vector3(edge + half + 0.02, 0.1, DEPTH + 0.02), Vector3((edge - half) / 2.0, height + 0.14, 0))


## One storey of window bays from X `from` to `to`.
static func _storey(piece: Sculpt, from: float, to: float, y: float, random: RandomNumberGenerator) -> void:
	var count := int((to - from) / 0.36)
	if count < 1:
		return
	var step := (to - from) / count
	# Some storeys keep a short run of lights on, as in the backdrop.
	var lit_from := -1
	var lit_to := -1
	var lamp := AMBER if random.randf() < 0.65 else GREEN
	if random.randf() < 0.34 and y > -1.0:
		lit_from = random.randi_range(0, maxi(0, count - 3))
		lit_to = lit_from + random.randi_range(2, 4)
	for index in count:
		var x := from + step * (index + 0.5)
		piece.box(RECESS, Vector3(step * 0.72, 0.44, 0.03), Vector3(x, y, FRONT + 0.012), Vector3.ZERO, 0.006)
		piece.box(TRIM, Vector3(step * 0.82, 0.045, 0.08), Vector3(x, y - 0.25, FRONT + 0.035), Vector3.ZERO, 0.006)
		if index >= lit_from and index <= lit_to and random.randf() < 0.75:
			# No two alike: some dimmer, some with the blind half down.
			var drop := 0.12 if random.randf() < 0.35 else 0.0
			piece.glow(lamp, Vector3(step * 0.6, 0.3 - drop, 0.02), Vector3(x, y + 0.02 - drop / 2.0, FRONT + 0.035), Vector3.ZERO, random.randf_range(0.34, 0.68))
			piece.box(METAL, Vector3(0.025, 0.3, 0.012), Vector3(x, y + 0.02, FRONT + 0.052))
			piece.box(METAL, Vector3(step * 0.6, 0.022, 0.012), Vector3(x, y - 0.02, FRONT + 0.053))
		elif random.randf() < 0.1:
			# A frame hanging out of a broken window.
			piece.rod(TRIM, Vector3(x - step * 0.3, y + 0.18, FRONT + 0.05), Vector3(x + step * 0.1, y - 0.36, FRONT + 0.07), 0.014, 4)
		else:
			piece.box(METAL, Vector3(0.022, 0.44, 0.012), Vector3(x, y, FRONT + 0.034))


## Floors and reinforcement left sticking into the torn corner.
static func _tear(piece: Sculpt, width: float, height: float, bite: Vector2, random: RandomNumberGenerator) -> void:
	var half := width / 2.0
	var y := height - 0.62 - 0.48
	while y > height - bite.y:
		var reach := random.randf_range(0.35, 0.8) * bite.x
		var from := half - bite.x
		var points := PackedVector2Array([Vector2(from - 0.1, 0), Vector2(from - 0.1, 0.13), Vector2(from + reach, 0.11), Vector2(from + reach - 0.12, -0.02)])
		piece.slab(TRIM, points, 1.2, Vector3(0, y, -0.1), Vector3.ZERO, 0.01)
		piece.path(METAL, PackedVector3Array([Vector3(from + reach - 0.1, y + 0.05, 0.3), Vector3(from + reach + 0.18, y + 0.02, 0.35), Vector3(from + reach + 0.26, y - 0.22, 0.38)]), 0.016, 4)
		y -= STOREY
	for cable in 3:
		var x := half - bite.x + random.randf_range(0.0, 0.3)
		var long := random.randf_range(0.6, 1.5)
		var top := height - random.randf_range(0.1, 0.5)
		piece.path(RECESS, PackedVector3Array([Vector3(x, top, 0.6), Vector3(x + 0.18, top - long * 0.55, 0.75), Vector3(x + 0.12, top - long, 0.78)]), 0.012, 4)


static func _roof(piece: Sculpt, width: float, height: float, bite: Vector2, random: RandomNumberGenerator) -> void:
	var half := width / 2.0
	var room := width - bite.x
	var base := height + 0.19
	var x := -half + 0.45
	while x < -half + room - 0.35:
		match random.randi_range(0, 4):
			0: # Water tank on legs.
				for leg: float in [-0.24, 0.24]:
					piece.box(METAL, Vector3(0.06, 0.32, 0.06), Vector3(x + leg, base + 0.16, 0.3))
				piece.cylinder(TRIM, 0.33, 0.5, Vector3(x, base + 0.57, 0), Vector3.ZERO, 12)
				piece.cylinder(WALL, 0.37, 0.16, Vector3(x, base + 0.9, 0), Vector3.ZERO, 12, 0.1)
				for band: float in [0.42, 0.72]:
					piece.cylinder(METAL, 0.345, 0.04, Vector3(x, base + band, 0), Vector3.ZERO, 12)
			1: # Cooling unit.
				piece.box(TRIM, Vector3(0.66, 0.34, 0.6), Vector3(x, base + 0.17, 0.2))
				piece.disc(RECESS, 0.12, 0.04, Vector3(x - 0.14, base + 0.18, 0.51), 10)
				for slat in 3:
					piece.box(METAL, Vector3(0.22, 0.028, 0.02), Vector3(x + 0.16, base + 0.1 + slat * 0.075, 0.51))
			2: # Vent stacks.
				for index in 2:
					var tall := random.randf_range(0.3, 0.75)
					piece.cylinder(METAL, 0.07, tall, Vector3(x + index * 0.22 - 0.1, base + tall / 2.0, 0.1), Vector3.ZERO, 8)
					piece.cylinder(TRIM, 0.11, 0.06, Vector3(x + index * 0.22 - 0.1, base + tall, 0.1), Vector3.ZERO, 8)
			3: # Mast.
				var tall := random.randf_range(0.8, 1.5)
				piece.rod(METAL, Vector3(x, base - 0.1, 0), Vector3(x, base + tall, 0), 0.028)
				for bar in 3:
					var y := base + tall * (0.45 + bar * 0.2)
					piece.rod(METAL, Vector3(x - 0.24 + bar * 0.06, y, 0), Vector3(x + 0.24 - bar * 0.06, y, 0), 0.014, 4)
			4: # Stair head.
				piece.box(WALL, Vector3(0.75, 0.6, 1.0), Vector3(x, base + 0.3, -0.1))
				piece.box(TRIM, Vector3(0.85, 0.08, 1.1), Vector3(x, base + 0.63, -0.1))
				piece.box(RECESS, Vector3(0.24, 0.42, 0.03), Vector3(x - 0.14, base + 0.21, 0.42))
		x += random.randf_range(0.85, 1.3)


static func _drainpipe(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var x := -width / 2.0 + random.randf_range(0.28, 0.5)
	piece.path(METAL, PackedVector3Array([Vector3(x, height + 0.1, FRONT - 0.1), Vector3(x, height - 0.15, FRONT + 0.12), Vector3(x, LOWEST, FRONT + 0.12)]), 0.055, 7)
	var y := height - 0.5
	while y > -1.0:
		piece.box(TRIM, Vector3(0.18, 0.06, 0.08), Vector3(x, y, FRONT + 0.1))
		y -= 0.9
