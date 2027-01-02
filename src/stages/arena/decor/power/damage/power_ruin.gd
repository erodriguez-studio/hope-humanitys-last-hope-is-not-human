## What the surge did to the hall: the roof open over each of its machines and the pieces on the floor.

const PowerMotion := preload("../motion/power_motion.gd")
const Rubble := preload("../../shared/damage/rubble.gd")
const TornCeiling := preload("../../shared/damage/torn_ceiling.gd")


static func build(kit: DressKit, width: float, height: float, motion: PowerMotion) -> void:
	_holes(kit, width, height, motion)
	for heap: Array in [[0.07, -2.5, 6], [0.36, -2.6, 7], [0.66, -2.5, 9], [0.95, -2.6, 6]]:
		Rubble.heap(kit, Vector3(width * heap[0], 0, heap[1]), heap[2])
	_sheds(kit, width)
	_fallen_door(kit, Vector3(width / 2.0 + 3.1, 0, -2.95))


static func _holes(kit: DressKit, width: float, height: float, motion: PowerMotion) -> void:
	var near := TornCeiling.cell(kit, width * 0.1)
	var wide := TornCeiling.cell(kit, width * 0.6)
	var far := TornCeiling.cell(kit, width * 0.9)
	TornCeiling.tear(kit, Vector3(near, height, -3.0), motion, TornCeiling.Left.CORNER, -0.5)
	TornCeiling.tear(kit, Vector3(near + TornCeiling.PANEL.x, height, -4.5), motion, TornCeiling.Left.NOTHING, 0.0)
	TornCeiling.tear(kit, Vector3(wide, height, -3.0), motion, TornCeiling.Left.NOTHING, 0.0)
	TornCeiling.tear(kit, Vector3(wide + TornCeiling.PANEL.x, height, -3.0), motion, TornCeiling.Left.EDGE, 0.22)
	TornCeiling.tear(kit, Vector3(far, height, -3.0), motion, TornCeiling.Left.NOTHING, 0.0)


## Porcelain that fell from the bars, whole and in halves.
static func _sheds(kit: DressKit, width: float) -> void:
	for spot: Array in [[0.24, -2.1, 0.3], [0.6, -2.2, 1.2], [0.63, -1.95, 2.1], [0.71, -2.3, 0.7]]:
		kit.group(Vector3(width * spot[0], 0.13, spot[1]), Vector3(PI / 2.0, 0, spot[2]), func() -> void: PowerProps.insulator(kit, Vector3.ZERO, 0.13, 3))


## The door the surge blew off a cubicle, against the row.
static func _fallen_door(kit: DressKit, at: Vector3) -> void:
	var shell := kit.zone.base.lightened(0.06)
	kit.shadow(1.3, 0.8, at.x, at.z + 0.1)
	kit.group(at, Vector3(-0.5, -0.16, 0.14), func() -> void:
		kit.box(shell, Vector3(0.96, 1.4, 0.05), Vector3(0, 0.7, 0), Vector3.ZERO, 0.02)
		MetalParts.louvres(kit, shell.lightened(0.12), Vector3(0, 0.28, 0.035), Vector2(0.66, 0.26), 0.06)
		MetalParts.warning(kit, Vector3(-0.1, 0.95, 0.03), 0.34)
		MetalParts.handle(kit, MetalParts.STEEL, Vector3(0.36, 0.72, 0.03), 0.26))
