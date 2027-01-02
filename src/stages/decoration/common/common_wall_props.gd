class_name CommonWallProps
## Fixtures against a wall.


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"lockers":
			_lockers(k)
		"pipes":
			_pipes(k)
		"vent":
			_vent(k)
		"panel_box":
			_panel_box(k)
		"screen":
			_screen(k)


static func _lockers(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var ajar := r.randi_range(0, 3)
	k.shadow(2.6, 0.7)
	k.box(zone.base.darkened(0.2), Vector3(2.44, 0.12, 0.42), Vector3(0, 0.06, 0))
	for index in 4:
		var x := -0.9 + index * 0.6
		var paint := zone.trim.darkened(r.randf_range(0.0, 0.16))
		k.box(paint.darkened(0.3), Vector3(0.59, 1.94, 0.36), Vector3(x, 1.09, -0.02), Vector3.ZERO, 0.015)
		var door := func() -> void:
			k.box(paint, Vector3(0.52, 1.84, 0.05), Vector3(0.26, 0, 0), Vector3.ZERO, 0.016)
			MetalParts.louvres(k, paint.lightened(0.1), Vector3(0.26, 0.68, 0.028), Vector2(0.32, 0.22), 0.055)
			MetalParts.louvres(k, paint.lightened(0.1), Vector3(0.26, -0.72, 0.028), Vector2(0.32, 0.12), 0.055)
			MetalParts.nameplate(k, "%02d" % (index + r.randi_range(1, 4) * 10), Vector3(0.26, 0.45, 0.032), Vector2(0.16, 0.1))
			MetalParts.handle(k, MetalParts.STEEL.lightened(0.15), Vector3(0.43, 0.02, 0.028), 0.16)
			k.fine.disc(DressKit.DARK, 0.022, 0.012, Vector3(0.43, -0.14, 0.03), 8)
		if index == ajar:
			k.fine.box(DressKit.DARK, Vector3(0.5, 1.82, 0.012), Vector3(x, 1.09, 0.166))
			k.fine.box(paint.darkened(0.2), Vector3(0.5, 0.03, 0.2), Vector3(x, 1.5, 0.18))
			k.dome(zone.base.lightened(0.14), 0.13, 0.12, Vector3(x, 1.515, 0.18))
		k.group(Vector3(x - 0.26, 1.09, 0.185), Vector3(0, -0.85 if index == ajar else 0.0, 0), door)
	k.box(zone.trim.lightened(0.14), Vector3(2.52, 0.08, 0.48), Vector3(0, 2.1, 0), Vector3.ZERO, 0.025)
	k.box(zone.base.lightened(0.08), Vector3(0.5, 0.24, 0.32), Vector3(-0.72, 2.26, -0.02), Vector3.ZERO, 0.05)
	MetalParts.handle(k, DressKit.DARK.lightened(0.2), Vector3(-0.72, 2.3, 0.14), 0.2, false)


static func _pipes(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shades := [zone.trim.lightened(0.1), zone.accent.darkened(0.35), zone.base.lightened(0.18)]
	# Straps that hold the runs to the wall.
	for x: float in [-1.15, 0.95]:
		k.box(zone.trim.darkened(0.35), Vector3(0.12, 1.5, 0.08), Vector3(x, 1.95, -0.12))
		for y: float in [1.4, 1.95, 2.5]:
			k.ring(zone.trim.darkened(0.2), Vector3(x, y, 0.0), 0.19 if y == 1.4 else 0.15, 0.022, 14)
	for index in 3:
		var y := 1.4 + index * 0.55
		var radius: float = [0.17, 0.1, 0.13][index]
		k.piece.rust = 0.22
		k.cyl(shades[index], radius, 3.6, Vector3(0, y, 0.05), Vector3(0, 0, PI / 2.0), 1.0, 14)
		k.piece.rust = 0.0
		for x: float in [-1.6, -0.2, 1.3]:
			MetalParts.flange(k, shades[index].darkened(0.25), Vector3(x, y, 0.05), radius)
		# Each run turns into the wall at one end.
		var end: float = -1.8 if index % 2 == 0 else 1.8
		k.ball(shades[index].darkened(0.1), radius * 1.15, Vector3(end, y, 0.05))
		k.rod(shades[index], Vector3(end, y, 0.05), Vector3(end, y, -0.4), radius, 10)
		k.label(["COOLANT", "STEAM", "AIR"][index], Vector3([-0.72, 0.62, 0.45][index], y, 0.05 + radius + 0.012), radius * 0.8, 0.55, Color(0.95, 0.93, 0.85, 0.85))
	MetalParts.valve_wheel(k, zone.accent, Vector3(0.6, 1.4, 0.36), 0.23)
	k.rod(zone.trim, Vector3(0.6, 1.4, 0.1), Vector3(0.6, 1.4, 0.34), 0.05, 8)
	k.rod(zone.trim, Vector3(-0.75, 1.95, 0.05), Vector3(-0.75, 2.24, 0.24), 0.035, 8)
	MetalParts.gauge(k, Vector3(-0.75, 2.27, 0.28), 0.14, r.randf())
	k.rod(zone.base.lightened(0.05), Vector3(-1.1, 0, 0.05), Vector3(-1.1, 1.4, 0.05), 0.09, 12)
	MetalParts.flange(k, zone.base.darkened(0.15), Vector3(-1.1, 0.12, 0.05), 0.09, true)
	MetalParts.flange(k, zone.base.darkened(0.15), Vector3(-1.1, 0.9, 0.05), 0.09, true)


static func _vent(k: DressKit) -> void:
	var zone := k.zone
	var shell := zone.trim
	# The duct that feeds it, up into the ceiling.
	k.box(shell.darkened(0.15), Vector3(0.82, 1.7, 0.28), Vector3(0, 3.7, -0.04), Vector3.ZERO, 0.03)
	for y: float in [3.05, 3.65, 4.25]:
		k.box(shell.lightened(0.08), Vector3(0.9, 0.09, 0.34), Vector3(0, y, -0.02), Vector3.ZERO, 0.015)
		MetalParts.bolts(k, shell.lightened(0.3), [Vector3(-0.32, y, 0.16), Vector3(0.32, y, 0.16)], 0.02)
	k.box(shell, Vector3(1.56, 1.26, 0.22), Vector3(0, 2.3, 0), Vector3.ZERO, 0.06)
	k.fine.box(DressKit.DARK, Vector3(1.34, 1.04, 0.02), Vector3(0, 2.3, 0.115))
	for slat in 7:
		k.box(zone.base.lightened(0.2), Vector3(1.34, 0.075, 0.09), Vector3(0, 1.86 + slat * 0.147, 0.13), Vector3(0.6, 0, 0), 0.01)
	k.box(shell.darkened(0.2), Vector3(0.06, 1.06, 0.06), Vector3(0, 2.3, 0.19))
	MetalParts.corners(k, shell.lightened(0.3), Vector3(0, 2.3, 0.125), Vector2(1.56, 1.26), 0.07, 0.035)


static func _panel_box(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim
	# Conduits in and out.
	for x: float in [-0.5, -0.2, 0.3]:
		var pipe := shell.darkened(0.25)
		k.rod(pipe, Vector3(x, 2.25, 0.0), Vector3(x, 3.5, 0.0), 0.05, 10)
		for y: float in [2.42, 2.95]:
			k.cyl(pipe.lightened(0.2), 0.068, 0.07, Vector3(x, y, 0.0))
	k.box(shell, Vector3(1.6, 1.52, 0.24), Vector3(0, 1.55, 0), Vector3.ZERO, 0.04)
	k.fine.box(zone.base.darkened(0.25), Vector3(1.42, 1.34, 0.012), Vector3(0, 1.55, 0.124))
	# Rows of breakers, a few tripped.
	for row in 3:
		var y := 1.98 - row * 0.34
		k.fine.box(MetalParts.STEEL.darkened(0.2), Vector3(1.3, 0.05, 0.02), Vector3(0, y, 0.135))
		for col in 9:
			var x := -0.56 + col * 0.14
			var tripped := r.randf() < 0.18
			k.fine.box(DressKit.DARK.lightened(0.08), Vector3(0.1, 0.19, 0.05), Vector3(x, y, 0.15), Vector3.ZERO, 0.01)
			k.fine.box(Color(0.75, 0.16, 0.12) if tripped else Color(0.78, 0.8, 0.82), Vector3(0.042, 0.065, 0.04), Vector3(x, y + (-0.04 if tripped else 0.04), 0.185), Vector3.ZERO, 0.008)
		k.fine.box(Color(0.8, 0.78, 0.68), Vector3(1.24, 0.05, 0.006), Vector3(0, y - 0.145, 0.132))
		for mark in 8:
			k.fine.box(DressKit.DARK, Vector3(r.randf_range(0.03, 0.09), 0.012, 0.004), Vector3(-0.52 + mark * 0.15, y - 0.145, 0.138))
	for x: float in [-0.5, -0.32]:
		k.fine.glow(zone.light if x < -0.4 else Color(1.0, 0.22, 0.16), Vector3(0.08, 0.06, 0.012), Vector3(x, 0.96, 0.14), Vector3.ZERO, 1.3)
	MetalParts.gauge(k, Vector3(0.38, 0.99, 0.15), 0.1, r.randf())
	# The door, swung open.
	k.group(Vector3(0.8, 1.55, 0.1), Vector3(0, -1.0, 0), func() -> void:
		k.box(shell.lightened(0.06), Vector3(0.7, 1.46, 0.05), Vector3(0.35, 0, 0), Vector3.ZERO, 0.016)
		MetalParts.warning(k, Vector3(0.35, 0.3, 0.035), 0.26)
		MetalParts.handle(k, MetalParts.STEEL, Vector3(0.6, -0.1, 0.03), 0.2))
	for lead in 2:
		var x := -0.62 + lead * 0.2
		k.hose([DressKit.DARK.lightened(0.05), DressKit.HAZARD.darkened(0.25)][lead], [Vector3(x, 0.82, 0.12), Vector3(x - 0.1, 0.4, 0.2), Vector3(x + 0.05, 0.02, 0.16)], 0.03)


static func _screen(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var casing := zone.trim.darkened(0.15)
	for x: float in [-0.85, 0.85]:
		k.box(casing.darkened(0.25), Vector3(0.14, 0.5, 0.1), Vector3(x, 2.9, -0.12))
		k.hose(DressKit.DARK, [Vector3(x, 1.5, -0.05), Vector3(x * 1.1, 0.9, 0.04), Vector3(x * 0.9, 0.0, 0.0)], 0.022)
	var content: String = ["code", "bars", "map", "feed", "alert", "wave"][r.randi_range(0, 5)]
	ScreenParts.screen(k, Vector3(0, 2.15, 0.08), Vector2(2.3, 1.4), content, zone.light if content != "alert" else zone.accent, casing)
	k.box(casing.lightened(0.1), Vector3(2.36, 0.12, 0.2), Vector3(0, 1.4, 0.02), Vector3.ZERO, 0.02)
	for button in 5:
		k.fine.box(DressKit.DARK, Vector3(0.07, 0.04, 0.012), Vector3(0.6 + button * 0.1, 1.4, 0.125))
	k.fine.glow(zone.light, Vector3(0.03, 0.03, 0.008), Vector3(-1.02, 1.4, 0.125), Vector3.ZERO, 1.4)
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 2.15, 0.09), Vector2(2.3, 1.4), 0.035, 0.022)
	k.lamp(Vector3(0, 2.1, 0.7), zone.light, 0.7, 3.0)
