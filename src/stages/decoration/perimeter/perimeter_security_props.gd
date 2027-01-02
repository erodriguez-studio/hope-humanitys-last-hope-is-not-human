class_name PerimeterSecurityProps
## What watched the way in: sentry turrets, identity posts, the scanning arch and the cameras.


static func sentry(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var armor := zone.trim.lightened(0.12)
	var iron := DressKit.DARK.lightened(0.16)
	var way := -1.0 if r.randf() < 0.5 else 1.0
	k.shadow(1.9, 1.2)
	var hub := Vector3(0, 0.62, 0)
	for foot: Vector3 in [Vector3(-0.62, 0.04, 0.24), Vector3(0.62, 0.04, 0.24), Vector3(0.06, 0.04, -0.5)]:
		var knee := hub.lerp(foot, 0.55) + Vector3(0, 0.1, 0)
		k.rod(zone.trim, hub, knee, 0.055, 8)
		MetalParts.piston(k, zone.trim.darkened(0.2), knee, foot + Vector3(0, 0.04, 0), 0.042)
		k.box(iron, Vector3(0.24, 0.07, 0.2), foot, Vector3.ZERO, 0.02)
	k.cyl(zone.trim, 0.15, 0.3, Vector3(0, 0.66, 0))
	k.cyl(zone.base.lightened(0.12), 0.24, 0.09, Vector3(0, 0.85, 0))
	# Shut down, its guns hanging: it knows Hope.
	k.group(Vector3(0, 1.14, 0), Vector3(0, way * 0.34, -way * 0.2), func() -> void:
		k.box(armor, Vector3(0.62, 0.44, 0.52), Vector3.ZERO, Vector3.ZERO, 0.13)
		k.box(armor.lightened(0.1), Vector3(0.4, 0.1, 0.46), Vector3(-way * 0.04, 0.24, 0), Vector3.ZERO, 0.04)
		for gun: float in [-0.09, 0.09]:
			k.cyl(iron, 0.065, 0.3, Vector3(way * 0.42, gun - 0.03, 0.12), Vector3(0, 0, PI / 2.0))
			k.cyl(iron.darkened(0.25), 0.038, 0.42, Vector3(way * 0.74, gun - 0.03, 0.12), Vector3(0, 0, PI / 2.0))
			k.cyl(iron.lightened(0.15), 0.052, 0.09, Vector3(way * 0.98, gun - 0.03, 0.12), Vector3(0, 0, PI / 2.0))
		k.disc(DressKit.DARK, 0.11, Vector3(-way * 0.08, 0.02, 0.27), 0.05)
		k.ring(MetalParts.STEEL, Vector3(-way * 0.08, 0.02, 0.3), 0.11, 0.02, 14)
		k.fine.glow(PerimeterProps.CLEARED, Vector3(0.06, 0.06, 0.012), Vector3(-way * 0.08, 0.02, 0.3), Vector3(0, 0, PI / 4.0), 1.2)
		MetalParts.nameplate(k, "S-%02d" % r.randi_range(1, 24), Vector3(-way * 0.12, -0.15, 0.268), Vector2(0.22, 0.075))
		k.rod(iron, Vector3(-way * 0.2, 0.28, -0.1), Vector3(-way * 0.3, 0.62, -0.14), 0.012))
	# The ammunition drum and its belt.
	var drum := Vector3(-way * 0.44, 1.04, 0.14)
	k.disc(zone.base, 0.2, drum, 0.24)
	k.ring(zone.base.lightened(0.2), drum + Vector3(0, 0, 0.13), 0.15, 0.018, 14)
	k.disc(MetalParts.STEEL, 0.05, drum + Vector3(0, 0, 0.14), 0.04)
	for round in 9:
		var t := round / 8.0
		var at := drum.lerp(Vector3(way * 0.2, 0.98, 0.3), t) + Vector3(0, -sin(t * PI) * 0.26, 0.08)
		k.fine.box(MetalParts.BRASS, Vector3(0.035, 0.11, 0.035), at, Vector3(0, 0, lerpf(-0.5, 0.5, t) * way), 0.01)
	k.hose(DressKit.DARK, [Vector3(-way * 0.1, 0.8, -0.2), Vector3(-way * 0.36, 0.3, 0.1), Vector3(-way * 0.3, 0.03, 0.4), Vector3(-way * 0.86, 0.02, 0.34)], 0.026)


static func terminal_post(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim.lightened(0.06)
	k.shadow(1.0, 0.8)
	k.cyl(zone.base.darkened(0.1), 0.3, 0.07, Vector3(0, 0.035, 0), Vector3.ZERO, 0.85)
	MetalParts.bolts(k, MetalParts.STEEL, [Vector3(-0.19, 0.04, 0.24), Vector3(0.19, 0.04, 0.24)], 0.028)
	k.box(shell.darkened(0.2), Vector3(0.2, 1.1, 0.18), Vector3(0, 0.6, 0), Vector3.ZERO, 0.035)
	MetalParts.louvres(k, shell, Vector3(0, 0.34, 0.096), Vector2(0.11, 0.24), 0.05)
	k.group(Vector3(0, 1.4, 0.02), Vector3(-0.14, r.randf_range(-0.2, 0.2), 0), func() -> void:
		k.box(shell, Vector3(0.66, 0.74, 0.26), Vector3.ZERO, Vector3.ZERO, 0.07)
		k.fine.box(DressKit.DARK, Vector3(0.52, 0.32, 0.012), Vector3(0, 0.16, 0.132), Vector3.ZERO, 0.002)
		k.glow(PerimeterProps.CLEARED.darkened(0.55), Vector3(0.48, 0.28, 0.008), Vector3(0, 0.16, 0.14), 0.9)
		k.label("ID OK", Vector3(0, 0.19, 0.152), 0.11, 0.38, PerimeterProps.CLEARED.lightened(0.4))
		k.fine.glow(PerimeterProps.CLEARED, Vector3(0.34, 0.016, 0.004), Vector3(0, 0.06, 0.15), Vector3.ZERO, 1.0)
		for row in 3:
			for key in 3:
				k.fine.box(MetalParts.STEEL.darkened(0.1), Vector3(0.07, 0.055, 0.022), Vector3(-0.17 + key * 0.092, -0.09 - row * 0.075, 0.14), Vector3.ZERO, 0.012)
		k.fine.box(DressKit.DARK, Vector3(0.055, 0.2, 0.02), Vector3(0.19, -0.16, 0.132), Vector3.ZERO, 0.006)
		k.fine.glow(PerimeterProps.EYE, Vector3(0.035, 0.035, 0.008), Vector3(0.19, -0.02, 0.134), Vector3.ZERO, 1.2)
		k.box(shell.lightened(0.14), Vector3(0.74, 0.07, 0.36), Vector3(0, 0.4, 0.04), Vector3.ZERO, 0.025)
		# The eye that reads faces.
		k.cyl(shell.darkened(0.3), 0.07, 0.11, Vector3(0, 0.49, 0.06), Vector3(PI / 2.0, 0, 0))
		k.fine.disc(DressKit.DARK, 0.045, 0.02, Vector3(0, 0.49, 0.125), 12)
		k.fine.glow(Color(0.5, 0.7, 1.0), Vector3(0.02, 0.02, 0.006), Vector3(-0.012, 0.502, 0.14), Vector3.ZERO, 1.2))
	k.hose(DressKit.DARK, [Vector3(0.1, 1.1, -0.12), Vector3(0.28, 0.6, -0.1), Vector3(0.22, 0.1, 0.05), Vector3(0.46, 0.02, 0.1)], 0.02)


static func scanner(k: DressKit) -> void:
	var zone := k.zone
	var shell := zone.trim.lightened(0.06)
	k.shadow(2.6, 1.0)
	k.box(zone.base.darkened(0.12), Vector3(2.4, 0.07, 0.8), Vector3(0, 0.035, 0), Vector3.ZERO, 0.02)
	k.hazard(Vector3(0, 0.035, 0.41), 1.6, 0.055)
	for side: float in [-1.0, 1.0]:
		var x := side * 1.02
		k.box(shell, Vector3(0.36, 2.55, 0.5), Vector3(x, 1.34, 0), Vector3.ZERO, 0.08)
		k.box(shell.darkened(0.25), Vector3(0.46, 0.24, 0.62), Vector3(x, 0.19, 0), Vector3.ZERO, 0.05)
		for rib in 5:
			k.box(shell.lightened(0.12), Vector3(0.4, 0.05, 0.54), Vector3(x, 0.55 + rib * 0.46, 0), Vector3.ZERO, 0.014)
		k.fine.box(DressKit.DARK, Vector3(0.08, 2.1, 0.012), Vector3(x - side * 0.1, 1.38, 0.258))
		for emitter in 6:
			var y := 0.55 + emitter * 0.34
			k.disc(MetalParts.STEEL, 0.05, Vector3(x - side * 0.1, y, 0.262), 0.03)
			k.fine.glow(PerimeterProps.CLEARED, Vector3(0.035, 0.035, 0.008), Vector3(x - side * 0.1, y, 0.284), Vector3.ZERO, 1.3)
		MetalParts.warning(k, Vector3(x + side * 0.05, 1.7, 0.258), 0.13)
	# The sweep, frozen half way down.
	for beam in 3:
		k.pane(Vector3(0, 1.57 - beam * 0.34, 0.1), Vector2(1.66, 0.012), Color(PerimeterProps.CLEARED, 0.55 - beam * 0.14))
	k.pane(Vector3(0, 1.82, 0.1), Vector2(1.66, 0.5), Color(PerimeterProps.CLEARED, 0.06))
	k.box(shell.lightened(0.06), Vector3(2.52, 0.42, 0.6), Vector3(0, 2.76, 0), Vector3.ZERO, 0.08)
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 2.76, 0.31), Vector2(2.46, 0.36))
	k.fine.box(DressKit.DARK, Vector3(1.96, 0.24, 0.012), Vector3(0, 2.76, 0.305))
	k.label("AUTHORIZED UNITS ONLY", Vector3(0, 2.76, 0.316), 0.15, 1.82, Color(0.98, 0.84, 0.5))
	for side: float in [-0.9, 0.9]:
		k.beacon(Vector3(side, 3.05, 0), PerimeterProps.EYE)
		k.cyl(shell.darkened(0.3), 0.11, 0.07, Vector3(side, 2.99, 0))


