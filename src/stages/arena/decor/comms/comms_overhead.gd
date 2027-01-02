## Over the window: the tray with the cables of the whole room, the board that gives the state of the relay and
## the loudspeakers it called through.

const SPAN := 2.9
## The stretch of tray that came down, how far it sags and the line the tray runs along.
const TORN := 2.4
const SAG := 0.5
const MIDDLE := -3.91
## How far the board leans on the one hanger it has left.
const LEAN := -0.11
const CommsMotion := preload("motion/comms_motion.gd")
const CommsRoom := preload("comms_room.gd")


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	_tray(kit, width, height - 0.34, motion)
	_board(kit, Vector3(width / 2.0 - 0.6, height - 1.08, -3.9), height, motion)
	for side: float in [-1.0, 1.0]:
		_horn(kit, Vector3(width / 2.0 + side * (width / 2.0 - 2.75), height - 0.95, -3.9), -side, motion)


## The tray is whole but for one stretch, torn off its hangers, that lets its cables out.
static func _tray(kit: DressKit, width: float, y: float, motion: CommsMotion) -> void:
	var steel := kit.zone.trim.darkened(0.15)
	var leads: Array[Color] = [DressKit.DARK, DressKit.DARK.lightened(0.1), ServerParts.LEAD[0].darkened(0.3)]
	var loose: float = motion.values.get("cable_sway", 0.0)
	var torn := Vector2(width / 2.0 + 1.7, width / 2.0 + 1.7 + TORN)
	_run(kit, steel, leads, Vector3(0.6, y, MIDDLE), torn.x - 0.6)
	_run(kit, steel, leads, Vector3(torn.y, y, MIDDLE), width - 0.6 - torn.y)
	var fallen := motion.part(kit, Vector3(torn.x, y, MIDDLE), func(own: DressKit) -> void:
		_run(own, steel, leads, Vector3.ZERO, TORN - 0.1))
	fallen.rotation.z = -SAG
	motion.sway(fallen, Vector3.BACK, 0.025, 4.6)
	# What it carried, hanging out of its low end and out of the stump across from it.
	var ends: Array[Vector3] = [Vector3(torn.x, y, MIDDLE) + Vector3(cos(SAG), -sin(SAG), 0) * (TORN - 0.15), Vector3(torn.y, y, MIDDLE)]
	for lead in leads.size():
		var z := 0.2 + lead * 0.09
		var long := 0.9 + lead * 0.35
		for end in 2:
			var way := 1.0 if end == 0 else -1.0
			var spill := motion.part(kit, ends[end], func(own: DressKit) -> void:
				own.hose(leads[lead], [Vector3(0, 0.03, z - 0.3), Vector3(way * 0.16, -0.08, z - 0.2), Vector3(way * (0.22 + lead * 0.08), -long * 0.6, z - 0.1), Vector3(way * (0.14 + lead * 0.12), -long, z)], 0.036))
			motion.sway(spill, Vector3.BACK, loose * 0.6, 3.0 + lead * 0.5)
			if lead == 1 and end == 0:
				motion.live_wire(spill, Vector3(way * 0.26, -long, z))
	# Hung from the roof, with the cables that slipped out between one hanger and the next.
	var x := 1.9
	var span := 0
	while x < width - 1.0:
		if x < torn.x or x > torn.y:
			for z: float in [-4.1, -3.72]:
				kit.rod(steel, Vector3(x, y, z), Vector3(x, y + 0.4, z), 0.018, 4)
		if span % 2 == 0 and x + SPAN < width - 1.0 and (x + SPAN < torn.x or x > torn.y):
			var drop := kit.random.randf_range(0.22, 0.42)
			var color := leads[span % leads.size()]
			var slack := motion.part(kit, Vector3(x + 0.3, y, -3.68), func(own: DressKit) -> void:
				own.hose(color, [Vector3.ZERO, Vector3(SPAN * 0.35 - 0.3, -drop, 0.02), Vector3(SPAN * 0.62 - 0.3, -drop * 0.8, 0.02), Vector3(SPAN - 0.6, 0, 0)], 0.026))
			motion.sway(slack, Vector3.RIGHT, loose * 2.0, 3.4)
		x += SPAN
		span += 1
	# Down to the recorders and to the antenna.
	for lead in 3:
		kit.hose(leads[lead], [Vector3(1.55 + lead * 0.16, y, -3.95), Vector3(1.6 + lead * 0.14, y - 1.2, -3.98), Vector3(1.75 + lead * 0.16, 2.4, -3.9)], 0.03)


