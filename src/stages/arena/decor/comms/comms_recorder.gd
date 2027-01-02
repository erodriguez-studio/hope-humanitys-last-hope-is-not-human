## Where every call was kept: a rack of receivers and a cabinet with two reels of tape, one run off its spool.

const TALL := 2.7
const CommsMotion := preload("motion/comms_motion.gd")
const CommsRoom := preload("comms_room.gd")


static func build(kit: DressKit, motion: CommsMotion) -> void:
	kit.shadow(3.1, 1.0, kit.piece.frame.origin.x, kit.piece.frame.origin.z)
	kit.rack(Vector3(-0.72, 0, -0.1), 0.96, TALL - 0.25)
	var zone := kit.zone
	var shell := zone.base.darkened(0.05)
	kit.group(Vector3(0.52, 0, 0), Vector3.ZERO, func() -> void:
		kit.box(shell, Vector3(1.42, TALL, 0.62), Vector3(0, TALL / 2.0, -0.1), Vector3.ZERO, 0.045)
		kit.box(zone.trim.darkened(0.35), Vector3(1.48, 0.12, 0.66), Vector3(0, 0.06, -0.1))
		kit.box(zone.trim, Vector3(1.5, 0.09, 0.68), Vector3(0, TALL, -0.1), Vector3.ZERO, 0.02)
		# The deck of the reels, a dark face in a light frame.
		MetalParts.panel(kit, zone.trim.darkened(0.45), Vector2(1.26, 1.18), Vector3(0, 1.98, 0.23))
		motion.reel(motion.part(kit, Vector3(-0.31, 2.18, 0.27), _reel.bind(0.28, 0.19)), 0.7)
		motion.reel(motion.part(kit, Vector3(0.31, 2.18, 0.27), _reel.bind(0.28, 0.1)), 1.0)
		# The tape over its heads, and the loose end.
		var tape := Color(0.2, 0.11, 0.08)
		kit.path(tape, [Vector3(-0.48, 2.06, 0.3), Vector3(-0.3, 1.66, 0.3), Vector3(0.0, 1.6, 0.31)], 0.012)
		var loose := motion.part(kit, Vector3(0.0, 1.6, 0.31), func(own: DressKit) -> void:
			own.hose(tape, [Vector3.ZERO, Vector3(0.3, -0.04, 0.03), Vector3(0.5, -0.5, 0.11), Vector3(0.44, -1.0, 0.05), Vector3(0.56, -1.44, 0.11)], 0.012))
		motion.sway(loose, Vector3.BACK, 0.07, 2.6)
		kit.box(MetalParts.STEEL, Vector3(0.3, 0.14, 0.07), Vector3(0, 1.62, 0.27), Vector3.ZERO, 0.02)
		for index in 2:
			motion.gauge(kit, Vector3(-0.42 + index * 0.32, 1.16, 0.23), 0.11, 0.25, 0.45)
		for index in 4:
			var at := Vector3(0.2 + index * 0.12, 1.16, 0.23)
			kit.fine.box(DressKit.DARK.lightened(0.18), Vector3(0.08, 0.13, 0.05), at, Vector3.ZERO, 0.012)
			if index == 3:
				kit.fine.glow(CommsRoom.PHOSPHOR, Vector3(0.04, 0.025, 0.006), at + Vector3(0, 0.1, 0.01), Vector3.ZERO, 1.2)
		MetalParts.panel(kit, shell.lightened(0.08), Vector2(1.2, 0.66), Vector3(0, 0.56, 0.225))
		MetalParts.louvres(kit, shell.lightened(0.14), Vector3(0, 0.44, 0.235), Vector2(0.96, 0.28), 0.06)
		MetalParts.nameplate(kit, "CALL LOG 01-12", Vector3(0, 0.76, 0.235), Vector2(0.62, 0.11)))


## A spool seen face on, `wound` being how far out its tape still reaches.
static func _reel(kit: DressKit, radius: float, wound: float) -> void:
	var at := Vector3.ZERO
	kit.disc(Color(0.16, 0.09, 0.07), wound, at, 0.05)
	kit.ring(MetalParts.STEEL.lightened(0.3), at + Vector3(0, 0, 0.03), radius, 0.018)
	for spoke in 3:
		var a := TAU * spoke / 3.0 + 0.4
		kit.piece.rod(MetalParts.STEEL.lightened(0.2), at + Vector3(0, 0, 0.035), at + Vector3(cos(a), sin(a), 0) * radius + Vector3(0, 0, 0.035), 0.026, 5)
	kit.disc(MetalParts.STEEL.lightened(0.35), 0.07, at + Vector3(0, 0, 0.04), 0.05)
