class_name CoreProps
## Stage 11, the main core: the abyss gallery, the antechamber, the rings, the last ascent and the
## chamber of the core.

const VIOLET := Color(0.75, 0.55, 1.0)


static func layers() -> Dictionary:
	return {
		"near": [["monolith", 1.8], ["pylon_core", 2.0], ["ring_piece", 2.8], ["terminal_core", 1.6], ["conduit_root", 2.6], ["dormant", 2.2]],
		"indoor": [["monolith", 1.8], ["terminal_core", 1.6], ["dormant", 2.2], ["pylon_core", 2.0], ["conduit_root", 2.6]],
		"wall": [["ring_panel", 3.6], ["alcove", 3.0], ["ring_panel", 3.6], ["screen", 2.4], ["pipes", 3.6]],
		"hang": ["halo_ring", "trunk_core", "trunk_core"],
		"edge": "rail",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"monolith":
			CoreMonumentProps.monolith(k)
		"pylon_core":
			CoreMonumentProps.pylon(k)
		"ring_piece":
			CoreMonumentProps.ring_piece(k)
		"conduit_root":
			CoreMonumentProps.conduit_root(k)
		"terminal_core":
			CoreChamberProps.terminal(k)
		"dormant":
			CoreChamberProps.dormant(k)
		"alcove":
			CoreChamberProps.alcove(k)
		"ring_panel":
			CoreRingProps.ring_panel(k)
		"halo_ring":
			CoreRingProps.halo_ring(k)
		"trunk_core":
			NetworkConduitProps.bundle(k, VIOLET, k.zone.trim.lightened(0.14))
		_:
			CommonProps.build(kind, k)


## A cut stone of light `tall` high and `wide` across, centred on `at`.
static func crystal(k: DressKit, at: Vector3, tall: float, wide: float, color := VIOLET) -> void:
	k.loft(color.lightened(0.3), [Vector4(-tall / 2.0, 0.01, 0.01, 0), Vector4(-tall * 0.06, wide / 2.0, wide / 2.0, 0),
		Vector4(tall / 2.0, 0.01, 0.01, 0)], at, Vector3(0, 0.45, 0), 5)
