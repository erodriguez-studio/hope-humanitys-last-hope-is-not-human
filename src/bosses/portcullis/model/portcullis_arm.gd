class_name PortcullisArm
## A two slab shoulder with its missile battery, twin pistons, a block of a forearm and a hand of three
## thick fingers.

const UPPER := 0.86


static func build(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var arm := boss.joint(torso, Vector3(side * 1.6, 1.42, 0))
	boss.j["arm%d" % index] = arm
	b.ball(p.frame, 0.4, MeshBuilder.place(0, 0, 0))
	MechaParts.front(b, p.armor, [-0.42, 0.28, 0.42, 0.36, 0.55, -0.1, -0.05, -0.44, -0.42, -0.22], 1.08,
		Transform3D.IDENTITY, side, 0.09)
	MechaParts.front(b, p.trim, [0.38, 0.4, 0.92, 0.32, 1.12, -0.08, 0.88, -0.48, 0.46, -0.14], 1.22,
		Transform3D.IDENTITY, side, 0.09)
	PortcullisParts.slashes(b, p.accent, MeshBuilder.place(side * 0.76, -0.08, 0.615), 0.17)
	for at: Vector2 in [Vector2(-0.22, 0.14), Vector2(0.24, 0.2), Vector2(0.24, -0.1)]:
		PortcullisParts.rivet(b, p, Vector3(side * at.x, at.y, 0.545))
	var elbow_at := Vector3(side * 0.16, -UPPER, 0.04)
	b.rod(p.frame, Vector3.ZERO, elbow_at, 0.17, 10)
	for way: float in [-1.0, 1.0]:
		var top := Vector3(side * 0.04 + way * 0.14, -0.26, 0.12)
		var low := Vector3(elbow_at.x + way * 0.14, elbow_at.y + 0.1, 0.14)
		b.rod(p.metal, top, low, 0.075, 10)
		b.rod(p.frame, top.lerp(low, 0.7), low, 0.105, 10)
	b.build(arm)
	_battery(b, boss, arm, index, side)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow%d" % index] = elbow
	_forearm(b, boss, side)
	b.build(elbow)
	_hand(b, boss, elbow, side)


static func _forearm(b: MeshBuilder, boss: PortcullisVisual, side: float) -> void:
	var p := boss.palette
	MechaParts.axle(b, p, Vector3.ZERO, 0.29, 0.66)
	MechaParts.hull(b, p.armor, [Vector4(-1.04, 0.66, 0.8, 0.04), Vector4(-0.62, 0.96, 1.02, 0.06), Vector4(-0.22, 0.8, 0.86, 0.02),
		Vector4(0.0, 0.42, 0.5, 0)], MeshBuilder.place(side * 0.26, 0, 0))
	MechaParts.front(b, p.trim, [0.58, -0.2, 0.9, -0.42, 0.84, -1.0, 0.52, -1.12, 0.62, -0.62], 0.86,
		MeshBuilder.place(0, 0, 0.02), side, 0.07)
	PortcullisParts.slashes(b, p.accent, MeshBuilder.place(side * 0.18, -0.6, 0.575), 0.15)
	PortcullisParts.louvers(b, p, MeshBuilder.place(side * 0.46, -0.78, 0.54, side * 0.1), Vector2(0.28, 0.24), 4)
	PortcullisParts.rivet(b, p, Vector3(side * 0.04, -0.34, 0.54))
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.452), [Vector2(side * 0.66, -0.42), Vector2(side * 0.68, -0.92)], 0.042)
	b.cylinder(p.frame, 0.24, 0.2, MeshBuilder.place(side * 0.24, -1.12, 0.04), 12)


static func _hand(b: MeshBuilder, boss: PortcullisVisual, elbow: Node3D, side: float) -> void:
	var p := boss.palette
	var wrist := boss.joint(elbow, Vector3(side * 0.23, -1.14, 0.04))
	wrist.scale = Vector3.ONE * 1.28
	b.box(p.armor, Vector3(0.44, 0.32, 0.54), MeshBuilder.place(0, -0.18, 0), 0.07)
	# The front finger hangs straight; the two behind curl in.
	b.box(p.armor, Vector3(0.19, 0.54, 0.18), MeshBuilder.place(side * 0.02, -0.46, 0.28, 0, -0.06), 0.035)
	for finger in 2:
		var base := MeshBuilder.place(side * 0.06, -0.32, 0.03 - finger * 0.24)
		b.cylinder(p.frame, 0.09, 0.18, base * MeshBuilder.place(0, 0, 0, 0, PI / 2.0), 10)
		b.box(p.metal, Vector3(0.2, 0.25, 0.18), base * MeshBuilder.place(0, -0.15, 0), 0.03)
		var middle := base * MeshBuilder.place(0, -0.3, 0, 0, 0, -side * 0.6)
		b.cylinder(p.frame, 0.075, 0.17, middle * MeshBuilder.place(0, 0, 0, 0, PI / 2.0), 10)
		b.box(p.metal, Vector3(0.18, 0.22, 0.17), middle * MeshBuilder.place(0, -0.13, 0), 0.028)
		var tip := middle * MeshBuilder.place(0, -0.26, 0, 0, 0, -side * 0.75)
		b.box(p.frame, Vector3(0.15, 0.18, 0.15), tip * MeshBuilder.place(0, -0.08, 0), 0.03)
	b.build(wrist)


static func _battery(b: MeshBuilder, boss: PortcullisVisual, arm: Node3D, index: int, side: float) -> void:
	var p := boss.palette
	var pod := boss.joint(arm, Vector3(side * 0.13, 0.8, -0.02))
	boss.j["pod%d" % index] = pod
	b.box(p.frame, Vector3(0.6, 0.3, 0.6), MeshBuilder.place(0, -0.42, -0.06), 0.06)
	b.box(p.trim, Vector3(1.16, 0.76, 0.92), Transform3D.IDENTITY, 0.14)
	b.box(p.frame, Vector3(0.98, 0.58, 0.07), MeshBuilder.place(0, -0.01, 0.46), 0.025)
	b.box(p.ink, Vector3(0.9, 0.5, 0.02), MeshBuilder.place(0, -0.01, 0.5), 0.008)
	for row in 2:
		for column in 3:
			var at := Vector3((column - 1) * 0.29, (row - 0.5) * 0.25 - 0.01, 0.51)
			b.cylinder(p.frame, 0.11, 0.07, MeshBuilder.place(at.x, at.y, at.z, 0, PI / 2.0), 12)
			EnemyParts.spike(b, p.armor, 0.11, 0.08, MeshBuilder.place(at.x, at.y, at.z + 0.02, 0, PI / 2.0))
			b.ball(p.accent, 0.024, MeshBuilder.place(at.x, at.y, at.z + 0.13))
	EnemyParts.flank_bolts(b, p.metal, side * 0.582, [Vector2(0.23, 0.3), Vector2(0.23, -0.3), Vector2(-0.23, 0.3),
		Vector2(-0.23, -0.3)], 0.04)
	PortcullisParts.slashes(b, p.accent, MeshBuilder.place(side * 0.585, -0.02, 0.06, side * PI / 2.0), 0.18)
	b.build(pod)
