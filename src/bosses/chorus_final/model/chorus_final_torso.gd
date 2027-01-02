class_name ChorusFinalTorso
## Its chest with the gem, the pauldrons, the narrow waist with its orange cables and the hips.

## Height of the gem over the chest joint.
const GEM := 0.22


static func build(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	_chest(b, boss)
	_gem(b, boss)
	for index in 2:
		_pauldron(b, boss, index)
	_waist(b, boss)
	_hips(b, boss)


static func _chest(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(-0.1, 0.19, 0.16, 0), Vector4(0.08, 0.3, 0.21, 0), Vector4(0.22, 0.46, 0.24, -0.01),
		Vector4(0.33, 0.36, 0.2, -0.02), Vector4(0.39, 0.13, 0.11, -0.02)])
	var front := MeshBuilder.place(0, GEM, 0.132)
	for x: float in [-1.0, 1.0]:
		# The bezel that holds the gem.
		MechaParts.front(b, p.armor, [0.016, -0.205, 0.138, -0.03, 0.132, 0.095, 0.108, 0.17, 0.178, 0.235, 0.22, 0.12,
			0.194, -0.035, 0.044, -0.245], 0.05, front, x, 0.012)
		MechaParts.front(b, p.trim, [0.18, 0.08, 0.29, 0.135, 0.275, -0.005, 0.175, -0.11, 0.115, -0.21, 0.19, -0.04], 0.04,
			front * MeshBuilder.place(0, 0, -0.025, x * 0.3), x, 0.01)
		MechaParts.front(b, boss.crack_material, [0.178, -0.022, 0.25, 0.05, 0.247, 0.018, 0.182, -0.052], 0.02,
			front * MeshBuilder.place(0, 0, -0.004, x * 0.3), x, 0.002)
		# Prongs rising toward the shoulders.
		MechaParts.front(b, p.armor, [0.062, 0.115, 0.115, 0.2, 0.215, 0.28, 0.185, 0.17, 0.15, 0.1], 0.06,
			front * MeshBuilder.place(0, 0, -0.04), x, 0.01)
		EnemyParts.bolts(b, p.metal, front * MeshBuilder.place(0, 0, 0.027), [Vector2(x * 0.155, 0.13), Vector2(x * 0.165, -0.01)], 0.008)
		# Blades of plate down its back.
		MechaParts.front(b, p.trim, [0.04, 0.34, 0.2, 0.3, 0.18, 0.04, 0.08, -0.06], 0.05,
			MeshBuilder.place(0, 0, -0.14, x * -0.25), x, 0.01)
	MechaParts.front(b, p.armor, [0.0, -0.285, 0.102, -0.155, 0.082, -0.12, 0.0, -0.215, -0.082, -0.12, -0.102, -0.155], 0.05,
		front * MeshBuilder.place(0, 0, 0.012), 1.0, 0.01)
	MechaParts.front(b, p.metal, [0.0, 0.205, 0.05, 0.16, 0.0, 0.185, -0.05, 0.16], 0.03, front, 1.0, 0.004)
	b.box(p.metal, Vector3(0.07, 0.34, 0.06), MeshBuilder.place(0, 0.14, -0.145), 0.008)
	b.build(boss.j["chest"])


