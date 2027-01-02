class_name BulwarkShield
## The tower shield: a horned slab with a raised keel, a lit vision slit, teeth along the floor and the
## grip and piston behind it.

const SLAB: Array = [-0.56, 0.66, -0.42, 0.94, -0.18, 0.76, 0.18, 0.76, 0.42, 0.94, 0.56, 0.66, 0.66, 0.2,
	0.54, -0.14, 0.62, -0.68, 0.3, -1.06, 0.0, -0.9, -0.3, -1.06, -0.62, -0.68, -0.54, -0.14, -0.66, 0.2]
const PANEL: Array = [-0.4, 0.52, 0.4, 0.52, 0.46, 0.18, 0.36, -0.14, 0.4, -0.62, 0.0, -0.8, -0.4, -0.62,
	-0.36, -0.14, -0.46, 0.18]


static func build(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	MechaParts.front(b, p.armor, SLAB, 0.15, Transform3D.IDENTITY, 1.0, 0.05)
	MechaParts.front(b, p.trim, PANEL, 0.05, MeshBuilder.place(0, 0, 0.09), 1.0, 0.025, 0.07)
	# Keel and chevrons.
	b.box(p.frame, Vector3(0.13, 1.14, 0.08), MeshBuilder.place(0, -0.1, 0.18), 0.025)
	for step in 2:
		var at := 0.2 - step * 0.22
		for side: float in [-1.0, 1.0]:
			MechaParts.front(b, p.accent, [0.0, at, 0.36, at + 0.19, 0.36, at + 0.06, 0.0, at - 0.13], 0.05,
				MeshBuilder.place(0, 0, 0.19), side, 0.012)
	# Vision slit.
	b.box(p.frame, Vector3(0.62, 0.15, 0.06), MeshBuilder.place(0, 0.65, 0.09), 0.02)
	b.box(p.eye, Vector3(0.48, 0.035, 0.02), MeshBuilder.place(0, 0.65, 0.125), 0.004)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, -0.52, 0.19), Vector2(0.56, 0.13), 5)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.accent, [0.44, 0.78, 0.52, 1.02, 0.82, 1.08, 0.66, 0.76, 0.6, 0.62], 0.08,
			MeshBuilder.place(0, 0, -0.02), side, 0.02)
		MechaParts.front(b, p.frame, [0.5, 0.26, 0.74, 0.12, 0.6, -0.28, 0.5, -0.12], 0.12, Transform3D.IDENTITY, side, 0.025)
		for tooth: float in [0.18, 0.42]:
			EnemyParts.spike(b, p.metal, 0.2, 0.06, MeshBuilder.place(side * tooth, -0.92 - (0.02 if tooth < 0.3 else 0.0), 0.02, 0, 0, PI))
		for y: float in [-0.66, -0.3, 0.16, 0.5]:
			b.ball(p.metal, 0.035, MeshBuilder.place(side * 0.47, y, 0.09))
	b.box(p.frame, Vector3(0.22, 0.6, 0.18), MeshBuilder.place(0, 0, -0.15), 0.05)
	EnemyParts.piston(b, p, Vector3(0.1, 0.1, -0.2), Vector3(0.34, 0.44, -0.66), 0.075)
	b.build(rig.shield)
