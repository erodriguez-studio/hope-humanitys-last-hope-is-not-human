class_name AndroidTorso
## The trunk of the slim androids: layered faceted plates over a chest, a narrow waist and a pelvis of
## bare black cables.


## Without the light on its sternum, which each android has its own.
static func chest(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.loft(palette.frame, [Vector4(-0.03, 0.07, 0.065, 0), Vector4(0.08, 0.115, 0.095, 0), Vector4(0.19, 0.16, 0.11, 0),
		Vector4(0.255, 0.145, 0.09, -0.005), Vector4(0.3, 0.055, 0.05, -0.01)], 10)
	for side: float in [-1.0, 1.0]:
		# Pectoral, collar and two ribs a side.
		b.plate(palette.armor, MeshBuilder.outline(
			[0.032, 0.248, 0.135, 0.274, 0.192, 0.218, 0.135, 0.142, 0.06, 0.148, 0.032, 0.182], side),
			0.05, MeshBuilder.place(0, 0, 0.116, side * 0.24, -0.08), 0.012, 0.022)
		b.plate(palette.armor, MeshBuilder.outline([0.03, 0.283, 0.105, 0.322, 0.178, 0.282, 0.062, 0.262], side),
			0.05, MeshBuilder.place(0, 0, 0.086, side * 0.2, -0.15), 0.01)
		b.plate(palette.armor, MeshBuilder.outline([0.042, 0.128, 0.157, 0.148, 0.138, 0.112, 0.057, 0.088], side),
			0.035, MeshBuilder.place(0, 0, 0.11, side * 0.3), 0.008)
		b.plate(palette.armor, MeshBuilder.outline([0.035, 0.074, 0.12, 0.098, 0.106, 0.068, 0.048, 0.042], side),
			0.03, MeshBuilder.place(0, 0, 0.094, side * 0.3), 0.007)
		for height: float in [0.17, 0.12, 0.07]:
			b.hose(palette.frame, [Vector3(side * 0.07, height - 0.04, 0.085), Vector3(side * 0.138, height, 0.018),
				Vector3(side * 0.09, height + 0.02, -0.085)], 0.014)
	# The panel the light sits in, and the back.
	b.plate(palette.frame, MeshBuilder.outline([-0.042, 0.262, 0.042, 0.262, 0.036, 0.15, 0.0, 0.118, -0.036, 0.15]),
		0.04, MeshBuilder.place(0, 0, 0.118), 0.008)
	b.plate(palette.armor, MeshBuilder.outline([-0.12, 0.275, 0.12, 0.275, 0.07, 0.085, -0.07, 0.085]),
		0.045, MeshBuilder.place(0, 0, -0.11), 0.014)
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.046, 0.2, -0.134, PI), Vector2(0.05, 0.08), 3)


## Bundles of cable for a waist, chevron plates stepping down its front and the segments of its spine.
static func abdomen(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.loft(palette.frame, [Vector4(-0.07, 0.065, 0.055, 0), Vector4(0.04, 0.052, 0.048, 0), Vector4(0.16, 0.08, 0.065, 0)], 10)
	for side: float in [-1.0, 1.0]:
		b.hose(palette.frame, [Vector3(side * 0.074, -0.09, 0.02), Vector3(side * 0.056, 0.03, 0.04),
			Vector3(side * 0.105, 0.17, 0.034)], 0.019)
		b.hose(palette.ink, [Vector3(side * 0.102, -0.08, -0.02), Vector3(side * 0.078, 0.04, -0.012),
			Vector3(side * 0.124, 0.17, -0.03)], 0.016)
		b.hose(palette.ink, [Vector3(side * 0.03, -0.08, 0.05), Vector3(side * 0.05, 0.04, 0.052),
			Vector3(side * 0.064, 0.16, 0.066)], 0.012)
	for step in 3:
		var y := 0.102 - step * 0.056
		var w := 0.07 - step * 0.01
		b.plate(palette.armor, MeshBuilder.outline([-w, y + 0.04, 0.0, y + 0.016, w, y + 0.04, w * 0.82, y - 0.002,
			0.0, y - 0.03, -w * 0.82, y - 0.002]), 0.034, MeshBuilder.place(0, 0, 0.066 - step * 0.003), 0.005)
	for step in 4:
		b.box(palette.metal, Vector3(0.05, 0.03, 0.044), MeshBuilder.place(0, -0.035 + step * 0.056, -0.06), 0.008)


## The crotch plate, and a wing of belt rising over each hip with its light.
static func pelvis(b: MeshBuilder, palette: EnemyPalette, glow: Material) -> void:
	b.loft(palette.frame, [Vector4(-0.1, 0.045, 0.045, 0), Vector4(-0.02, 0.105, 0.078, 0), Vector4(0.07, 0.082, 0.062, 0)], 10)
	b.plate(palette.armor, MeshBuilder.outline(
		[-0.062, 0.03, 0.062, 0.03, 0.042, -0.055, 0.0, -0.118, -0.042, -0.055]),
		0.045, MeshBuilder.place(0, 0, 0.08, 0, -0.08), 0.01, 0.016)
	for side: float in [-1.0, 1.0]:
		var wing := MeshBuilder.place(0, 0, 0.068, side * 0.4)
		b.plate(palette.armor, MeshBuilder.outline([0.05, 0.032, 0.132, 0.096, 0.164, 0.072, 0.15, 0.032, 0.07, -0.012], side),
			0.05, wing, 0.01)
		b.box(glow, Vector3(0.034, 0.015, 0.012), wing * MeshBuilder.place(side * 0.128, 0.062, 0.027, 0, 0, side * 0.65), 0.002)
		EnemyParts.fin(b, palette.armor, [0.035, 0.05, -0.07, 0.075, -0.1, -0.025, -0.035, -0.075, 0.035, -0.012],
			0.03, side * 0.132)
