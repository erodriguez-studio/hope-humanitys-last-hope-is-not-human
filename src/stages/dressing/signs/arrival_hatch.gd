class_name ArrivalHatch
## The way Hope came: a shelter's hatch behind the start of the route, facing the camera.


static func build(root: Node3D, name: String, zone: DressingZone, random: RandomNumberGenerator, ground: float) -> void:
	var kit := DressKit.new(root, random, zone)
	var wall := zone.base.lightened(0.08)
	var steel := zone.trim.lightened(0.08)
	for side: float in [-1.0, 1.0]:
		kit.slab(wall, [Vector2(side * 1.25, 0), Vector2(side * 1.25, 3.9), Vector2(side * 3.1, 3.9), Vector2(side * 4.0, 0)], 1.0)
		# Poured in lifts, the tie holes still in them.
		for y: float in [0.98, 1.98, 2.98]:
			var reach := 3.95 - y * 0.23
			kit.fine.box(wall.darkened(0.3), Vector3(reach - 1.6, 0.03, 0.008), Vector3(side * (1.6 + reach) / 2.0, y, 0.506))
		for row in 3:
			for column in 2:
				kit.fine.disc(wall.darkened(0.42), 0.035, 0.012, Vector3(side * (2.0 + column * 0.62), 0.55 + row * 1.0, 0.504), 8)
		kit.box(zone.trim, Vector3(0.34, 3.6, 1.2), Vector3(side * 1.42, 1.8, 0.05))
		for y: float in [0.35, 1.25, 2.15, 3.0]:
			kit.box(steel, Vector3(0.42, 0.16, 1.24), Vector3(side * 1.42, y, 0.05), Vector3.ZERO, 0.02)
			MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(side * 1.42 - 0.12, y, 0.68), Vector3(side * 1.42 + 0.12, y, 0.68)], 0.032)
		kit.beacon(Vector3(side * 1.42, 3.2, 0.72), DressKit.HAZARD)
	kit.box(zone.trim, Vector3(6.6, 0.4, 1.3), Vector3(0, 4.05, 0.05))
	kit.box(steel, Vector3(6.72, 0.1, 1.38), Vector3(0, 4.28, 0.05), Vector3.ZERO, 0.025)
	var x := -3.1
	while x <= 3.15:
		MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(x, 4.02, 0.71)], 0.04)
		x += 0.62
	kit.box(wall, Vector3(2.5, 1.1, 1.0), Vector3(0, 3.35, 0))
	# The open hatch and the lit way down behind it.
	kit.box(DressKit.DARK, Vector3(2.5, 2.8, 0.1), Vector3(0, 1.4, -0.4))
	for step in 5:
		var wide := 2.3 - step * 0.24
		kit.box(zone.trim.darkened(0.22 + step * 0.11), Vector3(wide, 0.13, 0.1), Vector3(0, 0.12 + step * 0.25, -0.28 - step * 0.02))
		kit.fine.glow(zone.light.darkened(0.45 + step * 0.08), Vector3(wide - 0.1, 0.014, 0.006), Vector3(0, 0.19 + step * 0.25, -0.22 - step * 0.02))
	for side: float in [-1.0, 1.0]:
		kit.rod(steel.darkened(0.2), Vector3(side * 1.1, 0.95, 0.1), Vector3(side * 0.66, 1.95, -0.3), 0.032, 8)
		kit.rod(steel.darkened(0.3), Vector3(side * 1.1, 0.1, 0.1), Vector3(side * 1.1, 0.95, 0.1), 0.026, 6)
	kit.glow(zone.light, Vector3(1.5, 0.07, 0.05), Vector3(0, 2.65, -0.3), 1.3)
	kit.lamp(Vector3(0, 2.3, 0.3), zone.light, 3.0, 5.0)
	kit.hazard(Vector3(0, 2.92, 0.54), 2.5, 0.22)
	# The door itself, swung back flat against the wall.
	var door := Vector3(-2.46, 1.5, 0.62)
	for y: float in [0.62, 2.38]:
		kit.box(steel.darkened(0.25), Vector3(0.62, 0.16, 0.14), Vector3(-1.78, y, 0.6), Vector3.ZERO, 0.03)
		kit.cyl(steel, 0.09, 0.26, Vector3(-1.5, y, 0.68))
	kit.box(steel.darkened(0.12), Vector3(1.34, 2.5, 0.16), door, Vector3.ZERO, 0.22)
	kit.box(steel, Vector3(1.08, 2.24, 0.06), door + Vector3(0, 0, 0.09), Vector3.ZERO, 0.16)
	for y: float in [-1.02, -0.5, 0.5, 1.02]:
		MetalParts.bolts(kit, MetalParts.STEEL, [door + Vector3(-0.56, y, 0.09), door + Vector3(0.56, y, 0.09)], 0.038)
	MetalParts.valve_wheel(kit, DressKit.HAZARD.darkened(0.12), door + Vector3(0, 0.1, 0.18), 0.34, 6)
	kit.label("SEAL BEFORE LEAVING", door + Vector3(0, -0.66, 0.125), 0.11, 0.94, Color(0.92, 0.88, 0.76))
	# Keypad, air duct and mains on the other side.
	kit.box(DressKit.DARK.lightened(0.12), Vector3(0.3, 0.44, 0.1), Vector3(1.9, 1.35, 0.54), Vector3.ZERO, 0.025)
	kit.fine.glow(zone.light, Vector3(0.19, 0.08, 0.008), Vector3(1.9, 1.48, 0.595), Vector3.ZERO, 1.0)
	for key in 9:
		kit.fine.box(MetalParts.STEEL, Vector3(0.05, 0.05, 0.016), Vector3(1.83 + (key % 3) * 0.07, 1.35 - (key / 3) * 0.075, 0.595), Vector3.ZERO, 0.008)
	MetalParts.louvres(kit, steel.lightened(0.1), Vector3(2.55, 2.45, 0.52), Vector2(0.72, 0.56), 0.11)
	for index in 2:
		var at := 3.05 + index * 0.17
		kit.path(steel.darkened(0.15), [Vector3(1.62, 3.55 - index * 0.14, 0.56), Vector3(at - 0.2, 3.55 - index * 0.14, 0.56), Vector3(at - 0.2 + index * 0.02, 0.1, 0.56)], 0.045)
	# Ahead of the jambs, so they never cut the name.
	kit.box(zone.trim, Vector3(3.3, 0.68, 0.1), Vector3(0, 3.5, 0.68))
	kit.box(DressKit.DARK, Vector3(3.14, 0.54, 0.02), Vector3(0, 3.5, 0.74))
	kit.label(name, Vector3(0, 3.5, 0.77), 0.34, 2.7, zone.light.lightened(0.4))
	MetalParts.corners(kit, MetalParts.STEEL, Vector3(0, 3.5, 0.75), Vector2(3.3, 0.68), 0.05, 0.022)
	kit.pool(Vector3(0, 0, 1.4), Vector2(4.0, 2.6), zone.light, 0.12)
	kit.commit(ground)
