class_name MechaParts
## The shapes the boss mechas are built from: tapered hulls, plates cut from a side, front or top
## outline, axles, thrusters, cables, rings and hands.

## Corner of a square section, so `hull` takes full widths and depths.
const CORNER := 0.707107


## A tapered box through (height, width, depth, z offset) sections.
static func hull(b: MeshBuilder, material: Material, sections: Array, at := Transform3D.IDENTITY) -> void:
	var rings := []
	for section: Vector4 in sections:
		rings.append(Vector4(section.x, section.y * CORNER, section.z * CORNER, section.w))
	b.loft(material, rings, 4, at)


## A plate cut to a side view outline of (forward, up) pairs.
static func side(b: MeshBuilder, material: Material, points: Array, thickness: float, at := Transform3D.IDENTITY,
		bevel: float = 0.02) -> void:
	b.plate(material, MeshBuilder.outline(points), thickness, at * MeshBuilder.place(0, 0, 0, -PI / 2.0), bevel)


## A plate seen from the front, of (x, y) pairs; `flip` -1 mirrors it.
static func front(b: MeshBuilder, material: Material, points: Array, thickness: float, at := Transform3D.IDENTITY,
		flip: float = 1.0, bevel: float = 0.02, peak: float = 0.0) -> void:
	b.plate(material, MeshBuilder.outline(points, flip), thickness, at, bevel, peak)


## A plate lying flat, of (x, forward) pairs seen from above.
static func deck(b: MeshBuilder, material: Material, points: Array, thickness: float, at := Transform3D.IDENTITY,
		bevel: float = 0.02) -> void:
	var outline := PackedVector2Array()
	for index in range(0, points.size(), 2):
		outline.append(Vector2(points[index], -points[index + 1]))
	b.plate(material, outline, thickness, at * MeshBuilder.place(0, 0, 0, 0, -PI / 2.0), bevel)


## An axle across X with a hub on each end.
static func axle(b: MeshBuilder, p: EnemyPalette, at: Vector3, radius: float, width: float) -> void:
	var lie := Basis(Vector3.BACK, PI / 2.0)
	b.cylinder(p.frame, radius, width, Transform3D(lie, at), 12)
	b.cylinder(p.metal, radius * 0.55, width + 0.03, Transform3D(lie, at), 10)
	b.cylinder(p.ink, radius * 0.18, width + 0.045, Transform3D(lie, at), 6)


## A ring of pipe around the Y of `at`.
static func ring(b: MeshBuilder, material: Material, radius: float, tube: float, at: Transform3D, sides: int = 16) -> void:
	for step in sides:
		var a := TAU * step / sides
		var c := TAU * (step + 1) / sides
		b.rod(material, at * Vector3(sin(a) * radius, 0, cos(a) * radius), at * Vector3(sin(c) * radius, 0, cos(c) * radius), tube, 6)


## A nozzle opening down the -Y of `at`, lit inside.
static func thruster(b: MeshBuilder, p: EnemyPalette, light: Material, at: Transform3D, radius: float, length: float) -> void:
	b.loft(p.frame, [Vector4(0, radius * 0.8, radius * 0.8, 0), Vector4(-length * 0.4, radius * 0.8, radius * 0.8, 0)], 10, at)
	b.loft(p.metal, [Vector4(-length * 0.3, radius * 0.68, radius * 0.68, 0), Vector4(-length, radius, radius, 0)], 10, at)
	b.cylinder(light, radius * 0.7, 0.015, at * MeshBuilder.place(0, -length - 0.004, 0), 10)


## A cable bending from `from` to `to`, pulled by two handles.
static func cable(b: MeshBuilder, material: Material, from: Vector3, pull_a: Vector3, pull_b: Vector3, to: Vector3,
		radius: float, steps: int = 7) -> void:
	var points := []
	for step in steps + 1:
		points.append(from.bezier_interpolate(pull_a, pull_b, to, float(step) / steps))
	b.hose(material, points, radius)


## A hand hanging from the wrist at `at`: palm, knuckle guard, four bent fingers and a thumb. `side` is
## the side of the body it is on, so the guard faces out and the fingers close in.
static func hand(b: MeshBuilder, p: EnemyPalette, at: Transform3D, size: float, side: float, curl: float = 0.5) -> void:
	b.box(p.frame, Vector3(0.13, 0.26, 0.3) * size, at * MeshBuilder.place(0, -0.13 * size, 0), 0.02 * size)
	b.box(p.armor, Vector3(0.07, 0.2, 0.32) * size, at * MeshBuilder.place(side * 0.09 * size, -0.11 * size, 0), 0.025 * size)
	for finger in 4:
		var z := (finger - 1.5) * 0.077 * size
		var base := at * MeshBuilder.place(0, -0.26 * size, z, 0, 0, -side * curl * 0.5)
		b.box(p.metal, Vector3(0.075, 0.14, 0.06) * size, base * MeshBuilder.place(0, -0.07 * size, 0), 0.01 * size)
		var tip := base * MeshBuilder.place(0, -0.145 * size, 0, 0, 0, -side * curl * 1.3)
		b.box(p.frame, Vector3(0.065, 0.13, 0.055) * size, tip * MeshBuilder.place(0, -0.065 * size, 0), 0.01 * size)
	var thumb := at * MeshBuilder.place(-side * 0.04 * size, -0.07 * size, 0.18 * size, 0, -0.5, -side * 0.35)
	b.box(p.metal, Vector3(0.085, 0.18, 0.075) * size, thumb * MeshBuilder.place(0, -0.09 * size, 0), 0.012 * size)


## Frame for something that runs from `to` out past `from`: the origin is at `from`, +Y points away from
## `to` and +Z stays in front.
static func along(from: Vector3, to: Vector3) -> Transform3D:
	var up := (from - to).normalized()
	var front := (Vector3.BACK - up * up.dot(Vector3.BACK)).normalized()
	return Transform3D(Basis(up.cross(front), up, front), from)
