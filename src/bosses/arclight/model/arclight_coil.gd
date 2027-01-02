class_name ArclightCoil
## One of the two Tesla coils on its back: a column in ceramic rings under a steel cap with its lit orb.
## `zap<n>a` and `zap<n>b` are two shapes of the lightning off it.


static func build(b: MeshBuilder, boss: ArclightVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 2.0)
	var side := -1.0 if index == 0 else 1.0
	var coil := boss.joint(torso, Vector3(side * 0.45, 1.16, -0.32))
	coil.rotation = Vector3(-0.04, 0, -side * 0.1)
	boss.j["coil%d" % index] = coil
	BossBlocks.block(b, p.frame, Vector3(0.34, 0.18, 0.34), MeshBuilder.place(0, -0.08, 0), 0.06)
	b.cylinder(p.frame, 0.23, 0.2, MeshBuilder.place(0, 0.08, 0), 16)
	MechaParts.ring(b, p.trim, 0.225, 0.038, MeshBuilder.place(0, 0.18, 0), 24)
	b.cylinder(p.frame, 0.12, 0.74, MeshBuilder.place(0, 0.54, 0), 14)
	for strip in 4:
		var angle := TAU * (strip + 0.5) / 4.0
		b.box(boss.shine("energy", 0.7), Vector3(0.014, 0.62, 0.014), MeshBuilder.place(sin(angle) * 0.122, 0.55, cos(angle) * 0.122), 0.002)
	for step in 5:
		# Each a disc with a rounded rim.
		var at := 0.3 + step * 0.132
		var rim := 0.255 - step * 0.006
		b.loft(boss.ceramic, [Vector4(at - 0.045, rim - 0.045, rim - 0.045, 0), Vector4(at - 0.022, rim, rim, 0),
			Vector4(at + 0.022, rim, rim, 0), Vector4(at + 0.045, rim - 0.045, rim - 0.045, 0)], 28, Transform3D.IDENTITY, true)
	b.cylinder(glow, 0.15, 0.05, MeshBuilder.place(0, 0.95, 0), 24)
	b.loft(p.metal, [Vector4(0.97, 0.22, 0.22, 0), Vector4(1.01, 0.31, 0.31, 0), Vector4(1.1, 0.31, 0.31, 0),
		Vector4(1.14, 0.23, 0.23, 0)], 24)
	b.ball(glow, 0.14, MeshBuilder.place(0, 1.18, 0))
	b.build(coil)
	var top := Vector3(0, 1.24, 0)
	for shape in 2:
		var zap := boss.joint(coil, Vector3.ZERO)
		boss.j["zap%d%s" % [index, "ab"[shape]]] = zap
		var reach := 0.44 if shape == 0 else 0.34
		ArclightBolt.build(b, boss.shine("energy", 2.4), [Vector3(-reach, 1.2 + shape * 0.1, 0.05), top,
			Vector3(reach, 1.3 - shape * 0.12, -0.04)], 0.06, index * 2 + shape)
		b.build(zap)
