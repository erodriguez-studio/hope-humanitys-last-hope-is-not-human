class_name SewerArch
## The mouth of the sewers: a deep brick pier that runs from the back wall to just behind the route,
## carrying the springing of an arch up to the roof, with a grate stuck open beside it. All of it
## stays behind the route. No collision.

## The pier stops short of the play plane; the arch stones on it stand a little proud of it.
const PIER_FRONT := -1.7
const HEADER_FRONT := -1.56
const HEADER := 0.6
const BRICK := Color(0.12, 0.16, 0.31)
const STONE := Color(0.2, 0.26, 0.43)
const IRON := Color(0.11, 0.14, 0.26)
const RUST := Color(0.27, 0.12, 0.08)


## `width` is the thickness of the pier along the route, `height` the clearance over the floor under
## the header. The roof is `HEADER` above that.
static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	_pier(piece, width, height, random)
	_header(piece, width, height, random)
	_corbels(piece, width, height, random)
	_drain_pipe(piece, width, height)
	_grate(piece, width, height, random)
	# Fallen bricks at the foot, behind the route.
	for index in 9:
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector3(side * (width / 2.0 + random.randf_range(0.1, 0.7)), 0, random.randf_range(-2.6, -1.9))
		piece.rock(BRICK.darkened(random.randf() * 0.35), Vector3(0.3, 0.17, 0.22), at, random)
	piece.commit(root, root.position.y)
	_lamp(root, height)


