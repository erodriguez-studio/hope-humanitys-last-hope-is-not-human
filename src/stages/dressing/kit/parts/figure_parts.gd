class_name FigureParts
## Androids that are not switched on, in the build of the worker enemy: shells over a dark frame.

const SHELL := Color(0.52, 0.55, 0.6)
const FRAME := Color(0.13, 0.14, 0.17)
const EYE := Color(1.0, 0.2, 0.12)


## Stands on `at` facing the camera, about 1.7 tall at full scale. `missing` may hold "head", "left"
## or "right" for what was never fitted.
static func android(k: DressKit, at: Vector3, lit: bool, missing: String = "", scale: float = 1.0, shell := SHELL) -> void:
	var paint := shell.darkened(k.random.randf_range(0.0, 0.22))
	var before := k.piece.frame
	var framed := before * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), at)
	k.piece.frame = framed
	k.fine.frame = framed
	for side: float in [-1.0, 1.0]:
		var hip := Vector3(side * 0.1, 0.84, 0)
		var knee := Vector3(side * 0.13, 0.46, 0.02)
		var ankle := Vector3(side * 0.14, 0.09, 0)
		k.rod(FRAME, hip, knee, 0.038)
		k.rod(FRAME, knee, ankle, 0.032)
		k.loft(paint, [Vector4(-0.13, 0.05, 0.055, 0), Vector4(0.04, 0.085, 0.09, 0), Vector4(0.15, 0.065, 0.07, 0)], hip.lerp(knee, 0.46), Vector3(0, 0, side * 0.075), 9)
		k.loft(paint, [Vector4(-0.17, 0.052, 0.056, 0), Vector4(0.06, 0.078, 0.09, 0), Vector4(0.13, 0.052, 0.06, 0)], knee.lerp(ankle, 0.46), Vector3(0, 0, side * 0.03), 9)
		k.cyl(FRAME, 0.055, 0.12, knee, Vector3(PI / 2.0, 0, 0))
		k.fine.disc(DressKit.HAZARD, 0.022, 0.02, knee + Vector3(0, 0, 0.07), 8)
		k.slab(FRAME, [Vector2(-0.07, 0.0), Vector2(0.07, 0.0), Vector2(0.06, 0.09), Vector2(-0.06, 0.09)], 0.2, ankle + Vector3(0, -0.09, 0.03))
		k.box(paint, Vector3(0.11, 0.035, 0.1), ankle + Vector3(0, -0.025, 0.1), Vector3(0.4, 0, 0))
	k.loft(FRAME, [Vector4(-0.07, 0.07, 0.06, 0), Vector4(0.02, 0.14, 0.09, 0), Vector4(0.1, 0.1, 0.075, 0)], Vector3(0, 0.86, 0), Vector3.ZERO, 9)
	k.box(paint, Vector3(0.13, 0.09, 0.05), Vector3(0, 0.89, 0.08))
	for ring in 3:
		k.cyl(MetalParts.STEEL.darkened(0.35), 0.072 - ring * 0.004, 0.03, Vector3(0, 0.99 + ring * 0.05, 0))
	k.loft(paint, [Vector4(-0.02, 0.1, 0.08, 0), Vector4(0.09, 0.175, 0.12, 0), Vector4(0.25, 0.19, 0.125, 0), Vector4(0.34, 0.09, 0.07, 0)], Vector3(0, 1.12, 0), Vector3.ZERO, 10)
	k.slab(paint.lightened(0.12), [Vector2(-0.14, 0.27), Vector2(0.14, 0.27), Vector2(0.155, 0.17), Vector2(0.07, 0.08), Vector2(-0.07, 0.08), Vector2(-0.155, 0.17)], 0.04, Vector3(0, 1.12, 0.125))
	k.fine.box(FRAME, Vector3(0.09, 0.06, 0.012), Vector3(0, 1.3, 0.15), Vector3.ZERO, 0.006)
	k.fine.glow(EYE if lit else Color(0.16, 0.18, 0.22), Vector3(0.045, 0.022, 0.008), Vector3(0, 1.3, 0.158), Vector3.ZERO, 1.2)
	for side: float in [-1.0, 1.0]:
		var shoulder := Vector3(side * 0.245, 1.37, 0)
		if missing == ("left" if side < 0.0 else "right"):
			# The socket and its loose leads.
			k.disc(FRAME, 0.065, shoulder + Vector3(-side * 0.03, 0, 0.08), 0.04)
			for lead in 3:
				k.hose([Color(0.6, 0.15, 0.1), FRAME, DressKit.HAZARD][lead], [shoulder, shoulder + Vector3(side * 0.08, -0.08 - lead * 0.05, 0.06), shoulder + Vector3(side * 0.04, -0.2 - lead * 0.07, 0.08)], 0.011)
			continue
		var elbow := Vector3(side * 0.31, 1.08, 0.0)
		var wrist := Vector3(side * 0.34, 0.8, 0.05)
		k.ball(FRAME, 0.062, shoulder)
		k.loft(paint, [Vector4(-0.075, 0.075, 0.085, 0), Vector4(0.01, 0.105, 0.11, 0), Vector4(0.075, 0.05, 0.055, 0)], shoulder + Vector3(side * 0.03, 0.02, 0), Vector3(0, 0, -side * 0.35), 7)
		k.rod(MetalParts.STEEL.darkened(0.3), shoulder, elbow, 0.033)
		k.ball(FRAME, 0.045, elbow)
		k.rod(FRAME, elbow, wrist, 0.03)
		k.loft(paint, [Vector4(-0.11, 0.042, 0.046, 0), Vector4(0.05, 0.066, 0.072, 0), Vector4(0.1, 0.045, 0.05, 0)], elbow.lerp(wrist, 0.52), Vector3(0, 0, side * 0.11), 9)
		k.box(MetalParts.STEEL.darkened(0.2), Vector3(0.085, 0.09, 0.08), wrist + Vector3(side * 0.01, -0.07, 0))
		for finger in 3:
			k.fine.box(FRAME, Vector3(0.022, 0.07, 0.03), wrist + Vector3(side * 0.01 + (finger - 1) * 0.03, -0.14, 0.01), Vector3.ZERO, 0.006)
	k.cyl(FRAME, 0.045, 0.1, Vector3(0, 1.49, 0))
	if missing == "head":
		for lead in 3:
			k.hose([Color(0.6, 0.15, 0.1), FRAME, DressKit.HAZARD][lead], [Vector3(0, 1.5, 0), Vector3((lead - 1) * 0.09, 1.62, 0.03), Vector3((lead - 1) * 0.2, 1.52, 0.1)], 0.012)
	else:
		head(k, Vector3(0, 1.52, 0), lit, k.random.randf_range(-0.18, 0.18), paint)
	k.piece.frame = before
	k.fine.frame = before


