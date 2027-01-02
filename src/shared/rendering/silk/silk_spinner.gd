extends RefCounted
## Spins threads and films into one mesh, skinned to the bones it is given if any: a thread tied to two
## of them stretches between both. The numbers it stores in CUSTOM0 and CUSTOM1 are explained in silk.gdshaderinc.

const SIDES := 5
const FORMAT := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		| Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)


## A point of a thread or a film.
class Spot:
	var at: Vector3
	## Four of each.
	var bones: PackedInt32Array
	var weights: PackedFloat32Array
	## How much it hangs, from 0 where it is tied to 1 in the middle.
	var hang := 0.0
	## Its height between her boots and her thighs.
	var height := 0.0
	## How free it waves.
	var loose := 0.0


class Surface:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var place := PackedFloat32Array()
	var more := PackedFloat32Array()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()

	func add(spot: Spot, at: Vector3, normal: Vector3, along: float, number: float, tie: int, strung: float,
			metres: Vector2, across: Vector2) -> void:
		vertices.append(at)
		normals.append(normal)
		uv.append(metres)
		uv2.append(across)
		place.append_array([along, number, spot.hang, float(tie)])
		more.append_array([spot.height, spot.loose, strung, 0.0])
		bones.append_array(spot.bones)
		weights.append_array(spot.weights)


## A tube through `spots`, as thick at each as `radii` says. `number` tells it from the others and `tie` is
## its place in `footing`. `span` is the stretch of its thread it covers.
static func thread(into: Surface, spots: Array[Spot], radii: PackedFloat32Array, number: float, tie := 0,
		span := Vector2(0, 1)) -> void:
	var first := into.vertices.size()
	var last := spots.size() - 1
	var side := Vector3.ZERO
	for index in spots.size():
		var way := (spots[mini(index + 1, last)].at - spots[maxi(index - 1, 0)].at).normalized()
		if side == Vector3.ZERO:
			side = way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT)
		# Carried along the thread, so it does not twist.
		side = (side - way * side.dot(way)).normalized()
		var other := way.cross(side)
		var along := lerpf(span.x, span.y, float(index) / last)
		for corner in SIDES:
			var turn := TAU * corner / SIDES
			var out := side * cos(turn) + other * sin(turn)
			into.add(spots[index], spots[index].at + out * radii[index], out, along, number, tie, 0.0,
				Vector2.ZERO, Vector2.ZERO)
	for index in last:
		for corner in SIDES:
			var a := first + index * SIDES + corner
			var b := first + index * SIDES + (corner + 1) % SIDES
			into.indices.append_array([a, a + SIDES, b, b, a + SIDES, b + SIDES])


## A film over a grid of `spots`, `columns` to a row. `size` is its width and height in metres.
static func film(into: Surface, spots: Array[Spot], columns: int, size: Vector2, number: float, strung: bool) -> void:
	var first := into.vertices.size()
	var rows := spots.size() / columns
	for row in rows:
		for column in columns:
			var index := row * columns + column
			var across := spots[row * columns + mini(column + 1, columns - 1)].at - spots[row * columns + maxi(column - 1, 0)].at
			var down := spots[mini(row + 1, rows - 1) * columns + column].at - spots[maxi(row - 1, 0) * columns + column].at
			var share := Vector2(float(column) / (columns - 1), float(row) / (rows - 1))
			into.add(spots[index], spots[index].at, across.cross(down).normalized(), share.x, number, 0,
				1.0 if strung else 0.0, share * size, share)
			if row < rows - 1 and column < columns - 1:
				var a := first + index
				into.indices.append_array([a, a + columns, a + 1, a + 1, a + columns, a + columns + 1])


static func commit(surfaces: Array[Surface], skinned := true) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for surface in surfaces:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = surface.vertices
		arrays[Mesh.ARRAY_NORMAL] = surface.normals
		arrays[Mesh.ARRAY_TEX_UV] = surface.uv
		arrays[Mesh.ARRAY_TEX_UV2] = surface.uv2
		arrays[Mesh.ARRAY_CUSTOM0] = surface.place
		arrays[Mesh.ARRAY_CUSTOM1] = surface.more
		if skinned:
			arrays[Mesh.ARRAY_BONES] = surface.bones
			arrays[Mesh.ARRAY_WEIGHTS] = surface.weights
		arrays[Mesh.ARRAY_INDEX] = surface.indices
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, FORMAT)
	return mesh
