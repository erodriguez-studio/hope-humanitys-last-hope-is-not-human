class_name MortarLegModel
## One of the Mortar's legs: a slim armored thigh, a glowing knee with a spur and a long shin that
## narrows to a hooked needle.


static func build(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette, index: int, glow: Material,
		joint: Material = null) -> void:
	var ball: Material = joint if joint != null else palette.frame
	b.ball(ball, 0.062, Transform3D.IDENTITY)
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -MortarRig.UPPER, 0), 0.032, 6)
	# Dark and thin, so the red body reads against them.
	b.loft(palette.frame, [
		Vector4(-0.08, 0.036, 0.04, 0), Vector4(-0.28, 0.052, 0.062, 0), Vector4(-0.8, 0.03, 0.034, 0)], 6)
	b.loft(palette.armor, [Vector4(-0.62, 0.046, 0.054, 0), Vector4(-0.82, 0.04, 0.046, 0)], 6)
	b.build(rig.uppers[index])
	b.ball(ball, 0.06, Transform3D.IDENTITY)
	for face: float in [-1.0, 1.0]:
		b.ball(joint if joint != null else glow, 0.028, MeshBuilder.place(0, 0, face * 0.048))
	b.loft(palette.armor, [Vector4(0.17, 0.003, 0.003, 0), Vector4(0.02, 0.038, 0.044, 0),
		Vector4(-0.24, 0.034, 0.042, 0)], 6)
	b.loft(palette.frame, [Vector4(-0.24, 0.044, 0.052, 0), Vector4(-0.55, 0.026, 0.03, 0)], 6)
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -0.66, 0), 0.028, 6)
	b.loft(palette.metal, [
		Vector4(-0.55, 0.03, 0.035, 0), Vector4(-0.82, 0.046, 0.06, 0), Vector4(-MortarRig.LOWER + 0.1, 0.016, 0.018, 0)], 6)
	b.loft(palette.frame, [Vector4(-0.79, 0.054, 0.068, 0), Vector4(-0.85, 0.051, 0.064, 0)], 6)
	b.loft(palette.metal, [
		Vector4(-MortarRig.LOWER + 0.12, 0.022, 0.022, 0), Vector4(-MortarRig.LOWER, 0.013, 0.013, 0)], 6)
	b.build(rig.lowers[index])
	b.ball(ball, 0.032, Transform3D.IDENTITY)
	b.loft(palette.metal, [Vector4(0.02, 0.022, 0.022, 0), Vector4(-0.1, 0.004, 0.004, 0)], 6)
	var outward := atan2(signf(MortarRig.FEET[index].x), signf(MortarRig.FEET[index].z))
	EnemyParts.claw(b, palette.metal, 0.13, 0.022, MeshBuilder.place(0, 0.01, 0, outward + PI, 0.95))
	b.build(rig.feet[index])
