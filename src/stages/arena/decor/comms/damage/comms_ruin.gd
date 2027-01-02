## What RELAY has done to the room it lives in: the roof torn open, webs in the
## corners and the pieces on the floor. All of it stands behind the play plane.

const CommsMotion := preload("../motion/comms_motion.gd")
const TornCeiling := preload("torn_ceiling.gd")
const SteelWeb := preload("steel_web.gd")
const Wreckage := preload("wreckage.gd")
## The lamp of the room, counted from the gate, that hangs by one end.
const LOOSE_LAMP := 2


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	TornCeiling.build(kit, width, height, motion)
	SteelWeb.build(kit, width, height)
	Wreckage.build(kit, width, height, motion)