## A stretch of tray `long`, from `at` to the right, with its cables in it.
static func _run(kit: DressKit, steel: Color, leads: Array[Color], at: Vector3, long: float) -> void:
	for z: float in [-0.19, 0.19]:
		kit.box(steel, Vector3(long, 0.1, 0.035), at + Vector3(long / 2.0, 0, z), Vector3.ZERO, 0.01)
	var x := 0.2
	while x < long:
		kit.fine.rod(steel.darkened(0.2), at + Vector3(x, -0.03, -0.19), at + Vector3(x, -0.03, 0.19), 0.016, 4)
		x += 0.45
	for index in leads.size():
		kit.rod(leads[index], at + Vector3(0.05, 0.03, -0.11 + index * 0.11), at + Vector3(long - 0.05, 0.03, -0.11 + index * 0.11), 0.042)


## Twelve shelters on the line, and a single one that still answers.
static func _board(kit: DressKit, at: Vector3, height: float, motion: CommsMotion) -> void:
	var zone := kit.zone
	var size := Vector2(3.5, 0.84)
	var hook := Vector3(at.x - 1.35, height, at.z)
	kit.rod(zone.trim.darkened(0.3), at + Vector3(-1.35, size.y / 2.0 - 0.1, 0), hook, 0.03)
	kit.path(zone.trim.darkened(0.3), [hook + Vector3(2.7, 0, 0), hook + Vector3(2.72, -0.22, 0), hook + Vector3(2.84, -0.36, 0.05)], 0.03)
	kit.group(at + Vector3(-1.35, 0, 0), Vector3(0, 0, LEAN), _board_face.bind(kit, Vector3(1.35, 0, 0), size, motion))


static func _board_face(kit: DressKit, at: Vector3, size: Vector2, motion: CommsMotion) -> void:
	var zone := kit.zone
	kit.box(zone.trim, Vector3(size.x, size.y, 0.2), at, Vector3.ZERO, 0.05)
	kit.box(DressKit.DARK, Vector3(size.x - 0.16, size.y - 0.16, 0.03), at + Vector3(0, 0, 0.1))
	motion.flicker(kit.label("RELAY 01 - NO CARRIER", at + Vector3(0, 0.13, 0.125), 0.34, 3.0, zone.accent.lightened(0.12)))
	motion.screen(kit, at + Vector3(0, -0.2, 0.125), Vector2(3.0, 0.08), 4, CommsRoom.PHOSPHOR, zone.accent.darkened(0.3))
	MetalParts.corners(kit, zone.trim.lightened(0.35), at + Vector3(0, 0, 0.11), size, 0.05, 0.022)


## A horn on its bracket, `way` (-1 or 1) being the side it speaks to.
static func _horn(kit: DressKit, at: Vector3, way: float, motion: CommsMotion) -> void:
	var paint := kit.zone.base.lightened(0.22)
	kit.rod(kit.zone.trim.darkened(0.2), at + Vector3(0, 0.6, -0.1), at + Vector3(0, 0.05, -0.1), 0.035)
	kit.group(at, Vector3(0.25, way * 0.75, 0), func() -> void:
		var turn := Vector3(PI / 2.0, 0, 0)
		kit.cyl(paint.darkened(0.3), 0.13, 0.24, Vector3(0, 0, -0.26), turn)
		kit.cyl(paint, 0.1, 0.4, Vector3(0, 0, 0.05), turn, 2.9, 18)
		kit.disc(DressKit.DARK, 0.25, Vector3(0, 0, 0.245), 0.02)
		kit.ring(paint.lightened(0.15), Vector3(0, 0, 0.25), 0.29, 0.025)
		motion.cone(motion.part(kit, Vector3(0, 0, 0.27), func(own: DressKit) -> void:
			own.disc(paint.darkened(0.15), 0.09, Vector3.ZERO, 0.05))))
