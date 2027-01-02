class_name MachineWall
## A dead plant built across the way: fans, grilles, readouts, breakers and the pipes that fed them.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var bays := Blockade.bays(width, 2.6)
	var shift := r.randi_range(0, 4)
	var low := 0.44
	var high := height - 0.72
	for index in bays.size():
		var bay := bays[index]
		var mid := bay.x + bay.y / 2.0
		var shade := zone.trim if index % 2 == 0 else zone.trim.lerp(zone.base, 0.5)
		kit.box(shade, Vector3(bay.y - 0.06, height - 0.16, 0.26), Vector3(mid, (height - 0.16) / 2.0, front - 0.23), Vector3.ZERO, 0.035)
		# A tall thin bay carries two fittings, one over the other.
		var tiers := 2 if height > bay.y * 1.8 else 1
		var tall := (high - low - 0.18 * (tiers - 1)) / tiers
		for tier in tiers:
			var from := low + tier * (tall + 0.18)
			_fitting(kit, mid, bay.y, Vector2(from, from + tall), (index + shift + tier * 2) % 5, shade)
	# The frame between bays.
	for index in bays.size() + 1:
		var x := clampf(width * index / bays.size(), 0.09, width - 0.09)
		kit.box(zone.trim.darkened(0.22), Vector3(0.18, height - 0.16, 0.2), Vector3(x, (height - 0.16) / 2.0, front - 0.1), Vector3.ZERO, 0.025)
		for y: float in [0.62, height * 0.5, height - 0.9]:
			MetalParts.bolts(kit, MetalParts.STEEL, [Vector3(x, y, front + 0.01)], 0.04)
	# Mains along the top and the striped kick plate below.
	for run in 2:
		var y := height - 0.3 - run * 0.25
		var radius := 0.1 - run * 0.025
		kit.cyl(zone.base.lightened(0.26 - run * 0.1), radius, width - 0.1, Vector3(width / 2.0, y, front - 0.03), Vector3(0, 0, PI / 2.0))
		var x := 1.1 + run * 0.8
		while x < width - 0.5:
			MetalParts.flange(kit, zone.trim.lightened(0.06), Vector3(x, y, front - 0.03), radius)
			x += 2.6
	kit.hazard(Vector3(width / 2.0, 0.22, front - 0.04), width - 0.16, 0.34)
	for index in int(width / 5.0):
		var x := 1.6 + index * 5.0 + r.randf_range(-0.5, 0.5)
		kit.hose(DressKit.DARK.lightened(0.06), [Vector3(x, height - 0.62, front - 0.08), Vector3(x + 0.5, height * 0.5, front - 0.01), Vector3(x + 0.3, 0.9, front - 0.02), Vector3(x + 0.9, 0.42, front - 0.06)], 0.045)


## One panel of the plant, between the heights in `span_y`.
static func _fitting(kit: DressKit, mid: float, wide: float, span_y: Vector2, kind: int, shade: Color) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var low := span_y.x
	var high := span_y.y
	var centre := (low + high) / 2.0
	MetalParts.panel(kit, shade.lightened(0.1), Vector2(wide - 0.36, high - low), Vector3(mid, centre, front - 0.07))
	var face := front - 0.05
	var span := wide - 0.66
	match kind:
		0:
			var radius := minf(span, high - low - 0.3) * 0.46
			kit.disc(shade.darkened(0.2), radius + 0.13, Vector3(mid, centre, face - 0.03))
			MetalParts.fan(kit, shade.lightened(0.16), Vector3(mid, centre, face - 0.02), radius)
		1:
			MetalParts.louvres(kit, shade.lightened(0.24), Vector3(mid, centre - 0.35, face), Vector2(span, high - low - 1.2), 0.16)
			for dial in 2:
				MetalParts.gauge(kit, Vector3(mid - 0.34 + dial * 0.68, high - 0.42, face), 0.2, r.randf())
		2:
			ScreenParts.screen(kit, Vector3(mid, high - 0.66, face + 0.03), Vector2(span, 0.94), ["code", "bars", "wave", "alert", "off"][r.randi_range(0, 4)], zone.light, shade.darkened(0.3))
			for button in 8:
				var at := Vector3(mid - span / 2.0 + 0.14 + (button % 4) * (span - 0.28) / 3.0, low + 0.72 - (button / 4) * 0.24, face)
				kit.disc(shade.darkened(0.3), 0.075, at, 0.05)
				kit.fine.glow(zone.accent if r.randf() < 0.3 else zone.light.darkened(r.randf_range(0.1, 0.6)), Vector3(0.06, 0.06, 0.012), at + Vector3(0, 0, 0.032), Vector3.ZERO, 1.1)
			MetalParts.handle(kit, MetalParts.STEEL, Vector3(mid, low + 0.22, face - 0.02), span * 0.6, false)
		3:
			for pipe in 3:
				var x := mid + (pipe - 1) * span * 0.34
				var radius := 0.09 + 0.035 * ((pipe + kind) % 2)
				kit.cyl(zone.base.lightened(0.24), radius, high - low - 0.1, Vector3(x, centre, face))
				for y: float in [low + 0.3, high - 0.3]:
					MetalParts.flange(kit, shade.darkened(0.2), Vector3(x, y, face), radius, true)
			MetalParts.valve_wheel(kit, zone.accent, Vector3(mid, centre, face + 0.15), 0.3)
		_:
			for row in 3:
				var y := high - 0.45 - row * 0.5
				kit.fine.box(DressKit.DARK, Vector3(span, 0.36, 0.014), Vector3(mid, y, face - 0.01))
				var x := mid - span / 2.0 + 0.1
				while x < mid + span / 2.0 - 0.05:
					var up := r.randf() < 0.75
					kit.fine.box(shade.lightened(0.32), Vector3(0.085, 0.25, 0.04), Vector3(x, y, face + 0.01), Vector3.ZERO, 0.01)
					kit.fine.box(zone.accent if not up else DressKit.DARK.lightened(0.2), Vector3(0.05, 0.08, 0.03), Vector3(x, y + (0.06 if up else -0.06), face + 0.045), Vector3.ZERO, 0.006)
					x += 0.17
			MetalParts.warning(kit, Vector3(mid - span * 0.24, low + 0.34, face), 0.36)
			MetalParts.nameplate(kit, "MCC-%02d" % r.randi_range(1, 40), Vector3(mid + span * 0.2, low + 0.3, face), Vector2(minf(0.8, span * 0.45), 0.2))
