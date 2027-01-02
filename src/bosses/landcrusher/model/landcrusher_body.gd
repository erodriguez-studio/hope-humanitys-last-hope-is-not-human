class_name LandcrusherBody
## The cab with its two red eyes, the waist and the hips.


static func build(b: MeshBuilder, rig: LandcrusherRig, palette: LandcrusherPalette) -> void:
	_head(b, palette)
	b.build(rig.head).position = -rig.place_of(rig.head)
	_cab(b, palette)
	_back(b, palette)
	_waist(b, palette)
	b.build(rig.chest).position = -rig.place_of(rig.chest)
	_hips(b, palette)
	b.build(rig.hips).position = -rig.place_of(rig.hips)


static func _head(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	var at := LandcrusherRig.HEAD
	b.box(palette.frame, Vector3(0.34, 0.2, 0.26), Transform3D(Basis.IDENTITY, at + Vector3(0, 0.04, 0.03)), 0.05)
	b.box(palette.ink, Vector3(0.28, 0.1, 0.03), Transform3D(Basis.IDENTITY, at + Vector3(0, 0.055, 0.17)), 0.01)
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	for side: float in [-1.0, 1.0]:
		var eye := at + Vector3(side * 0.072, 0.055, 0.18)
		b.cylinder(palette.metal, 0.052, 0.03, Transform3D(front, eye), 12)
		b.cylinder(palette.eye, 0.033, 0.045, Transform3D(front, eye + Vector3(0, 0, 0.004)), 12)
	b.box(palette.frame, Vector3(0.2, 0.08, 0.2), Transform3D(Basis.IDENTITY, at + Vector3(0, -0.09, 0.03)), 0.02)


static func _cab(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	b.box(palette.frame, Vector3(1.2, 0.56, 0.62), MeshBuilder.place(0, 2.33, -0.08), 0.1)
	# Front bumper.
	b.plate(palette.armor, MeshBuilder.outline([-0.76, 2.62, 0.76, 2.62, 0.82, 2.38, 0.52, 2.04, -0.52, 2.04, -0.82, 2.34]),
		0.3, MeshBuilder.place(0, 0, 0.3), 0.06)
	for side: float in [-1.0, 1.0]:
		# Shoulders of the cab, around the opening the head looks out of.
		b.plate(palette.armor, MeshBuilder.outline([0.26, 2.57, 0.8, 2.57, 0.75, 2.86, 0.54, 2.93, 0.3, 2.86], side),
			0.52, MeshBuilder.place(0, 0, 0.14), 0.045)
		b.box(palette.frame, Vector3(0.08, 0.36, 0.34), MeshBuilder.place(side * 0.29, 2.76, 0.1, 0, 0, side * 0.3), 0.025)
		# Roll handles.
		var foot := Vector3(side * 0.62, 2.82, 0.2)
		var top := Vector3(side * 0.64, 3.14, 0.2)
		var inner := Vector3(-side * 0.22, 0, 0)
		LandcrusherParts.rod(b, palette.armor, foot, top, 0.038, 8)
		LandcrusherParts.rod(b, palette.armor, top, top + inner, 0.038, 8)
		LandcrusherParts.rod(b, palette.armor, top + inner, foot + inner, 0.038, 8)
		for corner: Vector3 in [top, top + inner]:
			b.ball(palette.armor, 0.046, Transform3D(Basis.IDENTITY, corner))
		for base: Vector3 in [foot, foot + inner]:
			b.box(palette.armor, Vector3(0.11, 0.09, 0.11), Transform3D(Basis.IDENTITY, base + Vector3(0, 0.04, 0)), 0.02)
	# Hood over the head.
	b.box(palette.frame, Vector3(0.56, 0.12, 0.56), MeshBuilder.place(0, 2.95, 0.08, 0, 0.12), 0.04)
	b.box(palette.armor, Vector3(0.34, 0.07, 0.4), MeshBuilder.place(0, 3.04, 0.0, 0, 0.12), 0.025)
	# Bolts of the bumper and the shoulders.
	for side: float in [-1.0, 1.0]:
		EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.453), [Vector2(side * 0.69, 2.55), Vector2(side * 0.7, 2.4),
			Vector2(side * 0.46, 2.1)], 0.028)
		EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.402), [Vector2(side * 0.72, 2.63), Vector2(side * 0.69, 2.81),
			Vector2(side * 0.34, 2.81)], 0.026)
		EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.6, 2.28, -0.12, side * PI / 2.0), Vector2(0.34, 0.24), 4)
	LandcrusherParts.hazard(b, palette, MeshBuilder.place(0.03, 2.26, 0.47), 0.62, 0.28)
	for index in 3:
		b.box(palette.ink, Vector3(0.15, 0.028, 0.02), MeshBuilder.place(-0.57, 2.5 - index * 0.065, 0.455), 0.006)
	b.box(palette.frame, Vector3(0.2, 0.22, 0.05), MeshBuilder.place(0.54, 2.38, 0.45), 0.015)
	for index in 2:
		b.box(palette.eye, Vector3(0.13, 0.035, 0.02), MeshBuilder.place(0.54, 2.42 - index * 0.08, 0.485, 0, 0, 0.12), 0.006)
	b.box(palette.frame, Vector3(0.66, 0.12, 0.34), MeshBuilder.place(0, 2.02, 0.22), 0.035)
	b.box(palette.ink, Vector3(0.26, 0.035, 0.02), MeshBuilder.place(-0.17, 2.03, 0.395), 0.008)


