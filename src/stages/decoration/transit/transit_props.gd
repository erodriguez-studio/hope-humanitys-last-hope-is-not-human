class_name TransitProps
## Stage 04, the transportation hub: the avenue, the station, the trains and the broken viaduct.


static func layers() -> Dictionary:
	return {
		"near": [["car", 3.2], ["bus_stop", 3.0], ["bench", 2.4], ["luggage", 2.0], ["signal", 1.2], ["kiosk", 1.8], ["rubble", 2.8]],
		"indoor": [["bench", 2.4], ["luggage", 2.0], ["kiosk", 1.8], ["turnstiles", 2.6], ["rubble", 2.8]],
		"wall": [["timetable", 2.8], ["train_car", 6.4], ["ad", 2.0], ["pipes", 3.6], ["station_clock", 1.4]],
		"hang": ["cables", "station_sign", "cables"],
		"edge": "rail",
		"lamp": "post_lamp",
	}


const GLASS := Color(0.07, 0.11, 0.16)
const GLINT := Color(0.42, 0.52, 0.62)


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"car":
			TransitVehicleProps.car(k)
		"train_car":
			TransitVehicleProps.train_car(k)
		"bus_stop":
			_bus_stop(k)
		"luggage":
			_luggage(k)
		"signal":
			_signal(k)
		"kiosk":
			_kiosk(k)
		"turnstiles":
			_turnstiles(k)
		"timetable":
			_timetable(k)
		"ad":
			_ad(k)
		"station_clock":
			_station_clock(k)
		"station_sign":
			_station_sign(k)
		_:
			CommonProps.build(kind, k)


static func _bus_stop(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.05)
	k.shadow(3.2, 1.1)
	for x: float in [-1.34, 1.34]:
		k.box(steel, Vector3(0.09, 2.42, 0.09), Vector3(x, 1.21, -0.32), Vector3.ZERO, 0.02)
		k.box(zone.base, Vector3(0.22, 0.07, 0.3), Vector3(x, 0.035, -0.32))
		k.rod(steel.darkened(0.2), Vector3(x, 1.95, -0.3), Vector3(x, 2.4, 0.28), 0.03, 6)
	# The roof, curved over.
	k.slab(steel.darkened(0.15), [Vector2(-1.56, 2.4), Vector2(-1.5, 2.52), Vector2(-0.6, 2.62), Vector2(0.6, 2.62), Vector2(1.5, 2.52), Vector2(1.56, 2.4)], 1.05, Vector3.ZERO, Vector3.ZERO, 0.02)
	k.box(zone.accent.darkened(0.3), Vector3(3.08, 0.12, 1.08), Vector3(0, 2.38, 0), Vector3.ZERO, 0.02)
	k.label("LINE %d  ·  %s" % [r.randi_range(2, 9), ["NORTHGATE", "RIVERSIDE", "HELION SQ."][r.randi_range(0, 2)]], Vector3(-0.3, 2.385, 0.55), 0.095, 2.0, Color(0.96, 0.96, 0.92))
	# Glazed back wall, one pane gone.
	for index in 3:
		var x := -0.88 + index * 0.88
		var broken := index == 1 and r.randf() < 0.6
		if broken:
			for shard: Array in [[Vector2(-0.4, 0.45), Vector2(-0.4, 1.3), Vector2(-0.12, 0.45)], [Vector2(0.4, 1.95), Vector2(-0.05, 1.95), Vector2(0.4, 1.25)], [Vector2(0.4, 0.45), Vector2(0.1, 0.45), Vector2(0.4, 0.95)]]:
				k.slab(GLASS.lightened(0.14), shard, 0.02, Vector3(x, 0, -0.34))
		else:
			k.box(GLASS.lightened(0.08), Vector3(0.82, 1.5, 0.03), Vector3(x, 1.2, -0.35))
			k.fine.box(GLINT, Vector3(0.025, 0.7, 0.008), Vector3(x - 0.16, 1.5, -0.33), Vector3(0, 0, -0.55))
			k.fine.box(GLINT, Vector3(0.015, 0.36, 0.008), Vector3(x - 0.04, 1.42, -0.33), Vector3(0, 0, -0.55))
	for x: float in [-1.32, -0.44, 0.44, 1.32]:
		k.box(steel, Vector3(0.055, 1.62, 0.055), Vector3(x, 1.2, -0.33), Vector3.ZERO, 0.012)
	for y: float in [0.42, 1.98]:
		k.box(steel, Vector3(2.7, 0.065, 0.065), Vector3(0, y, -0.33), Vector3.ZERO, 0.012)
	# Route map in its lit frame, and the slatted seat.
	ScreenParts.screen(k, Vector3(0.88, 1.3, -0.25), Vector2(0.74, 1.04), "map", zone.light, steel.darkened(0.25))
	for slat in 3:
		k.box(CommonGroundProps.WOOD.lightened(0.04), Vector3(1.5, 0.055, 0.1), Vector3(-0.5, 0.56, -0.2 + slat * 0.125), Vector3.ZERO, 0.012)
	for x: float in [-1.1, 0.1]:
		k.path(steel.darkened(0.25), [Vector3(x, 0.02, -0.04), Vector3(x, 0.52, -0.02), Vector3(x, 0.5, -0.32)], 0.032)
	CargoParts.suitcase(k, Vector3(0.36, 0, 0.3), Vector3(0.42, 0.34, 0.22), Color(0.3, 0.14, 0.12), -0.08)
	k.glow(zone.accent, Vector3(3.0, 0.045, 0.02), Vector3(0, 2.3, 0.53), 0.9)


