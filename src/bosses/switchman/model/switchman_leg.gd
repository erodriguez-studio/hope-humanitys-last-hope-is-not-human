class_name SwitchmanLeg
## A short thigh, a tall slab of a shin with a drive wheel behind it and a coil beside it, and a broad
## stepped foot. `wheel<n>` rolls.

const WHEEL := 0.45


static func build(b: MeshBuilder, boss: SwitchmanVisual, hips: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	MechaGait.joints(boss, hips, index, Vector3(side * 0.62, -0.02, 0), SwitchmanModel.THIGH, SwitchmanModel.SHIN)
	var hip := boss.j["leg%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.14, 0.34)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -SwitchmanModel.THIGH, 0), 0.15)
	EnemyParts.piston(b, p, Vector3(side * 0.19, -0.02, -0.06), Vector3(side * 0.19, -SwitchmanModel.THIGH, -0.06), 0.065)
	BossBlocks.block(b, p.armor, Vector3(0.42, 0.36, 0.44), MeshBuilder.place(0, -0.2, 0.06), 0.06)
	b.build(hip)

	var knee := boss.j["knee%d" % index]
	MechaParts.axle(b, p, Vector3.ZERO, 0.17, 0.48)
	BossBlocks.block(b, p.armor, Vector3(0.52, 1.02, 0.46), MeshBuilder.place(0, -0.28, 0.1), 0.07)
	BossBlocks.block(b, boss.stripe, Vector3(0.532, 0.11, 0.472), MeshBuilder.place(0, -0.08, 0.1), 0.012)
	BossBlocks.block(b, p.armor, Vector3(0.4, 0.2, 0.12), MeshBuilder.place(0, 0.12, 0.36), 0.06)
	BossBlocks.block(b, p.armor, Vector3(0.34, 0.46, 0.05), MeshBuilder.place(0, -0.46, 0.345), 0.04)
	for x: float in [-0.12, 0.12]:
		for y: float in [-0.64, -0.29]:
			BossBlocks.rivet(b, p.metal, MeshBuilder.place(x, y, 0.375))
	BossBlocks.block(b, p.frame, Vector3(0.32, 0.82, 0.22), MeshBuilder.place(0, -0.48, -0.16), 0.05)
	# The coil on the outer side.
	var coil := side * 0.33
	b.rod(p.metal, Vector3(coil, -0.42, 0), Vector3(coil, -0.98, 0), 0.04)
	for turn in 6:
		MechaParts.ring(b, p.trim, 0.078, 0.025, MeshBuilder.place(coil, -0.55 - turn * 0.068, 0), 10)
	for y: float in [-0.44, -0.96]:
		b.box(p.frame, Vector3(0.14, 0.08, 0.14), MeshBuilder.place(coil - side * 0.04, y, 0), 0.02)
	var axle := Vector3(0, -0.55, -0.42)
	for x: float in [-0.21, 0.21]:
		b.box(p.trim, Vector3(0.05, 0.13, 0.46), MeshBuilder.place(x, axle.y, -0.22), 0.012)
	b.build(knee)
	_wheel(b, boss, knee, axle, index)

	var ankle := boss.j["ankle%d" % index]
	var floor_at := -SwitchmanModel.SOLE
	MechaParts.axle(b, p, Vector3.ZERO, 0.13, 0.52)
	BossBlocks.block(b, p.trim, Vector3(0.36, 0.2, 0.36), MeshBuilder.place(0, -0.07, 0.02), 0.05)
	BossBlocks.block(b, p.frame, Vector3(0.62, 0.14, 0.72), MeshBuilder.place(0, floor_at + 0.17, 0.08), 0.05)
	BossBlocks.block(b, p.trim, Vector3(0.76, 0.12, 0.98), MeshBuilder.place(0, floor_at + 0.06, 0.1), 0.045)
	MechaParts.side(b, p.trim, [0.34, floor_at + 0.1, 0.62, floor_at + 0.1, 0.46, floor_at + 0.27, 0.34, floor_at + 0.27], 0.58)
	for x: float in [-0.27, 0.27]:
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(x, floor_at + 0.06, 0.595), 0.03)
	b.build(ankle)


static func _wheel(b: MeshBuilder, boss: SwitchmanVisual, knee: Node3D, at: Vector3, index: int) -> void:
	var p := boss.palette
	var wheel := boss.joint(knee, at)
	boss.j["wheel%d" % index] = wheel
	var lie := MeshBuilder.place(0, 0, 0, 0, 0, PI / 2.0)
	b.cylinder(p.frame, WHEEL, 0.2, lie, 24)
	for face: float in [-1.0, 1.0]:
		MechaParts.ring(b, p.metal, WHEEL * 0.85, 0.036, MeshBuilder.place(face * 0.1, 0, 0, 0, 0, PI / 2.0), 24)
		b.cylinder(p.trim, WHEEL * 0.62, 0.02, MeshBuilder.place(face * 0.105, 0, 0, 0, 0, PI / 2.0), 20)
		for spoke in 3:
			b.box(p.metal, Vector3(0.035, 0.065, WHEEL * 1.25), MeshBuilder.place(face * 0.125, 0, 0, 0, spoke * PI / 3.0), 0.008)
		b.cylinder(p.metal, 0.095, 0.07, MeshBuilder.place(face * 0.14, 0, 0, 0, 0, PI / 2.0), 10)
	b.build(wheel)
