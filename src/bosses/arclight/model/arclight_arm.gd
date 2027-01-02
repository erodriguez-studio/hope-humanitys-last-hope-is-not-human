class_name ArclightArm
## A faceted shoulder with its hazard band, a thin upper arm, a boxed forearm and a three fingered hand
## whose lit tips arc into each other. `spark<n>a` and `spark<n>b` are two shapes of that arc.

const UPPER := 0.64
## The fingers, by the way each one spreads: one out to each side and one in front.
const FINGERS: Array[Vector3] = [Vector3(-1.0, 0, -0.15), Vector3(0, 0, 1.0), Vector3(1.0, 0, -0.15)]


static func build(b: MeshBuilder, boss: ArclightVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var arm := boss.joint(torso, Vector3(side * 0.84, 0.95, 0))
	boss.j["arm%d" % index] = arm
	MechaParts.axle(b, p, Vector3(-side * 0.2, 0, 0), 0.14, 0.24)
	b.ball(p.frame, 0.17, MeshBuilder.place(0, 0, 0))
	MechaParts.front(b, p.armor, [-0.24, -0.22, -0.24, 0.16, -0.1, 0.29, 0.14, 0.29, 0.29, 0.13, 0.29, -0.13, 0.19, -0.24],
		0.52, MeshBuilder.place(side * 0.06, 0, 0), side, 0.08)
	EnemyParts.stripes(b, p, MeshBuilder.place(side * 0.11, -0.11, 0.268), Vector2(0.36, 0.13), 3)
	BossBlocks.rivet(b, p.metal, MeshBuilder.place(-side * 0.1, -0.12, 0.262), 0.04)
	MechaParts.front(b, p.trim, [0.1, 0.27, 0.22, 0.48, 0.3, 0.44, 0.24, 0.23], 0.12, MeshBuilder.place(side * 0.05, 0, 0), side, 0.025)
	var elbow_at := Vector3(side * 0.12, -UPPER, 0)
	b.rod(p.frame, Vector3.ZERO, elbow_at, 0.095)
	BossBlocks.block(b, p.trim, Vector3(0.15, 0.34, 0.2), MeshBuilder.place(side * 0.14, -0.36, 0.02, 0, 0, side * 0.18), 0.045)
	EnemyParts.piston(b, p, Vector3(-side * 0.05, -0.16, 0.1), elbow_at + Vector3(-side * 0.04, 0.08, 0.1), 0.045)
	b.build(arm)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow%d" % index] = elbow
	MechaParts.axle(b, p, Vector3.ZERO, 0.13, 0.32)
	BossBlocks.block(b, p.trim, Vector3(0.17, 0.22, 0.18), MeshBuilder.place(side * 0.16, -0.08, 0.06, 0, 0, side * 0.25), 0.05)
	var x := side * 0.02
	BossBlocks.block(b, p.armor, Vector3(0.42, 0.42, 0.44), MeshBuilder.place(x, -0.32, 0), 0.07)
	BossBlocks.block(b, p.frame, Vector3(0.05, 0.26, 0.2), MeshBuilder.place(x + side * 0.215, -0.34, 0), 0.02)
	BossBlocks.block(b, p.frame, Vector3(0.2, 0.26, 0.03), MeshBuilder.place(x + side * 0.05, -0.34, 0.222), 0.03)
	b.cylinder(p.accent, 0.19, 0.09, MeshBuilder.place(x, -0.57, 0), 10)
	b.cylinder(p.metal, 0.17, 0.11, MeshBuilder.place(x, -0.67, 0), 16)
	MechaParts.ring(b, p.trim, 0.172, 0.018, MeshBuilder.place(x, -0.67, 0))
	b.cylinder(p.frame, 0.09, 0.14, MeshBuilder.place(x, -0.78, 0), 10)
	var tips: Array = []
	for way: Vector3 in FINGERS:
		var out := way.normalized()
		var base := Vector3(x, -0.79, 0) + out * 0.08
		var knuckle := Vector3(x, -0.99, 0) + out * 0.22
		var tip := Vector3(x, -1.16, 0) + out * 0.15
		b.rod(p.trim, base, knuckle, 0.036)
		b.ball(p.frame, 0.044, Transform3D(Basis.IDENTITY, knuckle))
		b.rod(p.trim, knuckle, tip, 0.028)
		b.ball(boss.shine("energy", 2.2), 0.042, Transform3D(Basis.IDENTITY, tip))
		tips.append(tip)
	b.build(elbow)
	for shape in 2:
		var spark := boss.joint(elbow, Vector3.ZERO)
		boss.j["spark%d%s" % [index, "ab"[shape]]] = spark
		ArclightBolt.build(b, boss.shine("energy", 2.4), tips, 0.045, index + shape * 2)
		b.build(spark)
