class_name FactoryProps
## Stage 05, the android factory: scrap, the assembly line, the chimneys and the foundry.


static func layers() -> Dictionary:
	return {
		"near": [["scrap_bin", 2.4], ["android_parts", 2.6], ["barrels", 2.2], ["crates", 2.4], ["ladle", 2.0], ["cable_reel", 1.6]],
		"indoor": [["conveyor", 4.4], ["conveyor", 4.4], ["ladle", 2.0], ["console", 1.9], ["android_parts", 2.6]],
		"wall": [["assembly_bay", 3.2], ["assembly_bay", 3.2], ["pipes", 3.6], ["panel_box", 1.8], ["furnace_mouth", 2.6]],
		"hang": ["robot_arm", "chain_hook", "pipe_hang"],
		"edge": "rail",
		"lamp": "post_lamp",
	}


const MOLTEN := Color(1.0, 0.5, 0.12)


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"scrap_bin":
			_scrap_bin(k)
		"android_parts":
			_android_parts(k)
		"ladle":
			_ladle(k)
		"conveyor":
			_conveyor(k)
		"assembly_bay":
			_assembly_bay(k)
		"furnace_mouth":
			_furnace_mouth(k)
		"robot_arm":
			_robot_arm(k)
		_:
			CommonProps.build(kind, k)


## An arm off the line, shoulder to fingers, lying along X from `at`.
static func _loose_arm(k: DressKit, at: Vector3, turn: Vector3) -> void:
	k.group(at, turn, func() -> void:
		var shell := FigureParts.SHELL.darkened(k.random.randf_range(0.05, 0.3))
		var side := Vector3(0, 0, PI / 2.0)
		k.ball(FigureParts.FRAME, 0.07, Vector3.ZERO)
		k.loft(shell, [Vector4(-0.13, 0.055, 0.06, 0), Vector4(0.06, 0.09, 0.095, 0), Vector4(0.13, 0.05, 0.055, 0)], Vector3(0.16, 0, 0), side, 9)
		k.ball(FigureParts.FRAME, 0.05, Vector3(0.34, 0, 0))
		k.loft(shell, [Vector4(-0.14, 0.04, 0.044, 0), Vector4(0.04, 0.066, 0.072, 0), Vector4(0.13, 0.05, 0.055, 0)], Vector3(0.52, 0, 0), side, 9)
		k.box(MetalParts.STEEL.darkened(0.2), Vector3(0.1, 0.09, 0.08), Vector3(0.71, 0, 0))
		for finger in 3:
			k.fine.box(FigureParts.FRAME, Vector3(0.08, 0.022, 0.03), Vector3(0.8, (finger - 1) * 0.03, 0.01), Vector3.ZERO, 0.006))


## A chest shell without its head or limbs, standing on `at`.
static func _loose_torso(k: DressKit, at: Vector3) -> void:
	var shell := FigureParts.SHELL.darkened(k.random.randf_range(0.0, 0.2))
	k.loft(shell, [Vector4(0, 0.1, 0.08, 0), Vector4(0.11, 0.18, 0.12, 0), Vector4(0.29, 0.19, 0.125, 0), Vector4(0.38, 0.08, 0.07, 0)], at, Vector3.ZERO, 10)
	k.slab(shell.lightened(0.12), [Vector2(-0.14, 0.31), Vector2(0.14, 0.31), Vector2(0.155, 0.21), Vector2(0.07, 0.11), Vector2(-0.07, 0.11), Vector2(-0.155, 0.21)], 0.04, at + Vector3(0, 0, 0.125))
	k.fine.box(FigureParts.FRAME, Vector3(0.09, 0.06, 0.012), at + Vector3(0, 0.23, 0.152), Vector3.ZERO, 0.006)
	k.cyl(FigureParts.FRAME, 0.045, 0.06, at + Vector3(0, 0.4, 0))
	for side: float in [-1.0, 1.0]:
		k.disc(FigureParts.FRAME, 0.055, at + Vector3(side * 0.15, 0.27, 0.11), 0.03)


