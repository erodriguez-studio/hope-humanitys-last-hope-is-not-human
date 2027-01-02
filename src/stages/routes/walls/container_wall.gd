class_name ContainerWall
## Shipping containers stacked across the way, some showing their doors, one left open.

const CODES: Array[String] = ["HLNU 447102 6", "HSDU 030971 2", "HLNU 882415 0", "GTMU 551903 4"]


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var rows := maxi(1, roundi(height / 2.2))
	var tall := (height - 0.12) / rows
	var paints: Array[Color] = [zone.accent.darkened(0.42), zone.trim.lightened(0.04), zone.base.lightened(0.16), Color(0.24, 0.33, 0.33), Color(0.4, 0.24, 0.17)]
	var index := r.randi_range(0, 4)
	for row in rows:
		var x := 0.0
		var first := true
		while x < width - 0.05:
			var wide := r.randf_range(3.6, 5.2)
			if first and row % 2 == 1:
				wide = r.randf_range(1.8, 2.8)
			if width - x - wide < 2.2:
				wide = width - x
			first = false
			index += r.randi_range(1, 2)
			var roll := r.randf()
			_container(kit, x, row * tall, wide, tall, paints[index % paints.size()], 1 if roll < 0.34 else (2 if roll < 0.46 and row == 0 else 0))
			x += wide


## One box from (x, y): `face` 0 is its corrugated side, 1 shows the doors, 2 stands open.
static func _container(kit: DressKit, x: float, y: float, wide: float, tall: float, paint: Color, face: int) -> void:
	var r := kit.random
	var front := Blockade.FRONT
	var mid := x + wide / 2.0
	var middle := y + tall / 2.0
	kit.piece.rust = r.randf_range(0.08, 0.3)
	kit.box(paint, Vector3(wide - 0.05, tall - 0.04, 0.3), Vector3(mid, middle, front - 0.23), Vector3.ZERO, 0.02)
	# Rails, posts and the iron corners they are lifted by.
	var frame := paint.darkened(0.32)
	for edge: float in [y + 0.09, y + tall - 0.09]:
		kit.box(frame, Vector3(wide - 0.05, 0.14, 0.12), Vector3(mid, edge, front - 0.07), Vector3.ZERO, 0.014)
	for edge: float in [x + 0.1, x + wide - 0.1]:
		kit.box(frame, Vector3(0.15, tall - 0.06, 0.12), Vector3(edge, middle, front - 0.07), Vector3.ZERO, 0.014)
		for end: float in [y + 0.11, y + tall - 0.11]:
			kit.box(frame.darkened(0.25), Vector3(0.21, 0.19, 0.08), Vector3(edge, end, front - 0.02), Vector3.ZERO, 0.02)
			kit.fine.box(DressKit.DARK, Vector3(0.08, 0.055, 0.01), Vector3(edge, end, front + 0.022), Vector3.ZERO, 0.02)
	kit.piece.rust = 0.0
	var inner := Vector2(x + 0.2, x + wide - 0.2)
	var doors := minf(2.2, wide - 0.5)
	var split := inner.y if face == 0 else inner.y - doors
	# Corrugation over what is not doors.
	var at := inner.x + 0.12
	while at < split - 0.08:
		kit.box(paint.darkened(0.2), Vector3(0.14, tall - 0.34, 0.06), Vector3(at, middle, front - 0.07), Vector3.ZERO, 0.016)
		kit.fine.box(paint.lightened(0.1), Vector3(0.022, tall - 0.4, 0.008), Vector3(at - 0.055, middle, front - 0.036))
		at += 0.34
	if face == 1:
		for leaf in 2:
			var left := split + leaf * doors / 2.0
			kit.box(paint.lightened(0.06), Vector3(doors / 2.0 - 0.04, tall - 0.34, 0.06), Vector3(left + doors / 4.0, middle, front - 0.07), Vector3.ZERO, 0.016)
			for bar: float in [0.3, 0.72]:
				var bx := left + doors / 2.0 * bar
				kit.rod(MetalParts.STEEL, Vector3(bx, y + 0.14, front - 0.015), Vector3(bx, y + tall - 0.14, front - 0.015), 0.025, 6)
				for keeper: float in [0.24, 0.76]:
					kit.fine.box(frame, Vector3(0.1, 0.07, 0.02), Vector3(bx, y + tall * keeper, front - 0.02))
				kit.fine.rod(MetalParts.STEEL.darkened(0.2), Vector3(bx, y + tall * 0.42, front + 0.005), Vector3(bx + (0.2 if leaf == 0 else -0.2), y + tall * 0.4, front + 0.015), 0.022, 5)
		kit.fine.box(DressKit.DARK, Vector3(0.022, tall - 0.34, 0.01), Vector3(split + doors / 2.0, middle, front - 0.035))
	elif face == 2:
		var hole := Vector2(split + doors / 2.0, y + 0.18)
		var high := tall - 0.4
		kit.fine.box(DressKit.DARK, Vector3(doors - 0.1, high, 0.02), Vector3(hole.x, hole.y + high / 2.0, front - 0.075))
		for pile: Vector2 in [Vector2(-0.6, 0.0), Vector2(0.06, 0.0), Vector2(-0.3, 0.52)]:
			if pile.x + 0.62 < doors / 2.0 and pile.y + 0.5 < high:
				CargoParts.carton(kit, Vector3(hole.x + pile.x + 0.25, hole.y + pile.y, front - 0.11), Vector3(0.6, 0.5, 0.18))
		# The shutter, rolled half down.
		var drop := r.randf_range(0.24, 0.5)
		for slat in int(drop / 0.09) + 1:
			kit.box(paint.lightened(0.12), Vector3(doors - 0.1, 0.085, 0.07), Vector3(hole.x, hole.y + high - 0.045 - slat * 0.09, front - 0.045), Vector3.ZERO, 0.012)
	# The stencilled plate.
	if split - inner.x > 1.6:
		var plate := Vector3(inner.x + (split - inner.x) * r.randf_range(0.32, 0.6), y + tall * 0.66, front - 0.015)
		kit.fine.box(paint.darkened(0.45), Vector3(1.36, 0.46, 0.02), plate)
		kit.label(CODES[r.randi() % CODES.size()], plate + Vector3(0, 0.08, 0.016), 0.17, 1.2, Color(0.92, 0.9, 0.84))
		kit.label("MAX 30.4 t", plate + Vector3(0, -0.12, 0.016), 0.11, 0.9, Color(0.92, 0.9, 0.84, 0.8))
