class_name SwitchmanArm
## A boxed shoulder with its vent and livery band, a piston upper arm, a slab forearm and a three finger
## claw.

## Where the elbow hangs from the shoulder, out and down.
const ELBOW := Vector2(0.26, -0.96)
## A hooked finger seen from the side, as (forward, up) pairs; its mirror is the finger behind.
const FINGER: Array = [0.0, 0.05, 0.15, 0.03, 0.26, -0.12, 0.24, -0.32, 0.08, -0.48, 0.06, -0.35, 0.13, -0.26,
	0.12, -0.14, 0.0, -0.1]


static func build(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var arm := boss.joint(torso, Vector3(side * 1.14, 1.36, -0.06))
	boss.j["arm%d" % index] = arm
	MechaParts.axle(b, p, Vector3(-side * 0.24, 0, 0), 0.21, 0.3)
	b.ball(p.frame, 0.22, MeshBuilder.place(0, 0, 0))
	var out := side * 0.26
	BossBlocks.block(b, p.armor, Vector3(0.8, 0.66, 0.92), MeshBuilder.place(out, 0.04, 0), 0.09)
	BossBlocks.block(b, p.armor, Vector3(0.6, 0.1, 0.74), MeshBuilder.place(out + side * 0.02, 0.4, 0), 0.03)
	BossBlocks.block(b, boss.stripe, Vector3(0.815, 0.12, 0.938), MeshBuilder.place(out, -0.05, 0), 0.012)
	BossBlocks.block(b, p.frame, Vector3(0.52, 0.14, 0.62), MeshBuilder.place(out, -0.33, 0), 0.04)
	EnemyParts.vent(b, p, MeshBuilder.place(side * 0.67, 0.14, 0, side * PI / 2.0), Vector2(0.54, 0.22), 5)
	for x: float in [-0.27, 0.27]:
		for y: float in [-0.18, 0.22]:
			BossBlocks.rivet(b, p.metal, MeshBuilder.place(out + x, y, 0.462))
	var elbow_at := Vector3(side * ELBOW.x, ELBOW.y, 0)
	b.rod(p.frame, Vector3(side * 0.16, -0.25, -0.06), elbow_at, 0.13)
	EnemyParts.piston(b, p, Vector3(side * 0.3, -0.3, 0.17), elbow_at + Vector3(side * 0.03, 0.04, 0.17), 0.08)
	BossBlocks.block(b, p.armor, Vector3(0.3, 0.3, 0.32), MeshBuilder.place(side * 0.22, -0.56, -0.04), 0.04)
	MechaParts.cable(b, p.frame, Vector3(side * 0.02, -0.14, -0.3), Vector3(side * 0.02, -0.55, -0.4),
		Vector3(side * 0.18, -0.8, -0.34), elbow_at + Vector3(0, 0, -0.18), 0.05)
	b.build(arm)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow%d" % index] = elbow
	MechaParts.axle(b, p, Vector3.ZERO, 0.16, 0.42)
	BossBlocks.block(b, p.armor, Vector3(0.48, 0.58, 0.52), MeshBuilder.place(0, -0.37, 0.01), 0.06)
	BossBlocks.block(b, boss.stripe, Vector3(0.492, 0.1, 0.532), MeshBuilder.place(0, -0.34, 0.01), 0.012)
	BossBlocks.block(b, p.armor, Vector3(0.1, 0.34, 0.3), MeshBuilder.place(side * 0.26, -0.34, 0), 0.04)
	b.cylinder(p.frame, 0.14, 0.18, MeshBuilder.place(0, -0.7, 0), 12)
	MechaParts.ring(b, p.metal, 0.15, 0.022, MeshBuilder.place(0, -0.7, 0))
	BossBlocks.block(b, p.trim, Vector3(0.38, 0.2, 0.36), MeshBuilder.place(0, -0.85, 0), 0.07)
	MechaParts.axle(b, p, Vector3(0, -0.9, 0.08), 0.055, 0.4)
	MechaParts.axle(b, p, Vector3(0, -0.9, -0.08), 0.055, 0.3)
	for x: float in [-0.12, 0.12]:
		MechaParts.side(b, p.trim, FINGER, 0.11, MeshBuilder.place(x, -0.9, 0.08))
	var behind := []
	for i in range(0, FINGER.size(), 2):
		behind.append_array([-FINGER[i], FINGER[i + 1]])
	MechaParts.side(b, p.trim, behind, 0.14, MeshBuilder.place(0, -0.9, -0.08))
	b.build(elbow)
