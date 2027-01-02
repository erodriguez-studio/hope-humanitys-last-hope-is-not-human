class_name CoreWall
## The core closing itself: ringed seals between pillars of light.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var front := Blockade.FRONT
	var top := height - 0.14
	var stone := zone.trim
	var bays := Blockade.bays(width, 3.4)
	for index in bays.size():
		var bay := bays[index]
		var mid := bay.x + bay.y / 2.0
		var centre := Vector3(mid, top / 2.0, front - 0.2)
		kit.box(zone.base.lightened(0.04 if index % 2 == 0 else -0.04), Vector3(bay.y - 0.06, top - 0.04, 0.1), Vector3(mid, top / 2.0, front - 0.28), Vector3.ZERO, 0.03)
		if top > bay.y * 2.2:
			# Tall and thin: the seal up high and what it says under it.
			var radius := (bay.y - 0.7) / 2.0
			var seal := top - radius - 0.4
			var under := seal - radius - 0.65
			_seal(kit, Vector3(mid, seal, front - 0.2), radius)
			_glyphs(kit, Vector3(mid, 0.35 + under / 2.0, front - 0.2), bay.y - 0.8, under)
		elif index % 2 == 0:
			_seal(kit, centre, minf(bay.y - 0.7, top - 0.6) / 2.0)
		else:
			_glyphs(kit, centre, bay.y - 0.8, top - 0.8)
	for index in bays.size() + 1:
		var x := clampf(width * index / bays.size(), 0.17, width - 0.17)
		kit.box(stone.lightened(0.08), Vector3(0.34, top, 0.22), Vector3(x, top / 2.0, front - 0.13), Vector3.ZERO, 0.06)
		kit.fine.box(DressKit.DARK, Vector3(0.09, top - 0.8, 0.012), Vector3(x, top / 2.0, front - 0.014))
		kit.fine.glow(CoreProps.VIOLET, Vector3(0.034, top - 0.9, 0.008), Vector3(x, top / 2.0, front - 0.004), Vector3.ZERO, 1.0)
		for y: float in [0.2, top - 0.2]:
			kit.box(stone.lightened(0.18), Vector3(0.42, 0.22, 0.24), Vector3(x, y, front - 0.11), Vector3.ZERO, 0.05)
	for band: float in [0.1, top - 0.09]:
		kit.box(stone.darkened(0.1), Vector3(width, 0.18, 0.16), Vector3(width / 2.0, band, front - 0.18), Vector3.ZERO, 0.03)
		kit.fine.glow(CoreProps.VIOLET.darkened(0.25), Vector3(width - 0.5, 0.022, 0.008), Vector3(width / 2.0, band, front - 0.095), Vector3.ZERO, 0.9)


static func _seal(kit: DressKit, centre: Vector3, radius: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var stone := zone.trim
	kit.disc(DressKit.DARK.lightened(0.07), radius * 1.02, centre + Vector3(0, 0, -0.02), 0.04)
	var turn := r.randf() * TAU
	for block in 10:
		var a := turn + TAU * block / 10.0
		var points := []
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(0.03, TAU / 10.0 - 0.03, step / 3.0)) * radius)
		for step in 4:
			points.append(Vector2.from_angle(a + lerpf(TAU / 10.0 - 0.03, 0.03, step / 3.0)) * radius * 0.76)
		kit.slab(stone.lightened(0.14 * (block % 2)), points, 0.1, centre + Vector3(0, 0, 0.02), Vector3.ZERO, 0.02)
		var mid := Vector2.from_angle(a + TAU / 20.0) * radius * 0.88
		if block % 2 == 0:
			kit.fine.glow(CoreProps.VIOLET, Vector3(0.075, 0.075, 0.012), centre + Vector3(mid.x, mid.y, 0.08), Vector3(0, 0, PI / 4.0), 1.2)
	kit.ring(stone.lightened(0.22), centre + Vector3(0, 0, 0.05), radius * 0.62, 0.05, 30)
	for spoke in 4:
		var a := turn + TAU * spoke / 4.0
		var out := Vector3(cos(a), sin(a), 0)
		kit.rod(stone, centre + out * radius * 0.28 + Vector3(0, 0, 0.04), centre + out * radius * 0.6 + Vector3(0, 0, 0.04), 0.045)
	kit.ring(stone.lightened(0.14), centre + Vector3(0, 0, 0.07), radius * 0.3, 0.055, 22)
	CoreProps.crystal(kit, centre + Vector3(0, 0, 0.12), radius * 0.4, radius * 0.22)
	kit.halo(centre + Vector3(0, 0, 0.14), radius * 0.2, CoreProps.VIOLET)


static func _glyphs(kit: DressKit, centre: Vector3, wide: float, tall: float) -> void:
	var zone := kit.zone
	var r := kit.random
	kit.box(zone.trim.darkened(0.15), Vector3(wide + 0.16, tall + 0.16, 0.08), centre + Vector3(0, 0, -0.01), Vector3.ZERO, 0.04)
	kit.fine.box(DressKit.DARK.lightened(0.05), Vector3(wide, tall, 0.014), centre + Vector3(0, 0, 0.036))
	var front := centre + Vector3(0, 0, 0.05)
	for column in 3:
		var x := (column - 1) * wide * 0.3
		var y := tall * 0.42
		var at := Vector2(x, y)
		while at.y > -tall * 0.36:
			var next := at + Vector2(0, -r.randf_range(0.2, 0.5))
			next.y = maxf(next.y, -tall * 0.42)
			kit.fine.glow(CoreProps.VIOLET.darkened(0.2), Vector3(0.024, at.y - next.y, 0.008), front + Vector3(at.x, (at.y + next.y) / 2.0, 0), Vector3.ZERO, 0.9)
			var side := clampf(next.x + r.randf_range(-0.22, 0.22), x - wide * 0.13, x + wide * 0.13)
			kit.fine.glow(CoreProps.VIOLET.darkened(0.2), Vector3(absf(side - next.x) + 0.024, 0.024, 0.008), front + Vector3((side + next.x) / 2.0, next.y, 0), Vector3.ZERO, 0.9)
			at = Vector2(side, next.y)
			if r.randf() < 0.45:
				kit.fine.glow(CoreProps.VIOLET.lightened(0.2), Vector3(0.085, 0.085, 0.01), front + Vector3(at.x, at.y, 0.006), Vector3(0, 0, PI / 4.0), 1.2)
