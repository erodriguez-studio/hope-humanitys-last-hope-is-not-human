## The control hall of the power station, where ARCLIGHT waits by the dock that charged it: the burst
## transformer at one end, the switchgear under the board of the city's grid, the dock at the other end and the
## bars that join them overhead. All of it is wrecked and nothing has current until ARCLIGHT gives it.

const PowerBoard := preload("power_board.gd")
const PowerBusbars := preload("power_busbars.gd")
const PowerDock := preload("power_dock.gd")
const PowerLamps := preload("power_lamps.gd")
const PowerMotion := preload("motion/power_motion.gd")
const PowerRuin := preload("damage/power_ruin.gd")
const PowerSwitchgear := preload("power_switchgear.gd")
const PowerTransformer := preload("power_transformer.gd")
## How far from the far wall the dock stands: right behind where ARCLIGHT waits.
const DOCK := 3.35


static func build(kit: DressKit, width: float, height: float) -> void:
	var motion := PowerMotion.new()
	kit.root.add_child(motion)
	var middle := width / 2.0
	kit.group(Vector3(2.9, 0, -3.3), Vector3.ZERO, PowerTransformer.build.bind(kit, motion))
	kit.group(Vector3(middle, 0, -3.95), Vector3.ZERO, PowerSwitchgear.build.bind(kit, motion))
	kit.group(Vector3(middle, 3.38, -4.42), Vector3.ZERO, PowerBoard.build.bind(kit, motion))
	kit.group(Vector3(width - DOCK, 0, -3.5), Vector3.ZERO, PowerDock.build.bind(kit, motion))
	PowerBusbars.build(kit, width, height, motion)
	PowerLamps.build(kit, width, height, motion)
	PowerRuin.build(kit, width, height, motion)
