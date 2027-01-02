class_name NetworkConduitProps
## What carries the network: the map of nodes on the wall, the coolant risers and the trunks overhead.


static func node_wall(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim.lightened(0.1)
	var board := zone.base.darkened(0.3)
	var trace := zone.base.lightened(0.28)
	k.box(frame, Vector3(3.3, 3.05, 0.1), Vector3(0, 1.8, -0.12), Vector3.ZERO, 0.04)
	k.fine.box(board, Vector3(3.04, 2.79, 0.02), Vector3(0, 1.8, -0.06))
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 1.8, -0.05), Vector2(3.3, 3.05), 0.07, 0.035)
	var nodes: Array[Vector3] = []
	for index in 9:
		nodes.append(Vector3(-1.05 + (index % 3) * 1.05 + r.randf_range(-0.2, 0.2), 0.82 + (index / 3) * 0.82 + r.randf_range(-0.14, 0.14), 0.0))
	# Traces with square turns, some carrying a pulse.
	for index in 9:
		var links: Array[int] = []
		if index % 3 < 2:
			links.append(index + 1)
		if index < 6 and r.randf() < 0.65:
			links.append(index + 3)
		for other in links:
			var from := nodes[index]
			var to := nodes[other]
			var middle := (from.x + to.x) / 2.0 if other == index + 1 else from.x
			var bends := [from, Vector3(middle, from.y, 0), Vector3(middle, to.y, 0), to] if other == index + 1 else \
					[from, Vector3(from.x, (from.y + to.y) / 2.0, 0), Vector3(to.x, (from.y + to.y) / 2.0, 0), to]
			for step in 3:
				k.piece.rod(trace, bends[step] + Vector3(0, 0, -0.02), bends[step + 1] + Vector3(0, 0, -0.02), 0.024, 5)
			if r.randf() < 0.6:
				var at: Vector3 = (bends[1] as Vector3).lerp(bends[2], r.randf())
				k.fine.glow(NetworkProps.COOLANT, Vector3(0.07, 0.07, 0.012), at + Vector3(0, 0, 0.02), Vector3(0, 0, PI / 4.0), 1.3)
	for at in nodes:
		var live := r.randf()
		var color := NetworkProps.VIOLET if live < 0.6 else (NetworkProps.COOLANT if live < 0.85 else Color(1.0, 0.25, 0.2))
		k.piece.cylinder(frame, 0.19, 0.11, at, Vector3(PI / 2.0, 0, 0), 6)
		k.piece.cylinder(DressKit.DARK.lightened(0.04), 0.125, 0.03, at + Vector3(0, 0, 0.065), Vector3(PI / 2.0, 0, 0), 6)
		k.fine.glow(color, Vector3(0.1, 0.1, 0.01), at + Vector3(0, 0, 0.09), Vector3(0, 0, PI / 4.0), r.randf_range(0.8, 1.4))
	for mark in 14:
		var at := Vector3(r.randf_range(-1.4, 1.4), r.randf_range(0.5, 3.0), -0.045)
		k.fine.box(trace.darkened(0.2), Vector3(r.randf_range(0.08, 0.24), 0.018, 0.006), at)
	MetalParts.nameplate(k, "SECTOR %s-%02d" % [["A", "B", "C", "D"][r.randi_range(0, 3)], r.randi_range(1, 32)], Vector3(0, 3.22, -0.04), Vector2(0.9, 0.15))
	for x: float in [-1.0, 1.0]:
		k.hose(DressKit.DARK.lightened(0.05), [Vector3(x, 0.3, -0.05), Vector3(x * 1.2, 0.14, 0.1), Vector3(x * 1.5, 0.04, 0.3)], 0.055)


