class_name LegBones
## Two bone legs for the machines that are not androids: each bone is modelled hanging down -Y from
## its joint.


## Where the knee goes for a leg to reach from `hip` to `foot`, bending toward `pole`.
static func knee(hip: Vector3, foot: Vector3, upper: float, lower: float, pole: Vector3) -> Vector3:
	var reach := foot - hip
	var length := clampf(reach.length(), absf(lower - upper) + 0.01, upper + lower - 0.01)
	var direction := reach.normalized()
	var along := (upper * upper - lower * lower + length * length) / (2.0 * length)
	var out := (pole - direction * pole.dot(direction)).normalized()
	return hip + direction * along + out * sqrt(maxf(upper * upper - along * along, 0.0))


## Places a bone from one joint to the next.
static func bone(from: Vector3, to: Vector3) -> Transform3D:
	return Transform3D(Basis(Quaternion(Vector3.DOWN, (to - from).normalized())), from)
