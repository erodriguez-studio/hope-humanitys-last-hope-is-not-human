class_name CustodianGrowth
## What got out: two great boughs from its back and the roots hanging under them (`vine<n>`), the roots
## it calls from the floor (`spike<n>`) and the capsule it throws.

const VINES := 4
## Each bough seen from the front, from the shoulder to its tip, in the model's own heights.
const BOUGHS: Array = [
	[Vector2(-0.3, 3.2), Vector2(-0.6, 3.38), Vector2(-1.08, 3.58), Vector2(-1.36, 3.38), Vector2(-1.52, 2.96),
		Vector2(-1.45, 2.58), Vector2(-1.6, 2.32), Vector2(-1.8, 2.23), Vector2(-1.9, 2.02)],
	[Vector2(0.3, 3.2), Vector2(0.62, 3.3), Vector2(1.02, 3.48), Vector2(1.4, 3.64), Vector2(1.58, 3.34),
		Vector2(1.72, 3.04), Vector2(1.74, 2.66), Vector2(1.92, 2.3), Vector2(2.12, 2.08)],
]
## Its twigs: (bough point it leaves from, where it ends).
const TWIGS: Array = [
	[[2, Vector2(-1.14, 3.86)], [3, Vector2(-1.66, 3.24)], [5, Vector2(-1.74, 2.82)], [7, Vector2(-2.08, 2.42)],
		[8, Vector2(-1.92, 1.72)]],
	[[4, Vector2(1.96, 3.34)], [5, Vector2(1.5, 2.8)], [6, Vector2(2.02, 2.86)], [8, Vector2(2.34, 1.98)]],
]


static func build(b: MeshBuilder, boss: CustodianVisual, torso: Node3D) -> void:
	_knot(b, boss, torso)
	for index in 2:
		_bough(b, boss, torso, index)
		_hanging(b, boss, torso, index)
	for index in 3:
		_stalk(b, boss, index)
	_flask(b, boss)


## Where the roots broke out of its back.
static func _knot(b: MeshBuilder, boss: CustodianVisual, torso: Node3D) -> void:
	b.box(boss.palette.frame, Vector3(0.66, 0.6, 0.16), MeshBuilder.place(0, 0.84, -0.36), 0.05)
	for step in 6:
		var angle := TAU * step / 6.0
		b.ball(boss.wood, 0.12, MeshBuilder.place(sin(angle) * 0.22, 0.98 + cos(angle) * 0.14, -0.42))
	b.build(torso)


static func _bough(b: MeshBuilder, boss: CustodianVisual, torso: Node3D, index: int) -> void:
	var line: Array = BOUGHS[index]
	# The boughs are written in heights from the floor; the joint hangs from the torso.
	var base := CustodianModel.HIPS + 0.12
	var vine := boss.joint(torso, Vector3(line[0].x, line[0].y - base, -0.42))
	boss.j["vine%d" % index] = vine
	var points := []
	for step in line.size():
		var from: Vector2 = line[step] - line[0]
		points.append(Vector3(from.x, from.y, 0.32 * pow(float(step) / (line.size() - 1), 2.0)))
	CustodianFoliage.root(b, boss.wood, points, 0.095, 0.024)
	# A second, thinner strand twists round the thick end.
	var strand := []
	for step in 6:
		strand.append((points[step] as Vector3) + Vector3(0, sin(step * 2.2), cos(step * 2.2)) * 0.075)
	CustodianFoliage.root(b, boss.wood, strand, 0.036, 0.018)
	for twig: Array in TWIGS[index]:
		var end: Vector2 = twig[1] - line[0]
		CustodianFoliage.twig(b, boss, points[twig[0]], Vector3(end.x, end.y, (points[twig[0]] as Vector3).z + 0.04))
	for spot: int in [2, 3]:
		CustodianFoliage.moss(b, boss.moss, (points[spot] as Vector3) + Vector3(0, 0.06, 0.02), 0.26 - (spot - 2) * 0.06)
	MechaParts.front(b, boss.palette.accent, [-0.045, 0.0, 0.05, 0.02, 0.02, -0.34, -0.02, -0.46], 0.06,
		Transform3D(Basis.IDENTITY, (points[5] as Vector3) + Vector3(0, 0.05, 0.05)), 1.0, 0.012)
	b.build(vine)


