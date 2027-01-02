class_name NetworkMachineProps
## The machines that keep the network fed: the junction hub, the coolant vessel, the energy cells and
## the relay post.


static func junction(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim.lightened(0.06)
	var cable := DressKit.DARK.lightened(0.09)
	k.shadow(2.4, 1.1)
	k.box(zone.base.lightened(0.06), Vector3(1.6, 0.18, 0.86), Vector3(0, 0.09, 0), Vector3.ZERO, 0.04)
	k.box(zone.base.darkened(0.1), Vector3(1.34, 0.16, 0.72), Vector3(0, 0.25, 0), Vector3.ZERO, 0.035)
	k.hazard(Vector3(0, 0.09, 0.44), 1.3, 0.09)
	k.box(shell, Vector3(1.04, 1.04, 0.62), Vector3(0, 0.86, 0), Vector3.ZERO, 0.2)
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 0.86, 0.32), Vector2(0.92, 0.92), 0.12, 0.035)
	# The eye of the hub, behind its grille.
	var eye := Vector3(0, 0.86, 0.32)
	k.disc(shell.darkened(0.3), 0.4, eye, 0.08)
	k.disc(DressKit.DARK, 0.31, eye + Vector3(0, 0, 0.045), 0.02)
	k.halo(eye + Vector3(0, 0, 0.09), 0.17, NetworkProps.VIOLET)
	k.ring(NetworkProps.VIOLET.darkened(0.2), eye + Vector3(0, 0, 0.07), 0.21, 0.016, 20)
	k.ring(shell.lightened(0.2), eye + Vector3(0, 0, 0.08), 0.34, 0.038, 22)
	for spoke in 6:
		var a := TAU * spoke / 6.0 + 0.3
		var out := Vector3(cos(a), sin(a), 0)
		k.fine.rod(shell.lightened(0.14), eye + out * 0.19 + Vector3(0, 0, 0.11), eye + out * 0.34 + Vector3(0, 0, 0.09), 0.018, 5)
	for fin in 5:
		k.box(shell.darkened(0.2), Vector3(0.07, 0.2, 0.46), Vector3(-0.3 + fin * 0.15, 1.46, -0.04), Vector3.ZERO, 0.014)
	MetalParts.nameplate(k, "NODE %02d" % r.randi_range(1, 64), Vector3(0, 0.25, 0.375), Vector2(0.42, 0.09))
	# Trunks on both sides, collared, going under the floor.
	for side: float in [-1.0, 1.0]:
		for strand in 2:
			var y := 1.04 - strand * 0.34
			var reach := 1.1 - strand * 0.22
			var z := 0.04 + strand * 0.16
			k.cyl(shell.darkened(0.15), 0.12, 0.14, Vector3(side * 0.56, y, z), Vector3(0, 0, PI / 2.0))
			k.hose(cable, [Vector3(side * 0.54, y, z), Vector3(side * (reach - 0.14), y - 0.04, z + 0.04), Vector3(side * reach, y - 0.4, z + 0.08), Vector3(side * reach, 0.02, z + 0.12)], 0.078)
			k.cyl(MetalParts.STEEL.darkened(0.2), 0.096, 0.07, Vector3(side * reach, 0.2, z + 0.11))
			k.fine.glow(NetworkProps.VIOLET if strand == 0 else NetworkProps.COOLANT, Vector3(0.11, 0.018, 0.11), Vector3(side * reach, 0.34, z + 0.14), Vector3.ZERO, 1.2)
	k.lamp(Vector3(0, 0.9, 0.9), NetworkProps.VIOLET, 0.9, 3.0)


