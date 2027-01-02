class_name LabGardenProps
## The garden nobody trims: the tree in its pit, the ferns and the creepers from above.

const BARK := Color(0.25, 0.18, 0.12)
const SOIL := Color(0.13, 0.09, 0.07)


static func tree(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var stone := zone.base.lightened(0.14)
	var lean := r.randf_range(-0.22, 0.22)
	k.shadow(2.4, 1.2)
	k.box(stone, Vector3(1.5, 0.34, 0.9), Vector3(0, 0.17, 0), Vector3.ZERO, 0.045)
	k.box(stone.lightened(0.12), Vector3(1.62, 0.09, 1.02), Vector3(0, 0.36, 0), Vector3.ZERO, 0.028)
	k.fine.box(SOIL, Vector3(1.34, 0.03, 0.76), Vector3(0, 0.415, 0))
	for seam in 3:
		k.fine.box(stone.darkened(0.3), Vector3(0.012, 0.3, 0.006), Vector3(-0.36 + seam * 0.36, 0.16, 0.452))
	k.loft(BARK, [Vector4(0.38, 0.27, 0.24, 0), Vector4(0.55, 0.17, 0.16, 0), Vector4(0.9, 0.14, 0.13, 0)], Vector3.ZERO, Vector3.ZERO, 8)
	var fork := Vector3(lean * 0.5, 1.6, 0)
	k.rod(BARK, Vector3(0, 0.85, 0), Vector3(lean * 0.2, 1.22, 0), 0.13, 8)
	k.rod(BARK, Vector3(lean * 0.2, 1.2, 0), fork, 0.11, 8)
	for side: float in [-1.0, 1.0]:
		k.hose(BARK.darkened(0.15), [Vector3(side * 0.1, 0.62, 0.1), Vector3(side * 0.3, 0.44, 0.28), Vector3(side * 0.58, 0.42, 0.34)], 0.045)
	# Furrows of the bark.
	for furrow in 5:
		var x := -0.07 + furrow * 0.035
		k.fine.rod(BARK.darkened(0.45), Vector3(x, 0.55, 0.145), Vector3(x + lean * 0.3, 1.35, 0.115), 0.008, 3)
	var tips: Array[Vector3] = [
		Vector3(-0.75 + lean, 2.3 + r.randf_range(-0.15, 0.15), 0.05),
		Vector3(0.05 + lean, 2.78 + r.randf_range(-0.1, 0.1), -0.12),
		Vector3(0.78 + lean, 2.22 + r.randf_range(-0.15, 0.15), 0.08),
	]
	for tip in tips:
		var mid := fork.lerp(tip, 0.55) + Vector3(0, 0.12, 0)
		k.rod(BARK, fork, mid, 0.075, 7)
		k.rod(BARK, mid, tip, 0.045, 6)
		k.rod(BARK, mid, mid + Vector3((tip.x - fork.x) * 0.4, -0.02, 0.1), 0.028, 5)
	for tip in tips:
		LeafParts.clump(k, tip, 0.52, 30)
	LeafParts.clump(k, fork.lerp(tips[1], 0.62) + Vector3(0.1, 0, 0.1), 0.34, 14)
	for leaf in 8:
		LeafParts.leaf(k, Vector3(r.randf_range(-0.7, 0.7), 0.43, r.randf_range(0.0, 0.3)), 0.13, r.randf() * TAU, LeafParts.GREENS[r.randi() % 3].darkened(0.2), 1.3)


static func fern(k: DressKit) -> void:
	var r := k.random
	k.shadow(1.9, 0.9)
	for crown: Vector3 in [Vector3(-0.42, 0.05, -0.1), Vector3(0.38, 0.05, -0.05), Vector3(0.0, 0.05, 0.16)]:
		k.dome(SOIL, 0.22, 0.12, crown + Vector3(0, -0.05, 0))
		var count := 5 if crown.z > 0.0 else 6
		for index in count:
			var angle := lerpf(0.4, PI - 0.4, (index + r.randf_range(0.2, 0.8)) / count)
			var long := r.randf_range(0.55, 0.95) * (0.75 if crown.z > 0.0 else 1.0)
			LeafParts.frond(k, crown + Vector3(0, 0, r.randf_range(-0.08, 0.08)), long, angle, LeafParts.GREENS[r.randi() % 3])


static func vines(k: DressKit) -> void:
	var r := k.random
	# The runner they all hang from.
	k.hose(LeafParts.STEM, [Vector3(-2.0, 0.1, -0.1), Vector3(-1.0, 0.2, 0.05), Vector3(0.1, 0.08, -0.05), Vector3(1.1, 0.2, 0.06), Vector3(2.0, 0.1, -0.08)], 0.035)
	for index in 14:
		var x := -1.9 + index * 0.29
		LeafParts.leaf(k, Vector3(x, 0.13 + sin(index * 1.7) * 0.05, 0.04), r.randf_range(0.14, 0.24), r.randf_range(-PI, PI), LeafParts.GREENS[r.randi() % 3], r.randf_range(-0.4, 0.4))
	for index in r.randi_range(5, 7):
		k.vine(Vector3(r.randf_range(-1.8, 1.8), 0.12, r.randf_range(-0.14, 0.14)), r.randf_range(0.45, 1.7))
