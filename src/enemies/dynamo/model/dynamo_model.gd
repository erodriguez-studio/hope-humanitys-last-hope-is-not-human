class_name DynamoModel
## Geometry of the Dynamo: eight armored petals over a caged core, with tesla coils on top, electrodes
## hanging underneath, a single eye and two gyroscope rings around it all.

const RADIUS := 0.47
const INNER := 0.4
## Half the angle each petal covers around the sphere.
const PETAL := PI / 4.0 - 0.085
## Latitudes each half reaches from and to.
const LAT := Vector2(0.11, 1.17)


class Parts:
	var top := Node3D.new()
	var bottom := Node3D.new()
	var rings: Array[Node3D] = [Node3D.new(), Node3D.new()]
	## The petals of both halves, and the way each one moves to open.
	var petals: Array[Node3D] = []
	var outward: Array[Vector3] = []


static func build(body: Node3D, palette: EnemyPalette) -> Parts:
	var parts := Parts.new()
	var b := MeshBuilder.new()
	var color: Color = ConfigService.enemy_palette["dynamo_energy"]
	var energy := CelMaterials.glow(color, 1.8)
	_core(b, palette, energy)
	b.build(body)
	for node: Node3D in [parts.top, parts.bottom] + parts.rings:
		body.add_child(node)
	for half: float in [1.0, -1.0]:
		var holder := parts.top if half > 0.0 else parts.bottom
		for index in 4:
			var yaw := index * PI / 2.0
			var petal := Node3D.new()
			holder.add_child(petal)
			_petal(b, palette, energy, yaw, half)
			if half > 0.0:
				if index == 0:
					_eye(b, palette)
				else:
					_coil(b, palette, energy, yaw, 0.3 if index == 2 else 0.22)
			b.build(petal)
			parts.petals.append(petal)
			parts.outward.append(Vector3(sin(yaw), half * 0.35, cos(yaw)))
	_crown(b, palette, energy)
	b.build(parts.top)
	_emitter(b, palette, energy)
	b.build(parts.bottom)
	for index in 2:
		_ring(b, palette, energy, 0.68 + index * 0.14)
		b.build(parts.rings[index])
	return parts


static func _core(b: MeshBuilder, palette: EnemyPalette, energy: Material) -> void:
	b.ball(energy, 0.25, Transform3D.IDENTITY)
	# Cage of flat hoops around the charge.
	b.shell(palette.frame, 0.29, 0.335, Vector2(0, TAU), Vector2(-0.08, 0.08), Transform3D.IDENTITY, 16, 1)
	for turn in 2:
		b.shell(palette.frame, 0.29, 0.32, Vector2(0, TAU), Vector2(-0.045, 0.045),
			Transform3D(Basis(Vector3.UP, PI / 4.0 + turn * PI / 2.0) * Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO), 16, 1)


static func _petal(b: MeshBuilder, palette: EnemyPalette, energy: Material, yaw: float, half: float) -> void:
	var span := Vector2(yaw - PETAL, yaw + PETAL)
	var from := minf(half * LAT.x, half * LAT.y)
	var to := maxf(half * LAT.x, half * LAT.y)
	b.shell(palette.armor, INNER, RADIUS, span, Vector2(from, to))
	# Raised rim at the equator and a panel higher up.
	var rim := Vector2(minf(half * LAT.x, half * 0.27), maxf(half * LAT.x, half * 0.27))
	b.shell(palette.trim, RADIUS, RADIUS + 0.028, Vector2(yaw - PETAL + 0.05, yaw + PETAL - 0.05), rim, Transform3D.IDENTITY, 4, 1)
	var panel := Vector2(minf(half * 0.48, half * 0.93), maxf(half * 0.48, half * 0.93))
	b.shell(palette.frame, RADIUS, RADIUS + 0.014, Vector2(yaw - 0.34, yaw + 0.34), panel, Transform3D.IDENTITY, 3, 2)
	var line := Vector2(minf(half * 0.56, half * 0.84), maxf(half * 0.56, half * 0.84))
	b.shell(energy, RADIUS, RADIUS + 0.02, Vector2(yaw - 0.035, yaw + 0.035), line, Transform3D.IDENTITY, 1, 2)
	# A panel seam between the rim and the plate above it.
	var seam := Vector2(minf(half * 0.37, half * 0.39), maxf(half * 0.37, half * 0.39))
	b.shell(palette.ink, RADIUS, RADIUS + 0.005, Vector2(yaw - PETAL + 0.02, yaw + PETAL - 0.02), seam, Transform3D.IDENTITY, 5, 1)
	for side: float in [-1.0, 1.0]:
		var at := yaw + side * (PETAL - 0.13)
		var lat := half * 0.38
		b.ball(palette.metal, 0.026, MeshBuilder.place(sin(at) * cos(lat) * RADIUS, sin(lat) * RADIUS, cos(at) * cos(lat) * RADIUS))


