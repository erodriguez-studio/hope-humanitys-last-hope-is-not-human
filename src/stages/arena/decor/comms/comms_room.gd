## The control room of the main relay, RELAY's den: the operators' desk under the window, the recorders and
## racks at one end, the antenna they aimed by hand at the other, and the cables that join them overhead, all of it
## half wrecked by what lives there now.

const CommsDesk := preload("comms_desk.gd")
const CommsRecorder := preload("comms_recorder.gd")
const CommsAerial := preload("comms_aerial.gd")
const CommsOverhead := preload("comms_overhead.gd")
const CommsRuin := preload("damage/comms_ruin.gd")
const CommsMotion := preload("motion/comms_motion.gd")
## Phosphor of its instruments, a color neither Hope nor the boss wears.
const PHOSPHOR := Color(0.42, 0.85, 0.5)


static func build(kit: DressKit, width: float, height: float) -> void:
	var motion := CommsMotion.new()
	kit.root.add_child(motion)
	# The last of the day through the window.
	kit.pool(Vector3(width / 2.0, 0, -2.5), Vector2(width * 0.8, 3.6), kit.zone.light, 0.1)
	kit.group(Vector3(2.7, 0, -3.75), Vector3.ZERO, CommsRecorder.build.bind(kit, motion))
	kit.group(Vector3(width / 2.0 - 0.6, 0, -3.65), Vector3.ZERO, CommsDesk.build.bind(kit, motion))
	CommsAerial.build(kit, Vector3(width - 3.3, 0, -3.35), height, motion)
	CommsOverhead.build(kit, width, height, motion)
	CommsRuin.build(kit, width, height, motion)
