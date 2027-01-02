class_name ForemanCrane
## One of the two cranes on its back: a boom up, a jib out to the side and a gripper hanging from it.
## `crane<n>` swings the boom and `jib<n>` the jib.


static func build(b: MeshBuilder, boss: ForemanVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var boom := boss.joint(torso, Vector3(side * 0.58, 1.95, -0.76))
	boss.j["crane%d" % index] = boom
	var top := Vector3(side * 0.32, 0.9, 0)
	BossBlocks.hub(b, p.trim, p.metal, 0.16, 0.34, Vector3.ZERO)
	_beam(b, p.accent, Vector3.ZERO, top, 0.21)
	EnemyParts.piston(b, p, Vector3(-side * 0.08, 0.1, 0.17), top * 0.82 + Vector3(0, 0, 0.17), 0.055)
	MechaParts.cable(b, p.frame, Vector3(0, 0.1, -0.16), Vector3(side * 0.02, 0.62, -0.26), Vector3(side * 0.14, 1.02, -0.22),
		top + Vector3(0, 0.08, -0.1), 0.045)
	b.build(boom)

	var jib := boss.joint(boom, top)
	boss.j["jib%d" % index] = jib
	var end := Vector3(side * 1.06, 0.02, 0.2)
	BossBlocks.hub(b, p.trim, p.metal, 0.15, 0.3, Vector3.ZERO)
	_beam(b, p.accent, Vector3.ZERO, end, 0.18)
	BossBlocks.hub(b, p.trim, p.metal, 0.105, 0.24, end)
	EnemyParts.piston(b, p, Vector3(side * 0.08, -0.2, 0.03), end * 0.62 + Vector3(0, -0.09, 0), 0.048)
	MechaParts.cable(b, p.frame, Vector3(0, 0.14, -0.06), Vector3(side * 0.3, 0.42, 0), end + Vector3(-side * 0.26, 0.38, 0),
		end + Vector3(0, 0.08, 0), 0.042)
	b.cylinder(p.frame, 0.095, 0.16, Transform3D(Basis.IDENTITY, end + Vector3(0, -0.15, 0)), 10)
	BossBlocks.block(b, p.trim, Vector3(0.27, 0.17, 0.24), MeshBuilder.place(end.x, end.y - 0.29, end.z), 0.055)
	for jaw: float in [-1.0, 1.0]:
		MechaParts.front(b, p.metal, [0.03, -0.33, 0.21, -0.39, 0.25, -0.6, 0.09, -0.75, 0.07, -0.62, 0.13, -0.56,
			0.12, -0.47, 0.03, -0.43], 0.11, Transform3D(Basis.IDENTITY, end), jaw, 0.016)
	b.build(jib)


## A square bar between two joints, seen from the front.
static func _beam(b: MeshBuilder, material: Material, from: Vector3, to: Vector3, width: float) -> void:
	var at := MechaParts.along(to, from)
	var length := from.distance_to(to)
	BossBlocks.block(b, material, Vector3(width, length, width), at * MeshBuilder.place(0, -length / 2.0, 0), width * 0.22)
