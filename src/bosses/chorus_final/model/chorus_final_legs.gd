class_name ChorusFinalLegs
## Its long legs: plated thighs, round lit knees, pointed shins and heeled feet.


static func build(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	_thigh(b, boss, index)
	_shin(b, boss, index)
	_foot(b, boss, index)


static func _thigh(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var x := ChorusFinalModel.side(index)
	var long := ChorusFinalModel.THIGH
	b.ball(p.frame, 0.09, Transform3D.IDENTITY)
	ChorusFinalArms._disc(b, boss, Vector3.ZERO, 0.062, 0.2)
	b.loft(p.frame, [Vector4(-0.02, 0.085, 0.09, 0), Vector4(-0.3, 0.075, 0.08, 0), Vector4(-long, 0.045, 0.05, 0)], 7)
	MechaParts.front(b, p.armor, [-0.025, -0.075, 0.105, -0.05, 0.132, -0.29, 0.07, -0.6, 0.0, -0.68, -0.042, -0.45,
		-0.052, -0.21], 0.09, MeshBuilder.place(0, 0, 0.048), x, 0.016)
	MechaParts.front(b, p.trim, [0.08, -0.04, 0.155, -0.02, 0.14, -0.34, 0.095, -0.44], 0.12, MeshBuilder.place(0, 0, -0.01), x, 0.012)
	ChorusFinalModel.crack(b, boss.crack_material, [Vector3(x * 0.1, -0.17, 0.097), Vector3(x * 0.05, -0.23, 0.097),
		Vector3(x * 0.07, -0.29, 0.097), Vector3(x * 0.025, -0.36, 0.097), Vector3(x * 0.035, -0.45, 0.097)])
	b.box(boss.crack_material, Vector3(0.014, 0.15, 0.008), MeshBuilder.place(x * -0.02, -0.33, 0.097), 0.002)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.095), [Vector2(x * 0.07, -0.1), Vector2(x * 0.03, -0.56)], 0.011)
	MechaParts.side(b, p.armor, [-0.05, -0.12, -0.13, -0.24, -0.08, -0.52, -0.04, -0.45], 0.08, Transform3D.IDENTITY, 0.012)
	b.build(boss.j["thigh%d" % index])


static func _shin(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var x := ChorusFinalModel.side(index)
	var long := ChorusFinalModel.SHIN
	ChorusFinalArms._disc(b, boss, Vector3.ZERO, 0.086, 0.15)
	b.loft(p.frame, [Vector4(-0.08, 0.05, 0.06, -0.01), Vector4(-0.3, 0.072, 0.092, -0.028), Vector4(-0.75, 0.046, 0.052, -0.008),
		Vector4(-long, 0.034, 0.038, 0)], 7)
	MechaParts.front(b, p.armor, [0.0, -0.09, 0.07, -0.2, 0.08, -0.36, 0.042, -0.8, 0.062, -0.93, 0.0, -0.86,
		-0.062, -0.93, -0.042, -0.8, -0.08, -0.36, -0.07, -0.2], 0.055, MeshBuilder.place(0, 0, 0.062), 1.0, 0.014, 0.022)
	b.box(boss.crack_material, Vector3(0.012, 0.15, 0.016), MeshBuilder.place(x * 0.078, -0.42, 0.018, 0, 0, x * 0.07), 0.003)
	MechaParts.side(b, p.trim, [-0.07, -0.1, -0.15, -0.16, -0.12, -0.5, -0.07, -0.62], 0.055, Transform3D.IDENTITY, 0.01)
	EnemyParts.piston(b, p, Vector3(0, -0.13, -0.085), Vector3(0, -0.66, -0.06), 0.022)
	if index == 1:
		ChorusFinalModel.crack(b, boss.crack_material, [Vector3(-0.05, -0.24, 0.102), Vector3(-0.01, -0.31, 0.112),
			Vector3(-0.03, -0.37, 0.108), Vector3(0.01, -0.46, 0.105)], 0.005)
	b.build(boss.j["knee%d" % index])


static func _foot(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var x := ChorusFinalModel.side(index)
	b.ball(p.frame, 0.052, Transform3D.IDENTITY)
	MechaParts.ring(b, p.metal, 0.052, 0.014, MeshBuilder.place(0, 0.035, 0), 10)
	# The instep down to the toe, and the spike of its heel.
	MechaParts.side(b, p.armor, [-0.06, 0.035, 0.052, 0.035, 0.135, -0.08, 0.31, -0.165, 0.335, -0.2, 0.13, -0.2,
		0.04, -0.095, -0.06, -0.06], 0.12, Transform3D.IDENTITY, 0.014)
	MechaParts.side(b, p.trim, [-0.08, 0.0, -0.02, -0.055, -0.07, -0.2, -0.105, -0.2, -0.125, -0.02], 0.055,
		Transform3D.IDENTITY, 0.008)
	MechaParts.side(b, boss.crack_material, [0.085, -0.075, 0.2, -0.14, 0.195, -0.158, 0.082, -0.095], 0.128,
		Transform3D.IDENTITY, 0.002)
	b.box(p.metal, Vector3(0.018, 0.1, 0.06), MeshBuilder.place(x * 0.066, -0.015, 0.0), 0.004)
	b.build(boss.j["ankle%d" % index])
