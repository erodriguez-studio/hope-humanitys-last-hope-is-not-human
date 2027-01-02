class_name CustodianCapsule
## A containment capsule in flight: a glass core in bronze caps, its origin at its middle.


static func build(boss: CustodianVisual) -> Node3D:
	var p := boss.palette
	var root := Node3D.new()
	var b := MeshBuilder.new()
	b.cylinder(boss.shine("energy", 1.5), 0.2, 0.36, Transform3D.IDENTITY, 12)
	for end: float in [-1.0, 1.0]:
		b.cylinder(p.trim, 0.25, 0.1, MeshBuilder.place(0, end * 0.22, 0), 12)
		b.cylinder(p.frame, 0.14, 0.07, MeshBuilder.place(0, end * 0.3, 0), 10)
	for side: float in [-1.0, 1.0]:
		b.rod(p.metal, Vector3(side * 0.22, -0.22, 0), Vector3(side * 0.22, 0.22, 0), 0.025)
	b.build(root)
	return root
