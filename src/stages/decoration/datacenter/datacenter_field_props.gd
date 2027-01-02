class_name DatacenterFieldProps
## What stands on the cooling roof and in the antenna field: the condensers and the dishes on trailers.


static func ac_unit(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var shell := zone.trim.lightened(0.05)
	var foam := DressKit.DARK.lightened(0.08)
	k.shadow(2.7, 1.2)
	for x: float in [-0.9, 0.9]:
		k.box(zone.base.darkened(0.2), Vector3(0.18, 0.18, 0.92), Vector3(x, 0.09, 0), Vector3.ZERO, 0.02)
	k.box(shell, Vector3(2.3, 1.2, 0.8), Vector3(0, 0.78, 0), Vector3.ZERO, 0.05)
	k.box(shell.lightened(0.14), Vector3(2.4, 0.07, 0.9), Vector3(0, 1.41, 0), Vector3.ZERO, 0.025)
	for x: float in [-0.66, 0.2]:
		MetalParts.panel(k, shell.lightened(0.06), Vector2(0.82, 1.04), Vector3(x, 0.78, 0.43))
		MetalParts.fan(k, shell.lightened(0.12), Vector3(x, 0.8, 0.445), 0.37)
	# The service end.
	MetalParts.louvres(k, shell.lightened(0.12), Vector3(0.9, 1.07, 0.41), Vector2(0.36, 0.34), 0.07)
	MetalParts.warning(k, Vector3(0.79, 0.68, 0.41), 0.17)
	MetalParts.handle(k, MetalParts.STEEL, Vector3(1.04, 0.66, 0.4), 0.22)
	MetalParts.nameplate(k, "CRAC-%02d" % r.randi_range(1, 24), Vector3(0.9, 0.38, 0.41), Vector2(0.34, 0.09))
	for led in 2:
		k.fine.glow(zone.accent if led == 0 else zone.light, Vector3(0.04, 0.04, 0.01), Vector3(0.82 + led * 0.1, 1.31, 0.41), Vector3.ZERO, 1.3)
	# The lagged pipes that carry the coolant below.
	for pipe: Vector2 in [Vector2(0.2, 0.075), Vector2(-0.14, 0.055)]:
		var x := -1.34 + (0.2 - pipe.x) * 0.3
		k.path(foam, [Vector3(-1.12, 1.08 - (0.2 - pipe.x) * 0.5, pipe.x), Vector3(x, 1.08 - (0.2 - pipe.x) * 0.5, pipe.x), Vector3(x, 0.0, pipe.x)], pipe.y)
		for y: float in [0.3, 0.72]:
			k.cyl(MetalParts.STEEL, pipe.y * 1.14, 0.05, Vector3(x, y, pipe.x))
	k.vapor(Vector3(-0.25, 1.45, 0), Color(0.78, 0.84, 0.9, 0.18), 0.55, 0.7, 7)


static func field_dish(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.08)
	var way := -1.0 if r.randf() < 0.5 else 1.0
	k.shadow(2.6, 1.3)
	# The trailer: chassis, tow bar, wheels and outriggers.
	k.box(zone.base.darkened(0.08), Vector3(1.7, 0.2, 0.66), Vector3(0, 0.44, 0), Vector3.ZERO, 0.03)
	k.hazard(Vector3(0, 0.44, 0.345), 1.5, 0.08)
	k.rod(zone.base, Vector3(way * 0.82, 0.42, 0.1), Vector3(way * 1.34, 0.2, 0.2), 0.045)
	k.ring(MetalParts.STEEL, Vector3(way * 1.38, 0.19, 0.2), 0.06, 0.02, 10)
	for side: float in [-1.0, 1.0]:
		k.rod(steel.darkened(0.15), Vector3(side * 0.78, 0.46, 0.3), Vector3(side * 1.12, 0.06, 0.5), 0.04)
		k.cyl(steel.darkened(0.25), 0.11, 0.06, Vector3(side * 1.12, 0.03, 0.5))
		VehicleParts.wheel(k, Vector3(side * 0.36, 0.28, 0.44), 0.28, 0.16, steel)
	# The control box on the deck.
	var box := Vector3(-way * 0.56, 0.76, 0.02)
	k.box(zone.trim.darkened(0.1), Vector3(0.52, 0.42, 0.5), box, Vector3.ZERO, 0.045)
	MetalParts.gauge(k, box + Vector3(-0.12, 0.06, 0.27), 0.08, r.randf())
	MetalParts.louvres(k, zone.trim.lightened(0.1), box + Vector3(0.11, 0.08, 0.255), Vector2(0.18, 0.14), 0.045)
	for led in 4:
		k.fine.glow(zone.accent if led == 0 else zone.light, Vector3(0.035, 0.022, 0.008), box + Vector3(-0.15 + led * 0.1, -0.11, 0.256), Vector3.ZERO, 1.2)
	# The mount and its gear.
	var foot := Vector3(way * 0.14, 0.54, -0.06)
	k.cyl(steel, 0.18, 0.62, foot + Vector3(0, 0.31, 0), Vector3.ZERO, 0.72)
	k.cyl(steel.darkened(0.2), 0.26, 0.11, foot + Vector3(0, 0.66, 0))
	for tooth in 9:
		var a := -PI * 0.5 + PI * tooth / 8.0
		k.fine.box(steel.darkened(0.35), Vector3(0.05, 0.11, 0.05), foot + Vector3(sin(a) * 0.27, 0.66, cos(a) * 0.27), Vector3(0, a, 0), 0.008)
	var centre := foot + Vector3(0, 1.3, 0.14)
	var turn := Vector3(PI / 2.0 - 0.5, -way * r.randf_range(0.55, 0.8), 0)
	var aim := Basis.from_euler(turn)
	var facing := aim * Vector3.UP
	var yaw := Basis.from_euler(Vector3(0, turn.y, 0))
	for side: float in [-1.0, 1.0]:
		var pivot := centre + yaw * Vector3(side * 0.34, 0, -0.14)
		k.path(steel.darkened(0.25), [foot + Vector3(side * 0.12, 0.7, 0), pivot + Vector3(0, -0.34, 0), pivot], 0.05)
		k.disc(MetalParts.STEEL, 0.07, pivot + Vector3(0, 0, 0.02), 0.09)
	var back := centre - facing * 0.12
	k.bowl(steel.lightened(0.2), 0.88, 0.27, back, turn)
	var rim := back + facing * 0.27
	for index in 20:
		var a := TAU * index / 20.0
		var b := TAU * (index + 1) / 20.0
		k.piece.rod(steel.lightened(0.32), rim + aim * Vector3(sin(a), 0, cos(a)) * 0.88, rim + aim * Vector3(sin(b), 0, cos(b)) * 0.88, 0.03, 5)
	for index in 8:
		var a := TAU * index / 8.0 + 0.2
		var out := Vector3(sin(a), 0, cos(a))
		k.fine.path(steel.darkened(0.12), PackedVector3Array([back + facing * 0.02 + aim * out * 0.12, back + facing * 0.09 + aim * out * 0.52, rim + aim * out * 0.85]), 0.01, 4)
	var feed := centre + facing * 0.68
	for index in 3:
		var a := TAU * index / 3.0 + 1.0
		k.rod(steel.darkened(0.3), rim + aim * Vector3(sin(a), 0, cos(a)) * 0.84, feed, 0.02, 5)
	k.cyl(zone.trim, 0.09, 0.18, feed, turn, 0.6)
	k.ball(zone.accent, 0.055, feed + facing * 0.11)
	k.hose(DressKit.DARK, [feed + Vector3(0, -0.08, -0.08), centre + Vector3(-way * 0.3, -0.65, 0.1), box + Vector3(way * 0.18, 0.22, 0.1)], 0.022)
	k.beacon(rim + aim * Vector3(0, 0, -0.92), Color(1.0, 0.18, 0.14))
