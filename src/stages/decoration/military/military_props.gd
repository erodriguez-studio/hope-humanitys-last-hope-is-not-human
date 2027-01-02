class_name MilitaryProps
## Stage 06, the military base: trenches, barracks, the runway, the mech hangar and the radome.


static func layers() -> Dictionary:
	return {
		"near": [["sandbags", 2.6], ["ammo", 2.2], ["jeep", 3.4], ["radar", 2.2], ["wire_coil", 2.4], ["barrels", 2.2]],
		"indoor": [["ammo", 2.2], ["bunk", 2.6], ["mech_leg", 2.6], ["console", 1.9], ["crates", 2.4]],
		"wall": [["weapon_rack", 2.8], ["lockers", 2.6], ["war_map", 2.8], ["mech_bay", 5.0], ["vent", 1.7]],
		"hang": ["chain_hook", "cables", "net"],
		"edge": "wire",
		"lamp": "flood_lamp",
	}


const OLIVE := Color(0.25, 0.3, 0.2)
const CANVAS := Color(0.42, 0.38, 0.26)
const GUN := Color(0.11, 0.12, 0.15)


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"sandbags":
			_sandbags(k)
		"ammo":
			_ammo(k)
		"jeep":
			MilitaryVehicleProps.jeep(k)
		"radar":
			MilitaryVehicleProps.radar(k)
		"wire_coil":
			_wire_coil(k)
		"bunk":
			_bunk(k)
		"mech_leg":
			MilitaryMechProps.leg(k)
		"mech_bay":
			MilitaryMechProps.bay(k)
		"weapon_rack":
			_weapon_rack(k)
		"war_map":
			_war_map(k)
		"net":
			_net(k)
		_:
			CommonProps.build(kind, k)


static func _sandbags(k: DressKit) -> void:
	var r := k.random
	k.shadow(2.7, 1.1)
	for level in 4:
		var x := -1.04 + (0.24 if level % 2 == 1 else 0.0) + level * 0.06
		var end := 1.16 - level * 0.1
		while x < end:
			var shade := CANVAS.darkened(r.randf_range(0.0, 0.24))
			k.group(Vector3(x, level * 0.215 + 0.115, r.randf_range(-0.03, 0.05)), Vector3(0, r.randf_range(-0.16, 0.16), r.randf_range(-0.05, 0.05)), func() -> void:
				k.loft(shade, [Vector4(-0.27, 0.06, 0.1, 0), Vector4(-0.22, 0.11, 0.23, 0), Vector4(0.0, 0.125, 0.26, 0), Vector4(0.22, 0.11, 0.23, 0), Vector4(0.27, 0.06, 0.1, 0)],
						Vector3.ZERO, Vector3(0, 0, PI / 2.0), 10)
				k.fine.box(shade.darkened(0.35), Vector3(0.36, 0.01, 0.008), Vector3(0, 0.01, 0.262), Vector3.ZERO, 0.001)
				k.fine.box(shade.darkened(0.45), Vector3(0.012, 0.13, 0.008), Vector3(0.21, 0, 0.245), Vector3.ZERO, 0.001))
			x += 0.5
	# A gun left on its tripod behind the wall.
	var mount := Vector3(0.05, 0.9, -0.08)
	for foot: Vector3 in [Vector3(-0.3, 0.55, -0.15), Vector3(0.35, 0.55, -0.15), Vector3(0.0, 0.55, -0.45)]:
		k.rod(GUN.lightened(0.12), mount, foot, 0.025, 6)
	k.group(Vector3(0.05, 1.04, -0.04), Vector3(0, 0, r.randf_range(0.04, 0.16)), func() -> void:
		k.box(OLIVE.darkened(0.15), Vector3(0.5, 0.17, 0.16), Vector3(-0.08, 0, 0), Vector3.ZERO, 0.035)
		k.cyl(GUN.lightened(0.08), 0.062, 0.52, Vector3(0.42, 0.01, 0), Vector3(0, 0, PI / 2.0), 1.0, 12)
		for hole in 5:
			k.fine.disc(DressKit.DARK, 0.017, 0.012, Vector3(0.24 + hole * 0.085, 0.015, 0.062), 8)
		k.cyl(GUN, 0.028, 0.34, Vector3(0.82, 0.01, 0), Vector3(0, 0, PI / 2.0), 1.0, 8)
		k.cyl(GUN, 0.045, 0.07, Vector3(0.98, 0.01, 0), Vector3(0, 0, PI / 2.0), 1.0, 8)
		k.path(GUN.lightened(0.1), [Vector3(-0.32, 0.0, 0), Vector3(-0.44, -0.07, 0), Vector3(-0.44, -0.2, 0)], 0.028)
		k.box(OLIVE, Vector3(0.22, 0.18, 0.18), Vector3(-0.06, -0.14, 0.14), Vector3.ZERO, 0.025)
		for round_at in 6:
			k.fine.cylinder(MetalParts.BRASS, 0.014, 0.09, Vector3(-0.1 + round_at * 0.03, -0.02 - absf(round_at - 2.5) * 0.008, 0.13), Vector3(0, 0, 0.2), 6))
	k.group(Vector3(-0.72, 0.86, 0.04), Vector3(0, 0, 0.12), func() -> void:
		k.dome(OLIVE.lightened(0.05), 0.17, 0.15, Vector3.ZERO, 14)
		k.cyl(OLIVE.darkened(0.25), 0.19, 0.03, Vector3.ZERO, Vector3.ZERO, 1.0, 14))