static func _luggage(k: DressKit) -> void:
	var r := k.random
	var shades := [Color(0.36, 0.14, 0.12), Color(0.16, 0.27, 0.37), Color(0.4, 0.3, 0.16), Color(0.22, 0.3, 0.22), Color(0.2, 0.2, 0.24)]
	var first := r.randi_range(0, 4)
	k.shadow(2.3, 1.0)
	CargoParts.suitcase(k, Vector3(-0.66, 0, -0.04), Vector3(0.72, 0.5, 0.3), shades[first])
	CargoParts.suitcase(k, Vector3(0.06, 0, -0.1), Vector3(0.58, 0.78, 0.28), shades[(first + 1) % 5])
	CargoParts.suitcase(k, Vector3(-0.62, 0.5, -0.02), Vector3(0.55, 0.3, 0.3), shades[(first + 2) % 5], 0.1)
	CargoParts.suitcase(k, Vector3(0.62, 0, 0.14), Vector3(0.5, 0.34, 0.34), shades[(first + 3) % 5], -0.14)
	# A case burst open, and what it held.
	var lid: Color = shades[(first + 4) % 5]
	k.box(lid, Vector3(0.62, 0.11, 0.42), Vector3(1.02, 0.055, 0.36), Vector3(0, 0.3, 0), 0.04)
	k.box(lid.darkened(0.2), Vector3(0.62, 0.42, 0.07), Vector3(1.06, 0.3, 0.14), Vector3(-0.3, 0.3, 0), 0.03)
	for cloth in 3:
		k.box([Color(0.7, 0.68, 0.62), Color(0.5, 0.2, 0.24), Color(0.25, 0.35, 0.5)][cloth], Vector3(0.24, 0.06, 0.22), Vector3(0.9 + cloth * 0.14, 0.13 + cloth * 0.012, 0.36 + cloth * 0.02), Vector3(0, r.randf_range(-0.6, 0.6), r.randf_range(-0.1, 0.1)), 0.025)
	# A child's ball that rolled out.
	k.ball(Color(0.72, 0.2, 0.14), 0.12, Vector3(-0.1, 0.12, 0.45))
	k.ring(Color(0.9, 0.86, 0.6), Vector3(-0.1, 0.12, 0.56), 0.06, 0.014, 12)


