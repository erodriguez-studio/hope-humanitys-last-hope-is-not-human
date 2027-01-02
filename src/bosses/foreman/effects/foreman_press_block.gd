class_name ForemanPressBlock
## The head of a press that falls from the roof, its origin at the middle of its foot.


static func build(p: EnemyPalette) -> Node3D:
	var root := Node3D.new()
	var b := MeshBuilder.new()
	b.box(p.armor, Vector3(1.4, 0.55, 1.0), MeshBuilder.place(0, 0.5, 0), 0.07)
	b.box(p.metal, Vector3(1.5, 0.2, 1.05), MeshBuilder.place(0, 0.12, 0), 0.03)
	for x: float in [-0.48, -0.16, 0.16, 0.48]:
		b.box(p.accent if absf(x) > 0.3 else p.frame, Vector3(0.2, 0.2, 1.02), MeshBuilder.place(x, 0.5, 0), 0.02)
	b.rod(p.metal, Vector3(0, 0.75, 0), Vector3(0, 1.8, 0), 0.2)
	b.rod(p.frame, Vector3(0, 1.4, 0), Vector3(0, 2.4, 0), 0.28)
	b.build(root)
	return root
