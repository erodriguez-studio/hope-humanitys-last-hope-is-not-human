## What came down and what was broken: a lamp by one end, a panel of the roof against the wall, the side of the
## desk run through by a leg, and rubble under the holes.

const CommsMotion := preload("../motion/comms_motion.gd")
const BurstPlate := preload("../../shared/damage/burst_plate.gd")
const LooseLamp := preload("../../shared/damage/loose_lamp.gd")
const Rubble := preload("../../shared/damage/rubble.gd")
const TornCeiling := preload("../../shared/damage/torn_ceiling.gd")


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	LooseLamp.hang(kit, Vector3(0.5 + (width - 1.0) * 0.8, height, -1.9), motion)
	_fallen_panel(kit, Vector3(width / 2.0 + 3.5, 0, -3.3))
	_pierced(kit, Vector3(width / 2.0 + 2.02, 0.43, -3.34), motion)
	for heap: Array in [[0.3, -2.7, 7], [0.66, -2.6, 9], [0.93, -2.7, 5]]:
		Rubble.heap(kit, Vector3(width * heap[0], 0, heap[1]), heap[2])


static func _fallen_panel(kit: DressKit, at: Vector3) -> void:
	var frame := kit.zone.trim.darkened(0.3)
	kit.shadow(1.9, 1.0, at.x, at.z + 0.2)
	kit.group(at, Vector3(-0.42, 0.18, 0.1), func() -> void:
		kit.slab(kit.zone.base.darkened(TornCeiling.SHADE), [Vector2(-0.8, 0), Vector2(0.75, 0), Vector2(0.8, 0.72), Vector2(0.42, 0.98), Vector2(0.2, 1.28), Vector2(-0.8, 1.32)], 0.06)
		kit.box(frame, Vector3(0.09, 1.2, 0.05), Vector3(-0.74, 0.64, 0.04), Vector3.ZERO, 0.01)
		kit.box(frame, Vector3(1.45, 0.09, 0.05), Vector3(-0.02, 0.07, 0.04), Vector3.ZERO, 0.01)
		MetalParts.bolts(kit, frame.lightened(0.35), [Vector3(-0.74, 0.07, 0.07), Vector3(-0.74, 1.2, 0.07), Vector3(0.66, 0.07, 0.07)], 0.03))


## A hole through the front of a cabinet, its plate peeled outward and its wiring out.
static func _pierced(kit: DressKit, at: Vector3, motion: CommsMotion) -> void:
	BurstPlate.open(kit, at, Vector2(0.4, 0.25), kit.zone.base.lightened(0.1))
	var skins: Array[Color] = [DressKit.DARK.lightened(0.1), ServerParts.LEAD[0].darkened(0.2), ServerParts.LEAD[1].darkened(0.25)]
	for index in skins.size():
		var x := -0.16 + index * 0.16
		kit.hose(skins[index], [at + Vector3(x, 0.02, 0.0), at + Vector3(x * 1.3, -0.04, 0.16), at + Vector3(x * 1.9, -0.3, 0.2), at + Vector3(x * 2.4, -0.41, 0.3 + index * 0.06)], 0.018)
	var burnt := motion.part(kit, at + Vector3(0.1, 0.02, 0.02), func(own: DressKit) -> void:
		own.box(DressKit.DARK.lightened(0.1), Vector3(0.16, 0.12, 0.06), Vector3.ZERO))
	motion.live_wire(burnt, Vector3(0, 0, 0.12))
