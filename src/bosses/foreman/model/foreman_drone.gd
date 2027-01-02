class_name ForemanDrone
## One of the little workers it drops.


static func build(b: MeshBuilder, boss: ForemanVisual, index: int) -> void:
	var drone := boss.joint(boss.body, Vector3.ZERO)
	boss.j["drop%d" % index] = drone
	shape(b, boss.palette)
	b.build(drone)


## Its parts, in `b`; also the robots of the fight.
static func shape(b: MeshBuilder, p: EnemyPalette) -> void:
	MechaParts.hull(b, p.accent, [Vector4(-0.2, 0.3, 0.26, 0), Vector4(0.06, 0.46, 0.34, 0), Vector4(0.14, 0.3, 0.26, 0)])
	b.box(p.trim, Vector3(0.28, 0.18, 0.24), MeshBuilder.place(0, 0.25, 0), 0.05)
	b.box(p.ink, Vector3(0.22, 0.07, 0.02), MeshBuilder.place(0, 0.26, 0.13), 0.008)
	b.box(p.eye, Vector3(0.14, 0.025, 0.01), MeshBuilder.place(0, 0.265, 0.146), 0.002)
	for side: float in [-1.0, 1.0]:
		b.rod(p.frame, Vector3(side * 0.1, -0.18, 0), Vector3(side * 0.18, -0.42, 0.04), 0.045)
		b.box(p.armor, Vector3(0.12, 0.08, 0.18), MeshBuilder.place(side * 0.18, -0.45, 0.07), 0.02)
		b.rod(p.metal, Vector3(side * 0.22, 0.02, 0), Vector3(side * 0.34, -0.18, 0.08), 0.035)
