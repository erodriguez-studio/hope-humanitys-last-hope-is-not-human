class_name LabContainmentProps
## What the laboratories kept under glass: the specimen tank and the row of containment cells.


static func sample_tank(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.06)
	k.shadow(1.5, 1.0)
	k.loft(steel, [Vector4(0, 0.68, 0.6, 0), Vector4(0.09, 0.68, 0.6, 0), Vector4(0.13, 0.6, 0.53, 0), Vector4(0.44, 0.6, 0.53, 0), Vector4(0.5, 0.52, 0.45, 0)], Vector3.ZERO, Vector3.ZERO, 16)
	MetalParts.gauge(k, Vector3(-0.22, 0.28, 0.54), 0.09, r.randf())
	for led in 3:
		k.fine.glow(LabProps.FLUID if led == 0 else zone.light, Vector3(0.04, 0.04, 0.01), Vector3(0.06 + led * 0.08, 0.33, 0.545), Vector3.ZERO, 1.2)
	MetalParts.nameplate(k, "SPECIMEN %02d" % r.randi_range(1, 30), Vector3(0.14, 0.23, 0.55), Vector2(0.34, 0.08))
	# The liquid, the shape kept in it and the glass over both.
	k.slab(LabProps.FLUID.darkened(0.72), [Vector2(-0.46, 0.5), Vector2(0.46, 0.5), Vector2(0.46, 2.18), Vector2(-0.46, 2.18)], 0.06, Vector3(0, 0, -0.24))
	if r.randf() < 0.5:
		FigureParts.android(k, Vector3(0, 0.6, 0.0), false, "right" if r.randf() < 0.5 else "left", 0.86)
	else:
		k.group(Vector3(0, 1.34, 0), Vector3(0.1, r.randf_range(-0.6, 0.6), r.randf_range(-0.25, 0.25)), func() -> void:
			FigureParts.head(k, Vector3.ZERO, false)
			for lead in 4:
				var x := (lead - 1.5) * 0.05
				k.hose([Color(0.6, 0.18, 0.12), FigureParts.FRAME, DressKit.HAZARD, ServerParts.LEAD[1]][lead], [Vector3(x, 0.0, 0), Vector3(x * 2.2, -0.24, 0.02), Vector3(x * 1.2, -0.48 - lead * 0.05, 0)], 0.014))
	for hose in 2:
		var side := -1.0 if hose == 0 else 1.0
		k.hose(DressKit.DARK.lightened(0.05), [Vector3(side * 0.34, 2.18, -0.05), Vector3(side * 0.3, 1.75, 0.02), Vector3(side * 0.12, 1.6, 0.0)], 0.018)
	for bubble in 16:
		var size := r.randf_range(0.018, 0.045)
		k.fine.glow(LabProps.FLUID.lightened(0.45), Vector3(size, size, 0.004), Vector3(r.randf_range(-0.38, 0.38), r.randf_range(0.6, 2.05), r.randf_range(0.12, 0.2)), Vector3(0, 0, PI / 4.0), 0.9)
	k.pane(Vector3(0, 1.34, 0.26), Vector2(0.92, 1.68), Color(LabProps.FLUID, 0.11))
	k.pane(Vector3(-0.24, 1.34, 0.27), Vector2(0.09, 1.5), Color(0.85, 1.0, 0.96, 0.17))
	k.pane(Vector3(-0.1, 1.34, 0.27), Vector2(0.03, 1.5), Color(0.85, 1.0, 0.96, 0.13))
	for x: float in [-0.48, 0.48]:
		k.rod(steel.lightened(0.2), Vector3(x, 0.48, 0.22), Vector3(x, 2.2, 0.22), 0.04, 8)
	k.glow(LabProps.FLUID, Vector3(0.86, 0.04, 0.04), Vector3(0, 0.53, 0.3), 1.2)
	k.loft(steel, [Vector4(2.18, 0.54, 0.46, 0), Vector4(2.24, 0.6, 0.53, 0), Vector4(2.42, 0.6, 0.53, 0), Vector4(2.56, 0.4, 0.36, 0)], Vector3.ZERO, Vector3.ZERO, 16)
	for x: float in [-0.2, 0.22]:
		k.path(MetalParts.STEEL.darkened(0.3), [Vector3(x, 2.5, 0), Vector3(x, 2.78, 0), Vector3(x * 2.6, 2.86, -0.15)], 0.055)
		MetalParts.flange(k, MetalParts.STEEL.darkened(0.35), Vector3(x, 2.66, 0), 0.055, true)
	k.lamp(Vector3(0, 1.3, 0.8), LabProps.FLUID, 0.8, 3.0)