static func _ammo(k: DressKit) -> void:
	var r := k.random
	k.shadow(2.3, 1.0)
	# Long cases with their latches and rope handles.
	for index in 4:
		var long := index < 3
		var at := Vector3(-0.3 + r.randf_range(-0.07, 0.07), 0.13 + index * 0.245, r.randf_range(-0.05, 0.05)) if long else Vector3(-0.42, 0.13 + 3 * 0.245, 0.02)
		var wide := 1.36 - index * 0.08 if long else 0.72
		var paint := OLIVE.lightened(r.randf_range(-0.05, 0.12))
		k.group(at, Vector3(0, r.randf_range(-0.09, 0.09), 0), func() -> void:
			k.box(paint, Vector3(wide, 0.23, 0.46), Vector3.ZERO, Vector3.ZERO, 0.03)
			k.fine.box(paint.darkened(0.45), Vector3(wide - 0.02, 0.012, 0.008), Vector3(0, 0.045, 0.232))
			for x: float in [-0.32, 0.32]:
				k.fine.box(MetalParts.STEEL.darkened(0.2), Vector3(0.055, 0.1, 0.02), Vector3(wide * x, 0.045, 0.24), Vector3.ZERO, 0.006)
			for side: float in [-1.0, 1.0]:
				k.path(CANVAS, [Vector3(side * wide * 0.5, 0.03, 0.12), Vector3(side * (wide * 0.5 + 0.055), -0.04, 0.14), Vector3(side * wide * 0.5, -0.06, 0.12)], 0.016)
			k.label(["7.62 MM", "GRENADES", "FLARES", "PULSE CELL"][r.randi_range(0, 3)], Vector3(0, -0.035, 0.236), 0.09, wide * 0.55, Color(0.92, 0.84, 0.5)))
	# Cans beside the stack.
	for index in 2:
		var x := 0.64 + index * 0.3
		k.box(OLIVE.darkened(0.1), Vector3(0.24, 0.34, 0.42), Vector3(x, 0.17, 0.06), Vector3.ZERO, 0.035)
		k.box(OLIVE.lightened(0.1), Vector3(0.26, 0.05, 0.44), Vector3(x, 0.355, 0.06), Vector3.ZERO, 0.015)
		MetalParts.handle(k, GUN.lightened(0.2), Vector3(x, 0.385, 0.08), 0.14, false)
		k.fine.box(DressKit.HAZARD, Vector3(0.14, 0.04, 0.008), Vector3(x, 0.2, 0.276))
	# Spent brass.
	for shell in 14:
		k.fine.cylinder(MetalParts.BRASS.darkened(r.randf_range(0.0, 0.2)), 0.016, 0.08, Vector3(r.randf_range(0.35, 1.1), 0.018, r.randf_range(0.35, 0.6)), Vector3(PI / 2.0, r.randf() * TAU, 0), 6)


