class_name RubbleWall
## A building that came down across the way: broken concrete, rebar and what was inside it.

const SIGNS: Array[String] = ["EXCHANGE", "SECTOR 4", "HELION", "NO EXIT", "LEVEL 2"]


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var top := height - 0.14
	var y := 0.0
	while y < top - 0.05:
		var tall := r.randf_range(0.6, 1.05)
		if top - y - tall < 0.45:
			tall = top - y
		var x := 0.0
		while x < width - 0.05:
			var wide := r.randf_range(0.75, 2.1)
			if width - x - wide < 0.7:
				wide = width - x
			var shade := zone.base.lightened(r.randf_range(-0.04, 0.24))
			var depth := r.randf_range(0.14, 0.3)
			var z := front - r.randf_range(0.02, 0.22) - depth / 2.0
			kit.slab(shade, _chunk(x, y, wide, tall, r), depth, Vector3(0, 0, z), Vector3.ZERO, 0.045)
			if wide > 1.0 and r.randf() < 0.45:
				var at := Vector3(x + wide * r.randf_range(0.25, 0.75), y + tall - 0.06, z + depth / 2.0 + 0.008)
				for step in 3:
					var next := at + Vector3(r.randf_range(-0.16, 0.16), -r.randf_range(0.1, tall / 3.0), 0)
					kit.fine.rod(shade.darkened(0.45), at, next, 0.01, 3)
					at = next
			if r.randf() < 0.22:
				_rebar(kit, Vector3(x + wide, y + tall * r.randf_range(0.3, 0.8), front - 0.12))
			x += wide
		y += tall
	var count := 0
	for bay in Blockade.bays(width, 4.6):
		var mid := bay.x + bay.y / 2.0
		for part: float in [0.18, 0.82]:
			var size := Vector2(r.randf_range(1.1, 1.9), r.randf_range(0.8, 1.3))
			var at := Vector3(bay.x + bay.y * part + r.randf_range(-0.3, 0.3), r.randf_range(size.y * 0.6, maxf(top - size.y * 0.6, size.y * 0.7)), front - 0.11)
			at.x = clampf(at.x, size.x * 0.6, width - size.x * 0.6)
			_lump(kit, at, size)
		_fallen(kit, Vector3(mid + r.randf_range(-0.6, 0.6), top * r.randf_range(0.42, 0.55), front - 0.06), top)
		_debris(kit, Vector3(bay.x + bay.y * r.randf_range(0.06, 0.2), top * r.randf_range(0.3, 0.68), front - 0.02), count)
		count += 1
	var x := 0.3
	while x < width - 0.3:
		var size := r.randf_range(0.18, 0.46)
		kit.piece.rock(zone.base.lightened(r.randf_range(0.0, 0.2)), Vector3(size * 1.4, size, 0.2), Vector3(x, 0, front - r.randf_range(0.02, 0.1)), r)
		x += r.randf_range(0.3, 0.8)


## A lump with no straight edge left, filling about the given cell.
static func _chunk(x: float, y: float, wide: float, tall: float, r: RandomNumberGenerator) -> Array:
	var jitter := func() -> float: return r.randf_range(0.01, 0.1)
	var points := [
		Vector2(x + jitter.call(), y + jitter.call() * 0.6),
		Vector2(x + wide * r.randf_range(0.35, 0.65), y + jitter.call() * 0.8),
		Vector2(x + wide - jitter.call(), y + jitter.call() * 0.6),
		Vector2(x + wide - jitter.call() * 1.4, y + tall * r.randf_range(0.4, 0.6)),
		Vector2(x + wide - jitter.call(), y + tall - jitter.call() * 0.7),
		Vector2(x + wide * r.randf_range(0.35, 0.65), y + tall - jitter.call()),
		Vector2(x + jitter.call(), y + tall - jitter.call() * 0.7),
		Vector2(x + jitter.call() * 1.4, y + tall * r.randf_range(0.4, 0.6)),
	]
	return points


static func _rebar(kit: DressKit, at: Vector3) -> void:
	var r := kit.random
	for strand in r.randi_range(2, 3):
		var from := at + Vector3(r.randf_range(-0.05, 0.05), strand * 0.07 - 0.07, 0)
		var bend := from + Vector3(r.randf_range(-0.4, 0.4), r.randf_range(-0.14, 0.2), 0.09)
		var end := bend + Vector3(r.randf_range(-0.14, 0.14), -r.randf_range(0.08, 0.34), 0.03)
		kit.piece.path(DressKit.RUST, PackedVector3Array([from, bend, end]), 0.018, 4)


