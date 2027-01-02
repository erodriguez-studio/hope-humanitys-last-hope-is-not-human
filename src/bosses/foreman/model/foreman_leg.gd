class_name ForemanLeg
## A heavy leg with banded thigh and shin, pistons at the calf and a broad stepped foot.


static func build(b: MeshBuilder, boss: ForemanVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.7, -0.02, 0), ForemanModel.THIGH, ForemanModel.SHIN)
	var hip := boss.j["leg%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.17, 0.38)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -ForemanModel.THIGH, 0), 0.16)
	EnemyParts.piston(b, p, Vector3(side * 0.18, -0.02, -0.16), Vector3(side * 0.18, -ForemanModel.THIGH, -0.16), 0.07)
	BossBlocks.block(b, p.armor, Vector3(0.48, 0.46, 0.54), MeshBuilder.place(0, -0.34, 0.04), 0.08)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, -0.43, 0.318), Vector2(0.42, 0.14), 4)
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.19, 0.54)
	BossBlocks.block(b, p.armor, Vector3(0.38, 0.26, 0.14), MeshBuilder.place(0, 0.01, 0.3), 0.08)
	BossBlocks.block(b, p.armor, Vector3(0.56, 0.6, 0.62), MeshBuilder.place(0, -0.45, 0.02), 0.09)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, -0.32, 0.338), Vector2(0.48, 0.15), 5)
	for x: float in [-0.18, 0.18]:
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(x, -0.62, 0.33), 0.03)
	BossBlocks.block(b, p.frame, Vector3(0.44, 0.14, 0.5), MeshBuilder.place(0, -0.78, 0.02), 0.04)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -ForemanModel.SHIN, 0), 0.14)
	EnemyParts.piston(b, p, Vector3(side * 0.17, -0.02, -0.34), Vector3(side * 0.17, -0.72, -0.36), 0.075)
	b.build(knee)

	var ankle := boss.j["ankle%d" % index]
	var floor_at := -ForemanModel.SOLE
	MechaParts.axle(b, p, Vector3.ZERO, 0.14, 0.52)
	BossBlocks.block(b, p.trim, Vector3(0.4, 0.2, 0.42), MeshBuilder.place(0, -0.07, 0), 0.06)
	BossBlocks.block(b, p.frame, Vector3(0.66, 0.16, 0.78), MeshBuilder.place(0, floor_at + 0.18, 0.06), 0.05)
	BossBlocks.block(b, p.trim, Vector3(0.82, 0.12, 1.1), MeshBuilder.place(0, floor_at + 0.06, 0.12), 0.045)
	MechaParts.side(b, p.trim, [0.34, floor_at + 0.1, 0.7, floor_at + 0.1, 0.52, floor_at + 0.33, 0.34, floor_at + 0.33], 0.66)
	EnemyParts.vent(b, p, MeshBuilder.place(side * 0.345, floor_at + 0.18, 0.04, side * PI / 2.0), Vector2(0.44, 0.1), 3)
	for x: float in [-0.3, 0.3]:
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(x, floor_at + 0.06, 0.675), 0.032)
	b.build(ankle)