static func _gem(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var gem := boss.joint(boss.j["chest"], Vector3(0, GEM, 0.162))
	boss.j["gem"] = gem
	MechaParts.front(b, boss.gem_material, [0.0, 0.152, 0.108, 0.0, 0.0, -0.148, -0.108, 0.0], 0.02, Transform3D.IDENTITY,
		1.0, 0.002, 0.05)
	MechaParts.front(b, boss.shine("eye", 2.8), [0.0, 0.07, 0.044, 0.004, 0.0, -0.064, -0.044, 0.004], 0.01,
		MeshBuilder.place(0, 0, 0.052), 1.0, 0.002, 0.016)
	b.build(gem)
	# The light it throws around itself.
	boss.j["gem_halo"] = boss.joint(gem, Vector3(0, 0, 0.03))
	Shapes.sphere(boss.j["gem_halo"], 0.2, Vector3.ZERO, CelMaterials.beam(boss.tone("energy"), 0.02))


static func _pauldron(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var x := ChorusFinalModel.side(index)
	MechaParts.front(b, p.armor, [-0.085, 0.035, 0.02, 0.145, 0.14, 0.12, 0.33, 0.235, 0.27, 0.07, 0.215, -0.05,
		0.1, -0.02, 0.0, -0.065], 0.15, Transform3D.IDENTITY, x, 0.045)
	# Roofed over, so that from its side it is a wedge and not a box.
	MechaParts.deck(b, p.armor, [x * -0.04, -0.1, x * 0.14, -0.12, x * 0.31, 0.0, x * 0.14, 0.12, x * -0.04, 0.1], 0.045,
		MeshBuilder.place(0, 0.115, 0, 0, 0, x * 0.28), 0.016)
	MechaParts.front(b, p.trim, [0.015, 0.12, 0.15, 0.3, 0.17, 0.11], 0.1, MeshBuilder.place(0, 0, -0.02), x, 0.012)
	MechaParts.front(b, p.trim, [0.035, -0.02, 0.2, -0.055, 0.165, -0.19, 0.075, -0.1], 0.12, Transform3D.IDENTITY, x, 0.016)
	MechaParts.front(b, p.metal, [0.19, 0.085, 0.33, 0.235, 0.25, 0.082], 0.165, Transform3D.IDENTITY, x, 0.006)
	ChorusFinalModel.crack(b, boss.crack_material, [Vector3(x * 0.02, 0.11, 0.078), Vector3(x * 0.075, 0.055, 0.078),
		Vector3(x * 0.05, 0.025, 0.078), Vector3(x * 0.115, -0.012, 0.078), Vector3(x * 0.17, -0.03, 0.076)])
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.078), [Vector2(x * 0.15, 0.07), Vector2(x * -0.02, 0.01)], 0.011)
	b.build(boss.j["pauldron%d" % index])


static func _waist(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	b.cylinder(p.frame, 0.062, 0.34, MeshBuilder.place(0, 0.08, -0.01), 8)
	for step in 3:
		b.cylinder(p.trim, 0.092 - step * 0.004, 0.036, MeshBuilder.place(0, 0.0 + step * 0.072, -0.01), 8)
	MechaParts.front(b, p.trim, [0.0, -0.11, 0.046, -0.02, 0.062, 0.14, 0.0, 0.19, -0.062, 0.14, -0.046, -0.02], 0.035,
		MeshBuilder.place(0, 0, 0.082), 1.0, 0.008)
	b.box(boss.crack_material, Vector3(0.012, 0.13, 0.008), MeshBuilder.place(0, 0.05, 0.103), 0.002)
	for x: float in [-1.0, 1.0]:
		MechaParts.cable(b, p.accent, Vector3(x * 0.105, 0.23, 0.085), Vector3(x * 0.17, 0.11, 0.11),
			Vector3(x * 0.03, 0.01, 0.095), Vector3(x * 0.115, -0.12, 0.08), 0.014)
		MechaParts.cable(b, p.frame, Vector3(x * 0.15, 0.2, 0.0), Vector3(x * 0.2, 0.08, 0.0),
			Vector3(x * 0.1, 0.0, 0.0), Vector3(x * 0.15, -0.11, 0.0), 0.022)
	b.build(boss.j["spine"])


static func _hips(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(-0.11, 0.17, 0.15, 0), Vector4(0.02, 0.35, 0.2, 0), Vector4(0.1, 0.22, 0.16, 0)])
	MechaParts.front(b, p.armor, [0.0, 0.065, 0.07, 0.112, 0.145, 0.092, 0.092, -0.06, 0.036, -0.14, 0.0, -0.31,
		-0.036, -0.14, -0.092, -0.06, -0.145, 0.092, -0.07, 0.112], 0.055, MeshBuilder.place(0, 0, 0.108), 1.0, 0.012)
	MechaParts.front(b, boss.crack_material, [0.0, 0.05, 0.028, 0.012, 0.0, -0.06, -0.028, 0.012], 0.02,
		MeshBuilder.place(0, 0, 0.136), 1.0, 0.003)
	for x: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.105, 0.115, 0.245, 0.082, 0.285, -0.055, 0.175, -0.135, 0.125, 0.0], 0.17,
			MeshBuilder.place(0, 0, 0.01), x, 0.02)
		MechaParts.front(b, boss.crack_material, [0.17, 0.035, 0.235, 0.012, 0.232, -0.012, 0.168, 0.01], 0.01,
			MeshBuilder.place(0, 0, 0.1), x, 0.001)
		EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.096), [Vector2(x * 0.2, -0.065)], 0.012)
	MechaParts.front(b, p.trim, [-0.13, 0.08, 0.13, 0.08, 0.09, -0.12, 0.0, -0.2, -0.09, -0.12], 0.04,
		MeshBuilder.place(0, 0, -0.11), 1.0, 0.01)
	b.build(boss.j["hips"])
