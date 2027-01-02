class_name ChorusCables
## The thick cables of CHORUS: cubic beziers laid as ringed lengths, each length a part of its own.


static func point(curve: PackedVector3Array, share: float) -> Vector3:
	return curve[0].bezier_interpolate(curve[1], curve[2], curve[3], share)


static func lay(b: MeshBuilder, parent: Node3D, material: Material, collar: Material, curve: PackedVector3Array,
		radius: float, steps: int) -> void:
	var from := point(curve, 0.0)
	for step in steps:
		var to := point(curve, (step + 1.0) / steps)
		b.rod(material, from, to, radius, 7)
		b.ball(material, radius * 1.02, Transform3D(Basis.IDENTITY, to))
		if step % 2 == 1 and step < steps - 1:
			var turn := Basis(Quaternion(Vector3.UP, (to - from).normalized()))
			b.cylinder(collar, radius * 1.24, radius * 0.55, Transform3D(turn, to), 8)
		if step % 3 == 2 or step == steps - 1:
			b.build(parent)
		from = to
