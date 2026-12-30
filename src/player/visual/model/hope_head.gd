class_name HopeHead
## Neck and helmet: sand crest, V shaped brow, slanted eyes and a respirator with two filters.


static func build(rig: HopeRig, palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	b.loft(palette.frame, [Vector4(-0.035, 0.052, 0.05, 0), Vector4(0.02, 0.04, 0.042, 0), Vector4(0.095, 0.046, 0.046, 0)], 8)
	for height: float in [0.0, 0.035]:
		b.cylinder(palette.suit, 0.048, 0.012, MeshBuilder.place(0, height, 0), 8)
	b.build(rig.neck)

	b.loft(palette.frame, [
		Vector4(-0.015, 0.042, 0.048, 0.022), Vector4(0.03, 0.075, 0.085, 0.002), Vector4(0.09, 0.09, 0.098, -0.008),
		Vector4(0.148, 0.084, 0.092, -0.012), Vector4(0.175, 0.05, 0.06, -0.016)], 8)
	# Dark crown under the raised central spine.
	b.loft(palette.frame, [
		Vector4(0.105, 0.1, 0.107, -0.011), Vector4(0.155, 0.088, 0.095, -0.016),
		Vector4(0.187, 0.049, 0.07, -0.016)], 10)
	b.loft(palette.armor, [
		Vector4(0.106, 0.022, 0.052, 0.059), Vector4(0.163, 0.035, 0.096, 0.0),
		Vector4(0.196, 0.03, 0.064, -0.008), Vector4(0.2, 0.023, 0.035, -0.017)], 8)
	b.plate(palette.ink, MeshBuilder.outline([-0.083, 0.124, 0.083, 0.124, 0.073, 0.057, 0, 0.028, -0.073, 0.057]),
		0.032, MeshBuilder.place(0, 0, 0.078))
	for side: float in [-1.0, 1.0]:
		# Each half of the brow follows the curve of the visor.
		var visor := MeshBuilder.place(side * 0.044, 0, 0.094, side * 0.35)
		b.plate(palette.armor, MeshBuilder.outline([-0.051, 0.128, 0.03, 0.158, 0.061, 0.134, 0.057, 0.109, -0.045, 0.086], side),
			0.027, visor, 0.005, 0.004)
		b.plate(palette.light, MeshBuilder.outline([-0.029, 0.079, 0.026, 0.092, 0.023, 0.078, -0.022, 0.066], side),
			0.008, visor * MeshBuilder.place(0, 0, 0.009), 0.001)
		var profile := MeshBuilder.place(side * 0.09, 0, 0, side * PI / 2.0)
		b.plate(palette.armor, MeshBuilder.outline([-0.069, 0.134, -0.041, 0.16, 0.085, 0.148, 0.078, 0.108, 0.01, 0.123], -side),
			0.018, profile, 0.004)
		b.plate(palette.frame, MeshBuilder.outline([-0.085, 0.081, -0.054, 0.126, -0.005, 0.125, 0.026, 0.091, 0.017, 0.047, -0.049, 0.032], -side),
			0.034, profile, 0.008, 0.012)
		b.plate(palette.orange, MeshBuilder.outline([-0.024, 0.086, 0.007, 0.052, -0.015, 0.056], -side),
			0.006, profile * MeshBuilder.place(0, 0, 0.027), 0.001)
		# Squared respirator cartridges with recessed black filters.
		var filter := MeshBuilder.place(side * 0.065, 0.012, 0.06, side * 0.76)
		b.box(palette.frame, Vector3(0.055, 0.067, 0.054), filter, 0.012)
		b.box(palette.armor, Vector3(0.047, 0.052, 0.014), filter * MeshBuilder.place(0, 0, 0.028), 0.006)
		b.box(palette.suit, Vector3(0.034, 0.041, 0.012), filter * MeshBuilder.place(0, -0.004, 0.034), 0.005)
	b.plate(palette.frame, MeshBuilder.outline([-0.043, 0.039, 0, 0.055, 0.043, 0.039, 0.023, -0.032, -0.023, -0.032]),
		0.048, MeshBuilder.place(0, 0, 0.093), 0.009)
	b.plate(palette.armor, MeshBuilder.outline([-0.013, 0.06, 0.013, 0.06, 0.046, 0.03, 0.036, 0.017, 0, 0.036, -0.036, 0.017, -0.046, 0.03]),
		0.024, MeshBuilder.place(0, 0, 0.108), 0.004)
	b.box(palette.ink, Vector3(0.027, 0.055, 0.007), MeshBuilder.place(0, 0, 0.119), 0.002)
	for step in 5:
		b.box(palette.frame, Vector3(0.019, 0.004, 0.003), MeshBuilder.place(0, 0.02 - step * 0.01, 0.124), 0.001)
	b.build(rig.head)