static func _wire_coil(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(2.5, 0.9)
	var wire := zone.trim.lightened(0.14)
	var turns := 15
	for index in turns:
		var x := -1.0 + index * 2.0 / (turns - 1)
		var lean := r.randf_range(-0.07, 0.07)
		var points := []
		for step in 15:
			var a := TAU * step / 14.0
			points.append(Vector3(x + sin(a) * (0.13 + lean), 0.43 + cos(a) * 0.4, sin(a) * 0.3))
		for step in 14:
			k.piece.rod(wire.darkened(0.1 if index % 2 == 0 else 0.0), points[step], points[step + 1], 0.01, 4)
			if step % 2 == 0:
				var at: Vector3 = points[step]
				k.fine.rod(wire.lightened(0.2), at + Vector3(-0.035, -0.035, 0.01), at + Vector3(0.035, 0.035, 0.01), 0.007, 3)
				k.fine.rod(wire.lightened(0.2), at + Vector3(0.035, -0.035, 0.01), at + Vector3(-0.035, 0.035, 0.01), 0.007, 3)
	for x: float in [-1.14, 1.14]:
		for lean: float in [-1.0, 1.0]:
			k.box(DressKit.RUST, Vector3(0.09, 1.04, 0.07), Vector3(x, 0.46, 0), Vector3(0, 0, lean * 0.42), 0.012)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(x, 0.46, 0.05)], 0.035)
	MetalParts.warning(k, Vector3(0, 0.52, 0.42), 0.26)


