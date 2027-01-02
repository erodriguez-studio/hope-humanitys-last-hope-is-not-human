class_name CustodianArm
## A broad marked pauldron, a thin upper arm and a lantern of a forearm with two hooks beside its injector
## spike. A root winds round the right one.

const UPPER := 0.72


static func build(b: MeshBuilder, boss: CustodianVisual, torso: Node3D, index: int) -> void:
	var side := -1.0 if index == 0 else 1.0
	var arm := boss.joint(torso, Vector3(side * 0.72, 0.98, -0.08))
	boss.j["arm%d" % index] = arm
	_pauldron(b, boss, side)
	b.build(arm).scale = Vector3.ONE * 1.1
	var elbow_at := Vector3(side * 0.25, -UPPER, 0)
	var p := boss.palette
	EnemyParts.piston(b, p, Vector3.ZERO, elbow_at, 0.07)
	var along := MechaParts.along(Vector3.ZERO, elbow_at)
	MechaParts.hull(b, p.armor, [Vector4(-0.52, 0.17, 0.2, 0), Vector4(-0.36, 0.21, 0.24, 0), Vector4(-0.2, 0.15, 0.17, 0)], along)
	if index == 0:
		CustodianFoliage.coil(b, boss.wood, Vector3(-0.04, -0.2, 0), elbow_at, 0.14, 1.4, 0.032)
	b.build(arm)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow%d" % index] = elbow
	_forearm(b, boss, side)
	if index == 0:
		CustodianFoliage.coil(b, boss.wood, Vector3(0, 0.02, 0), Vector3(0, -0.74, 0), 0.25, 2.2, 0.036)
		CustodianFoliage.coil(b, boss.wood, Vector3(0, -0.12, 0), Vector3(0, -0.66, 0), 0.245, 1.6, 0.024, 2.6)
		for spot: Vector3 in [Vector3(-0.26, -0.2, 0.06), Vector3(-0.27, -0.66, 0.08), Vector3(0.2, -0.44, 0.2)]:
			CustodianFoliage.leaf(b, boss.leaf, spot, 2.7, 0.13)
			CustodianFoliage.leaf(b, boss.leaf, spot, 3.7, 0.11)
		CustodianFoliage.moss(b, boss.moss, Vector3(-0.1, -0.12, 0.2), 0.15)
	b.build(elbow)


static func _pauldron(b: MeshBuilder, boss: CustodianVisual, side: float) -> void:
	var p := boss.palette
	b.ball(p.frame, 0.15, MeshBuilder.place(0, 0, 0))
	MechaParts.front(b, p.armor, [-0.14, 0.2, 0.08, 0.3, 0.42, 0.24, 0.55, -0.05, 0.4, -0.13, -0.13, -0.03], 0.46,
		Transform3D.IDENTITY, side, 0.05)
	MechaParts.front(b, p.trim, [0.07, 0.31, 0.43, 0.26, 0.58, -0.05, 0.5, -0.03, 0.39, 0.2, 0.09, 0.24], 0.52,
		Transform3D.IDENTITY, side, 0.016)
	MechaParts.front(b, p.trim, [-0.14, -0.02, 0.4, -0.11, 0.57, -0.02, 0.56, -0.1, 0.41, -0.2, -0.14, -0.1], 0.52,
		Transform3D.IDENTITY, side, 0.016)
	MechaParts.front(b, p.armor, [0.08, -0.16, 0.45, -0.2, 0.4, -0.42, 0.2, -0.32], 0.34, Transform3D.IDENTITY, side, 0.035)
	# A diamond on the right shoulder, chevrons on the left.
	var mark := Vector3(side * 0.2, 0.07, 0.245)
	if side < 0.0:
		for edge in 4:
			var angle := PI / 4.0 + TAU * edge / 4.0
			b.box(p.trim, Vector3(0.11, 0.024, 0.025), MeshBuilder.place(mark.x + sin(angle) * 0.055, mark.y + cos(angle) * 0.055,
				mark.z, 0, 0, -angle), 0.005)
	else:
		for row: Vector2 in [Vector2(0.03, 0.14), Vector2(-0.05, 0.08)]:
			for way: float in [-1.0, 1.0]:
				b.box(p.trim, Vector3(row.y, 0.026, 0.025), MeshBuilder.place(mark.x + way * row.y * 0.36, mark.y + row.x, mark.z,
					0, 0, way * 0.7), 0.005)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.232), [Vector2(side * 0.0, 0.16), Vector2(side * 0.33, -0.04),
		Vector2(side * 0.03, 0.03)], 0.024)
	CustodianFoliage.moss(b, boss.moss, Vector3(side * 0.12, 0.29, 0.14), 0.24)
	CustodianFoliage.moss(b, boss.moss, Vector3(side * 0.3, 0.27, 0.02), 0.18)


static func _forearm(b: MeshBuilder, boss: CustodianVisual, side: float) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 1.7)
	MechaParts.axle(b, p, Vector3.ZERO, 0.1, 0.22)
	MechaParts.hull(b, p.armor, [Vector4(-0.16, 0.32, 0.34, 0), Vector4(-0.03, 0.22, 0.24, 0)])
	for height: float in [-0.18, -0.6]:
		b.cylinder(p.trim, 0.24, 0.085, MeshBuilder.place(0, height, 0), 8)
	for height: float in [-0.18, -0.6]:
		EnemyParts.collar(b, p.metal, MeshBuilder.place(0, height, 0), 0.224, 8, 0.02)
	b.cylinder(p.armor, 0.19, 0.36, MeshBuilder.place(0, -0.39, 0), 8)
	for angle: float in [-PI / 4.0, PI / 4.0, side * PI * 0.75]:
		b.box(p.frame, Vector3(0.095, 0.28, 0.03), MeshBuilder.place(sin(angle) * 0.172, -0.39, cos(angle) * 0.172, angle), 0.006)
		b.box(glow, Vector3(0.05, 0.23, 0.03), MeshBuilder.place(sin(angle) * 0.184, -0.39, cos(angle) * 0.184, angle), 0.006)
	b.loft(p.accent, [Vector4(-0.8, 0.1, 0.1, 0), Vector4(-0.64, 0.19, 0.19, 0)], 8)
	# The injector spike between two hooks.
	b.cylinder(p.frame, 0.08, 0.08, MeshBuilder.place(0, -0.82, 0), 8)
	EnemyParts.spike(b, p.metal, 0.46, 0.065, MeshBuilder.place(0, -0.84, 0, 0, 0, PI))
	for way: float in [-1.0, 1.0]:
		var knuckle := Vector3(way * 0.2, -0.86, 0.02)
		b.rod(p.frame, Vector3(way * 0.1, -0.74, 0), knuckle, 0.038, 6)
		b.ball(p.metal, 0.042, Transform3D(Basis.IDENTITY, knuckle))
		MechaParts.front(b, p.metal, [0.17, -0.85, 0.25, -0.87, 0.23, -1.0, 0.16, -1.13, 0.17, -0.98], 0.05,
			MeshBuilder.place(0, 0, 0.02), way, 0.01)
