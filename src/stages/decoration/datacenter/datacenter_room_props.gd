class_name DatacenterRoomProps
## The server corridors: the terminals, the racks with their cable trays and the loops overhead.


static func terminal(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(1.5, 0.9)
	k.box(zone.base.darkened(0.12), Vector3(0.96, 0.08, 0.62), Vector3(0, 0.04, 0), Vector3.ZERO, 0.02)
	MetalParts.bolts(k, MetalParts.STEEL, [Vector3(-0.4, 0.045, 0.315), Vector3(0.4, 0.045, 0.315)], 0.028)
	k.slab(zone.base.lightened(0.08), [Vector2(-0.34, 0.08), Vector2(0.34, 0.08), Vector2(0.24, 0.9), Vector2(-0.24, 0.9)], 0.42, Vector3(0, 0, -0.04), Vector3.ZERO, 0.04)
	MetalParts.louvres(k, zone.trim.lightened(0.1), Vector3(0, 0.3, 0.175), Vector2(0.34, 0.22), 0.055)
	# The card reader.
	MetalParts.panel(k, zone.trim.darkened(0.15), Vector2(0.3, 0.2), Vector3(0, 0.62, 0.19))
	k.fine.box(DressKit.DARK, Vector3(0.18, 0.022, 0.012), Vector3(-0.02, 0.64, 0.198))
	k.fine.glow(zone.accent, Vector3(0.03, 0.03, 0.01), Vector3(0.09, 0.575, 0.198), Vector3.ZERO, 1.3)
	# The keyboard shelf, tipped toward whoever typed.
	k.group(Vector3(0, 0.94, 0.14), Vector3(0.4, 0, 0), func() -> void:
		k.box(zone.trim.lightened(0.04), Vector3(1.04, 0.07, 0.42), Vector3.ZERO, Vector3.ZERO, 0.022)
		for row in 3:
			for key in 11:
				k.fine.box(DressKit.DARK.lightened(0.18), Vector3(0.052, 0.03, 0.052), Vector3(-0.42 + key * 0.062 + row * 0.01, 0.046, -0.09 + row * 0.075), Vector3.ZERO, 0.008)
		k.ball(MetalParts.STEEL.lightened(0.25), 0.05, Vector3(0.38, 0.05, 0.02)))
	k.box(zone.trim.darkened(0.25), Vector3(0.16, 0.36, 0.12), Vector3(0, 1.08, -0.14))
	var contents: String = ["code", "wave", "bars", "map", "alert"][r.randi_range(0, 4)]
	k.group(Vector3(0, 1.52, -0.08), Vector3(-0.08, r.randf_range(-0.22, 0.22), 0), func() -> void:
		ScreenParts.screen(k, Vector3(0, 0, 0.08), Vector2(1.06, 0.74), contents, zone.light, zone.trim)
		k.box(zone.trim.lightened(0.14), Vector3(1.14, 0.07, 0.26), Vector3(0, 0.41, 0.04), Vector3.ZERO, 0.022)
		for side: float in [-1.0, 1.0]:
			k.box(zone.trim.darkened(0.12), Vector3(0.06, 0.74, 0.18), Vector3(side * 0.56, 0, 0.02), Vector3.ZERO, 0.018))
	k.hose(DressKit.DARK, [Vector3(0.12, 1.15, -0.2), Vector3(0.44, 0.8, -0.1), Vector3(0.36, 0.3, 0.1), Vector3(0.62, 0.02, 0.3)], 0.022)
	k.lamp(Vector3(0, 1.45, 0.6), zone.accent, 0.6, 2.5)


static func server_single(k: DressKit) -> void:
	var zone := k.zone
	k.shadow(1.4, 0.8)
	k.rack(Vector3.ZERO, 1.05, 2.3)
	k.box(zone.trim.darkened(0.3), Vector3(1.18, 0.07, 0.5), Vector3(0, 2.36, -0.04), Vector3.ZERO, 0.015)
	for index in 3:
		var x := -0.34 + index * 0.3
		k.hose(ServerParts.LEAD[index], [Vector3(x, 2.28, 0.2), Vector3(x + 0.04, 2.5, 0.12), Vector3(x + 0.22, 2.56, -0.1), Vector3(0.62, 2.48, -0.2)], 0.024)


static func server_wall(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.08)
	for index in 4:
		k.rack(Vector3(-1.29 + index * 0.86, 0, -0.05), 0.82, 3.6)
	# The ladder tray over them, and what runs along it.
	for z: float in [-0.14, 0.24]:
		k.box(steel, Vector3(3.6, 0.09, 0.05), Vector3(0, 3.82, z), Vector3.ZERO, 0.01)
	for rung in 13:
		k.fine.box(steel.darkened(0.2), Vector3(0.05, 0.03, 0.4), Vector3(-1.74 + rung * 0.29, 3.78, 0.05))
	for x: float in [-1.66, 0.0, 1.66]:
		k.box(steel.darkened(0.3), Vector3(0.08, 0.3, 0.08), Vector3(x, 3.68, -0.14))
	for index in 3:
		var z := -0.06 + index * 0.1
		k.hose(ServerParts.LEAD[index], [Vector3(-1.8, 3.9, z), Vector3(-0.8, 3.93 + index * 0.02, z), Vector3(0.3, 3.88, z), Vector3(1.8, 3.92, z)], 0.028)
		var x := r.randf_range(-1.4, 1.4)
		k.hose(ServerParts.LEAD[index], [Vector3(x - 0.12, 3.9, z), Vector3(x, 3.95, 0.3), Vector3(x + 0.1, 3.62, 0.36), Vector3(x + 0.04, 3.2 - index * 0.2, 0.26)], 0.02)


static func cable_loop(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var colors := [DressKit.DARK, ServerParts.LEAD[0].darkened(0.3), DressKit.DARK.lightened(0.07), ServerParts.LEAD[1].darkened(0.25)]
	var sags: Array[float] = []
	for index in 4:
		var sag := r.randf_range(0.55, 1.15)
		sags.append(sag)
		var z := -0.15 + index * 0.1
		k.hose(colors[index], [Vector3(-2.4, 0.12, z), Vector3(-1.3, 0.1 - sag * 0.74, z), Vector3(0.05 * index, 0.1 - sag, z), Vector3(1.35, 0.1 - sag * 0.72, z), Vector3(2.4, 0.12, z)], 0.062 - index * 0.006)
	# Brackets at both ends and a tie where they bunch.
	for x: float in [-2.38, 2.38]:
		k.box(zone.trim, Vector3(0.3, 0.14, 0.5), Vector3(x, 0.16, 0), Vector3.ZERO, 0.03)
		k.rod(zone.trim.darkened(0.2), Vector3(x, 0.2, 0), Vector3(x, 0.62, 0), 0.035)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(x, 0.16, 0.26)], 0.035)
	var low: float = sags.min()
	k.fine.box(MetalParts.STEEL, Vector3(0.07, 0.3, 0.46), Vector3(0.02, 0.1 - low, 0.0), Vector3.ZERO, 0.02)
	if r.randf() < 0.4:
		# One gave way.
		var end := Vector3(0.62, -low - 0.5, 0.2)
		k.hose(DressKit.DARK.lightened(0.04), [Vector3(0.1, 0.05 - low, 0.18), Vector3(0.48, -low - 0.2, 0.22), end], 0.038)
		for wire in 3:
			k.fine.rod(ServerParts.LEAD[wire], end, end + Vector3(-0.05 + wire * 0.06, -0.14, 0.01), 0.012, 4)
		k.sparks(end + Vector3(0, -0.14, 0), zone.accent)