static func _signal(k: DressKit) -> void:
	var zone := k.zone
	var steel := zone.trim.darkened(0.18)
	var casing := DressKit.DARK.lightened(0.09)
	k.shadow(0.9, 0.8)
	k.cyl(zone.base, 0.22, 0.12, Vector3(0, 0.06, 0))
	k.cyl(steel, 0.1, 0.5, Vector3(0, 0.37, 0))
	k.cyl(steel, 0.072, 2.7, Vector3(0, 1.97, 0))
	for y: float in [0.62, 1.9]:
		k.cyl(DressKit.HAZARD.darkened(0.12), 0.082, 0.22, Vector3(0, y, 0))
	k.box(casing, Vector3(0.44, 1.14, 0.3), Vector3(0, 3.18, 0.04), Vector3.ZERO, 0.07)
	for index in 3:
		var y := 3.52 - index * 0.34
		k.disc(DressKit.DARK, 0.135, Vector3(0, y, 0.2), 0.04)
		k.disc([Color(0.45, 0.1, 0.08), Color(0.42, 0.3, 0.06), Color(0.08, 0.28, 0.14)][index], 0.1, Vector3(0, y, 0.225), 0.02)
		# The hood over the lens.
		k.slab(casing.lightened(0.05), [Vector2(-0.17, 0.02), Vector2(-0.12, 0.15), Vector2(0.12, 0.15), Vector2(0.17, 0.02), Vector2(0.11, 0.1), Vector2(-0.11, 0.1)], 0.22, Vector3(0, y, 0.27), Vector3.ZERO, 0.008)
	k.beacon(Vector3(0, 3.52, 0.24), Color(1.0, 0.18, 0.14))
	k.box(casing, Vector3(0.24, 0.34, 0.14), Vector3(0, 1.28, 0.11), Vector3.ZERO, 0.035)
	k.disc(MetalParts.STEEL, 0.05, Vector3(0, 1.22, 0.19), 0.04)
	k.fine.glow(Color(1.0, 0.7, 0.2), Vector3(0.11, 0.04, 0.008), Vector3(0, 1.37, 0.185), Vector3.ZERO, 1.1)
	k.hose(DressKit.DARK, [Vector3(0.04, 2.7, 0.08), Vector3(0.16, 2.2, 0.1), Vector3(0.05, 1.7, 0.08)], 0.018)


static func _kiosk(k: DressKit) -> void:
	var zone := k.zone
	var shell := zone.trim
	k.shadow(1.8, 1.0)
	k.box(zone.base, Vector3(1.44, 0.1, 0.84), Vector3(0, 0.05, 0), Vector3.ZERO, 0.025)
	k.box(shell, Vector3(1.3, 1.78, 0.68), Vector3(0, 0.99, 0), Vector3.ZERO, 0.1)
	k.slab(zone.accent.darkened(0.3), [Vector2(-0.76, 1.88), Vector2(-0.72, 2.12), Vector2(-0.5, 2.24), Vector2(0.5, 2.24), Vector2(0.72, 2.12), Vector2(0.76, 1.88)], 0.84, Vector3.ZERO, Vector3.ZERO, 0.03)
	k.glow(zone.light, Vector3(1.3, 0.04, 0.04), Vector3(0, 1.87, 0.42), 1.2)
	k.label("TICKETS", Vector3(0, 2.05, 0.43), 0.18, 1.1, Color(0.95, 0.96, 0.98))
	ScreenParts.screen(k, Vector3(-0.14, 1.46, 0.36), Vector2(0.82, 0.58), "alert" if k.random.randf() < 0.4 else "map", zone.light, DressKit.DARK.lightened(0.14))
	# Keys, card slot and coin tray.
	k.box(shell.darkened(0.25), Vector3(1.1, 0.34, 0.1), Vector3(0, 0.92, 0.34), Vector3(-0.35, 0, 0), 0.025)
	for row in 3:
		for col in 3:
			k.fine.box(MetalParts.STEEL.lightened(0.15), Vector3(0.07, 0.055, 0.03), Vector3(-0.34 + col * 0.1, 1.0 - row * 0.08, 0.415 - row * 0.027), Vector3(-0.35, 0, 0), 0.01)
	k.fine.box(DressKit.DARK, Vector3(0.26, 0.035, 0.03), Vector3(0.2, 0.99, 0.42), Vector3(-0.35, 0, 0))
	k.fine.glow(Color(0.3, 0.95, 0.55), Vector3(0.04, 0.02, 0.008), Vector3(0.38, 0.99, 0.43), Vector3.ZERO, 1.3)
	k.box(DressKit.DARK, Vector3(0.44, 0.16, 0.08), Vector3(0.18, 0.55, 0.33), Vector3.ZERO, 0.02)
	k.box(shell.lightened(0.14), Vector3(0.48, 0.05, 0.14), Vector3(0.18, 0.46, 0.36), Vector3.ZERO, 0.015)
	MetalParts.louvres(k, shell.lightened(0.08), Vector3(-0.3, 0.42, 0.345), Vector2(0.42, 0.34), 0.07)
	MetalParts.nameplate(k, "OUT OF SERVICE", Vector3(0.36, 1.46, 0.365), Vector2(0.3, 0.14))


