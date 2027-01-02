class_name CoreMonumentProps
## The monuments of the deepest level: monoliths, the clawed pylon, fallen rings and the conduits
## that surface like roots.


static func monolith(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.trim
	var tall := r.randf_range(1.8, 2.5)
	k.shadow(1.9, 1.1)
	k.box(zone.base, Vector3(1.5, 0.16, 0.92), Vector3(0, 0.08, 0), Vector3.ZERO, 0.04)
	k.box(zone.base.lightened(0.12), Vector3(1.18, 0.14, 0.72), Vector3(0, 0.22, 0), Vector3.ZERO, 0.035)
	k.slab(stone, [Vector2(-0.44, 0.28), Vector2(-0.34, tall), Vector2(-0.1, tall + 0.12), Vector2(0.1, tall + 0.12), Vector2(0.34, tall), Vector2(0.44, 0.28)], 0.42, Vector3.ZERO, Vector3.ZERO, 0.06)
	# Side fins.
	for side: float in [-1.0, 1.0]:
		k.slab(stone.darkened(0.2), [Vector2(side * 0.42, 0.28), Vector2(side * 0.6, 0.28), Vector2(side * 0.44, tall * 0.62), Vector2(side * 0.36, tall * 0.66)], 0.2, Vector3(0, 0, -0.04))
	k.fine.slab(DressKit.DARK.lightened(0.06), PackedVector2Array([Vector2(-0.2, 0.44), Vector2(-0.15, tall - 0.14), Vector2(0.15, tall - 0.14), Vector2(0.2, 0.44)]), 0.012, Vector3(0, 0, 0.214))
	k.glow(CoreProps.VIOLET, Vector3(0.036, tall - 0.66, 0.012), Vector3(0, (tall + 0.3) / 2.0, 0.226), 1.1)
	# Traces branching off the spine.
	for index in 6:
		var y := 0.62 + index * (tall - 0.9) / 6.0
		var side := -1.0 if index % 2 == 0 else 1.0
		var reach := r.randf_range(0.07, 0.12)
		k.fine.glow(CoreProps.VIOLET, Vector3(reach, 0.018, 0.008), Vector3(side * reach / 2.0, y, 0.226), Vector3.ZERO, 0.8)
		k.fine.glow(CoreProps.VIOLET, Vector3(0.045, 0.045, 0.01), Vector3(side * reach, y + 0.02, 0.226), Vector3(0, 0, PI / 4.0), 1.2)
	# The capstone that does not touch it.
	k.slab(stone.lightened(0.12), [Vector2(-0.27, 0), Vector2(0, -0.08), Vector2(0.27, 0), Vector2(0, 0.3)], 0.3, Vector3(0, tall + 0.36, 0), Vector3.ZERO, 0.05)
	k.halo(Vector3(0, tall + 0.22, 0.05), 0.07, CoreProps.VIOLET)
	k.hose(DressKit.DARK, [Vector3(0.5, 0.3, 0.1), Vector3(0.72, 0.16, 0.25), Vector3(0.66, 0.03, 0.46), Vector3(0.9, 0.02, 0.5)], 0.035)


static func pylon(k: DressKit) -> void:
	var zone := k.zone
	var claw := zone.trim.lightened(0.08)
	k.shadow(2.1, 1.1)
	k.cyl(zone.base, 0.72, 0.16, Vector3(0, 0.08, 0), Vector3.ZERO, 0.92, 12)
	k.cyl(zone.base.lightened(0.14), 0.54, 0.18, Vector3(0, 0.25, 0), Vector3.ZERO, 0.85, 12)
	for index in 7:
		var x := -0.36 + index * 0.12
		k.fine.glow(CoreProps.VIOLET if index % 2 == 0 else DressKit.DARK, Vector3(0.05, 0.035, 0.01), Vector3(x, 0.24, sqrt(0.52 * 0.52 - x * x)), Vector3.ZERO, 1.0)
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 0.38, 0.34, 0)
		var knee := Vector3(side * 0.78, 1.15, 0)
		var wrist := Vector3(side * 0.66, 1.9, 0)
		var tip := Vector3(side * 0.28, 2.32, 0)
		k.rod(claw, foot, knee, 0.11, 7)
		k.rod(claw.lightened(0.06), knee, wrist, 0.085, 7)
		k.rod(claw.lightened(0.12), wrist, tip, 0.055, 6)
		for joint: Vector3 in [knee, wrist]:
			k.disc(zone.base.lightened(0.18), 0.12 if joint == knee else 0.095, joint + Vector3(0, 0, 0.04), 0.2)
			k.fine.disc(CoreProps.VIOLET, 0.032, 0.02, joint + Vector3(0, 0, 0.155), 8)
		MetalParts.piston(k, zone.base.lightened(0.2), Vector3(side * 0.22, 0.4, 0.14), knee.lerp(wrist, 0.3) + Vector3(-side * 0.04, 0, 0.12), 0.04)
	var heart := Vector3(0, 1.55, 0)
	CoreProps.crystal(k, heart, 0.72, 0.34)
	k.halo(heart, 0.34, CoreProps.VIOLET.darkened(0.1))
	k.group(heart, Vector3(1.25, 0, 0.18), func() -> void:
		k.ring(claw.lightened(0.2), Vector3.ZERO, 0.42, 0.026, 22))
	k.group(heart, Vector3(0.2, 0.9, -0.3), func() -> void:
		k.ring(claw.lightened(0.1), Vector3.ZERO, 0.5, 0.022, 24))
	k.lamp(Vector3(0, 1.5, 0.7), CoreProps.VIOLET, 1.1, 3.5)


