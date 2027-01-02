class_name ChorusFinalBuster
## Its right forearm: a long drum of a cannon with bars of light on its face and a wide lit mouth.

## Where a shot leaves it, below the elbow.
const MUZZLE := -1.04


static func build(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 1.9)
	# The mount on the elbow.
	b.cylinder(p.trim, 0.075, 0.16, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO), 10)
	b.cylinder(p.frame, 0.12, 0.2, MeshBuilder.place(0, -0.13, 0), 10)
	b.loft(p.armor, [Vector4(-0.1, 0.11, 0.11, 0), Vector4(-0.24, 0.165, 0.165, 0)], 8)
	# The drum and the collars that bind it.
	b.cylinder(p.frame, 0.15, 0.5, MeshBuilder.place(0, -0.49, 0), 12)
	for height: float in [-0.27, -0.68]:
		b.cylinder(p.armor, 0.19, 0.075, MeshBuilder.place(0, height, 0), 10)
		MechaParts.ring(b, p.metal, 0.192, 0.012, MeshBuilder.place(0, height - 0.04, 0), 14)
		EnemyParts.collar(b, p.metal, MeshBuilder.place(0, height, 0), 0.19, 8, 0.013, 0.4)
	for turn: float in [-2.25, -1.05, 1.05, 2.25, PI]:
		var at := MeshBuilder.place(0, -0.475, 0, turn) * MeshBuilder.place(0, 0, 0.158)
		b.box(p.armor, Vector3(0.11, 0.31, 0.045), at, 0.014)
		b.box(p.trim, Vector3(0.055, 0.22, 0.03), at * MeshBuilder.place(0, 0, 0.03), 0.008)
	# Three bars of light on its face.
	b.box(p.ink, Vector3(0.16, 0.32, 0.02), MeshBuilder.place(0, -0.475, 0.155), 0.004)
	for step in 3:
		b.box(glow, Vector3(0.13, 0.055, 0.03), MeshBuilder.place(0, -0.38 - step * 0.095, 0.167), 0.008)
	# The mouth.
	b.loft(p.frame, [Vector4(-0.72, 0.15, 0.15, 0), Vector4(-0.88, 0.135, 0.135, 0)], 12)
	b.cylinder(p.armor, 0.168, 0.11, MeshBuilder.place(0, -0.89, 0), 10)
	MechaParts.ring(b, p.metal, 0.128, 0.027, MeshBuilder.place(0, -0.952, 0), 14)
	b.cylinder(glow, 0.108, 0.016, MeshBuilder.place(0, -0.95, 0), 14)
	b.cylinder(boss.shine("eye", 2.8), 0.055, 0.016, MeshBuilder.place(0, -0.958, 0), 10)
	for x: float in [-1.0, 1.0]:
		b.box(glow, Vector3(0.016, 0.085, 0.04), MeshBuilder.place(x * 0.166, -0.89, 0), 0.003)
		MechaParts.front(b, p.metal, [0.13, -0.18, 0.245, -0.34, 0.2, -0.5, 0.155, -0.4], 0.07, Transform3D.IDENTITY, x, 0.01)
	# Blades of plate over and under it, and the cables that feed it.
	MechaParts.side(b, p.trim, [0.14, -0.14, 0.25, -0.2, 0.22, -0.56, 0.16, -0.64, 0.17, -0.36], 0.05,
		MeshBuilder.place(0, 0, 0, PI), 0.01)
	for x: float in [-1.0, 1.0]:
		MechaParts.cable(b, p.accent, Vector3(x * 0.06, -0.02, 0.085), Vector3(x * 0.14, -0.1, 0.17),
			Vector3(x * 0.15, -0.22, 0.2), Vector3(x * 0.1, -0.3, 0.16), 0.014)
	# Heavier than the arm that holds it.
	b.build(boss.j["elbow0"]).scale = Vector3(1.08, 1.04, 1.08)
	boss.j["muzzle"] = boss.joint(boss.j["elbow0"], Vector3(0, MUZZLE, 0))
	# The charge that swells at its mouth.
	boss.j["charge"] = boss.joint(boss.j["muzzle"], Vector3(0, -0.06, 0))
	Shapes.sphere(boss.j["charge"], 0.17, Vector3.ZERO, CelMaterials.beam(boss.tone("energy"), 0.3))
	Shapes.sphere(boss.j["charge"], 0.07, Vector3.ZERO, boss.shine("eye", 2.6))
