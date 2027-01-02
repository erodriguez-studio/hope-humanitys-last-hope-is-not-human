class_name PortcullisLeg
## A leg of stacked blocks: an olive thigh between pistons, a grilled shin and a wide stepped foot.


static func build(b: MeshBuilder, boss: PortcullisVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.88, -0.02, 0), PortcullisModel.THIGH, PortcullisModel.SHIN)
	var hip := boss.j["leg%d" % index]
	b.ball(p.frame, 0.34, MeshBuilder.place(0, 0, 0))
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -PortcullisModel.THIGH, 0), 0.2)
	MechaParts.hull(b, p.trim, [Vector4(-0.94, 0.42, 0.6, 0.06), Vector4(-0.66, 0.62, 0.78, 0.08), Vector4(-0.22, 0.54, 0.62, 0.02)])
	for way: float in [-1.0, 1.0]:
		b.rod(p.metal, Vector3(way * 0.37, -0.34, 0.06), Vector3(way * 0.4, -1.06, 0.1), 0.07, 10)
		b.rod(p.frame, Vector3(way * 0.37, -0.22, 0.06), Vector3(way * 0.377, -0.46, 0.066), 0.115, 10)
	EnemyParts.flank_bolts(b, p.metal, side * 0.312, [Vector2(-0.66, 0.26), Vector2(-0.66, -0.2)], 0.045)
	PortcullisParts.rivet(b, p, Vector3(0, -0.36, 0.45))
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.27, 0.78)
	b.box(p.armor, Vector3(0.5, 0.28, 0.3), MeshBuilder.place(0, -0.08, 0.26), 0.06)
	MechaParts.hull(b, p.armor, [Vector4(-0.94, 0.98, 1.04, 0.02), Vector4(-0.52, 0.94, 1.0, 0.02), Vector4(-0.3, 0.6, 0.66, 0)])
	EnemyParts.flank_bolts(b, p.metal, side * 0.474, [Vector2(-0.56, 0.3), Vector2(-0.56, -0.3)], 0.05)
	EnemyParts.flank_bolts(b, p.metal, side * 0.487, [Vector2(-0.84, 0.33), Vector2(-0.84, -0.33)], 0.05)
	PortcullisParts.louvers(b, p, MeshBuilder.place(0, -0.62, 0.53), Vector2(0.44, 0.38), 5)
	MechaParts.front(b, p.trim, [0.42, -0.14, 0.66, -0.3, 0.68, -0.76, 0.46, -0.92], 0.66, Transform3D.IDENTITY, side, 0.06)
	MechaParts.front(b, p.trim, [0.42, -0.24, 0.56, -0.36, 0.54, -0.74, 0.42, -0.82], 0.5, Transform3D.IDENTITY, -side, 0.04)
	MechaParts.thruster(b, p, boss.shine("energy", 1.8), MeshBuilder.place(0, -0.42, -0.5, 0, 0.45), 0.19, 0.38)
	b.build(knee)

	_foot(b, boss, boss.j["ankle%d" % index], side)


static func _foot(b: MeshBuilder, boss: PortcullisVisual, ankle: Node3D, side: float) -> void:
	var p := boss.palette
	var floor_at := -PortcullisModel.SOLE
	MechaParts.axle(b, p, Vector3.ZERO, 0.22, 0.8)
	MechaParts.hull(b, boss.steel, [Vector4(floor_at + 0.28, 1.28, 1.46, 0.14), Vector4(floor_at + 0.5, 1.04, 1.16, 0.08),
		Vector4(0.1, 0.66, 0.72, 0)])
	b.box(p.frame, Vector3(1.3, 0.07, 1.56), MeshBuilder.place(0, floor_at + 0.29, 0.14), 0.015)
	b.box(boss.steel, Vector3(1.36, 0.28, 1.66), MeshBuilder.place(0, floor_at + 0.14, 0.14), 0.07)
	for way: float in [-1.0, 1.0]:
		for z: float in [-0.56, 0.86]:
			b.box(p.armor, Vector3(0.3, 0.36, 0.34), MeshBuilder.place(way * 0.6, floor_at + 0.18, z), 0.06)
		PortcullisParts.rivet(b, p, Vector3(way * 0.42, floor_at + 0.42, 0.84), 0.05)
	b.box(boss.steel, Vector3(0.86, 0.22, 0.2), MeshBuilder.place(0, floor_at + 0.33, 0.93, 0, -0.25), 0.04)
	PortcullisParts.slashes(b, p.accent, MeshBuilder.place(side * 0.14, floor_at + 0.33, 1.04, 0, -0.25), 0.12)
	b.build(ankle)