static func camera(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim.lightened(0.2)
	var yaw := r.randf_range(0.35, 0.75) * (-1.0 if r.randf() < 0.5 else 1.0)
	k.box(zone.trim.darkened(0.1), Vector3(0.44, 0.1, 0.36), Vector3(0, 0.12, 0), Vector3.ZERO, 0.025)
	MetalParts.bolts(k, MetalParts.STEEL, [Vector3(-0.15, 0.12, 0.19), Vector3(0.15, 0.12, 0.19)], 0.026)
	k.rod(zone.trim, Vector3(0, 0.1, 0), Vector3(0, -0.34, 0), 0.055, 10)
	k.ball(zone.trim.lightened(0.12), 0.095, Vector3(0, -0.4, 0))
	k.group(Vector3(0, -0.62, 0.04), Vector3(0.3, yaw, 0), func() -> void:
		k.box(shell, Vector3(0.36, 0.3, 0.62), Vector3.ZERO, Vector3.ZERO, 0.09)
		k.box(shell.lightened(0.12), Vector3(0.44, 0.05, 0.76), Vector3(0, 0.18, 0.06), Vector3.ZERO, 0.02)
		for side: float in [-0.21, 0.21]:
			k.box(shell.lightened(0.04), Vector3(0.035, 0.14, 0.7), Vector3(side, 0.11, 0.06), Vector3.ZERO, 0.01)
		k.cyl(DressKit.DARK.lightened(0.1), 0.13, 0.14, Vector3(0, -0.01, 0.36), Vector3(PI / 2.0, 0, 0))
		k.ring(MetalParts.STEEL, Vector3(0, -0.01, 0.435), 0.12, 0.022, 16)
		k.fine.disc(Color(0.05, 0.08, 0.14), 0.095, 0.015, Vector3(0, -0.01, 0.435), 16)
		k.fine.glow(PerimeterProps.EYE, Vector3(0.05, 0.05, 0.008), Vector3(0, -0.01, 0.448), Vector3(0, 0, PI / 4.0), 1.3)
		k.fine.glow(Color(0.8, 0.9, 1.0), Vector3(0.028, 0.012, 0.004), Vector3(-0.035, 0.035, 0.452), Vector3(0, 0, 0.6), 1.0)
		k.cyl(zone.trim.darkened(0.2), 0.05, 0.08, Vector3(0, -0.02, -0.35), Vector3(PI / 2.0, 0, 0)))
	k.hose(DressKit.DARK, [Vector3(0, -0.64, -0.3), Vector3(-signf(yaw) * 0.34, -0.6, -0.24), Vector3(-signf(yaw) * 0.3, -0.1, -0.1), Vector3(-signf(yaw) * 0.14, 0.1, -0.05)], 0.022)
	k.beacon(Vector3(0.17, 0.2, 0.1), PerimeterProps.EYE)
