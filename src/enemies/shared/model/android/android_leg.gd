class_name AndroidLeg
## The long legs of the slim androids: armored thighs and shins, pointed knee caps and angular boots.
## `side` is -1 for the right leg.


static func thigh(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -0.47, 0), 0.028)
	b.hose(palette.ink, [Vector3(-side * 0.032, -0.01, 0.024), Vector3(-side * 0.048, -0.2, 0.012),
		Vector3(-side * 0.022, -0.43, 0)], 0.019)
	b.hose(palette.ink, [Vector3(-side * 0.02, -0.01, -0.035), Vector3(-side * 0.02, -0.2, -0.064),
		Vector3(0, -0.43, -0.03)], 0.019)
	b.loft(palette.armor, [Vector4(-0.035, 0.05, 0.056, 0), Vector4(-0.1, 0.072, 0.084, 0.008), Vector4(-0.24, 0.064, 0.075, 0.008),
		Vector4(-0.38, 0.045, 0.053, 0.002), Vector4(-0.415, 0.036, 0.042, 0)], 8)
	b.plate(palette.armor, MeshBuilder.outline(
		[-0.035, -0.07, 0.035, -0.07, 0.046, -0.16, 0.013, -0.37, -0.013, -0.37, -0.046, -0.16]),
		0.026, MeshBuilder.place(0, 0, 0.08, 0, 0.09), 0.008, 0.012)
	# The tall plate standing up past the hip, with two black vents.
	EnemyParts.fin(b, palette.armor, [0.035, 0.015, -0.055, 0.06, -0.07, -0.16, -0.005, -0.31, 0.055, -0.13], 0.028, side * 0.058)
	for step in 2:
		b.box(palette.ink, Vector3(0.008, 0.034, 0.014), MeshBuilder.place(side * 0.074, -0.2, 0.026 - step * 0.023), 0.002)


static func knee(b: MeshBuilder, palette: EnemyPalette) -> void:
	var axle := Basis(Vector3.BACK, PI / 2.0)
	b.cylinder(palette.frame, 0.046, 0.1, Transform3D(axle, Vector3.ZERO), 10)
	b.cylinder(palette.metal, 0.022, 0.116, Transform3D(axle, Vector3.ZERO), 8)
	b.plate(palette.trim, MeshBuilder.outline(
		[-0.042, 0.064, 0.042, 0.064, 0.052, -0.004, 0.022, -0.072, -0.022, -0.072, -0.052, -0.004]),
		0.042, MeshBuilder.place(0, 0, 0.058), 0.01, 0.018)


## Drawn with the knee, from the knee joint down to the ankle.
static func shin(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -0.45, 0), 0.024)
	b.loft(palette.armor, [Vector4(-0.085, 0.036, 0.042, 0.006), Vector4(-0.14, 0.064, 0.078, 0.016),
		Vector4(-0.3, 0.046, 0.056, 0.008), Vector4(-0.41, 0.03, 0.036, 0)], 8)
	EnemyParts.fin(b, palette.armor, [0.015, -0.065, 0.078, -0.095, 0.074, -0.2, 0.03, -0.22], 0.022, side * 0.042)
	EnemyParts.piston(b, palette, Vector3(0, -0.05, -0.062), Vector3(0, -0.39, -0.042), 0.018)
	# The band of color below the calf.
	b.loft(palette.accent, [Vector4(-0.305, 0.0485, 0.059, 0.008), Vector4(-0.27, 0.0535, 0.065, 0.01)], 8)


static func foot(b: MeshBuilder, palette: EnemyPalette) -> void:
	var axle := Basis(Vector3.BACK, PI / 2.0)
	b.ball(palette.frame, 0.036, Transform3D.IDENTITY)
	for side: float in [-1.0, 1.0]:
		b.cylinder(palette.armor, 0.036, 0.028, Transform3D(axle, Vector3(side * 0.046, 0.004, 0)), 8)
		EnemyParts.bolt(b, palette.metal, MeshBuilder.place(side * 0.06, 0.004, 0, side * PI / 2.0), 0.011)
	EnemyParts.fin(b, palette.armor, [-0.062, -0.036, 0.036, -0.036, 0.135, -0.1, 0.16, -0.142, -0.075, -0.142, -0.092, -0.092], 0.115)
	b.box(palette.frame, Vector3(0.134, 0.028, 0.275), MeshBuilder.place(0, -0.147, 0.042), 0.01)
	b.box(palette.armor, Vector3(0.084, 0.03, 0.115), MeshBuilder.place(0, -0.066, 0.07, 0, 0.56), 0.012)
	b.box(palette.armor, Vector3(0.126, 0.042, 0.062), MeshBuilder.place(0, -0.12, 0.148, 0, 0.3), 0.014)
	b.box(palette.trim, Vector3(0.116, 0.072, 0.042), MeshBuilder.place(0, -0.108, -0.084), 0.012)
