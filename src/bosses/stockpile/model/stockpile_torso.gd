class_name StockpileTorso
## Bumper pelvis, the cab that makes its chest, behind a roll cage, and the hard hatted head.


static func build(b: MeshBuilder, boss: StockpileVisual, hips: Node3D, torso: Node3D) -> void:
	_hips(b, boss, hips)
	_cab(b, boss, torso)
	_head(b, boss, torso)


static func _hips(b: MeshBuilder, boss: StockpileVisual, hips: Node3D) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(-0.18, 0.46, 0.4, 0), Vector4(0.12, 0.78, 0.52, 0)])
	MechaParts.front(b, p.trim, [-0.44, 0.1, 0.44, 0.1, 0.36, -0.16, 0.14, -0.2, 0.0, -0.36, -0.14, -0.2, -0.36, -0.16],
		0.16, MeshBuilder.place(0, 0, 0.3), 1.0, 0.04)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, -0.03, 0.39), Vector2(0.62, 0.13), 6)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.38, 0.16, 0.68, 0.06, 0.72, -0.3, 0.46, -0.36], 0.46, Transform3D.IDENTITY, side, 0.05)
	for side: float in [-1.0, 1.0]:
		EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.232), [Vector2(side * 0.62, 0.02)], 0.03)
	b.build(hips)


static func _cab(b: MeshBuilder, boss: StockpileVisual, torso: Node3D) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 1.8)
	for step in 2:
		b.box(p.frame, Vector3(0.5 + step * 0.1, 0.1, 0.4), MeshBuilder.place(0, 0.04 + step * 0.11, 0), 0.03)
	MechaParts.hull(b, p.armor, [Vector4(0.22, 0.78, 0.6, 0), Vector4(0.5, 1.34, 0.94, 0.06),
		Vector4(1.02, 1.4, 0.82, 0), Vector4(1.14, 0.96, 0.62, -0.04)])
	# The driver's window, lit from inside, behind the cage.
	MechaParts.front(b, p.ink, [-0.36, 0.98, 0.36, 0.98, 0.42, 0.62, -0.42, 0.62], 0.06, MeshBuilder.place(0, 0, 0.48), 1.0, 0.01)
	for row in 2:
		b.box(glow, Vector3(0.6 - row * 0.2, 0.025, 0.02), MeshBuilder.place(0, 0.72 + row * 0.1, 0.515), 0.003)
	for x: float in [-0.4, -0.14, 0.14, 0.4]:
		b.rod(p.metal, Vector3(x * 1.08, 0.56, 0.55), Vector3(x * 0.92, 1.04, 0.47), 0.028)
	b.rod(p.metal, Vector3(-0.44, 0.58, 0.55), Vector3(0.44, 0.58, 0.55), 0.035)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.trim, [0.46, 0.94, 0.66, 0.9, 0.64, 0.56, 0.48, 0.5], 0.14,
			MeshBuilder.place(0, 0, 0.42), side, 0.03)
		# Headlamps.
		var lamp := MeshBuilder.place(side * 0.45, 0.38, 0.46, 0, PI / 2.0)
		b.cylinder(p.frame, 0.11, 0.12, lamp, 10)
		b.cylinder(p.eye, 0.07, 0.14, lamp, 10)
	# Grilles and bolts down the flanks of the cab.
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.684, 0.74, -0.06, side * PI / 2.0), Vector2(0.34, 0.2), 4)
	EnemyParts.flank_bolts(b, p.metal, 0.677, [Vector2(0.58, 0.24), Vector2(0.58, -0.24)], 0.034, true)
	EnemyParts.flank_bolts(b, p.metal, 0.697, [Vector2(0.95, 0.2), Vector2(0.95, -0.2)], 0.034, true)
	b.box(p.accent, Vector3(0.6, 0.14, 0.1), MeshBuilder.place(0, 0.36, 0.48), 0.03)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0.36, 0.54), Vector2(0.42, 0.09), 3)
	b.build(torso)


static func _head(b: MeshBuilder, boss: StockpileVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 1.2, 0.2))
	boss.j["head"] = head
	MechaParts.hull(b, p.frame, [Vector4(-0.08, 0.3, 0.3, 0), Vector4(0.14, 0.42, 0.4, 0)])
	b.box(p.ink, Vector3(0.36, 0.1, 0.05), MeshBuilder.place(0, 0.09, 0.2), 0.012)
	b.box(p.eye, Vector3(0.28, 0.035, 0.02), MeshBuilder.place(0, 0.095, 0.23), 0.004)
	MechaParts.front(b, p.metal, [-0.14, 0.03, 0.14, 0.03, 0.09, -0.1, -0.09, -0.1], 0.08, MeshBuilder.place(0, 0, 0.18), 1.0, 0.025)
	# Hard hat with its brim, and the beacon on it.
	MechaParts.hull(b, p.accent, [Vector4(0.15, 0.5, 0.5, 0), Vector4(0.3, 0.36, 0.38, -0.02), Vector4(0.36, 0.16, 0.2, -0.04)])
	b.box(p.accent, Vector3(0.54, 0.04, 0.62), MeshBuilder.place(0, 0.155, 0.05), 0.012)
	b.cylinder(boss.shine("energy", 2.4), 0.08, 0.12, MeshBuilder.place(0, 0.43, -0.04), 8)
	b.cylinder(p.frame, 0.095, 0.03, MeshBuilder.place(0, 0.5, -0.04), 8)
	b.build(head)
