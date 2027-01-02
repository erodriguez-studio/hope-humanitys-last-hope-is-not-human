class_name CommonStationProps
## The furniture of whoever ran the place: the electrical cabinet and the control desk.


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"cabinet":
			_cabinet(k)
		"console":
			_console(k)


static func _cabinet(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(1.6, 0.9)
	k.box(zone.base.lightened(0.1), Vector3(1.34, 0.12, 0.78), Vector3(0, 0.06, 0), Vector3.ZERO, 0.03)
	k.group(Vector3(0, 0.12, 0), Vector3(0, r.randf_range(0.1, 0.2) * (1.0 if r.randf() < 0.5 else -1.0), 0), func() -> void:
		var shell := zone.trim
		var door := zone.trim.lightened(0.07)
		k.box(shell, Vector3(1.14, 1.52, 0.56), Vector3(0, 0.76, 0), Vector3.ZERO, 0.04)
		# Rain cap.
		k.box(shell.lightened(0.12), Vector3(1.28, 0.08, 0.7), Vector3(0, 1.56, 0.02), Vector3.ZERO, 0.03)
		k.box(shell.darkened(0.2), Vector3(1.18, 0.04, 0.6), Vector3(0, 1.5, 0), Vector3.ZERO, 0.01)
		for side: float in [-1.0, 1.0]:
			var x := side * 0.265
			MetalParts.panel(k, door, Vector2(0.5, 1.36), Vector3(x, 0.73, 0.315), false)
			MetalParts.louvres(k, door.lightened(0.06), Vector3(x, 1.2, 0.318), Vector2(0.34, 0.18), 0.045)
			MetalParts.louvres(k, door.lightened(0.06), Vector3(x, 0.22, 0.318), Vector2(0.34, 0.14), 0.045)
			for y: float in [0.3, 0.73, 1.16]:
				k.fine.cylinder(shell.lightened(0.3), 0.022, 0.1, Vector3(side * 0.53, y, 0.32), Vector3.ZERO, 8)
		MetalParts.handle(k, MetalParts.STEEL.lightened(0.2), Vector3(-0.06, 0.74, 0.315), 0.2)
		MetalParts.handle(k, MetalParts.STEEL.lightened(0.2), Vector3(0.06, 0.74, 0.315), 0.2)
		MetalParts.warning(k, Vector3(-0.27, 0.72, 0.33), 0.2)
		MetalParts.nameplate(k, "PDU-%02d" % r.randi_range(1, 60), Vector3(0.27, 0.94, 0.325), Vector2(0.3, 0.085))
		for led in 3:
			k.fine.box(DressKit.DARK, Vector3(0.055, 0.055, 0.02), Vector3(0.17 + led * 0.1, 0.62, 0.318))
			if led == 0 or r.randf() < 0.4:
				k.fine.glow([zone.light, zone.accent, Color(1.0, 0.25, 0.18)][led], Vector3(0.035, 0.035, 0.006), Vector3(0.17 + led * 0.1, 0.62, 0.332), Vector3.ZERO, 1.3)
		# Conduit leaving by the side into the ground.
		for z: float in [-0.08, 0.14]:
			k.path(MetalParts.STEEL.darkened(0.3), [Vector3(0.57, 1.1 + z, z), Vector3(0.74, 1.1 + z, z), Vector3(0.74, -0.1, z)], 0.035)
			k.fine.cylinder(MetalParts.STEEL, 0.05, 0.06, Vector3(0.74, 0.4, z), Vector3.ZERO, 10))


static func _console(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(2.1, 1.1)
	var body := zone.base.lightened(0.04)
	var top := zone.trim.lightened(0.04)
	# Two pedestals and the knee hole between them.
	for x: float in [-0.56, 0.56]:
		k.box(body, Vector3(0.56, 0.74, 0.6), Vector3(x, 0.39, -0.05), Vector3.ZERO, 0.03)
		MetalParts.louvres(k, body.lightened(0.12), Vector3(x, 0.24, 0.262), Vector2(0.4, 0.22), 0.055)
		MetalParts.panel(k, body.lightened(0.08), Vector2(0.44, 0.24), Vector3(x, 0.57, 0.275))
		MetalParts.handle(k, MetalParts.STEEL, Vector3(x, 0.57, 0.275), 0.18, false)
	k.fine.box(DressKit.DARK, Vector3(0.52, 0.7, 0.05), Vector3(0, 0.37, -0.3))
	k.hose(DressKit.DARK.lightened(0.08), [Vector3(-0.2, 0.74, -0.2), Vector3(-0.05, 0.3, -0.05), Vector3(0.22, 0.04, 0.2), Vector3(0.6, 0.03, 0.5)], 0.02)
	# The sloped deck.
	k.group(Vector3(0, 0.82, 0.12), Vector3(0.42, 0, 0), func() -> void:
		k.box(top, Vector3(1.8, 0.07, 0.48), Vector3.ZERO, Vector3.ZERO, 0.02)
		for row in 3:
			for key in 11:
				k.fine.box(DressKit.DARK.lightened(0.16), Vector3(0.052, 0.03, 0.052), Vector3(-0.56 + key * 0.066 + row * 0.012, 0.045, -0.07 + row * 0.072), Vector3.ZERO, 0.008)
		for knob in 4:
			k.fine.cylinder(MetalParts.STEEL, 0.038, 0.05, Vector3(0.36 + knob * 0.13, 0.058, -0.1), Vector3.ZERO, 10)
			k.fine.box(DressKit.DARK, Vector3(0.008, 0.008, 0.035), Vector3(0.36 + knob * 0.13, 0.087, -0.112))
		for lamp in 6:
			if r.randf() < 0.7:
				k.fine.glow(zone.accent if lamp % 3 == 0 else zone.light, Vector3(0.05, 0.012, 0.034), Vector3(0.34 + lamp * 0.085, 0.042, 0.06), Vector3.ZERO, 1.1)
		k.fine.box(DressKit.DARK.lightened(0.04), Vector3(0.2, 0.012, 0.16), Vector3(-0.73, 0.04, 0.02))
		k.ball(MetalParts.STEEL.lightened(0.2), 0.045, Vector3(-0.73, 0.05, 0.02)))
	k.box(top.darkened(0.2), Vector3(1.82, 0.06, 0.4), Vector3(0, 0.79, -0.18))
	var contents := ["code", "bars", "wave", "off", "static"]
	for index in 2:
		var x := -0.44 + index * 0.9
		k.box(top.darkened(0.3), Vector3(0.26, 0.035, 0.2), Vector3(x, 0.99, -0.26))
		k.rod(top.darkened(0.2), Vector3(x, 0.99, -0.28), Vector3(x, 1.16, -0.3), 0.035, 8)
		k.group(Vector3(x, 1.34, -0.24), Vector3(-0.06, 0.16 * (1.0 if index == 0 else -1.0), 0), func() -> void:
			ScreenParts.screen(k, Vector3.ZERO, Vector2(0.76, 0.54), contents[r.randi_range(0, 4)], zone.light, zone.trim.darkened(0.25)))
	# A mug nobody came back for.
	k.fine.cylinder(zone.accent.darkened(0.2), 0.05, 0.11, Vector3(0.82, 0.92, -0.08), Vector3.ZERO, 12)
	k.ring(zone.accent.darkened(0.2), Vector3(0.885, 0.92, -0.08), 0.03, 0.008, 10)
