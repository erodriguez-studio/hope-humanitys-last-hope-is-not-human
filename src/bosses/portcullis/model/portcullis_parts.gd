class_name PortcullisParts
## The markings repeated over its plates, each facing the +Z of `at`.


## Three slanted red slashes.
static func slashes(b: MeshBuilder, material: Material, at: Transform3D, size: float = 0.14) -> void:
	for index in 3:
		var left := (index - 1) * size * 0.85 - size * 0.55
		MechaParts.front(b, material, [left, -size / 2.0, left + size * 0.45, -size / 2.0, left + size * 1.05, size / 2.0,
			left + size * 0.6, size / 2.0], 0.02, at, 1.0, 0.003)


## A dark grille of `count` slats.
static func louvers(b: MeshBuilder, p: EnemyPalette, at: Transform3D, size: Vector2, count: int) -> void:
	b.box(p.ink, Vector3(size.x, size.y, 0.03), at, 0.008)
	for index in count:
		var height := size.y * ((index + 0.5) / count - 0.5)
		b.box(p.frame, Vector3(size.x * 0.88, size.y / count * 0.45, 0.04), at * Transform3D(Basis(Vector3.RIGHT, 0.4),
			Vector3(0, height, 0.02)), 0.006)


static func rivet(b: MeshBuilder, p: EnemyPalette, at: Vector3, radius: float = 0.04) -> void:
	b.cylinder(p.metal, radius, 0.03, MeshBuilder.place(at.x, at.y, at.z, 0, PI / 2.0), 8)
