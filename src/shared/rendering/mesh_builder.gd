class_name MeshBuilder
extends RefCounted
## Builds faceted parts and merges them into one mesh with a surface per material. Every vertex also
## stores a smoothed normal in CUSTOM0, which the ink outline grows along. +Z is the front.


class Surface:
	var vertices: Array[Vector3] = []
	var normals: Array[Vector3] = []
	var ink: Array[float] = []
	var colors: Array[Color] = []


## Colour stored on the vertices of the parts added from now on, so parts of many colours can share
## one material that reads it, and with it one surface. Transparent stores none.
var tint := Color(0, 0, 0, 0)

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


## Cylinder running from one point to another.
func rod(material: Material, from: Vector3, to: Vector3, radius: float, sides: int = 8) -> void:
	var along := to - from
	var basis := Basis(Quaternion(Vector3.UP, along.normalized()))
	cylinder(material, radius, along.length(), Transform3D(basis, from + along / 2.0), sides)


## A cable or pipe bending through `points`.
func hose(material: Material, points: Array, radius: float, sides: int = 6) -> void:
	for index in points.size() - 1:
		rod(material, points[index], points[index + 1], radius, sides)
		if index > 0:
			ball(material, radius * 1.05, Transform3D(Basis.IDENTITY, points[index]))


## A thick curved plate of a sphere around the origin of `at`: `yaw` is its (from, to) angle from +Z
## toward +X and `lat` its (from, to) angle above the equator.
func shell(material: Material, inner: float, outer: float, yaw: Vector2, lat: Vector2, at := Transform3D.IDENTITY,
		yaw_steps: int = 4, lat_steps: int = 3) -> void:
	for column in yaw_steps:
		var a := lerpf(yaw.x, yaw.y, float(column) / yaw_steps)
		var b := lerpf(yaw.x, yaw.y, float(column + 1) / yaw_steps)
		for row in lat_steps:
			var low := lerpf(lat.x, lat.y, float(row) / lat_steps)
			var high := lerpf(lat.x, lat.y, float(row + 1) / lat_steps)
			_quad(_on_sphere(outer, a, low), _on_sphere(outer, a, high), _on_sphere(outer, b, high), _on_sphere(outer, b, low))
			_quad(_on_sphere(inner, a, low), _on_sphere(inner, b, low), _on_sphere(inner, b, high), _on_sphere(inner, a, high))
		_quad(_on_sphere(outer, a, lat.x), _on_sphere(outer, b, lat.x), _on_sphere(inner, b, lat.x), _on_sphere(inner, a, lat.x))
		_quad(_on_sphere(outer, b, lat.y), _on_sphere(outer, a, lat.y), _on_sphere(inner, a, lat.y), _on_sphere(inner, b, lat.y))
	# A full ring has no ends to close.
	if absf(yaw.y - yaw.x) < TAU - 0.001:
		for row in lat_steps:
			var low := lerpf(lat.x, lat.y, float(row) / lat_steps)
			var high := lerpf(lat.x, lat.y, float(row + 1) / lat_steps)
			_quad(_on_sphere(outer, yaw.x, high), _on_sphere(outer, yaw.x, low), _on_sphere(inner, yaw.x, low), _on_sphere(inner, yaw.x, high))
			_quad(_on_sphere(outer, yaw.y, low), _on_sphere(outer, yaw.y, high), _on_sphere(inner, yaw.y, high), _on_sphere(inner, yaw.y, low))
	_finish(material, at, false)


## A dish open toward +Y: a paraboloid `depth` deep with a skin `thick` behind it.
func bowl(material: Material, radius: float, depth: float, at: Transform3D, sides: int = 20, steps: int = 4, thick: float = 0.04) -> void:
	for step in steps:
		var near := radius * step / steps
		var far := radius * (step + 1) / steps
		for side in sides:
			var a := TAU * side / sides
			var b := TAU * (side + 1) / sides
			var inner: Array[Vector3] = []
			for corner: Vector2 in [Vector2(near, a), Vector2(far, a), Vector2(far, b), Vector2(near, b)]:
				inner.append(Vector3(sin(corner.y) * corner.x, depth * pow(corner.x / radius, 2.0), cos(corner.y) * corner.x))
			var back := Vector3(0, -thick, 0)
			_quad(inner[0], inner[3], inner[2], inner[1])
			_quad(inner[0] + back, inner[1] + back, inner[2] + back, inner[3] + back)
			if step == steps - 1:
				_quad(inner[1] + back, inner[1], inner[2], inner[2] + back)
	_finish(material, at, true)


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


func is_empty() -> bool:
	return _surfaces.is_empty()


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
		if surface.colors.size() == surface.vertices.size():
			arrays[Mesh.ARRAY_COLOR] = PackedColorArray(surface.colors)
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


func _on_sphere(radius: float, yaw: float, lat: float) -> Vector3:
	return Vector3(sin(yaw) * cos(lat), sin(lat), cos(yaw) * cos(lat)) * radius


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
			if tint.a > 0.0:
				surface.colors.append(tint)
