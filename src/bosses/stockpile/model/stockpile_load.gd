class_name StockpileLoad
## The mast it carries upright on its back, and the three containers it can throw.


static func build(b: MeshBuilder, boss: StockpileVisual, torso: Node3D) -> void:
	var p := boss.palette
	var mast := boss.joint(torso, Vector3(0, 0.6, -0.56))
	boss.j["mast"] = mast
	for side: float in [-1.0, 1.0]:
		b.box(p.frame, Vector3(0.14, 2.1, 0.16), MeshBuilder.place(side * 0.5, 0.56, 0), 0.03)
		b.box(p.metal, Vector3(0.05, 2.1, 0.05), MeshBuilder.place(side * 0.4, 0.56, -0.06), 0.01)
		b.box(p.accent, Vector3(0.18, 0.12, 0.2), MeshBuilder.place(side * 0.5, 1.64, 0), 0.03)
		b.rod(p.metal, Vector3(side * 0.2, -0.3, 0.02), Vector3(side * 0.2, 1.3, 0.02), 0.035)
	for height: float in [-0.2, 0.62, 1.5]:
		b.box(p.frame, Vector3(1.0, 0.1, 0.1), MeshBuilder.place(0, height, 0), 0.02)
	for side: float in [-1.0, 1.0]:
		EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.083), [Vector2(side * 0.5, -0.2), Vector2(side * 0.5, 0.62),
			Vector2(side * 0.5, 1.5)], 0.028)
	# Exhaust stacks.
	for side: float in [-1.0, 1.0]:
		b.rod(p.metal, Vector3(side * 0.68, -0.2, 0.14), Vector3(side * 0.68, 0.9, 0.04), 0.07)
		b.cylinder(p.frame, 0.09, 0.12, MeshBuilder.place(side * 0.68, 0.94, 0.04), 10)
	b.build(mast)
	for index in 3:
		var crate := boss.joint(torso, Vector3.ZERO)
		boss.j["crate%d" % index] = crate
		b.box(p.trim, Vector3(0.6, 0.48, 0.6), Transform3D.IDENTITY, 0.04)
		for x: float in [-0.2, 0.0, 0.2]:
			b.box(p.frame, Vector3(0.05, 0.4, 0.62), MeshBuilder.place(x, 0, 0), 0.006)
			b.box(p.frame, Vector3(0.62, 0.4, 0.05), MeshBuilder.place(0, 0, x), 0.006)
		for y: float in [-0.23, 0.23]:
			b.box(p.metal, Vector3(0.64, 0.06, 0.64), MeshBuilder.place(0, y, 0), 0.012)
		b.box(p.accent, Vector3(0.26, 0.14, 0.64), Transform3D.IDENTITY, 0.012)
		b.build(crate)
