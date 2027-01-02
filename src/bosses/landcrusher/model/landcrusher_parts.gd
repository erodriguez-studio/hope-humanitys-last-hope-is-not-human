class_name LandcrusherParts
## Pieces repeated over LANDCRUSHER: beams, pistons, hoses, joint discs and hazard stripes.


## Frame for a limb from `a` to `b`: the origin is at `a`, -Y runs to `b` and +Z stays in front.
static func along(a: Vector3, b: Vector3) -> Transform3D:
	var up := (a - b).normalized()
	var front := (Vector3.BACK - up * up.dot(Vector3.BACK)).normalized()
	return Transform3D(Basis(up.cross(front), up, front), a)


## Box lying on the limb `frame`, centred `distance` down it and `forward` of it.
static func block(b: MeshBuilder, material: Material, frame: Transform3D, distance: float, size: Vector3,
		forward: float = 0.0, bevel: float = 0.035) -> void:
	b.box(material, size, frame * MeshBuilder.place(0, -distance, forward), bevel)


static func rod(b: MeshBuilder, material: Material, from: Vector3, to: Vector3, radius: float, sides: int = 10) -> void:
	var length := from.distance_to(to)
	b.cylinder(material, radius, length, along(from, to) * MeshBuilder.place(0, -length / 2.0, 0), sides)


## Four bolts on the front face of the `block` of `size` at `distance` down the limb `frame`.
static func studs(b: MeshBuilder, palette: LandcrusherPalette, frame: Transform3D, distance: float, size: Vector3,
		forward: float = 0.0) -> void:
	var x := size.x * 0.33
	var y := size.y * 0.25
	EnemyParts.bolts(b, palette.metal, frame * MeshBuilder.place(0, -distance, forward + size.z / 2.0 + 0.002),
		[Vector2(-x, -y), Vector2(x, -y), Vector2(-x, y), Vector2(x, y)], 0.022)


## Joint axle seen from the front, with a raised hub.
static func disc(b: MeshBuilder, palette: LandcrusherPalette, at: Vector3, radius: float, depth: float) -> void:
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, radius, depth, Transform3D(front, at), 14)
	b.cylinder(palette.frame, radius * 0.6, depth + 0.07, Transform3D(front, at), 14)
	b.cylinder(palette.ink, radius * 0.18, depth + 0.085, Transform3D(front, at), 8)


## Ribbed hose along a cubic curve.
static func hose(b: MeshBuilder, material: Material, points: Array[Vector3], radius: float = 0.045) -> void:
	var last := points[0]
	for step in range(1, 13):
		var t := step / 12.0
		var next := points[0].bezier_interpolate(points[1], points[2], points[3], t)
		rod(b, material, last, next, radius, 8)
		b.ball(material, radius * 1.08, Transform3D(Basis.IDENTITY, next))
		last = next


## Dark panel crossed by diagonal orange stripes, facing +Z of `at`.
static func hazard(b: MeshBuilder, palette: LandcrusherPalette, at: Transform3D, width: float, height: float) -> void:
	var half := Vector2(width, height) / 2.0
	b.box(palette.frame, Vector3(width, height, 0.05), at, 0.012)
	var panel := MeshBuilder.outline([-half.x, half.y, half.x, half.y, half.x, -half.y, -half.x, -half.y])
	var period := width / 3.0
	for index in range(-1, 4):
		var left := -half.x + index * period
		var stripe := MeshBuilder.outline([left, -half.y, left + period * 0.5, -half.y,
			left + period * 0.5 + height * 0.6, half.y, left + height * 0.6, half.y])
		for piece in Geometry2D.intersect_polygons(panel, stripe):
			b.plate(palette.hazard, piece, 0.012, at * MeshBuilder.place(0, 0, 0.03), 0.002)
