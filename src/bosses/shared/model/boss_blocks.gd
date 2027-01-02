class_name BossBlocks
## The pieces of the angular hard surface bosses: chamfered blocks, axle hubs and rivets.


## A block with its corners cut by `cut` and its front and back edges bevelled.
static func block(b: MeshBuilder, material: Material, size: Vector3, at: Transform3D, cut: float = 0.04) -> void:
	var x := size.x / 2.0
	var y := size.y / 2.0
	var c := minf(cut, minf(x, y) * 0.8)
	b.plate(material, MeshBuilder.outline([-x + c, y, x - c, y, x, y - c, x, -y + c, x - c, -y, -x + c, -y, -x, -y + c, -x, y - c]),
		size.z, at, minf(c, size.z * 0.3))


## A six sided hub on an axle along Z.
static func hub(b: MeshBuilder, material: Material, cap: Material, radius: float, width: float, at: Vector3) -> void:
	var along := MeshBuilder.place(at.x, at.y, at.z, 0, PI / 2.0)
	b.cylinder(material, radius, width, along, 8)
	b.cylinder(cap, radius * 0.6, width + 0.06, along, 6)


## A bolt head standing on the +Z of `at`.
static func rivet(b: MeshBuilder, material: Material, at: Transform3D, radius: float = 0.024) -> void:
	b.cylinder(material, radius, 0.028, at * MeshBuilder.place(0, 0, 0, 0, PI / 2.0), 6)
