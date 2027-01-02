class_name PerimeterWallProps
## Set into the perimeter's walls: the sealed blast door and the bank of monitors.


static func blast_door(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim
	var leaf := zone.base.lightened(0.18)
	# The frame, in bolted blocks.
	k.fine.box(DressKit.DARK, Vector3(2.8, 3.0, 0.06), Vector3(0, 1.5, -0.1))
	for side: float in [-1.0, 1.0]:
		for block in 4:
			var at := Vector3(side * 1.53, 0.41 + block * 0.8, 0.02)
			k.box(steel.darkened(0.08 * (block % 2)), Vector3(0.34, 0.78, 0.4), at, Vector3.ZERO, 0.05)
			MetalParts.bolts(k, MetalParts.STEEL, [at + Vector3(0, 0.24, 0.21), at + Vector3(0, -0.24, 0.21)], 0.045)
	k.box(steel, Vector3(3.44, 0.36, 0.44), Vector3(0, 3.4, 0.02), Vector3.ZERO, 0.06)
	k.hazard(Vector3(0, 3.4, 0.25), 2.3, 0.17)
	# Two leaves that bite into each other.
	k.slab(leaf, [Vector2(-1.36, 0.02), Vector2(-0.02, 0.02), Vector2(-0.02, 0.86), Vector2(0.2, 1.02), Vector2(0.2, 1.3), Vector2(-0.02, 1.46),
		Vector2(-0.02, 3.2), Vector2(-1.36, 3.2)], 0.16, Vector3(0, 0, 0.02), Vector3.ZERO, 0.035)
	k.slab(leaf.darkened(0.1), [Vector2(0.02, 0.02), Vector2(1.36, 0.02), Vector2(1.36, 3.2), Vector2(0.02, 3.2), Vector2(0.02, 1.47),
		Vector2(0.24, 1.31), Vector2(0.24, 1.01), Vector2(0.02, 0.85)], 0.16, Vector3(0, 0, 0.02), Vector3.ZERO, 0.035)
	for side: float in [-1.0, 1.0]:
		var x := side * 0.72
		MetalParts.panel(k, leaf.lightened(0.05), Vector2(1.06, 0.62), Vector3(x, 2.68, 0.13))
		MetalParts.panel(k, leaf.lightened(0.05), Vector2(1.06, 0.34), Vector3(x, 0.54, 0.13))
		k.rod(steel.darkened(0.25), Vector3(side * 1.36, 2.06, 0.13), Vector3(side * 1.02, 2.06, 0.13), 0.075, 10)
		MetalParts.piston(k, steel, Vector3(side * 1.3, 1.62, 0.16), Vector3(side * 0.56, 1.2, 0.16), 0.055)
	k.hazard(Vector3(0, 0.19, 0.13), 2.66, 0.24)
	k.label("BLOCK %d" % r.randi_range(2, 9), Vector3(-0.66, 2.17, 0.15), 0.26, 1.0, Color(0.92, 0.86, 0.74))
	k.label("SEALED", Vector3(0.66, 2.17, 0.15), 0.2, 0.9, Color(0.92, 0.5, 0.36))
	# The lock wheel.
	var lock := Vector3(0.1, 1.16, 0.17)
	k.disc(steel.darkened(0.2), 0.36, lock, 0.1)
	for tooth in 12:
		var a := TAU * tooth / 12.0
		k.box(steel.darkened(0.1), Vector3(0.09, 0.09, 0.08), lock + Vector3(cos(a), sin(a), 0) * 0.38, Vector3(0, 0, a), 0.015)
	MetalParts.valve_wheel(k, DressKit.HAZARD.darkened(0.1), lock + Vector3(0, 0, 0.1), 0.25, 6)
	# Keypad on the frame and the lamp that says no.
	k.box(DressKit.DARK.lightened(0.12), Vector3(0.22, 0.34, 0.08), Vector3(1.52, 1.35, 0.25), Vector3.ZERO, 0.02)
	k.fine.glow(PerimeterProps.EYE, Vector3(0.13, 0.06, 0.008), Vector3(1.52, 1.45, 0.295), Vector3.ZERO, 1.1)
	for key in 9:
		k.fine.box(MetalParts.STEEL, Vector3(0.038, 0.038, 0.012), Vector3(1.47 + (key % 3) * 0.05, 1.35 - (key / 3) * 0.055, 0.295), Vector3.ZERO, 0.006)
	k.beacon(Vector3(0, 3.66, 0.1), PerimeterProps.EYE)
	k.cyl(steel.darkened(0.3), 0.12, 0.08, Vector3(0, 3.6, 0.1))


static func monitor_bank(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim
	var casing := zone.trim.darkened(0.3)
	for x: float in [-1.46, 1.46]:
		k.box(steel.darkened(0.1), Vector3(0.1, 2.9, 0.16), Vector3(x, 1.45, -0.1), Vector3.ZERO, 0.02)
		k.box(steel.darkened(0.25), Vector3(0.28, 0.1, 0.5), Vector3(x, 0.05, 0), Vector3.ZERO, 0.02)
	for y: float in [1.62, 2.34, 3.0]:
		k.box(steel.darkened(0.2), Vector3(2.92, 0.07, 0.1), Vector3(0, y, -0.12), Vector3.ZERO, 0.012)
	var contents := ["feed", "feed", "feed", "static", "map", "alert", "off", "feed"]
	var spots := [[-0.92, 2.6, 0.88, 0.66], [0.0, 2.66, 0.84, 0.6], [0.92, 2.58, 0.86, 0.68], [-0.86, 1.86, 0.98, 0.72], [0.16, 1.9, 0.94, 0.7], [1.06, 1.84, 0.7, 0.58]]
	for spot: Array in spots:
		var content: String = contents[r.randi_range(0, contents.size() - 1)]
		var tint: Color = PerimeterProps.EYE if content == "alert" else zone.light
		k.group(Vector3(spot[0], spot[1], 0.02), Vector3(r.randf_range(-0.03, 0.03), -spot[0] * 0.14, r.randf_range(-0.025, 0.025)), func() -> void:
			ScreenParts.screen(k, Vector3.ZERO, Vector2(spot[2], spot[3]), content, tint, casing))
	# The desk under them, and the wires down the back.
	k.box(steel.lightened(0.08), Vector3(2.9, 0.09, 0.56), Vector3(0, 1.3, 0.08), Vector3.ZERO, 0.025)
	k.box(casing, Vector3(1.0, 0.05, 0.26), Vector3(-0.42, 1.37, 0.14), Vector3.ZERO, 0.012)
	for key in 14:
		k.fine.box(DressKit.DARK.lightened(0.2), Vector3(0.05, 0.026, 0.14), Vector3(-0.83 + key * 0.063, 1.405, 0.14), Vector3.ZERO, 0.006)
	k.fine.cylinder(zone.accent.darkened(0.2), 0.055, 0.13, Vector3(0.5, 1.41, 0.18), Vector3.ZERO, 12)
	k.box(casing, Vector3(1.1, 0.86, 0.4), Vector3(0.7, 0.5, -0.05), Vector3.ZERO, 0.03)
	MetalParts.louvres(k, casing.lightened(0.2), Vector3(0.45, 0.5, 0.16), Vector2(0.4, 0.5), 0.07)
	for led in 6:
		k.fine.glow(zone.light if led % 3 else PerimeterProps.EYE, Vector3(0.045, 0.02, 0.008), Vector3(0.82 + (led % 3) * 0.1, 0.72 - (led / 3) * 0.09, 0.155), Vector3.ZERO, 1.2)
	for wire in 4:
		var x := -1.1 + wire * 0.36
		k.hose([DressKit.DARK, DressKit.DARK.lightened(0.08), ServerParts.LEAD[1].darkened(0.3), ServerParts.LEAD[2]][wire], [Vector3(x, 1.5, -0.14), Vector3(x + 0.16, 0.8, 0.0), Vector3(x + 0.06, 0.1, 0.1), Vector3(x + 0.5, 0.03, 0.14)], 0.022)
