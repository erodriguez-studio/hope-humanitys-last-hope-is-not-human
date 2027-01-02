## What RELAY has done to the room it lives in: the roof torn open, webs in the
## corners and the pieces on the floor. All of it stands behind the play plane.

const CommsMotion := preload("../motion/comms_motion.gd")
const TornCeiling := preload("../../shared/damage/torn_ceiling.gd")
const SteelWeb := preload("steel_web.gd")
const Wreckage := preload("wreckage.gd")
## The lamp of the room, counted from the gate, that hangs by one end.
const LOOSE_LAMP := 2


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	_holes(kit, width, height, motion)
	SteelWeb.build(kit, width, height)
	Wreckage.build(kit, width, height, motion)


## Over the recorders, a wide one past the board and one by the far wall.
static func _holes(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	var near := TornCeiling.cell(kit, width * 0.3)
	var wide := TornCeiling.cell(kit, width * 0.62)
	var far := TornCeiling.cell(kit, width * 0.91)
	TornCeiling.tear(kit, Vector3(near, height, -3.0), motion, TornCeiling.Left.EDGE, -0.3)
	TornCeiling.tear(kit, Vector3(near - TornCeiling.PANEL.x, height, -4.5), motion, TornCeiling.Left.NOTHING, 0.0)
	TornCeiling.tear(kit, Vector3(wide, height, -3.0), motion, TornCeiling.Left.CORNER, 0.6)
	TornCeiling.tear(kit, Vector3(wide + TornCeiling.PANEL.x, height, -3.0), motion, TornCeiling.Left.NOTHING, 0.0)
	TornCeiling.tear(kit, Vector3(wide, height, -4.5), motion, TornCeiling.Left.NOTHING, 0.0)
	TornCeiling.tear(kit, Vector3(far, height, -3.0), motion, TornCeiling.Left.EDGE, 0.16)
