class_name ArclightLeg
## A long slim leg: blue and grey plated thigh, a capped knee with its yellow tongue, a tapered shin and a
## two part foot.


static func build(b: MeshBuilder, boss: ArclightVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.32, -0.02, 0), ArclightModel.THIGH, ArclightModel.SHIN)
	# The stance: each leg leans out and its sole stays level.
	boss.j["leg%d" % index].rotation.z = side * ArclightModel.SPLAY
	boss.j["ankle%d" % index].rotation.z = -side * ArclightModel.SPLAY
	var hip := boss.j["leg%d" % index]
	b.ball(p.frame, 0.13, MeshBuilder.place(0, 0, 0))
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -ArclightModel.THIGH, 0), 0.11)
	MechaParts.front(b, p.armor, [0.02, -0.04, 0.2, -0.14, 0.22, -0.56, 0.1, -0.68, 0.04, -0.42], 0.34,
		MeshBuilder.place(side * 0.02, 0, 0), side, 0.045)
	BossBlocks.block(b, p.trim, Vector3(0.2, 0.46, 0.14), MeshBuilder.place(-side * 0.02, -0.5, 0.15), 0.065)
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.14, 0.38)
	BossBlocks.block(b, p.trim, Vector3(0.27, 0.19, 0.17), MeshBuilder.place(0, 0.06, 0.14), 0.055)
	MechaParts.front(b, p.accent, [-0.125, -0.02, 0.125, -0.02, 0.085, -0.22, -0.085, -0.22], 0.15,
		MeshBuilder.place(0, 0, 0.15), 1.0, 0.035)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -ArclightModel.SHIN, 0), 0.11)
	MechaParts.front(b, p.armor, [-0.16, -0.22, 0.16, -0.22, 0.25, -0.42, 0.15, -0.96, -0.15, -0.96, -0.25, -0.42], 0.4,
		MeshBuilder.place(0, 0, 0.02), 1.0, 0.08)
	BossBlocks.block(b, p.accent, Vector3(0.05, 0.3, 0.14), MeshBuilder.place(side * 0.245, -0.47, 0.02), 0.015)
	EnemyParts.piston(b, p, Vector3(0, -0.12, -0.24), Vector3(0, -0.92, -0.2), 0.055)
	b.build(knee)

	var ankle := boss.j["ankle%d" % index]
	var floor_at := -ArclightModel.SOLE
	BossBlocks.block(b, p.trim, Vector3(0.36, 0.2, 0.36), MeshBuilder.place(0, 0.07, 0.03), 0.08)
	MechaParts.axle(b, p, Vector3(0, -0.06, 0), 0.12, 0.38)
	BossBlocks.block(b, p.frame, Vector3(0.34, 0.2, 0.4), MeshBuilder.place(0, floor_at + 0.22, 0.05), 0.06)
	BossBlocks.block(b, p.frame, Vector3(0.56, 0.14, 0.8), MeshBuilder.place(0, floor_at + 0.07, 0.11), 0.055)
	MechaParts.side(b, p.trim, [0.14, floor_at + 0.1, 0.55, floor_at + 0.1, 0.48, floor_at + 0.22, 0.2, floor_at + 0.33], 0.5)
	BossBlocks.block(b, p.trim, Vector3(0.4, 0.11, 0.16), MeshBuilder.place(0, floor_at + 0.15, -0.23), 0.035)
	b.build(ankle)
