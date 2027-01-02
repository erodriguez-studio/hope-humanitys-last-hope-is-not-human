## What came down and what was broken: a lamp by one end, a panel of the roof against the wall, the side of the
## desk run through by a leg, and rubble under the holes.

const CommsMotion := preload("../motion/comms_motion.gd")
const TornCeiling := preload("torn_ceiling.gd")
## The lamp's: length of its cable, lean and light.
const DROP := 0.62
const TILT := -0.85
const GLOW := 1.35


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	_lamp(kit, Vector3(0.5 + (width - 1.0) * 0.8, height, -1.9), motion)
	_fallen_panel(kit, Vector3(width / 2.0 + 3.5, 0, -3.3))
	_pierced(kit, Vector3(width / 2.0 + 2.02, 0.43, -3.34), motion)
	for heap: Array in [[0.3, -2.7, 7], [0.66, -2.6, 9], [0.93, -2.7, 5]]:
		_rubble(kit, Vector3(width * heap[0], 0, heap[1]), heap[2])


## Held by the cable of its left end; it swings and its light fails.
static func _lamp(kit: DressKit, at: Vector3, motion: CommsMotion) -> void:
	var zone := kit.zone
	kit.rod(DressKit.DARK, at + Vector3(0.8, 0.05, 0), at + Vector3(0.84, -0.26, 0.03), 0.022, 4)
	var node := motion.part(kit, at, func(own: DressKit) -> void:
		own.rod(DressKit.DARK, Vector3.ZERO, Vector3(0, -DROP, 0), 0.022, 4)
		own.group(Vector3(0, -DROP, 0), Vector3(0, 0, TILT), func() -> void:
			own.box(zone.trim.darkened(0.2), Vector3(1.3, 0.17, 0.4), Vector3(0.6, -0.06, 0))
			own.hose(DressKit.DARK, [Vector3(1.2, 0.0, 0), Vector3(1.42, 0.06, 0.02), Vector3(1.5, -0.2, 0.05)], 0.02)))
	var tube := CelMaterials.glow(zone.light, GLOW)
	var lean := Basis(Vector3.BACK, TILT)
	var glass := Shapes.box(node, Vector3(1.1, 0.05, 0.3), Vector3(0, -DROP, 0) + lean * Vector3(0.6, -0.17, 0), tube)
	glass.basis = lean
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.position = Vector3(0.3, -DROP - 0.8, 0.3)
	light.light_color = zone.light
	light.omni_range = 7.5
	light.omni_attenuation = 1.2
	node.add_child(light)
	motion.sway(node, Vector3.BACK, 0.09, 3.6)
	motion.failing(light, 3.2, tube, GLOW)


static func _fallen_panel(kit: DressKit, at: Vector3) -> void:
	var frame := kit.zone.trim.darkened(0.3)
	kit.shadow(1.9, 1.0, at.x, at.z + 0.2)
	kit.group(at, Vector3(-0.42, 0.18, 0.1), func() -> void:
		kit.slab(kit.zone.base.darkened(TornCeiling.SHADE), [Vector2(-0.8, 0), Vector2(0.75, 0), Vector2(0.8, 0.72), Vector2(0.42, 0.98), Vector2(0.2, 1.28), Vector2(-0.8, 1.32)], 0.06)
		kit.box(frame, Vector3(0.09, 1.2, 0.05), Vector3(-0.74, 0.64, 0.04), Vector3.ZERO, 0.01)
		kit.box(frame, Vector3(1.45, 0.09, 0.05), Vector3(-0.02, 0.07, 0.04), Vector3.ZERO, 0.01)
		MetalParts.bolts(kit, frame.lightened(0.35), [Vector3(-0.74, 0.07, 0.07), Vector3(-0.74, 1.2, 0.07), Vector3(0.66, 0.07, 0.07)], 0.03))


## A hole through the front of a cabinet, its plate peeled outward and its wiring out.
static func _pierced(kit: DressKit, at: Vector3, motion: CommsMotion) -> void:
	var plate := kit.zone.base.lightened(0.1)
	var random := kit.random
	var rim: Array[Vector2] = []
	for index in 12:
		var a := TAU * index / 12.0
		rim.append(Vector2(cos(a) * 0.4, sin(a) * 0.25) * (1.0 if index % 2 == 0 else 0.66))
	kit.slab(Color(0.012, 0.013, 0.02), rim, 0.012, at, Vector3.ZERO, 0.0)
	for index in 12:
		var a := TAU * (index + 0.5) / 12.0
		kit.group(at + Vector3(cos(a) * 0.35, sin(a) * 0.22, 0.03), Vector3(sin(a) * 0.9, -cos(a) * 0.9, a - PI / 2.0), func() -> void:
			kit.slab(plate, [Vector2(-0.07, -0.02), Vector2(0.07, -0.02), Vector2(0.01, random.randf_range(0.1, 0.19))], 0.014, Vector3.ZERO, Vector3.ZERO, 0.0))
	var skins: Array[Color] = [DressKit.DARK.lightened(0.1), ServerParts.LEAD[0].darkened(0.2), ServerParts.LEAD[1].darkened(0.25)]
	for index in skins.size():
		var x := -0.16 + index * 0.16
		kit.hose(skins[index], [at + Vector3(x, 0.02, 0.0), at + Vector3(x * 1.3, -0.04, 0.16), at + Vector3(x * 1.9, -0.3, 0.2), at + Vector3(x * 2.4, -0.41, 0.3 + index * 0.06)], 0.018)
	var burnt := motion.part(kit, at + Vector3(0.1, 0.02, 0.02), func(own: DressKit) -> void:
		own.box(DressKit.DARK.lightened(0.1), Vector3(0.16, 0.12, 0.06), Vector3.ZERO))
	motion.live_wire(burnt, Vector3(0, 0, 0.12))


static func _rubble(kit: DressKit, at: Vector3, count: int) -> void:
	var random := kit.random
	for index in count:
		var spot := at + Vector3(random.randf_range(-1.1, 1.1), 0, random.randf_range(-0.45, 0.45))
		var big := random.randf_range(0.1, 0.3)
		kit.piece.rock(kit.zone.base.lightened(random.randf_range(0.0, 0.12)), Vector3(big * 1.5, big * 0.7, big), spot, random)
	# Splinters of plate among the stone.
	for index in 4:
		kit.fine.box(kit.zone.trim.darkened(random.randf_range(0.0, 0.3)), Vector3(random.randf_range(0.15, 0.4), 0.02, 0.09),
			at + Vector3(random.randf_range(-1.3, 1.3), 0.03, random.randf_range(-0.4, 0.5)), Vector3(0, random.randf() * TAU, random.randf_range(-0.15, 0.15)), 0.004)
