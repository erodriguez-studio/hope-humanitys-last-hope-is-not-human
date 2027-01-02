class_name CommsProps
## Stage 01, the communications district: dishes, masts and the switching rooms under the tower.


static func layers() -> Dictionary:
	return {
		"near": [["dish", 2.4], ["broken_mast", 2.6], ["generator", 2.4], ["cabinet", 1.4], ["cable_reel", 1.6], ["rubble", 2.8], ["barrels", 2.2]],
		"indoor": [["console", 1.9], ["cabinet", 1.4], ["switch_rack", 1.4], ["crates", 2.4], ["cable_reel", 1.6]],
		"wall": [["switchboard", 2.8], ["screen", 2.4], ["panel_box", 1.8], ["switch_row", 2.8], ["pipes", 3.6]],
		"hang": ["cables", "cables", "pipe_hang"],
		"edge": "chain",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"dish":
			_dish(k)
		"broken_mast":
			_broken_mast(k)
		"generator":
			_generator(k)
		"switch_rack":
			k.shadow(1.4, 0.8)
			k.rack(Vector3(0, 0, 0), 1.1, 2.1)
		"switch_row":
			for index in 3:
				k.rack(Vector3(-0.85 + index * 0.85, 0, -0.1), 0.8, 2.6)
			k.box(k.zone.trim.darkened(0.3), Vector3(2.7, 0.09, 0.24), Vector3(0, 2.74, -0.1))
			for index in 3:
				k.hose(ServerParts.LEAD[index], [Vector3(-0.85 + index * 0.6, 2.62, 0.2), Vector3(-0.6 + index * 0.6, 2.88, 0.1), Vector3(-0.3 + index * 0.6, 2.64, 0.2)], 0.022)
		"switchboard":
			_switchboard(k)
		_:
			CommonProps.build(kind, k)


static func _dish(k: DressKit) -> void:
	dish_foot(k)
	dish_head(k)


static func dish_foot(k: DressKit) -> void:
	var zone := k.zone
	var steel := zone.trim.lightened(0.05)
	k.shadow(2.1, 1.1)
	k.box(zone.base, Vector3(1.1, 0.2, 0.9), Vector3(0, 0.1, 0), Vector3.ZERO, 0.035)
	MetalParts.bolts(k, MetalParts.STEEL, [Vector3(-0.42, 0.1, 0.47), Vector3(0.42, 0.1, 0.47)], 0.035)
	k.cyl(steel, 0.14, 0.85, Vector3(0, 0.62, 0), Vector3.ZERO, 0.8)
	for side: float in [-1.0, 1.0]:
		k.slab(steel.darkened(0.2), [Vector2(side * 0.12, 0.2), Vector2(side * 0.42, 0.2), Vector2(side * 0.12, 0.62)], 0.06, Vector3.ZERO)
	k.cyl(steel.darkened(0.15), 0.24, 0.12, Vector3(0, 1.08, 0))


## The bowl and its feed, which turn round the axis of the foot. `turning` keeps its lead off the floor.
static func dish_head(k: DressKit, turning := false) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.05)
	# Turned aside and up, so the bowl reads as hollow.
	var way := -1.0 if r.randf() < 0.5 else 1.0
	var centre := Vector3(0, 1.62, 0.14)
	var turn := Vector3(PI / 2.0 - 0.42, way * r.randf_range(0.6, 0.85), 0)
	var aim := Basis.from_euler(turn)
	var facing := aim * Vector3.UP
	var yaw := Basis.from_euler(Vector3(0, turn.y, 0))
	for side: float in [-1.0, 1.0]:
		k.path(steel.darkened(0.25), [Vector3(0, 1.12, 0), yaw * Vector3(side * 0.5, -0.36, -0.16) + centre, yaw * Vector3(side * 0.5, 0.0, -0.2) + centre], 0.055)
		k.disc(MetalParts.STEEL, 0.075, yaw * Vector3(side * 0.5, 0, -0.2) + centre, 0.09)
	k.bowl(steel.lightened(0.22), 1.0, 0.3, centre - facing * 0.14, turn)
	var rim := centre - facing * 0.14 + facing * 0.3
	for index in 22:
		var a := TAU * index / 22.0
		var b := TAU * (index + 1) / 22.0
		k.piece.rod(steel.lightened(0.3), rim + aim * Vector3(sin(a), 0, cos(a)) * 1.0, rim + aim * Vector3(sin(b), 0, cos(b)) * 1.0, 0.032, 5)
	# Seams of the petals.
	for index in 6:
		var a := TAU * index / 6.0 + 0.3
		var out := Vector3(sin(a), 0, cos(a))
		var from := centre - facing * 0.12 + aim * out * 0.14
		var mid := centre - facing * 0.04 + aim * out * 0.6
		var to := rim + aim * out * 0.96
		k.fine.path(steel.darkened(0.1), PackedVector3Array([from, mid, to]), 0.01, 4)
	var feed := centre + facing * 0.78
	for index in 3:
		var a := TAU * index / 3.0 + 1.0
		k.rod(steel.darkened(0.25), rim + aim * Vector3(sin(a), 0, cos(a)) * 0.96, feed, 0.022, 5)
	k.cyl(zone.accent.darkened(0.2), 0.1, 0.2, feed, turn, 0.6)
	k.ball(zone.accent, 0.065, feed + facing * 0.12)
	var lead := [feed + Vector3(0, -0.1, -0.1), centre + Vector3(way * 0.4, -0.7, 0.1)]
	lead.append_array([Vector3(0.0, 0.95, 0.15)] if turning else [Vector3(0.1, 0.5, 0.18), Vector3(0.5, 0.03, 0.5)])
	k.hose(DressKit.DARK, lead, 0.022)


