class_name CustodianTorso
## Its tabard and skirt blades, the thin waist, the chest that frames the amber core, a collar of fins and
## the helmet with its halo.

## Height of the core above the torso joint.
const CORE := 0.74


static func build(b: MeshBuilder, boss: CustodianVisual, hips: Node3D, torso: Node3D) -> void:
	_skirt(b, boss, hips)
	_chest(b, boss, torso)
	_core(b, boss, torso)
	_head(b, boss, torso)


static func _skirt(b: MeshBuilder, boss: CustodianVisual, hips: Node3D) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(-0.14, 0.28, 0.26, 0), Vector4(0.08, 0.48, 0.32, 0)])
	b.box(p.frame, Vector3(0.56, 0.08, 0.38), MeshBuilder.place(0, 0.08, 0), 0.02)
	# The long bronze tabard and its mark.
	MechaParts.front(b, p.trim, [-0.13, 0.11, 0.13, 0.11, 0.1, -0.32, 0.13, -0.4, 0.0, -0.73, -0.13, -0.4, -0.1, -0.32], 0.06,
		MeshBuilder.place(0, 0, 0.26, 0, -0.06), 1.0, 0.022, 0.015)
	for height: float in [-0.14, -0.38]:
		for way: float in [-1.0, 1.0]:
			b.box(p.frame, Vector3(0.1, 0.022, 0.02), MeshBuilder.place(way * 0.033, height, 0.31 - height * 0.04, 0, 0, way * 0.75), 0.004)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.accent, [0.13, 0.19, 0.36, 0.2, 0.33, 0.01, 0.2, -0.04], 0.12, MeshBuilder.place(0, 0, 0.18), side, 0.02)
		MechaParts.front(b, p.armor, [0.09, 0.06, 0.3, -0.02, 0.31, -0.44, 0.15, -0.62], 0.08, MeshBuilder.place(0, 0, 0.19), side, 0.02)
		MechaParts.front(b, p.accent, [0.3, 0.03, 0.48, -0.06, 0.63, -0.6, 0.5, -0.85, 0.34, -0.46], 0.2,
			MeshBuilder.place(0, 0, 0.04), side, 0.03)
		MechaParts.front(b, p.trim, [0.3, 0.07, 0.49, -0.02, 0.63, -0.45, 0.55, -0.5, 0.43, -0.11, 0.3, -0.05], 0.24,
			MeshBuilder.place(0, 0, 0.05), side, 0.012)
	MechaParts.front(b, p.armor, [-0.26, 0.08, 0.26, 0.08, 0.34, -0.5, 0.0, -0.82, -0.34, -0.5], 0.08,
		MeshBuilder.place(0, 0, -0.24, 0, 0.14), 1.0, 0.025)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.242), [Vector2(-0.25, 0.14), Vector2(0.25, 0.14)], 0.022)
	b.build(hips)


static func _chest(b: MeshBuilder, boss: CustodianVisual, torso: Node3D) -> void:
	var p := boss.palette
	for step in 4:
		b.cylinder(p.frame, 0.2 - (step % 2) * 0.055, 0.085, MeshBuilder.place(0, 0.03 + step * 0.095, -0.03), 8)
	MechaParts.hull(b, p.armor, [Vector4(0.34, 0.42, 0.3, -0.08), Vector4(0.56, 0.8, 0.44, -0.08),
		Vector4(1.12, 0.86, 0.42, -0.1), Vector4(1.22, 0.54, 0.3, -0.12)])
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.accent, [0.34, 1.18, 0.52, 1.06, 0.5, 0.66, 0.34, 0.34, 0.28, 0.56], 0.32,
			MeshBuilder.place(0, 0, 0.04), side, 0.04)
		# The collar: three fins a side, standing behind the head.
		for fin: Array in [[p.trim, [0.1, 1.2, 0.24, 1.2, 0.3, 1.76], -0.16], [p.accent, [0.2, 1.14, 0.36, 1.12, 0.52, 1.72], -0.2],
				[p.trim, [0.3, 1.08, 0.44, 1.04, 0.66, 1.46], -0.14]]:
			MechaParts.front(b, fin[0], fin[1], 0.08, MeshBuilder.place(0, 0, fin[2], side * 0.22), side, 0.018)
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.413, 0.76, -0.2, side * PI / 2.0), Vector2(0.15, 0.28), 5)
	# The bronze frame of the core, with its corner brackets.
	b.box(p.frame, Vector3(0.6, 0.66, 0.08), MeshBuilder.place(0, CORE, 0.22), 0.02)
	for way: float in [-1.0, 1.0]:
		b.box(p.trim, Vector3(0.64, 0.085, 0.14), MeshBuilder.place(0, CORE + way * 0.355, 0.27), 0.025)
		b.box(p.trim, Vector3(0.085, 0.66, 0.13), MeshBuilder.place(way * 0.32, CORE, 0.27), 0.025)
		for rise: float in [-1.0, 1.0]:
			b.box(p.trim, Vector3(0.17, 0.075, 0.18), MeshBuilder.place(way * 0.31, CORE + rise * 0.38, 0.28), 0.018)
			b.box(p.trim, Vector3(0.075, 0.17, 0.18), MeshBuilder.place(way * 0.355, CORE + rise * 0.33, 0.28), 0.018)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.342), [Vector2(-0.17, CORE + 0.355), Vector2(0.17, CORE + 0.355),
		Vector2(-0.17, CORE - 0.355), Vector2(0.17, CORE - 0.355)], 0.022)
	b.box(CelMaterials.glow(boss.tone("panel"), 1.0), Vector3(0.52, 0.58, 0.02), MeshBuilder.place(0, CORE, 0.265), 0.005)
	b.build(torso)


