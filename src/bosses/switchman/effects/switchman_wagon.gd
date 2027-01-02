class_name SwitchmanWagon
## The flat wagon SWITCHMAN signals down a lane, facing +X, its origin at the middle of its foot: as
## long and tall as what it hurts.


static func build(boss: SwitchmanVisual, size: Vector2) -> Node3D:
	var p := boss.palette
	var root := Node3D.new()
	var b := MeshBuilder.new()
	var half := size.x / 2.0
	var h := size.y
	b.box(p.armor, Vector3(size.x * 0.9, h * 0.52, 0.9), MeshBuilder.place(0, h * 0.62, 0), 0.06)
	b.box(boss.stripe, Vector3(size.x * 0.91, h * 0.1, 0.92), MeshBuilder.place(0, h * 0.58, 0), 0.01)
	b.box(p.frame, Vector3(size.x, h * 0.2, 0.75), MeshBuilder.place(0, h * 0.28, 0), 0.03)
	# Buffers, and the nose's headlight.
	for end: float in [-1.0, 1.0]:
		b.box(p.accent, Vector3(0.14, h * 0.3, 1.0), MeshBuilder.place(end * (half - 0.07), h * 0.3, 0), 0.02)
	for x: float in [-0.62, -0.28, 0.28, 0.62]:
		b.cylinder(p.metal, h * 0.16, 0.16, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(x * half, h * 0.16, 0.38)), 12)
	b.box(boss.shine("energy", 2.4), Vector3(0.08, h * 0.16, 0.5), MeshBuilder.place(half * 0.93, h * 0.7, 0), 0.01)
	b.box(boss.shine("energy", 1.4), Vector3(size.x * 0.86, 0.05, 0.02), MeshBuilder.place(0, h * 0.9, 0.46), 0.005)
	b.build(root)
	return root