static func ring_piece(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.trim.lightened(0.04)
	var centre := Vector2(0, -0.7)
	var from := PI * 0.19
	var to := PI * 0.79
	k.shadow(2.7, 1.1)
	var arc := func(radius: float, a: float) -> Vector2: return centre + Vector2(cos(a), sin(a)) * radius
	for segment in 4:
		var start := lerpf(from, to, segment / 4.0) + 0.012
		var end := lerpf(from, to, (segment + 1) / 4.0) - 0.012
		var points := []
		for step in 4:
			points.append(arc.call(1.86, lerpf(start, end, step / 3.0)))
		for step in 4:
			points.append(arc.call(1.34, lerpf(end, start, step / 3.0)))
		k.slab(stone.darkened(0.1 * (segment % 2)), points, 0.42, Vector3.ZERO, Vector3.ZERO, 0.045)
		var middle := (start + end) / 2.0
		var mark: Vector2 = arc.call(1.6, middle)
		k.fine.box(DressKit.DARK.lightened(0.06), Vector3(0.14, 0.3, 0.012), Vector3(mark.x, mark.y, 0.214), Vector3(0, 0, middle - PI / 2.0), 0.02)
		if r.randf() < 0.75:
			k.fine.glow(CoreProps.VIOLET, Vector3(0.05, 0.18, 0.008), Vector3(mark.x, mark.y, 0.226), Vector3(0, 0, middle - PI / 2.0), 1.0)
		for edge: float in [1.82, 1.38]:
			var a: Vector2 = arc.call(edge, start + 0.02)
			var b: Vector2 = arc.call(edge, end - 0.02)
			k.rod(stone.lightened(0.2), Vector3(a.x, a.y, 0.22), Vector3(b.x, b.y, 0.22), 0.028)
	# Where it snapped: bars and leads.
	for end: float in [from, to]:
		var way := -1.0 if end == from else 1.0
		var tangent := Vector2(-sin(end), cos(end)) * way
		for index in 3:
			var at: Vector2 = arc.call(1.46 + index * 0.16, end)
			var out := at + tangent * r.randf_range(0.12, 0.28) + Vector2(r.randf_range(-0.06, 0.06), r.randf_range(-0.14, 0.02))
			k.fine.path(PackedColorArray([ServerParts.LEAD[0], DressKit.DARK, ServerParts.LEAD[1]])[index],
					PackedVector3Array([Vector3(at.x, at.y, 0.0), Vector3((at.x + out.x) / 2.0, out.y + 0.07, 0.08), Vector3(out.x, maxf(out.y, 0.03), 0.12)]), 0.02, 4)
	for chunk in 8:
		var size := r.randf_range(0.1, 0.28)
		k.piece.rock(stone.darkened(r.randf_range(0.0, 0.3)), Vector3(size * 1.3, size * 0.8, size), Vector3(r.randf_range(-1.4, 1.4), 0, r.randf_range(0.26, 0.46)), r)


static func conduit_root(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var skin := zone.trim
	k.shadow(2.6, 1.1)
	k.cyl(zone.base, 0.46, 0.2, Vector3(0, 0.1, -0.1), Vector3.ZERO, 0.8, 10)
	k.dome(zone.base.lightened(0.16), 0.34, 0.3, Vector3(0, 0.2, -0.1))
	CoreProps.crystal(k, Vector3(0, 0.66, -0.06), 0.4, 0.2)
	k.halo(Vector3(0, 0.66, -0.06), 0.14, CoreProps.VIOLET)
	for index in 6:
		var side := -1.0 if index % 2 == 0 else 1.0
		var reach := 0.55 + (index / 2) * 0.3 + r.randf_range(-0.1, 0.1)
		var rise := r.randf_range(0.5, 1.9) - (index / 2) * 0.2
		var z := -0.34 + (index / 2) * 0.24
		var points := [Vector3(side * 0.2, 0.3, z), Vector3(side * reach * 0.55, rise, z - 0.05), Vector3(side * reach, rise * 0.62, z + 0.08),
			Vector3(side * (reach + 0.18), 0.04, z + 0.22)]
		var color := skin.darkened(r.randf_range(0.0, 0.35))
		var radius := 0.11 - (index / 2) * 0.018
		k.hose(color, points, radius, 5)
		for t: float in [0.0, 1.0]:
			var at: Vector3 = (points[1] as Vector3).lerp(points[2], t)
			k.ball(zone.base.lightened(0.14), radius * 1.3, at)
		k.fine.glow(CoreProps.VIOLET, Vector3(0.05, 0.05, 0.01), (points[1] as Vector3) + Vector3(0, 0, radius * 1.35), Vector3(0, 0, PI / 4.0), 1.2)
		k.cyl(skin.darkened(0.45), radius * 1.5, 0.08, points[3])