static func _scrap_bin(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := zone.trim
	k.shadow(2.6, 1.2)
	# What was rejected, heaped above the rim.
	for index in 4:
		FigureParts.head(k, Vector3(-0.72 + index * 0.45 + r.randf_range(-0.1, 0.1), r.randf_range(0.93, 1.08), r.randf_range(-0.05, 0.2)), r.randf() < 0.2, r.randf_range(-0.9, 0.9), FigureParts.SHELL.darkened(r.randf_range(0.0, 0.3)))
	for index in 4:
		_loose_arm(k, Vector3(r.randf_range(-0.85, 0.35), r.randf_range(1.0, 1.22), r.randf_range(-0.2, 0.2)), Vector3(0, r.randf_range(-0.4, 0.4), r.randf_range(-0.9, 0.9)))
	_loose_torso(k, Vector3(0.45, 0.86, -0.12))
	for index in 3:
		var at := Vector3(r.randf_range(-0.8, 0.8), r.randf_range(0.96, 1.14), 0.2)
		k.ring(MetalParts.STEEL.darkened(0.25), at, 0.12, 0.03, 10)
		for tooth in 8:
			var a := TAU * tooth / 8.0
			k.fine.box(MetalParts.STEEL.darkened(0.25), Vector3(0.05, 0.05, 0.05), at + Vector3(cos(a), sin(a), 0) * 0.16, Vector3(0, 0, a))
	for lead in 3:
		var from := Vector3(r.randf_range(-0.7, 0.7), 1.0, 0.3)
		k.hose([Color(0.6, 0.15, 0.1), DressKit.DARK, DressKit.HAZARD][lead], [from, from + Vector3(0.14, -0.05, 0.2), from + Vector3(0.18, -0.45, 0.26)], 0.016)
	k.piece.rust = 0.32
	k.slab(paint, [Vector2(-1.14, 0.9), Vector2(-0.88, 0.14), Vector2(0.88, 0.14), Vector2(1.14, 0.9)], 0.86, Vector3.ZERO, Vector3.ZERO, 0.03)
	k.piece.rust = 0.0
	k.box(zone.base, Vector3(2.4, 0.11, 0.96), Vector3(0, 0.9, 0), Vector3.ZERO, 0.03)
	for x: float in [-0.66, 0.0, 0.66]:
		k.box(paint.darkened(0.22), Vector3(0.1, 0.74, 0.05), Vector3(x, 0.5, 0.445), Vector3(0, 0, -x * 0.2), 0.012)
	for x: float in [-0.7, 0.7]:
		VehicleParts.wheel(k, Vector3(x, 0.14, 0.34), 0.14, 0.12, MetalParts.STEEL, 4)
	k.hazard(Vector3(0, 0.32, 0.455), 0.92, 0.14)
	MetalParts.nameplate(k, "REJECT", Vector3(0.33, 0.63, 0.455), Vector2(0.42, 0.13))


static func _android_parts(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim.darkened(0.1)
	k.shadow(2.8, 1.1)
	k.box(zone.base.lightened(0.08), Vector3(2.55, 0.14, 0.82), Vector3(0, 0.07, 0), Vector3.ZERO, 0.035)
	k.hazard(Vector3(0, 0.07, 0.42), 2.3, 0.09)
	for x: float in [-1.22, 1.22]:
		k.box(frame, Vector3(0.11, 2.0, 0.11), Vector3(x, 1.05, -0.3), Vector3.ZERO, 0.02)
		MetalParts.bolts(k, frame.lightened(0.35), [Vector3(x, 0.25, -0.24), Vector3(x, 1.9, -0.24)], 0.028)
	k.box(frame.lightened(0.08), Vector3(2.66, 0.13, 0.16), Vector3(0, 2.02, -0.3), Vector3.ZERO, 0.03)
	var missing := ["", "left", "head", "right"]
	var first := r.randi_range(0, 3)
	for index in 3:
		var x := -0.8 + index * 0.8
		# Each hangs by the neck clamp until it is finished.
		k.rod(DressKit.DARK.lightened(0.1), Vector3(x, 2.0, -0.28), Vector3(x, 1.62, -0.12), 0.026, 6)
		k.box(zone.accent.darkened(0.3), Vector3(0.2, 0.07, 0.14), Vector3(x, 1.6, -0.12), Vector3.ZERO, 0.02)
		FigureParts.android(k, Vector3(x, 0.15, -0.05), r.randf() < 0.15, missing[(first + index) % 4])
		k.hose(DressKit.DARK, [Vector3(x + 0.1, 1.25, -0.15), Vector3(x + 0.34, 0.9, -0.3), Vector3(x + 0.2, 0.2, -0.3)], 0.016)
	_loose_arm(k, Vector3(0.55, 0.21, 0.36), Vector3(0, 0.15, 0))
	FigureParts.head(k, Vector3(-1.02, 0.17, 0.32), false, 0.7)


static func _ladle(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var iron := Color(0.17, 0.14, 0.14)
	k.shadow(2.1, 1.2)
	# Trunnion stands.
	for side: float in [-1.0, 1.0]:
		k.slab(zone.base, [Vector2(side * 0.68, 0), Vector2(side * 0.74, 1.04), Vector2(side * 0.94, 1.04), Vector2(side * 1.02, 0)], 0.5, Vector3.ZERO, Vector3.ZERO, 0.03)
		k.box(zone.base.darkened(0.2), Vector3(0.44, 0.09, 0.66), Vector3(side * 0.86, 0.045, 0), Vector3.ZERO, 0.02)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(side * 0.82, 0.2, 0.27), Vector3(side * 0.84, 0.8, 0.27)], 0.032)
	k.loft(iron.lightened(0.04), [Vector4(-0.52, 0.34, 0.34, 0), Vector4(-0.46, 0.48, 0.48, 0), Vector4(0.0, 0.6, 0.6, 0), Vector4(0.48, 0.68, 0.68, 0)], Vector3(0, 0.84, 0), Vector3.ZERO, 20)
	for y: float in [0.5, 0.86, 1.3]:
		var wide := 0.5 + (y - 0.38) * 0.2
		k.cyl(iron.lightened(0.13), wide + 0.012, 0.075, Vector3(0, y, 0), Vector3.ZERO, 1.02, 20)
		for bolt in 7:
			var a := -1.2 + bolt * 0.4
			MetalParts.bolts(k, iron.lightened(0.35), [Vector3(sin(a) * (wide + 0.03), y, cos(a) * (wide + 0.03))], 0.022)
	k.cyl(zone.trim.darkened(0.15), 0.71, 0.07, Vector3(0, 1.33, 0), Vector3.ZERO, 1.0, 20)
	k.cyl(MOLTEN.darkened(0.25), 0.62, 0.03, Vector3(0, 1.37, 0), Vector3.ZERO, 1.0, 20)
	k.glow(MOLTEN, Vector3(0.95, 0.05, 0.6), Vector3(0, 1.39, 0), 1.6)
	# Metal that ran over the lip and set, still hot in its core.
	k.path(MOLTEN.darkened(0.3), [Vector3(0.34, 1.36, 0.6), Vector3(0.4, 1.08, 0.64), Vector3(0.36, 0.84, 0.6)], 0.035)
	k.fine.glow(MOLTEN, Vector3(0.03, 0.4, 0.02), Vector3(0.38, 1.13, 0.67), Vector3(0, 0, 0.08), 1.5)
	for side: float in [-1.0, 1.0]:
		k.disc(zone.trim.lightened(0.1), 0.15, Vector3(side * 0.84, 1.04, 0.2), 0.2)
		k.disc(DressKit.DARK.lightened(0.12), 0.055, Vector3(side * 0.84, 1.04, 0.32), 0.08)
		k.rod(zone.trim.darkened(0.2), Vector3(side * 0.6, 1.04, 0.1), Vector3(side * 0.84, 1.04, 0.1), 0.08, 12)
	MetalParts.valve_wheel(k, zone.accent.darkened(0.15), Vector3(1.04, 1.04, 0.34), 0.19, 4)
	k.hazard(Vector3(0, 0.55, 0.57), 0.5, 0.12)
	for drop in 7:
		k.fine.glow(MOLTEN.darkened(r.randf_range(0.0, 0.4)), Vector3(r.randf_range(0.04, 0.13), 0.012, r.randf_range(0.04, 0.1)), Vector3(r.randf_range(0.1, 0.65), 0.008, r.randf_range(0.55, 0.8)), Vector3.ZERO, 1.1)
	k.lamp(Vector3(0, 1.8, 0.5), MOLTEN, 2.4, 5.0)
	k.vapor(Vector3(0, 1.55, 0), Color(0.5, 0.42, 0.38, 0.3), 0.6, 0.8, 8)
	k.sparks(Vector3(0, 1.45, 0.2), Color(1.0, 0.62, 0.2))


static func _conveyor(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim.darkened(0.15)
	k.shadow(4.5, 1.1)
	for x: float in [-1.75, -0.6, 0.6, 1.75]:
		for z: float in [-0.3, 0.3]:
			k.box(zone.base, Vector3(0.1, 0.6, 0.1), Vector3(x, 0.3, z), Vector3.ZERO, 0.015)
			k.box(zone.base.darkened(0.2), Vector3(0.18, 0.04, 0.18), Vector3(x, 0.02, z))
		k.rod(zone.base.darkened(0.1), Vector3(x, 0.16, 0.3), Vector3(x, 0.16, -0.3), 0.025, 6)
	for x: float in [-1.75, 0.6]:
		k.rod(zone.base.darkened(0.1), Vector3(x, 0.14, 0.33), Vector3(x + 1.15, 0.54, 0.33), 0.022, 5)
	k.box(frame, Vector3(4.1, 0.2, 0.78), Vector3(0, 0.7, 0), Vector3.ZERO, 0.03)
	var x := -1.86
	while x <= 1.9:
		k.disc(MetalParts.STEEL.darkened(0.15), 0.085, Vector3(x, 0.71, 0.39), 0.07)
		k.fine.disc(DressKit.DARK, 0.03, 0.012, Vector3(x, 0.71, 0.433), 8)
		x += 0.265
	for side: float in [-2.05, 2.05]:
		k.cyl(DressKit.DARK.lightened(0.08), 0.12, 0.76, Vector3(side, 0.72, 0), Vector3(PI / 2.0, 0, 0), 1.0, 14)
		k.disc(MetalParts.STEEL, 0.05, Vector3(side, 0.72, 0.42), 0.05)
	# The belt and its cleats.
	k.box(DressKit.DARK.lightened(0.04), Vector3(4.15, 0.05, 0.7), Vector3(0, 0.845, 0), Vector3.ZERO, 0.012)
	for cleat in 16:
		k.fine.box(DressKit.DARK.lightened(0.16), Vector3(0.04, 0.012, 0.66), Vector3(-1.95 + cleat * 0.26, 0.877, 0))
	k.hazard(Vector3(0, 0.585, 0.385), 3.9, 0.07)
	# What was on it when it stopped.
	var order := r.randi_range(0, 3)
	for index in 3:
		var at := Vector3(-1.35 + index * 1.35, 0.875, 0.02)
		match (order + index) % 4:
			0:
				k.box(frame.darkened(0.2), Vector3(0.3, 0.05, 0.3), at + Vector3(0, 0.025, 0))
				FigureParts.head(k, at + Vector3(0, 0.085, 0), r.randf() < 0.3, r.randf_range(-0.6, 0.6))
			1:
				_loose_torso(k, at)
			2:
				_loose_arm(k, at + Vector3(-0.38, 0.08, 0), Vector3(0, r.randf_range(-0.25, 0.25), 0))
			_:
				k.crate(at, Vector3(0.52, 0.34, 0.46))
	# Motor and the stop button.
	k.box(zone.accent.darkened(0.45), Vector3(0.52, 0.32, 0.3), Vector3(1.45, 0.4, 0.3), Vector3.ZERO, 0.06)
	for rib in 4:
		k.cyl(zone.accent.darkened(0.55), 0.17, 0.028, Vector3(1.32 + rib * 0.085, 0.4, 0.3), Vector3(0, 0, PI / 2.0), 1.0, 14)
	k.disc(DressKit.HAZARD, 0.085, Vector3(-1.2, 0.54, 0.4), 0.04)
	k.disc(Color(0.75, 0.12, 0.1), 0.055, Vector3(-1.2, 0.54, 0.44), 0.05)
	k.hose(DressKit.DARK, [Vector3(1.6, 0.3, 0.42), Vector3(1.95, 0.05, 0.5), Vector3(2.15, 0.03, 0.3)], 0.025)


static func _assembly_bay(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim
	k.box(frame.darkened(0.3), Vector3(3.0, 2.9, 0.1), Vector3(0, 1.55, -0.3), Vector3.ZERO, 0.02)
	k.fine.box(zone.light.darkened(0.8), Vector3(2.72, 2.4, 0.012), Vector3(0, 1.55, -0.244))
	# Tiled back with its guide rails.
	for x: float in [-0.9, 0.0, 0.9]:
		k.fine.box(frame.darkened(0.45), Vector3(0.012, 2.4, 0.008), Vector3(x, 1.55, -0.235))
	for y: float in [0.9, 1.75]:
		k.box(frame.darkened(0.12), Vector3(2.76, 0.07, 0.06), Vector3(0, y, -0.21))
	k.glow(zone.light.darkened(0.3), Vector3(2.6, 0.05, 0.05), Vector3(0, 2.74, 0.06), 1.2)
	for index in 3:
		var x := -0.9 + index * 0.9
		var empty := index != 1 and r.randf() < 0.22
		k.rod(DressKit.DARK.lightened(0.1), Vector3(x, 2.85, -0.05), Vector3(x, 2.26, -0.05), 0.03, 6)
		k.box(zone.accent.darkened(0.3), Vector3(0.26, 0.08, 0.2), Vector3(x, 2.22, -0.05), Vector3.ZERO, 0.025)
		if empty:
			for side: float in [-1.0, 1.0]:
				k.path(MetalParts.STEEL, [Vector3(x + side * 0.1, 2.18, 0), Vector3(x + side * 0.17, 2.02, 0), Vector3(x + side * 0.06, 1.94, 0)], 0.024)
		else:
			FigureParts.android(k, Vector3(x, 0.4, -0.04), r.randf() < 0.14, "left" if r.randf() < 0.16 else "")
	for x: float in [-1.46, -0.45, 0.45, 1.46]:
		k.box(frame, Vector3(0.1, 2.86, 0.14), Vector3(x, 1.55, 0.2), Vector3.ZERO, 0.02)
		MetalParts.bolts(k, frame.lightened(0.35), [Vector3(x, 0.5, 0.28), Vector3(x, 1.5, 0.28), Vector3(x, 2.6, 0.28)], 0.024)
	k.box(frame.lightened(0.08), Vector3(3.2, 0.2, 0.5), Vector3(0, 2.95, 0.04), Vector3.ZERO, 0.035)
	k.box(frame, Vector3(3.2, 0.32, 0.6), Vector3(0, 0.2, 0.04), Vector3.ZERO, 0.04)
	k.hazard(Vector3(0, 0.22, 0.35), 3.0, 0.15)
	for index in 3:
		var x := -0.9 + index * 0.9
		k.fine.box(DressKit.DARK, Vector3(0.34, 0.12, 0.012), Vector3(x, 2.95, 0.296))
		k.fine.glow(Color(0.35, 0.95, 0.5) if r.randf() < 0.6 else Color(1.0, 0.24, 0.18), Vector3(0.04, 0.04, 0.008), Vector3(x - 0.1, 2.95, 0.31), Vector3.ZERO, 1.3)
		MetalParts.nameplate(k, "U-%03d" % r.randi_range(100, 999), Vector3(x + 0.05, 2.95, 0.305), Vector2(0.2, 0.07))


static func _furnace_mouth(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var brick := zone.base.lightened(0.08)
	var centre := Vector3(0, 1.35, 0)
	k.box(brick.darkened(0.3), Vector3(2.6, 2.9, 0.24), Vector3(0, 1.45, -0.06), Vector3.ZERO, 0.03)
	# Courses of firebrick.
	for row in 12:
		var x := -1.28 + (0.16 if row % 2 == 1 else 0.0)
		while x < 1.2:
			var wide := minf(0.32, 1.28 - x)
			var at := Vector3(x + wide / 2.0, 0.14 + row * 0.23, 0.08)
			if Vector2(at.x, at.y - centre.y).length() > 0.95:
				k.box(brick.darkened(r.randf_range(0.0, 0.22)), Vector3(wide - 0.025, 0.2, 0.08), at, Vector3.ZERO, 0.014)
			x += 0.32
	# The arch round the door.
	for wedge in 18:
		var a := TAU * wedge / 18.0
		k.box(brick.lightened(0.12 if wedge % 2 == 0 else 0.0), Vector3(0.2, 0.26, 0.14), centre + Vector3(cos(a) * 0.86, sin(a) * 0.86, 0.1), Vector3(0, 0, a - PI / 2.0), 0.02)
	k.disc(Color(0.14, 0.11, 0.11), 0.76, centre + Vector3(0, 0, 0.09), 0.08)
	k.disc(MOLTEN.darkened(0.55), 0.62, centre + Vector3(0, 0, 0.14), 0.02)
	for tongue in 7:
		var x := -0.45 + tongue * 0.15
		var tall := r.randf_range(0.22, 0.58) * (1.0 - absf(x) * 0.8)
		var shade := MOLTEN if tongue % 2 == 0 else Color(1.0, 0.76, 0.2)
		k.fine.slab(shade, PackedVector2Array([Vector2(-0.09, 0), Vector2(0.09, 0), Vector2(r.randf_range(-0.06, 0.06), tall)]), 0.012, centre + Vector3(x, -0.4, 0.165 + tongue * 0.001))
		k.fine.glow(shade, Vector3(0.06, tall * 0.4, 0.008), centre + Vector3(x, -0.4 + tall * 0.2, 0.18), Vector3.ZERO, 1.5)
	k.glow(MOLTEN, Vector3(0.86, 0.1, 0.04), centre + Vector3(0, -0.43, 0.17), 1.7)
	for bar: float in [-0.3, 0.0, 0.3]:
		k.rod(DressKit.DARK.lightened(0.06), centre + Vector3(bar, -0.55, 0.24), centre + Vector3(bar, 0.55, 0.24), 0.038, 8)
	k.ring(zone.trim.darkened(0.1), centre + Vector3(0, 0, 0.22), 0.66, 0.065, 28)
	for bolt in 12:
		var a := TAU * bolt / 12.0
		MetalParts.bolts(k, zone.trim.lightened(0.3), [centre + Vector3(cos(a) * 0.66, sin(a) * 0.66, 0.3)], 0.036)
	# Charging shelf and the gauge that still reads hot.
	k.box(zone.trim, Vector3(1.5, 0.09, 0.42), Vector3(0, 0.42, 0.3), Vector3.ZERO, 0.025)
	for x: float in [-0.6, 0.6]:
		k.path(zone.trim.darkened(0.2), [Vector3(x, 0.4, 0.45), Vector3(x, 0.05, 0.12)], 0.035)
	MetalParts.gauge(k, Vector3(0.98, 2.5, 0.18), 0.17, 0.92)
	k.box(DressKit.HAZARD.darkened(0.2), Vector3(0.6, 0.18, 0.05), Vector3(-0.82, 2.6, 0.16), Vector3.ZERO, 0.02)
	k.label("1400 °C", Vector3(-0.82, 2.6, 0.195), 0.12, 0.52, Color(0.08, 0.06, 0.05))
	k.halo(centre + Vector3(0, 0, 0.32), 0.34, MOLTEN.darkened(0.3))
	k.lamp(centre + Vector3(0, 0, 1.0), MOLTEN, 3.0, 6.0)


static func _robot_arm(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := DressKit.HAZARD.darkened(0.12)
	var joint := zone.base.lightened(0.18)
	k.box(zone.trim, Vector3(1.1, 0.16, 0.66), Vector3(0, -0.02, 0), Vector3.ZERO, 0.035)
	MetalParts.corners(k, zone.trim.lightened(0.35), Vector3(0, -0.02, 0.335), Vector2(1.1, 0.16), 0.08, 0.028)
	k.cyl(zone.trim.darkened(0.2), 0.27, 0.16, Vector3(0, -0.18, 0), Vector3.ZERO, 1.0, 18)
	var bend := r.randf_range(0.3, 0.7) * (1.0 if r.randf() < 0.5 else -1.0)
	var shoulder := Vector3(0, -0.34, 0.06)
	var elbow := Vector3(bend, -1.12, 0.06)
	var wrist := elbow + Vector3(-bend * 0.75, -0.68, 0)
	for part: Array in [[shoulder, elbow, 0.15, 0.11], [elbow, wrist, 0.11, 0.075]]:
		var from: Vector3 = part[0]
		var to: Vector3 = part[1]
		var along := to - from
		k.loft(paint, [Vector4(-along.length() / 2.0, part[3], part[3], 0), Vector4(-along.length() * 0.2, part[2] * 1.05, part[2], 0), Vector4(along.length() / 2.0, part[2], part[2], 0)],
				from.lerp(to, 0.5), Vector3(0, 0, atan2(along.x, -along.y)), 8)
		k.fine.box(DressKit.DARK, Vector3(0.035, along.length() * 0.4, 0.008), from.lerp(to, 0.5) + Vector3(0, 0, float(part[2]) + 0.008), Vector3(0, 0, atan2(along.x, -along.y)), 0.004)
	MetalParts.piston(k, zone.trim.lightened(0.1), shoulder + Vector3(-signf(bend) * 0.2, 0.06, 0.1), shoulder.lerp(elbow, 0.72) + Vector3(-signf(bend) * 0.08, 0, 0.14), 0.045)
	for at: Vector3 in [shoulder, elbow, wrist]:
		k.disc(joint, 0.15, at + Vector3(0, 0, 0.1), 0.24)
		k.disc(zone.trim.darkened(0.1), 0.065, at + Vector3(0, 0, 0.24), 0.05)
		for bolt in 4:
			var a := PI / 4.0 + bolt * PI / 2.0
			MetalParts.bolts(k, joint.lightened(0.3), [at + Vector3(cos(a) * 0.105, sin(a) * 0.105, 0.23)], 0.018)
	k.hose(DressKit.DARK, [Vector3(signf(bend) * 0.34, -0.1, 0.1), elbow + Vector3(signf(bend) * 0.26, 0.2, 0.12), elbow + Vector3(signf(bend) * 0.16, -0.22, 0.16), wrist + Vector3(0, 0.12, 0.2)], 0.028)
	k.cyl(zone.trim, 0.1, 0.16, wrist + Vector3(0, -0.17, 0.06), Vector3.ZERO, 1.0, 14)
	k.hazard(wrist + Vector3(0, -0.17, 0.17), 0.18, 0.08)
	for side: float in [-1.0, 1.0]:
		var base := wrist + Vector3(side * 0.08, -0.27, 0.06)
		k.path(MetalParts.STEEL.lightened(0.1), [base, base + Vector3(side * 0.13, -0.15, 0), base + Vector3(side * 0.02, -0.34, 0)], 0.035)
	if r.randf() < 0.45:
		k.sparks(wrist + Vector3(0, -0.55, 0.1), Color(1.0, 0.75, 0.3))
