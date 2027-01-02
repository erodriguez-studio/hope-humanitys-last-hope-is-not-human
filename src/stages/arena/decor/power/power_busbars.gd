## The three copper bars that run under the roof from the transformer to the dock, hung on porcelain. A
## stretch of them came down: its ends still jump at each other.

const PowerMotion := preload("motion/power_motion.gd")
const Z: Array[float] = [-3.75, -3.45, -3.15]
## How far under the roof they run, and how far apart they hang.
const DROP := 0.82
const SPAN := 2.3
## The stretch that came down, from the middle of the room, and how far it sags.
const TORN := Vector2(1.5, 3.9)
const SAG := 0.62


static func build(kit: DressKit, width: float, height: float, motion: PowerMotion) -> void:
	var y := height - DROP
	var from := 2.25
	var to := width - 3.4
	var torn := Vector2(width / 2.0, width / 2.0) + TORN
	for phase in Z.size():
		var copper := PowerProps.COPPER.darkened(phase * 0.08)
		var z := Z[phase]
		# One of the three held.
		if phase == 0:
			_bar(kit, copper, Vector3(from, y, z), Vector3(to, y, z))
			continue
		_bar(kit, copper, Vector3(from, y, z), Vector3(torn.x, y, z))
		_bar(kit, copper, Vector3(torn.y, y, z), Vector3(to, y, z))
		var long := torn.y - torn.x
		var fallen := motion.part(kit, Vector3(torn.x, y, z), func(own: DressKit) -> void:
			_bar(own, copper, Vector3.ZERO, Vector3(long * 0.92, 0, 0))
			PowerProps.insulator(own, Vector3(long * 0.6, 0.06, 0), 0.11, 2))
		fallen.rotation.z = -SAG * (1.0 if phase == 1 else 0.74)
		motion.sway(fallen, Vector3.BACK, 0.03, 4.0 + phase)
		var tip := Vector3(torn.x, y, z) + Vector3(cos(fallen.rotation.z), sin(fallen.rotation.z), 0) * long * 0.92
		motion.arc(kit, Vector3(torn.y, y, z), tip)
	var x := from + 0.5
	while x < to:
		if x < torn.x or x > torn.y:
			_hanger(kit, Vector3(x, height, 0), y)
		x += SPAN
	# Down to the transformer and to the dock.
	for phase in Z.size():
		var copper := PowerProps.COPPER.darkened(phase * 0.08)
		kit.path(copper, [Vector3(from, y, Z[phase]), Vector3(from, y - 0.35, -3.3)], 0.032)
		kit.path(copper, [Vector3(to, y, Z[phase]), Vector3(to, y - 0.5, -3.6), Vector3(to, y - 1.85, -3.7)], 0.032)


static func _bar(kit: DressKit, copper: Color, from: Vector3, to: Vector3) -> void:
	kit.box(copper, Vector3(to.x - from.x, 0.11, 0.05), (from + to) / 2.0, Vector3.ZERO, 0.01)


## A cross bar on two rods, with the insulator of each phase hanging under it.
static func _hanger(kit: DressKit, at: Vector3, y: float) -> void:
	var steel := kit.zone.trim.darkened(0.2)
	for z: float in [Z[0] - 0.14, Z[2] + 0.14]:
		kit.rod(steel, Vector3(at.x, at.y, z), Vector3(at.x, y + 0.34, z), 0.022, 4)
	kit.box(steel, Vector3(0.1, 0.08, Z[2] - Z[0] + 0.42), Vector3(at.x, y + 0.34, (Z[0] + Z[2]) / 2.0))
	for z in Z:
		PowerProps.insulator(kit, Vector3(at.x, y + 0.05, z), 0.11, 2)