static func _back(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	b.box(palette.armor, Vector3(0.9, 0.5, 0.26), MeshBuilder.place(0, 2.42, -0.47), 0.08)
	for index in 4:
		b.box(palette.ink, Vector3(0.6, 0.035, 0.02), MeshBuilder.place(0, 2.56 - index * 0.09, -0.61), 0.008)
	for side: float in [-1.0, 1.0]:
		LandcrusherParts.rod(b, palette.metal, Vector3(side * 0.3, 2.5, -0.52), Vector3(side * 0.34, 3.0, -0.56), 0.06)
		b.cylinder(palette.frame, 0.078, 0.08, MeshBuilder.place(side * 0.34, 3.0, -0.56), 10)


static func _waist(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	b.loft(palette.frame, [Vector4(1.72, 0.2, 0.18, 0), Vector4(1.9, 0.27, 0.23, 0), Vector4(2.04, 0.36, 0.27, 0)], 8)
	b.box(palette.accent, Vector3(0.5, 0.14, 0.04), MeshBuilder.place(0, 1.9, 0.2), 0.012)
	b.box(palette.frame, Vector3(0.32, 0.2, 0.08), MeshBuilder.place(0, 1.87, 0.24), 0.02)
	b.box(palette.eye, Vector3(0.05, 0.15, 0.02), MeshBuilder.place(0, 1.86, 0.29), 0.008)
	for side: float in [-1.0, 1.0]:
		LandcrusherParts.rod(b, palette.metal, Vector3(side * 0.32, 1.7, -0.05), Vector3(side * 0.42, 2.1, -0.02), 0.045)
		LandcrusherParts.hose(b, palette.accent, [Vector3(side * 0.4, 2.14, 0.14), Vector3(side * 0.55, 1.72, 0.34),
			Vector3(side * 0.92, 1.86, 0.3), Vector3(side * 0.78, 2.34, 0.04)])


static func _hips(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	b.box(palette.frame, Vector3(0.62, 0.26, 0.42), MeshBuilder.place(0, 1.62, 0), 0.07)
	LandcrusherParts.rod(b, palette.frame, Vector3(-0.5, 1.6, 0), Vector3(0.5, 1.6, 0), 0.11)
	b.plate(palette.armor, MeshBuilder.outline([-0.2, 1.7, 0.2, 1.7, 0.21, 1.46, 0.1, 1.3, -0.1, 1.3, -0.21, 1.46]),
		0.16, MeshBuilder.place(0, 0, 0.27), 0.04)
