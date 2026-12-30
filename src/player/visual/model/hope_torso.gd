class_name HopeTorso
## Chest armor with the hexagonal core, waist, belt and pouches.


static func build(rig: HopeRig, palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	_chest(b, palette)
	b.build(rig.chest)
	_waist(b, palette)
	b.build(rig.spine)
	_hips(b, palette)
	b.build(rig.hips)


static func _chest(b: MeshBuilder, palette: HopePalette) -> void:
	b.loft(palette.suit, [
		Vector4(-0.02, 0.12, 0.088, 0), Vector4(0.07, 0.155, 0.118, 0.004), Vector4(0.17, 0.187, 0.134, 0.008),
		Vector4(0.235, 0.17, 0.104, 0.004), Vector4(0.295, 0.072, 0.056, 0)], 10, Transform3D.IDENTITY, true)
	for side: float in [-1.0, 1.0]:
		var flip := -side
		b.plate(palette.armor, MeshBuilder.outline([-0.098, 0.06, -0.045, 0.092, 0.032, 0.082, 0.082, 0.038, 0.078, -0.045, 0.028, -0.078, -0.072, -0.042], flip),
			0.044, MeshBuilder.place(side * 0.092, 0.185, 0.12, side * 0.34, -0.06), 0.013, 0.02)
		b.plate(palette.armor, MeshBuilder.outline([-0.048, 0.028, 0.026, 0.038, 0.046, -0.02, -0.03, -0.03], flip),
			0.05, MeshBuilder.place(side * 0.098, 0.272, 0.045, side * 0.2, -0.75), 0.01)
		b.plate(palette.frame, MeshBuilder.outline([-0.038, 0.062, 0.032, 0.048, 0.02, -0.064, -0.03, -0.052], flip),
			0.032, MeshBuilder.place(side * 0.135, 0.065, 0.052, side * 1.0), 0.008)
		# Recessed vent and overlapping rib below each breastplate.
		b.box(palette.suit, Vector3(0.035, 0.009, 0.006),
			MeshBuilder.place(side * 0.119, 0.218, 0.145, side * 0.38, 0, side * 0.21), 0.002)
		b.plate(palette.frame, MeshBuilder.outline([-0.05, 0.01, 0.029, 0.039, 0.054, 0.018, -0.016, -0.041], flip),
			0.036, MeshBuilder.place(side * 0.112, 0.09, 0.093, side * 0.61), 0.008, 0.006)
		# Harness running down to the belt.
		b.box(palette.armor, Vector3(0.026, 0.193, 0.018), MeshBuilder.place(side * 0.062, 0.035, 0.096, side * 0.2, -0.08, -side * 0.34))
		b.box(palette.frame, Vector3(0.036, 0.025, 0.026), MeshBuilder.place(side * 0.078, 0.063, 0.109, side * 0.2, 0, -side * 0.34))
	b.plate(palette.armor, MeshBuilder.outline([-0.056, 0.042, 0.056, 0.042, 0.03, -0.042, -0.03, -0.042]),
		0.028, MeshBuilder.place(0, 0.245, 0.122, 0, -0.22), 0.008)
	b.plate(palette.armor, MeshBuilder.outline([-0.07, 0.054, 0.07, 0.054, 0.088, -0.004, 0, -0.07, -0.088, -0.004]),
		0.034, MeshBuilder.place(0, 0.146, 0.138), 0.013)
	# Core: a hexagon with a point at the top.
	var hexagon := Basis(Vector3.BACK, PI / 6.0) * Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.054, 0.028, Transform3D(hexagon, Vector3(0, 0.161, 0.168)), 6)
	b.cylinder(palette.core_light, 0.036, 0.016, Transform3D(hexagon, Vector3(0, 0.161, 0.184)), 6)
	# Lit slot under the right pectoral.
	b.box(palette.frame, Vector3(0.084, 0.032, 0.02), MeshBuilder.place(-0.128, 0.086, 0.121, -0.55, 0, 0.45), 0.006)
	b.box(palette.light, Vector3(0.062, 0.015, 0.01), MeshBuilder.place(-0.134, 0.086, 0.132, -0.55, 0, 0.45), 0.001)
	# Back.
	b.plate(palette.frame, MeshBuilder.outline([-0.1, 0.09, 0.1, 0.09, 0.072, -0.085, -0.072, -0.085]),
		0.05, MeshBuilder.place(0, 0.155, -0.1, PI), 0.016)
	b.box(palette.armor, Vector3(0.09, 0.11, 0.035), MeshBuilder.place(0, 0.17, -0.132), 0.012)


static func _waist(b: MeshBuilder, palette: HopePalette) -> void:
	b.loft(palette.suit, [Vector4(-0.035, 0.11, 0.08, 0), Vector4(0.05, 0.105, 0.08, 0), Vector4(0.155, 0.11, 0.082, 0)],
		10, Transform3D.IDENTITY, true)
	for height: float in [0.04, 0.085]:
		b.loft(palette.frame, [Vector4(height, 0.115, 0.086, 0), Vector4(height + 0.012, 0.112, 0.085, 0)], 10)
	for side: float in [-1.0, 1.0]:
		b.box(palette.armor, Vector3(0.02, 0.15, 0.012), MeshBuilder.place(side * 0.034, 0.035, 0.095, side * 0.12, 0, -side * 0.22))


static func _hips(b: MeshBuilder, palette: HopePalette) -> void:
	b.loft(palette.suit, [
		Vector4(-0.105, 0.055, 0.048, 0), Vector4(-0.052, 0.12, 0.082, 0), Vector4(0.01, 0.142, 0.095, 0),
		Vector4(0.085, 0.114, 0.084, 0), Vector4(0.125, 0.12, 0.088, 0)], 10, Transform3D.IDENTITY, true)
	b.loft(palette.frame, [Vector4(0.068, 0.153, 0.116, 0), Vector4(0.13, 0.147, 0.105, 0)], 10)
	b.plate(palette.armor, MeshBuilder.outline([-0.042, 0.028, 0.042, 0.028, 0.032, -0.028, -0.032, -0.028]),
		0.024, MeshBuilder.place(0, 0.094, 0.119), 0.007)
	b.box(palette.frame, Vector3(0.036, 0.024, 0.012), MeshBuilder.place(0, 0.094, 0.133))
	for side: float in [-1.0, 1.0]:
		b.box(palette.armor, Vector3(0.037, 0.056, 0.024), MeshBuilder.place(side * 0.082, 0.095, 0.1, side * 0.66), 0.006)
	b.box(palette.frame, Vector3(0.076, 0.11, 0.062), MeshBuilder.place(-0.155, 0.05, 0.052, -0.75), 0.014)
	b.box(palette.armor, Vector3(0.082, 0.028, 0.07), MeshBuilder.place(-0.155, 0.098, 0.052, -0.75), 0.008)
	b.box(palette.ink, Vector3(0.012, 0.04, 0.012), MeshBuilder.place(-0.178, 0.072, 0.074, -0.75))
	b.box(palette.frame, Vector3(0.07, 0.085, 0.045), MeshBuilder.place(0.07, 0.065, -0.11, PI), 0.012)