static func _broken_mast(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.08)
	var brace := steel.darkened(0.25)
	k.shadow(2.6, 1.2)
	var feet := [Vector3(-0.52, 0.16, 0.2), Vector3(0.52, 0.16, 0.2), Vector3(0.0, 0.16, -0.42)]
	var tops := [Vector3(-0.3, 2.15, 0.1), Vector3(0.3, 1.78, 0.1), Vector3(0.0, 1.92, -0.24)]
	for index in 3:
		var foot: Vector3 = feet[index]
		k.box(zone.base, Vector3(0.34, 0.18, 0.34), Vector3(foot.x, 0.09, foot.z), Vector3.ZERO, 0.03)
		MetalParts.bolts(k, MetalParts.STEEL, [foot + Vector3(-0.1, 0.0, 0.19), foot + Vector3(0.1, 0.0, 0.19)], 0.024)
		k.rod(steel, foot, tops[index], 0.045, 8)
	# Bracing, face by face.
	for face: Array in [[0, 1], [1, 2], [2, 0]]:
		for level in 4:
			var low := level * 0.22
			var high := low + 0.22
			var a: Vector3 = (feet[face[0]] as Vector3).lerp(tops[face[0]], low)
			var b: Vector3 = (feet[face[1]] as Vector3).lerp(tops[face[1]], low)
			var c: Vector3 = (feet[face[0]] as Vector3).lerp(tops[face[0]], high)
			var d: Vector3 = (feet[face[1]] as Vector3).lerp(tops[face[1]], high)
			k.rod(brace, a, d if level % 2 == 0 else b, 0.02, 4)
			k.rod(brace, c, d, 0.018, 4)
			if level % 2 == 1:
				k.rod(brace, b, c, 0.02, 4)
	# Torn ends, and the top that folded over.
	for index in 3:
		var top: Vector3 = tops[index]
		k.rod(DressKit.RUST, top, top + Vector3(r.randf_range(-0.1, 0.1), r.randf_range(0.08, 0.18), 0), 0.028, 4)
	k.path(steel, [Vector3(0.3, 1.78, 0.1), Vector3(0.92, 1.7, 0.2), Vector3(1.32, 0.62, 0.3)], 0.045)
	k.path(steel, [Vector3(0.14, 1.9, -0.1), Vector3(0.78, 1.88, 0.0), Vector3(1.16, 0.78, 0.1)], 0.04)
	for step in 3:
		var t := 0.2 + step * 0.3
		k.rod(brace, Vector3(0.92, 1.7, 0.2).lerp(Vector3(1.32, 0.62, 0.3), t), Vector3(0.78, 1.88, 0.0).lerp(Vector3(1.16, 0.78, 0.1), t), 0.018, 4)
	# Its antennas, still bolted on.
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 0.56, 1.32 + side * 0.18, 0.22)
		k.rod(brace, Vector3(side * 0.34, at.y, 0.15), at, 0.028, 6)
		k.group(at + Vector3(0, 0, 0.05), Vector3(0, side * 0.45, side * -0.06), func() -> void:
			k.box(Color(0.72, 0.74, 0.76), Vector3(0.17, 0.82, 0.09), Vector3.ZERO, Vector3.ZERO, 0.035)
			k.fine.box(Color(0.5, 0.52, 0.56), Vector3(0.012, 0.74, 0.012), Vector3(0, 0, 0.05))
			for y: float in [-0.3, 0.3]:
				k.box(brace, Vector3(0.2, 0.06, 0.12), Vector3(0, y, -0.03)))
	k.group(Vector3(1.35, 0.42, 0.42), Vector3(0.25, -0.45, 0.3), func() -> void:
		k.disc(steel.lightened(0.25), 0.34, Vector3.ZERO, 0.22)
		k.disc(Color(0.74, 0.76, 0.78), 0.29, Vector3(0, 0, 0.12), 0.03)
		k.ring(steel.darkened(0.2), Vector3(0, 0, 0.14), 0.31, 0.022, 18)
		k.label("HS-1", Vector3(0, 0, 0.145), 0.13, 0.36, Color(0.2, 0.22, 0.28)))
	k.hose(DressKit.DARK, [Vector3(-0.3, 2.12, 0.15), Vector3(-0.72, 1.3, 0.3), Vector3(-0.62, 0.4, 0.4), Vector3(-1.05, 0.03, 0.45)], 0.025)
	k.hose(DressKit.DARK.lightened(0.08), [Vector3(0.0, 1.9, 0.05), Vector3(0.4, 1.1, 0.35), Vector3(0.2, 0.3, 0.45), Vector3(0.55, 0.03, 0.55)], 0.018)
	k.sparks(Vector3(0.95, 1.7, 0.25), Color(0.6, 0.85, 1.0))
	k.beacon(Vector3(-0.3, 2.3, 0.1), Color(1.0, 0.2, 0.15))


