class_name StockpileCrateModel
## A container of STOCKPILE's load, its origin at the middle of its foot.

const SIZE := 0.9


static func build(p: EnemyPalette) -> Node3D:
	var root := Node3D.new()
	var b := MeshBuilder.new()
	var half := SIZE / 2.0
	b.box(p.trim, Vector3(SIZE, SIZE * 0.86, SIZE), MeshBuilder.place(0, half, 0), 0.05)
	for x: float in [-0.28, 0.0, 0.28]:
		b.box(p.frame, Vector3(0.07, SIZE * 0.72, SIZE + 0.02), MeshBuilder.place(x, half, 0), 0.01)
	for y: float in [0.05, SIZE - 0.05]:
		b.box(p.metal, Vector3(SIZE + 0.05, 0.1, SIZE + 0.05), MeshBuilder.place(0, y, 0), 0.015)
	b.box(p.accent, Vector3(0.4, 0.22, SIZE + 0.04), MeshBuilder.place(0, half, 0), 0.015)
	b.build(root)
	return root