static func _hanging(b: MeshBuilder, boss: CustodianVisual, torso: Node3D, index: int) -> void:
	var side := -1.0 if index == 0 else 1.0
	var vine := boss.joint(torso, Vector3(side * 0.42, 1.0, -0.22))
	boss.j["vine%d" % (index + 2)] = vine
	var points := [Vector3.ZERO, Vector3(side * 0.12, -0.34, 0.04), Vector3(side * 0.17, -0.74, 0.1),
		Vector3(side * 0.06, -1.1, 0.12), Vector3(side * 0.2, -1.44, 0.1), Vector3(side * 0.14, -1.72, 0.12)]
	CustodianFoliage.root(b, boss.wood, points, 0.06, 0.02)
	var strand := []
	for step in points.size():
		strand.append((points[step] as Vector3) + Vector3(sin(step * 2.6) * 0.07, 0, cos(step * 2.6) * 0.07))
	CustodianFoliage.root(b, boss.wood, strand, 0.038, 0.016)
	MechaParts.front(b, boss.palette.accent, [0.04, 0.0, 0.2, -0.06, 0.24, -0.9, 0.14, -1.32, 0.08, -0.8], 0.05,
		MeshBuilder.place(0, 0, -0.04), side, 0.015)
	CustodianFoliage.moss(b, boss.moss, (points[2] as Vector3) + Vector3(0, 0.02, 0.05), 0.14)
	CustodianFoliage.twig(b, boss, points[4], (points[4] as Vector3) + Vector3(side * 0.22, -0.12, 0.08))
	CustodianFoliage.leaf(b, boss.leaf, points[5], -PI / 2.0 + side * 0.5, 0.15)
	b.build(vine)


static func _stalk(b: MeshBuilder, boss: CustodianVisual, index: int) -> void:
	var stalk := boss.joint(boss.body, Vector3(0, 0, 1.5 + index * 0.95))
	boss.j["spike%d" % index] = stalk
	EnemyParts.spike(b, boss.wood, 1.5, 0.2, MeshBuilder.place(0, 0, 0))
	for branch: float in [-1.0, 1.0]:
		EnemyParts.spike(b, boss.wood, 0.9, 0.12, MeshBuilder.place(branch * 0.18, 0, 0.08 * branch, 0, 0, -branch * 0.45))
		EnemyParts.spike(b, boss.wood, 0.3, 0.05, MeshBuilder.place(branch * 0.08, 0.55 + branch * 0.14, 0, 0, 0, -branch * 1.2))
		CustodianFoliage.leaf(b, boss.leaf, Vector3(branch * 0.12, 0.8, 0.08), PI / 2.0 - branch * 1.3, 0.2)
	b.ball(boss.shine("energy", 1.6), 0.07, MeshBuilder.place(0, 1.5, 0))
	b.build(stalk)


static func _flask(b: MeshBuilder, boss: CustodianVisual) -> void:
	var p := boss.palette
	var flask := boss.joint(boss.body, Vector3.ZERO)
	boss.j["flask"] = flask
	b.cylinder(CelMaterials.beam(boss.tone("energy"), 0.3), 0.21, 0.46, Transform3D.IDENTITY, 8)
	b.ball(boss.shine("energy", 1.6), 0.11, Transform3D.IDENTITY)
	for height: float in [-0.27, 0.27]:
		b.cylinder(p.trim, 0.24, 0.09, MeshBuilder.place(0, height, 0), 8)
	b.build(flask)
