class_name BulkheadWall
## The security partition that came down: sealed doors, vent banks and the panels that drove them.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var front := Blockade.FRONT
	var bays := Blockade.bays(width, 3.8)
	var head := height - 0.62
	var steel := zone.trim
	for index in bays.size():
		var bay := bays[index]
		var mid := bay.x + bay.y / 2.0
		var span := bay.y - 0.34
		kit.box(steel.darkened(0.25), Vector3(bay.y, height - 0.16, 0.24), Vector3(mid, (height - 0.16) / 2.0, front - 0.24), Vector3.ZERO, 0.02)
		match index % 4:
			1:
				_vents(kit, mid, span, head)
			3:
				_controls(kit, mid, span, head)
			_:
				_door(kit, mid, span, head)
		kit.box(steel.lightened(0.04), Vector3(bay.y - 0.3, 0.44, 0.2), Vector3(mid, head + 0.24, front - 0.12), Vector3.ZERO, 0.035)
		MetalParts.louvres(kit, steel.lightened(0.2), Vector3(mid - span * 0.22, head + 0.24, front - 0.015), Vector2(span * 0.34, 0.26), 0.065)
		kit.cyl(zone.base.lightened(0.22), 0.065, span * 0.42, Vector3(mid + span * 0.23, head + 0.3, front - 0.02), Vector3(0, 0, PI / 2.0))
		kit.cyl(zone.accent.darkened(0.3), 0.045, span * 0.42, Vector3(mid + span * 0.23, head + 0.14, front - 0.02), Vector3(0, 0, PI / 2.0))
	# The pillars the doors run in.
	for index in bays.size() + 1:
		var x := clampf(width * index / bays.size(), 0.17, width - 0.17)
		kit.box(steel.lightened(0.1), Vector3(0.34, height - 0.14, 0.26), Vector3(x, (height - 0.14) / 2.0, front - 0.12), Vector3.ZERO, 0.045)
		kit.fine.box(DressKit.DARK, Vector3(0.09, height * 0.46, 0.012), Vector3(x, height * 0.46, front + 0.012))
		kit.fine.glow(zone.light, Vector3(0.036, height * 0.42, 0.008), Vector3(x, height * 0.46, front + 0.022), Vector3.ZERO, 1.0)
		for y: float in [0.3, height * 0.76]:
			MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(x - 0.08, y, front + 0.012), Vector3(x + 0.08, y, front + 0.012)], 0.038)
		if index % 2 == 1:
			kit.beacon(Vector3(x, height - 0.42, front + 0.06), Color(1.0, 0.16, 0.16))


