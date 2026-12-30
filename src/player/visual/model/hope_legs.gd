class_name HopeLegs
## Baggy trousers, angular knee pads, shin guards and heavy boots.


static func build(rig: HopeRig, palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		_thigh(b, palette, side)
		b.build(rig.thighs[index])
		_shin(b, palette, side)
		b.build(rig.knees[index])
		_boot(b, palette, side)
		b.build(rig.ankles[index])


static func _thigh(b: MeshBuilder, palette: HopePalette, side: float) -> void:
	var outer := side * PI / 2.0
	b.loft(palette.suit, [
		Vector4(0.04, 0.07, 0.076, 0), Vector4(-0.065, 0.105, 0.106, 0.004), Vector4(-0.2, 0.098, 0.102, 0.004),
		Vector4(-0.317, 0.082, 0.089, 0.003), Vector4(-0.375, 0.098, 0.091, -0.009), Vector4(-0.416, 0.077, 0.075, 0), Vector4(-0.475, 0.048, 0.052, 0)],
		10)
	# Angular fabric folds above the hard shin shell.
	b.plate(palette.suit, MeshBuilder.outline([-0.081, -0.279, 0.069, -0.367, 0.027, -0.409, -0.056, -0.372], side),
		0.038, MeshBuilder.place(side * 0.006, 0, 0.06), 0.012, 0.017)
	b.plate(palette.armor, MeshBuilder.outline([-0.032, -0.02, 0.034, -0.032, 0.026, -0.255, 0.0, -0.31, -0.028, -0.2]),
		0.024, MeshBuilder.place(side * 0.102, 0, 0, outer), 0.009)
	b.plate(palette.orange, MeshBuilder.outline([-0.018, -0.205, 0.02, -0.21, 0.001, -0.275]),
		0.008, MeshBuilder.place(side * 0.117, 0, 0, outer), 0.001)
	if side < 0.0:
		b.loft(palette.frame, [Vector4(-0.15, 0.106, 0.11, 0.004), Vector4(-0.182, 0.104, 0.108, 0.004)], 10)
		b.box(palette.armor, Vector3(0.034, 0.044, 0.014), MeshBuilder.place(-0.038, -0.166, 0.11, -0.3), 0.004)
		b.plate(palette.armor, MeshBuilder.outline([-0.022, -0.02, 0.022, -0.02, 0.014, -0.215, -0.006, -0.235]),
			0.016, MeshBuilder.place(0.016, 0, 0.106, 0.1, 0.02), 0.006)


static func _shin(b: MeshBuilder, palette: HopePalette, side: float) -> void:
	var outer := side * PI / 2.0
	var axis := Basis(Vector3.BACK, PI / 2.0)
	b.cylinder(palette.frame, 0.056, 0.108, Transform3D(axis, Vector3.ZERO), 10)
	b.cylinder(palette.frame, 0.031, 0.014, Transform3D(axis, Vector3(side * 0.06, -0.004, 0)), 12)
	b.cylinder(palette.light, 0.017, 0.012, Transform3D(axis, Vector3(side * 0.067, -0.004, 0)), 12)
	b.plate(palette.armor, MeshBuilder.outline([-0.058, 0.068, 0.0, 0.1, 0.058, 0.068, 0.072, -0.01, 0.026, -0.07, -0.026, -0.07, -0.072, -0.01]),
		0.065, MeshBuilder.place(0, 0.004, 0.074), 0.017, 0.032)
	b.loft(palette.frame, [
		Vector4(-0.03, 0.05, 0.055, 0), Vector4(-0.12, 0.07, 0.08, -0.012), Vector4(-0.27, 0.054, 0.058, -0.006),
		Vector4(-0.39, 0.042, 0.046, 0), Vector4(-0.452, 0.048, 0.052, 0)], 8)
	b.plate(palette.armor, MeshBuilder.outline([-0.046, -0.085, 0.046, -0.085, 0.06, -0.17, 0.034, -0.395, -0.034, -0.395, -0.06, -0.17]),
		0.048, MeshBuilder.place(0, 0, 0.059), 0.012, 0.019)
	b.plate(palette.frame, MeshBuilder.outline([-0.042, -0.085, 0.036, -0.1, 0.022, -0.265, -0.032, -0.21]),
		0.024, MeshBuilder.place(side * 0.064, 0, -0.012, outer), 0.009)
	b.plate(palette.orange, MeshBuilder.outline([-0.018, -0.118, 0.018, -0.125, -0.004, -0.182]),
		0.008, MeshBuilder.place(side * 0.079, 0, -0.012, outer), 0.001)


static func _boot(b: MeshBuilder, palette: HopePalette, side: float) -> void:
	b.plate(palette.frame, MeshBuilder.outline([-0.063, 0.062, -0.015, 0.08, 0.041, 0.035, 0.024, -0.049, -0.067, -0.072], -side),
		0.028, MeshBuilder.place(side * 0.059, 0, 0, side * PI / 2.0), 0.009, 0.009)
	# Layered instep and tread blocks.
	b.box(palette.frame, Vector3(0.119, 0.033, 0.065), MeshBuilder.place(0, -0.069, 0.075, 0, 0.41), 0.009)
	b.box(palette.armor, Vector3(0.122, 0.025, 0.074), MeshBuilder.place(0, -0.092, 0.125, 0, 0.17), 0.007)
	for step in 4:
		b.box(palette.frame, Vector3(0.137, 0.026, 0.043), MeshBuilder.place(0, -0.158, -0.076 + step * 0.076), 0.004)
	# Profiles are drawn in side view: x is forward.
	var profile := -PI / 2.0
	b.loft(palette.frame, [Vector4(0.062, 0.056, 0.062, 0), Vector4(0.002, 0.072, 0.082, 0), Vector4(-0.062, 0.064, 0.072, 0)], 8)
	b.plate(palette.armor, MeshBuilder.outline([-0.038, 0.042, 0.038, 0.042, 0.048, -0.012, 0, -0.04, -0.048, -0.012]),
		0.024, MeshBuilder.place(0, 0, 0.078), 0.008, 0.008)
	b.plate(palette.frame, MeshBuilder.outline([-0.088, -0.035, 0.025, -0.028, 0.078, -0.078, 0.158, -0.104, 0.174, -0.138, -0.092, -0.138]),
		0.114, MeshBuilder.place(0, 0, 0, profile), 0.02)
	b.plate(palette.armor, MeshBuilder.outline([0.056, -0.076, 0.16, -0.106, 0.18, -0.138, 0.072, -0.14]),
		0.122, MeshBuilder.place(0, 0, 0, profile), 0.018)
	b.plate(palette.suit, MeshBuilder.outline([-0.102, -0.132, 0.186, -0.132, 0.174, -0.17, -0.096, -0.17]),
		0.128, MeshBuilder.place(0, 0, 0, profile), 0.012)
	b.plate(palette.armor, MeshBuilder.outline([-0.108, -0.035, -0.07, -0.045, -0.062, -0.132, -0.104, -0.132]),
		0.094, MeshBuilder.place(0, 0, 0, profile), 0.012)
	b.plate(palette.orange, MeshBuilder.outline([-0.024, -0.088, 0.022, -0.094, 0.01, -0.128, -0.022, -0.128]),
		0.01, MeshBuilder.place(side * 0.059, 0, -0.048, side * PI / 2.0), 0.001)
