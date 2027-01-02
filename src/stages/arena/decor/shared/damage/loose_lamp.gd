## A lamp of the roof that hangs by one end: it swings and its light fails.

const DecorMotion := preload("../motion/decor_motion.gd")
## Length of its cable, lean and light.
const DROP := 0.62
const TILT := -0.85
const GLOW := 1.35


## Held by the cable of its left end, `at` being where that end was.
static func hang(kit: DressKit, at: Vector3, motion: DecorMotion) -> void:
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
