class_name LandcrusherLeg
## One wide-set leg with its piston and three-toed foot.


static func build(b: MeshBuilder, rig: LandcrusherRig, palette: LandcrusherPalette, index: int) -> void:
	var side := -1.0 if index == 0 else 1.0
	_thigh(b, palette, index, side)
	b.build(rig.thighs[index]).position = -rig.place_of(rig.thighs[index])
	_shin(b, palette, index, side)
	b.build(rig.knees[index]).position = -rig.place_of(rig.knees[index])
	_foot(b, palette, LandcrusherRig.ANKLES[index], side)
	b.build(rig.ankles[index]).position = -rig.place_of(rig.ankles[index])


static func _thigh(b: MeshBuilder, palette: LandcrusherPalette, index: int, side: float) -> void:
	var top := LandcrusherRig.LEG_TOPS[index]
	var knee := LandcrusherRig.KNEES[index]
	var frame := LandcrusherParts.along(top, knee)
	LandcrusherParts.block(b, palette.frame, frame, 0.4, Vector3(0.3, 0.6, 0.34), 0.0, 0.06)
	b.box(palette.ink, Vector3(0.14, 0.3, 0.02), frame * MeshBuilder.place(0, -0.46, 0.175), 0.04)
	LandcrusherParts.rod(b, palette.metal, frame * Vector3(0, -0.34, 0.15), frame * Vector3(0, -0.62, 0.15), 0.055)
	b.plate(palette.armor, MeshBuilder.outline([0.26, 1.74, 0.56, 1.82, 0.72, 1.56, 0.66, 1.46, 0.34, 1.52], side),
		0.46, MeshBuilder.place(0, 0, 0), 0.05)

	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.232), [Vector2(side * 0.35, 1.68), Vector2(side * 0.62, 1.57)], 0.028)

static func _shin(b: MeshBuilder, palette: LandcrusherPalette, index: int, side: float) -> void:
	var knee := LandcrusherRig.KNEES[index]
	var ankle := LandcrusherRig.ANKLES[index]
	var frame := LandcrusherParts.along(knee, ankle)
	LandcrusherParts.disc(b, palette, knee, 0.17, 0.42)
	LandcrusherParts.block(b, palette.frame, frame, 0.34, Vector3(0.26, 0.6, 0.28))
	LandcrusherParts.rod(b, palette.metal, frame * Vector3(-side * 0.17, -0.1, -0.02), frame * Vector3(-side * 0.17, -0.62, -0.02), 0.05)
	b.loft(palette.armor, [Vector4(-0.08, 0.24, 0.24, 0.04), Vector4(-0.2, 0.36, 0.34, 0.04),
		Vector4(-0.46, 0.3, 0.29, 0.04)], 4, frame)
	b.box(palette.ink, Vector3(0.17, 0.045, 0.02), frame * MeshBuilder.place(0, -0.38, 0.27), 0.008)
	EnemyParts.bolts(b, palette.metal, frame * MeshBuilder.place(0, -0.21, 0.282), [Vector2(-0.12, 0), Vector2(0.12, 0)], 0.024)
	LandcrusherParts.hazard(b, palette, frame * MeshBuilder.place(0, -0.54, 0.25), 0.42, 0.17)


static func _foot(b: MeshBuilder, palette: LandcrusherPalette, ankle: Vector3, side: float) -> void:
	LandcrusherParts.disc(b, palette, ankle, 0.16, 0.46)
	var floor_point := Vector3(ankle.x + side * 0.04, 0, ankle.z)
	var origin := Transform3D(Basis.IDENTITY, floor_point)
	b.box(palette.frame, Vector3(0.46, 0.2, 0.5), origin * MeshBuilder.place(0, 0.24, 0.02), 0.06)
	for toe in 3:
		var across := (toe - 1) * 0.2
		# Side view profile: x is forward.
		b.plate(palette.steel, MeshBuilder.outline([-0.06, 0.24, 0.18, 0.22, 0.38, 0.1, 0.38, 0.0, -0.06, 0.0]),
			0.19, origin * MeshBuilder.place(across * 1.1, 0, 0.16, -PI / 2.0 + across * 0.7), 0.035)
	b.box(palette.steel, Vector3(0.3, 0.16, 0.24), origin * MeshBuilder.place(0, 0.08, -0.28), 0.045)
	for bolt_side: float in [-1.0, 1.0]:
		for z: float in [-0.14, 0.14]:
			EnemyParts.bolt(b, palette.metal, origin * MeshBuilder.place(bolt_side * 0.232, 0.25, z, bolt_side * PI / 2.0), 0.028)
