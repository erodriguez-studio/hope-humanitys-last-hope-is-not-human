class_name LandcrusherClawArm
## The arm that grabs: two hydraulic segments and a claw of one hooked talon against a pair.

## Outlines seen from the front, from the wrist. Steel first, then the yellow cover on its root.
const TALON: Array = [0.0, 0.2, -0.36, 0.12, -0.62, -0.14, -0.72, -0.5, -0.66, -0.98, -0.57, -1.02, -0.5, -0.9,
	-0.42, -0.52, -0.26, -0.24, 0.04, -0.12]
const TALON_COVER: Array = [0.02, 0.22, -0.36, 0.15, -0.6, -0.08, -0.45, -0.2, -0.24, -0.06, 0.04, -0.06]
const FINGER: Array = [0.06, -0.12, 0.3, -0.2, 0.32, -0.46, 0.14, -0.66, -0.3, -0.98, -0.2, -0.68, 0.06, -0.48,
	0.04, -0.3]
const FINGER_COVER: Array = [0.04, -0.08, 0.3, -0.16, 0.35, -0.48, 0.2, -0.66, 0.06, -0.54, 0.13, -0.38, 0.02, -0.26]


static func build(b: MeshBuilder, rig: LandcrusherRig, palette: LandcrusherPalette) -> void:
	_upper(b, palette)
	b.build(rig.shoulders[0]).position = -rig.place_of(rig.shoulders[0])
	_forearm(b, palette)
	b.build(rig.elbows[0]).position = -rig.place_of(rig.elbows[0])
	_claw(b, rig, palette)


static func _upper(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	var shoulder := LandcrusherRig.SHOULDERS[0]
	var elbow := LandcrusherRig.ELBOWS[0]
	LandcrusherParts.rod(b, palette.frame, Vector3(-0.6, 2.54, 0), shoulder, 0.13)
	LandcrusherParts.disc(b, palette, shoulder, 0.23, 0.4)
	b.plate(palette.armor, MeshBuilder.outline([-1.12, 2.92, -0.84, 2.94, -0.74, 2.8, -0.88, 2.68, -1.18, 2.72]),
		0.5, MeshBuilder.place(0, 0, 0), 0.05)
	var frame := LandcrusherParts.along(shoulder, elbow)
	LandcrusherParts.block(b, palette.frame, frame, 0.3, Vector3(0.2, 0.34, 0.26))
	LandcrusherParts.rod(b, palette.metal, frame * Vector3(0, -0.34, 0.12), frame * Vector3(0, -0.68, 0.12), 0.06)
	LandcrusherParts.block(b, palette.armor, frame, 0.2, Vector3(0.4, 0.22, 0.42))
	LandcrusherParts.block(b, palette.armor, frame, 0.54, Vector3(0.42, 0.22, 0.4))

	LandcrusherParts.studs(b, palette, frame, 0.2, Vector3(0.4, 0.22, 0.42))
	LandcrusherParts.studs(b, palette, frame, 0.54, Vector3(0.42, 0.22, 0.4))

static func _forearm(b: MeshBuilder, palette: LandcrusherPalette) -> void:
	var elbow := LandcrusherRig.ELBOWS[0]
	var wrist := LandcrusherRig.WRIST
	var frame := LandcrusherParts.along(elbow, wrist)
	var length := elbow.distance_to(wrist)
	LandcrusherParts.disc(b, palette, elbow, 0.15, 0.36)
	LandcrusherParts.block(b, palette.frame, frame, length * 0.5, Vector3(0.24, length * 0.82, 0.26))
	LandcrusherParts.block(b, palette.armor, frame, length * 0.3, Vector3(0.34, 0.2, 0.36))
	LandcrusherParts.block(b, palette.armor, frame, length * 0.7, Vector3(0.5, 0.3, 0.48))
	LandcrusherParts.studs(b, palette, frame, length * 0.3, Vector3(0.34, 0.2, 0.36))
	LandcrusherParts.studs(b, palette, frame, length * 0.7, Vector3(0.5, 0.3, 0.48))
	b.box(palette.ink, Vector3(0.13, 0.07, 0.02), frame * MeshBuilder.place(0, -length * 0.7, 0.25), 0.01)
	LandcrusherParts.hose(b, palette.accent, [frame * Vector3(0.1, -0.02, 0.08), frame * Vector3(0.48, -0.1, 0.14),
		frame * Vector3(0.42, -length * 0.7, 0.18), frame * Vector3(0.14, -length * 0.68, 0.14)], 0.042)


static func _claw(b: MeshBuilder, rig: LandcrusherRig, palette: LandcrusherPalette) -> void:
	var wrist := LandcrusherRig.WRIST
	var origin := Transform3D(Basis.IDENTITY, wrist)
	LandcrusherParts.disc(b, palette, wrist, 0.17, 0.38)
	b.box(palette.armor, Vector3(0.32, 0.22, 0.34), origin * MeshBuilder.place(-0.08, 0.04, 0, 0, 0, 0.6), 0.06)
	b.build(rig.wrist).position = -rig.place_of(rig.wrist)

	b.plate(palette.steel, MeshBuilder.outline(TALON), 0.24, origin, 0.055)
	b.plate(palette.armor, MeshBuilder.outline(TALON_COVER), 0.28, origin, 0.035)
	LandcrusherParts.disc(b, palette, wrist + Vector3(-0.18, -0.02, 0), 0.1, 0.34)
	b.build(rig.talon).position = -rig.place_of(rig.talon)

	for side: float in [-1.0, 1.0]:
		var at := origin * MeshBuilder.place(0, 0, side * 0.16)
		b.plate(palette.steel, MeshBuilder.outline(FINGER), 0.13, at, 0.03)
		b.plate(palette.armor, MeshBuilder.outline(FINGER_COVER), 0.15, at, 0.025)
	LandcrusherParts.disc(b, palette, wrist + Vector3(0.16, -0.24, 0), 0.11, 0.44)
	b.build(rig.grip).position = -rig.place_of(rig.grip)