static func coolant_pipes(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var pipe := zone.trim.lightened(0.2)
	var collar := zone.base.lightened(0.04)
	for y: float in [0.9, 3.4]:
		k.box(zone.trim.darkened(0.35), Vector3(3.3, 0.14, 0.1), Vector3(0, y, -0.22), Vector3.ZERO, 0.02)
	for index in 3:
		var x := -1.1 + index * 1.1
		k.cyl(pipe, 0.21, 4.2, Vector3(x, 2.1, 0.02), Vector3.ZERO, 1.0, 16)
		for y: float in [0.2, 1.45, 2.85, 3.95]:
			MetalParts.flange(k, collar, Vector3(x, y, 0.02), 0.21, true)
		# A lagged sleeve, strapped.
		k.cyl(zone.trim.darkened(0.15), 0.26, 0.72, Vector3(x, 2.15, 0.02), Vector3.ZERO, 1.0, 16)
		for y: float in [1.9, 2.4]:
			k.cyl(MetalParts.STEEL, 0.268, 0.045, Vector3(x, y, 0.02), Vector3.ZERO, 1.0, 16)
		k.fine.glow(NetworkProps.COOLANT, Vector3(0.05, 0.36, 0.012), Vector3(x, 2.15, 0.285), Vector3.ZERO, 1.0)
		for patch in 6:
			var z := 0.02 + 0.215
			k.fine.box(Color(0.86, 0.94, 1.0), Vector3(r.randf_range(0.04, 0.12), r.randf_range(0.02, 0.05), 0.008), Vector3(x + r.randf_range(-0.07, 0.07), r.randf_range(0.28, 0.5), z), Vector3(0, 0, r.randf_range(-0.4, 0.4)), 0.004)
	# The manifold that joins them, with a wheel on each branch.
	k.cyl(collar, 0.11, 3.0, Vector3(0, 0.76, 0.34), Vector3(0, 0, PI / 2.0))
	for x: float in [-1.5, 1.5]:
		k.ball(collar.darkened(0.1), 0.13, Vector3(x, 0.76, 0.34))
	for index in 2:
		var x := -0.55 + index * 1.1
		MetalParts.valve_wheel(k, NetworkProps.COOLANT.darkened(0.35), Vector3(x, 0.76, 0.5), 0.16)
	MetalParts.gauge(k, Vector3(0.0, 1.06, 0.36), 0.13, r.randf())
	k.rod(collar, Vector3(0, 0.76, 0.34), Vector3(0, 0.96, 0.34), 0.03)
	k.vapor(Vector3(r.randf_range(-1.1, 1.1), 0.5, 0.45), Color(0.75, 0.9, 1.0, 0.18), 0.4, 0.45, 7)


## A bundle of cables overhead, sleeved and hung at intervals.
static func trunk(k: DressKit) -> void:
	bundle(k, NetworkProps.VIOLET, k.zone.trim.lightened(0.08))


static func bundle(k: DressKit, light: Color, steel: Color) -> void:
	var r := k.random
	var sag := r.randf_range(0.35, 0.95)
	var run := func(t: float) -> Vector3: return Vector3(-2.6 + t * 5.2, 0.15 - sin(t * PI) * sag, 0.0)
	for index in 5:
		var shift := Vector3(0, [0.1, 0.03, -0.05, -0.02, -0.11][index], -0.16 + index * 0.08)
		var points := []
		for step in 7:
			var t := step / 6.0
			points.append(run.call(t) + shift + Vector3(0, sin(t * 9.0 + index * 2.0) * 0.025, 0))
		var color: Color = [DressKit.DARK.lightened(0.06), DressKit.DARK.lightened(0.02), steel.darkened(0.5), DressKit.DARK.lightened(0.1), light.darkened(0.6)][index]
		k.hose(color, points, [0.085, 0.07, 0.06, 0.05, 0.035][index], 4)
	for t: float in [0.18, 0.5, 0.82]:
		var at: Vector3 = run.call(t)
		var slope := atan(-cos(t * PI) * sag * PI / 5.2)
		k.group(at, Vector3(0, 0, slope), func() -> void:
			k.box(steel, Vector3(0.17, 0.36, 0.46), Vector3.ZERO, Vector3.ZERO, 0.06)
			MetalParts.bolts(k, MetalParts.STEEL, [Vector3(0, 0.11, 0.24), Vector3(0, -0.11, 0.24)], 0.026)
			k.fine.glow(light, Vector3(0.045, 0.1, 0.01), Vector3(0, 0, 0.236), Vector3.ZERO, 1.3))
		k.rod(steel.darkened(0.3), at + Vector3(0, 0.18, 0), Vector3(at.x, 0.62, 0), 0.02)
		k.box(steel.darkened(0.3), Vector3(0.22, 0.05, 0.22), Vector3(at.x, 0.62, 0))