static func coolant_tank(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim.lightened(0.24)
	var band := zone.base.lightened(0.04)
	k.shadow(1.8, 1.1)
	for x: float in [-0.4, 0.4]:
		k.rod(band, Vector3(x, 0.4, 0.3), Vector3(x * 1.3, 0.04, 0.38), 0.065, 8)
		k.cyl(band.darkened(0.2), 0.11, 0.05, Vector3(x * 1.3, 0.03, 0.38))
	k.loft(shell, [Vector4(0.26, 0.2, 0.2, 0), Vector4(0.36, 0.45, 0.45, 0), Vector4(0.52, 0.55, 0.55, 0), Vector4(1.8, 0.55, 0.55, 0),
		Vector4(1.98, 0.46, 0.46, 0), Vector4(2.1, 0.28, 0.28, 0), Vector4(2.16, 0.12, 0.12, 0)], Vector3.ZERO, Vector3.ZERO, 18)
	for y: float in [0.54, 1.16, 1.78]:
		k.cyl(band, 0.575, 0.08, Vector3(0, y, 0), Vector3.ZERO, 1.0, 18)
		MetalParts.bolts(k, MetalParts.STEEL, [Vector3(-0.3, y, 0.5), Vector3(0.0, y, 0.585), Vector3(0.3, y, 0.5)], 0.024)
	# The sight glass.
	var glass := Vector3(-0.24, 1.47, 0.52)
	k.box(band.darkened(0.2), Vector3(0.14, 0.52, 0.07), glass, Vector3.ZERO, 0.02)
	var level := r.randf_range(0.14, 0.4)
	k.fine.glow(DressKit.DARK, Vector3(0.07, 0.44, 0.008), glass + Vector3(0, 0, 0.04), Vector3.ZERO, 1.0)
	k.fine.glow(NetworkProps.COOLANT, Vector3(0.07, level, 0.008), glass + Vector3(0, -0.22 + level / 2.0, 0.047), Vector3.ZERO, 1.0)
	MetalParts.gauge(k, Vector3(0.2, 1.5, 0.54), 0.11, r.randf())
	MetalParts.nameplate(k, "COOLANT", Vector3(0, 0.86, 0.565), Vector2(0.52, 0.13))
	# Outlet, valve and the run to the floor.
	k.path(shell.darkened(0.25), [Vector3(0.5, 0.7, 0.2), Vector3(0.78, 0.7, 0.24), Vector3(0.78, 0.0, 0.24)], 0.075)
	MetalParts.flange(k, band, Vector3(0.78, 0.3, 0.24), 0.075, true)
	MetalParts.valve_wheel(k, NetworkProps.COOLANT.darkened(0.3), Vector3(0.78, 0.7, 0.36), 0.14)
	k.path(shell.darkened(0.2), [Vector3(0, 2.14, 0), Vector3(0, 2.34, 0), Vector3(-0.3, 2.34, -0.2)], 0.06)
	# Frost where it leaks.
	for patch in 9:
		var at := Vector3(r.randf_range(0.2, 0.42), r.randf_range(0.42, 0.72), 0.5)
		at.z = sqrt(maxf(0.55 * 0.55 - at.x * at.x, 0.0)) + 0.008
		k.fine.box(Color(0.86, 0.94, 1.0), Vector3(r.randf_range(0.04, 0.1), r.randf_range(0.02, 0.06), 0.008), at, Vector3(0, asin(at.x / 0.56), r.randf_range(-0.5, 0.5)), 0.004)
	k.vapor(Vector3(0.45, 0.5, 0.4), Color(0.72, 0.88, 1.0, 0.18), 0.42, 0.35, 8)


static func energy_cell(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var cage := zone.trim.lightened(0.14)
	k.shadow(2.1, 1.0)
	k.box(zone.base, Vector3(1.9, 0.24, 0.76), Vector3(0, 0.12, 0), Vector3.ZERO, 0.045)
	MetalParts.louvres(k, zone.trim, Vector3(-0.6, 0.12, 0.385), Vector2(0.44, 0.13), 0.045)
	MetalParts.warning(k, Vector3(0.0, 0.12, 0.385), 0.14)
	for led in 4:
		k.fine.glow(NetworkProps.VIOLET if r.randf() < 0.75 else DressKit.DARK, Vector3(0.05, 0.028, 0.008), Vector3(0.48 + led * 0.09, 0.12, 0.385), Vector3.ZERO, 1.2)
	for x: float in [-0.58, 0.0, 0.58]:
		k.cyl(zone.trim, 0.24, 0.16, Vector3(x, 0.32, 0))
		k.cyl(NetworkProps.VIOLET.darkened(0.66), 0.17, 0.82, Vector3(x, 0.8, 0))
		var charge := r.randf_range(0.18, 0.72)
		k.glow(NetworkProps.VIOLET, Vector3(0.11, charge, 0.02), Vector3(x, 0.42 + charge / 2.0, 0.17), 1.1)
		for coil in 5:
			k.cyl(cage.darkened(0.25), 0.19, 0.028, Vector3(x, 0.47 + coil * 0.165, 0))
		k.pane(Vector3(x - 0.07, 0.8, 0.2), Vector2(0.045, 0.74), Color(0.9, 0.85, 1.0, 0.22))
		k.cyl(zone.trim, 0.24, 0.18, Vector3(x, 1.29, 0))
		k.cyl(MetalParts.BRASS, 0.06, 0.12, Vector3(x, 1.43, 0))
	# Posts of the cage and the bar that joins their terminals.
	for x: float in [-0.87, -0.29, 0.29, 0.87]:
		k.rod(cage, Vector3(x, 0.24, 0.24), Vector3(x, 1.34, 0.24), 0.03, 8)
	k.box(cage, Vector3(1.84, 0.05, 0.06), Vector3(0, 1.34, 0.24), Vector3.ZERO, 0.01)
	k.box(MetalParts.BRASS.darkened(0.1), Vector3(1.36, 0.06, 0.09), Vector3(0, 1.51, 0), Vector3.ZERO, 0.012)
	k.hose(DressKit.DARK.lightened(0.06), [Vector3(0.66, 1.51, 0), Vector3(1.04, 1.4, 0.06), Vector3(1.08, 0.6, 0.2), Vector3(1.0, 0.02, 0.36)], 0.05)


static func node_post(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.14)
	var light := NetworkProps.VIOLET if r.randf() < 0.65 else NetworkProps.COOLANT
	k.shadow(1.0, 0.8)
	k.cyl(zone.base, 0.32, 0.12, Vector3(0, 0.06, 0), Vector3.ZERO, 0.8)
	k.cyl(zone.trim, 0.15, 0.22, Vector3(0, 0.22, 0), Vector3.ZERO, 0.7)
	k.cyl(steel, 0.075, 1.2, Vector3(0, 0.9, 0), Vector3.ZERO, 0.8)
	for y: float in [0.62, 1.06]:
		k.cyl(zone.base.lightened(0.14), 0.11, 0.09, Vector3(0, y, 0))
	k.box(zone.trim, Vector3(0.3, 0.34, 0.14), Vector3(0, 0.84, 0.08), Vector3.ZERO, 0.04)
	for led in 3:
		k.fine.glow(light if led < 2 else DressKit.DARK, Vector3(0.14, 0.022, 0.006), Vector3(0, 0.92 - led * 0.07, 0.156), Vector3.ZERO, 1.2)
	# The crystal, in its two hoops.
	var centre := Vector3(0, 1.82, 0)
	k.cyl(zone.trim, 0.13, 0.12, Vector3(0, 1.52, 0), Vector3.ZERO, 1.4)
	k.loft(light.lightened(0.25), [Vector4(-0.22, 0.01, 0.01, 0), Vector4(0, 0.14, 0.14, 0), Vector4(0.22, 0.01, 0.01, 0)], centre, Vector3(0, 0.4, 0), 4)
	k.halo(centre, 0.2, light.darkened(0.2))
	k.group(centre, Vector3(0.35, 0.5, 0.2), func() -> void:
		k.ring(steel, Vector3.ZERO, 0.32, 0.022, 20))
	k.group(centre, Vector3(-0.5, -0.6, -0.25), func() -> void:
		k.ring(steel.darkened(0.2), Vector3.ZERO, 0.4, 0.018, 22))
	k.hose(DressKit.DARK, [Vector3(0.08, 0.8, -0.05), Vector3(0.24, 0.45, 0.05), Vector3(0.18, 0.05, 0.22), Vector3(0.46, 0.02, 0.2)], 0.024)
