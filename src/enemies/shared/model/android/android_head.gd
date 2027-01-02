class_name AndroidHead
## The head of the slim androids (Ripper and Blaster): a smooth faceted helmet split down the middle,
## a narrow chin, two slanted eyes and a disc for an ear on each side, over a bare neck of cables.


static func neck(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.cylinder(palette.frame, 0.028, 0.13, MeshBuilder.place(0, 0.02, -0.005), 8)
	for angle: float in [0.55, 1.5, 2.5, -0.55, -1.5, -2.5]:
		var out := Vector3(sin(angle), 0, cos(angle))
		b.hose(palette.frame if absf(angle) < 1.0 else palette.ink, [out * 0.064 + Vector3(0, -0.055, 0),
			out * 0.034 + Vector3(0, 0.015, 0), out * 0.044 + Vector3(0, 0.085, -0.005)], 0.011)


static func head(b: MeshBuilder, palette: EnemyPalette) -> void:
	# The skull, from a small chin forward up to a round crown.
	b.loft(palette.armor, [Vector4(0.0, 0.024, 0.026, 0.064), Vector4(0.045, 0.054, 0.064, 0.034),
		Vector4(0.095, 0.075, 0.09, 0.01), Vector4(0.15, 0.08, 0.1, -0.006), Vector4(0.198, 0.062, 0.08, -0.012),
		Vector4(0.226, 0.024, 0.04, -0.014)], 10)
	# Face mask, and the brow in two halves with the seam between them.
	b.plate(palette.armor, MeshBuilder.outline(
		[-0.052, 0.093, 0.052, 0.093, 0.04, 0.046, 0.018, -0.004, -0.018, -0.004, -0.04, 0.046]),
		0.03, MeshBuilder.place(0, 0, 0.09), 0.007, 0.016)
	for side: float in [-1.0, 1.0]:
		b.plate(palette.armor, MeshBuilder.outline([0.004, -0.038, 0.074, -0.03, 0.05, 0.032, 0.004, 0.044], side),
			0.03, MeshBuilder.place(0, 0.148, 0.086, 0, -0.28), 0.006)
	b.box(palette.ink, Vector3(0.132, 0.024, 0.03), MeshBuilder.place(0, 0.103, 0.082), 0.004)
	for side: float in [-1.0, 1.0]:
		# Slanted slits that wrap round toward the temples, so they show from the side.
		b.box(palette.eye, Vector3(0.036, 0.012, 0.012), MeshBuilder.place(side * 0.033, 0.103, 0.1, 0, 0, side * 0.3), 0.002)
		b.box(palette.eye, Vector3(0.03, 0.01, 0.012), MeshBuilder.place(side * 0.063, 0.11, 0.08, side * 0.85, 0, side * 0.25), 0.002)
		var ear := Basis(Vector3.BACK, PI / 2.0)
		b.cylinder(palette.frame, 0.037, 0.03, Transform3D(ear, Vector3(side * 0.082, 0.093, -0.012)), 10)
		b.cylinder(palette.armor, 0.028, 0.04, Transform3D(ear, Vector3(side * 0.084, 0.093, -0.012)), 10)
		b.cylinder(palette.ink, 0.012, 0.046, Transform3D(ear, Vector3(side * 0.085, 0.093, -0.012)), 8)
	b.box(palette.ink, Vector3(0.005, 0.005, 0.09), MeshBuilder.place(0, 0.227, -0.012), 0.001)
