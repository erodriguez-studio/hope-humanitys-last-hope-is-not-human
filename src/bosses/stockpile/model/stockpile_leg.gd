class_name StockpileLeg
## A short stout leg: a shin that widens into a boot, its drive wheel outside and a slab foot.


static func build(b: MeshBuilder, boss: StockpileVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.46, -0.02, 0), StockpileModel.THIGH, StockpileModel.SHIN)
	var hip := boss.j["leg%d" % index]
	b.ball(p.frame, 0.2, MeshBuilder.place(0, 0, 0))
	b.rod(p.metal, Vector3.ZERO, Vector3(0, -StockpileModel.THIGH, 0), 0.13)
	MechaParts.hull(b, p.trim, [Vector4(-0.42, 0.34, 0.4, 0), Vector4(-0.12, 0.44, 0.48, 0)])
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.18, 0.46)
	MechaParts.side(b, p.accent, [0.14, 0.22, 0.38, 0.1, 0.34, -0.2, 0.18, -0.24], 0.3)
	MechaParts.hull(b, p.armor, [Vector4(-0.64, 0.66, 0.78, 0), Vector4(-0.34, 0.54, 0.62, 0), Vector4(-0.08, 0.32, 0.38, 0.02)])
	b.box(p.trim, Vector3(0.69, 0.09, 0.81), MeshBuilder.place(0, -0.56, 0), 0.02)
	EnemyParts.vent(b, p, MeshBuilder.place(0, -0.34, 0.32, 0, -0.2), Vector2(0.3, 0.2), 4)
	var lie := MeshBuilder.place(side * 0.36, -0.42, -0.06, 0, 0, PI / 2.0)
	b.cylinder(p.frame, 0.26, 0.18, lie, 14)
	b.cylinder(p.metal, 0.15, 0.21, lie, 8)
	b.cylinder(p.accent, 0.06, 0.24, lie, 6)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.352), [Vector2(-0.21, -0.49), Vector2(0.21, -0.49)], 0.028)
	b.build(knee)

	var ankle := boss.j["ankle%d" % index]
	var floor_at := -StockpileModel.SOLE
	MechaParts.axle(b, p, Vector3.ZERO, 0.13, 0.42)
	MechaParts.side(b, p.trim, [-0.4, 0.0, 0.22, 0.08, 0.58, floor_at + 0.12, 0.58, floor_at, -0.4, floor_at], 0.62)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, floor_at + 0.07, 0.59), Vector2(0.56, 0.1), 5)
	b.build(ankle)