static func _bunk(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim.darkened(0.15)
	k.shadow(2.6, 1.0)
	for x: float in [-1.14, 1.14]:
		for z: float in [-0.32, 0.32]:
			k.cyl(frame, 0.042, 1.95, Vector3(x, 0.975, z), Vector3.ZERO, 1.0, 10)
			k.ball(frame.lightened(0.2), 0.055, Vector3(x, 1.97, z))
		for y: float in [0.45, 1.42, 1.86]:
			k.rod(frame, Vector3(x, y, -0.32), Vector3(x, y, 0.32), 0.026, 6)
	for y: float in [0.44, 1.4]:
		k.box(frame.lightened(0.06), Vector3(2.28, 0.09, 0.7), Vector3(0, y, 0), Vector3.ZERO, 0.02)
		k.box(Color(0.66, 0.66, 0.6), Vector3(2.16, 0.16, 0.64), Vector3(0, y + 0.12, 0), Vector3.ZERO, 0.07)
		# A blanket turned down, one corner hanging.
		var blanket := OLIVE.lightened(r.randf_range(0.0, 0.12))
		k.box(blanket, Vector3(1.42, 0.19, 0.68), Vector3(0.34, y + 0.135, 0.005), Vector3.ZERO, 0.07)
		k.box(blanket.lightened(0.14), Vector3(0.18, 0.21, 0.69), Vector3(-0.32, y + 0.14, 0.006), Vector3.ZERO, 0.05)
		if y > 1.0:
			k.slab(blanket, [Vector2(0.4, y + 0.1), Vector2(1.02, y + 0.1), Vector2(0.9, y - 0.34), Vector2(0.66, y - 0.22)], 0.03, Vector3(0, 0, 0.35))
		k.loft(Color(0.78, 0.78, 0.74), [Vector4(-0.22, 0.04, 0.18, 0), Vector4(-0.14, 0.085, 0.27, 0), Vector4(0.14, 0.085, 0.27, 0), Vector4(0.22, 0.04, 0.18, 0)],
				Vector3(-0.82, y + 0.27, 0), Vector3(0, 0, PI / 2.0), 10)
	# The ladder and what lies under the bed.
	for x: float in [0.72, 1.02]:
		k.rod(frame.lightened(0.2), Vector3(x, 0.02, 0.44), Vector3(x, 1.62, 0.4), 0.022, 6)
	for y: float in [0.3, 0.62, 0.94, 1.26]:
		k.rod(frame.lightened(0.2), Vector3(0.72, y, 0.43), Vector3(1.02, y, 0.43), 0.018, 5)
	k.box(OLIVE.darkened(0.15), Vector3(0.7, 0.28, 0.42), Vector3(-0.56, 0.14, 0.14), Vector3.ZERO, 0.035)
	MetalParts.handle(k, MetalParts.STEEL, Vector3(-0.56, 0.18, 0.36), 0.18, false)
	for side: float in [0.0, 0.2]:
		k.loft(DressKit.DARK.lightened(0.14), [Vector4(0, 0.085, 0.1, 0.02), Vector4(0.07, 0.085, 0.1, 0.02), Vector4(0.11, 0.06, 0.06, -0.02), Vector4(0.3, 0.065, 0.065, -0.02)], Vector3(0.1 + side, 0, 0.3), Vector3.ZERO, 10)


## A rifle standing on its butt, with its magazine and sight.
static func _rifle(k: DressKit, at: Vector3, lean: float) -> void:
	k.group(at, Vector3(0, 0, lean), func() -> void:
		var wood := Color(0.27, 0.19, 0.11)
		k.slab(wood, [Vector2(-0.075, 0), Vector2(0.075, 0), Vector2(0.04, 0.26), Vector2(0.02, 0.34), Vector2(-0.035, 0.34)], 0.06, Vector3.ZERO, Vector3.ZERO, 0.012)
		k.box(GUN, Vector3(0.09, 0.34, 0.07), Vector3(0, 0.5, 0), Vector3.ZERO, 0.016)
		k.slab(GUN.lightened(0.1), [Vector2(0.04, 0.54), Vector2(0.15, 0.5), Vector2(0.17, 0.38), Vector2(0.11, 0.36), Vector2(0.04, 0.42)], 0.045, Vector3.ZERO, Vector3.ZERO, 0.008)
		k.box(wood, Vector3(0.075, 0.24, 0.065), Vector3(0, 0.78, 0), Vector3.ZERO, 0.02)
		k.cyl(GUN, 0.02, 0.36, Vector3(0, 1.06, 0), Vector3.ZERO, 1.0, 8)
		k.fine.box(GUN.lightened(0.16), Vector3(0.035, 0.055, 0.03), Vector3(0.02, 1.19, 0))
		k.fine.box(GUN.lightened(0.2), Vector3(0.05, 0.14, 0.05), Vector3(-0.065, 0.58, 0.01), Vector3.ZERO, 0.012))


static func _weapon_rack(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim
	k.box(frame.darkened(0.3), Vector3(2.66, 1.84, 0.1), Vector3(0, 1.36, -0.08), Vector3.ZERO, 0.025)
	k.box(frame, Vector3(2.74, 0.1, 0.34), Vector3(0, 0.55, 0.08), Vector3.ZERO, 0.02)
	for index in 7:
		var x := -1.08 + index * 0.36
		if r.randf() < 0.24:
			MetalParts.nameplate(k, "OUT", Vector3(x, 1.1, -0.02), Vector2(0.18, 0.09))
			continue
		_rifle(k, Vector3(x, 0.6, 0.08), r.randf_range(-0.03, 0.03))
	for y: float in [0.9, 1.55]:
		k.box(frame.lightened(0.1), Vector3(2.74, 0.07, 0.08), Vector3(0, y, 0.2), Vector3.ZERO, 0.016)
		MetalParts.bolts(k, frame.lightened(0.4), [Vector3(-1.3, y, 0.25), Vector3(1.3, y, 0.25)], 0.028)
	for x: float in [-1.34, 1.34]:
		k.box(frame, Vector3(0.1, 1.9, 0.3), Vector3(x, 1.36, 0.06), Vector3.ZERO, 0.025)
	k.box(frame, Vector3(2.8, 0.09, 0.4), Vector3(0, 2.34, 0.06), Vector3.ZERO, 0.025)
	for index in 4:
		var at := Vector3(-0.95 + index * 0.62, 2.385, 0.08)
		if r.randf() < 0.75:
			k.dome(OLIVE.lightened(r.randf_range(-0.03, 0.1)), 0.19, 0.17, at, 14)
			k.cyl(OLIVE.darkened(0.3), 0.21, 0.03, at, Vector3.ZERO, 1.0, 14)
			k.fine.box(DressKit.HAZARD, Vector3(0.09, 0.03, 0.008), at + Vector3(0, 0.07, 0.185))
	k.label("ARMORY  %d" % r.randi_range(1, 6), Vector3(0, 0.3, 0.02), 0.14, 1.2, Color(0.9, 0.86, 0.66))


static func _war_map(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.box(zone.trim, Vector3(2.74, 1.76, 0.1), Vector3(0, 2.0, 0), Vector3.ZERO, 0.035)
	k.box(Color(0.56, 0.55, 0.42), Vector3(2.52, 1.54, 0.014), Vector3(0, 2.0, 0.058))
	# Land, the river, and the grid over them.
	for land in 6:
		var centre := Vector2(r.randf_range(-0.85, 0.85), r.randf_range(1.55, 2.4))
		var points := PackedVector2Array()
		for corner in 9:
			var a := TAU * corner / 9.0
			var out := Vector2(cos(a), sin(a)) * r.randf_range(0.14, 0.36)
			points.append(centre + Vector2(out.x * 1.2, out.y * 0.75).clamp(Vector2(-0.45, -0.3), Vector2(0.45, 0.3)))
		k.fine.slab(Color(0.4, 0.46, 0.32).darkened(land * 0.03), points, 0.006, Vector3(0, 0, 0.068 + land * 0.001))
	var river := PackedVector3Array()
	for step in 9:
		river.append(Vector3(-1.2 + step * 0.3, 1.75 + sin(step * 1.1) * 0.22 + step * 0.04, 0.078))
	k.fine.path(Color(0.3, 0.48, 0.62), river, 0.022, 4)
	for index in 9:
		k.fine.box(Color(0.3, 0.3, 0.22), Vector3(0.006, 1.52, 0.004), Vector3(-1.12 + index * 0.28, 2.0, 0.08))
	for index in 5:
		k.fine.box(Color(0.3, 0.3, 0.22), Vector3(2.5, 0.006, 0.004), Vector3(0, 1.42 + index * 0.29, 0.081))
	# Pins, their flags and the lines of advance.
	var held: Array[Vector3] = []
	for pin in 9:
		var at := Vector3(r.randf_range(-1.05, 1.05), r.randf_range(1.45, 2.45), 0.09)
		var enemy := pin < 6
		var color := Color(0.76, 0.16, 0.12) if enemy else Color(0.16, 0.45, 0.76)
		k.disc(color, 0.04, at, 0.03)
		if pin % 2 == 0:
			k.fine.rod(DressKit.DARK, at, at + Vector3(0.015, 0.14, 0.02), 0.006, 4)
			k.fine.slab(color, PackedVector2Array([Vector2(0.015, 0.14), Vector2(0.13, 0.11), Vector2(0.015, 0.075)]), 0.006, at + Vector3(0, 0, 0.022))
		if enemy:
			held.append(at)
	for index in 4:
		var from := held[index]
		var to := Vector3(0.15, 1.85, 0.085)
		for dash in 6:
			var a := from.lerp(to, dash / 6.0)
			k.fine.rod(Color(0.68, 0.12, 0.1), a, from.lerp(to, (dash + 0.55) / 6.0), 0.008, 3)
	k.ring(Color(0.16, 0.45, 0.76), Vector3(0.15, 1.85, 0.09), 0.16, 0.014, 18)
	k.box(Color(0.82, 0.8, 0.7), Vector3(1.4, 0.17, 0.02), Vector3(0, 2.66, 0.075))
	k.label("SECTOR COMMAND", Vector3(0, 2.66, 0.09), 0.13, 1.3, Color(0.1, 0.12, 0.08))
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 2.0, 0.066), Vector2(2.66, 1.68), 0.04, 0.026)
	k.box(zone.trim.darkened(0.2), Vector3(2.8, 0.09, 0.24), Vector3(0, 1.08, 0.04), Vector3.ZERO, 0.02)
	for x: float in [-0.9, 0.9]:
		k.glow(zone.light, Vector3(0.6, 0.03, 0.06), Vector3(x, 2.94, 0.14), 1.3)
		k.box(zone.trim, Vector3(0.68, 0.08, 0.16), Vector3(x, 2.99, 0.1), Vector3.ZERO, 0.02)


static func _net(k: DressKit) -> void:
	var r := k.random
	for x: float in [-1.8, 1.8]:
		MetalParts.chain(k, MetalParts.STEEL.darkened(0.25), Vector3(x, 0.14, 0), 0.48, 0.12)
		k.box(MetalParts.STEEL.darkened(0.35), Vector3(0.14, 0.1, 0.18), Vector3(x, -0.36, 0), Vector3.ZERO, 0.025)
	for strand in 6:
		var points := []
		for step in 9:
			var t := step / 8.0
			points.append(Vector3(-1.8 + t * 3.6, -0.38 - sin(t * PI) * (0.12 + strand * 0.11), 0.0))
		k.hose(OLIVE.darkened(0.25), points, 0.009, 3)
	for column in 17:
		var t := (column + 0.5) / 17.0
		k.fine.rod(OLIVE.darkened(0.25), Vector3(-1.8 + t * 3.6, -0.38 - sin(t * PI) * 0.12, 0), Vector3(-1.8 + t * 3.6 + 0.08, -0.38 - sin(t * PI) * 0.67, 0), 0.007, 3)
	# Strips of cloth knotted through.
	for patch in 74:
		var t := r.randf()
		var at := Vector3(-1.8 + t * 3.6, -0.4 - sin(t * PI) * r.randf_range(0.12, 0.74), r.randf_range(0.0, 0.07))
		var shade: Color = [OLIVE, OLIVE.lightened(0.16), Color(0.32, 0.27, 0.16), OLIVE.darkened(0.2)][r.randi_range(0, 3)]
		k.slab(shade, [Vector2(-0.1, 0.02), Vector2(-0.02, 0.065), Vector2(0.1, 0.01), Vector2(0.03, -0.075), Vector2(-0.05, -0.04)], 0.012, at, Vector3(0, r.randf_range(-0.3, 0.3), r.randf() * TAU), 0.003)
