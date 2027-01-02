extends RefCounted
## The bay under its barrel, lit inside, where its brood waits, with a striped hatch on each side hinged
## along its top: `hatch0` and `hatch1`. They come out at `exit0` and `exit1`.

const SIZE := Vector3(0.64, 0.3, 0.5)
const AT := Vector3(0, -0.42, -0.4)
## How far a hatch swings open, in radians.
const OPEN := 1.4


static func build(b: MeshBuilder, boss: RelayVisual, tail: Node3D) -> void:
	var p := boss.palette
	# A roof, a floor and two ends around the hollow.
	BossBlocks.block(b, p.trim, Vector3(SIZE.x, 0.07, SIZE.z + 0.1), MeshBuilder.place(0, AT.y + 0.15, AT.z), 0.03)
	BossBlocks.block(b, p.frame, Vector3(SIZE.x, 0.06, SIZE.z + 0.06), MeshBuilder.place(0, AT.y - 0.15, AT.z), 0.025)
	for end: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.frame, Vector3(SIZE.x, SIZE.y, 0.07), MeshBuilder.place(0, AT.y, AT.z + end * 0.25), 0.03)
	b.box(p.ink, Vector3(0.34, SIZE.y, SIZE.z), MeshBuilder.place(0, AT.y, AT.z))
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		b.box(boss.shine("energy", 2.0), Vector3(0.02, 0.05, 0.3), MeshBuilder.place(side * 0.175, AT.y + 0.06, AT.z), 0.004)
		boss.j["exit%d" % index] = boss.joint(tail, Vector3(side * SIZE.x / 2.0, AT.y, AT.z))
	b.build(tail)
	for index in 2:
		_hatch(b, boss, tail, index)


static func _hatch(b: MeshBuilder, boss: RelayVisual, tail: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var hatch := boss.joint(tail, Vector3(side * (SIZE.x / 2.0 + 0.02), AT.y + 0.14, AT.z))
	boss.j["hatch%d" % index] = hatch
	MechaParts.side(b, p.armor, [0.26, 0.02, -0.26, 0.02, -0.26, -0.22, -0.2, -0.28, 0.2, -0.28, 0.26, -0.22], 0.05,
		Transform3D.IDENTITY, 0.014)
	# Hazard stripes along its lower edge.
	for stripe in 4:
		var z := 0.15 - stripe * 0.1
		MechaParts.side(b, p.accent, [z + 0.05, -0.15, z, -0.15, z - 0.035, -0.24, z + 0.015, -0.24], 0.06,
			Transform3D.IDENTITY, 0.004)
	for end: float in [-0.17, 0.17]:
		b.cylinder(p.metal, 0.028, 0.09, MeshBuilder.place(0, 0.02, end, 0, PI / 2.0), 8)
	b.build(hatch)
