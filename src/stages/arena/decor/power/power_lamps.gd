## The lamps of the hall, out but for a glimmer until it has current: one of them hangs by an end.

const LooseLamp := preload("../shared/damage/loose_lamp.gd")
const PowerMotion := preload("motion/power_motion.gd")
const LOOSE := 0
const DROP := 0.5
const GLOW := 1.35
const Z := -1.9


static func build(kit: DressKit, width: float, height: float, motion: PowerMotion) -> void:
	for index in ArenaHall.LAMPS.size():
		var x := 0.5 + (width - 1.0) * ArenaHall.LAMPS[index]
		if index == LOOSE:
			LooseLamp.hang(kit, Vector3(x, height, Z), motion)
		else:
			_lamp(kit, Vector3(x, height - DROP, Z), motion)


static func _lamp(kit: DressKit, at: Vector3, motion: PowerMotion) -> void:
	for side: float in [-0.6, 0.6]:
		kit.rod(DressKit.DARK, at + Vector3(side, DROP + 0.1, 0), at + Vector3(side, 0, 0), 0.022, 4)
	kit.box(kit.zone.trim.darkened(0.2), Vector3(1.7, 0.17, 0.44), at)
	var tube := CelMaterials.glow(kit.zone.light, GLOW)
	var glass := Shapes.box(motion, Vector3(1.5, 0.05, 0.32), at + Vector3(0, -0.11, 0), tube)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, -0.6, 0.3)
	light.light_color = kit.zone.light
	light.omni_range = 8.0
	light.omni_attenuation = 1.2
	motion.add_child(light)
	motion.lamp(light, 3.6, tube, GLOW)