static func _turnstiles(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.14)
	k.shadow(2.9, 1.0)
	for index in 4:
		var x := -1.08 + index * 0.72
		k.box(zone.base.darkened(0.2), Vector3(0.3, 0.07, 0.82), Vector3(x, 0.035, 0))
		k.box(steel, Vector3(0.24, 0.86, 0.74), Vector3(x, 0.5, 0), Vector3.ZERO, 0.07)
		k.box(steel.darkened(0.25), Vector3(0.28, 0.11, 0.8), Vector3(x, 0.98, 0), Vector3.ZERO, 0.04)
		var open := r.randf() < 0.25
		var light := Color(0.35, 0.95, 0.5) if open else Color(1.0, 0.22, 0.18)
		k.fine.box(DressKit.DARK, Vector3(0.14, 0.14, 0.012), Vector3(x, 0.76, 0.376))
		if open:
			k.fine.glow(light, Vector3(0.09, 0.03, 0.008), Vector3(x + 0.02, 0.77, 0.386), Vector3(0, 0, 0.6), 1.3)
			k.fine.glow(light, Vector3(0.05, 0.03, 0.008), Vector3(x - 0.028, 0.745, 0.386), Vector3(0, 0, -0.7), 1.3)
		else:
			for way: float in [-0.75, 0.75]:
				k.fine.glow(light, Vector3(0.11, 0.028, 0.008), Vector3(x, 0.76, 0.386), Vector3(0, 0, way), 1.3)
		k.fine.box(MetalParts.STEEL, Vector3(0.12, 0.05, 0.012), Vector3(x, 0.58, 0.378))
		MetalParts.louvres(k, steel.lightened(0.08), Vector3(x, 0.26, 0.375), Vector2(0.14, 0.2), 0.05)
		# The three-armed rotor between cabinets.
		if index < 3:
			var hub := Vector3(x + 0.19, 0.74, 0.14)
			k.cyl(steel.darkened(0.2), 0.07, 0.14, hub, Vector3(0, 0, PI / 2.0))
			for arm in 3:
				var a := TAU * arm / 3.0 + r.randf()
				k.rod(MetalParts.STEEL.lightened(0.25), hub, hub + Vector3(0.3, sin(a) * 0.24, cos(a) * 0.24), 0.026, 8)


