class_name WorkerModel
## Geometry of the worker on a HopeRig: Hope's build without cloth, with a single eye, yellow shells
## and heavy fists.


static func build(rig: HopeRig, palette: EnemyPalette) -> void:
	var b := MeshBuilder.new()
	_head(b, rig, palette)
	torso(b, rig, palette)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		arm(b, rig, palette, index, side)
		leg(b, rig, palette, index, side)


static func _head(b: MeshBuilder, rig: HopeRig, palette: EnemyPalette) -> void:
	b.cylinder(palette.frame, 0.045, 0.11, MeshBuilder.place(0, 0.03, 0), 8)
	b.build(rig.neck)
	# Rounded helmet with one lens in a dark socket.
	b.loft(palette.armor, [
		Vector4(-0.02, 0.07, 0.075, 0), Vector4(0.04, 0.108, 0.105, 0), Vector4(0.13, 0.11, 0.105, -0.008),
		Vector4(0.19, 0.075, 0.075, -0.012), Vector4(0.212, 0.03, 0.035, -0.012)], 10)
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.07, 0.05, Transform3D(front, Vector3(0, 0.085, 0.095)), 10)
	b.cylinder(palette.ink, 0.052, 0.02, Transform3D(front, Vector3(0, 0.085, 0.118)), 12)
	palette.add_lens(b, Vector3(0, 0.085, 0.128), 0.034)
	# Bolts of the socket, a seam round the helmet and the slots behind it.
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0.085, 0.121), [Vector2(-0.043, 0.043), Vector2(0.043, 0.043),
		Vector2(-0.043, -0.043), Vector2(0.043, -0.043)], 0.009)
	b.loft(palette.frame, [Vector4(0.042, 0.1115, 0.1085, 0), Vector4(0.051, 0.1118, 0.1085, -0.001)], 10)
	for step in 3:
		b.box(palette.ink, Vector3(0.07, 0.01, 0.012), MeshBuilder.place(0, 0.11 - step * 0.026, -0.106), 0.002)
	b.box(palette.accent, Vector3(0.036, 0.045, 0.15), MeshBuilder.place(0, 0.205, -0.02), 0.008)
	b.box(palette.frame, Vector3(0.1, 0.045, 0.05), MeshBuilder.place(0, 0.0, 0.075), 0.01)
	for side: float in [-1.0, 1.0]:
		b.cylinder(palette.metal, 0.035, 0.03, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(side * 0.112, 0.08, 0)), 8)
		b.cylinder(palette.frame, 0.02, 0.012, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(side * 0.127, 0.08, 0)), 6)
	b.build(rig.head)


static func torso(b: MeshBuilder, rig: HopeRig, palette: EnemyPalette) -> void:
	b.loft(palette.frame, [
		Vector4(-0.02, 0.11, 0.09, 0), Vector4(0.08, 0.17, 0.12, 0), Vector4(0.2, 0.185, 0.13, 0),
		Vector4(0.29, 0.08, 0.07, 0)], 8)
	b.plate(palette.armor, MeshBuilder.outline([-0.17, 0.25, 0.17, 0.25, 0.19, 0.15, 0.09, 0.04, -0.09, 0.04, -0.19, 0.15]),
		0.07, MeshBuilder.place(0, 0, 0.12), 0.018, 0.02)
	b.box(palette.accent, Vector3(0.11, 0.075, 0.03), MeshBuilder.place(0, 0.16, 0.175), 0.012)
	for step in 3:
		b.box(palette.ink, Vector3(0.075, 0.008, 0.008), MeshBuilder.place(0, 0.18 - step * 0.02, 0.192), 0.001)
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.162), [Vector2(-0.145, 0.228), Vector2(0.145, 0.228),
		Vector2(-0.075, 0.064), Vector2(0.075, 0.064)])
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.111, 0.14, -0.14, side * PI / 2.0), Vector2(0.07, 0.11), 3)
	# Service pack.
	b.box(palette.armor, Vector3(0.22, 0.2, 0.1), MeshBuilder.place(0, 0.14, -0.14), 0.025)
	for step in 3:
		b.box(palette.frame, Vector3(0.145, 0.018, 0.01), MeshBuilder.place(0, 0.18 - step * 0.04, -0.19), 0.003)
	b.build(rig.chest)
	b.loft(palette.metal, [Vector4(-0.04, 0.072, 0.062, 0), Vector4(0.16, 0.072, 0.062, 0)], 8)
	for height: float in [0.02, 0.07, 0.12]:
		b.cylinder(palette.frame, 0.092, 0.022, MeshBuilder.place(0, height, 0), 8)
	b.build(rig.spine)
	b.loft(palette.frame, [Vector4(-0.08, 0.07, 0.06, 0), Vector4(0.02, 0.14, 0.095, 0), Vector4(0.11, 0.12, 0.085, 0)], 8)
	b.box(palette.armor, Vector3(0.14, 0.08, 0.05), MeshBuilder.place(0, 0.04, 0.085), 0.016)
	b.build(rig.hips)


