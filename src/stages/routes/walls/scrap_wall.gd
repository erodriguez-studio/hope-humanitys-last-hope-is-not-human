class_name ScrapWall
## The rejects of the assembly line, pressed into a compactor bay across the way.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var top := height - 0.14
	var metals: Array[Color] = [zone.trim.lightened(0.08), zone.base.lightened(0.1), DressKit.RUST, zone.trim.darkened(0.2), MetalParts.STEEL.darkened(0.25)]
	var y := 0.3
	while y < top - 0.2:
		var x := 0.3
		while x < width - 0.2:
			var at := Vector3(clampf(x + r.randf_range(-0.25, 0.25), 0.35, width - 0.35), clampf(y + r.randf_range(-0.2, 0.2), 0.3, top - 0.32), front - r.randf_range(0.2, 0.34))
			_junk(kit, at, metals[r.randi() % metals.size()], [0, 1, 0, 2, 3, 3, 4, 5, 6, 5, 0, 7][r.randi_range(0, 11)])
			x += 0.62
		y += 0.56
	for bay in Blockade.bays(width, 3.6):
		var at := Vector3(bay.x + bay.y * r.randf_range(0.3, 0.7), r.randf_range(0.9, maxf(top - 1.0, 1.0)), front - 0.17)
		kit.group(at, Vector3(0, 0, r.randf_range(-2.2, 2.2)), func() -> void:
			FigureParts.android(kit, Vector3(0, -0.85, 0), r.randf() < 0.15, ["left", "right", "head", ""][r.randi_range(0, 3)], 1.0))
	# The posts and rails of the bay that holds it in.
	for bay in Blockade.bays(width, 4.4) + [Vector2(width, 0)]:
		var x := clampf(bay.x, 0.11, width - 0.11)
		var paint := DressKit.HAZARD.darkened(0.2)
		kit.box(paint, Vector3(0.22, top, 0.14), Vector3(x, top / 2.0, front - 0.03), Vector3.ZERO, 0.025)
		var mark := 0.34
		while mark < top - 0.25:
			kit.fine.box(DressKit.DARK, Vector3(0.2, 0.11, 0.008), Vector3(x, mark, front + 0.046), Vector3(0, 0, 0.5))
			mark += 0.46
	for rail: float in [0.14, top - 0.1]:
		kit.box(zone.trim.lightened(0.14), Vector3(width, 0.2, 0.12), Vector3(width / 2.0, rail, front - 0.04), Vector3.ZERO, 0.02)
		var x := 0.35
		while x < width - 0.2:
			MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(x, rail, front + 0.03)], 0.035)
			x += 0.7
	for index in int(width / 7.0):
		kit.sparks(Vector3(2.0 + index * 7.0, r.randf_range(0.8, top - 0.5), front + 0.02), zone.accent)


static func _junk(kit: DressKit, at: Vector3, color: Color, what: int) -> void:
	var r := kit.random
	var turn := Vector3(0, 0, r.randf_range(-PI, PI))
	match what:
		0, 1:
			# A torn plate.
			var points := []
			for corner in 6:
				var a := TAU * corner / 6.0
				points.append(Vector2(cos(a), sin(a)) * r.randf_range(0.2, 0.52))
			kit.slab(color, points, r.randf_range(0.04, 0.1), at, turn, 0.018)
			MetalParts.bolts(kit, color.lightened(0.3), [at + Vector3(0.08, 0.05, 0.055), at + Vector3(-0.1, -0.04, 0.055)], 0.022)
		2:
			kit.group(at, turn, func() -> void:
				kit.disc(color, 0.25, Vector3.ZERO, 0.1)
				for tooth in 9:
					var a := TAU * tooth / 9.0
					kit.box(color, Vector3(0.11, 0.09, 0.1), Vector3(cos(a), sin(a), 0) * 0.27, Vector3(0, 0, a), 0.014)
				kit.disc(DressKit.DARK, 0.09, Vector3(0, 0, 0.055), 0.02))
		3:
			# An arm, elbow and hand.
			var shell := FigureParts.SHELL.darkened(r.randf_range(0.05, 0.4))
			kit.group(at, turn, func() -> void:
				kit.rod(shell, Vector3(-0.42, 0, 0), Vector3(-0.02, 0, 0), 0.085, 8)
				kit.ball(FigureParts.FRAME, 0.075, Vector3.ZERO)
				kit.rod(shell.darkened(0.12), Vector3(0.02, 0, 0), Vector3(0.36, 0.14, 0), 0.065, 8)
				for finger in 3:
					kit.fine.rod(FigureParts.FRAME, Vector3(0.36, 0.14, 0), Vector3(0.48, 0.12 + finger * 0.055, 0.02), 0.016, 4))
		4:
			FigureParts.head(kit, at + Vector3(0, -0.1, 0.06), r.randf() < 0.18, r.randf_range(-0.9, 0.9), FigureParts.SHELL.darkened(r.randf_range(0.0, 0.35)))
		5:
			var bend := Vector3(r.randf_range(-0.5, 0.5), r.randf_range(-0.3, 0.3), 0.08)
			kit.hose(color.lightened(0.06), [at + Vector3(-0.5, r.randf_range(-0.2, 0.2), -0.04), at + bend, at + Vector3(0.5, r.randf_range(-0.2, 0.2), -0.04)], r.randf_range(0.045, 0.085))
		6:
			kit.group(at, turn, func() -> void:
				kit.box(color, Vector3(0.95, 0.09, 0.12), Vector3(0, 0.07, 0), Vector3.ZERO, 0.012)
				kit.box(color, Vector3(0.95, 0.09, 0.12), Vector3(0, -0.07, 0), Vector3.ZERO, 0.012)
				kit.box(color.darkened(0.3), Vector3(0.95, 0.09, 0.05), Vector3.ZERO))
		_:
			for loop in 3:
				kit.ring([DressKit.DARK, Color(0.55, 0.16, 0.1), DressKit.HAZARD.darkened(0.2)][loop], at + Vector3(loop * 0.07 - 0.07, loop * 0.03, loop * 0.02), 0.22 - loop * 0.035, 0.028, 12)
