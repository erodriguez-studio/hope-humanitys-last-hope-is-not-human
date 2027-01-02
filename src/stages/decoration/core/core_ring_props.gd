class_name CoreRingProps
## The rings the core is built around: set in the walls or hung in the open.


static func ring_panel(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.trim
	var centre := Vector3(0, 1.9, 0)
	k.slab(zone.base.lightened(0.02), [Vector2(-1.7, 0.2), Vector2(1.7, 0.2), Vector2(1.7, 3.12), Vector2(1.22, 3.6), Vector2(-1.22, 3.6), Vector2(-1.7, 3.12)], 0.08, Vector3(0, 0, -0.14), Vector3.ZERO, 0.04)
	for x: float in [-1.52, 1.52]:
		for y: float in [0.38, 3.0]:
			k.disc(stone, 0.09, Vector3(x, y, -0.08), 0.06)
			k.fine.disc(CoreProps.VIOLET, 0.03, 0.02, Vector3(x, y, -0.04), 8)
	# The outer ring in blocks, turning a notch at a time.
	k.disc(DressKit.DARK.lightened(0.07), 1.56, centre + Vector3(0, 0, -0.08), 0.02)
	var turn := r.randf() * TAU
	for block in 12:
		var a := turn + TAU * block / 12.0
		var points := []
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(0.03, TAU / 12.0 - 0.03, step / 3.0)) * 1.52)
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(TAU / 12.0 - 0.03, 0.03, step / 3.0)) * 1.18)
		k.slab(stone.lightened(0.1 * (block % 2)), points, 0.12, centre, Vector3.ZERO, 0.025)
		var mid := Vector2.from_angle(a + TAU / 24.0) * 1.35
		if block % 3 == 0:
			k.fine.glow(CoreProps.VIOLET, Vector3(0.09, 0.09, 0.012), centre + Vector3(mid.x, mid.y, 0.07), Vector3(0, 0, PI / 4.0), 1.2)
		else:
			k.fine.box(stone.darkened(0.4), Vector3(0.18, 0.035, 0.012), centre + Vector3(mid.x, mid.y, 0.064), Vector3(0, 0, a + TAU / 24.0 + PI / 2.0), 0.006)
	k.ring(stone.lightened(0.24), centre + Vector3(0, 0, 0.04), 1.02, 0.06, 32)
	for spoke in 6:
		var a := turn + TAU * spoke / 6.0
		var out := Vector3(cos(a), sin(a), 0)
		k.rod(stone.darkened(0.15), centre + out * 0.56 + Vector3(0, 0, 0.02), centre + out * 1.0 + Vector3(0, 0, 0.02), 0.05)
		k.disc(stone.lightened(0.2), 0.08, centre + out * 0.8 + Vector3(0, 0, 0.06), 0.05)
	k.ring(stone.lightened(0.14), centre + Vector3(0, 0, 0.06), 0.54, 0.07, 26)
	# The iris.
	for leaf in 6:
		var a := TAU * leaf / 6.0 - turn
		k.slab(zone.base.lightened(0.14 + 0.05 * (leaf % 2)), [Vector2.from_angle(a) * 0.48, Vector2.from_angle(a + 1.1) * 0.48, Vector2.from_angle(a + 0.82) * 0.17], 0.04, centre + Vector3(0, 0, 0.02 + leaf * 0.002))
	CoreProps.crystal(k, centre + Vector3(0, 0, 0.12), 0.34, 0.22)
	k.halo(centre + Vector3(0, 0, 0.12), 0.24, CoreProps.VIOLET)
	for side: float in [-1.0, 1.0]:
		k.hose(DressKit.DARK.lightened(0.04), [centre + Vector3(side * 1.45, -0.5, -0.05), centre + Vector3(side * 1.62, -1.2, 0.08), Vector3(side * 1.4, 0.04, 0.24)], 0.06)


static func halo_ring(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var radius := r.randf_range(0.56, 0.8)
	var stone := zone.trim.lightened(0.14)
	var centre := Vector3(0, -0.42 - radius, 0)
	k.box(zone.trim.darkened(0.1), Vector3(0.56, 0.12, 0.36), Vector3(0, 0.1, 0), Vector3.ZERO, 0.03)
	for side: float in [-1.0, 1.0]:
		MetalParts.chain(k, stone.darkened(0.3), Vector3(side * 0.18, 0.06, 0), radius * 0.3 + 0.42, 0.13)
	for block in 10:
		var a := TAU * block / 10.0 + PI / 2.0
		var points := []
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(-0.27, 0.27, step / 3.0)) * radius)
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(0.27, -0.27, step / 3.0)) * radius * 0.78)
		k.slab(stone.darkened(0.14 * (block % 2)), points, 0.16, centre, Vector3.ZERO, 0.022)
		var mid := Vector2.from_angle(a) * radius * 0.89
		if block % 2 == 1:
			k.fine.glow(CoreProps.VIOLET, Vector3(0.05, 0.05, 0.012), centre + Vector3(mid.x, mid.y, 0.09), Vector3(0, 0, PI / 4.0), 1.2)
	k.group(centre, Vector3(0.3, r.randf_range(0.5, 1.0), 0), func() -> void:
		k.ring(stone.lightened(0.1), Vector3.ZERO, radius * 0.62, 0.032, 24))
	CoreProps.crystal(k, centre, radius * 0.66, radius * 0.34)
	k.halo(centre, radius * 0.3, CoreProps.VIOLET)