static func arm(b: MeshBuilder, rig: HopeRig, palette: EnemyPalette, index: int, side: float) -> void:
	b.ball(palette.frame, 0.06, Transform3D.IDENTITY)
	b.loft(palette.metal, [Vector4(0, 0.038, 0.038, 0), Vector4(-0.26, 0.032, 0.032, 0)], 8)
	b.loft(palette.armor, [
		Vector4(-0.07, 0.085, 0.095, 0), Vector4(0.01, 0.11, 0.115, 0), Vector4(0.08, 0.055, 0.06, 0)],
		6, MeshBuilder.place(side * 0.035, 0.01, 0, 0, 0, -side * 0.35))
	# Hub of the pauldron.
	b.cylinder(palette.frame, 0.034, 0.018, MeshBuilder.place(side * 0.14, 0.008, 0, 0, 0, PI / 2.0), 10)
	b.cylinder(palette.metal, 0.015, 0.028, MeshBuilder.place(side * 0.14, 0.008, 0, 0, 0, PI / 2.0), 6)
	b.build(rig.shoulders[index])
	b.ball(palette.frame, 0.045, Transform3D.IDENTITY)
	b.loft(palette.armor, [
		Vector4(-0.04, 0.05, 0.055, 0), Vector4(-0.1, 0.072, 0.078, 0), Vector4(-0.25, 0.055, 0.058, 0)], 8)
	b.cylinder(palette.accent, 0.06, 0.028, MeshBuilder.place(0, -0.255, 0), 10)
	# Paired safety bands following the forearm taper.
	for height: float in [-0.14, -0.182]:
		var radius := 0.072 + (height + 0.1) * 0.113 + 0.004
		b.loft(palette.frame, [Vector4(height, radius, radius + 0.006, 0),
			Vector4(height - 0.02, radius - 0.002, radius + 0.004, 0)], 8)
	b.cylinder(palette.metal, 0.022, 0.108, MeshBuilder.place(0, 0, 0, 0, 0, PI / 2.0), 8)
	b.build(rig.elbows[index])
	_fist(b, palette, side)
	b.build(rig.wrists[index])


## Oversized, for the punch.
static func _fist(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	b.cylinder(palette.frame, 0.05, 0.05, MeshBuilder.place(0, -0.015, 0), 10)
	b.box(palette.metal, Vector3(0.1, 0.11, 0.12), MeshBuilder.place(0, -0.09, 0), 0.025)
	b.box(palette.armor, Vector3(0.03, 0.09, 0.13), MeshBuilder.place(side * 0.055, -0.08, 0), 0.01)
	for finger in 4:
		b.box(palette.frame, Vector3(0.085, 0.045, 0.026), MeshBuilder.place(0, -0.16, 0.045 - finger * 0.03), 0.008)


static func leg(b: MeshBuilder, rig: HopeRig, palette: EnemyPalette, index: int, side: float) -> void:
	var axle := Basis(Vector3.BACK, PI / 2.0)
	b.loft(palette.metal, [Vector4(0, 0.045, 0.045, 0), Vector4(-0.45, 0.035, 0.035, 0)], 8)
	b.loft(palette.armor, [
		Vector4(-0.05, 0.065, 0.07, 0), Vector4(-0.13, 0.082, 0.088, 0), Vector4(-0.34, 0.058, 0.062, 0)], 8)
	# A service slot down the outer face, between two bolts.
	b.box(palette.ink, Vector3(0.008, 0.085, 0.036), MeshBuilder.place(side * 0.0755, -0.19, 0), 0.002)
	EnemyParts.flank_bolts(b, palette.metal, side * 0.0715, [Vector2(-0.12, 0.0), Vector2(-0.26, 0.0)], 0.012)
	b.build(rig.thighs[index])
	b.cylinder(palette.frame, 0.06, 0.12, Transform3D(axle, Vector3.ZERO), 10)
	b.cylinder(palette.accent, 0.03, 0.014, Transform3D(axle, Vector3(side * 0.066, 0, 0)), 8)
	b.loft(palette.metal, [Vector4(0, 0.038, 0.038, 0), Vector4(-0.45, 0.032, 0.032, 0)], 8)
	b.loft(palette.armor, [
		Vector4(-0.09, 0.062, 0.072, 0), Vector4(-0.2, 0.078, 0.092, 0), Vector4(-0.42, 0.062, 0.068, 0)], 8)
	b.loft(palette.frame, [Vector4(-0.35, 0.071, 0.08, 0), Vector4(-0.38, 0.069, 0.077, 0)], 8)
	EnemyParts.flank_bolts(b, palette.metal, side * 0.07, [Vector2(-0.17, 0.02), Vector2(-0.31, 0.02)])
	b.build(rig.knees[index])
	b.ball(palette.frame, 0.05, Transform3D.IDENTITY)
	# Profile drawn in side view: x is forward.
	b.plate(palette.frame, MeshBuilder.outline([-0.09, -0.04, 0.04, -0.035, 0.17, -0.12, 0.17, -0.17, -0.1, -0.17]),
		0.13, MeshBuilder.place(0, 0, 0, -PI / 2.0), 0.02)
	b.box(palette.armor, Vector3(0.14, 0.04, 0.1), MeshBuilder.place(0, -0.105, 0.11, 0, 0.5), 0.012)
	EnemyParts.flank_bolts(b, palette.metal, side * 0.066, [Vector2(-0.14, -0.04), Vector2(-0.145, 0.08)], 0.012)
	b.build(rig.ankles[index])
