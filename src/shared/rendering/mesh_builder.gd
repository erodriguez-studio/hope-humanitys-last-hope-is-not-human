class_name MeshBuilder
extends RefCounted
## Builds faceted parts and merges them into one mesh with a surface per material. Every vertex also
## stores a smoothed normal in CUSTOM0, which the ink outline grows along. +Z is the front.


class Surface:
	var vertices: Array[Vector3] = []
	var normals: Array[Vector3] = []
	var ink: Array[float] = []


var _surfaces := {}
## Corners of the part being built, three per triangle, clockwise seen from outside.
var _corners: Array[Vector3] = []


static func place(x: float, y: float, z: float, yaw: float = 0.0, pitch: float = 0.0, roll: float = 0.0) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(pitch, yaw, roll)), Vector3(x, y, z))


## Points from a flat list of x, y pairs; `flip` -1 mirrors them.
static func outline(values: Array, flip: float = 1.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(0, values.size(), 2):
		points.append(Vector2(values[index] * flip, values[index + 1]))
	return points


## Tube through elliptical cross sections, each given as (height, radius x, radius z, z offset).
func loft(material: Material, sections: Array, sides: int = 8, at := Transform3D.IDENTITY, smooth := false) -> void:
	var rings := sections.duplicate()
	if rings[0].x > rings[-1].x:
		rings.reverse()
	for index in rings.size() - 1:
		for side in sides:
			_quad(
				_on_ring(rings[index], side, sides), _on_ring(rings[index + 1], side, sides),
				_on_ring(rings[index + 1], side + 1, sides), _on_ring(rings[index], side + 1, sides))
	var low: Vector4 = rings[0]
	var high: Vector4 = rings[-1]
	for side in sides:
		_triangle(Vector3(0, low.x, low.w), _on_ring(low, side, sides), _on_ring(low, side + 1, sides))
		_triangle(Vector3(0, high.x, high.w), _on_ring(high, side + 1, sides), _on_ring(high, side, sides))
	_finish(material, at, smooth)


## Cylinder along Y, centred on `at`.
func cylinder(material: Material, radius: float, height: float, at: Transform3D, sides: int = 12) -> void:
	loft(material, [Vector4(-height / 2.0, radius, radius, 0), Vector4(height / 2.0, radius, radius, 0)], sides, at)


func ball(material: Material, radius: float, at: Transform3D) -> void:
	var sections := []
	for stack in 7:
		var angle := PI * stack / 6.0
		sections.append(Vector4(-cos(angle) * radius, sin(angle) * radius, sin(angle) * radius, 0))
	loft(material, sections, 10, at, true)


## Extrudes a 2D outline along Z with a chamfered front. `peak` raises the middle into facets and needs
## an outline fully visible from its centre.
func plate(material: Material, points: PackedVector2Array, depth: float, at: Transform3D, bevel: float = 0.006, peak: float = 0.0) -> void:
	var outer := points.duplicate()
	if _area(outer) > 0.0:
		outer.reverse()
	var centre := Vector2.ZERO
	for point in outer:
		centre += point / outer.size()
	var inner := PackedVector2Array()
	for point in outer:
		inner.append(point + (centre - point).limit_length(bevel))
	var front := depth / 2.0
	for index in outer.size():
		var next := (index + 1) % outer.size()
		var rim_a := _lift(outer[index], front - bevel)
		var rim_b := _lift(outer[next], front - bevel)
		_quad(rim_a, rim_b, _lift(inner[next], front), _lift(inner[index], front))
		_quad(_lift(outer[index], -front), _lift(outer[next], -front), rim_b, rim_a)
		if peak > 0.0:
			_triangle(_lift(centre, front + peak), _lift(inner[index], front), _lift(inner[next], front))
	if peak <= 0.0:
		_cap(inner, front, true)
	_cap(outer, -front, false)
	_finish(material, at, false)


func box(material: Material, size: Vector3, at: Transform3D, bevel: float = 0.004) -> void:
	var half := Vector2(size.x, size.y) / 2.0
	plate(material, outline([-half.x, half.y, half.x, half.y, half.x, -half.y, -half.x, -half.y]), size.z, at, bevel)


## Adds everything built so far as one child of `parent`.
func build(parent: Node3D) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	for material: Material in _surfaces:
		var surface: Surface = _surfaces[material]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(surface.vertices)
		arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(surface.normals)
		arrays[Mesh.ARRAY_CUSTOM0] = PackedFloat32Array(surface.ink)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	_surfaces.clear()
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	parent.add_child(instance)
	return instance


func _on_ring(ring: Vector4, side: int, sides: int) -> Vector3:
	var angle := TAU * (side + 0.5) / sides
	return Vector3(sin(angle) * ring.y, ring.x, cos(angle) * ring.z + ring.w)


func _lift(point: Vector2, z: float) -> Vector3:
	return Vector3(point.x, point.y, z)


func _area(points: PackedVector2Array) -> float:
	var total := 0.0
	for index in points.size():
		total += points[index].cross(points[(index + 1) % points.size()])
	return total / 2.0


func _cap(points: PackedVector2Array, z: float, facing_front: bool) -> void:
	var indices := Geometry2D.triangulate_polygon(points)
	for index in range(0, indices.size(), 3):
		var a := points[indices[index]]
		var b := points[indices[index + 1]]
		var c := points[indices[index + 2]]
		if ((b - a).cross(c - a) > 0.0) == facing_front:
			var swap := b
			b = c
			c = swap
		_triangle(_lift(a, z), _lift(b, z), _lift(c, z))


func _triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	_corners.append(a)
	_corners.append(b)
	_corners.append(c)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_triangle(a, b, c)
	_triangle(a, c, d)


func _finish(material: Material, at: Transform3D, smooth: bool) -> void:
	var corners: Array[Vector3] = []
	for corner in _corners:
		corners.append(at * corner)
	_corners.clear()
	var faces: Array[Vector3] = []
	var sums := {}
	for index in range(0, corners.size(), 3):
		var normal := (corners[index + 2] - corners[index]).cross(corners[index + 1] - corners[index])
		normal = normal.normalized() if normal.length_squared() > 1e-14 else Vector3.ZERO
		faces.append(normal)
		for corner in 3:
			var key := Vector3i((corners[index + corner] * 2000.0).round())
			sums[key] = sums.get(key, Vector3.ZERO) + normal
	if not _surfaces.has(material):
		_surfaces[material] = Surface.new()
	var surface: Surface = _surfaces[material]
	for index in faces.size():
		if faces[index] == Vector3.ZERO:
			continue
		for corner in 3:
			var vertex := corners[index * 3 + corner]
			var soft: Vector3 = (sums[Vector3i((vertex * 2000.0).round())] as Vector3).normalized()
			surface.vertices.append(vertex)
			surface.normals.append(soft if smooth else faces[index])
			surface.ink.append(soft.x)
			surface.ink.append(soft.y)
			surface.ink.append(soft.z)
