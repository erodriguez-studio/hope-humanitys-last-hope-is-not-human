class_name TransitVehicleProps
## The vehicles that never left Stage 04: a car on the avenue and a carriage at the platform.


static func car(k: DressKit) -> void:
	var r := k.random
	var paint: Color = [Color(0.38, 0.13, 0.1), Color(0.15, 0.26, 0.42), Color(0.34, 0.37, 0.4), Color(0.46, 0.36, 0.13)][r.randi_range(0, 3)]
	var trim := Color(0.14, 0.15, 0.18)
	k.shadow(3.4, 1.3)
	k.group(Vector3.ZERO, Vector3(0, 0.2 * (1.0 if r.randf() < 0.5 else -1.0), 0), func() -> void:
		k.piece.rust = 0.16
		# Lower shell, the wheel arches cut into it.
		k.slab(paint, [Vector2(-1.56, 0.4), Vector2(-1.55, 0.86), Vector2(-1.42, 0.96), Vector2(-0.82, 1.0), Vector2(0.86, 0.98), Vector2(1.38, 0.86), Vector2(1.58, 0.7),
			Vector2(1.56, 0.36), Vector2(1.38, 0.3), Vector2(1.32, 0.54), Vector2(1.12, 0.72), Vector2(0.78, 0.72), Vector2(0.58, 0.54), Vector2(0.52, 0.3),
			Vector2(-0.5, 0.3), Vector2(-0.56, 0.54), Vector2(-0.76, 0.72), Vector2(-1.1, 0.72), Vector2(-1.3, 0.54), Vector2(-1.36, 0.34)], 1.06, Vector3.ZERO, Vector3.ZERO, 0.02)
		# Cabin, a little narrower.
		k.slab(paint.lightened(0.04), [Vector2(-0.98, 0.98), Vector2(-0.6, 1.46), Vector2(-0.44, 1.54), Vector2(0.34, 1.54), Vector2(0.52, 1.47), Vector2(0.96, 0.96)], 0.94, Vector3.ZERO, Vector3.ZERO, 0.025)
		k.piece.rust = 0.0
		var glass := TransitProps.GLASS.lightened(0.1)
		k.slab(glass, [Vector2(-0.84, 1.03), Vector2(-0.55, 1.42), Vector2(-0.1, 1.45), Vector2(-0.1, 1.03)], 0.02, Vector3(0, 0, 0.475))
		k.slab(glass, [Vector2(0.01, 1.03), Vector2(0.01, 1.45), Vector2(0.42, 1.42), Vector2(0.82, 1.02)], 0.02, Vector3(0, 0, 0.475))
		for glint: Array in [[-0.52, 1.24], [0.26, 1.24]]:
			k.fine.box(TransitProps.GLINT, Vector3(0.035, 0.42, 0.006), Vector3(glint[0], glint[1], 0.49), Vector3(0, 0, -0.7))
			k.fine.box(TransitProps.GLINT, Vector3(0.015, 0.24, 0.006), Vector3(glint[0] + 0.1, glint[1] - 0.02, 0.49), Vector3(0, 0, -0.7))
		# A starred windscreen.
		var hit := Vector3(r.randf_range(0.2, 0.5), 1.22, 0.492)
		for crack in 7:
			var a := TAU * crack / 7.0 + r.randf()
			k.fine.rod(Color(0.72, 0.8, 0.86), hit, hit + Vector3(cos(a), sin(a), 0) * r.randf_range(0.06, 0.18), 0.004, 3)
		# Door seams, handles, the side strip and sill.
		for x: float in [-0.62, -0.03, 0.66]:
			k.fine.box(paint.darkened(0.55), Vector3(0.014, 0.6 if x == -0.03 else 0.3, 0.008), Vector3(x, 0.68 if x == -0.03 else 0.84, 0.535))
		MetalParts.handle(k, MetalParts.STEEL, Vector3(-0.22, 0.84, 0.51), 0.14, false)
		MetalParts.handle(k, MetalParts.STEEL, Vector3(0.46, 0.84, 0.51), 0.14, false)
		k.box(trim, Vector3(1.02, 0.08, 0.05), Vector3(0.01, 0.62, 0.54), Vector3.ZERO, 0.02)
		k.box(trim, Vector3(1.04, 0.1, 1.08), Vector3(0.01, 0.34, 0), Vector3.ZERO, 0.03)
		# Bumpers, lamps and the mirror.
		for side: float in [-1.0, 1.0]:
			k.box(trim.lightened(0.06), Vector3(0.18, 0.17, 1.12), Vector3(side * 1.55, 0.45, 0), Vector3.ZERO, 0.06)
		k.box(Color(0.9, 0.9, 0.82), Vector3(0.09, 0.13, 0.26), Vector3(1.52, 0.72, 0.36), Vector3(0, 0, -0.5), 0.03)
		k.box(Color(0.62, 0.1, 0.08), Vector3(0.08, 0.2, 0.24), Vector3(-1.54, 0.74, 0.38), Vector3.ZERO, 0.025)
		k.box(paint.darkened(0.2), Vector3(0.14, 0.1, 0.09), Vector3(0.84, 1.08, 0.57), Vector3.ZERO, 0.035)
		k.fine.box(trim, Vector3(0.2, 0.07, 0.012), Vector3(1.4, 0.52, 0.54))
		var flat := r.randf() < 0.5
		VehicleParts.wheel(k, Vector3(-0.93, 0.33, 0.45), 0.33, 0.2, MetalParts.STEEL.lightened(0.15))
		VehicleParts.wheel(k, Vector3(0.95, 0.29 if flat else 0.33, 0.45), 0.33, 0.2, MetalParts.STEEL.lightened(0.15))
		for x: float in [-0.93, 0.95]:
			k.cyl(VehicleParts.RUBBER, 0.31, 0.2, Vector3(x, 0.33, -0.45), Vector3(PI / 2.0, 0, 0)))
	# What shook out of the window.
	for shard in 14:
		k.fine.box(Color(0.6, 0.74, 0.82), Vector3(r.randf_range(0.02, 0.06), 0.006, r.randf_range(0.02, 0.05)), Vector3(r.randf_range(-0.5, 1.2), 0.006, r.randf_range(0.6, 0.85)), Vector3(0, r.randf() * TAU, 0))