static func _timetable(k: DressKit) -> void:
	var zone := k.zone
	var casing := zone.trim.darkened(0.2)
	for x: float in [-1.0, 1.0]:
		k.box(casing.darkened(0.3), Vector3(0.1, 0.62, 0.1), Vector3(x, 3.26, -0.06))
		k.box(casing.lightened(0.1), Vector3(0.3, 0.07, 0.2), Vector3(x, 3.56, -0.06))
	k.box(casing, Vector3(2.86, 1.86, 0.18), Vector3(0, 2.15, 0), Vector3.ZERO, 0.05)
	k.box(DressKit.DARK, Vector3(2.62, 1.62, 0.02), Vector3(0, 2.15, 0.09))
	k.fine.box(casing.lightened(0.2), Vector3(2.62, 0.02, 0.012), Vector3(0, 2.57, 0.105))
	k.label("DEPARTURES", Vector3(-0.3, 2.76, 0.11), 0.2, 1.6, Color(1.0, 0.74, 0.3))
	k.label("%02d:%02d" % [k.random.randi_range(1, 23), k.random.randi_range(0, 59)], Vector3(0.96, 2.76, 0.11), 0.17, 0.55, Color(0.86, 0.9, 0.95))
	var towns := ["SHELTER 2", "SHELTER 7", "NORTH GATE", "RIVER LINE", "HARBOR"]
	for line in 5:
		var y := 2.42 - line * 0.23
		# Split flaps: every row is a strip of tiles.
		for tile in 22:
			k.fine.box(Color(0.06, 0.065, 0.085), Vector3(0.1, 0.18, 0.006), Vector3(-1.19 + tile * 0.113, y, 0.104))
		k.label(towns[line], Vector3(-0.56, y, 0.113), 0.13, 1.2, Color(0.95, 0.93, 0.84))
		k.label("CANCELLED", Vector3(0.66, y, 0.113), 0.13, 1.0, Color(1.0, 0.42, 0.24))
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 2.15, 0.11), Vector2(2.86, 1.86), 0.06, 0.028)


