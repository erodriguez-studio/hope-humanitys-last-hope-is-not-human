class_name CustodianLeg
## A long leg: a thin dark thigh, an olive shin faced in bronze and a square boot with a bronze toe. Two
## roots climb the left one.


static func build(b: MeshBuilder, boss: CustodianVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.31, -0.02, 0), CustodianModel.THIGH, CustodianModel.SHIN)
	var hip := boss.j["leg%d" % index]
	b.ball(p.frame, 0.12, MeshBuilder.place(0, 0, 0))
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -CustodianModel.THIGH, 0), 0.075)
	MechaParts.hull(b, p.armor, [Vector4(-0.68, 0.17, 0.2, 0.01), Vector4(-0.3, 0.25, 0.28, 0.01), Vector4(-0.08, 0.17, 0.2, 0)])
	MechaParts.hull(b, p.armor, [Vector4(-0.88, 0.17, 0.2, 0.02), Vector4(-0.72, 0.2, 0.24, 0.02)])
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.095, 0.23)
	b.box(p.frame, Vector3(0.18, 0.16, 0.12), MeshBuilder.place(0, -0.01, 0.1), 0.03)
	MechaParts.hull(b, p.accent, [Vector4(-0.68, 0.22, 0.26, 0), Vector4(-0.34, 0.36, 0.38, 0), Vector4(-0.1, 0.27, 0.3, 0)])
	# A bronze band across the top of the shin and a strip down its outer face.
	MechaParts.front(b, p.trim, [-0.13, -0.1, 0.13, -0.1, 0.16, -0.25, 0.02, -0.2, -0.16, -0.25], 0.06,
		MeshBuilder.place(0, 0, 0.17), side, 0.012)
	MechaParts.front(b, p.trim, [0.06, -0.2, 0.17, -0.26, 0.14, -0.5, 0.09, -0.66, 0.04, -0.62], 0.06,
		MeshBuilder.place(0, 0, 0.18), side, 0.012)
	EnemyParts.flank_bolts(b, p.metal, side * 0.178, [Vector2(-0.34, 0.08), Vector2(-0.34, -0.08)], 0.022)
	MechaParts.side(b, p.armor, [-0.12, -0.12, -0.24, -0.34, -0.12, -0.62], 0.2)
	if index == 1:
		var top := Vector3(0, 0.03, 0)
		var bottom := Vector3(0, -CustodianModel.SHIN, 0)
		CustodianFoliage.coil(b, boss.wood, top, bottom, 0.25, 1.9, 0.042)
		CustodianFoliage.coil(b, boss.wood, top, bottom, 0.235, 1.3, 0.028, PI)
		for spot: Array in [[Vector3(-0.27, -0.14, 0.08), 2.4], [Vector3(0.27, -0.02, 0.06), 0.8], [Vector3(0.28, -0.52, 0.1), 0.2],
				[Vector3(0.1, -0.6, 0.26), -0.6]]:
			CustodianFoliage.leaf(b, boss.leaf, spot[0], spot[1], 0.15)
			CustodianFoliage.leaf(b, boss.leaf, spot[0], spot[1] + 0.9, 0.11)
		CustodianFoliage.moss(b, boss.moss, Vector3(0.0, -0.24, 0.23), 0.19)
		CustodianFoliage.moss(b, boss.moss, Vector3(0.12, -0.66, 0.2), 0.15)
	b.build(knee)

	var ankle := boss.j["ankle%d" % index]
	var floor_at := -CustodianModel.SOLE
	MechaParts.axle(b, p, Vector3.ZERO, 0.075, 0.2)
	MechaParts.hull(b, p.armor, [Vector4(floor_at, 0.36, 0.48, 0.07), Vector4(floor_at + 0.17, 0.33, 0.4, 0.05),
		Vector4(-0.02, 0.21, 0.24, 0)])
	MechaParts.hull(b, p.trim, [Vector4(floor_at, 0.38, 0.2, 0.25), Vector4(floor_at + 0.11, 0.34, 0.17, 0.235)])
	EnemyParts.flank_bolts(b, p.metal, side * 0.174, [Vector2(floor_at + 0.1, -0.05), Vector2(floor_at + 0.1, 0.16)], 0.022)
	b.build(ankle)
