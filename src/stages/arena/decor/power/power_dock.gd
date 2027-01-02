## Where ARCLIGHT was charged: a steel frame with its sockets, the two arms that held it, open, and its plugs
## torn out and hanging.

const PowerMotion := preload("motion/power_motion.gd")
const WIDE := 2.5
const TALL := 3.35


static func build(kit: DressKit, motion: PowerMotion) -> void:
	var zone := kit.zone
	var steel := zone.trim
	kit.shadow(3.4, 1.7, kit.piece.frame.origin.x, kit.piece.frame.origin.z + 0.2)
	kit.box(zone.base.darkened(0.15), Vector3(WIDE + 0.5, 0.18, 1.5), Vector3(0, 0.09, 0.1), Vector3.ZERO, 0.04)
	kit.hazard(Vector3(0, 0.1, 0.86), WIDE + 0.3, 0.14)
	for side: float in [-1.0, 1.0]:
		var x := side * WIDE / 2.0
		kit.box(steel, Vector3(0.3, TALL, 0.42), Vector3(x, TALL / 2.0, -0.2), Vector3.ZERO, 0.04)
		kit.box(steel.lightened(0.14), Vector3(0.1, TALL - 0.3, 0.05), Vector3(x, TALL / 2.0, 0.03))
		for y in 6:
			MetalParts.bolts(kit, steel.lightened(0.38), [Vector3(x - side * 0.1, 0.45 + y * 0.5, 0.02)], 0.03)
		kit.slab(steel.darkened(0.2), [Vector2(0, 0.18), Vector2(side * 0.5, 0.18), Vector2(0, 0.95)], 0.2, Vector3(x, 0, -0.2))
		_arm(kit, side)
	kit.box(steel.darkened(0.1), Vector3(WIDE + 0.5, 0.34, 0.5), Vector3(0, TALL, -0.2), Vector3.ZERO, 0.05)
	kit.hazard(Vector3(0, TALL, 0.07), WIDE - 0.1, 0.2)
	_spine(kit, motion)
	_plugs(kit, motion)


## The panel it leaned its back on, with the sockets its coils went into.
static func _spine(kit: DressKit, motion: PowerMotion) -> void:
	var zone := kit.zone
	kit.box(zone.base.darkened(0.3), Vector3(1.5, 2.7, 0.2), Vector3(0, 1.62, -0.3), Vector3.ZERO, 0.05)
	MetalParts.panel(kit, zone.trim.darkened(0.25), Vector2(1.3, 1.0), Vector3(0, 2.3, -0.16))
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * 0.34, 2.3, -0.12)
		kit.disc(MetalParts.STEEL.darkened(0.15), 0.25, at, 0.08)
		kit.disc(DressKit.DARK, 0.18, at + Vector3(0, 0, 0.045), 0.02)
		kit.ring(PowerProps.COPPER, at + Vector3(0, 0, 0.06), 0.16, 0.022, 16)
		kit.disc(MetalParts.BRASS, 0.05, at + Vector3(0, 0, 0.06), 0.05)
	MetalParts.louvres(kit, zone.trim.lightened(0.05), Vector3(0, 0.9, -0.17), Vector2(1.0, 0.7), 0.1)
	kit.box(DressKit.DARK, Vector3(1.24, 0.24, 0.04), Vector3(0, 1.52, -0.17))
	kit.label("UNIT 02  ARCLIGHT", Vector3(0, 1.52, -0.14), 0.16, 1.12, Color(0.92, 0.86, 0.66))
	var b := MeshBuilder.new()
	for led in 4:
		b.box(motion.circuit(Color(1.0, 0.7, 0.16), 1.7, 0.25 + led * 0.18), Vector3(0.2, 0.07, 0.02), MeshBuilder.place(-0.39 + led * 0.26, 2.9, -0.16), 0.004)
	var lights := Node3D.new()
	lights.transform = kit.piece.frame
	motion.add_child(lights)
	b.build(lights)


## One of the two that held it by the shoulders, thrown open.
static func _arm(kit: DressKit, side: float) -> void:
	var steel := kit.zone.trim
	var elbow := Vector3(side * 1.62, 2.25, 0.3)
	var root := Vector3(side * WIDE / 2.0, 1.95, 0.05)
	kit.disc(steel.darkened(0.25), 0.2, root, 0.14)
	kit.rod(steel.lightened(0.06), root, elbow, 0.085, 8)
	kit.ball(steel.darkened(0.2), 0.13, elbow)
	kit.rod(steel.lightened(0.06), elbow, elbow + Vector3(-side * 0.2, 0.52, 0.16), 0.07, 8)
	kit.slab(kit.zone.accent.darkened(0.25), [Vector2(0, 0), Vector2(-side * 0.34, 0.1), Vector2(-side * 0.4, 0.36), Vector2(-side * 0.28, 0.2), Vector2(-side * 0.06, 0.16)], 0.16,
		elbow + Vector3(-side * 0.16, 0.48, 0.16))


## Two hang from the beam, still live; the third fell on the floor in front.
static func _plugs(kit: DressKit, motion: PowerMotion) -> void:
	var loose: float = motion.values.get("cable_sway", 0.0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var long := 1.15 + index * 0.45
		var cable := motion.part(kit, Vector3(side * 0.72, TALL - 0.1, 0.12), func(own: DressKit) -> void:
			own.hose(DressKit.DARK.lightened(0.05), [Vector3(0, 0.1, -0.2), Vector3(0, -0.1, 0.06), Vector3(side * 0.16, -long * 0.6, 0.12), Vector3(side * 0.05, -long, 0.1)], 0.055)
			_plug(own, Vector3(side * 0.05, -long, 0.1), Vector3.ZERO))
		motion.sway(cable, Vector3.BACK, loose * 0.45, 3.3 + index)
		motion.live_wire(cable, Vector3(side * 0.05, -long - 0.4, 0.12), 1.7)
	kit.hose(DressKit.DARK.lightened(0.05), [Vector3(-1.3, 0.5, 0.0), Vector3(-1.55, 0.14, 0.5), Vector3(-1.9, 0.06, 1.05), Vector3(-2.5, 0.06, 1.15), Vector3(-2.95, 0.07, 1.45)], 0.055)
	kit.group(Vector3(-2.95, 0.1, 1.45), Vector3(0, 0.5, -PI / 2.0), func() -> void: _plug(kit, Vector3.ZERO, Vector3.ZERO))


static func _plug(kit: DressKit, at: Vector3, turn: Vector3) -> void:
	kit.cyl(kit.zone.accent.darkened(0.2), 0.11, 0.24, at + Vector3(0, -0.1, 0), turn)
	kit.cyl(MetalParts.STEEL, 0.135, 0.06, at + Vector3(0, -0.2, 0), turn)
	for x: float in [-0.05, 0.05]:
		kit.rod(MetalParts.BRASS, at + Vector3(x, -0.22, 0), at + Vector3(x, -0.36, 0), 0.02, 6)
