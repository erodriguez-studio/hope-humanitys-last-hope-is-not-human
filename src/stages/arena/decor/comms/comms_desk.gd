## The operators' desk: three positions in a row, each with its deck of controls and its instruments, low
## enough to leave the window clear.

const WIDE := 2.1
const TOP := 0.8
const CommsMotion := preload("motion/comms_motion.gd")
const CommsRoom := preload("comms_room.gd")


static func build(kit: DressKit, motion: CommsMotion) -> void:
	kit.shadow(WIDE * 3.0 + 0.9, 1.7, kit.piece.frame.origin.x, kit.piece.frame.origin.z + 0.2)
	for index in 3:
		var x := (index - 1) * WIDE
		_position(kit, x)
		match index:
			0:
				_receiver(kit, x, motion)
			1:
				_scope(kit, x, motion)
			2:
				_mixer(kit, x, motion)
	var casing := kit.zone.trim.darkened(0.2)
	for side: float in [-1.0, 1.0]:
		kit.slab(casing, [Vector2(-0.4, 0), Vector2(0.42, 0), Vector2(0.42, 0.74), Vector2(0.02, 1.42), Vector2(-0.4, 1.42)], 0.08,
			Vector3(side * (WIDE * 1.5 + 0.03), 0, 0), Vector3(0, -PI / 2.0, 0))
	_microphone(kit, Vector3(-1.35, TOP + 0.04, 0.2), 0.3)
	_microphone(kit, Vector3(1.0, TOP + 0.04, 0.2), -0.4)
	_chair(kit, Vector3(-0.75, 0, 0.95), 0.7, motion)
	_chair(kit, Vector3(1.45, 0, 1.15), -0.5, motion, true)


## The cabinet of one position, its sloped deck and the bridge behind it.
static func _position(kit: DressKit, x: float) -> void:
	var zone := kit.zone
	var body := zone.base.darkened(0.1)
	kit.box(body, Vector3(WIDE - 0.03, TOP - 0.06, 0.62), Vector3(x, TOP / 2.0, -0.06), Vector3.ZERO, 0.03)
	kit.box(DressKit.DARK, Vector3(WIDE, 0.08, 0.5), Vector3(x, 0.04, -0.06))
	for side: float in [-0.52, 0.52]:
		MetalParts.panel(kit, body.lightened(0.08), Vector2(0.92, 0.54), Vector3(x + side, 0.42, 0.275))
		MetalParts.louvres(kit, body.lightened(0.14), Vector3(x + side, 0.3, 0.285), Vector2(0.66, 0.2), 0.05)
	kit.box(zone.accent.darkened(0.35), Vector3(WIDE - 0.1, 0.035, 0.02), Vector3(x, 0.72, 0.262))
	kit.box(zone.trim.lightened(0.05), Vector3(WIDE - 0.02, 0.06, 0.56), Vector3(x, TOP, 0.14), Vector3(0.24, 0, 0), 0.02)
	kit.box(zone.trim.darkened(0.12), Vector3(WIDE - 0.03, 0.62, 0.3), Vector3(x, TOP + 0.32, -0.24), Vector3.ZERO, 0.04)
	kit.box(zone.trim.lightened(0.12), Vector3(WIDE, 0.05, 0.38), Vector3(x, TOP + 0.65, -0.22), Vector3.ZERO, 0.02)


## Two traces and the dials they are tuned by.
static func _receiver(kit: DressKit, x: float, motion: CommsMotion) -> void:
	var casing := kit.zone.trim.darkened(0.35)
	ScreenParts.screen(kit, Vector3(x - 0.46, TOP + 0.33, -0.04), Vector2(0.86, 0.46), "off", CommsRoom.PHOSPHOR, casing)
	motion.screen(kit, Vector3(x - 0.46, TOP + 0.33, -0.018), Vector2(0.74, 0.34), 0, CommsRoom.PHOSPHOR)
	for index in 2:
		motion.gauge(kit, Vector3(x + 0.28 + index * 0.42, TOP + 0.38, -0.08), 0.15, 0.25, 0.5)
	_keys(kit, Vector3(x, TOP + 0.05, 0.16), 14, 3)


## The round screen that swept the sky, and the log beside it.
static func _scope(kit: DressKit, x: float, motion: CommsMotion) -> void:
	var at := Vector3(x, TOP + 0.5, -0.06)
	var green := CommsRoom.PHOSPHOR
	kit.disc(kit.zone.trim.darkened(0.35), 0.5, at, 0.14)
	kit.ring(kit.zone.trim.lightened(0.25), at + Vector3(0, 0, 0.07), 0.47, 0.03)
	kit.disc(Color(0.015, 0.06, 0.04), 0.43, at + Vector3(0, 0, 0.08), 0.02)
	var face := at + Vector3(0, 0, 0.096)
	for radius: float in [0.14, 0.27, 0.4]:
		_arc(kit, green.darkened(0.45), face, radius)
	for turn: float in [0.0, PI / 2.0]:
		kit.fine.glow(green.darkened(0.55), Vector3(0.82, 0.007, 0.004), face, Vector3(0, 0, turn), 0.8)
	# The sweep, and what it found: one thing, close by.
	motion.screen(kit, face + Vector3(0, 0, 0.008), Vector2(0.84, 0.84), 3, green)
	motion.scope_light(kit.piece.frame * (at + Vector3(0, 0.1, 0.9)), green)
	for side: float in [-1.0, 1.0]:
		ScreenParts.screen(kit, Vector3(x + side * 0.78, TOP + 0.33, -0.05), Vector2(0.44, 0.46), "off", green, kit.zone.trim.darkened(0.35))
		motion.screen(kit, Vector3(x + side * 0.78, TOP + 0.33, -0.028), Vector2(0.32, 0.34), 2 if side < 0.0 else 1, green)
	_keys(kit, Vector3(x, TOP + 0.05, 0.16), 9, 2)