## A length of floor slab come to rest at an angle, its ends torn and its steel showing.
static func _fallen(kit: DressKit, at: Vector3, top: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var lean := r.randf_range(0.28, 0.6) * (-1.0 if r.randf() < 0.5 else 1.0)
	var long := minf(2.6, (top - 0.8) / maxf(absf(sin(lean)), 0.1))
	var half := long / 2.0
	var shade := zone.base.lightened(r.randf_range(0.04, 0.14))
	kit.group(at, Vector3(0, 0, lean), func() -> void:
		kit.slab(shade, [Vector2(-half, -0.2), Vector2(-half + 0.14, -0.03), Vector2(-half - 0.06, 0.22), Vector2(-half * 0.3, 0.27), Vector2(half * 0.4, 0.22),
			Vector2(half - 0.1, 0.26), Vector2(half + 0.04, 0.02), Vector2(half - 0.16, -0.08), Vector2(half - 0.02, -0.24), Vector2(half * 0.2, -0.22)], 0.14, Vector3.ZERO, Vector3.ZERO, 0.035)
		kit.fine.box(shade.darkened(0.3), Vector3(long * 0.82, 0.025, 0.008), Vector3(0, -0.09, 0.072))
		for hole in 4:
			kit.fine.disc(shade.darkened(0.45), r.randf_range(0.025, 0.05), 0.012, Vector3(r.randf_range(-half * 0.8, half * 0.8), r.randf_range(-0.02, 0.18), 0.07), 7)
		for strand in 3:
			var y := -0.12 + strand * 0.12
			kit.piece.path(DressKit.RUST, PackedVector3Array([Vector3(half - 0.08, y, 0), Vector3(half + 0.2, y + 0.04, 0.02),
				Vector3(half + 0.3, y - r.randf_range(0.06, 0.2), 0.03)]), 0.018, 4))


## A great piece that landed across the courses, so they stop reading as a wall someone laid.
static func _lump(kit: DressKit, at: Vector3, size: Vector2) -> void:
	var r := kit.random
	var points := []
	for corner in 7:
		var a := TAU * corner / 7.0 + r.randf_range(-0.25, 0.25)
		points.append(Vector2(cos(a) * size.x, sin(a) * size.y) * r.randf_range(0.72, 1.0) / 2.0)
	kit.slab(kit.zone.base.darkened(r.randf_range(-0.14, 0.1)), points, 0.16, at, Vector3(0, 0, r.randf_range(-0.5, 0.5)), 0.05)


## Something that says what stood here.
static func _debris(kit: DressKit, at: Vector3, index: int) -> void:
	var zone := kit.zone
	var r := kit.random
	var tilt := Vector3(0, 0, r.randf_range(-0.34, 0.34))
	match index % 4:
		0:
			# A window still in its frame.
			kit.group(at, tilt, func() -> void:
				kit.fine.box(DressKit.DARK.lightened(0.04), Vector3(0.82, 0.66, 0.01), Vector3(0, 0, -0.01))
				for side: float in [-1.0, 1.0]:
					kit.box(zone.trim.lightened(0.2), Vector3(0.94, 0.08, 0.08), Vector3(0, side * 0.36, 0), Vector3.ZERO, 0.012)
					kit.box(zone.trim.lightened(0.2), Vector3(0.08, 0.66, 0.08), Vector3(side * 0.43, 0, 0), Vector3.ZERO, 0.012)
				kit.box(zone.trim.lightened(0.1), Vector3(0.05, 0.66, 0.05), Vector3.ZERO)
				kit.fine.slab(Color(0.45, 0.56, 0.62), PackedVector2Array([Vector2(-0.4, -0.32), Vector2(-0.4, 0.1), Vector2(-0.24, -0.06), Vector2(-0.12, -0.32)]), 0.008, Vector3(0, 0, 0.004))
				kit.fine.slab(Color(0.45, 0.56, 0.62), PackedVector2Array([Vector2(0.4, 0.32), Vector2(0.14, 0.32), Vector2(0.28, 0.12), Vector2(0.4, 0.04)]), 0.008, Vector3(0, 0, 0.004)))
		1:
			kit.group(at, tilt, func() -> void:
				kit.box(zone.accent.darkened(0.45), Vector3(1.25, 0.4, 0.06), Vector3.ZERO, Vector3.ZERO, 0.02)
				kit.label(SIGNS[r.randi() % SIGNS.size()], Vector3(0, 0, 0.042), 0.24, 1.08, Color(0.93, 0.9, 0.8))
				MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(-0.56, 0.13, 0.036), Vector3(0.56, -0.13, 0.036)], 0.022))
		2:
			# A burst main.
			kit.hose(zone.trim.lightened(0.16), [at + Vector3(-0.5, 0.5, -0.1), at + Vector3(-0.1, 0.3, 0.0), at + Vector3(0.25, -0.1, 0.0), at + Vector3(0.7, -0.16, -0.05)], 0.09)
			MetalParts.flange(kit, zone.trim.darkened(0.1), at + Vector3(0.62, -0.158, -0.04), 0.09)
		_:
			kit.group(at, tilt, func() -> void:
				kit.box(DressKit.DARK.lightened(0.14), Vector3(0.6, 0.42, 0.09), Vector3.ZERO, Vector3.ZERO, 0.03)
				kit.fine.box(DressKit.DARK, Vector3(0.48, 0.3, 0.008), Vector3(0, 0, 0.048))
				for crack in 4:
					var a := crack * 1.7 + 0.4
					kit.fine.rod(Color(0.5, 0.62, 0.68), Vector3(0.08, 0.02, 0.056), Vector3(0.08 + cos(a) * 0.17, 0.02 + sin(a) * 0.13, 0.056), 0.005, 3))
