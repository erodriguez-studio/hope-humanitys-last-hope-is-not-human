class_name CustodianFoliage
## Faceted roots, leaves and tufts of moss.


## A root through `points`, `from` thick at the first and `to` at the last.
static func root(b: MeshBuilder, material: Material, points: Array, from: float, to: float) -> void:
	for index in points.size() - 1:
		var start: Vector3 = points[index]
		var end: Vector3 = points[index + 1]
		var thick := lerpf(from, to, float(index) / (points.size() - 1))
		var thin := lerpf(from, to, float(index + 1) / (points.size() - 1))
		var basis := Basis(Quaternion(Vector3.UP, (end - start).normalized()))
		b.loft(material, [Vector4(-thin * 0.4, thick, thick, 0), Vector4(start.distance_to(end) + thin * 0.4, thin, thin, 0)],
			5, Transform3D(basis, start))


## A root winding `turns` times round the line from `from` to `to`.
static func coil(b: MeshBuilder, material: Material, from: Vector3, to: Vector3, radius: float, turns: float,
		thick: float, phase: float = 0.0) -> void:
	var points := []
	var steps := int(turns * 8.0)
	for step in steps + 1:
		var share := float(step) / steps
		var angle := phase + share * turns * TAU
		points.append(from.lerp(to, share) + Vector3(sin(angle), 0, cos(angle)) * radius * (1.0 + 0.1 * sin(angle * 1.7)))
	root(b, material, points, thick, thick * 0.75)


## A pointed leaf from `at`, turned `angle` in the front view.
static func leaf(b: MeshBuilder, material: Material, at: Vector3, angle: float, size: float = 0.17) -> void:
	MechaParts.front(b, material, [0.0, 0.0, size * 0.45, size * 0.3, size, 0.0, size * 0.45, -size * 0.3], 0.014,
		Transform3D(Basis(Vector3.BACK, angle), at), 1.0, 0.004, size * 0.05)


## A twig from `from` to `to` with three leaves at its end and one on the way.
static func twig(b: MeshBuilder, boss: CustodianVisual, from: Vector3, to: Vector3) -> void:
	var bend := from.lerp(to, 0.5) + Vector3(0, 0.07, 0.02)
	root(b, boss.wood, [from, bend, to], 0.028, 0.012)
	var angle := atan2(to.y - bend.y, to.x - bend.x)
	for turn: float in [-0.85, 0.05, 0.95]:
		leaf(b, boss.leaf, to, angle + turn)
	leaf(b, boss.leaf, bend, angle + 1.9, 0.12)


## A tuft of moss about `width` wide sitting on `at`.
static func moss(b: MeshBuilder, material: Material, at: Vector3, width: float) -> void:
	for step in 6:
		var offset := Vector3(sin(step * 2.4), 0, cos(step * 2.4)) * width * 0.34 * (step % 3) / 2.0
		var size := width * (0.3 - (step % 3) * 0.05)
		b.loft(material, [Vector4(-size * 0.2, size, size * 0.85, 0), Vector4(size * 0.55, size * 0.45, size * 0.4, 0),
			Vector4(size * 0.7, 0.002, 0.002, 0)], 5, MeshBuilder.place(at.x + offset.x, at.y, at.z + offset.z, step * 1.3))
