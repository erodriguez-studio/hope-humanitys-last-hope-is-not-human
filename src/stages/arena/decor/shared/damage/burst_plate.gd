## A hole through a plate, its edge peeled outward.

const VOID := Color(0.012, 0.013, 0.02)


## `size` is half the hole each way.
static func open(kit: DressKit, at: Vector3, size: Vector2, plate: Color) -> void:
	var random := kit.random
	var rim: Array[Vector2] = []
	for index in 12:
		var a := TAU * index / 12.0
		rim.append(Vector2(cos(a), sin(a)) * size * (1.0 if index % 2 == 0 else 0.66))
	kit.slab(VOID, rim, 0.012, at, Vector3.ZERO, 0.0)
	for index in 12:
		var a := TAU * (index + 0.5) / 12.0
		kit.group(at + Vector3(cos(a) * size.x * 0.875, sin(a) * size.y * 0.88, 0.03), Vector3(sin(a) * 0.9, -cos(a) * 0.9, a - PI / 2.0), func() -> void:
			kit.slab(plate, [Vector2(-0.07, -0.02), Vector2(0.07, -0.02), Vector2(0.01, random.randf_range(0.1, 0.19))], 0.014, Vector3.ZERO, Vector3.ZERO, 0.0))
