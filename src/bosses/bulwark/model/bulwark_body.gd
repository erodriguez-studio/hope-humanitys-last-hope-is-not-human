class_name BulwarkBody
## Hips, the layered chest with its pauldrons and boosters, and the head.


static func build(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	_hips(b, rig, p)
	_torso(b, rig, p)
	_head(b, rig, p)


static func _hips(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	MechaParts.hull(b, p.frame, [Vector4(-0.18, 0.46, 0.4, 0), Vector4(0.12, 0.74, 0.52, 0)])
	MechaParts.front(b, p.armor, [-0.24, 0.1, 0.24, 0.1, 0.16, -0.26, 0.0, -0.44, -0.16, -0.26], 0.14,
		MeshBuilder.place(0, 0, 0.3, 0, -0.14), 1.0, 0.04, 0.04)
	b.box(p.accent, Vector3(0.18, 0.1, 0.06), MeshBuilder.place(0, 0.03, 0.41), 0.02)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.trim, [0.34, 0.14, 0.68, 0.04, 0.76, -0.4, 0.52, -0.5, 0.38, -0.2], 0.46,
			Transform3D.IDENTITY, side, 0.05)
		b.box(p.accent, Vector3(0.07, 0.08, 0.48), MeshBuilder.place(side * 0.68, -0.36, 0, 0, 0, side * 0.2), 0.015)
	for side: float in [-1.0, 1.0]:
		EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.232), [Vector2(side * 0.66, -0.02), Vector2(side * 0.52, 0.06)], 0.028)
	b.build(rig.hips)


static func _torso(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	for step in 3:
		b.box(p.frame, Vector3(0.44 + step * 0.06, 0.09, 0.4), MeshBuilder.place(0, 0.02 + step * 0.09, 0), 0.02)
	MechaParts.hull(b, p.armor, [Vector4(0.2, 0.66, 0.58, 0), Vector4(0.64, 1.22, 0.96, 0.04),
		Vector4(0.9, 1.14, 0.8, -0.06), Vector4(1.0, 0.72, 0.56, -0.08)])
	for side: float in [-1.0, 1.0]:
		# Pectoral plates and the collar that guards the head.
		MechaParts.front(b, p.trim, [0.08, 0.82, 0.52, 0.86, 0.5, 0.54, 0.2, 0.42, 0.08, 0.5], 0.1,
			MeshBuilder.place(0, 0, 0.53, side * 0.12, -0.08), side, 0.03, 0.03)
		MechaParts.front(b, p.armor, [0.2, 0.92, 0.44, 0.94, 0.5, 1.28, 0.34, 1.16], 0.5,
			MeshBuilder.place(0, 0, -0.04), side, 0.04)
		var chest := MeshBuilder.place(0, 0, 0.53, side * 0.12, -0.08) * MeshBuilder.place(0, 0, 0.06)
		EnemyParts.bolts(b, p.metal, chest, [Vector2(side * 0.45, 0.8), Vector2(side * 0.14, 0.8), Vector2(side * 0.44, 0.58)], 0.026)
		b.ball(p.frame, 0.22, MeshBuilder.place(side * 0.6, 0.68, 0))
		# Three stacked blades for a pauldron.
		for tier in 3:
			var lift := tier * 0.17
			var reach := 1.1 - tier * 0.1
			MechaParts.front(b, p.trim if tier == 1 else p.armor,
				[0.52, 0.66 + lift, 0.64, 0.84 + lift, reach, 0.9 + lift, reach + 0.1, 0.66 + lift, 0.66, 0.64 + lift],
				0.7 - tier * 0.12, Transform3D.IDENTITY, side, 0.045)
		# Bolts of the pauldron blades, on their faces and down their outer edges.
		for tier in 3:
			var lift := tier * 0.17
			var front := 0.35 - tier * 0.06
			EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, front), [Vector2(side * (1.03 - tier * 0.1), 0.75 + lift),
				Vector2(side * 0.72, 0.75 + lift)], 0.028)
			EnemyParts.flank_bolts(b, p.metal, side * (1.148 - tier * 0.1), [Vector2(0.78 + lift, 0.2 - tier * 0.05),
				Vector2(0.78 + lift, -0.2 + tier * 0.05)], 0.03)
		b.box(p.accent, Vector3(0.34, 0.035, 0.73), MeshBuilder.place(side * 0.83, 0.68, 0), 0.01)
		MechaParts.side(b, p.accent, [0.06, 1.24, -0.2, 1.28, -0.5, 1.56, -0.34, 1.2], 0.06, MeshBuilder.place(side * 0.82, 0, 0))
		# Boosters on its back.
		b.box(p.frame, Vector3(0.3, 0.5, 0.3), MeshBuilder.place(side * 0.34, 0.46, -0.52), 0.07)
		MechaParts.thruster(b, p, p.eye, MeshBuilder.place(side * 0.34, 0.22, -0.6, 0, 0.42), 0.15, 0.3)
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.34, 0.54, -0.68, PI), Vector2(0.2, 0.22), 4)
	MechaParts.front(b, p.frame, [-0.2, 0.5, 0.2, 0.5, 0.13, 0.26, -0.13, 0.26], 0.12, MeshBuilder.place(0, 0, 0.46), 1.0, 0.03)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0.39, 0.53), Vector2(0.24, 0.16), 4)
	MechaParts.front(b, p.accent, [-0.1, 0.84, 0.0, 0.74, 0.1, 0.84, 0.06, 0.62, -0.06, 0.62], 0.08,
		MeshBuilder.place(0, 0, 0.57), 1.0, 0.015)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, 0.19, 0.34, 0, 0.3), Vector2(0.5, 0.11), 5)
	b.build(rig.torso)


static func _head(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	MechaParts.hull(b, p.armor, [Vector4(-0.1, 0.38, 0.42, 0), Vector4(0.12, 0.48, 0.52, 0), Vector4(0.28, 0.26, 0.34, -0.04)])
	b.box(p.ink, Vector3(0.38, 0.1, 0.06), MeshBuilder.place(0, 0.08, 0.24), 0.012)
	p.add_lens(b, Vector3(0, 0.08, 0.285), 0.055)
	b.box(p.trim, Vector3(0.5, 0.07, 0.2), MeshBuilder.place(0, 0.17, 0.2, 0, 0.14), 0.02)
	MechaParts.front(b, p.frame, [-0.14, 0.02, 0.14, 0.02, 0.07, -0.13, -0.07, -0.13], 0.1,
		MeshBuilder.place(0, 0, 0.21), 1.0, 0.025, 0.03)
	MechaParts.side(b, p.accent, [0.14, 0.22, 0.26, 0.28, 0.02, 0.36, -0.3, 0.58, -0.14, 0.24], 0.06)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.accent, [0.2, 0.12, 0.52, 0.42, 0.24, 0.24], 0.05, MeshBuilder.place(0, 0, 0.02), side, 0.01)
		b.cylinder(p.metal, 0.08, 0.06, MeshBuilder.place(side * 0.24, 0.06, 0, 0, 0, PI / 2.0), 10)
	b.build(rig.head)
