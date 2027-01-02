class_name PerimeterProps
## Stage 09, the security perimeter: the outer wall, the checkpoint, the watchtowers, the gate
## corridor and the courtyard.

const EYE := Color(1.0, 0.22, 0.16)
const CLEARED := Color(0.3, 0.95, 0.55)


static func layers() -> Dictionary:
	return {
		"near": [["jersey", 2.6], ["booth", 2.8], ["sentry", 1.8], ["crates", 2.4], ["terminal_post", 1.2], ["tank_trap", 2.4], ["barrels", 2.2]],
		"indoor": [["terminal_post", 1.2], ["scanner", 2.4], ["sentry", 1.8], ["console", 1.9], ["cabinet", 1.4]],
		"wall": [["blast_door", 3.4], ["monitor_bank", 3.0], ["lockers", 2.6], ["pipes", 3.6], ["vent", 1.7]],
		"hang": ["camera", "cables", "pipe_hang"],
		"edge": "wire",
		"lamp": "flood_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"jersey":
			PerimeterBarrierProps.jersey(k)
		"tank_trap":
			PerimeterBarrierProps.tank_trap(k)
		"booth":
			PerimeterBarrierProps.booth(k)
		"sentry":
			PerimeterSecurityProps.sentry(k)
		"terminal_post":
			PerimeterSecurityProps.terminal_post(k)
		"scanner":
			PerimeterSecurityProps.scanner(k)
		"camera":
			PerimeterSecurityProps.camera(k)
		"blast_door":
			PerimeterWallProps.blast_door(k)
		"monitor_bank":
			PerimeterWallProps.monitor_bank(k)
		_:
			CommonProps.build(kind, k)