## The amber light and the sight drawn round it; it shatters as it dies.
static func _core(b: MeshBuilder, boss: CustodianVisual, torso: Node3D) -> void:
	var glow := boss.shine("energy", 1.5)
	var core := boss.joint(torso, Vector3(0, CORE, 0.28))
	boss.j["glass"] = core
	b.ball(boss.shine("energy", 2.3), 0.075, Transform3D.IDENTITY)
	b.ball(CelMaterials.beam(boss.tone("energy"), 0.2), 0.15, Transform3D.IDENTITY)
	var flat := MeshBuilder.place(0, 0, 0.0, 0, PI / 2.0)
	MechaParts.ring(b, glow, 0.12, 0.009, flat, 24)
	MechaParts.ring(b, glow, 0.19, 0.007, flat, 28)
	for quarter in 4:
		var angle := TAU * quarter / 4.0
		var out := Vector3(sin(angle), cos(angle), 0)
		b.rod(glow, out * 0.16, out * 0.25, 0.006, 4)
	for way: float in [-1.0, 1.0]:
		b.box(glow, Vector3(0.048, 0.048, 0.012), MeshBuilder.place(0, way * 0.24, 0, 0, 0, PI / 4.0), 0.002)
	b.build(core)


static func _head(b: MeshBuilder, boss: CustodianVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 1.2, -0.02))
	head.scale = Vector3.ONE * 1.12
	boss.j["head"] = head
	b.cylinder(p.frame, 0.085, 0.2, MeshBuilder.place(0, 0.03, 0), 8)
	MechaParts.hull(b, p.armor, [Vector4(0.12, 0.28, 0.32, 0.02), Vector4(0.3, 0.42, 0.42, 0), Vector4(0.48, 0.34, 0.36, -0.04),
		Vector4(0.57, 0.16, 0.2, -0.06)])
	MechaParts.front(b, p.trim, [-0.2, 0.29, -0.18, 0.41, -0.07, 0.48, 0.07, 0.48, 0.18, 0.41, 0.2, 0.29, 0.09, 0.32, -0.09, 0.32],
		0.1, MeshBuilder.place(0, 0, 0.18, 0, -0.14), 1.0, 0.025, 0.02)
	b.box(p.ink, Vector3(0.3, 0.085, 0.05), MeshBuilder.place(0, 0.245, 0.2), 0.01)
	b.box(p.eye, Vector3(0.22, 0.032, 0.02), MeshBuilder.place(0, 0.25, 0.228), 0.004)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.025, 0.19, 0.19, 0.21, 0.15, 0.07, 0.025, -0.03], 0.1,
			MeshBuilder.place(0, 0, 0.16, side * 0.25), side, 0.02)
	MechaParts.ring(b, p.trim, 0.32, 0.022, MeshBuilder.place(0, 0.48, -0.24, 0, PI / 2.0), 30)
	for angle: float in [-1.9, -0.9, 0.9, 1.9]:
		b.box(p.trim, Vector3(0.09, 0.055, 0.06), MeshBuilder.place(sin(angle) * 0.32, 0.48 + cos(angle) * 0.32, -0.24, 0, 0, -angle), 0.012)
	EnemyParts.flank_bolts(b, p.metal, 0.197, [Vector2(0.24, -0.06), Vector2(0.34, 0.07)], 0.018, true)
	# A root has found its way over the helmet.
	CustodianFoliage.root(b, boss.wood, [Vector3(0.24, 0.12, -0.14), Vector3(0.27, 0.36, -0.02), Vector3(0.19, 0.55, 0.03),
		Vector3(0.28, 0.68, -0.02), Vector3(0.21, 0.76, -0.04)], 0.045, 0.018)
	CustodianFoliage.twig(b, boss, Vector3(0.27, 0.66, -0.02), Vector3(0.46, 0.72, 0.0))
	CustodianFoliage.leaf(b, boss.leaf, Vector3(0.21, 0.76, -0.04), 2.5, 0.14)
	CustodianFoliage.moss(b, boss.moss, Vector3(0.12, 0.56, 0.02), 0.17)
	b.build(head)