static func _generator(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := zone.accent.darkened(0.48)
	var iron := zone.trim.darkened(0.3)
	k.shadow(2.6, 1.2)
	# Skid with its fork slots.
	k.box(iron, Vector3(2.35, 0.2, 0.9), Vector3(0, 0.12, 0), Vector3.ZERO, 0.035)
	for x: float in [-0.6, 0.6]:
		k.fine.box(DressKit.DARK, Vector3(0.36, 0.09, 0.012), Vector3(x, 0.11, 0.458))
	k.hazard(Vector3(0, 0.12, 0.465), 0.5, 0.11)
	# Radiator and its fan.
	k.box(paint.darkened(0.12), Vector3(0.52, 0.94, 0.74), Vector3(-0.86, 0.69, 0), Vector3.ZERO, 0.06)
	MetalParts.fan(k, iron.lightened(0.2), Vector3(-0.86, 0.68, 0.39), 0.22)
	k.cyl(MetalParts.STEEL, 0.06, 0.08, Vector3(-0.95, 1.2, 0), Vector3.ZERO, 1.0, 10)
	# The engine: block, heads and the pipes that gather into the muffler.
	k.box(iron.lightened(0.08), Vector3(0.86, 0.46, 0.58), Vector3(-0.12, 0.46, 0), Vector3.ZERO, 0.05)
	for index in 4:
		var x := -0.45 + index * 0.22
		k.box(paint, Vector3(0.18, 0.2, 0.46), Vector3(x, 0.79, 0), Vector3.ZERO, 0.04)
		k.fine.cylinder(MetalParts.STEEL, 0.035, 0.05, Vector3(x, 0.91, 0.08), Vector3.ZERO, 8)
		k.path(DressKit.RUST.darkened(0.1), [Vector3(x, 0.76, 0.24), Vector3(x + 0.02, 0.66, 0.34), Vector3(x + 0.08, 0.6, 0.34)], 0.035)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(x, 0.45, 0.3)], 0.024)
	k.rod(DressKit.RUST, Vector3(-0.4, 0.6, 0.34), Vector3(0.36, 0.6, 0.34), 0.055, 10)
	k.path(DressKit.RUST, [Vector3(0.36, 0.6, 0.34), Vector3(0.4, 1.02, 0.1), Vector3(0.0, 1.08, -0.12)], 0.05)
	k.piece.rust = 0.4
	k.cyl(iron, 0.14, 0.7, Vector3(-0.2, 1.1, -0.16), Vector3(0, 0, PI / 2.0))
	k.rod(iron, Vector3(-0.45, 1.12, -0.16), Vector3(-0.45, 1.62, -0.16), 0.055, 10)
	k.piece.rust = 0.0
	k.box(iron.darkened(0.2), Vector3(0.17, 0.035, 0.15), Vector3(-0.42, 1.65, -0.16), Vector3(0, 0, 0.35))
	# Alternator with its cooling ribs.
	k.cyl(zone.base.lightened(0.14), 0.3, 0.52, Vector3(0.57, 0.56, 0), Vector3(0, 0, PI / 2.0), 1.0, 18)
	for rib in 6:
		k.cyl(zone.base.lightened(0.04), 0.33, 0.028, Vector3(0.37 + rib * 0.08, 0.56, 0), Vector3(0, 0, PI / 2.0), 1.0, 18)
	k.box(iron, Vector3(0.24, 0.14, 0.34), Vector3(0.57, 0.88, 0), Vector3.ZERO, 0.035)
	# Control box.
	k.box(paint.lightened(0.08), Vector3(0.36, 0.74, 0.5), Vector3(1.03, 0.63, 0.04), Vector3.ZERO, 0.045)
	MetalParts.gauge(k, Vector3(0.95, 0.85, 0.31), 0.072, r.randf())
	MetalParts.gauge(k, Vector3(1.12, 0.85, 0.31), 0.072, r.randf_range(0.0, 0.4))
	for index in 3:
		var color: Color = [Color(0.35, 0.95, 0.45), DressKit.HAZARD, Color(1.0, 0.25, 0.18)][index]
		k.fine.disc(color if index == 1 else color.darkened(0.5), 0.026, 0.03, Vector3(0.94 + index * 0.09, 0.67, 0.3), 8)
	k.disc(Color(0.72, 0.12, 0.1), 0.07, Vector3(1.03, 0.47, 0.32), 0.09)
	k.hose(DressKit.DARK, [Vector3(1.15, 0.34, 0.2), Vector3(1.3, 0.05, 0.35), Vector3(1.0, 0.04, 0.55), Vector3(0.45, 0.03, 0.6)], 0.035)
	k.glow(zone.light, Vector3(0.05, 0.04, 0.01), Vector3(1.03, 0.97, 0.3), 1.4)


