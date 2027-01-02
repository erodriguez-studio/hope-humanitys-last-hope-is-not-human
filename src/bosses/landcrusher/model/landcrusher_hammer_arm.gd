class_name LandcrusherHammerArm
## The arm that lunges: a demolition hammer whose point slides out of its housing.


static func build(b: MeshBuilder, rig: LandcrusherRig, palette: LandcrusherPalette) -> void:
	_upper(b, palette)
	b.build(rig.shoulders[1]).position = -rig.place_of(rig.shoulders[1])
	var frame := LandcrusherParts.along(LandcrusherRig.ELBOWS[1], LandcrusherRig.HAMMER_TIP)
	_housing(b, palette, frame)
	b.build(rig.elbows[1]).position = -rig.place_of(rig.elbows[1])
	_point(b, palette, frame)
	b.build(rig.ram).position = -rig.place_of(rig.ram)


static func _upper(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	var shoulder := LandcrusherRig.SHOULDERS[1]
	var elbow := LandcrusherRig.ELBOWS[1]
	LandcrusherParts.rod(b, palette.frame, Vector3(0.6, 2.56, 0), shoulder, 0.14)
	LandcrusherParts.disc(b, palette, shoulder, 0.26, 0.44)
	b.plate(palette.armor, MeshBuilder.outline([1.02, 3.04, 1.4, 3.1, 1.66, 2.74, 1.5, 2.54, 1.22, 2.76, 1.02, 2.84]),
		0.56, MeshBuilder.place(0, 0, 0), 0.06)
	var frame := LandcrusherParts.along(shoulder, elbow)
	LandcrusherParts.block(b, palette.frame, frame, 0.36, Vector3(0.28, 0.44, 0.32))
	LandcrusherParts.block(b, palette.armor, frame, 0.34, Vector3(0.38, 0.28, 0.42))

	LandcrusherParts.studs(b, palette, frame, 0.34, Vector3(0.38, 0.28, 0.42))

static func _housing(b: MeshBuilder, palette: LandcrusherPalette, frame: Transform3D) -> void:
	LandcrusherParts.disc(b, palette, LandcrusherRig.ELBOWS[1], 0.16, 0.4)
	LandcrusherParts.block(b, palette.frame, frame, 0.56, Vector3(0.34, 0.9, 0.34))
	LandcrusherParts.block(b, palette.armor, frame, 0.22, Vector3(0.44, 0.2, 0.42))
	LandcrusherParts.block(b, palette.frame, frame, 0.42, Vector3(0.42, 0.1, 0.42), 0.0, 0.02)
	LandcrusherParts.block(b, palette.ink, frame, 0.63, Vector3(0.17, 0.34, 0.03), 0.18, 0.01)
	for index in 3:
		LandcrusherParts.block(b, palette.eye, frame, 0.53 + index * 0.1, Vector3(0.11, 0.05, 0.02), 0.2, 0.008)
	LandcrusherParts.block(b, palette.armor, frame, 0.93, Vector3(0.52, 0.2, 0.48), 0.0, 0.05)
	LandcrusherParts.block(b, palette.frame, frame, 1.19, Vector3(0.44, 0.34, 0.42), 0.0, 0.04)
	LandcrusherParts.hazard(b, palette, frame * MeshBuilder.place(0, -1.17, 0.22), 0.42, 0.24)
	LandcrusherParts.block(b, palette.metal, frame, 1.39, Vector3(0.38, 0.08, 0.36), 0.0, 0.02)
	LandcrusherParts.studs(b, palette, frame, 0.22, Vector3(0.44, 0.2, 0.42))
	LandcrusherParts.studs(b, palette, frame, 0.93, Vector3(0.52, 0.2, 0.48))
	# Guard rail on the outer side and the hoses that feed the hammer.
	LandcrusherParts.rod(b, palette.armor, frame * Vector3(0.28, -0.56, 0), frame * Vector3(0.3, -0.94, 0), 0.04, 8)
	LandcrusherParts.rod(b, palette.armor, frame * Vector3(0.28, -0.56, 0), frame * Vector3(0.14, -0.52, 0), 0.04, 8)
	LandcrusherParts.hose(b, palette.accent, [frame * Vector3(-0.04, 0.12, 0.16), frame * Vector3(0.34, 0.14, 0.24),
		frame * Vector3(0.46, -0.4, 0.12), frame * Vector3(0.2, -0.82, 0.14)], 0.05)
	LandcrusherParts.hose(b, palette.accent, [frame * Vector3(-0.16, -0.48, 0.14), frame * Vector3(-0.42, -0.62, 0.2),
		frame * Vector3(-0.4, -1.06, 0.2), frame * Vector3(-0.18, -1.14, 0.16)], 0.045)


static func _point(b: MeshBuilder, palette: LandcrusherPalette, frame: Transform3D) -> void:
	var tip := LandcrusherRig.ELBOWS[1].distance_to(LandcrusherRig.HAMMER_TIP)
	# Shank hidden in the housing until the point slides out.
	b.loft(palette.metal, [Vector4(-0.8, 0.085, 0.085, 0), Vector4(-1.5, 0.085, 0.085, 0)], 8, frame)
	b.loft(palette.frame, [Vector4(-1.4, 0.15, 0.15, 0), Vector4(-1.55, 0.14, 0.14, 0)], 8, frame)
	b.loft(palette.steel, [Vector4(-1.5, 0.11, 0.11, 0), Vector4(-tip + 0.22, 0.11, 0.11, 0),
		Vector4(-tip, 0.012, 0.012, 0)], 6, frame)