static func _eye(b: MeshBuilder, palette: EnemyPalette) -> void:
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.165, 0.14, Transform3D(front, Vector3(0, 0.17, 0.43)), 12)
	b.cylinder(palette.metal, 0.135, 0.04, Transform3D(front, Vector3(0, 0.17, 0.505)), 14)
	b.cylinder(palette.ink, 0.11, 0.02, Transform3D(front, Vector3(0, 0.17, 0.528)), 14)
	palette.add_lens(b, Vector3(0, 0.17, 0.545), 0.085)
	# Round the socket, but for where the brow covers it.
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0.17, 0.501),
		EnemyParts.circle(0.15, 8, PI / 8.0).filter(func(point: Vector2) -> bool: return point.y < 0.1), 0.011)
	# Hooded brow that gives it a scowl.
	b.box(palette.trim, Vector3(0.34, 0.07, 0.17), MeshBuilder.place(0, 0.34, 0.47, 0, 0.42), 0.024)
	for side: float in [-1.0, 1.0]:
		b.box(palette.accent, Vector3(0.11, 0.022, 0.03), MeshBuilder.place(side * 0.1, 0.305, 0.55, 0, 0.42, -side * 0.35), 0.006)
		b.ball(palette.eye, 0.024, MeshBuilder.place(side * 0.19, 0.1, 0.44))


## A tesla coil rising from a petal and curling out.
static func _coil(b: MeshBuilder, palette: EnemyPalette, energy: Material, yaw: float, height: float) -> void:
	var out := Vector3(sin(yaw), 0, cos(yaw))
	var base := out * 0.23 + Vector3(0, 0.4, 0)
	var middle := out * 0.38 + Vector3(0, 0.4 + height * 0.7, 0)
	var tip := out * 0.35 + Vector3(0, 0.4 + height + 0.06, 0)
	b.rod(palette.frame, base, middle, 0.034)
	b.rod(palette.metal, middle, tip, 0.02)
	var along := Basis(Quaternion(Vector3.UP, (middle - base).normalized()))
	for step in 3:
		b.cylinder(palette.accent, 0.05 - step * 0.006, 0.022, Transform3D(along, base.lerp(middle, 0.25 + step * 0.25)), 10)
	b.ball(energy, 0.045, Transform3D(Basis.IDENTITY, tip))


static func _crown(b: MeshBuilder, palette: EnemyPalette, energy: Material) -> void:
	b.loft(palette.frame, [Vector4(0.4, 0.2, 0.2, 0), Vector4(0.47, 0.17, 0.17, 0), Vector4(0.52, 0.09, 0.09, 0)], 10)
	b.cylinder(palette.accent, 0.11, 0.035, MeshBuilder.place(0, 0.52, 0), 10)
	b.ball(energy, 0.065, MeshBuilder.place(0, 0.56, 0))


## The discharge gear underneath: a collar, three electrodes and the spark between them.
static func _emitter(b: MeshBuilder, palette: EnemyPalette, energy: Material) -> void:
	b.loft(palette.metal, [Vector4(-0.62, 0.07, 0.07, 0), Vector4(-0.52, 0.17, 0.17, 0), Vector4(-0.4, 0.2, 0.2, 0)], 10)
	EnemyParts.collar(b, palette.frame, MeshBuilder.place(0, -0.45, 0), 0.184, 10, 0.014)
	b.cylinder(energy, 0.155, 0.025, MeshBuilder.place(0, -0.53, 0), 10)
	b.cylinder(palette.frame, 0.09, 0.06, MeshBuilder.place(0, -0.64, 0), 10)
	for index in 3:
		var yaw := TAU * index / 3.0 + PI / 3.0
		var out := Vector3(sin(yaw), 0, cos(yaw))
		# Turned so the hook curls back toward the spark.
		EnemyParts.claw(b, palette.trim, 0.33, 0.05, Transform3D(Basis(Vector3.UP, yaw + PI), out * 0.2 + Vector3(0, -0.52, 0)))
		b.hose(palette.ink, [out * 0.16 + Vector3(0, -0.47, 0), out * 0.31 + Vector3(0, -0.55, 0),
			out * 0.22 + Vector3(0, -0.66, 0)], 0.016)
	b.ball(energy, 0.055, MeshBuilder.place(0, -0.74, 0))


## A flat hoop around Y with three charged nodes.
static func _ring(b: MeshBuilder, palette: EnemyPalette, energy: Material, radius: float) -> void:
	var tilt := 0.03 / radius
	b.shell(palette.metal, radius - 0.02, radius + 0.02, Vector2(0, TAU), Vector2(-tilt, tilt), Transform3D.IDENTITY, 28, 1)
	for index in 3:
		var yaw := TAU * index / 3.0
		var turn := Basis(Vector3.UP, yaw)
		var at := turn * Vector3(0, 0, radius)
		b.box(palette.frame, Vector3(0.2, 0.13, 0.09), Transform3D(turn, at), 0.03)
		b.box(energy, Vector3(0.12, 0.05, 0.1), Transform3D(turn, at), 0.012)
		EnemyParts.spike(b, palette.trim, 0.15, 0.04, Transform3D(turn * Basis(Vector3.RIGHT, PI / 2.0), turn * Vector3(0, 0, radius + 0.04)))