static func _door(kit: DressKit, mid: float, span: float, head: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var leaf := zone.base.lightened(0.14)
	var half := span / 2.0
	for side: float in [-1.0, 1.0]:
		var x := mid + side * (half / 2.0 + 0.01)
		kit.box(leaf.darkened(0.06 if side > 0.0 else 0.0), Vector3(half - 0.04, head - 0.04, 0.12), Vector3(x, head / 2.0, front - 0.11), Vector3.ZERO, 0.03)
		for y: float in [head * 0.3, head * 0.74]:
			kit.box(leaf.lightened(0.1), Vector3(half - 0.24, 0.1, 0.05), Vector3(x, y, front - 0.035), Vector3.ZERO, 0.014)
		kit.rod(leaf.darkened(0.2), Vector3(mid + side * 0.14, head * 0.34, front - 0.035), Vector3(mid + side * (half - 0.14), head * 0.7, front - 0.035), 0.05, 6)
		MetalParts.corners(kit, MetalParts.STEEL, Vector3(x, head / 2.0, front - 0.045), Vector2(half - 0.04, head - 0.1), 0.1, 0.028)
	kit.fine.box(DressKit.DARK, Vector3(0.05, head - 0.06, 0.02), Vector3(mid, head / 2.0, front - 0.045))
	kit.disc(leaf.darkened(0.28), 0.34, Vector3(mid, head * 0.5, front - 0.01), 0.07)
	MetalParts.valve_wheel(kit, DressKit.HAZARD.darkened(0.15), Vector3(mid, head * 0.5, front + 0.04), 0.26, 6)
	for side: float in [-1.0, 1.0]:
		var glass := Vector3(mid + side * half * 0.5, head * 0.87, front - 0.04)
		if head > 2.6:
			kit.disc(MetalParts.STEEL, 0.19, glass, 0.06)
			kit.fine.glow(zone.light.darkened(0.55), Vector3(0.2, 0.2, 0.012), glass + Vector3(0, 0, 0.035), Vector3(0, 0, PI / 4.0), 1.0)
			kit.ring(MetalParts.STEEL.lightened(0.15), glass + Vector3(0, 0, 0.042), 0.15, 0.028, 14)
	# Lettered plates under the braces.
	var plate := Vector2(minf(half - 0.34, 1.1), 0.32)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(mid + side * half * 0.5, head * 0.18, front - 0.03)
		kit.fine.box(DressKit.DARK, Vector3(plate.x, plate.y, 0.02), at)
		kit.label("BLOCK %d" % r.randi_range(1, 9) if side < 0.0 else "SEALED", at + Vector3(0, 0, 0.016), 0.22, plate.x - 0.1,
				Color(0.93, 0.88, 0.76) if side < 0.0 else Color(0.95, 0.5, 0.36))
	kit.hazard(Vector3(mid, 0.24, front - 0.03), span - 0.08, 0.3)


static func _vents(kit: DressKit, mid: float, span: float, head: float) -> void:
	var zone := kit.zone
	var front := Blockade.FRONT
	var plate := zone.base.lightened(0.06)
	MetalParts.panel(kit, plate, Vector2(span, head - 0.12), Vector3(mid, head / 2.0, front - 0.08))
	var radius := minf(span * 0.24, head * 0.26)
	for side: float in [-1.0, 1.0]:
		var x := mid + side * span * 0.25
		kit.disc(plate.darkened(0.25), radius + 0.11, Vector3(x, head * 0.68, front - 0.07))
		MetalParts.fan(kit, zone.trim.lightened(0.14), Vector3(x, head * 0.68, front - 0.05), radius)
		MetalParts.louvres(kit, plate.lightened(0.2), Vector3(x, head * 0.24, front - 0.05), Vector2(span * 0.38, head * 0.3), 0.11)
	MetalParts.warning(kit, Vector3(mid, head * 0.42, front - 0.05), 0.34)


static func _controls(kit: DressKit, mid: float, span: float, head: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var plate := zone.base.lightened(0.02)
	MetalParts.panel(kit, plate, Vector2(span, head - 0.12), Vector3(mid, head / 2.0, front - 0.08))
	ScreenParts.screen(kit, Vector3(mid - span * 0.14, head * 0.66, front - 0.02), Vector2(span * 0.56, minf(1.1, head * 0.36)), ["alert", "map", "code", "feed"][r.randi_range(0, 3)], zone.light, zone.trim.darkened(0.2))
	for key in 12:
		var at := Vector3(mid - span * 0.3 + (key % 4) * span * 0.11, head * 0.34 - (key / 4) * 0.17, front - 0.04)
		kit.fine.box(MetalParts.STEEL.darkened(0.15), Vector3(span * 0.075, 0.1, 0.035), at, Vector3.ZERO, 0.012)
	for led in 4:
		kit.fine.glow(Color(1.0, 0.2, 0.16) if led < 3 else zone.light, Vector3(0.09, 0.05, 0.012), Vector3(mid - span * 0.3 + led * 0.17, head * 0.44, front - 0.045), Vector3.ZERO, 1.2)
	for pipe in 2:
		var x := mid + span * 0.26 + pipe * 0.26
		kit.cyl(zone.trim.lightened(0.18), 0.075, head - 0.2, Vector3(x, head / 2.0, front - 0.03))
		for y: float in [head * 0.26, head * 0.72]:
			MetalParts.flange(kit, zone.trim.darkened(0.1), Vector3(x, y, front - 0.03), 0.075, true)
	kit.hazard(Vector3(mid, 0.24, front - 0.03), span - 0.08, 0.3)
