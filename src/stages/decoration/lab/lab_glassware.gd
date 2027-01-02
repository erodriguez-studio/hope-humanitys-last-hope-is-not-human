class_name LabGlassware
## Flasks, jars and tubes, filled with whatever was being studied.

const GLASS := Color(0.6, 0.72, 0.74)
const LIQUIDS: Array[Color] = [Color(0.2, 0.72, 0.55), Color(0.85, 0.52, 0.12), Color(0.38, 0.42, 0.85), Color(0.7, 0.2, 0.24)]


## A vessel `tall` high standing on `at`: a conical flask, a round one, a beaker or a lidded jar.
static func vessel(k: DressKit, at: Vector3, tall: float, shape: int) -> void:
	var liquid: Color = LIQUIDS[k.random.randi() % LIQUIDS.size()]
	var wide := tall * 0.34
	match shape:
		0:
			k.loft(liquid, [Vector4(0, wide, wide, 0), Vector4(tall * 0.34, wide * 0.68, wide * 0.68, 0)], at)
			k.loft(GLASS, [Vector4(tall * 0.34, wide * 0.68, wide * 0.68, 0), Vector4(tall * 0.66, wide * 0.24, wide * 0.24, 0), Vector4(tall * 0.94, wide * 0.24, wide * 0.24, 0), Vector4(tall, wide * 0.34, wide * 0.34, 0)], at)
		1:
			var radius := wide * 1.05
			k.loft(liquid, [Vector4(0, radius * 0.45, radius * 0.45, 0), Vector4(radius * 0.4, radius * 0.92, radius * 0.92, 0), Vector4(radius, radius, radius, 0)], at)
			k.loft(GLASS, [Vector4(radius, radius, radius, 0), Vector4(radius * 1.6, radius * 0.82, radius * 0.82, 0), Vector4(radius * 1.95, radius * 0.24, radius * 0.24, 0), Vector4(tall * 1.05, radius * 0.24, radius * 0.24, 0)], at)
		2:
			k.cyl(liquid, wide * 0.8, tall * 0.45, at + Vector3(0, tall * 0.225, 0))
			k.cyl(GLASS, wide * 0.8, tall * 0.4, at + Vector3(0, tall * 0.65, 0))
			for mark in 3:
				k.fine.box(DressKit.DARK, Vector3(wide * 0.45, 0.008, 0.004), at + Vector3(wide * 0.2, tall * (0.3 + mark * 0.18), wide * 0.8))
		_:
			k.cyl(GLASS.lerp(liquid, 0.55), wide, tall * 0.72, at + Vector3(0, tall * 0.36, 0))
			k.cyl(MetalParts.STEEL, wide * 1.08, tall * 0.1, at + Vector3(0, tall * 0.77, 0))
			# Something kept in it.
			k.ball(liquid.darkened(0.55), wide * 0.42, at + Vector3(0, tall * 0.34, wide * 0.72))
			k.fine.box(Color(0.82, 0.8, 0.7), Vector3(wide * 1.1, tall * 0.14, 0.008), at + Vector3(0, tall * 0.1, wide + 0.004), Vector3.ZERO, 0.001)
	k.fine.box(Color(0.92, 0.97, 0.98), Vector3(0.012, tall * 0.26, 0.004), at + Vector3(-wide * 0.42, tall * 0.3, wide * 0.92), Vector3(0, 0, -0.12), 0.001)


## A rack of test tubes standing on `at`.
static func tubes(k: DressKit, at: Vector3, count: int) -> void:
	var long := count * 0.09 + 0.06
	for y: float in [0.03, 0.17]:
		k.box(k.zone.trim.lightened(0.2), Vector3(long, 0.035, 0.13), at + Vector3(0, y, 0), Vector3.ZERO, 0.008)
	for x: float in [-0.5, 0.5]:
		k.rod(k.zone.trim, at + Vector3(x * (long - 0.04), 0, 0), at + Vector3(x * (long - 0.04), 0.18, 0), 0.012)
	for index in count:
		var x := -long / 2.0 + 0.075 + index * 0.09
		var fill := k.random.randf_range(0.06, 0.15)
		var liquid: Color = LIQUIDS[k.random.randi() % LIQUIDS.size()]
		k.fine.cylinder(liquid, 0.028, fill, at + Vector3(x, 0.05 + fill / 2.0, 0.07), Vector3.ZERO, 8)
		k.fine.cylinder(GLASS, 0.028, 0.24 - fill, at + Vector3(x, 0.05 + fill + (0.24 - fill) / 2.0, 0.07), Vector3.ZERO, 8)