static func _switchboard(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var casing := zone.trim
	k.box(casing, Vector3(2.8, 2.2, 0.22), Vector3(0, 1.5, -0.02), Vector3.ZERO, 0.05)
	for x: float in [-0.66, 0.66]:
		MetalParts.panel(k, zone.base.lightened(0.04), Vector2(1.22, 1.14), Vector3(x, 1.86, 0.12))
		# Rows of jacks, each with its lamp.
		for row in 4:
			k.fine.box(Color(0.78, 0.76, 0.66), Vector3(1.06, 0.045, 0.006), Vector3(x, 2.3 - row * 0.27, 0.13))
			for col in 7:
				var at := Vector3(x - 0.48 + col * 0.16, 2.2 - row * 0.27, 0.13)
				k.fine.disc(MetalParts.BRASS, 0.034, 0.016, at, 10)
				k.fine.disc(DressKit.DARK, 0.017, 0.012, at + Vector3(0, 0, 0.012), 8)
				if r.randf() < 0.16:
					k.fine.glow(zone.accent if r.randf() < 0.6 else zone.light, Vector3(0.028, 0.028, 0.008), at + Vector3(0, 0.072, 0.008), Vector3.ZERO, 1.4)
	var cords: Array[Color] = [Color(0.6, 0.14, 0.12), DressKit.HAZARD.darkened(0.15), Color(0.12, 0.3, 0.55), DressKit.DARK.lightened(0.1)]
	for patch in 7:
		var from := Vector3(r.randf_range(-1.1, 1.1), 2.2 - r.randi_range(0, 3) * 0.27, 0.17)
		var to := Vector3(clampf(from.x + r.randf_range(-0.9, 0.9), -1.1, 1.1), 2.2 - r.randi_range(0, 3) * 0.27, 0.17)
		var low := (from + to) / 2.0 + Vector3(0, -r.randf_range(0.3, 0.6), 0.14)
		k.hose(cords[patch % 4], [from, from.lerp(low, 0.5) + Vector3(0, -0.12, 0.05), low, to.lerp(low, 0.5) + Vector3(0, -0.12, 0.05), to], 0.017)
		for end: Vector3 in [from, to]:
			k.fine.cylinder(MetalParts.BRASS, 0.026, 0.08, end, Vector3(PI / 2.0, 0, 0), 8)
	# The operator's shelf with its keys.
	k.box(casing.lightened(0.1), Vector3(2.9, 0.09, 0.52), Vector3(0, 0.98, 0.18), Vector3.ZERO, 0.025)
	k.box(casing.darkened(0.15), Vector3(2.6, 0.16, 0.34), Vector3(0, 1.1, 0.12), Vector3.ZERO, 0.03)
	for key in 16:
		var x := -1.17 + key * 0.156
		k.fine.rod(MetalParts.STEEL.lightened(0.2), Vector3(x, 1.11, 0.3), Vector3(x, 1.11 + (0.06 if r.randf() < 0.5 else -0.04), 0.37), 0.012, 5)
		k.fine.disc(DressKit.DARK, 0.022, 0.012, Vector3(x, 1.11, 0.292), 8)
	for x: float in [-1.2, 0.0, 1.2]:
		k.box(casing.darkened(0.3), Vector3(0.12, 0.92, 0.3), Vector3(x, 0.48, 0.02), Vector3.ZERO, 0.02)
	MetalParts.louvres(k, casing.lightened(0.08), Vector3(-0.6, 0.55, 0.11), Vector2(0.9, 0.44), 0.08)
	MetalParts.louvres(k, casing.lightened(0.08), Vector3(0.6, 0.55, 0.11), Vector2(0.9, 0.44), 0.08)
	# A headset left on its hook.
	var hook := Vector3(1.24, 1.5, 0.2)
	k.ring(DressKit.DARK.lightened(0.12), hook, 0.13, 0.02, 16)
	for side: float in [-1.0, 1.0]:
		k.disc(DressKit.DARK.lightened(0.16), 0.065, hook + Vector3(side * 0.13, -0.06, 0.03), 0.09)
	k.hose(DressKit.DARK, [hook + Vector3(0.13, -0.1, 0.05), hook + Vector3(0.05, -0.4, 0.12), hook + Vector3(-0.1, -0.42, 0.14)], 0.012)
	k.box(casing.darkened(0.2), Vector3(1.5, 0.22, 0.12), Vector3(0, 2.72, 0.02), Vector3.ZERO, 0.03)
	k.label("HELION  EXCHANGE  04", Vector3(0, 2.72, 0.09), 0.14, 1.36, Color(0.9, 0.86, 0.72))
