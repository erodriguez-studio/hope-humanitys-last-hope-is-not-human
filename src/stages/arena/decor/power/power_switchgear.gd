## The row of cubicles under the board, one breaker in each: most shut and dead, one with its door swinging
## open, one burnt from inside and one that lost its door.

const PowerMotion := preload("motion/power_motion.gd")
const Soot := preload("damage/soot.gd")
const COUNT := 7
const WIDE := 1.14
const TALL := 1.72
const DEEP := 0.7
const OPEN := 2
const BURNT := 4
const BARE := 5


static func build(kit: DressKit, motion: PowerMotion) -> void:
	kit.shadow(COUNT * WIDE + 0.8, 1.5, kit.piece.frame.origin.x, kit.piece.frame.origin.z + 0.2)
	kit.box(kit.zone.trim.darkened(0.4), Vector3(COUNT * WIDE + 0.1, 0.12, DEEP + 0.06), Vector3(0, 0.06, 0))
	for index in COUNT:
		kit.group(Vector3((index - (COUNT - 1) / 2.0) * WIDE, 0, 0), Vector3.ZERO, _cubicle.bind(kit, motion, index))


static func _cubicle(kit: DressKit, motion: PowerMotion, index: int) -> void:
	var zone := kit.zone
	var shell := zone.base.lightened(0.04 if index % 2 == 0 else 0.0)
	if index == BURNT:
		shell = shell.darkened(0.55)
	kit.box(shell, Vector3(WIDE - 0.03, TALL - 0.1, DEEP), Vector3(0, TALL / 2.0 + 0.05, 0), Vector3.ZERO, 0.04)
	kit.box(zone.trim, Vector3(WIDE, 0.08, DEEP + 0.06), Vector3(0, TALL + 0.02, 0), Vector3.ZERO, 0.02)
	var face := DEEP / 2.0
	match index:
		OPEN:
			_inside(kit, face)
			motion.arc(kit, Vector3(-0.24, 1.3, face + 0.14), Vector3(0.24, 0.74, face + 0.14))
			_door(kit, motion, shell, face)
		BURNT:
			_inside(kit, face)
			Soot.stain(kit, Vector3(0, 1.0, face + 0.2), Vector2(1.5, 2.3), 0.9)
			Soot.stain(kit, Vector3(0.1, TALL + 0.5, -0.3), Vector2(2.2, 2.0), 0.95)
			kit.vapor(Vector3(0.1, TALL, 0.1), Color(0.05, 0.05, 0.055, 0.55), 0.6, 0.8, 10)
			var melted := motion.part(kit, Vector3(0.1, 1.1, face), func(own: DressKit) -> void:
				own.hose(DressKit.DARK, [Vector3(0, 0.2, 0), Vector3(0.12, 0, 0.16), Vector3(0.05, -0.5, 0.2)], 0.03))
			motion.sway(melted, Vector3.BACK, 0.1, 2.9)
			motion.live_wire(melted, Vector3(0.05, -0.56, 0.22), 1.6)
		BARE:
			_inside(kit, face)
		_:
			_shut(kit, motion, shell, face, index)


static func _shut(kit: DressKit, motion: PowerMotion, shell: Color, face: float, index: int) -> void:
	var z := face + 0.03
	MetalParts.panel(kit, shell.lightened(0.07), Vector2(0.98, 1.44), Vector3(0, 0.92, z))
	motion.gauge(kit, Vector3(-0.22, 1.36, z + 0.01), 0.125, 0.5, 0.3)
	motion.gauge(kit, Vector3(0.14, 1.36, z + 0.01), 0.125, 0.62, 0.25)
	MetalParts.nameplate(kit, "F-%02d" % (index + 1), Vector3(-0.2, 1.1, z + 0.01), Vector2(0.34, 0.11))
	MetalParts.handle(kit, MetalParts.STEEL, Vector3(0.36, 0.86, z), 0.26)
	MetalParts.louvres(kit, shell.lightened(0.12), Vector3(0, 0.42, z + 0.01), Vector2(0.72, 0.26), 0.06)
	MetalParts.warning(kit, Vector3(-0.2, 0.8, z + 0.01), 0.24)
	var b := MeshBuilder.new()
	for led in 2:
		b.box(motion.circuit([Color(1.0, 0.2, 0.12), Color(1.0, 0.7, 0.16)][led], 1.6, 0.15 + 0.1 * index), Vector3(0.07, 0.05, 0.02), MeshBuilder.place(0.14 + led * 0.14, 1.1, z + 0.02), 0.004)
	var lights := Node3D.new()
	lights.transform = kit.piece.frame
	motion.add_child(lights)
	b.build(lights)


## The dark inside of one, with its three copper bars on their porcelain and the breaker between them.
static func _inside(kit: DressKit, face: float) -> void:
	kit.box(Color(0.016, 0.018, 0.026), Vector3(0.98, 1.44, 0.03), Vector3(0, 0.92, face + 0.006), Vector3.ZERO, 0.0)
	for side: float in [-1.0, 1.0]:
		kit.box(kit.zone.trim.darkened(0.25), Vector3(0.06, 1.5, 0.08), Vector3(side * 0.5, 0.92, face + 0.03))
	for phase in 3:
		var x := -0.28 + phase * 0.28
		kit.box(PowerProps.COPPER.darkened(0.1), Vector3(0.07, 0.5, 0.05), Vector3(x, 1.36, face + 0.06), Vector3.ZERO, 0.008)
		kit.box(PowerProps.COPPER.darkened(0.25), Vector3(0.07, 0.36, 0.05), Vector3(x, 0.44, face + 0.06), Vector3.ZERO, 0.008)
		kit.cyl(MetalParts.PORCELAIN.darkened(0.25), 0.08, 0.16, Vector3(x, 1.06, face + 0.08))
	kit.box(kit.zone.trim.darkened(0.1), Vector3(0.78, 0.3, 0.12), Vector3(0, 0.8, face + 0.06), Vector3.ZERO, 0.03)
	kit.box(kit.zone.accent.darkened(0.3), Vector3(0.18, 0.08, 0.05), Vector3(0.2, 0.8, face + 0.14), Vector3.ZERO, 0.01)


## Held by its left side, moving in the draught.
static func _door(kit: DressKit, motion: PowerMotion, shell: Color, face: float) -> void:
	var leaf := motion.part(kit, Vector3(-0.52, 0.92, face + 0.05), func(own: DressKit) -> void:
		own.box(shell.lightened(0.07), Vector3(0.98, 1.44, 0.05), Vector3(0.49, 0, 0), Vector3.ZERO, 0.02)
		own.box(shell.darkened(0.2), Vector3(0.8, 1.24, 0.02), Vector3(0.49, 0, 0.03))
		MetalParts.louvres(own, shell.lightened(0.12), Vector3(0.49, -0.46, 0.045), Vector2(0.66, 0.26), 0.06))
	leaf.rotation.y = -1.95
	motion.sway(leaf, Vector3.UP, motion.values.get("door_angle", 0.0), 5.2)