static func train_car(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := Color(0.52, 0.56, 0.6)
	var dark := Color(0.14, 0.15, 0.19)
	k.piece.rust = 0.1
	# Carriage body with its rounded roof.
	k.slab(shell, [Vector2(-3.22, 0.72), Vector2(-3.22, 2.56), Vector2(-3.04, 2.78), Vector2(3.04, 2.78), Vector2(3.22, 2.56), Vector2(3.22, 0.72)], 0.34, Vector3.ZERO, Vector3.ZERO, 0.04)
	k.slab(shell.darkened(0.28), [Vector2(-3.1, 2.76), Vector2(-2.86, 3.0), Vector2(2.86, 3.0), Vector2(3.1, 2.76)], 0.36, Vector3.ZERO, Vector3.ZERO, 0.04)
	k.piece.rust = 0.0
	for x: float in [-1.7, 0.6, 2.1]:
		k.box(shell.darkened(0.4), Vector3(0.8, 0.14, 0.26), Vector3(x, 3.06, 0), Vector3.ZERO, 0.04)
		MetalParts.louvres(k, shell.darkened(0.2), Vector3(x, 3.06, 0.135), Vector2(0.62, 0.08), 0.03)
	for x in 15:
		k.fine.box(shell.darkened(0.25), Vector3(0.012, 0.3, 0.006), Vector3(-3.0 + x * 0.43, 0.9, 0.174))
	k.box(zone.accent.darkened(0.1), Vector3(6.44, 0.17, 0.02), Vector3(0, 1.24, 0.172))
	k.box(zone.accent.darkened(0.4), Vector3(6.44, 0.055, 0.02), Vector3(0, 1.1, 0.172))
	k.fine.box(shell.lightened(0.2), Vector3(6.3, 0.03, 0.02), Vector3(0, 2.54, 0.175))
	# Two pairs of doors, windows between.
	for x: float in [-1.55, 1.55]:
		var open := r.randf() < 0.45
		k.box(DressKit.DARK, Vector3(0.96, 1.74, 0.02), Vector3(x, 1.62, 0.165))
		if open:
			k.fine.box(zone.light.darkened(0.55), Vector3(0.3, 1.66, 0.006), Vector3(x, 1.62, 0.178))
			k.rod(MetalParts.STEEL, Vector3(x, 0.8, 0.19), Vector3(x, 2.4, 0.19), 0.018, 6)
		for side: float in [-1.0, 1.0]:
			var leaf := x + side * (0.36 if open else 0.235)
			var width := 0.22 if open else 0.45
			k.box(shell.lightened(0.08), Vector3(width, 1.68, 0.03), Vector3(leaf, 1.62, 0.18), Vector3.ZERO, 0.012)
			k.box(TransitProps.GLASS, Vector3(width - 0.1, 0.72, 0.012), Vector3(leaf, 1.9, 0.2), Vector3.ZERO, 0.05)
			k.fine.box(MetalParts.STEEL, Vector3(0.022, 0.26, 0.012), Vector3(leaf - side * (width / 2.0 - 0.05), 1.42, 0.205))
	for x: float in [-2.7, -0.58, 0.58, 2.7]:
		var wide := 0.72 if absf(x) > 2.0 else 0.98
		k.box(shell.darkened(0.3), Vector3(wide + 0.1, 0.82, 0.04), Vector3(x, 1.95, 0.17), Vector3.ZERO, 0.1)
		var lit := r.randf() < 0.2
		k.box(TransitProps.GLASS, Vector3(wide, 0.72, 0.012), Vector3(x, 1.95, 0.195), Vector3.ZERO, 0.08)
		if lit:
			k.fine.glow(zone.light.darkened(0.25), Vector3(wide - 0.1, 0.6, 0.006), Vector3(x, 1.95, 0.203), Vector3.ZERO, 0.7)
			for seat in 2:
				k.fine.box(DressKit.DARK, Vector3(0.14, 0.24, 0.006), Vector3(x - 0.18 + seat * 0.36, 1.72, 0.211), Vector3.ZERO, 0.05)
		elif r.randf() < 0.35:
			var hit := Vector3(x + r.randf_range(-0.2, 0.2), 1.95 + r.randf_range(-0.15, 0.15), 0.205)
			for crack in 8:
				var a := TAU * crack / 8.0 + r.randf()
				k.fine.rod(Color(0.7, 0.78, 0.85), hit, hit + Vector3(cos(a), sin(a), 0) * r.randf_range(0.08, 0.3), 0.005, 3)
		k.fine.box(TransitProps.GLINT, Vector3(0.035, 0.52, 0.006), Vector3(x - wide * 0.22, 2.0, 0.214), Vector3(0, 0, -0.7))
		k.fine.box(shell.darkened(0.3), Vector3(wide, 0.028, 0.012), Vector3(x, 2.16, 0.21))
	k.label("M%d  %03d" % [r.randi_range(1, 7), r.randi_range(100, 899)], Vector3(-2.7, 1.42, 0.19), 0.15, 0.8, Color(0.12, 0.13, 0.18))
	# Underframe, equipment and the two bogies.
	k.box(dark, Vector3(6.3, 0.14, 0.4), Vector3(0, 0.68, -0.02))
	for part: Array in [[-0.55, 0.62], [0.2, 0.46], [0.75, 0.36]]:
		k.box(dark.lightened(0.1), Vector3(part[1], 0.26, 0.3), Vector3(part[0], 0.46, 0), Vector3.ZERO, 0.04)
		MetalParts.louvres(k, dark.lightened(0.2), Vector3(part[0], 0.46, 0.155), Vector2(part[1] - 0.14, 0.14), 0.04)
	for x: float in [-2.15, 2.15]:
		k.box(dark.lightened(0.06), Vector3(1.3, 0.2, 0.22), Vector3(x, 0.4, 0.14), Vector3.ZERO, 0.05)
		for axle: float in [-0.42, 0.42]:
			VehicleParts.wheel(k, Vector3(x + axle, 0.29, 0.22), 0.29, 0.14, MetalParts.STEEL.darkened(0.15), 6)
		for coil in 4:
			k.ring(MetalParts.STEEL, Vector3(x, 0.34 + coil * 0.055, 0.27), 0.09, 0.014, 10)
	for side: float in [-1.0, 1.0]:
		k.rod(dark, Vector3(side * 3.2, 0.66, 0), Vector3(side * 3.46, 0.66, 0), 0.06, 8)
		k.disc(dark.lightened(0.15), 0.1, Vector3(side * 3.46, 0.66, 0.06), 0.1)