static func _ad(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var variant := r.randi_range(0, 2)
	var paint: Color = [Color(0.66, 0.6, 0.44), Color(0.2, 0.42, 0.52), Color(0.56, 0.26, 0.22)][variant]
	k.box(zone.trim, Vector3(1.7, 2.34, 0.12), Vector3(0, 1.8, -0.02), Vector3.ZERO, 0.04)
	k.box(paint, Vector3(1.46, 2.1, 0.02), Vector3(0, 1.8, 0.045))
	k.disc(paint.lightened(0.3), 0.55, Vector3(-0.04, 2.1, 0.06), 0.008)
	k.disc(paint.lightened(0.5), 0.38, Vector3(-0.04, 2.1, 0.07), 0.008)
	# The product, smiling.
	k.group(Vector3(-0.04, 0.99, 0.09), Vector3.ZERO, func() -> void:
		FigureParts.android(k, Vector3.ZERO, false, "", 0.82, Color(0.93, 0.93, 0.9)))
	k.box(paint.darkened(0.45), Vector3(1.46, 0.4, 0.02), Vector3(0, 0.95, 0.27))
	k.label(["ALWAYS AT YOUR SIDE", "THE NEW HELPER", "RIDE HOME SAFE"][variant], Vector3(0, 1.02, 0.29), 0.14, 1.34, Color(0.98, 0.97, 0.92))
	k.label("HELION  ROBOTICS", Vector3(0, 0.85, 0.29), 0.085, 1.0, paint.lightened(0.55))
	# A corner torn away and words sprayed over it.
	k.slab(zone.base.darkened(0.1), [Vector2(0.24, 2.86), Vector2(0.74, 2.86), Vector2(0.74, 2.2), Vector2(0.6, 2.42), Vector2(0.52, 2.36)], 0.012, Vector3(0, 0, 0.3))
	if r.randf() < 0.65:
		k.label(["LIARS", "THEY HEAR US", "RUN"][r.randi_range(0, 2)], Vector3(0.05, 1.5, 0.32), 0.27, 1.3, Color(0.95, 0.2, 0.14))
	for x: float in [-0.5, 0.5]:
		k.rod(zone.trim.darkened(0.2), Vector3(x, 2.96, 0.0), Vector3(x, 3.1, 0.3), 0.02, 5)
		k.box(zone.trim, Vector3(0.26, 0.08, 0.14), Vector3(x, 3.1, 0.34), Vector3(0.4, 0, 0), 0.025)
		k.glow(zone.light, Vector3(0.2, 0.02, 0.09), Vector3(x, 3.055, 0.35), 1.3)


static func _station_clock(k: DressKit) -> void:
	var zone := k.zone
	var casing := zone.trim.darkened(0.05)
	k.box(casing.darkened(0.25), Vector3(0.16, 0.34, 0.1), Vector3(0, 3.66, -0.1))
	k.path(casing.darkened(0.15), [Vector3(0, 3.62, -0.05), Vector3(0.02, 3.66, 0.08), Vector3(0, 3.5, 0.05)], 0.045)
	k.disc(casing, 0.66, Vector3(0, 2.9, -0.02), 0.2)
	k.ring(casing.lightened(0.2), Vector3(0, 2.9, 0.09), 0.61, 0.045, 30)
	k.disc(Color(0.86, 0.87, 0.82), 0.56, Vector3(0, 2.9, 0.075), 0.03)
	for mark in 60:
		var a := TAU * mark / 60.0
		var major := mark % 5 == 0
		k.fine.box(DressKit.DARK, Vector3(0.028 if major else 0.009, 0.09 if major else 0.04, 0.008), Vector3(sin(a) * (0.47 if major else 0.495), 2.9 + cos(a) * (0.47 if major else 0.495), 0.095), Vector3(0, 0, -a), 0.001)
	for number: Array in [["12", 0.0, 0.34], ["3", 0.34, 0.0], ["6", 0.0, -0.34], ["9", -0.34, 0.0]]:
		k.label(number[0], Vector3(number[1], 2.9 + number[2], 0.096), 0.13, 0.2, DressKit.DARK)
	# Stopped at the same minute as every other.
	k.fine.box(DressKit.DARK, Vector3(0.042, 0.28, 0.012), Vector3(-0.1, 2.985, 0.11), Vector3(0, 0, 0.88))
	k.fine.box(DressKit.DARK, Vector3(0.028, 0.42, 0.012), Vector3(0.03, 2.71, 0.122), Vector3(0, 0, 0.14))
	k.fine.disc(Color(0.72, 0.14, 0.1), 0.035, 0.02, Vector3(0, 2.9, 0.135), 10)
	k.fine.box(Color(0.95, 0.97, 1.0), Vector3(0.24, 0.016, 0.006), Vector3(-0.24, 3.19, 0.13), Vector3(0, 0, 0.7), 0.002)


static func _station_sign(k: DressKit) -> void:
	var zone := k.zone
	var variant := k.random.randi_range(0, 3)
	for x: float in [-0.8, 0.8]:
		MetalParts.chain(k, MetalParts.STEEL.darkened(0.2), Vector3(x, 0.18, 0), 0.76, 0.13)
	var casing := zone.trim.darkened(0.25)
	k.box(casing, Vector3(2.14, 0.64, 0.18), Vector3(0, -0.92, 0), Vector3.ZERO, 0.05)
	k.box(DressKit.DARK.lightened(0.05), Vector3(1.98, 0.5, 0.02), Vector3(0, -0.92, 0.09))
	var line: Color = [Color(0.2, 0.55, 0.85), Color(0.2, 0.65, 0.35), Color(0.85, 0.3, 0.2), Color(0.85, 0.62, 0.15)][variant]
	k.disc(line, 0.18, Vector3(-0.72, -0.92, 0.1), 0.02)
	k.label(["3", "→", "1", "!"][variant], Vector3(-0.72, -0.92, 0.12), 0.24, 0.26, Color(0.97, 0.98, 1.0))
	k.label(["PLATFORM 3", "EXIT", "PLATFORM 1", "NO SERVICE"][variant], Vector3(0.24, -0.92, 0.11), 0.24, 1.36, Color(0.94, 0.96, 0.99))
	k.glow(line, Vector3(1.98, 0.028, 0.02), Vector3(0, -1.2, 0.09), 1.0)