## A helmet with one lens, its neck at `at`.
static func head(k: DressKit, at: Vector3, lit: bool, yaw: float = 0.0, shell := SHELL) -> void:
	k.group(at, Vector3(0, yaw, 0), func() -> void:
		k.loft(shell, [Vector4(-0.02, 0.07, 0.075, 0), Vector4(0.04, 0.112, 0.108, 0), Vector4(0.14, 0.114, 0.108, -0.008),
			Vector4(0.2, 0.078, 0.076, -0.012), Vector4(0.225, 0.03, 0.035, -0.012)], Vector3.ZERO, Vector3.ZERO, 12)
		k.disc(FRAME, 0.074, Vector3(0, 0.088, 0.095), 0.04)
		k.fine.disc(DressKit.DARK, 0.052, 0.012, Vector3(0, 0.088, 0.118), 14)
		k.fine.glow(EYE if lit else Color(0.2, 0.23, 0.28), Vector3(0.048, 0.048, 0.008), Vector3(0, 0.088, 0.126), Vector3(0, 0, PI / 4.0), 1.3 if lit else 1.0)
		k.fine.box(Color(0.85, 0.9, 0.95), Vector3(0.022, 0.009, 0.004), Vector3(-0.018, 0.108, 0.134), Vector3(0, 0, 0.6), 0.001)
		k.box(FRAME, Vector3(0.1, 0.042, 0.05), Vector3(0, 0.005, 0.075))
		k.box(shell.lightened(0.14), Vector3(0.034, 0.04, 0.15), Vector3(0, 0.215, -0.02))
		for side: float in [-1.0, 1.0]:
			k.cyl(MetalParts.STEEL, 0.035, 0.03, Vector3(side * 0.116, 0.085, 0), Vector3(0, 0, PI / 2.0)))