## Brickwork between two stone plinths, with quoins down its edges.
static func _pier(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var deep := PIER_FRONT - BackWall.Z
	var middle := (PIER_FRONT + BackWall.Z) / 2.0
	piece.box(BRICK.darkened(0.5), Vector3(width - 0.08, height, deep - 0.06), Vector3(0, height / 2.0, middle - 0.03))
	var courses := int(height / 0.27)
	var step := height / courses
	for course in courses:
		var y := (course + 0.5) * step
		var bricks := 2 + course % 2
		for index in bricks:
			var long := width / bricks
			var color := BRICK.darkened(random.randf() * 0.32)
			piece.box(color, Vector3(long - 0.03, step - 0.03, 0.08), Vector3(-width / 2.0 + (index + 0.5) * long, y, PIER_FRONT - 0.02))
		# Long and short corner stones in turn.
		var reach := 0.34 if course % 2 == 0 else 0.22
		for side: float in [-1.0, 1.0]:
			piece.box(STONE.darkened(random.randf() * 0.2), Vector3(reach, step - 0.025, 0.14), Vector3(side * (width / 2.0 - reach / 2.0 + 0.05), y, PIER_FRONT))
	piece.box(STONE, Vector3(width + 0.3, 0.3, deep + 0.14), Vector3(0, 0.15, middle + 0.07))


## The head of the arch: a stone beam from the wall, its face cut as a flat arch.
static func _header(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var span := HEADER_FRONT - BackWall.Z
	var at := (HEADER_FRONT + BackWall.Z) / 2.0
	# It starts flush with the pier's near side, where the roof's face is, and springs toward the tunnel.
	var left := -width / 2.0
	var wide := width + 0.75
	var middle := left + wide / 2.0
	piece.box(BRICK, Vector3(wide, HEADER, span - 0.1), Vector3(middle, height + HEADER / 2.0, at - 0.05))
	# Stones cut on the slant toward the keystone, level along the top and the soffit.
	var stones := 8
	var step := wide / stones
	for index in stones:
		var a := left + index * step + 0.018
		var b := a + step - 0.036
		var key := absf(a + step / 2.0) < step / 2.0
		var low := height - (0.1 if key else 0.0)
		var high := height + HEADER - 0.11
		var outline := PackedVector2Array([Vector2(a, low), Vector2(b, low), Vector2(maxf(b * 1.08, left), high), Vector2(maxf(a * 1.08, left), high)])
		piece.slab(STONE.lightened(0.14) if key else STONE.darkened(random.randf() * 0.2), outline, 0.14, Vector3(0, 0, HEADER_FRONT - 0.04))
	piece.box(STONE, Vector3(wide + 0.11, 0.13, 0.22), Vector3(middle + 0.055, height + HEADER - 0.05, HEADER_FRONT - 0.04))


## The springing of the arch on the tunnel side of the pier, behind the route.
static func _corbels(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var reach := 0.75
	for side: float in [1.0]:
		var outline := PackedVector2Array([Vector2(0, -reach), Vector2(0, 0), Vector2(side * reach, 0)])
		for step in range(1, 7):
			var angle := PI / 2.0 * step / 7.0
			outline.append(Vector2(side * reach * (1.0 - sin(angle)), -reach * (1.0 - cos(angle))))
		piece.slab(BRICK.darkened(0.1), outline, PIER_FRONT - 0.06 - BackWall.Z, Vector3(side * width / 2.0, height, (PIER_FRONT - 0.06 + BackWall.Z) / 2.0))
		for stone in 5:
			var angle := PI / 2.0 * (stone + 0.5) / 5.0
			var at := Vector3(side * (width / 2.0 + reach * (1.0 - sin(angle))), height - reach * (1.0 - cos(angle)), PIER_FRONT - 0.02)
			piece.box(STONE.darkened(random.randf() * 0.25), Vector3(0.21, 0.19, 0.12), at, Vector3(0, 0, side * angle))


## A thick drain pipe coming down the face of the pier from the header.
static func _drain_pipe(piece: Sculpt, width: float, height: float) -> void:
	var x := width * 0.08
	var z := PIER_FRONT + 0.2
	piece.rust = 0.45
	piece.path(IRON.lightened(0.15), PackedVector3Array([Vector3(x, height, z), Vector3(x, 0.75, z), Vector3(x + 0.08, 0.5, z + 0.06), Vector3(x + 0.3, 0.4, z + 0.1)]), 0.13, 10)
	var y := 0.95
	while y < height:
		piece.cylinder(IRON, 0.18, 0.11, Vector3(x, y, z), Vector3.ZERO, 12)
		piece.box(IRON, Vector3(0.46, 0.06, 0.06), Vector3(x, y, PIER_FRONT + 0.05))
		y += 1.2
	piece.rust = 0.0


## A barred gate that stuck while coming down, on the tunnel side, behind the route.
static func _grate(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var from := width / 2.0 + 0.14
	var wide := 1.5
	var z := PIER_FRONT - 0.3
	var foot := height - 1.75
	var roof := height + HEADER
	piece.rust = 0.6
	for index in 7:
		var x := from + index * wide / 6.0
		# The bars end in points, and skew with the frame.
		var low := foot + index * 0.07 + random.randf_range(-0.05, 0.05)
		var tip := Vector3(x, low, z)
		if index == 4:
			piece.path(IRON, PackedVector3Array([Vector3(x, roof, z), Vector3(x, low + 0.7, z), Vector3(x + 0.22, low + 0.25, z + 0.12)]), 0.035)
			continue
		piece.rod(IRON, Vector3(x, roof, z), tip, 0.035)
		piece.rod(RUST, tip, tip + Vector3(0, -0.2, 0), 0.016, 4)
	for level: float in [0.34, 1.0]:
		piece.rod(RUST, Vector3(from - 0.06, foot + level, z + 0.03), Vector3(from + wide + 0.06, foot + level + 0.42, z + 0.03), 0.045)
	piece.box(IRON, Vector3(0.12, 2.5, 0.14), Vector3(from + wide + 0.12, roof - 1.25, z))
	piece.rust = 0.0


static func _lamp(root: Node3D, height: float) -> void:
	var piece := Sculpt.new(0.7)
	var at := Vector3(-0.3, height - 1.25, PIER_FRONT + 0.14)
	piece.box(IRON, Vector3(0.36, 0.56, 0.08), at + Vector3(0, 0, -0.08))
	piece.box(IRON.lightened(0.2), Vector3(0.34, 0.1, 0.24), at + Vector3(0, 0.23, 0))
	piece.box(IRON, Vector3(0.26, 0.07, 0.2), at + Vector3(0, -0.2, 0))
	piece.glow(SewerProps.LAMP, Vector3(0.16, 0.3, 0.13), at, Vector3.ZERO, 1.15)
	for x: float in [-0.1, 0.1]:
		piece.rod(IRON, at + Vector3(x, 0.2, 0.09), at + Vector3(x, -0.18, 0.09), 0.013, 4)
	piece.commit(root, root.position.y - 20.0)
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, 0, 0.6)
	light.light_color = SewerProps.LAMP
	light.light_energy = 1.3
	light.omni_range = 4.0
	root.add_child(light)
