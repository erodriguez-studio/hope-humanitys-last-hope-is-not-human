class_name BulwarkLeg
## A heavy leg: armored thigh, a bladed knee guard, a flared shin with its heel nozzle and a clawed foot.


static func build(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette, index: int) -> void:
	var side := -1.0 if index == 0 else 1.0
	MechaParts.axle(b, p, Vector3.ZERO, 0.19, 0.3)
	b.rod(p.metal, Vector3.ZERO, Vector3(0, -BulwarkRig.UPPER, 0), 0.11)
	MechaParts.hull(b, p.trim, [Vector4(-0.58, 0.3, 0.34, 0), Vector4(-0.3, 0.46, 0.52, 0), Vector4(-0.06, 0.34, 0.38, 0)])
	b.box(p.accent, Vector3(0.05, 0.26, 0.18), MeshBuilder.place(side * 0.22, -0.3, 0), 0.012)
	EnemyParts.flank_bolts(b, p.metal, side * 0.246, [Vector2(-0.39, 0.06)], 0.022)
	b.build(rig.uppers[index])

	MechaParts.axle(b, p, Vector3.ZERO, 0.16, 0.38)
	b.rod(p.metal, Vector3.ZERO, Vector3(0, -BulwarkRig.LOWER, 0), 0.1)
	MechaParts.hull(b, p.armor, [Vector4(-0.68, 0.54, 0.62, 0), Vector4(-0.42, 0.48, 0.56, 0), Vector4(-0.14, 0.32, 0.36, 0)])
	MechaParts.side(b, p.accent, [0.14, 0.28, 0.34, 0.14, 0.38, -0.14, 0.26, -0.32, 0.16, -0.1], 0.26)
	MechaParts.side(b, p.armor, [0.1, 0.16, 0.26, 0.08, 0.3, -0.14, 0.16, -0.2], 0.4)
	b.box(p.trim, Vector3(0.57, 0.08, 0.65), MeshBuilder.place(0, -0.6, 0), 0.02)
	MechaParts.thruster(b, p, p.eye, MeshBuilder.place(0, -0.3, -0.34, 0, 0.45), 0.12, 0.24)
	EnemyParts.vent(b, p, MeshBuilder.place(side * 0.243, -0.4, -0.1, side * PI / 2.0), Vector2(0.2, 0.15), 4)
	EnemyParts.flank_bolts(b, p.metal, side * 0.286, [Vector2(-0.6, 0.22), Vector2(-0.6, -0.22)], 0.028)
	b.build(rig.lowers[index])

	MechaParts.axle(b, p, Vector3.ZERO, 0.12, 0.36)
	MechaParts.side(b, p.armor, [-0.3, 0.02, 0.16, 0.06, 0.44, -0.08, 0.44, -0.16, -0.3, -0.16], 0.5)
	MechaParts.side(b, p.frame, [-0.3, -0.13, 0.42, -0.13, 0.42, -0.18, -0.3, -0.18], 0.56, Transform3D.IDENTITY, 0.012)
	for toe in 3:
		var x := (toe - 1) * 0.18
		MechaParts.side(b, p.metal, [0.34, -0.04, 0.56, -0.1, 0.62, -0.18, 0.36, -0.18], 0.11, MeshBuilder.place(x, 0, 0), 0.012)
	MechaParts.side(b, p.trim, [-0.22, 0.0, -0.5, -0.18, -0.22, -0.18], 0.24)
	EnemyParts.flank_bolts(b, p.metal, side * 0.251, [Vector2(-0.06, -0.18), Vector2(-0.07, 0.18)], 0.032)
	b.build(rig.feet[index])
