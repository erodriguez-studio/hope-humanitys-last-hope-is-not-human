class_name AndroidArm
## The arms of the slim androids: a thin frame of rods and cables under shells of armor, and a hand of
## jointed fingers. A weapon forearm replaces `forearm` and `hand`.


## From the shoulder joint down to the elbow. `side` is -1 for the right arm.
static func upper(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	var elbow_at := Vector3(side * 0.02, -0.26, 0)
	b.ball(palette.frame, 0.05, Transform3D.IDENTITY)
	b.rod(palette.metal, Vector3.ZERO, elbow_at, 0.02)
	for z: float in [0.026, -0.026]:
		b.hose(palette.ink, [Vector3(-side * 0.016, -0.03, z), Vector3(side * 0.002, -0.13, z * 1.25),
			Vector3(side * 0.018, -0.245, z * 0.8)], 0.012)
	b.loft(palette.armor, [Vector4(-0.07, 0.032, 0.036, 0), Vector4(-0.11, 0.052, 0.058, 0), Vector4(-0.19, 0.04, 0.046, 0),
		Vector4(-0.22, 0.026, 0.03, 0)], 8, MeshBuilder.place(side * 0.016, 0, 0, 0, 0, side * 0.076))


static func elbow(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.ball(palette.frame, 0.042, Transform3D.IDENTITY)
	b.cylinder(palette.metal, 0.022, 0.096, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3.ZERO), 8)


static func forearm(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	elbow(b, palette)
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -0.27, 0), 0.018)
	for z: float in [0.024, -0.024]:
		b.hose(palette.ink, [Vector3(-side * 0.014, -0.02, z), Vector3(-side * 0.02, -0.13, z), Vector3(0, -0.26, z * 0.6)], 0.011)
	b.loft(palette.armor, [Vector4(-0.05, 0.032, 0.036, 0), Vector4(-0.095, 0.052, 0.062, 0), Vector4(-0.2, 0.042, 0.05, 0),
		Vector4(-0.24, 0.03, 0.034, 0)], 8)
	# The guard pointing back past the elbow, and a plate on the outer side.
	EnemyParts.fin(b, palette.armor, [-0.02, 0.03, -0.1, 0.012, -0.072, -0.13, -0.035, -0.09], 0.032)
	EnemyParts.fin(b, palette.armor, [0.024, -0.05, -0.056, -0.04, -0.046, -0.205, 0.016, -0.232], 0.02, side * 0.052)
	EnemyParts.flank_bolts(b, palette.metal, side * 0.063, [Vector2(-0.075, -0.018), Vector2(-0.185, -0.018)], 0.008)


## From the wrist joint: fingers curling in toward the body.
static func hand(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	b.cylinder(palette.frame, 0.026, 0.045, MeshBuilder.place(0, -0.012, 0), 8)
	b.box(palette.armor, Vector3(0.036, 0.07, 0.076), MeshBuilder.place(side * 0.006, -0.062, 0), 0.014)
	for index in 4:
		var z := 0.03 - index * 0.02
		var knuckle := Vector3(side * 0.01, -0.096, z)
		var joint := Vector3(side * 0.005, -0.14 - (0.008 if index == 1 or index == 2 else 0.0), z * 1.15)
		var tip := joint + Vector3(-side * 0.022, -0.032, z * 0.1)
		b.ball(palette.armor, 0.011, Transform3D(Basis.IDENTITY, knuckle))
		b.rod(palette.frame, knuckle, joint, 0.009, 6)
		b.ball(palette.armor, 0.01, Transform3D(Basis.IDENTITY, joint))
		b.rod(palette.metal, joint, tip, 0.0075, 6)
	b.hose(palette.metal, [Vector3(0, -0.045, 0.036), Vector3(-side * 0.012, -0.086, 0.06),
		Vector3(-side * 0.024, -0.122, 0.064)], 0.01)
