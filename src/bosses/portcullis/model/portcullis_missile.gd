class_name PortcullisMissile
## One of the missiles of its salvo, flying up its +Y.


static func build(b: MeshBuilder, boss: PortcullisVisual, index: int) -> void:
	var missile := boss.joint(boss.body, Vector3.ZERO)
	boss.j["missile%d" % index] = missile
	shape(b, boss)
	b.build(missile)


## Its parts, in `b`; also the missiles of the fight.
static func shape(b: MeshBuilder, boss: PortcullisVisual) -> void:
	var p := boss.palette
	b.cylinder(p.metal, 0.14, 0.62, Transform3D.IDENTITY, 8)
	b.cylinder(p.accent, 0.152, 0.08, MeshBuilder.place(0, 0.14, 0), 8)
	EnemyParts.spike(b, p.accent, 0.3, 0.14, MeshBuilder.place(0, 0.31, 0))
	for fin in 4:
		var angle := TAU * fin / 4.0
		MechaParts.front(b, p.frame, [0.1, -0.12, 0.3, -0.36, 0.1, -0.3], 0.03, MeshBuilder.place(0, 0, 0, angle), 1.0, 0.006)
	b.ball(boss.shine("energy", 2.2), 0.16, MeshBuilder.place(0, -0.38, 0))
