class_name CoreChamberProps
## Who served the core: its terminals, the androids waiting in their cradles and the niches.


static func terminal(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.trim.lightened(0.04)
	k.shadow(1.6, 0.9)
	k.cyl(zone.base, 0.46, 0.14, Vector3(0, 0.07, 0), Vector3.ZERO, 0.88, 6)
	k.loft(stone, [Vector4(0.14, 0.3, 0.24, 0), Vector4(0.34, 0.18, 0.16, 0), Vector4(0.78, 0.14, 0.13, 0), Vector4(0.94, 0.34, 0.2, 0)], Vector3.ZERO, Vector3.ZERO, 6)
	k.glow(CoreProps.VIOLET, Vector3(0.03, 0.42, 0.02), Vector3(0, 0.56, 0.15), 1.1)
	k.group(Vector3(0, 1.0, 0.08), Vector3(0.38, 0, 0), func() -> void:
		k.box(stone.lightened(0.08), Vector3(1.12, 0.09, 0.46), Vector3.ZERO, Vector3.ZERO, 0.03)
		for row in 3:
			for key in 9:
				k.fine.glow(CoreProps.VIOLET.darkened(r.randf_range(0.2, 0.75)), Vector3(0.075, 0.012, 0.065), Vector3(-0.4 + key * 0.1, 0.05, -0.11 + row * 0.1), Vector3.ZERO, 1.0))
	# What it shows floats above it.
	k.pane(Vector3(0, 1.58, -0.08), Vector2(1.16, 0.62), Color(CoreProps.VIOLET, 0.16))
	for edge: float in [-1.0, 1.0]:
		k.fine.glow(CoreProps.VIOLET, Vector3(1.16, 0.012, 0.006), Vector3(0, 1.58 + edge * 0.31, -0.07), Vector3.ZERO, 0.9)
		k.fine.glow(CoreProps.VIOLET, Vector3(0.012, 0.16, 0.006), Vector3(edge * 0.58, 1.58 + 0.23, -0.07), Vector3.ZERO, 0.9)
		k.box(stone.darkened(0.2), Vector3(0.09, 0.14, 0.09), Vector3(edge * 0.62, 1.2, -0.08), Vector3.ZERO, 0.025)
	k.ring(CoreProps.VIOLET.lightened(0.2), Vector3(-0.32, 1.58, -0.06), 0.18, 0.008, 18)
	k.ring(CoreProps.VIOLET.lightened(0.2), Vector3(-0.32, 1.58, -0.06), 0.1, 0.006, 14)
	for line in 5:
		var long := r.randf_range(0.18, 0.56)
		k.fine.glow(CoreProps.VIOLET.lightened(0.25), Vector3(long, 0.022, 0.006), Vector3(-0.06 + long / 2.0, 1.8 - line * 0.11, -0.06), Vector3.ZERO, 0.9)
	k.lamp(Vector3(0, 1.4, 0.6), CoreProps.VIOLET, 0.6, 2.5)


static func dormant(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim.lightened(0.04)
	k.shadow(2.2, 1.0)
	for x: float in [-0.56, 0.56]:
		k.box(zone.base, Vector3(0.9, 0.14, 0.66), Vector3(x, 0.07, 0), Vector3.ZERO, 0.035)
		k.fine.glow(CoreProps.VIOLET, Vector3(0.6, 0.026, 0.012), Vector3(x, 0.08, 0.336), Vector3.ZERO, 1.0)
		# The cradle behind.
		for side: float in [-1.0, 1.0]:
			k.box(frame.darkened(0.2), Vector3(0.08, 1.9, 0.14), Vector3(x + side * 0.43, 1.06, -0.24), Vector3.ZERO, 0.02)
		k.slab(frame, [Vector2(-0.48, 0), Vector2(0.48, 0), Vector2(0.3, 0.22), Vector2(-0.3, 0.22)], 0.24, Vector3(x, 1.98, -0.2))
		k.box(frame.darkened(0.3), Vector3(0.2, 1.4, 0.1), Vector3(x, 0.84, -0.22), Vector3.ZERO, 0.02)
		var lit := r.randf() < 0.18
		FigureParts.android(k, Vector3(x, 0.14, 0), lit, ["", "", "", "left", "head"][r.randi_range(0, 4)])
		# Clamps at the waist, and the feed into the head.
		for side: float in [-1.0, 1.0]:
			k.box(frame.lightened(0.1), Vector3(0.24, 0.07, 0.1), Vector3(x + side * 0.31, 0.98, -0.02), Vector3.ZERO, 0.02)
		k.hose(DressKit.DARK.lightened(0.04), [Vector3(x, 2.0, -0.16), Vector3(x + 0.24, 1.92, -0.1), Vector3(x + 0.2, 1.68, -0.08), Vector3(x + 0.04, 1.58, -0.1)], 0.024)
		k.fine.glow(CoreProps.VIOLET if lit else CoreProps.VIOLET.darkened(0.55), Vector3(0.07, 0.07, 0.012), Vector3(x, 2.09, -0.07), Vector3(0, 0, PI / 4.0), 1.3)


static func alcove(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.trim.lightened(0.04)
	k.slab(zone.base.darkened(0.45), [Vector2(-1.1, 0.2), Vector2(-1.1, 2.56), Vector2(-0.62, 3.0), Vector2(0.62, 3.0), Vector2(1.1, 2.56), Vector2(1.1, 0.2)], 0.04, Vector3(0, 0, -0.12))
	# Pillars in drums and a lintel cut at the corners.
	for side: float in [-1.0, 1.0]:
		var x := side * 1.24
		k.box(zone.base.lightened(0.1), Vector3(0.46, 0.24, 0.5), Vector3(x, 0.12, 0), Vector3.ZERO, 0.05)
		for drum in 3:
			k.box(stone.darkened(0.1 * (drum % 2)), Vector3(0.32, 0.74, 0.34), Vector3(x, 0.63 + drum * 0.76, 0), Vector3.ZERO, 0.07)
		k.fine.glow(CoreProps.VIOLET, Vector3(0.034, 1.9, 0.012), Vector3(x, 1.4, 0.176), Vector3.ZERO, 0.9)
		k.box(zone.base.lightened(0.16), Vector3(0.48, 0.14, 0.48), Vector3(x, 2.56, 0), Vector3.ZERO, 0.04)
	k.slab(stone, [Vector2(-1.48, 2.62), Vector2(1.48, 2.62), Vector2(1.48, 2.82), Vector2(0.78, 3.4), Vector2(-0.78, 3.4), Vector2(-1.48, 2.82)], 0.4, Vector3.ZERO, Vector3.ZERO, 0.06)
	k.disc(zone.base.darkened(0.2), 0.24, Vector3(0, 3.02, 0.2), 0.06)
	CoreProps.crystal(k, Vector3(0, 3.02, 0.25), 0.32, 0.16)
	for side: float in [-1.0, 1.0]:
		for tick in 3:
			k.fine.glow(CoreProps.VIOLET, Vector3(0.11, 0.028, 0.012), Vector3(side * (0.4 + tick * 0.17), 3.02 - tick * 0.05, 0.208), Vector3.ZERO, 0.9)
	# Who stands in it.
	k.box(stone.darkened(0.25), Vector3(1.3, 0.3, 0.46), Vector3(0, 0.15, 0.04), Vector3.ZERO, 0.04)
	k.glow(CoreProps.VIOLET, Vector3(1.1, 0.036, 0.02), Vector3(0, 0.25, 0.28), 1.0)
	FigureParts.android(k, Vector3(0, 0.3, 0.02), r.randf() < 0.25, "", 1.32)
	for side: float in [-1.0, 1.0]:
		k.hose(DressKit.DARK, [Vector3(side * 0.9, 2.7, -0.06), Vector3(side * 0.66, 2.0, -0.02), Vector3(side * 0.24, 1.9, -0.06)], 0.026)
