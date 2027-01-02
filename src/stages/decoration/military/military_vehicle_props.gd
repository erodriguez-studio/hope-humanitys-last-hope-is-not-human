class_name MilitaryVehicleProps
## The jeep and the radar trailer of Stage 06.


static func jeep(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := MilitaryProps.OLIVE
	var dark := MilitaryProps.GUN
	k.shadow(3.5, 1.3)
	k.group(Vector3.ZERO, Vector3(0, 0.2 * (1.0 if r.randf() < 0.5 else -1.0), 0), func() -> void:
		k.piece.rust = 0.1
		# Tub with the door cut low, then the bonnet.
		k.slab(paint, [Vector2(-1.46, 0.46), Vector2(-1.46, 1.08), Vector2(-0.52, 1.08), Vector2(-0.4, 0.86), Vector2(0.14, 0.86), Vector2(0.26, 1.1),
			Vector2(0.56, 1.1), Vector2(0.56, 0.44), Vector2(-0.52, 0.44), Vector2(-0.6, 0.68), Vector2(-1.22, 0.68), Vector2(-1.3, 0.46)], 1.0, Vector3.ZERO, Vector3.ZERO, 0.02)
		k.slab(paint.lightened(0.05), [Vector2(0.56, 0.5), Vector2(0.56, 1.06), Vector2(1.42, 0.96), Vector2(1.5, 0.86), Vector2(1.5, 0.5)], 0.82, Vector3.ZERO, Vector3.ZERO, 0.04)
		k.piece.rust = 0.0
		# Flat fenders over the wheels.
		for part: Array in [[-0.92, 0.8], [1.02, 0.8]]:
			k.slab(paint.darkened(0.22), [Vector2(part[0] - 0.52, part[1] - 0.2), Vector2(part[0] - 0.3, part[1]), Vector2(part[0] + 0.3, part[1]), Vector2(part[0] + 0.52, part[1] - 0.2),
				Vector2(part[0] + 0.42, part[1] - 0.2), Vector2(part[0] + 0.25, part[1] - 0.09), Vector2(part[0] - 0.25, part[1] - 0.09), Vector2(part[0] - 0.42, part[1] - 0.2)], 1.18, Vector3.ZERO, Vector3.ZERO, 0.02)
		# Grille, lamps and bumper.
		for slot in 5:
			k.fine.box(DressKit.DARK, Vector3(0.012, 0.32, 0.05), Vector3(1.505, 0.72, -0.2 + slot * 0.1))
		VehicleParts.light(k, Vector3(1.4, 0.82, 0.43), 0.075, zone.light, true)
		k.box(dark.lightened(0.1), Vector3(0.16, 0.14, 1.14), Vector3(1.57, 0.52, 0), Vector3.ZERO, 0.035)
		k.box(dark.lightened(0.1), Vector3(0.12, 0.14, 1.1), Vector3(-1.51, 0.54, 0), Vector3.ZERO, 0.03)
		k.fine.box(paint.darkened(0.45), Vector3(0.62, 0.012, 0.008), Vector3(0.98, 0.82, 0.416))
		for x: float in [0.7, 0.86, 1.02]:
			MetalParts.louvres(k, paint.darkened(0.2), Vector3(x, 0.93, 0.414), Vector2(0.1, 0.09), 0.03)
		# Windscreen frame, roll bar and the folded top.
		for z: float in [-0.44, 0.44]:
			k.rod(paint.darkened(0.25), Vector3(0.5, 1.08, z), Vector3(0.32, 1.72, z), 0.035, 8)
			k.path(paint.darkened(0.3), [Vector3(-0.56, 1.06, z), Vector3(-0.58, 1.74, z), Vector3(-0.72, 1.82, z), Vector3(-1.02, 1.8, z), Vector3(-1.4, 1.08, z)], 0.038)
		for point: Vector2 in [Vector2(0.32, 1.72), Vector2(-0.72, 1.82), Vector2(-1.02, 1.8)]:
			k.rod(paint.darkened(0.3), Vector3(point.x, point.y, -0.44), Vector3(point.x, point.y, 0.44), 0.03, 6)
		k.slab(Color(0.1, 0.15, 0.2), [Vector2(0.45, 1.16), Vector2(0.33, 1.62), Vector2(0.37, 1.62), Vector2(0.49, 1.16)], 0.8, Vector3.ZERO, Vector3.ZERO, 0.004)
		k.loft(MilitaryProps.CANVAS.darkened(0.1), [Vector4(-0.48, 0.05, 0.05, 0), Vector4(-0.42, 0.11, 0.11, 0), Vector4(0.42, 0.11, 0.11, 0), Vector4(0.48, 0.05, 0.05, 0)], Vector3(-1.3, 1.16, 0), Vector3(PI / 2.0, 0, 0), 10)
		# Seats and wheel.
		for x: float in [-0.95, -0.2]:
			k.box(dark.lightened(0.14), Vector3(0.34, 0.14, 0.74), Vector3(x, 1.02, 0), Vector3.ZERO, 0.05)
			k.box(dark.lightened(0.14), Vector3(0.13, 0.46, 0.74), Vector3(x - 0.18, 1.24, 0), Vector3(0, 0, 0.14), 0.05)
		k.rod(dark, Vector3(0.36, 1.02, 0.24), Vector3(0.14, 1.26, 0.26), 0.025, 6)
		k.ring(dark.lightened(0.08), Vector3(0.12, 1.28, 0.3), 0.15, 0.022, 16)
		# The spare, the can and the aerial.
		k.group(Vector3(-1.62, 0.92, 0.0), Vector3(0, -PI / 2.0 + 0.35, 0), func() -> void:
			VehicleParts.wheel(k, Vector3.ZERO, 0.33, 0.2, paint))
		k.box(paint.darkened(0.3), Vector3(0.25, 0.38, 0.15), Vector3(-1.2, 0.9, 0.57), Vector3.ZERO, 0.04)
		k.fine.box(paint.darkened(0.55), Vector3(0.2, 0.02, 0.008), Vector3(-1.2, 0.9, 0.65), Vector3(0, 0, 0.9))
		k.fine.box(paint.darkened(0.55), Vector3(0.2, 0.02, 0.008), Vector3(-1.2, 0.9, 0.651), Vector3(0, 0, -0.9))
		k.path(dark.lightened(0.2), [Vector3(-1.38, 1.08, -0.4), Vector3(-1.46, 1.9, -0.4), Vector3(-1.34, 2.36, -0.4)], 0.012)
		VehicleParts.wheel(k, Vector3(-0.92, 0.39, 0.52), 0.39, 0.24, paint.lightened(0.08), 6)
		VehicleParts.wheel(k, Vector3(1.02, 0.39, 0.52), 0.39, 0.24, paint.lightened(0.08), 6)
		for x: float in [-0.92, 1.02]:
			k.cyl(VehicleParts.RUBBER, 0.37, 0.22, Vector3(x, 0.39, -0.45), Vector3(PI / 2.0, 0, 0))
		# The white star and the number.
		var star := PackedVector2Array()
		for point in 10:
			var a := PI / 2.0 + TAU * point / 10.0
			star.append(Vector2(cos(a), sin(a)) * (0.14 if point % 2 == 0 else 0.058))
		k.fine.slab(Color(0.84, 0.84, 0.76), star, 0.008, Vector3(0.36, 0.76, 0.512))
		k.label("H-%02d" % r.randi_range(1, 40), Vector3(-0.2, 0.62, 0.51), 0.17, 0.6, Color(0.84, 0.86, 0.74)))


static func radar(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := MilitaryProps.OLIVE
	var steel := zone.trim.lightened(0.16)
	k.shadow(2.3, 1.1)
	# A trailer on outriggers carrying its own pedestal.
	k.box(paint.darkened(0.1), Vector3(1.5, 0.4, 0.86), Vector3(0, 0.42, 0), Vector3.ZERO, 0.06)
	MetalParts.louvres(k, paint.lightened(0.08), Vector3(-0.38, 0.42, 0.44), Vector2(0.44, 0.24), 0.06)
	MetalParts.panel(k, paint.lightened(0.04), Vector2(0.44, 0.26), Vector3(0.34, 0.42, 0.455))
	for led in 3:
		k.fine.glow(Color(0.35, 0.95, 0.45) if r.randf() < 0.5 else DressKit.HAZARD, Vector3(0.04, 0.04, 0.008), Vector3(0.22 + led * 0.11, 0.46, 0.47), Vector3.ZERO, 1.3)
	for side: float in [-1.0, 1.0]:
		k.rod(paint.darkened(0.35), Vector3(side * 0.7, 0.32, 0.3), Vector3(side * 1.04, 0.1, 0.36), 0.05, 8)
		k.cyl(zone.base, 0.13, 0.07, Vector3(side * 1.04, 0.035, 0.36))
	VehicleParts.wheel(k, Vector3(0.0, 0.2, 0.44), 0.2, 0.14, paint)
	k.cyl(steel.darkened(0.3), 0.19, 0.34, Vector3(0, 0.79, 0))
	k.cyl(steel.darkened(0.15), 0.09, 0.62, Vector3(0, 1.2, 0))
	k.box(paint, Vector3(0.36, 0.3, 0.34), Vector3(0, 1.56, -0.1), Vector3.ZERO, 0.06)
	# The curved reflector: ribs and slats bowed round its axis.
	k.group(Vector3(0, 1.86, 0.06), Vector3(-0.16, r.randf_range(0.25, 0.45) * (1.0 if r.randf() < 0.5 else -1.0), 0), func() -> void:
		var half := 1.02
		for column in 10:
			var x0 := -half + column * half / 5.0
			var x1 := x0 + half / 5.0
			var middle := (x0 + x1) / 2.0
			var depth := middle * middle * 0.3 - 0.2
			var tilt := -atan(middle * 0.6)
			var tall := 0.78 - absf(middle) * 0.2
			k.box(steel.darkened(0.12 if column % 2 == 0 else 0.0), Vector3(half / 5.0 - 0.018, tall, 0.035), Vector3(middle, 0, depth), Vector3(0, tilt, 0), 0.008)
		for y: float in [-0.34, 0.0, 0.34]:
			var points := []
			for step in 9:
				var x := -half + step * half / 4.0
				points.append(Vector3(x, y * (1.0 - absf(x) * 0.2), x * x * 0.3 - 0.16))
			k.path(steel.lightened(0.2), points, 0.022)
		for x: float in [-half, half]:
			k.rod(steel.lightened(0.2), Vector3(x, -0.29, x * x * 0.3 - 0.2), Vector3(x, 0.29, x * x * 0.3 - 0.2), 0.028, 6)
		var horn := Vector3(0, -0.12, 0.62)
		for from: Vector3 in [Vector3(-0.3, -0.34, -0.1), Vector3(0.3, -0.34, -0.1), Vector3(0, 0.36, -0.14)]:
			k.rod(steel.darkened(0.35), from, horn, 0.018, 5)
		k.box(paint.darkened(0.2), Vector3(0.16, 0.14, 0.16), horn, Vector3.ZERO, 0.03))
	k.hose(DressKit.DARK, [Vector3(0.12, 1.52, 0.1), Vector3(0.45, 1.1, 0.25), Vector3(0.3, 0.66, 0.46)], 0.024)
	k.hose(DressKit.DARK, [Vector3(-0.7, 0.3, 0.45), Vector3(-1.05, 0.04, 0.6), Vector3(-1.35, 0.03, 0.4)], 0.03)
	k.beacon(Vector3(0, 2.42, 0.0), Color(1.0, 0.18, 0.14))
	k.rod(steel.darkened(0.3), Vector3(0, 2.2, -0.14), Vector3(0, 2.4, 0.0), 0.02, 5)
