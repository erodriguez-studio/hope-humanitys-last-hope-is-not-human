## What makes each boss's room its own: a set of pieces named by `decor` in gamedata/stages/arena/, built
## behind the play plane over the shared room of `ArenaHall`.

const KINDS: Array[String] = ["none", "comms", "power"]
const CommsRoom := preload("comms/comms_room.gd")
const DecorMotion := preload("shared/motion/decor_motion.gd")
const PowerRoom := preload("power/power_room.gd")


## Whether the set hangs the lamp `index` of the room itself.
static func owns_lamp(kind: String, index: int) -> bool:
	return kind == "power" or kind == "comms" and index == CommsRoom.CommsRuin.LOOSE_LAMP


## `kit` has its origin on the floor at the gate; the room is `width` long and `height` tall.
static func build(kind: String, kit: DressKit, width: float, height: float) -> void:
	match kind:
		"comms":
			CommsRoom.build(kit, width, height)
		"power":
			PowerRoom.build(kit, width, height)
