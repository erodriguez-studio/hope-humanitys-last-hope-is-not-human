class_name DespairVeins
## Veins of corrupted energy climbing its left side. Each passes through rough points and is laid on
## whatever its joint already wears, so it follows Hope's plates as they are.

## How far over the surface it runs.
const LIFT := 0.003
## Pieces each stretch is cut into to follow the shape under it.
const STEPS := 6
## Its thickness where it starts and where it dies out.
const THICK := 0.008
const THIN := 0.003
## The longest step it takes; past it there is a gap and it breaks off.
const GAP := 0.09


static func build(b: MeshBuilder, rig: HopeRig, material: Material) -> void:
	# From the front the points are (x, y); from the left flank, (z, y).
	var front := Vector3.BACK
	var flank := Vector3.RIGHT
	_lay(b, material, rig.chest, [
		[front, [Vector2(0.19, 0.24), Vector2(0.14, 0.205), Vector2(0.095, 0.185), Vector2(0.045, 0.165)]],
		[front, [Vector2(0.14, 0.205), Vector2(0.1, 0.25), Vector2(0.035, 0.275)]],
		[front, [Vector2(0.095, 0.185), Vector2(0.125, 0.12), Vector2(0.08, 0.065), Vector2(0.1, 0.01)]],
	])
	_lay(b, material, rig.head, [
		[front, [Vector2(0.088, 0.025), Vector2(0.065, 0.05), Vector2(0.042, 0.043)]],
		[front, [Vector2(0.082, 0.09), Vector2(0.062, 0.115), Vector2(0.03, 0.15)]],
		[flank, [Vector2(0.045, 0.02), Vector2(0.0, 0.065), Vector2(0.035, 0.115), Vector2(0.0, 0.165)]],
	])
	_lay(b, material, rig.shoulders[1], [
		[front, [Vector2(0.0, -0.25), Vector2(0.028, -0.18), Vector2(-0.008, -0.11), Vector2(0.02, -0.04)]],
		[flank, [Vector2(0.0, -0.25), Vector2(0.022, -0.18), Vector2(-0.01, -0.11), Vector2(0.015, -0.04)]],
	])
	_lay(b, material, rig.elbows[1], [
		[front, [Vector2(0.0, -0.24), Vector2(0.022, -0.17), Vector2(-0.015, -0.1), Vector2(0.005, -0.02)]],
		[flank, [Vector2(0.0, -0.24), Vector2(0.02, -0.16), Vector2(-0.012, -0.09), Vector2(0.008, -0.02)]],
	])
	_lay(b, material, rig.hips, [
		[front, [Vector2(0.085, 0.12), Vector2(0.115, 0.055), Vector2(0.065, 0.0), Vector2(0.095, -0.07)]],
	])
	_lay(b, material, rig.thighs[1], [
		[front, [Vector2(0.055, 0.0), Vector2(0.02, -0.1), Vector2(0.06, -0.19), Vector2(0.025, -0.3), Vector2(0.045, -0.4)]],
		[flank, [Vector2(0.0, -0.02), Vector2(0.035, -0.12), Vector2(-0.01, -0.22), Vector2(0.028, -0.31), Vector2(0.0, -0.4)]],
	])
	_lay(b, material, rig.knees[1], [
		[front, [Vector2(0.03, -0.09), Vector2(0.0, -0.19), Vector2(0.028, -0.29), Vector2(0.005, -0.38)]],
		[flank, [Vector2(0.0, -0.05), Vector2(0.025, -0.16), Vector2(-0.012, -0.27), Vector2(0.012, -0.38)]],
	])


## The `veins` of one joint, each [the side it is seen from, its points].
static func _lay(b: MeshBuilder, material: Material, joint: Node3D, veins: Array) -> void:
	var faces := PackedVector3Array()
	for child in joint.get_children():
		var part := child as MeshInstance3D
		if part != null:
			for corner in part.mesh.get_faces():
				faces.append(part.transform * corner)
	for vein: Array in veins:
		var out: Vector3 = vein[0]
		var path: Array = vein[1]
		var points := PackedVector3Array()
		for index in path.size() - 1:
			for step in STEPS + (1 if index == path.size() - 2 else 0):
				var at: Vector2 = (path[index] as Vector2).lerp(path[index + 1], float(step) / STEPS)
				var from := Vector3(at.x, at.y, 0) if out == Vector3.BACK else Vector3(0, at.y, at.x)
				var hit: Variant = _surface(faces, from, out)
				if hit != null:
					points.append(hit)
		for index in points.size() - 1:
			var step := points[index].distance_to(points[index + 1])
			if step > 0.001 and step <= GAP:
				b.rod(material, points[index], points[index + 1], lerpf(THICK, THIN, float(index) / points.size()), 5)
	b.build(joint)


## The outermost point of `faces` behind `from` seen along `out`, just over it; null if there is none.
static func _surface(faces: PackedVector3Array, from: Vector3, out: Vector3) -> Variant:
	var best: Variant = null
	for index in range(0, faces.size(), 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(from + out, -out, faces[index], faces[index + 1], faces[index + 2])
		if hit != null and (best == null or (hit as Vector3).dot(out) > (best as Vector3).dot(out)):
			best = hit
	return null if best == null else (best as Vector3) + out * LIFT
