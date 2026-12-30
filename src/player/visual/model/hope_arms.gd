class_name HopeArms
## Shoulders with their pauldrons, the arm cannon on the right and the armored hand on the left.


static func build(rig: HopeRig, palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		_upper(b, palette, side)
		b.build(rig.shoulders[index])
		_elbow(b, palette, side)
		if index == 0:
			_cannon(b, palette)
		else:
			_forearm(b, palette)
		b.build(rig.elbows[index])
	_hand(b, palette)
	b.build(rig.wrists[1])


static func _upper(b: MeshBuilder, palette: HopePalette, side: float) -> void:
	var cannon := side < 0.0
	b.ball(palette.frame, 0.056, Transform3D.IDENTITY)
	b.loft(palette.suit, [
		Vector4(0.01, 0.052, 0.052, 0), Vector4(-0.085, 0.07, 0.068, 0), Vector4(-0.19, 0.054, 0.055, 0),
		Vector4(-0.262, 0.042, 0.042, 0)], 10, Transform3D.IDENTITY, true)
	var tilt := MeshBuilder.place(side * 0.045, 0.022, 0, 0, 0, -side * 0.36)
	b.loft(palette.frame if cannon else palette.armor, [
		Vector4(-0.068, 0.09, 0.102, 0), Vector4(-0.012, 0.11, 0.118, 0), Vector4(0.052, 0.088, 0.096, 0),
		Vector4(0.088, 0.036, 0.046, 0)], 6, tilt)
	b.loft(palette.armor if cannon else palette.frame, [Vector4(-0.096, 0.078, 0.09, 0), Vector4(-0.064, 0.098, 0.11, 0)], 6, tilt)
	if cannon:
		# Swept shell over the shoulder joint. Its markings sit flush on the outer face.
		var shell := tilt * MeshBuilder.place(-0.062, 0.012, 0.067, -0.78, -0.15, 0.08)
		b.plate(palette.frame, MeshBuilder.outline([
			-0.136, -0.056, -0.082, 0.057, 0.016, 0.092, 0.092, 0.066,
			0.125, 0.005, 0.096, -0.035, 0.039, -0.034, -0.034, -0.088, -0.098, -0.086]),
			0.062, shell, 0.011)
		for step in 2:
			var mark := shell * MeshBuilder.place(-0.041 + step * 0.043, 0.001, 0.033)
			b.plate(palette.orange, MeshBuilder.outline([-0.05, -0.048, -0.028, -0.009, 0.036, 0.043, 0.014, 0.001]),
				0.004, mark, 0.001)
		# Raised ridge along the top.
		b.plate(palette.frame, MeshBuilder.outline([-0.075, 0.062, 0.05, 0.082, 0.085, 0.13, -0.03, 0.105]),
			0.05, tilt * MeshBuilder.place(0, 0, 0, side * PI / 2.0), 0.012)
	else:
		b.plate(palette.armor, MeshBuilder.outline([-0.03, -0.09, 0.03, -0.1, 0.018, -0.2, -0.022, -0.19]),
			0.02, MeshBuilder.place(side * 0.056, 0, 0, side * PI / 2.0), 0.007)


static func _elbow(b: MeshBuilder, palette: HopePalette, side: float) -> void:
	var axis := Basis(Vector3.BACK, PI / 2.0)
	b.cylinder(palette.frame, 0.045, 0.096, Transform3D(axis, Vector3.ZERO), 10)
	b.cylinder(palette.frame, 0.033, 0.014, Transform3D(axis, Vector3(side * 0.052, 0, 0)), 12)
	b.cylinder(palette.light, 0.021, 0.012, Transform3D(axis, Vector3(side * 0.059, 0, 0)), 12)


static func _cannon(b: MeshBuilder, palette: HopePalette) -> void:
	b.loft(palette.frame, [
		Vector4(-0.025, 0.048, 0.05, 0), Vector4(-0.062, 0.086, 0.09, 0), Vector4(-0.19, 0.08, 0.085, 0),
		Vector4(-0.235, 0.056, 0.06, 0), Vector4(-0.262, 0.065, 0.069, 0), Vector4(-0.315, 0.048, 0.05, 0)], 8)
	b.plate(palette.armor, MeshBuilder.outline([-0.056, -0.038, 0.05, -0.038, 0.066, -0.095, 0.038, -0.15, 0.042, -0.228, -0.018, -0.248, -0.05, -0.178, -0.068, -0.095]),
		0.032, MeshBuilder.place(0, 0, 0.08), 0.011, 0.018)
	b.plate(palette.orange, MeshBuilder.outline([0.026, -0.152, 0.042, -0.14, 0.044, -0.222, 0.028, -0.232]),
		0.008, MeshBuilder.place(0, 0, 0.099), 0.001)
	# Outer side, the one facing the camera when Hope runs to the right.
	var outer := -PI / 2.0
	b.plate(palette.armor, MeshBuilder.outline([-0.048, -0.045, 0.048, -0.052, 0.038, -0.172, -0.004, -0.205, -0.044, -0.155]),
		0.026, MeshBuilder.place(-0.078, 0, 0, outer), 0.009, 0.008)
	b.plate(palette.orange, MeshBuilder.outline([0.008, -0.105, 0.03, -0.098, 0.0, -0.176, -0.022, -0.166]),
		0.008, MeshBuilder.place(-0.098, 0, 0, outer), 0.001)
	b.box(palette.frame, Vector3(0.038, 0.096, 0.016), MeshBuilder.place(-0.067, -0.258, 0.014, outer), 0.006)
	b.box(palette.light, Vector3(0.02, 0.072, 0.008), MeshBuilder.place(-0.077, -0.258, 0.014, outer), 0.001)
	b.box(palette.ink, Vector3(0.012, 0.044, 0.007), MeshBuilder.place(-0.102, -0.087, -0.018, outer, 0, -0.12), 0.002)
	b.loft(palette.armor, [Vector4(-0.301, 0.056, 0.058, 0), Vector4(-0.345, 0.043, 0.046, 0)], 8)
	# Segmented back.
	for step in 3:
		b.box(palette.frame, Vector3(0.08, 0.042, 0.04), MeshBuilder.place(0, -0.075 - step * 0.052, -0.082, 0, 0.14), 0.01)
	b.box(palette.armor, Vector3(0.05, 0.075, 0.02), MeshBuilder.place(0, -0.27, -0.064), 0.008)
	# Nozzle, lit collar and barrel.
	b.loft(palette.frame, [Vector4(-0.315, 0.05, 0.052, 0), Vector4(-0.372, 0.031, 0.031, 0)], 8)
	b.cylinder(palette.cannon_light, 0.032, 0.016, MeshBuilder.place(0, -0.381, 0), 12)
	b.cylinder(palette.frame, 0.018, 0.058, MeshBuilder.place(0, -0.416, 0), 10)
	b.cylinder(palette.armor, 0.022, 0.01, MeshBuilder.place(0, -0.443, 0), 10)
	b.cylinder(palette.ink, 0.012, 0.012, MeshBuilder.place(0, -0.447, 0), 8)


static func _forearm(b: MeshBuilder, palette: HopePalette) -> void:
	b.loft(palette.suit, [Vector4(-0.01, 0.042, 0.042, 0), Vector4(-0.085, 0.05, 0.052, 0), Vector4(-0.262, 0.029, 0.031, 0)],
		10, Transform3D.IDENTITY, true)
	b.plate(palette.armor, MeshBuilder.outline([-0.04, -0.045, 0.04, -0.045, 0.052, -0.098, 0.03, -0.218, -0.022, -0.224, -0.046, -0.1]),
		0.024, MeshBuilder.place(0, 0, 0.044), 0.008, 0.012)
	b.plate(palette.armor, MeshBuilder.outline([-0.036, -0.048, 0.036, -0.058, 0.022, -0.205, -0.028, -0.175]),
		0.022, MeshBuilder.place(0.048, 0, -0.004, PI / 2.0), 0.008)
	b.box(palette.light, Vector3(0.012, 0.042, 0.008), MeshBuilder.place(0.062, -0.095, -0.004, PI / 2.0), 0.001)
	b.loft(palette.frame, [Vector4(-0.232, 0.036, 0.038, 0), Vector4(-0.272, 0.033, 0.035, 0)], 8)


static func _hand(b: MeshBuilder, palette: HopePalette) -> void:
	# Palm faces the thigh. Each finger curls in two places from a separate knuckle.
	b.box(palette.suit, Vector3(0.054, 0.072, 0.08), MeshBuilder.place(0, -0.031, 0), 0.011)
	b.plate(palette.armor, MeshBuilder.outline([-0.034, -0.013, 0.032, -0.004, 0.044, -0.045, 0.012, -0.062, -0.034, -0.05]),
		0.016, MeshBuilder.place(0.027, 0, 0, PI / 2.0), 0.005, 0.004)
	for finger in 4:
		var z := 0.032 - finger * 0.021
		var reach := 0.046 - 0.004 * absf(finger - 1.0)
		var base := MeshBuilder.place(0.009, -0.06, z, 0, 0, -0.15 - finger * 0.085)
		b.box(palette.frame, Vector3(0.023, reach, 0.019), base * MeshBuilder.place(0, -reach * 0.5, 0), 0.004)
		b.box(palette.armor, Vector3(0.009, 0.021, 0.017), base * MeshBuilder.place(0.011, -0.012, 0), 0.003)
		var middle := base * MeshBuilder.place(0, -reach, 0, 0, 0, -0.67)
		b.box(palette.frame, Vector3(0.02, 0.031, 0.018), middle * MeshBuilder.place(0, -0.015, 0), 0.003)
		b.box(palette.frame, Vector3(0.016, 0.025, 0.017), middle * MeshBuilder.place(-0.005, -0.039, 0, 0, 0, -0.62), 0.004)
	b.box(palette.armor, Vector3(0.024, 0.041, 0.028), MeshBuilder.place(-0.023, -0.035, 0.039, 0, 0, -0.69), 0.006)
	b.box(palette.frame, Vector3(0.02, 0.036, 0.022), MeshBuilder.place(-0.038, -0.066, 0.042, 0, 0.28, -0.12), 0.004)
