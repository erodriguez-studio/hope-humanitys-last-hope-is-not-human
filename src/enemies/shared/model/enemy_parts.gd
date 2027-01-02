class_name EnemyParts
## Details several enemy and boss models share: bolts, pistons, vents, warning stripes and claws.


## A six sided bolt head standing on the +Z of `at`.
static func bolt(b: MeshBuilder, material: Material, at: Transform3D, radius: float = 0.014) -> void:
	b.cylinder(material, radius, radius * 1.6, at * MeshBuilder.place(0, 0, 0, 0, PI / 2.0), 6)


## Bolts at the (x, y) `points` of the face that looks along the +Z of `at`.
static func bolts(b: MeshBuilder, material: Material, at: Transform3D, points: Array, radius: float = 0.014) -> void:
	for point: Vector2 in points:
		bolt(b, material, at * MeshBuilder.place(point.x, point.y, 0), radius)


## Bolts at the (y, z) `points` of a flank at `x`, on both sides of the body if `both`.
static func flank_bolts(b: MeshBuilder, material: Material, x: float, points: Array, radius: float = 0.014,
		both: bool = false) -> void:
	for side: float in [1.0, -1.0] if both else [1.0]:
		for point: Vector2 in points:
			bolt(b, material, MeshBuilder.place(side * x, point.x, point.y, signf(side * x) * PI / 2.0), radius)


## (x, y) points of `count` bolts round a circle, for `bolts`.
static func circle(radius: float, count: int, phase: float = 0.0) -> Array:
	var points := []
	for index in count:
		points.append(Vector2.from_angle(phase + TAU * index / count) * radius)
	return points


## `count` bolts round the Y of `at`, on a surface `radius` away from it.
static func collar(b: MeshBuilder, material: Material, at: Transform3D, radius: float, count: int,
		size: float = 0.014, phase: float = 0.0) -> void:
	for index in count:
		var angle := phase + TAU * index / count
		bolt(b, material, at * MeshBuilder.place(sin(angle) * radius, 0, cos(angle) * radius, angle), size)


## A sleeve from `from` with its polished rod reaching `to`.
static func piston(b: MeshBuilder, palette: EnemyPalette, from: Vector3, to: Vector3, radius: float) -> void:
	var middle := from.lerp(to, 0.55)
	b.rod(palette.frame, from, middle, radius)
	b.rod(palette.metal, middle, to, radius * 0.55)
	for end: Vector3 in [from, to]:
		b.ball(palette.frame, radius * 1.15, Transform3D(Basis.IDENTITY, end))


## A dark recess crossed by `slats`, facing the +Z of `at`.
static func vent(b: MeshBuilder, palette: EnemyPalette, at: Transform3D, size: Vector2, slats: int) -> void:
	b.box(palette.ink, Vector3(size.x, size.y, 0.02), at, 0.004)
	for index in slats:
		var height := size.y * ((index + 0.5) / slats - 0.5)
		b.box(palette.metal, Vector3(size.x * 0.9, size.y / slats * 0.4, 0.02),
			at * Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, height, 0.012)), 0.003)


## A band of slanted warning stripes across `size`, facing the +Z of `at`.
static func stripes(b: MeshBuilder, palette: EnemyPalette, at: Transform3D, size: Vector2, count: int) -> void:
	b.box(palette.ink, Vector3(size.x, size.y, 0.015), at, 0.003)
	var step := size.x / count
	var lean := minf(step, size.y) * 0.5
	for index in count:
		var left := -size.x / 2.0 + index * step
		b.plate(palette.accent, PackedVector2Array([
			Vector2(left, -size.y / 2.0), Vector2(left + step * 0.5, -size.y / 2.0),
			Vector2(left + step * 0.5 + lean, size.y / 2.0), Vector2(left + lean, size.y / 2.0)]),
			0.02, at, 0.002)


## A curved talon from the origin of `at`, pointing down -Y and hooking toward its +Z.
static func claw(b: MeshBuilder, material: Material, length: float, radius: float, at: Transform3D) -> void:
	b.loft(material, [
		Vector4(0, radius, radius, 0), Vector4(-length * 0.5, radius * 0.7, radius * 0.7, length * 0.1),
		Vector4(-length * 0.8, radius * 0.4, radius * 0.4, length * 0.24), Vector4(-length, 0.002, 0.002, length * 0.42)],
		5, at)


## A straight spike from the origin of `at`, up its +Y.
static func spike(b: MeshBuilder, material: Material, length: float, radius: float, at: Transform3D) -> void:
	b.loft(material, [Vector4(0, radius, radius, 0), Vector4(length, 0.002, 0.002, 0)], 4, at)


## A flat blade standing in the side view: `points` are (forward, up) pairs.
static func fin(b: MeshBuilder, material: Material, points: Array, thickness: float, x: float = 0.0) -> void:
	b.plate(material, MeshBuilder.outline(points), thickness, MeshBuilder.place(x, 0, 0, -PI / 2.0), thickness * 0.25)
