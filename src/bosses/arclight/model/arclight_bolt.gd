class_name ArclightBolt
## A jagged thread of lightning through a list of points.

## How far each break of the thread strays, in turn.
const STRAY: Array[Vector3] = [Vector3(0.3, 0.8, 0.2), Vector3(-0.2, -0.9, 0.1), Vector3(0.1, 0.5, -0.4),
	Vector3(-0.3, -0.4, 0.3), Vector3(0.2, 0.9, -0.1), Vector3(-0.1, -0.6, -0.3)]


## `stray` is the size of the zigzag and `seed` picks one of its shapes.
static func build(b: MeshBuilder, material: Material, points: Array, stray: float, seed: int, radius: float = 0.008) -> void:
	var step := seed
	for index in points.size() - 1:
		var from: Vector3 = points[index]
		var last := from
		for piece in range(1, 5):
			var next: Vector3 = from.lerp(points[index + 1], piece / 4.0)
			if piece < 4:
				next += STRAY[(step + piece) % STRAY.size()] * stray
			b.rod(material, last, next, radius, 4)
			last = next
		step += 3
