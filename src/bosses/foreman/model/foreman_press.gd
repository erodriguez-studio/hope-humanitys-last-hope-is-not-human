class_name ForemanPress
## Its right arm: a boxed shoulder, twin pistons and the broad plate it presses with.


static func build(b: MeshBuilder, boss: ForemanVisual, torso: Node3D) -> void:
	var p := boss.palette
	var arm := boss.joint(torso, Vector3(-1.36, 1.58, -0.08))
	boss.j["arm0"] = arm
	b.ball(p.frame, 0.22, MeshBuilder.place(0, 0, 0))
	BossBlocks.block(b, p.armor, Vector3(0.8, 0.74, 0.86), MeshBuilder.place(-0.24, 0.08, 0), 0.13)
	BossBlocks.block(b, p.armor, Vector3(0.6, 0.11, 0.7), MeshBuilder.place(-0.26, 0.49, 0), 0.03)
	BossBlocks.block(b, p.frame, Vector3(0.58, 0.14, 0.64), MeshBuilder.place(-0.24, -0.34, 0), 0.03)
	EnemyParts.vent(b, p, MeshBuilder.place(-0.28, 0.1, 0.44), Vector2(0.48, 0.38), 6)
	EnemyParts.vent(b, p, MeshBuilder.place(-0.65, 0.1, 0, -PI / 2.0), Vector2(0.48, 0.3), 5)
	var elbow_at := Vector3(-0.46, -0.8, 0)
	b.rod(p.frame, Vector3(-0.2, -0.3, -0.08), elbow_at, 0.14)
	for z: float in [-0.19, 0.19]:
		EnemyParts.piston(b, p, Vector3(-0.14, -0.3, z), elbow_at + Vector3(0.05, 0.05, z), 0.085)
	b.build(arm)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow0"] = elbow
	MechaParts.axle(b, p, Vector3.ZERO, 0.19, 0.5)
	BossBlocks.block(b, p.armor, Vector3(0.56, 0.46, 0.56), MeshBuilder.place(-0.05, -0.22, 0), 0.08)
	BossBlocks.block(b, p.accent, Vector3(0.64, 0.15, 0.64), MeshBuilder.place(-0.05, 0.04, 0), 0.04)
	for z: float in [-0.2, 0.2]:
		EnemyParts.piston(b, p, Vector3(-0.24, -0.42, z), Vector3(-0.24, -0.94, z), 0.085)
	b.cylinder(p.frame, 0.16, 0.46, MeshBuilder.place(-0.1, -0.66, 0), 12)
	# The press: its carriage, the banded block and the pad.
	BossBlocks.block(b, p.frame, Vector3(0.88, 0.18, 0.76), MeshBuilder.place(-0.16, -0.95, 0.06), 0.05)
	BossBlocks.block(b, p.trim, Vector3(1.02, 0.26, 0.9), MeshBuilder.place(-0.16, -1.14, 0.06), 0.07)
	EnemyParts.stripes(b, p, MeshBuilder.place(-0.16, -1.14, 0.518), Vector2(0.78, 0.14), 6)
	EnemyParts.stripes(b, p, MeshBuilder.place(-0.678, -1.14, 0.06, -PI / 2.0), Vector2(0.66, 0.14), 5)
	BossBlocks.block(b, p.metal, Vector3(0.92, 0.09, 0.8), MeshBuilder.place(-0.16, -1.31, 0.06), 0.02)
	b.build(elbow)