## The channels of the shelters: a fader each, all but one down.
static func _mixer(kit: DressKit, x: float, motion: CommsMotion) -> void:
	var deck := Vector3(x, TOP + 0.045, 0.16)
	for channel in 12:
		var at := deck + Vector3(-0.82 + channel * 0.15, 0, 0)
		var up := channel == 7
		kit.fine.box(DressKit.DARK, Vector3(0.02, 0.012, 0.3), at, Vector3(0.24, 0, 0), 0.002)
		kit.fine.box(MetalParts.STEEL.lightened(0.3), Vector3(0.07, 0.05, 0.05), at + Vector3(0, 0.05 if up else 0.0, -0.09 if up else 0.11), Vector3(0.24, 0, 0), 0.01)
		kit.fine.glow(CommsRoom.PHOSPHOR if up else kit.zone.accent.darkened(0.55), Vector3(0.05, 0.05, 0.008), Vector3(at.x, TOP + 0.13, -0.082), Vector3.ZERO, 1.3 if up else 0.5)
	for index in 4:
		motion.gauge(kit, Vector3(x - 0.72 + index * 0.48, TOP + 0.4, -0.08), 0.145, 0.6 if index == 2 else 0.08, 0.35 if index == 2 else 0.2)


static func _keys(kit: DressKit, at: Vector3, columns: int, rows: int) -> void:
	for row in rows:
		for key in columns:
			kit.fine.box(DressKit.DARK.lightened(0.2), Vector3(0.062, 0.03, 0.055), at + Vector3((key - (columns - 1) / 2.0) * 0.082, 0.02 - row * 0.02, row * 0.082 - 0.04), Vector3(0.24, 0, 0), 0.008)
	for side: float in [-1.0, 1.0]:
		for knob in 3:
			kit.fine.cylinder(MetalParts.STEEL, 0.036, 0.05, at + Vector3(side * (0.68 + knob * 0.1), 0.025, 0.02), Vector3(0.24, 0, 0), 10)


static func _microphone(kit: DressKit, at: Vector3, lean: float) -> void:
	var metal := MetalParts.STEEL.darkened(0.25)
	kit.cyl(DressKit.DARK.lightened(0.08), 0.09, 0.05, at)
	kit.hose(metal, [at, at + Vector3(0, 0.26, 0.02), at + Vector3(lean * 0.3, 0.46, 0.1), at + Vector3(lean * 0.62, 0.48, 0.2)], 0.014)
	kit.ball(metal.lightened(0.15), 0.055, at + Vector3(lean * 0.66, 0.47, 0.22))


## An operator's chair, left as they got up or `thrown` on its side.
static func _chair(kit: DressKit, at: Vector3, turn: float, motion: CommsMotion, thrown := false) -> void:
	var cloth := kit.zone.accent.darkened(0.74)
	var metal := MetalParts.STEEL.darkened(0.35)
	kit.shadow(0.9, 0.7, kit.piece.frame.origin.x + at.x, kit.piece.frame.origin.z + at.z)
	var whole := motion.part(kit, at, func(own: DressKit) -> void:
		for leg in 5:
			var a := TAU * leg / 5.0
			own.rod(metal, Vector3(0, 0.13, 0), Vector3(cos(a) * 0.3, 0.06, sin(a) * 0.3), 0.025)
			own.ball(DressKit.DARK, 0.045, Vector3(cos(a) * 0.3, 0.045, sin(a) * 0.3))
		own.rod(metal, Vector3(0, 0.12, 0), Vector3(0, 0.46, 0), 0.035, 8)
		own.box(cloth, Vector3(0.5, 0.1, 0.48), Vector3(0, 0.5, 0), Vector3.ZERO, 0.045)
		own.rod(metal, Vector3(0, 0.48, 0.2), Vector3(0, 0.76, 0.28), 0.025)
		own.box(cloth, Vector3(0.46, 0.5, 0.09), Vector3(0, 0.92, 0.28), Vector3(0.12, 0, 0), 0.045))
	if thrown:
		whole.rotation = Vector3(0.12, turn, 1.5)
		whole.position.y += 0.27
		return
	whole.rotation.y = turn
	motion.sway(whole, Vector3.UP, motion.values.get("chair_angle", 0.0), 7.0)


static func _arc(kit: DressKit, color: Color, at: Vector3, radius: float) -> void:
	var sides := 20
	var long := TAU * radius / sides + 0.004
	for index in sides:
		var a := TAU * (index + 0.5) / sides
		kit.fine.glow(color, Vector3(long, 0.007, 0.004), at + Vector3(cos(a), sin(a), 0) * radius, Vector3(0, 0, a + PI / 2.0), 0.8)
