class_name ForemanWelder
## Its left arm: a cable fed laser welder ending in a copper tip.

## Where the tip sparks, from the elbow.
const TIP := Vector3(0.02, -1.45, 0)


static func build(b: MeshBuilder, boss: ForemanVisual, torso: Node3D) -> void:
	var p := boss.palette
	var arm := boss.joint(torso, Vector3(1.36, 1.58, -0.08))
	boss.j["arm1"] = arm
	b.ball(p.frame, 0.22, MeshBuilder.place(0, 0, 0))
	BossBlocks.block(b, p.armor, Vector3(0.66, 0.6, 0.74), MeshBuilder.place(0.18, 0.08, 0), 0.11)
	BossBlocks.block(b, p.armor, Vector3(0.48, 0.1, 0.58), MeshBuilder.place(0.2, 0.42, 0), 0.03)
	EnemyParts.stripes(b, p, MeshBuilder.place(0.18, 0.1, 0.378), Vector2(0.46, 0.17), 4)
	var elbow_at := Vector3(0.3, -0.82, 0)
	b.rod(p.frame, Vector3(0.14, -0.2, -0.04), elbow_at, 0.14)
	EnemyParts.piston(b, p, Vector3(0.18, -0.22, 0.17), elbow_at + Vector3(0, 0.05, 0.17), 0.075)
	MechaParts.cable(b, p.frame, Vector3(0.3, -0.16, -0.26), Vector3(0.72, -0.4, -0.3), Vector3(0.74, -0.8, -0.2),
		elbow_at + Vector3(0.12, -0.12, -0.18), 0.065)
	b.build(arm)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow1"] = elbow
	MechaParts.axle(b, p, Vector3.ZERO, 0.17, 0.44)
	BossBlocks.block(b, p.armor, Vector3(0.46, 0.46, 0.52), MeshBuilder.place(0.02, -0.29, 0), 0.08)
	BossBlocks.block(b, p.ink, Vector3(0.24, 0.11, 0.03), MeshBuilder.place(0.02, -0.22, 0.27), 0.025)
	b.box(boss.shine("energy", 1.8), Vector3(0.17, 0.045, 0.02), MeshBuilder.place(0.02, -0.22, 0.29), 0.006)
	b.cylinder(p.accent, 0.14, 0.13, MeshBuilder.place(0.02, -0.6, 0), 14)
	b.cylinder(p.frame, 0.12, 0.26, MeshBuilder.place(0.02, -0.76, 0), 12)
	b.cylinder(p.metal, 0.075, 0.3, MeshBuilder.place(0.02, -0.99, 0), 10)
	for height: float in [-0.92, -1.04]:
		MechaParts.ring(b, p.trim, 0.095, 0.024, MeshBuilder.place(0.02, height, 0), 12)
	b.cylinder(boss.copper, 0.045, 0.18, MeshBuilder.place(0.02, -1.2, 0), 10)
	b.loft(boss.copper, [Vector4(-1.43, 0.012, 0.012, 0), Vector4(-1.28, 0.038, 0.038, 0)], 8, MeshBuilder.place(0.02, 0, 0))
	b.ball(boss.shine("energy", 2.4), 0.032, Transform3D(Basis.IDENTITY, TIP))
	MechaParts.cable(b, p.frame, Vector3(0.24, -0.1, -0.14), Vector3(0.54, -0.34, -0.2), Vector3(0.42, -0.86, -0.08),
		Vector3(0.08, -0.92, 0), 0.045)
	b.build(elbow)
	boss.beam("weld", elbow, TIP, 3.4, 0.055, boss.tone("energy"))
	# Out of the nozzle, which runs down the forearm, not along the joint's front.
	boss.j["weld"].rotation.x = PI / 2.0