static func containment(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim
	var broken := r.randi_range(0, 2)
	k.box(steel.darkened(0.15), Vector3(3.4, 0.36, 0.74), Vector3(0, 0.18, 0), Vector3.ZERO, 0.04)
	k.hazard(Vector3(0, 0.2, 0.385), 3.2, 0.13)
	for index in 3:
		var x := -1.08 + index * 1.08
		k.fine.box(LabProps.FLUID.darkened(0.8), Vector3(0.92, 2.6, 0.05), Vector3(x, 1.66, -0.22))
		k.glow(LabProps.FLUID.lightened(0.3), Vector3(0.6, 0.035, 0.05), Vector3(x, 2.9, 0.12), 1.1)
		if index != broken:
			FigureParts.android(k, Vector3(x, 0.44, -0.04), r.randf() < 0.25, "head" if r.randf() < 0.15 else "", 1.2)
			for lead in 2:
				var side := -1.0 if lead == 0 else 1.0
				k.hose(DressKit.DARK.lightened(0.06), [Vector3(x + side * 0.4, 2.92, -0.1), Vector3(x + side * 0.34, 2.3, 0.0), Vector3(x + side * 0.16, 1.9, -0.02)], 0.022)
			k.pane(Vector3(x, 1.66, 0.24), Vector2(0.92, 2.6), Color(LabProps.FLUID, 0.12))
			k.pane(Vector3(x - 0.26, 1.66, 0.25), Vector2(0.1, 2.3), Color(0.86, 1.0, 0.96, 0.15), -0.06)
			k.pane(Vector3(x - 0.1, 1.66, 0.25), Vector2(0.03, 2.3), Color(0.86, 1.0, 0.96, 0.11), -0.06)
		else:
			# Broken open from the inside: teeth of glass, a lead still hanging.
			var shard := LabProps.FLUID.lerp(Color(0.8, 0.9, 0.9), 0.55)
			k.slab(shard, [Vector2(-0.46, 0.36), Vector2(-0.46, 1.15), Vector2(-0.33, 0.74), Vector2(-0.22, 0.98), Vector2(-0.14, 0.62), Vector2(0.04, 0.5), Vector2(0.1, 0.36)], 0.016, Vector3(x, 0, 0.22))
			k.slab(shard.darkened(0.12), [Vector2(0.18, 0.36), Vector2(0.3, 0.66), Vector2(0.36, 0.52), Vector2(0.46, 0.84), Vector2(0.46, 0.36)], 0.016, Vector3(x, 0, 0.22))
			k.slab(shard, [Vector2(-0.46, 2.96), Vector2(-0.12, 2.96), Vector2(-0.3, 2.74), Vector2(-0.34, 2.4), Vector2(-0.46, 2.55)], 0.016, Vector3(x, 0, 0.22))
			k.slab(shard.darkened(0.1), [Vector2(0.14, 2.96), Vector2(0.46, 2.96), Vector2(0.46, 2.46), Vector2(0.34, 2.74)], 0.016, Vector3(x, 0, 0.22))
			k.hose(DressKit.DARK.lightened(0.06), [Vector3(x + 0.3, 2.9, -0.1), Vector3(x + 0.12, 2.1, 0.02), Vector3(x + 0.2, 1.4, 0.06)], 0.024)
			for wire in 3:
				k.fine.rod(ServerParts.LEAD[wire], Vector3(x + 0.2, 1.4, 0.06), Vector3(x + 0.14 + wire * 0.06, 1.24, 0.08), 0.012, 4)
			k.sparks(Vector3(x + 0.2, 1.24, 0.1), LabProps.FLUID)
			for piece in 6:
				var at := Vector3(x + r.randf_range(-0.4, 0.4), 0.385, r.randf_range(0.28, 0.36))
				k.fine.slab(shard, PackedVector2Array([Vector2(-0.07, 0), Vector2(0.01, r.randf_range(0.06, 0.13)), Vector2(0.08, 0)]), 0.012, at)
	# Posts between the cells and the beam above with their numbers.
	for index in 4:
		var x := -1.62 + index * 1.08
		k.box(steel, Vector3(0.16, 2.62, 0.3), Vector3(x, 1.66, 0.2), Vector3.ZERO, 0.03)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(x, 0.55, 0.36), Vector3(x, 1.66, 0.36), Vector3(x, 2.77, 0.36)], 0.03)
	k.box(steel, Vector3(3.4, 0.44, 0.74), Vector3(0, 3.18, 0), Vector3.ZERO, 0.04)
	for index in 3:
		var x := -1.08 + index * 1.08
		MetalParts.nameplate(k, "C-%02d" % r.randi_range(1, 48), Vector3(x - 0.12, 3.18, 0.39), Vector2(0.38, 0.14))
		k.fine.glow(Color(1.0, 0.22, 0.16) if index == broken else LabProps.FLUID, Vector3(0.09, 0.09, 0.012), Vector3(x + 0.24, 3.18, 0.385), Vector3.ZERO, 1.3)
		k.path(MetalParts.STEEL.darkened(0.35), [Vector3(x, 3.38, 0), Vector3(x, 3.66, 0), Vector3(x + 0.24, 3.74, -0.2), Vector3(x + 0.24, 4.1, -0.3)], 0.06)
		MetalParts.flange(k, MetalParts.STEEL.darkened(0.4), Vector3(x, 3.5, 0), 0.06, true)
	k.lamp(Vector3(0, 1.6, 1.0), LabProps.FLUID, 1.0, 4.0)
